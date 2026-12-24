///|
pub fn ApiService::with_company_text_runtime_route(
  self : ApiService,
  policy : @contracts.RuntimeRoutePolicy,
) -> ApiService raise {
  guard policy.valid() else { raise Failure("invalid company runtime route") }
  { ..self, company_text_runtime_route: Some(policy), }
}

///|
#derive(FromJson)
priv struct CompanyModelPreparation {
  node_id : String
  peer_node_id : String?
  template : @deployment.TemplateRef
}

///|
fn company_model_intent(
  template : @deployment.ModelServiceTemplate,
  key : String,
) -> @deployment.ModelServiceIntent {
  {
    version: @contracts.contract_version,
    idempotency_key: key,
    deployment_id: key,
    template: { template_id: template.template_id, version: template.version, },
    replicas: 1,
    data_class: template.data_policy.classification,
    lease_duration_ms: 86400000L,
    promote_when_ready: false,
    topology_profile: if template.runtime.supports_multi_node {
      Some(@contracts.cx7_pair_topology_profile)
    } else {
      None
    },
    target_node_id: None,
  }
}

///|
async fn ApiService::company_model_prepare(
  self : ApiService,
  service_id : String,
  request : CompanyModelPreparation,
  actor : String,
) -> @deployment.CompanyModelRollout {
  self.resource_mutex.acquire()
  defer self.resource_mutex.release()
  guard self.company_text_runtime_route is Some(_) &&
    self.deployment_store is Some(store) &&
    store.service(service_id) is Some(service) &&
    service.reserves_company_node() &&
    service.node_ids.contains(request.node_id) &&
    store.template(request.template) is Some(template) &&
    template.runtime.supports_multi_node == (request.peer_node_id is Some(_)) &&
    request.peer_node_id.map_or(true, id => {
      id != request.node_id && service.node_ids.contains(id)
    }) &&
    template.capability == TextGenerate &&
    self.company_alias_approved(
      template.model_selector,
      template.artifact.digest,
    ) &&
    !self.is_hosted_model(template.model_selector) else {
    raise Failure("company node or text template unavailable")
  }
  let now = @async.now()
  let previous = store.company_model_rollout(service_id)
  let rollout = previous.unwrap_or({
    service_id,
    active: None,
    candidate: None,
    retiring: None,
    restore_requested_unix_ms: None,
    cutover: None,
  })
  guard rollout.retiring is None && rollout.restore_requested_unix_ms is None else {
    raise Failure("previous model is stopping")
  }
  let identity = match rollout.candidate {
    Some(candidate) if candidate.node_id == request.node_id &&
      candidate.peer.map(peer => peer.node_id) == request.peer_node_id &&
      candidate.template == request.template => {
      if self.store.assignment(candidate.assignment_id) is Some(_) {
        return rollout
      }
      candidate.created_unix_ms
    }
    Some(_) => raise Failure("a candidate is already staged")
    None => now
  }
  let suffix = provider_request_digest(
    service_id,
    request.peer_node_id.map_or("", id => id + "/") +
    "\{request.node_id}:\{request.template.template_id}:\{request.template.version}:\{identity}",
  )
  let key = "company-\{suffix[0:32]}"
  let intent = company_model_intent(template, key)
  let context = self.planning_evidence(now)
  let ids = [request.node_id]
  if request.peer_node_id is Some(id) {
    ids.push(id)
  }
  let beats = self.store.heartbeats().filter(h => ids.contains(h.node_id))
  guard beats.length() == ids.length() else {
    fail("company node heartbeat unavailable")
  }
  let samples = self.telemetry.map_or([], telemetry => {
    telemetry.snapshot().samples
  })
  let timing = self.global_settings.control_timing
  let nodes = beats.map(beat => {
    management_node(
      beat,
      now,
      timing.heartbeat_timeout_ms,
      observed_available_memory_mib=observed_available_memory_mib(
        samples,
        beat.node_id,
        now,
        timing.heartbeat_timeout_ms,
      ),
    )
  })
  let plan = @deployment.preflight([template], intent, { ..context, nodes, })
  let generation = beats.fold(init=0L, (n, beat) => {
      n.max(beat.observed_generation)
    }) +
    1L
  let assignments = @deployment.desired_assignments(
    plan,
    self.store.controller_epoch(),
    generation,
    now,
  )
  guard assignments.map(a => a.node_id) == ids else {
    raise Failure("company model placement unavailable")
  }
  let assignment = assignments[0]
  let peer = assignments.get(1)
  let claim : @deployment.ModelServiceInstance = {
    service_id: assignment.assignment_id,
    model_alias: template.model_selector,
    artifact_digest: template.artifact.digest,
    owner: service.owner,
    node_ids: [assignment.node_id],
    runtime_kind: NodeAssignment,
    binding_ref: assignment.assignment_id,
    exclusive: true,
    generation,
    desired_running: true,
    observed: Unknown,
    updated_unix_ms: now,
  }
  if service.desired_running &&
    service.observed == Stopped &&
    self.observe_service_binding(service.runtime_kind, service.binding_ref) ==
    "Stopped" {
    // Confirm an out-of-band stop before clearing the stale legacy intent.
    let stopped = store.set_service_desired(
      service_id,
      service.generation,
      false,
      now,
    )
    store.observe_service(service_id, stopped.generation, Stopped, now)
    self.operator_audit_as(
      actor,
      "company-model.confirm-previous-stop",
      service_id,
      "\{service_id}:confirmed-stopped:\{now}",
    )
  }
  self.check_service_resources(claim)
  if peer is Some(worker) {
    self.check_service_resources({
      ..claim,
      service_id: worker.assignment_id,
      node_ids: [worker.node_id],
      binding_ref: worker.assignment_id,
    })
  }
  let next = {
    ..rollout,
    candidate: Some({
      peer: peer.map(worker => {
        node_id: worker.node_id,
        assignment_id: worker.assignment_id,
      }),
      assignment_id: assignment.assignment_id,
      node_id: request.node_id,
      template: request.template,
      model_alias: template.model_selector,
      artifact_digest: template.artifact.digest,
      created_unix_ms: identity,
      verified_instance_id: None,
    }),
  }
  if previous != Some(next) {
    store.save_company_model_rollout(previous, next)
  }
  self.publish_planned_assignment_locked(
    assignment,
    actor~,
    peer?,
    fixed_company_service=service,
  )
  next
}

