///|
/// Commit the accepted offer's fixed price for one successful, durable receipt.
/// A replay uses the receipt's identity and pinned terms even after a price change.
async fn ApiService::record_hosted_api_charge(
  self : ApiService,
  response : @contracts.WorkloadResponse,
  authority : @access.ApiAuthorization,
  terms : @store.HostedApiChargeTerms,
) -> Unit {
  if response.state != Succeeded || response.error is Some(_) {
    return
  }
  guard self.management_database is Some(database) else {
    raise Failure("hosted API commercial persistence is unavailable")
  }
  let accepted = response.timing.accepted_unix_ms
  guard terms.organization_id == authority.organization_id &&
    terms.project_id == authority.project_id &&
    @contracts.valid_identifier(terms.model_alias) &&
    terms.price_minor_units > 0L &&
    response.execution_node_id is None &&
    accepted >= terms.effective_from_unix_ms &&
    accepted < terms.effective_until_unix_ms &&
    response.timing.completed_unix_ms >= accepted else {
    raise Failure("hosted API receipt does not match its commercial terms")
  }
  let identity = digest_hex(
    "lunanexa.hosted-api-charge.v1|\{response.workload_id}|\{authority.organization_id}|\{authority.project_id}",
  )
  let event_id = "usage-\{identity[:32]}"
  let entry_id = "charge-\{identity[32:]}"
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
    organization_id: authority.organization_id,
    project_id: authority.project_id,
    actor_ref: authority.subject_ref,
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
}
