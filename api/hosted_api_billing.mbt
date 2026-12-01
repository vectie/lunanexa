///|
fn hosted_charge_ids(
  response : @contracts.WorkloadResponse,
  terms : @store.HostedApiChargeTerms,
) -> (String, String) {
  let identity = digest_hex(
    "lunanexa.hosted-api-charge.v1|\{response.workload_id}|\{terms.organization_id}|\{terms.project_id}",
  )
  ("usage-\{identity[:32]}", "charge-\{identity[32:]}")
}

///|
/// Commit the accepted offer's fixed price for one successful, durable receipt.
/// A replay uses the receipt's identity and pinned terms even after a price change.
async fn ApiService::record_hosted_api_charge(
  self : ApiService,
  response : @contracts.WorkloadResponse,
  authority : @access.ApiAuthorization,
  terms : @store.HostedApiChargeTerms,
) -> Unit {
  guard terms.organization_id == authority.organization_id &&
    terms.project_id == authority.project_id &&
    terms.subject_ref.map_or(true, subject => subject == authority.subject_ref) else {
    raise Failure("hosted API receipt does not match its billing authority")
  }
  self.apply_hosted_api_charge(response, authority.subject_ref, terms)
}

///|
async fn ApiService::apply_hosted_api_charge(
  self : ApiService,
  response : @contracts.WorkloadResponse,
  subject_ref : String,
  terms : @store.HostedApiChargeTerms,
) -> Unit {
  if response.state != Succeeded || response.error is Some(_) {
    return
  }
  guard self.management_database is Some(database) else {
    raise Failure("hosted API commercial persistence is unavailable")
  }
  let accepted = response.timing.accepted_unix_ms
  guard @contracts.valid_identifier(terms.model_alias) &&
    terms.price_minor_units > 0L &&
    response.execution_node_id is None &&
    accepted >= terms.effective_from_unix_ms &&
    accepted < terms.effective_until_unix_ms &&
    response.timing.completed_unix_ms >= accepted else {
    raise Failure("hosted API receipt does not match its commercial terms")
  }
  let (event_id, entry_id) = hosted_charge_ids(response, terms)
  let rate : @commercial.RateCard = {
    rate_card_id: terms.offer_id,
    version: terms.offer_version,
    meter: @commercial.HOSTED_API_REQUEST_METER,
    unit: "request",
    unit_price: @commercial.money(
      terms.price_minor_units,
      terms.currency,
      terms.scale,
    ),
    effective_from_unix_ms: terms.effective_from_unix_ms,
    effective_until_unix_ms: terms.effective_until_unix_ms,
  }
  // The price applies at acceptance, even if a successful stream completes
  // after that offer's validity window. The receipt sets the observation time.
  let observed = response.timing.completed_unix_ms.max(accepted + 1L)
  let observation : @commercial.UsageObservation = {
    event_id,
    organization_id: terms.organization_id,
    project_id: terms.project_id,
    actor_ref: subject_ref,
    workload_id: response.workload_id,
    node_id: "",
    lease_epoch: 0L,
    meter: rate.meter,
    quantity: 1L,
    unit: rate.unit,
    started_unix_ms: accepted,
    ended_unix_ms: accepted + 1L,
    observed_unix_ms: observed,
  }
  self.commercial_mutex.acquire()
  defer self.commercial_mutex.release()
  let before = self.commercial_store.durable_snapshot()
  errdefer ignore(self.commercial_store.replace_from_durable_snapshot(before))
  ignore(self.commercial_store.ingest_usage(observation))
  let (entry, _) = self.commercial_store.rate_usage(
    event_id, entry_id, rate, observed,
  )
  database.commit_inference_usage(
    @commercial.snapshot_schema_version,
    observation.to_json().stringify(),
    Some(entry.to_json().stringify()),
  )
  // Keep the request identity until its handler releases it. Durable usage now
  // accounts for the request, even while a client is still reading its response.
  if self.hosted_api is Some(serving) &&
    serving.pending.get(response.workload_id) is Some(execution) &&
    execution.terms == terms {
    execution.billed = true
  }
  ignore(self.pending_hosted_charges.remove(response.workload_id))
}

///|
fn ApiService::retain_unrated_hosted_receipt(
  self : ApiService,
  record : @store.WorkloadResultRecord,
) -> Unit {
  guard record.hosted_terms is Some(terms) else { return }
  let (_, entry_id) = hosted_charge_ids(record.response, terms)
  if !self.commercial_store.has_ledger_entry(entry_id) {
    self.pending_hosted_charges[record.response.workload_id] = record
  }
}

///|
/// Load reservations before serving requests, including when an offer is removed.
pub async fn ApiService::restore_hosted_billing(self : ApiService) -> Unit {
  guard self.management_database is Some(_) else { return }
  let records = self.store.hosted_charge_receipts()
  self.commercial_mutex.acquire()
  defer self.commercial_mutex.release()
  records.each(record => self.retain_unrated_hosted_receipt(record))
}

///|
async fn ApiService::reconcile_hosted_billing(self : ApiService) -> Unit {
  let queued = {
    self.commercial_mutex.acquire()
    defer self.commercial_mutex.release()
    self.pending_hosted_charges.values().to_array()
  }
  for record in queued {
    guard record.hosted_terms is Some(terms) &&
      terms.subject_ref is Some(subject_ref) else {
      continue
    }
    self.apply_hosted_api_charge(record.response, subject_ref, terms) catch {
      _ => ()
    }
  }
}

///|
pub async fn ApiService::run_hosted_billing_forever(self : ApiService) -> Unit {
  if self.reconciliation_only ||
    (self.hosted_api is None && self.pending_hosted_charges.is_empty()) {
    return
  }
  while true {
    self.reconcile_hosted_billing()
    @async.sleep(30000)
  }
}