///|
fn ApiService::restorable_company_binding(
  self : ApiService,
  service : @deployment.ModelServiceInstance,
) -> Bool {
  service.reserves_company_node() &&
  self.runtime_controls.contains(service.binding_ref) &&
  self.external_text_route.map_or(false, route => {
    route.service_scope_matches(service) &&
    route.runtime.artifact_digest() == service.artifact_digest
  })
}

///|
async fn ApiService::request_company_model_restore(
  self : ApiService,
  service_id : String,
  expected_model : String,
  expected_revision : String,
  actor : String,
) -> Unit {
  self.resource_mutex.acquire()
  defer self.resource_mutex.release()
  guard self.deployment_store is Some(store) &&
    store.service(service_id) is Some(service) &&
    self.restorable_company_binding(service) &&
    store.company_model_rollout(service_id) is Some(rollout) else {
    fail("company binding unavailable")
  }
  if rollout.restore_requested_unix_ms is Some(_) &&
    rollout.retiring.map_or(false, revision => {
      revision.model_alias == expected_model &&
      company_release(revision.assignment_id) == expected_revision
    }) {
    return
  }
  guard rollout.active is Some(active) &&
    active.model_alias == expected_model &&
    company_release(active.assignment_id) == expected_revision &&
    rollout.candidate is None &&
    rollout.retiring is None else {
    fail("the serving revision changed")
  }
  let now = @async.now()
  store.save_company_model_rollout(Some(rollout), {
    ..rollout,
    active: None,
    retiring: Some(active),
    restore_requested_unix_ms: Some(now),
    cutover: None,
  })
  self.operator_audit_as(
    actor,
    "company-model.restore",
    service_id,
    "\{active.assignment_id}:restore:\{now}",
  )
}

