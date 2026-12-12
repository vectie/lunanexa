///|
/// A scoped hint, never an assertion about which app received the answer.
/// A probe uses a different workload namespace. No prompt, key material,
/// workload ID, node or tenant is added to the response.
#derive(ToJson)
priv struct RecentCompletion {
  revision : String
  completed_unix_ms : Int64
}

///|
fn recent_completions(
  keys : Array[@access.ApiCredentialView],
  events : Array[@contracts.AuditEvent],
  observations : Map[String, @commercial.UsageObservation],
  now : Int64,
) -> Map[String, Map[String, RecentCompletion]] {
  let actors = Map([])
  for key in keys {
    if key.revoked_unix_ms is None &&
      key.expires_unix_ms > now &&
      key.scopes.contains(Inference) {
      actors["credential-scope:api-key:" + key.key_id] = key
    }
  }
  let result : Map[String, Map[String, RecentCompletion]] = Map([])
  for event in events {
    guard actors.get(event.actor) is Some(key) &&
      key.organization_id is Some(org) &&
      key.project_id is Some(project) &&
      event.timestamp_unix_ms >= key.issued_unix_ms &&
      event.timestamp_unix_ms <= now &&
      key.allowed_models.contains(event.target) &&
      event.correlation_receipt.split(":").to_array() is [kind, workload, _] &&
      workload.has_prefix("openai-client-") &&
      successful_invocation(event, kind) &&
      event.prior_state.split("@").to_array() is [_, tag] &&
      tag.length() == 16 &&
      tag.all(ch => ch.is_ascii_hexdigit()) else {
      continue
    }
    let id = workload.to_owned()
    let hash = inference_charge_identity(id, org, project)
    guard observations.get("usage-\{hash[:32]}") is Some(row) &&
      row.workload_id == id &&
      row.actor_ref == key.subject_ref &&
      row.organization_id == org &&
      row.project_id == project &&
      row.meter == "accelerator-second" &&
      row.started_unix_ms >= key.issued_unix_ms &&
      row.started_unix_ms <= event.timestamp_unix_ms else {
      continue
    }
    let calls = result.get_or_init(key.key_id, () => Map([]))
    if calls
      .get(event.target)
      .map_or(true, prior => prior.completed_unix_ms < event.timestamp_unix_ms) {
      calls[event.target] = {
        revision: tag.to_owned(),
        completed_unix_ms: event.timestamp_unix_ms,
      }
    }
  }
  result
}

///|
/// One bounded audit read per key-list request and indexed usage lookups.
/// Release the billing lock before any other service or store access.
async fn ApiService::recent_key_calls(
  self : ApiService,
  keys : Array[@access.ApiCredentialView],
) -> Map[String, Map[String, RecentCompletion]] {
  guard !keys.is_empty() else { return Map([]) }
  let events = self.store.audit_events(limit=256)
  self.commercial_mutex.acquire()
  defer self.commercial_mutex.release()
  recent_completions(
    keys,
    events,
    self.commercial_store.observations,
    @async.now(),
  )
}

///|
fn metered_rate_hint(rate : @commercial.RateCard?, now : Int64) -> Json? {
  guard rate is Some(card) &&
    card.meter == "accelerator-second" &&
    card.unit == "second" &&
    card.effective_from_unix_ms <= now &&
    now < card.effective_until_unix_ms else {
    return None
  }
  Some({
    "price": card.unit_price.format(),
    "valid_until_unix_ms": card.effective_until_unix_ms.to_string(),
  })
}

///|
fn with_recent_calls(
  key : @access.ApiCredentialView,
  calls : Map[String, RecentCompletion]?,
  rate~ : Json? = None,
) -> Json {
  let body = key.to_json()
  if body is Object(fields) {
    if calls is Some(records) {
      fields["recent_calls"] = Json(records)
    }
    if rate is Some(value) &&
      key.scopes.contains(Inference) &&
      key.revoked_unix_ms is None {
      fields["standard_rate"] = value
    }
  }
  body
}
