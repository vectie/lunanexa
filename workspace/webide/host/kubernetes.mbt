///|
async fn WorkspaceHost::kubernetes(
  self : WorkspaceHost,
  verb : @http.RequestMethod,
  path : String,
  body : Json?,
) -> (Int32, Json) {
  match self.kubernetes_override {
    Some(transport) => return transport(verb, path, body)
    None => ()
  }
  @async.with_timeout(10000, () => {
    let token_file = @fs.open(self.config.kubernetes_token_file, mode=ReadOnly)
    defer token_file.close()
    let token = @utf8.decode(limited(token_file, 16384)).trim().to_owned()
    if token.length() < 32 || !token.all(c => c >= '!' && c <= '~') {
      raise HostError::InvalidConfiguration
    }
    let client = @http.Client(
      self.config.kubernetes_origin,
      trust=CustomPemFile(self.config.kubernetes_ca_file),
    )
    defer client.close()
    client.request(verb, path, extra_headers={
      "authorization": "Bearer " + token,
      "content-type": if verb == Patch {
        if body is Some(Array(_)) {
          "application/json-patch+json"
        } else {
          "application/apply-patch+yaml"
        }
      } else {
        "application/json"
      },
    })
    match body {
      Some(value) => client.write(value)
      None => ()
    }
    let response = client.end_request()
    let bytes = limited(client, 4194304)
    let observed = if response.code == 422 &&
      verb == Patch &&
      storage_cas_version(path, body) is Some(_) {
      let (_, current) = self.kubernetes(Get, path, None)
      Some(current)
    } else {
      None
    }
    if verb == Patch &&
      storage_cas_conflict(response.code, path, body, observed) {
      raise @webide.BridgeError::StorageBusy
    }
    // Kubernetes errors can contain a submitted Secret. Do not include their
    // content in an exception or a browser readiness response.
    if response.code < 200 || response.code >= 300 {
      let resource = if path.contains("/networkpolicies/") {
        "network policy"
      } else if path.contains("/persistentvolumeclaims/") {
        "workspace volume"
      } else if path.contains("/secrets/") {
        "workspace credential"
      } else if path.contains("/services/") {
        "workspace service"
      } else if path.contains("/deployments/") {
        "workspace deployment"
      } else {
        "workspace resource"
      }
      eprintln("WebIDE Kubernetes \{resource} returned HTTP \{response.code}")
      raise HostError::WorkspaceUnavailable
    }
    (response.code, @json.parse(@utf8.decode(bytes)))
  })
}