///|
async fn ApiService::company_revision_route(
  self : ApiService,
  service : @deployment.ModelServiceInstance,
  revision : @deployment.CompanyModelRevision,
) -> (ExternalTextRoute, String)? {
  let now = @async.now()
  guard self.company_text_runtime_route is Some(policy) &&
    revision.owned_by(service) &&
    self.deployment_store is Some(store) &&
    store.service(revision.assignment_id) is Some(instance) &&
    instance.owner == service.owner &&
    instance.desired_running &&
    self.store.assignment(revision.assignment_id) is Some(assignment) &&
    assignment.controller_epoch == self.store.controller_epoch() &&
    assignment.node_id == revision.node_id &&
    assignment.artifact.digest == revision.artifact_digest else {
    return None
  }
  if revision.peer is Some(peer) {
    guard self.store.assignment(peer.assignment_id) is Some(other) &&
      store.service(peer.assignment_id) is Some(worker) &&
      worker.desired_running &&
      worker.owner == service.owner &&
      other.node_id == peer.node_id &&
      other.artifact == assignment.artifact &&
      other.deployment_id == assignment.deployment_id &&
      other.controller_epoch == assignment.controller_epoch &&
      other.generation == assignment.generation &&
      other.lease_expires_unix_ms > now &&
      assignment.lease_expires_unix_ms > now &&
      assignment.group is Some({ rank: 0, group_id, world_size: 2, .. }) &&
      other.group is Some({ rank: 1, group_id: group, world_size: 2, .. }) &&
      group == group_id &&
      self.delivery_runtime_observed(other, now) else {
      return None
    }
  } else if assignment.group is Some(_) {
    return None
  }
  self.attested_text_assignment_route(
    policy,
    assignment,
    service.owner.tenant_ref,
    revision.model_alias,
    now,
  )
}

///|
async fn ApiService::attested_text_assignment_route(
  self : ApiService,
  policy : @contracts.RuntimeRoutePolicy,
  assignment : @contracts.DesiredAssignment,
  tenant_ref : String,
  model : String,
  now : Int64,
) -> (ExternalTextRoute, String)? {
  guard self.registry is Some(registry) &&
    registry.deployment_allowed(assignment.artifact.digest, assignment.runtime) &&
    self.delivery_runtime_observed(assignment, now) &&
    self.store
    .heartbeats()
    .iter()
    .find_first(beat => beat.node_id == assignment.node_id)
    is Some(heartbeat) &&
    heartbeat.runtime_endpoints
    .unwrap_or([])
    .iter()
    .find_first(endpoint => {
      endpoint.matches(assignment, now) && policy.allows(endpoint)
    })
    is Some(endpoint) else {
    return None
  }
  let (adapter, origin) = if assignment.runtime.name == "lunaflux" {
    guard self.runtime.matches_lunaflux_endpoint(endpoint) &&
      self.runtime.allows_managed_assignment(
        assignment,
        model,
        heartbeat,
        self.store.controller_epoch(),
      ) else {
      return None
    }
    (self.runtime, "https://\{endpoint.address}:\{endpoint.port}")
  } else {
    if self.runtime.uses_signed_lunaflux() {
      return None
    }
    (
      @runtimes.OpenAiTextRuntime::attested_chat(
        policy, endpoint, assignment, model, now,
      ),
      "http://\{endpoint.address}:\{endpoint.port}",
    )
  }
  Some(
    (
      {
        model_alias: model,
        tenant_ref,
        node_id: assignment.node_id,
        origin,
        served_model: model,
        credential: "",
        runtime: adapter,
        assignment_backed: true,
        revision: Some(company_release(assignment.assignment_id)),
      },
      endpoint.instance_id,
    ),
  )
}

