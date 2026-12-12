///|
async fn ApiService::personal_event_trial_usage(
  self : ApiService,
  authority : @access.ApiAuthorization,
  model : String,
) -> Bool {
  guard self.account_store is Some(accounts) else { return false }
  accounts.snapshot().trials
  .unwrap_or([])
  .any(t => {
    t.event_id is Some(_) &&
    t.tenant_ref == authority.tenant_ref &&
    t.organization_id == authority.organization_id &&
    t.project_id == authority.project_id &&
    t.allowed_models.contains(model)
  })
}

///|
async fn ApiService::commercial_project_exists(
  self : ApiService,
  organization_id : String,
  project_id : String,
) -> Bool {
  self.commercial_mutex.acquire()
  defer self.commercial_mutex.release()
  let exists = self.commercial_store.project_for_organization(
      organization_id, project_id,
    )
    is Some(_)
  exists
}

///|
/// Validates commercial attribution before runtime capacity is consumed. Test
/// and development services without PostgreSQL keep the existing free/local
/// behavior; production persistence fails closed when attribution is absent.
async fn ApiService::inference_billing_preflight(
  self : ApiService,
  authority : @access.ApiAuthorization,
  model_selector : String,
  now_unix_ms : Int64,
) -> HttpReply? {
  guard self.management_database is Some(_) else { return None }
  let (dedicated_order, binding_error) = self.dedicated_order_binding(
    authority,
    None,
    now_unix_ms,
  )
  if binding_error is Some(reply) {
    return Some(reply)
  }
  if !self.commercial_project_exists(
      authority.organization_id,
      authority.project_id,
    ) {
    return Some(
      api_error(
        409, "CommercialAttributionRequired", "the API credential is not bound to an active commercial project",
        false,
      ),
    )
  }
  let shared_trial = self.shared_trial_authorized_key(authority, model_selector)
  if shared_trial is Some(offering) &&
    !self.shared_trial_node_online(offering.node_id, now_unix_ms) {
    return Some(
      api_error(
        503, "SharedTrialUnavailable", "the shared trial machine is not online in the trial pool",
        true,
      ),
    )
  }
  // Dedicated capacity was prepaid by the machine order. It still emits
  // usage evidence below, but does not require or consume a shared-MaaS rate.
  if dedicated_order is Some(_) ||
    shared_trial is Some(_) ||
    self.personal_event_trial_usage(authority, model_selector) {
    return None
  }
  guard self.inference_rate_card is Some(rate) else {
    return Some(
      api_error(
        503, "InferenceRatingUnavailable", "the production inference rate card is not configured",
        true,
      ),
    )
  }
  if now_unix_ms < rate.effective_from_unix_ms ||
    now_unix_ms >= rate.effective_until_unix_ms {
    return Some(
      api_error(
        503, "InferenceRatingUnavailable", "the production inference rate card is not currently effective",
        true,
      ),
    )
  }
  None
}

///|
/// Keep the ledger writer and the recent-call lookup on the same identity.
fn inference_charge_identity(
  workload_id : String,
  organization : String,
  project : String,
) -> String {
  digest_hex(
    "lunanexa.inference-charge.v1|\{workload_id}|\{organization}|\{project}",
  )
}

///|
/// Derive the usage observation and rated ledger charge from a durable
/// receipt so replay after PostgreSQL recovery cannot charge twice.
async fn ApiService::record_inference_charge(
  self : ApiService,
  request : @contracts.WorkloadEnvelope,
  response : @contracts.WorkloadResponse,
  authority : @access.ApiAuthorization,
) -> Unit {
  guard self.management_database is Some(database) else { return }
  let now = @async.now()
  let (dedicated_order, binding_error) = self.dedicated_order_binding(
    authority,
    Some(request.model_selector),
    now,
  )
  if binding_error is Some(_) {
    raise Failure::Failure("dedicated machine order is not active")
  }
  let prepaid_dedicated = dedicated_order is Some(_)
  let shared_trial = self.shared_trial_authorized_key(
    authority,
    request.model_selector,
  )
  if shared_trial is Some(offering) &&
    response.execution_node_id != Some(offering.node_id) {
    raise Failure::Failure(
      "shared trial workload was not executed on its trial node",
    )
  }
  let rate = if prepaid_dedicated ||
    shared_trial is Some(_) ||
    self.personal_event_trial_usage(authority, request.model_selector) {
    None
  } else {
    match self.inference_rate_card {
      Some(value) => Some(value)
      None =>
        raise Failure::Failure("production inference rate card is unavailable")
    }
  }
  guard response.execution_node_id is Some(node_id) else {
    raise Failure::Failure("workload receipt has no execution node")
  }
  let started = response.timing.started_unix_ms
  let ended = response.timing.completed_unix_ms.max(started + 1L)
  let quantity = (response.usage.accelerator_ms.max(1L) + 999L) / 1000L
  let workload_id = response.workload_id
  let identity = inference_charge_identity(
    workload_id,
    authority.organization_id,
    authority.project_id,
  )
  let event_id = "usage-\{identity[:32]}"
  let entry_id = "charge-\{identity[32:]}"
  let observation : @commercial.UsageObservation = {
    event_id,
    organization_id: authority.organization_id,
    project_id: authority.project_id,
    actor_ref: authority.subject_ref,
    workload_id,
    node_id,
    lease_epoch: 0L,
    meter: "accelerator-second",
    quantity,
    unit: "second",
    started_unix_ms: started,
    ended_unix_ms: ended,
    observed_unix_ms: ended,
  }
  self.commercial_mutex.acquire()
  defer self.commercial_mutex.release()
  let before = self.commercial_store.durable_snapshot()
  errdefer ignore(self.commercial_store.replace_from_durable_snapshot(before))
  ignore(self.commercial_store.ingest_usage(observation))
  let entry = match rate {
    Some(value) =>
      Some(self.commercial_store.rate_usage(event_id, entry_id, value, ended).0)
    None => None
  }
  // Preserve durable completion without resending unchanged business and
  // integration histories. The measured A/B/A loop supports the smaller write,
  // but it does not eliminate controller admission or long-tail latency.
  database.commit_inference_usage(
    @commercial.snapshot_schema_version,
    Json(observation).stringify(),
    entry.map(value => Json(value).stringify()),
  )
}

///|
async fn ApiService::bill_or_retry_reply(
  self : ApiService,
  request : @contracts.WorkloadEnvelope,
  response : @contracts.WorkloadResponse,
  authority : @access.ApiAuthorization,
) -> HttpReply? {
  try {
    if self.is_hosted_model(request.model_selector) {
      let record = self.store.idempotent_record(
        self.workload_result_key(request),
      )
      guard record is Some({ hosted_terms: Some(terms), .. }) &&
        terms.model_alias == request.model_selector else {
        raise Failure("hosted API charge terms are missing")
      }
      self.record_hosted_api_charge(response, authority, terms)
    } else {
      self.record_inference_charge(request, response, authority)
    }
  } catch {
    _ =>
      return Some(
        api_error(
          503, "InferenceUsagePersistenceFailed", "the workload receipt is durable but its commercial charge is pending; retry with the same idempotency key",
          true,
        ),
      )
  }
  None
}