///|
pub async fn WorkspaceHost::provision(
  self : WorkspaceHost,
  id : String,
  grant : @webide.Grant,
  placement? : ExclusivePlacement,
  container? : ExclusiveContainer,
) -> @webide.Backend {
  let started = @async.now()
  if id != @webide.workspace_id(grant) || !self.authorize(grant) {
    raise HostError::ControllerRejected
  }
  if (
      grant.client_id == "desktop-workspace" ||
      grant.client_id == "moonrobo" ||
      grant.client_id == "moontown"
    ) &&
    container is None {
    raise HostError::InvalidConfiguration
  }
  if container is Some(runtime) &&
    !self.require_exclusive &&
    (
      runtime.gpu ||
      (
        grant.client_id != "desktop-workspace" &&
        grant.client_id != "moonrobo" &&
        grant.client_id != "moontown"
      )
    ) {
    raise HostError::ControllerRejected
  }
  let placement = if self.require_exclusive {
    guard self.delivery_placement(grant, container?, validate_container=true)
      is Some((resolved, _)) else {
      raise HostError::ControllerRejected
    }
    Some(resolved)
  } else {
    placement
  }
  let name = resource_name(id)
  errdefer @async.protect_from_cancel(() => {
    if self.require_exclusive {
      self.stop(id) catch {
        _ => ()
      }
    }
  })
  let (locked, drained) = {
    let lock = self.workspace_lock(name)
    lock.acquire()
    defer lock.release()
    if !self.authorize(grant) {
      raise HostError::ControllerRejected
    }
    let locked = @async.now()
    let resources = self.resources(id, grant, placement?, container?)
    if self.require_exclusive {
      // Persist recovery identity before claiming capacity. This Secret is not
      // runnable; a restarted gateway can discover it even if launch died
      // before a Deployment existed, and report observed cleanup on expiry.
      for (path, resource) in resources {
        if path.contains("/secrets/") {
          ignore(
            self.kubernetes(
              Patch,
              path + "?fieldManager=lunanexa-webide&force=false",
              Some(resource),
            ),
          )
        }
      }
      guard placement is Some(assigned) else {
        raise HostError::ControllerRejected
      }
      for (path, resource) in resources {
        if path.contains("/persistentvolumeclaims/") {
          self.ensure_storage(id, assigned, path, resource)
        }
      }
      self.report_delivery_starting(grant, container)
    }
    // Recreate controls rollouts, not a rapid scale-to-zero/scale-up cycle.
    // Do not start a replacement while a prior writer is still terminating.
    let stopped = self.workspace_scaled_down(name)
    self.wait_for_workspace_pods(name, terminating_only=!stopped)
    let drained = @async.now()
    for entry in resources {
      let (path, resource) = entry
      if self.require_exclusive && path.contains("/persistentvolumeclaims/") {
        continue
      }
      ignore(
        self.kubernetes(
          Patch,
          path + "?fieldManager=lunanexa-webide&force=false",
          Some(resource),
        ),
      )
    }
    (locked, drained)
  }
  let applied = @async.now()
  // Do not invent readiness from successful resource creation. The user's
  // launch finishes only once a real ready replica is reported.
  let deployment_path = "/apis/apps/v1/namespaces/\{self.config.namespace_name}/deployments/\{name}"
  @async.with_timeout(240000, () => {
    let mut checked_empty = false
    while true {
      let (_, deployment) = self.kubernetes(Get, deployment_path, None)
      if deployment
        is {
          "metadata": { "generation": Number(generation, ..), .. },
          "spec": { "replicas": Number(desired, ..), .. },
          "status": {
            "availableReplicas": Number(available, ..),
            "updatedReplicas": Number(updated, ..),
            "observedGeneration": Number(observed, ..),
            ..
          },
          ..
        } &&
        available == 1.0 &&
        updated == 1.0 &&
        desired == 1.0 &&
        observed >= generation {
        break
      }
      let now = @async.now()
      if grant.expires_unix_ms <= now {
        raise HostError::ControllerRejected
      }
      let elapsed = now - applied
      // Returning to a previous template can leave Recreate with both
      // ReplicaSets at zero even after the old writer has exited. Requeue
      // this observed revision once. Never scale or change the pod template.
      if !self.require_exclusive &&
        !checked_empty &&
        elapsed >= 1500L &&
        empty_recreate_patch(deployment, id) is Some(patch) &&
        !self.workspace_pods_pending(name, terminating_only=false) {
        checked_empty = true
        ignore(self.kubernetes(Patch, deployment_path, Some(patch))) catch {
          // A concurrent status update can win the resourceVersion test.
          // The following GET is authoritative even in that case.
          HostError::WorkspaceUnavailable =>
            eprintln(
              "WebIDE rechecking deployment after reconcile request failed",
            )
          e => raise e
        }
      }
      @async.sleep(if elapsed < 10000L { 250 } else { 2000 })
    }
  })
  let ready = @async.now()
  if !self.authorize(grant) {
    raise HostError::ControllerRejected
  }
  eprintln(
    "WebIDE provision ms admission=\{locked - started} drain=\{drained - locked} apply=\{applied - drained} readiness=\{ready - applied} recheck=\{@async.now() - ready}",
  )
  let hostname = "\{name}.\{self.config.namespace_name}.svc.cluster.local:8188"
  let backend : @webide.Backend = {
    http_url: "http://\{hostname}",
    websocket_url: "ws://\{hostname}",
  }
  if self.require_exclusive {
    self.report_delivery_ready(
      grant,
      backend,
      if container is Some(_) {
        "/"
      } else {
        "/system_stats"
      },
    )
  }
  backend
}