///|
async fn ApiService::company_alias_approved(
  self : ApiService,
  selector : String,
  digest : String,
) -> Bool {
  guard self.registry is Some(registry) else { return false }
  let snapshot = registry.snapshot()
  guard snapshot.aliases.iter().find_first(value => value.name == selector)
    is Some(selected) else {
    return false
  }
  snapshot.models.any(model => {
    model.state == Approved &&
    model.artifact.digest == digest &&
    model.model_id == selected.model_id &&
    model.version == selected.version
  })
}

///|
async fn ApiService::reconcile_company_model_assignment(
  self : ApiService,
  service : @deployment.ModelServiceInstance,
  revision : @deployment.CompanyModelRevision,
  active : Bool,
) -> Unit {
  guard self.store.assignment(revision.assignment_id) is Some(current) else {
    return
  }
  let now = @async.now()
  let epoch = self.store.controller_epoch()
  let second = if revision.peer is Some(peer) {
    guard self.store.assignment(peer.assignment_id) is Some(worker) &&
      worker.deployment_id == current.deployment_id &&
      worker.node_id == peer.node_id else {
      return
    }
    Some(worker)
  } else {
    None
  }
  let renew = active && current.lease_expires_unix_ms <= now + 3600000L
  let observed_generation = self.store
    .heartbeats()
    .filter(beat => {
      beat.node_id == current.node_id ||
      second.map_or(false, other => other.node_id == beat.node_id)
    })
    .fold(init=0L, (n, beat) => n.max(beat.observed_generation))
  guard current.controller_epoch != epoch ||
    current.generation < observed_generation ||
    renew else {
    return
  }
  let expires = if renew {
    now + 2592000000L
  } else {
    current.lease_expires_unix_ms
  }
  guard expires > now else { return }
  let next = {
    ..current,
    controller_epoch: epoch,
    generation: current.generation.max(observed_generation) + 1L,
    lease_expires_unix_ms: expires,
    signature: "",
  }
  self.publish_planned_assignment_locked(
    next,
    fixed_company_service=service,
    peer?=second.map(worker => {
      ..worker,
      controller_epoch: epoch,
      generation: next.generation,
      lease_expires_unix_ms: expires,
      signature: "",
    }),
  )
}

///|
async fn ApiService::retire_company_revision(
  self : ApiService,
  revision : @deployment.CompanyModelRevision,
) -> Unit {
  let mut present = false
  for id in revision.assignment_ids() {
    self.retire_assignment_service(id)
    if self.store.assignment(id) is Some(_) {
      present = true
    }
  }
  guard present else { return }
  self.with_audit_lock(() => {
    let id = revision.assignment_id
    let now = @async.now()
    let event = self.next_audit(
      "management-plane",
      "assignment.stop",
      id,
      "desired",
      "stopped",
      "accepted",
      "assignment-stop:\{id}:\{now}",
      now,
    )
    ignore(
      self.store.commit_assignment_removal(
        id,
        event,
        peer_id?=revision.peer.map(worker => worker.assignment_id),
      ),
    )
  })
}

///|
async fn ApiService::company_revision_stopped(
  self : ApiService,
  store : @deployment_store.FileDeploymentStore,
  revision : @deployment.CompanyModelRevision,
) -> Bool {
  for id in revision.assignment_ids() {
    guard self.store.assignment(id) is None &&
      store.service(id)
      is Some({ desired_running: false, observed: Stopped, .. }) else {
      return false
    }
  }
  true
}

