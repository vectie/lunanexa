///|
/// Qualify the dispatch state in the signed audit record. Keep the opaque
/// client receipt and the serialized workload contract unchanged.
fn DispatchEvidence::dispatch_state(
  self : DispatchEvidence,
  state : String,
) -> String {
  self.revision.map_or(state, tag => state + "@" + tag)
}

///|
fn restored_cutover(
  rollout : @deployment.CompanyModelRollout,
  service : @deployment.ModelServiceInstance,
) -> @deployment.CompanyCutover? {
  guard rollout.retiring is Some(previous) &&
    rollout.restore_requested_unix_ms is Some(started) else {
    return None
  }
  Some({
    previous_model: previous.model_alias,
    model: service.model_alias,
    revision: binding_release(service),
    started_unix_ms: started,
  })
}

///|
priv struct ReturnAttempt {
  mut first : Int64
  mut succeeded : Int64?
  mut missing : Bool
}

///|
fn recovery_summary(
  change : @deployment.CompanyCutover,
  org : String,
  nodes : Array[String],
  members : Map[(String, String), RecentIntegration],
  events : Array[@contracts.AuditEvent],
  keys : Array[@access.ApiCredentialView],
  usage : Map[String, @commercial.UsageObservation],
  now : Int64,
) -> Json {
  let end = (change.started_unix_ms + 86400000L).min(now)
  let subjects = Map([])
  for key in keys {
    if key.organization_id == Some(org) &&
      key.project_id is Some(project) &&
      members.contains((project, key.subject_ref)) &&
      key.model_sources.bind(pins => pins.get(change.model)) != Some("shared") {
      subjects["credential-scope:api-key:" + key.key_id] = (
        project,
        key.subject_ref,
      )
    }
  }
  let attempts : Map[(String, String), ReturnAttempt] = Map([])
  for event in events {
    guard event.timestamp_unix_ms >= change.started_unix_ms &&
      event.timestamp_unix_ms <= end &&
      event.target == change.model &&
      event.action.has_prefix("workload.") &&
      event.correlation_receipt.split(":").to_array() is [kind, id, _] &&
      id.has_prefix("openai-client-") &&
      subjects.get(event.actor) is Some(identity) else {
      continue
    }
    let revision = match event.prior_state.split("@").to_array() {
      [_, tag] => Some(tag.to_owned())
      _ => None
    }
    if revision is Some(value) && value != change.revision {
      continue
    }
    let item = usage.get(id.to_owned())
    if item is Some(record) &&
      (
        !nodes.contains(record.node_id) ||
        record.organization_id != org ||
        record.started_unix_ms < change.started_unix_ms
      ) {
      continue
    }
    let row = attempts.get_or_init(identity, () => {
      first: event.timestamp_unix_ms,
      succeeded: None,
      missing: false,
    })
    row.first = row.first.min(event.timestamp_unix_ms)
    if revision is None {
      row.missing = true
      continue
    }
    if successful_invocation(event, kind) {
      guard item is Some(record) &&
        record.meter == "accelerator-second" &&
        (record.project_id, record.actor_ref) == identity &&
        record.started_unix_ms <= event.timestamp_unix_ms else {
        row.missing = true
        continue
      }
      row.first = row.first.min(record.started_unix_ms)
      row.succeeded = Some(
        row.succeeded.unwrap_or(end).min(event.timestamp_unix_ms),
      )
    } else if !(event.action
      is ("workload.fail" | "workload.deadline" | "workload.cancel")) {
      row.missing = true
    }
  }
  let mut returned = 0
  let mut unknown = 0
  let mut elapsed = 0L
  for row in attempts.values() {
    if row.succeeded is Some(success) {
      returned += 1
      elapsed += success - row.first
    } else if row.missing {
      unknown += 1
    }
  }
  {
    "previous_model": Json(change.previous_model),
    "restored": Json(returned),
    "failed": Json(attempts.length() - returned - unknown),
    "unknown": Json(unknown),
    "idle": Json(members.length() - attempts.length()),
    "mean_ms": Json((elapsed / returned.max(1).to_int64()).to_int()),
    "complete": Json(end == change.started_unix_ms + 86400000L),
  }
}

///|
async fn ApiService::company_recovery(
  self : ApiService,
  service : @deployment.ModelServiceInstance,
  change : @deployment.CompanyCutover,
) -> Json? {
  guard self.access_store is Some(access) && self.management_database is Some(_) else {
    return None
  }
  let now = @async.now()
  let events = self.store.audit_events()
  let calls = recent_model_calls(
    events,
    change.previous_model,
    change.started_unix_ms - 1L,
  )
  guard !calls.is_empty() else { return None }
  let org = service.owner.organization_id
  let (members, usage) = {
    self.commercial_mutex.acquire()
    defer self.commercial_mutex.release()
    let members = recent_integrations(
      self.commercial_store.usage_observations(),
      org,
      service.node_ids,
      calls,
      change.started_unix_ms - 1L,
    )
    guard !members.is_empty() else { return None }
    let usage = connection_usage(
      self.commercial_store
      .usage_observations()
      .filter(item => {
        item.organization_id == org &&
        item.started_unix_ms >= change.started_unix_ms &&
        item.started_unix_ms <= change.started_unix_ms + 86400000L
      }),
    )
    (members, usage)
  }
  Some(
    recovery_summary(
      change,
      org,
      service.node_ids,
      members,
      events,
      access.views(),
      usage,
      now,
    ),
  )
}