///|
/// Restore lease enforcement after a gateway restart. Stop expired/revoked
/// workspaces without deleting customer volumes. A fresh launch reapplies the
/// desired replica and credential; retries never allocate another PVC.
pub async fn WorkspaceHost::reconcile(
  self : WorkspaceHost,
  client_id~ : String = "",
  subject_ref~ : String = "",
) -> Unit {
  let (_, response) = self.kubernetes(
    Get,
    "/api/v1/namespaces/\{self.config.namespace_name}/secrets?labelSelector=app.kubernetes.io%2Fmanaged-by%3Dlunanexa-webide&limit=500",
    None,
  )
  // Pagination is explicit: a bounded scan must not pretend it inspected more
  // workspaces than the API actually returned.
  self.reconcile_page(response, client_id, subject_ref)
  let mut page = response
  while page is { "metadata": { "continue": String(cursor), .. }, .. } &&
        cursor != "" {
    let (_, next) = self.kubernetes(
      Get,
      "/api/v1/namespaces/\{self.config.namespace_name}/secrets?labelSelector=app.kubernetes.io%2Fmanaged-by%3Dlunanexa-webide&limit=500&continue=" +
      encode_query(cursor),
      None,
    )
    self.reconcile_page(next, client_id, subject_ref)
    page = next
  }
}

///|
fn encode_query(value : String) -> String {
  let buffer = StringBuilder()
  for byte in @utf8.encode(value) {
    let c = byte.to_int()
    if (c >= 65 && c <= 90) ||
      (c >= 97 && c <= 122) ||
      (c >= 48 && c <= 57) ||
      c == 45 ||
      c == 46 ||
      c == 95 ||
      c == 126 {
      buffer.write_char(c.unsafe_to_char())
    } else {
      let hex = "0123456789ABCDEF"
      buffer.write_char('%')
      buffer.write_char(hex[c / 16].to_int().unsafe_to_char())
      buffer.write_char(hex[c % 16].to_int().unsafe_to_char())
    }
  }
  buffer.to_string()
}

///|
async fn WorkspaceHost::reconcile_page(
  self : WorkspaceHost,
  page : Json,
  client_id : String,
  subject_ref : String,
) -> Unit {
  guard page is { "items": Array(items), .. } else {
    raise HostError::WorkspaceUnavailable
  }
  for item in items {
    guard item is { "metadata": { "name": String(name), .. }, .. } &&
      name.has_prefix("webide-") &&
      dns_label(name) else {
      continue
    }
    let lock = self.workspace_lock(name)
    lock.acquire()
    defer lock.release()
    // Re-read under the same lock used by launch. A stale paginated list must
    // not stop a workspace whose lease credential was refreshed meanwhile.
    let (_, current) = self.kubernetes(
      Get,
      "/api/v1/namespaces/\{self.config.namespace_name}/secrets/\{name}",
      None,
    )
    let grant = try {
      guard current
        is { "data": { "model-proxy.json": String(encoded), .. }, .. } else {
        raise HostError::ControllerRejected
      }
      let config : ModelProxyConfig = @json.from_json(
        @json.parse(@utf8.decode(@base64.decode(encoded))),
      )
      Some(config.grant())
    } catch {
      _ => None
    }
    // Multiple product and personal gateways can share this namespace. A
    // gateway must never revoke another gateway's workspace just because its
    // own delivery policy cannot authorize that workspace's grant.
    if grant is Some(value) &&
      self.require_exclusive != (value.delivery_id is Some(_)) {
      continue
    }
    if client_id != "" {
      guard grant is Some(value) &&
        reconciliation_owns_grant(value, client_id, subject_ref) else {
        continue
      }
    }
    let active = try {
      match grant {
        Some(value) =>
          resource_name(@webide.workspace_id(value)) == name &&
          self.authorize(value)
        None => false
      }
    } catch {
      // Preserve this workspace on an inconclusive authority check. Continue
      // scanning so independently expired/revoked workspaces are still stopped.
      @webide.BridgeError::AuthorityUnavailable => continue
      error => raise error
    }
    if !active {
      self.scale_down(name)
      if self.require_exclusive {
        let id = match grant {
          Some(value) => @webide.workspace_id(value)
          None =>
            match current {
              {
                "metadata": {
                  "annotations": {
                    "lunanexa.io/workspace-id": String(value),
                    ..
                  },
                  ..
                },
                ..
              } => value
              _ => raise HostError::WorkspaceUnavailable
            }
        }
        if resource_name(id) != name {
          raise HostError::ControllerRejected
        }
        self.release_storage(id)
        self.report_delivery_stopped(id)
      }
    }
  }
}

///|
fn reconciliation_owns_grant(
  grant : @webide.Grant,
  client_id : String,
  subject_ref : String,
) -> Bool {
  grant.client_id == client_id &&
  (subject_ref == "" || grant.subject_ref == subject_ref)
}