///|
async fn ApiService::company_model_verify(
  self : ApiService,
  service : @deployment.ModelServiceInstance,
  candidate : @deployment.CompanyModelRevision,
  template : @deployment.ModelServiceTemplate,
) -> String {
  guard self.company_revision_route(service, candidate)
    is Some((route, instance_id)) &&
    self.external_route_observation(route).0 else {
    raise Failure("candidate is not ready")
  }
  let now = @async.now()
  let request : @contracts.WorkloadEnvelope = {
    version: @contracts.contract_version,
    idempotency_key: "\{candidate.assignment_id}-verify-\{now}",
    workload_id: "\{candidate.assignment_id}-verify",
    tenant_ref: service.owner.tenant_ref,
    credential_scope: "company-model-verification",
    capability: TextGenerate,
    model_selector: candidate.model_alias,
    payload: { "input": Json(verification_prompt), "temperature": 0 },
    data_policy: template.data_policy,
    deadline_unix_ms: now + 30000L,
    priority: Background,
    latency_class: Standard,
    resource_ceiling: {
      max_input_units: 128,
      max_output_units: 256,
      max_runtime_ms: 30000L,
      max_accelerator_memory_mib: template.resources.accelerator_memory_mib,
    },
    stream: false,
    output_format: "text",
    trace_token: candidate.assignment_id,
  }
  let node = if route.runtime.uses_direct_node_routing() {
    route.node_id
  } else {
    ""
  }
  let result = @async.with_timeout(30000, () => {
    route.runtime.invoke_at(request, node)
  })
  guard result.artifact_digest == candidate.artifact_digest &&
    verified_candidate_output(result.output) else {
    raise Failure("candidate answer incomplete or incorrect")
  }
  instance_id
}

///|
async fn ApiService::company_model_action(
  self : ApiService,
  service_id : String,
  action : String,
  body : String,
  actor : String,
) -> Unit {
  if action == "prepare" {
    let request : CompanyModelPreparation = @json.from_json(@json.parse(body))
    ignore(self.company_model_prepare(service_id, request, actor))
    return
  }
  guard self.deployment_store is Some(store) &&
    store.service(service_id) is Some(service) &&
    service.reserves_company_node() &&
    store.company_model_rollout(service_id) is Some(rollout) &&
    rollout.candidate is Some(candidate) else {
    raise Failure("no candidate")
  }
  // Bind every mutation to the candidate the administrator actually saw.
  guard @json.parse(body) is { "candidate_ref": String(expected), .. } &&
    expected == company_candidate_ref(service_id, candidate) else {
    raise Failure("candidate changed")
  }
  let proof = if action == "verify" {
    guard store.template(candidate.template) is Some(template) else {
      raise Failure("candidate template unavailable")
    }
    Some(self.company_model_verify(service, candidate, template))
  } else {
    candidate.verified_instance_id
  }
  self.resource_mutex.acquire()
  defer self.resource_mutex.release()
  guard store.company_model_rollout(service_id) == Some(rollout) else {
    raise Failure("candidate changed")
  }
  let next = match action {
    "verify" | "promote" => {
      guard proof is Some(instance_id) &&
        self.company_revision_route(service, candidate) is Some((_, current)) &&
        current == instance_id else {
        raise Failure("candidate instance has not passed inference")
      }
      if action == "verify" {
        {
          ..rollout,
          candidate: Some({ ..candidate, verified_instance_id: proof, }),
        }
      } else {
        {
          ..rollout,
          active: Some(candidate),
          candidate: None,
          retiring: rollout.active,
          cutover: Some({
            previous_model: rollout.active.map_or(service.model_alias, prior => {
              prior.model_alias
            }),
            model: candidate.model_alias,
            revision: company_release(candidate.assignment_id),
            started_unix_ms: @async.now(),
          }),
        }
      }
    }
    "discard" => {
      self.retire_company_revision(candidate)
      { ..rollout, candidate: None, }
    }
    _ => raise Failure("unknown candidate action")
  }
  store.save_company_model_rollout(Some(rollout), next)
  self.operator_audit_as(
    actor,
    "company-model." + action,
    service_id,
    "\{candidate.assignment_id}:\{action}:\{@async.now()}",
  )
}

