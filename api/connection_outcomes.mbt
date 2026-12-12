///|
/// Aggregate one observed connection per organization, subject and model. A key
/// rotation or a retried workload must not inflate the cohort.
priv struct ConnectionHistory {
  mut started : Int64
  mut first_success : Int64?
  successes : Array[Int64]
}

///|
fn connection_usage(
  observations : Iter[@commercial.UsageObservation],
) -> Map[String, @commercial.UsageObservation] {
  let usage : Map[String, @commercial.UsageObservation] = Map([])
  for item in observations {
    if item.workload_id.has_prefix("openai-client-") {
      usage[item.workload_id] = item
    }
  }
  usage
}

///|
async fn ApiService::connection_usage_snapshot(
  self : ApiService,
) -> Map[String, @commercial.UsageObservation] {
  self.commercial_mutex.acquire()
  defer self.commercial_mutex.release()
  connection_usage(self.commercial_store.usage_observations())
}

///|
fn successful_invocation(
  event : @contracts.AuditEvent,
  kind : StringView,
) -> Bool {
  kind == "workload" &&
  event.action is ("workload.invoke" | "workload.invoke.stream") &&
  event.next_state == "succeeded" &&
  event.result == "accepted"
}

///|
/// Audit acceptance alone does not prove completion. A successful invocation
/// needs its matching usage receipt, including for prepaid and zero-price work.
fn connection_outcomes(
  events : Array[@contracts.AuditEvent],
  keys : Array[@access.ApiCredentialView],
  usage : Map[String, @commercial.UsageObservation],
  now : Int64,
) -> Map[String, Int32] {
  let actors : Map[String, @access.ApiCredentialView] = Map([])
  for key in keys {
    actors["credential-scope:api-key:" + key.key_id] = key
  }
  let histories : Map[(String, String, String), ConnectionHistory] = Map([])
  let seen : Map[String, Unit] = Map([])
  for event in events {
    guard event.action
      is ("workload.invoke"
      | "workload.invoke.stream"
      | "workload.fail"
      | "workload.deadline"
      | "workload.cancel") &&
      event.timestamp_unix_ms > 0L &&
      event.timestamp_unix_ms <= now &&
      actors.get(event.actor) is Some(key) &&
      key.organization_id is Some(org) &&
      key.project_id is Some(project) &&
      event.correlation_receipt.split(":").to_array() is [kind, workload, _] &&
      workload.has_prefix("openai-client-") else {
      continue
    }
    let id = workload.to_owned()
    if seen.contains(id) {
      continue
    }
    seen[id] = ()
    let completed = event.timestamp_unix_ms
    let identity = (org, key.subject_ref, event.target)
    let history = match histories.get(identity) {
      Some(value) => value
      None => {
        let entry : ConnectionHistory = {
          started: completed,
          first_success: None,
          successes: [],
        }
        histories[identity] = entry
        entry
      }
    }
    history.started = history.started.min(completed)
    guard successful_invocation(event, kind) &&
      usage.get(id) is Some(item) &&
      item.organization_id == org &&
      item.project_id == project &&
      item.actor_ref == key.subject_ref &&
      item.started_unix_ms > 0L &&
      item.started_unix_ms <= completed else {
      continue
    }
    history.started = history.started.min(item.started_unix_ms)
    history.first_success = Some(
      history.first_success.unwrap_or(completed).min(completed),
    )
    history.successes.push(completed)
  }
  let day = 86400000L
  let week = 7L * day
  let local_day = (time : Int64) => (time + 28800000L) / day
  let mut successful = 0
  let mut eligible = 0
  let mut reused = 0
  let mut elapsed = 0L
  for history in histories.values() {
    guard history.first_success is Some(first) else { continue }
    successful += 1
    elapsed += first - history.started
    if now - first >= week {
      eligible += 1
      if history.successes.any(time => {
          time - first <= week && local_day(time) > local_day(first)
        }) {
        reused += 1
      }
    }
  }
  let result : Map[String, Int32] = {
    "connection_attempts": histories.length(),
    "connection_successes": successful,
    "eligible_7d": eligible,
    "reused_7d": reused,
  }
  if successful > 0 {
    let mean = elapsed / successful.to_int64()
    if mean <= 2147483647L {
      result["mean_first_success_ms"] = mean.to_int()
    } else {
      result["mean_first_success_days"] = (mean / day).to_int()
    }
  }
  result
}
