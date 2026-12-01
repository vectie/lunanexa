///|
priv struct HostedApiExecution {
  runtime : @runtimes.OpenAiTextRuntime
  terms : @store.HostedApiChargeTerms
  admission : @commercial.AdmissionRequest
  mut billed : Bool
}

///|
fn ApiService::is_hosted_model(self : ApiService, model_alias : String) -> Bool {
  self.hosted_api.map_or(false, serving => {
    serving.catalog.offer(model_alias) is Some(_)
  })
}

///|
fn ApiService::hosted_offer_for(
  self : ApiService,
  model_alias : String,
  authority : @access.ApiAuthorization,
  now : Int64,
) -> @commercial.HostedApiOffer? {
  guard self.hosted_api is Some(serving) else { return None }
  serving.catalog.offer_for_project(
    model_alias,
    authority.tenant_ref,
    authority.organization_id,
    authority.project_id,
    now,
  )
}

///|
async fn ApiService::openai_request_budgets(
  self : ApiService,
  authority : @access.ApiAuthorization,
  model_alias : String,
  now : Int64,
) -> @settings.RequestBudgetSettings {
  let budgets = self.trial_request_budgets(authority.tenant_ref)
  guard self.hosted_offer_for(model_alias, authority, now) is Some(offer) else {
    return budgets
  }
  {
    ..budgets,
    openai_default_output_units: budgets.openai_default_output_units.min(
      offer.maximum_output_tokens,
    ),
  }
}

///|
fn ApiService::workload_result_key(
  self : ApiService,
  request : @contracts.WorkloadEnvelope,
) -> String {
  if self.is_hosted_model(request.model_selector) {
    let fields : Json = [
      "lunanexa.hosted-result.v1",
      request.tenant_ref,
      request.credential_scope,
      request.idempotency_key,
      request.model_selector,
    ]
    digest_hex(fields.stringify())
  } else {
    idempotency_scope(request)
  }
}

///|
async fn ApiService::reserve_hosted_api(
  self : ApiService,
  request : @contracts.WorkloadEnvelope,
  authority : @access.ApiAuthorization,
) -> Result[HostedApiExecution, HttpReply] {
  self.commercial_mutex.acquire()
  defer self.commercial_mutex.release()
  let now = @async.now()
  guard self.hosted_api is Some(serving) &&
    self.hosted_offer_for(request.model_selector, authority, now) is Some(offer) &&
    serving.runtimes.get(request.model_selector) is Some(runtime) &&
    request.capability == TextGenerate &&
    authority.key_id != "static-inference-authority" &&
    request.credential_scope == "api-key:\{authority.key_id}" else {
    return Err(
      api_error(
        403, "HostedApiAccessDenied", "an active project grant and scoped API key are required",
        false,
      ),
    )
  }
  let budgets = self.global_settings.request_budgets
  let ceiling = request.resource_ceiling
  if request.deadline_unix_ms <= now ||
    request.deadline_unix_ms > now + budgets.openai_max_deadline_ms ||
    ceiling.max_runtime_ms > budgets.openai_max_deadline_ms ||
    ceiling.max_input_units >
    budgets.openai_max_input_units.min(offer.maximum_input_bytes) ||
    ceiling.max_output_units >
    budgets.openai_max_output_units.min(offer.maximum_output_tokens) {
    return Err(
      api_error(
        400, "HostedApiRequestBudgetExceeded", "reduce the input size or output limit for this offer",
        false,
      ),
    )
  }
  let admission : @commercial.AdmissionRequest = {
    organization_id: authority.organization_id,
    project_id: authority.project_id,
    meter: @commercial.HOSTED_API_REQUEST_METER,
    expected_quantity: 1L,
    expected_cost: offer.price_per_request,
    required_capacity_units: 0L,
    required_agreement_types: [],
    now_unix_ms: now,
  }
  if serving.pending.contains(request.workload_id) ||
    serving.pending
    .values()
    .count_if(execution => {
      !execution.billed && execution.terms.offer_id == offer.offer_id
    }) >=
    offer.maximum_concurrent_requests {
    return Err(
      api_error(
        429, "HostedApiBusy", "the provider offer is busy; retry shortly", true,
      ),
    )
  }
  let pending = serving.pending
    .values()
    .filter(execution => !execution.billed)
    .map(value => value.admission)
    .to_array()
  for record in self.pending_hosted_charges.values() {
    if record.hosted_terms is Some(terms) {
      pending.push({
        ..admission,
        organization_id: terms.organization_id,
        project_id: terms.project_id,
        expected_cost: {
          minor_units: terms.price_minor_units,
          currency: terms.currency,
          scale: terms.scale,
        },
        now_unix_ms: record.response.timing.accepted_unix_ms,
      })
    }
  }
  let decision = self.commercial_store.admit(admission, pending~) catch {
    PeriodFinalized(_) =>
      return Err(
        api_error(
          409, "HostedApiBillingUnavailable", "the current billing period has already been finalized",
          false,
        ),
      )
    _ =>
      return Err(
        api_error(
          409, "HostedApiBillingUnavailable", "the project billing configuration does not permit this offer",
          false,
        ),
      )
  }
  if decision.kind != Allowed {
    return Err(
      api_error(
        429, "HostedApiCommercialLimit", "the project requires approval or has reached its configured budget",
        false,
      ),
    )
  }
  let terms : @store.HostedApiChargeTerms = {
    offer_id: offer.offer_id,
    offer_version: offer.version,
    model_alias: offer.model_alias,
    organization_id: authority.organization_id,
    project_id: authority.project_id,
    subject_ref: Some(authority.subject_ref),
    price_minor_units: offer.price_per_request.minor_units,
    currency: offer.price_per_request.currency,
    scale: offer.price_per_request.scale,
    effective_from_unix_ms: offer.effective_from_unix_ms,
    effective_until_unix_ms: offer.effective_until_unix_ms,
  }
  let execution : HostedApiExecution = {
    runtime,
    terms,
    admission,
    billed: false,
  }
  serving.pending[request.workload_id] = execution
  Ok(execution)
}