///|
async fn ApiService::company_rollout_view(
  self : ApiService,
  service : @deployment.ModelServiceInstance,
  store : @deployment_store.FileDeploymentStore,
  include_impact~ : Bool = true,
) -> Json {
  let rollout = store.company_model_rollout(service.service_id)
  let candidate = rollout.bind(value => value.candidate)
  let active = rollout.bind(value => value.active)
  let candidate_state = match candidate {
    Some(revision) =>
      match self.company_revision_route(service, revision) {
        Some((_, instance_id)) if revision.verified_instance_id ==
          Some(instance_id) => "Verified"
        Some(_) => "ReadyForTest"
        None =>
          if @async.now() - revision.created_unix_ms >
            model_service_progress_window_ms {
            "Delayed"
          } else {
            "Starting"
          }
      }
    None => "Empty"
  }
  let templates = []
  let catalog = if candidate is None { store.templates() } else { [] }
  for template in catalog {
    if template.capability == TextGenerate &&
      self.company_alias_approved(
        template.model_selector,
        template.artifact.digest,
      ) &&
      !self.is_hosted_model(template.model_selector) {
      templates.push(template)
    }
  }
  let claims = store.services()
  let previews = if templates.is_empty() {
    Map([])
  } else {
    self.company_placement_previews(service, templates, claims)
  }
  let occupied = service.node_ids.filter(node => {
    claims.any(current => {
      current.holds_resources() && current.node_ids.contains(node)
    })
  })
  let active_model = active.map_or(service.model_alias, revision => {
    revision.model_alias
  })
  let impact = if !include_impact {
    ({} : Json)
  } else {
    match candidate {
      Some(revision) if candidate_state == "Verified" =>
        self.company_impact(service, active_model, [revision.model_alias])
      Some(_) => ({} : Json)
      None =>
        self.company_impact(
          service,
          active_model,
          templates.map(t => t.model_selector),
        )
    }
  }
  let recovery = if include_impact &&
    candidate is None &&
    rollout is Some({ cutover: Some(change), .. }) {
    self.company_recovery(service, change)
  } else {
    None
  }
  let view : Json = {
    "impact": impact,
    "service_id": Json(service.service_id),
    "node_ids": Json(service.node_ids),
    "occupied": Json(occupied),
    "retiring": Json(
      rollout.map_or(false, current => {
        current.retiring is Some(_) ||
        current.restore_requested_unix_ms is Some(_)
      }),
    ),
    "can_restore": Json(self.restorable_company_binding(service)),
    "active_model": Json(active_model),
    "candidate": candidate.map_or(Json::null(), revision => {
      let details : Map[String, Json] = {
        "candidate_ref": Json(
          company_candidate_ref(service.service_id, revision),
        ),
        "model_alias": Json(revision.model_alias),
        "node_id": Json(revision.node_id),
        "created_unix_ms": Json(revision.created_unix_ms),
      }
      if revision.peer is Some(peer) {
        details["peer_node_id"] = Json(peer.node_id)
      }
      Json::object(details)
    }),
    "candidate_state": Json(candidate_state),
    "templates": Json(
      templates.map(template => {
        (
          {
            "template_id": Json(template.template_id),
            "version": Json(template.version),
            "model_alias": Json(template.model_selector),
            "targets": Json(
              previews
              .get((template.template_id, template.version))
              .unwrap_or([]),
            ),
            "memory_mib": Json(template.resources.accelerator_memory_mib),
            "artifact_bytes": Json(template.artifact.size_bytes),
          } : Json)
      }),
    ),
  }
  if view is Object(fields) && recovery is Some(summary) {
    fields["recovery"] = summary
  }
  view
}

///|
async fn ApiService::company_active_models(
  self : ApiService,
  tenant_ref : String,
  organization_id : String,
) -> Array[(@deployment.ModelServiceInstance, @deployment.CompanyModelRevision)] {
  let models = []
  guard tenant_ref != "" &&
    organization_id != "" &&
    self.deployment_store is Some(store) else {
    return models
  }
  for rollout in store.company_model_rollouts() {
    if rollout.active is Some(revision) &&
      store.service(rollout.service_id) is Some(service) &&
      service.reserves_company_node() &&
      service.owner.tenant_ref == tenant_ref &&
      service.owner.organization_id == organization_id {
      models.push((service, revision))
    }
  }
  models
}

///|
fn company_candidate_ref(
  service_id : String,
  candidate : @deployment.CompanyModelRevision,
) -> String {
  provider_request_digest(service_id, candidate.assignment_id)
}
