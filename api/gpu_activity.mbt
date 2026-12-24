///|
/// Only the operator projection reads these snapshots. The identities come
/// from the deployment, never from an HTTP parameter or an agent-supplied path.
fn gpu_sources() -> Array[(String, String)] {
  guard @env.get_env_var("LUNANEXA_GPU_REPORT_DIR") is Some(root) &&
    root.has_prefix("/") &&
    @env.get_env_var("LUNANEXA_GPU_NODES") is Some(ids) else {
    return []
  }
  [
    for id in ids.split(",") if @gpu.identifier(id.to_owned()) => {
      (id.to_owned(), "\{root}/\{id}.json")
    }
  ]
}

///|
async fn gpu_frame(
  node : String,
  path : String,
  now : Int64,
) -> @gpu.Frame? noraise {
  try {
    let text = @fs.read_file(path).text()
    guard text.length() <= 64000 else { return None }
    let frame : @gpu.Frame = @json.from_json(@json.parse(text))
    if frame.valid(node, now) {
      Some(frame)
    } else {
      None
    }
  } catch {
    _ => None
  }
}

///|
async fn gpu_leaders(
  now : Int64,
) -> Map[String, @operator_read.GpuLeader] noraise {
  let result : Map[String, @operator_read.GpuLeader] = Map([])
  for source in gpu_sources() {
    let (node, path) = source
    result[node] = match gpu_frame(node, path, now) {
      Some(frame) if frame.healthy =>
        { service: frame.leader, memory_mib: frame.mib, available: true, }
      _ => { service: "", memory_mib: -1, available: false, }
    }
  }
  result
}

///|
/// Warning + PlatformOperators maps to InApp only. Never select an
/// escalation channel, even for loss of monitoring. Acknowledgements and
/// operator resolutions survive repeated samples and controller restarts.
async fn report_gpu_event(
  store : @notification_store.NotificationStore,
  node : String,
  finding : @gpu.Finding,
  now : Int64,
) -> Unit {
  let id = "gpu-\{node}-\{finding.key}"
  if store.record(id) is Some(_) {
    return
  }
  let code = if finding.reason == "Changed" {
    "GpuExecutableChanged"
  } else if finding.reason == "Unverified" {
    "GpuClientUnverified"
  } else {
    "GpuNonServingProcess"
  }
  ignore(
    store.enqueue({
      version: @notifications.contract_version,
      notification_id: id,
      deduplication_key: id,
      source_receipt: id,
      topic: ClusterHealth,
      code,
      severity: Warning,
      audience: PlatformOperators,
      title_key: "alerts.\{code}.title",
      body_key: "alerts.\{code}.body",
      parameters: {
        "node_ref": node,
        "service": finding.service,
        "gpu_pid": finding.pid.to_string(),
        "memory_mib": finding.mib.to_string(),
        "observed_ms": finding.seen.to_string(),
      },
      created_unix_ms: now,
      expires_unix_ms: None,
    }),
  )
}

///|
async fn gpu_gap(
  store : @notification_store.NotificationStore,
  node : String,
  missing : Bool,
  now : Int64,
) -> Unit {
  let key = "gpu-offline-\{node}"
  match store.record_by_deduplication_key(key, PlatformOperators) {
    Some(r) if r.lifecycle != Resolved =>
      if !missing {
        ignore(
          store.resolve_operator({
            notification_id: r.event.notification_id,
            expected_generation: r.generation,
            actor_ref: "controller-reconciler",
            now_unix_ms: now,
          }),
        )
      }
    _ if missing => {
      let id = "\{key}-\{now}"
      ignore(
        store.enqueue({
          version: @notifications.contract_version,
          notification_id: id,
          deduplication_key: key,
          source_receipt: id,
          topic: ClusterHealth,
          code: "GpuMonitorUnavailable",
          severity: Warning,
          audience: PlatformOperators,
          title_key: "alerts.GpuMonitorUnavailable.title",
          body_key: "alerts.GpuMonitorUnavailable.body",
          parameters: { "node_ref": node },
          created_unix_ms: now,
          expires_unix_ms: None,
        }),
      )
    }
    _ => ()
  }
}

///|
/// Reuse the authenticated cluster poll. The full alert inbox has unrelated
/// history and refreshes health checks, so only read it when GPU events change.
async fn gpu_alert_revision(
  store : @notification_store.NotificationStore,
  now : Int64,
) -> String? noraise {
  try {
    let versions = [
      for r in store.records_for_operators(now) if r.event.code.has_prefix(
        "Gpu",
      ) => "\{r.event.notification_id}:\{r.generation}"
    ]
    if versions.is_empty() {
      None
    } else {
      Some(digest_hex(versions.join(",")))
    }
  } catch {
    _ => None
  }
}

///|
/// No browser needs to be open for a finding to be recorded.
async fn ApiService::run_gpu_monitor(self : ApiService) -> Unit noraise {
  let sources = gpu_sources()
  guard !sources.is_empty() && self.notification_store is Some(store) else {
    return
  }
  let gaps : Map[String, Bool] = Map([])
  for ;; {
    for source in sources {
      let (node, path) = source
      let now = @async.now()
      let frame = gpu_frame(node, path, now)
      let missing = !(frame is Some({ healthy: true, .. }))
      if gaps.get(node) != Some(missing) {
        try {
          gpu_gap(store, node, missing, now)
          gaps[node] = missing
        } catch {
          _ => println("GPU monitor coverage notification pending: \{node}")
        }
      }
      if frame is Some(f) {
        for event in f.findings {
          report_gpu_event(store, node, event, now) catch {
            _ => println("GPU process notification pending: \{node}")
          }
        }
      }
    }
    @async.sleep(2000)
  }
}