///|
async fn WorkspaceHost::scale_down(self : WorkspaceHost, name : String) -> Unit {
  let (_, deployments) = self.kubernetes(
    Get,
    "/apis/apps/v1/namespaces/\{self.config.namespace_name}/deployments?labelSelector=lunanexa.io%2Fworkspace%3D\{name}",
    None,
  )
  if deployments is { "items": Array([]), .. } {
    if self.require_exclusive {
      self.wait_for_workspace_pods(name, terminating_only=false)
    }
    return
  }
  // Apply the scale subresource rather than replacing the full deployment.
  let scale : Json = {
    "apiVersion": "autoscaling/v1",
    "kind": "Scale",
    "metadata": { "name": name, "namespace": self.config.namespace_name },
    "spec": { "replicas": 0 },
  }
  ignore(
    self.kubernetes(
      Put,
      "/apis/apps/v1/namespaces/\{self.config.namespace_name}/deployments/\{name}/scale",
      Some(scale),
    ),
  )
  self.wait_for_workspace_pods(name, terminating_only=false)
}

///|
async fn WorkspaceHost::wait_for_workspace_pods(
  self : WorkspaceHost,
  name : String,
  terminating_only~ : Bool,
) -> Unit {
  @async.with_timeout(120000, () => {
    while self.workspace_pods_pending(name, terminating_only~) {
      @async.sleep(250)
    }
  })
}

///|
async fn WorkspaceHost::workspace_pods_pending(
  self : WorkspaceHost,
  name : String,
  terminating_only~ : Bool,
) -> Bool {
  let (_, response) = self.kubernetes(
    Get,
    "/api/v1/namespaces/\{self.config.namespace_name}/pods?labelSelector=lunanexa.io%2Fworkspace%3D\{name}",
    None,
  )
  guard response is { "items": Array(items), .. } else {
    raise HostError::WorkspaceUnavailable
  }
  if response is { "metadata": { "continue": String(cursor), .. }, .. } &&
    cursor != "" {
    raise HostError::WorkspaceUnavailable
  }
  items.any(pod => pod_blocks_launch(pod, terminating_only~))
}

///|
fn pod_blocks_launch(pod : Json, terminating_only~ : Bool) -> Bool {
  if pod is { "status": { "phase": "Failed" | "Succeeded", .. }, .. } {
    return false
  }
  !terminating_only ||
  pod is { "metadata": { "deletionTimestamp": String(_), .. }, .. }
}

///|
fn empty_recreate_patch(deployment : Json, id : String) -> Json? {
  guard deployment
    is {
      "metadata": {
        "resourceVersion": String(version),
        "generation": Number(generation, ..),
        "annotations": { "lunanexa.io/workspace-id": String(owner), .. },
        ..
      },
      "spec": { "replicas": 1, "strategy": { "type": "Recreate", .. }, .. },
      "status": { "observedGeneration": Number(observed, ..), .. },
      ..
    } &&
    owner == id &&
    observed == generation else {
    return None
  }
  if deployment is { "status": { "replicas": count, .. }, .. } &&
    count != Json::number(0) {
    return None
  }
  Some([
    { "op": "test", "path": "/metadata/resourceVersion", "value": version },
    {
      "op": "add",
      "path": "/metadata/annotations/lunanexa.io~1reconcile-at",
      "value": version,
    },
  ])
}

///|
async fn WorkspaceHost::workspace_scaled_down(
  self : WorkspaceHost,
  name : String,
) -> Bool {
  let (_, response) = self.kubernetes(
    Get,
    "/apis/apps/v1/namespaces/\{self.config.namespace_name}/deployments?labelSelector=lunanexa.io%2Fworkspace%3D\{name}",
    None,
  )
  guard response is { "items": Array(items), .. } else {
    raise HostError::WorkspaceUnavailable
  }
  if response is { "metadata": { "continue": String(cursor), .. }, .. } &&
    cursor != "" {
    raise HostError::WorkspaceUnavailable
  }
  match items {
    [] => false
    [
      {
        "metadata": { "name": String(found), .. },
        "spec": { "replicas": Number(count, ..), .. },
        ..
      },
    ] if found == name => {
      if count != 0.0 && count != 1.0 {
        raise HostError::WorkspaceUnavailable
      }
      count == 0.0
    }
    _ => raise HostError::WorkspaceUnavailable
  }
}