///|
async fn ApiService::admit_workload_route(
  self : ApiService,
  request : @contracts.WorkloadEnvelope,
  authority : @access.ApiAuthorization,
) -> (HttpReply?, Array[String], HostedApiExecution?) {
  let (dedicated_order, binding_error) = self.dedicated_order_binding(
    authority,
    Some(request.model_selector),
    @async.now(),
  )
  if binding_error is Some(_) {
    return (binding_error, [], None)
  }
  if self.is_hosted_model(request.model_selector) {
    let (delivery, delivery_error) = self.delivery_binding(authority)
    if dedicated_order is Some(_) ||
      delivery is Some(_) ||
      delivery_error is Some(_) {
      return (
        Some(
          api_error(
            403, "HostedApiAccessDenied", "this credential is bound to another delivery",
            false,
          ),
        ),
        [],
        None,
      )
    }
    return match self.reserve_hosted_api(request, authority) {
      Ok(execution) => (None, [], Some(execution))
      Err(reply) => (Some(reply), [], None)
    }
  }
  let deployment_id = dedicated_order.bind(order => order.target_deployment_ref)
  let (admission_error, nodes) = self.schedule_and_admit(
    request,
    deployment_id,
    authority~,
  )
  (admission_error, nodes, None)
}

///|
async fn ApiService::release_hosted_api(
  self : ApiService,
  workload_id : String,
) -> Unit {
  guard self.hosted_api is Some(serving) else { return }
  let record = self.store.hosted_charge_receipt(workload_id)
  self.commercial_mutex.acquire()
  defer self.commercial_mutex.release()
  if record is Some(value) {
    self.retain_unrated_hosted_receipt(value)
  }
  ignore(serving.pending.remove(workload_id))
}

///|
async fn ApiService::consume_hosted_api_quota(
  self : ApiService,
  headers : Map[String, String]?,
  request : @contracts.WorkloadEnvelope,
  authority : @access.ApiAuthorization,
) -> HttpReply? {
  guard headers is Some(headers) else {
    return Some(
      api_error(
        401, "Unauthenticated", "valid scoped inference API key is required", false,
      ),
    )
  }
  match
    self.api_key_check(
      headers,
      Inference,
      Some(authority.tenant_ref),
      Some(request.model_selector),
      true,
    ) {
    KeyAuthorized(current) if current == authority => None
    KeyQuotaExceeded =>
      Some(
        api_error(
          429, "QuotaExceeded", "API key request quota is exhausted", false,
        ),
      )
    _ =>
      Some(
        api_error(
          401, "Unauthenticated", "valid scoped inference API key is required", false,
        ),
      )
  }
}
