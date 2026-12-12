///|
fn access_management_path(path : String) -> Bool {
  path == "/v1/access/api-keys" || path.has_prefix("/v1/access/api-keys/")
}

///|
fn openai_compatibility_path(path : String) -> Bool {
  path == "/v1/models" || path == "/v1/chat/completions"
}

///|
#derive(FromJson)
priv struct OpenAiChatRequest {
  model : String
  messages : Array[Json]
  stream : Bool?
  max_tokens : Int32?
  tools : Array[Json]?
  tool_choice : Json?
  parallel_tool_calls : Bool?
  temperature : Double?
  top_p : Double?
  runtime_prefix_cache : Bool?
  lunanexa_probe : Bool?
}

///|
fn decode_openai_chat(body : String) -> OpenAiChatRequest? {
  try {
    guard @json.parse(body) is Object(fields) else { return None }
    // OpenAI clients may send null for an unset optional parameter. Derived
    // optional record fields accept omission but decode present values as the
    // underlying type, so normalize only these nullable fields before decoding.
    for
      field in [
        "stream", "max_tokens", "tools", "tool_choice", "parallel_tool_calls", "temperature",
        "top_p", "runtime_prefix_cache", "lunanexa_probe",
      ] {
      if fields.get(field) is Some(Null) {
        fields.remove(field)
      }
    }
    @json.from_json(Json::object(fields))
  } catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn valid_openai_request_budget(
  value : OpenAiChatRequest,
  budgets : @settings.RequestBudgetSettings,
) -> Bool {
  match value.max_tokens {
    None => true
    Some(units) => units > 0 && units <= budgets.openai_max_output_units
  }
}

///|
const MaximumOpenAiChatMessages = 4096

///|
fn valid_openai_chat_request(
  value : OpenAiChatRequest,
  budgets : @settings.RequestBudgetSettings,
) -> Bool {
  @contracts.valid_identifier(value.model) &&
  !value.messages.is_empty() &&
  value.messages.length() <= MaximumOpenAiChatMessages &&
  valid_openai_request_budget(value, budgets)
}

///|
// Public validation errors describe fields and limits, never request contents.
fn invalid_openai_chat_message(
  body : String,
  budgets : @settings.RequestBudgetSettings,
) -> String {
  let fields = try @json.parse(body) catch {
    _ => return "chat request body must be a JSON object"
  } noraise {
    Object(fields) => fields
    _ => return "chat request body must be a JSON object"
  }
  guard fields.get("model") is Some(String(model)) &&
    @contracts.valid_identifier(model) else {
    return "model must be a nonempty model ID"
  }
  guard fields.get("messages") is Some(Array(messages)) else {
    return "messages must be a JSON array"
  }
  if messages.is_empty() {
    return "messages must include at least one message"
  }
  if messages.length() > MaximumOpenAiChatMessages {
    return "messages contains \{messages.length()} entries. The limit is \{MaximumOpenAiChatMessages}."
  }
  guard decode_openai_chat(body) is Some(value) else {
    return "chat parameter has an invalid JSON type: stream and parallel_tool_calls must be booleans, max_tokens an integer, tools an array, temperature and top_p numbers; optional fields may be null"
  }
  if !valid_openai_request_budget(value, budgets) {
    return "max_tokens must be between 1 and \{budgets.openai_max_output_units}; omit it or use null for the default"
  }
  "invalid OpenAI-compatible chat request"
}

///|
fn decode_api_key_intent(body : String) -> @access.ApiKeyIssueIntent? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn bearer_secret(headers : Map[String, String]) -> String? {
  guard header(headers, "authorization") is Some(value) &&
    value.has_prefix("Bearer ") else {
    return None
  }
  let secret = value["Bearer ".length():].to_owned()
  if secret == "" ||
    secret.length() > 4096 ||
    !secret.all(character => character >= '!' && character <= '~') {
    None
  } else {
    Some(secret)
  }
}

///|
async fn ApiService::api_key_authorization(
  self : ApiService,
  headers : Map[String, String],
  scope : @access.ApiKeyScope,
  tenant_ref? : String,
  model? : String,
  consume : Bool,
) -> @access.ApiAuthorization? {
  match self.api_key_check(headers, scope, tenant_ref, model, consume) {
    KeyAuthorized(value) => Some(value)
    KeyQuotaExceeded | KeyDenied => None
  }
}

///|
priv enum ApiKeyCheck[T] {
  KeyAuthorized(T)
  KeyQuotaExceeded
  KeyDenied
}

///|
priv struct ApiKeyDetails {
  authority : @access.ApiAuthorization
  // Absence means unrestricted model scope on a legacy access-store key.
  allowed_models : Array[String]?
}

///|
fn intersect_model_scope(
  credential_models : Array[String]?,
  binding_models : Array[String]?,
) -> Array[String]? {
  match (credential_models, binding_models) {
    (Some(models), Some(bound)) =>
      Some(models.filter(model => bound.contains(model)))
    (None, _) => binding_models
    (_, None) => credential_models
  }
}

///|
/// Commit a trial-only request under the same outer lock as operator key
/// revocation. The stores still validate the live key before charging the
/// exact trial that authorized the request.
async fn ApiService::consume_personal_trial_key(
  self : ApiService,
  secret : String,
  scope : @access.ApiKeyScope,
  model : String?,
  trial : @account.TrialEntitlement,
) -> @access.ApiAuthorization {
  guard self.access_store is Some(store) &&
    self.account_store is Some(accounts) &&
    trial.api_key_id is Some(key_id) else {
    raise @access.AccessError::Unauthorized
  }
  self.with_trial_account_lock(true, () => {
    store.authorize(
      secret,
      scope,
      tenant_ref=trial.tenant_ref,
      model?,
      @async.now(),
      true,
      unlimited_requests=trial.maximum_requests == 0L,
      reserve_quota=legacy_consumed => {
        accounts.consume_trial_request(
          trial.trial_id,
          legacy_consumed,
          @async.now(),
          expected_key_id=key_id,
        )
      },
    )
  })
}

///|
async fn ApiService::api_key_check(
  self : ApiService,
  headers : Map[String, String],
  scope : @access.ApiKeyScope,
  tenant_ref : String?,
  model : String?,
  consume : Bool,
) -> ApiKeyCheck[@access.ApiAuthorization] {
  match self.api_key_details(headers, scope, tenant_ref, model, consume) {
    KeyAuthorized(details) => KeyAuthorized(details.authority)
    KeyQuotaExceeded => KeyQuotaExceeded
    KeyDenied => KeyDenied
  }
}

///|
async fn ApiService::api_key_details(
  self : ApiService,
  headers : Map[String, String],
  scope : @access.ApiKeyScope,
  tenant_ref : String?,
  model : String?,
  consume : Bool,
) -> ApiKeyCheck[ApiKeyDetails] {
  guard bearer_secret(headers) is Some(secret) else { return KeyDenied }
  let now = @async.now()
  match self.access_store {
    Some(store) =>
      try {
        // First validate the credential without consuming quota. Personal API
        // keys remain derivative of the current account, membership, and
        // contract authorities; a stale key must not outlive any of them.
        let preview = match (tenant_ref, model) {
          (Some(tenant), Some(selected_model)) =>
            store.authorize(
              secret,
              scope,
              tenant_ref=tenant,
              model=selected_model,
              now,
              false,
            )
          (Some(tenant), None) =>
            store.authorize(secret, scope, tenant_ref=tenant, now, false)
          (None, Some(selected_model)) =>
            store.authorize(secret, scope, model=selected_model, now, false)
          (None, None) => store.authorize(secret, scope, now, false)
        }
        guard store.credential(preview.key_id) is Some(current) &&
          current.revoked_unix_ms is None &&
          self.credential_membership_active(
            preview.subject_ref,
            preview.tenant_ref,
            preview.organization_id,
            current.membership_id,
          ) else {
          return KeyDenied
        }
        if !self.credential_account_active(preview.subject_ref) {
          return KeyDenied
        }
        let credential = current.public_view()
        let private_access = self.private_workspace_key_authorized(
          preview.key_id,
          preview.tenant_ref,
          preview.subject_ref,
          now,
        )
        let shared_trial_model = credential.maximum_requests == 0L &&
          self.shared_trial_text_key_scope(
            preview.organization_id,
            preview.tenant_ref,
            credential.allowed_models,
          )
        let unmetered = shared_trial_model ||
          (
            private_access &&
            self.unmetered_company_key_scope(
              preview.organization_id,
              preview.tenant_ref,
              credential.allowed_models,
              private_access~,
              company_models=self
                .company_active_models(
                  preview.tenant_ref,
                  preview.organization_id,
                )
                .map(value => value.1.model_alias),
            )
          )
        let contract_active = private_access ||
          shared_trial_model ||
          (match self.contract_document_store {
            Some(contracts) =>
              self.has_effective_rental_authority(
                contracts,
                preview.tenant_ref,
                preview.subject_ref,
                now,
                organization_id=preview.organization_id,
              )
            None => self.allow_legacy_unbound_access
          })
        let personal_trial = match self.account_store {
          Some(accounts) =>
            match accounts.active_trial_for_subject(preview.subject_ref, now) {
              Some(trial) if trial.tenant_ref == preview.tenant_ref &&
                trial.organization_id == preview.organization_id &&
                trial.project_id == preview.project_id &&
                trial.api_key_id == Some(preview.key_id) &&
                model.map_or(true, selected => {
                  trial.allowed_models.contains(selected)
                }) => Some(trial)
              _ => None
            }
          None => None
        }
        let trial_active = personal_trial is Some(_)
        let hosted_models = if credential.maximum_requests > 0L {
          credential.allowed_models.filter(selected => {
            self.hosted_offer_for(selected, preview, now) is Some(_)
          })
        } else {
          []
        }
        let hosted_access = match model {
          Some(selected) => hosted_models.contains(selected)
          None => scope == ModelList && !hosted_models.is_empty()
        }
        if model.map_or(false, selected => self.is_hosted_model(selected)) &&
          !hosted_access {
          return KeyDenied
        }
        if credential.maximum_requests == 0L && !unmetered && !trial_active {
          return KeyDenied
        }
        let (dedicated_order, order_denied) = self.dedicated_order_binding(
          preview, model, now,
        )
        if order_denied is Some(_) ||
          (
            !contract_active &&
            !trial_active &&
            dedicated_order is None &&
            !hosted_access
          ) {
          return KeyDenied
        }
        let (_, delivery_denied) = self.delivery_binding(preview)
        if delivery_denied is Some(_) {
          return KeyDenied
        }
        let allowed_models = if scope == ModelList {
          let credential_models = if credential.allowed_models.is_empty() {
            None
          } else {
            Some(credential.allowed_models)
          }
          let bound_models = match dedicated_order {
            Some(order) =>
              Some(
                order.requested_model_selector.map_or([], selected => [selected]),
              )
            None =>
              if contract_active {
                None
              } else {
                personal_trial.map(trial => trial.allowed_models)
              }
          }
          if !contract_active && !trial_active && dedicated_order is None {
            Some(hosted_models)
          } else if credential_models is None &&
            bound_models is None &&
            private_access &&
            !trial_active {
            // A historical empty key has no explicit shared/hosted grant.
            // Show only the private aliases for this organization.
            let aliases = self
              .company_active_models(
                preview.tenant_ref,
                preview.organization_id,
              )
              .map(item => item.1.model_alias)
            if aliases.is_empty() &&
              self.external_text_route is Some(route) &&
              route.tenant_ref == preview.tenant_ref {
              aliases.push(route.model_alias)
            }
            Some(aliases)
          } else {
            intersect_model_scope(credential_models, bound_models)
          }
        } else {
          None
        }
        let value = if consume {
          if dedicated_order is None &&
            !contract_active &&
            personal_trial is Some(trial) {
            let authority = self.consume_personal_trial_key(
              secret, scope, model, trial,
            ) catch {
              @access.AccessError::QuotaExceeded => return KeyQuotaExceeded
              _ => return KeyDenied
            }
            return KeyAuthorized({ authority, allowed_models, })
          }
          match (tenant_ref, model) {
            (Some(tenant), Some(selected_model)) =>
              store.authorize(
                secret,
                scope,
                tenant_ref=tenant,
                model=selected_model,
                now,
                true,
                unlimited_requests=unmetered,
              )
            (Some(tenant), None) =>
              store.authorize(
                secret,
                scope,
                tenant_ref=tenant,
                now,
                true,
                unlimited_requests=unmetered,
              )
            (None, Some(selected_model)) =>
              store.authorize(
                secret,
                scope,
                model=selected_model,
                now,
                true,
                unlimited_requests=unmetered,
              )
            (None, None) =>
              store.authorize(
                secret,
                scope,
                now,
                true,
                unlimited_requests=unmetered,
              )
          }
        } else {
          preview
        }
        return KeyAuthorized({ authority: value, allowed_models, })
      } catch {
        @access.AccessError::QuotaExceeded => return KeyQuotaExceeded
        _ => ()
      }
    None => ()
  }
  if model.map_or(false, selected => self.is_hosted_model(selected)) {
    return KeyDenied
  }
  match self.client_handoff_store {
    Some(store) =>
      try {
        let value = match model {
          Some(selected_model) =>
            store.authorize(secret, scope, model=selected_model, now, false)
          None => store.authorize(secret, scope, now, false)
        }
        if tenant_ref.map(tenant => tenant != value.tenant_ref).unwrap_or(false) ||
          !self.credential_membership_active(
            value.subject_ref,
            value.tenant_ref,
            value.organization_id,
            value.membership_id,
          ) {
          return KeyDenied
        }
        // Desktop credentials are lease capabilities, not independent API
        // keys. Recheck both sources of authority on every request so early
        // termination also blocks model discovery and other non-inference
        // endpoints immediately.
        let workspace_active = match self.workspace_directory {
          Some(directory) =>
            try {
              ignore(
                directory.authorize_subject_for_tenant(
                  value.subject_ref,
                  value.tenant_ref,
                  Developer,
                  now,
                ),
              )
              true
            } catch {
              _ => false
            }
          None => false
        }
        let contract_active = self.private_workspace_key_authorized(
            value.key_id,
            value.tenant_ref,
            value.subject_ref,
            now,
          ) ||
          (match self.contract_document_store {
            Some(contracts) =>
              self.has_effective_rental_authority(
                contracts,
                value.tenant_ref,
                value.subject_ref,
                now,
                organization_id=value.organization_id,
              )
            None => false
          })
        if !workspace_active ||
          !contract_active ||
          !self.credential_account_active(value.subject_ref) {
          return KeyDenied
        }
        let authority : @access.ApiAuthorization = {
          key_id: value.key_id,
          tenant_ref: value.tenant_ref,
          subject_ref: value.subject_ref,
          organization_id: value.organization_id,
          project_id: value.project_id,
        }
        let (dedicated_order, order_denied) = self.dedicated_order_binding(
          authority, model, now,
        )
        let (_, delivery_denied) = self.delivery_binding(authority)
        if delivery_denied is Some(_) {
          return KeyDenied
        }
        if order_denied is Some(_) {
          return KeyDenied
        }
        if consume {
          ignore(
            match model {
              Some(selected_model) =>
                store.authorize(secret, scope, model=selected_model, now, true)
              None => store.authorize(secret, scope, now, true)
            },
          )
        }
        let allowed_models = if scope == ModelList {
          let bound_models = dedicated_order.map(order => {
            order.requested_model_selector.map_or([], selected => [selected])
          })
          intersect_model_scope(
            Some(
              value.allowed_models.filter(model_alias => {
                !self.is_hosted_model(model_alias)
              }),
            ),
            bound_models,
          )
        } else {
          None
        }
        KeyAuthorized({ authority, allowed_models, })
      } catch {
        @client_handoff.ClientHandoffError::QuotaExceeded => KeyQuotaExceeded
        _ => KeyDenied
      }
    None => KeyDenied
  }
}

///|
async fn ApiService::handle_access_management(
  self : ApiService,
  verb : ApiMethod,
  path : String,
  headers : Map[String, String],
  body : String,
) -> HttpReply {
  if !self.operator_authorized(headers) {
    return api_error(
      401, "Unauthenticated", "valid operator authority is required", false,
    )
  }
  guard self.access_store is Some(store) else {
    return api_error(
      503, "AccessStoreUnavailable", "durable API credential state is unavailable",
      true,
    )
  }
  match (verb, path) {
    (Get, "/v1/access/api-keys") => json_reply(200, Json(store.views()))
    (Post, "/v1/access/api-keys") => {
      guard decode_api_key_intent(body) is Some(intent) else {
        return api_error(400, "InvalidRequest", "invalid API key intent", false)
      }
      // Contract governance is the source of truth for customer access. When
      // the contract store is configured, a key can only be issued for a
      // tenant/subject with a current Effective MasterLease. Keeping the
      // legacy path permissive when the store is absent preserves local
      // bootstrap compatibility; production control always wires the store.
      match self.contract_document_store {
        Some(contract_store) => {
          guard self.has_effective_rental_authority(
            contract_store,
            intent.tenant_ref,
            intent.subject_ref,
            @async.now(),
            organization_id=intent.organization_id,
          ) else {
            return api_error(
              409, "EffectiveMasterLeaseRequired", "an effective, unexpired MasterLease is required before issuing access",
              false,
            )
          }
        }
        None => ()
      }
      let membership_id = match self.portal_store {
        Some(portal) => {
          guard portal.developer_membership(
              intent.subject_ref,
              intent.tenant_ref,
              intent.organization_id,
            )
            is Some(membership) else {
            return api_error(
              403, "PortalAccessDenied", "active company developer membership is required",
              false,
            )
          }
          Some(membership.membership_id)
        }
        None => None
      }
      let issued = try store.issue(intent, @async.now(), membership_id?) catch {
        @access.AccessError::AlreadyExists(_) =>
          return api_error(
            409, "AlreadyExists", "API key identity already exists", false,
          )
        _ =>
          return api_error(
            400, "ApiKeyRejected", "API key intent was rejected", false,
          )
      } noraise {
        value => value
      }
      if membership_id is Some(_) &&
        !self.credential_membership_active(
          intent.subject_ref,
          intent.tenant_ref,
          intent.organization_id,
          membership_id,
        ) {
        return credential_membership_changed()
      }
      self.operator_audit(
        "access.api-key.issue",
        issued.credential.key_id,
        "api-key:issued",
      )
      json_reply(201, issued.public_view().to_json())
    }
    (Post, _) if path.has_suffix(":revoke") => {
      let prefix = "/v1/access/api-keys/".length()
      let suffix = ":revoke".length()
      if path.length() <= prefix + suffix {
        return api_error(404, "NotFound", "route was not found", false)
      }
      let key_id = path[prefix:path.length() - suffix].to_owned()
      let revoked = try store.revoke(key_id, @async.now()) catch {
        _ => return api_error(404, "NotFound", "API key was not found", false)
      } noraise {
        value => value
      }
      self.operator_audit("access.api-key.revoke", key_id, "api-key:revoked")
      json_reply(200, {
        "key_id": revoked.key_id,
        "revoked_unix_ms": Json(revoked.revoked_unix_ms),
      })
    }
    _ => api_error(404, "NotFound", "access route was not found", false)
  }
}

///|
async fn ApiService::handle_openai_compatibility(
  self : ApiService,
  verb : ApiMethod,
  path : String,
  headers : Map[String, String],
  body : String,
) -> HttpReply {
  match (verb, path) {
    (Get, "/v1/models") => {
      let details = if bearer_authorized(headers, self.inference_token) {
        None
      } else {
        guard self.api_key_details(headers, ModelList, None, None, false)
          is KeyAuthorized(details) else {
          return api_error(
            401, "Unauthenticated", "valid model-list authority is required", false,
          )
        }
        Some(details)
      }
      let allowed_models = details.bind(value => value.allowed_models)
      let aliases = match self.registry {
        Some(registry) => registry.snapshot().aliases
        None => []
      }
      let models : Array[Json] = aliases
        .filter(value => {
          allowed_models.map_or(true, models => models.contains(value.name))
        })
        .map(value => {
          "id": value.name,
          "object": "model",
          "owned_by": "lunanexa",
        })
      if details is Some({ authority, allowed_models: Some(allowed), }) {
        let now = @async.now()
        for model_alias in allowed {
          if self.hosted_offer_for(model_alias, authority, now) is Some(_) {
            models.push({
              "id": model_alias,
              "object": "model",
              "owned_by": "lunanexa",
            })
          }
        }
      }
      json_reply(200, { "object": "list", "data": Json(models) })
    }
    (Post, "/v1/chat/completions") => {
      guard decode_openai_chat(body) is Some(value) &&
        valid_openai_chat_request(value, self.global_settings.request_budgets) else {
        return api_error(
          400,
          "InvalidRequest",
          invalid_openai_chat_message(
            body,
            self.global_settings.request_budgets,
          ),
          false,
        )
      }
      if value.stream.unwrap_or(false) {
        return api_error(
          400, "StreamingRequiresCanonicalEndpoint", "use the canonical LunaNexa streaming workload endpoint for verified SSE receipts",
          false,
        )
      }
      let key_check = self.api_key_check(
        headers,
        Inference,
        None,
        Some(value.model),
        !self.is_hosted_model(value.model),
      )
      if key_check is KeyQuotaExceeded {
        return api_error(
          429, "QuotaExceeded", "API key request quota is exhausted", false,
        )
      }
      guard key_check is KeyAuthorized(authority) else {
        if !bearer_authorized(headers, self.inference_token) {
          return api_error(
            401, "Unauthenticated", "valid scoped inference API key is required",
            false,
          )
        }
        let static_authority : @access.ApiAuthorization = {
          key_id: "static-inference-authority",
          tenant_ref: header(headers, "x-lunanexa-tenant").unwrap_or(
            "default-tenant",
          ),
          subject_ref: "static-inference-subject",
          organization_id: header(headers, "x-lunanexa-organization").unwrap_or(
            "default-organization",
          ),
          project_id: header(headers, "x-lunanexa-project").unwrap_or(
            "default-project",
          ),
        }
        return self.invoke_openai_chat(value, static_authority, headers)
      }
      self.invoke_openai_chat(value, authority, headers)
    }
    _ =>
      api_error(
        404, "NotFound", "OpenAI compatibility route was not found", false,
      )
  }
}

///|
async fn ApiService::invoke_openai_chat(
  self : ApiService,
  value : OpenAiChatRequest,
  authority : @access.ApiAuthorization,
  headers : Map[String, String],
) -> HttpReply {
  let now = @async.now()
  let budgets = self.openai_request_budgets(authority, value.model, now)
  let (request, request_digest) = openai_workload(
    value, authority, headers, false, now, budgets,
  ) catch {
    OpenAiRequestEntropyUnavailable =>
      return openai_request_identity_unavailable()
  }
  @contracts.validate_workload(request) catch {
    _ =>
      return api_error(
        400, "InvalidRequest", "chat request violates the canonical workload contract",
        false,
      )
  }
  let workspace_headers = headers.copy()
  workspace_headers["X-LunaNexa-Subject"] = authority.subject_ref
  let (workspace_error, reserved) = if self.is_hosted_model(
      request.model_selector,
    ) {
    (None, false)
  } else {
    self.workspace_admit(workspace_headers, request, true)
  }
  if workspace_error is Some(reply) {
    return reply
  }
  let evidence : DispatchEvidence = { revision: None, }
  let canonical = self.invoke_workload(
    request,
    evidence~,
    authority,
    openai_replay=true,
    hosted_headers=headers,
  )
  self.release_workspace_admission(request, reserved)
  if canonical.status < 200 || canonical.status >= 300 {
    return canonical
  }
  let response : @contracts.WorkloadResponse = @json.from_json(
    @json.parse(canonical.body),
  ) catch {
    _ =>
      return api_error(
        502, "InvalidRuntimeResponse", "runtime response could not be normalized",
        true,
      )
  }
  if response.state != Succeeded {
    guard response.error is Some(error) else {
      return api_error(
        502, "InvalidRuntimeResponse", "failed workload omitted its public error",
        true,
      )
    }
    let (status, code) = match error.code {
      InvalidRequest => (400, "InvalidRequest")
      Unauthenticated => (401, "Unauthenticated")
      Unauthorized => (403, "Unauthorized")
      QuotaExceeded => (429, "QuotaExceeded")
      DeadlineExceeded => (504, "DeadlineExceeded")
      NoPlacement => (503, "NoPlacement")
      RuntimeUnavailable => (502, "RuntimeUnavailable")
      CancelledByCaller => (409, "CancelledByCaller")
      Internal => (500, "Internal")
    }
    return api_error(status, code, error.message, error.retryable)
  }
  if response.output is None && response.error is None {
    return api_error(
      409, "IdempotentOutputUnavailable", "the original workload completed and its output is no longer available for replay",
      false,
    )
  }
  if response.error is Some(_) {
    return api_error(
      502, "InvalidRuntimeResponse", "successful workload retained an error", true,
    )
  }
  let (content, tool_calls) = openai_chat_message_from_runtime(response.output)
  let message : Map[String, Json] = {
    "role": Json::string("assistant"),
    "content": Json::string(content),
  }
  if !tool_calls.is_empty() {
    message["tool_calls"] = Json::array(tool_calls)
  }
  json_reply(
    200,
    with_release(
      {
        "id": "chatcmpl-\{request_digest[:32]}",
        "object": "chat.completion",
        "created": Json::number((now / 1000L).to_double()),
        "model": value.model,
        "choices": [
          {
            "index": 0,
            "message": Json::object(message),
            "finish_reason": compatible_finish_reason(
              response.output,
              !tool_calls.is_empty(),
            ),
          },
        ],
        "usage": {
          "prompt_tokens": response.usage.input_units,
          "completion_tokens": response.usage.output_units,
          "total_tokens": response.usage.input_units +
          response.usage.output_units,
        },
        "lunanexa_receipt": response.audit_receipt,
      },
      evidence.revision,
    ),
  )
}

///|
fn compatible_finish_reason(output : Json?, tools : Bool) -> String {
  match output {
    Some(
      {
        "finish_reason": String(
          "length"
          | "content_filter"
          | "stop"
          | "tool_calls" as reason,
        ),
        ..
      },
    ) => reason
    _ => if tools { "tool_calls" } else { "stop" }
  }
}

///|
fn openai_chat_message_from_runtime(output : Json?) -> (String, Array[Json]) {
  guard output is Some(value) else { return ("", []) }
  guard value is Object(fields) else {
    return (
      match value {
        String(text) => text
        _ => value.stringify()
      },
      [],
    )
  }
  let mut content = match fields.get("output_text") {
    Some(String(text)) => text
    _ => ""
  }
  let tool_calls : Array[Json] = []
  if fields.get("chunks") is Some(Array(chunks)) {
    if content == "" {
      let text = StringBuilder()
      for chunk in chunks {
        if chunk is Object(chunk_fields) &&
          chunk_fields.get("text_delta") is Some(String(value)) {
          text.write_string(value)
        }
      }
      content = text.to_string()
    }
    return (content, collect_stream_tool_calls(chunks))
  }
  guard fields.get("output") is Some(Array(items)) else {
    if content == "" && !(fields.get("output_text") is Some(String(_))) {
      content = value.stringify()
    }
    return (content, tool_calls)
  }
  for item in items {
    guard item is Object(item_fields) else { continue }
    match item_fields.get("type") {
      Some(String("message")) =>
        if item_fields.get("content") is Some(Array(parts)) {
          for part in parts {
            if part is Object(part_fields) {
              match part_fields.get("text") {
                Some(String(text)) => content += text
                _ => ()
              }
            }
          }
        }
      Some(String("function_call")) => {
        let name = match item_fields.get("name") {
          Some(String(value)) => value
          _ => ""
        }
        let arguments = match item_fields.get("arguments") {
          Some(String(value)) => value
          Some(value) => value.stringify()
          None => ""
        }
        if name != "" {
          let call_id = match item_fields.get("call_id") {
            Some(String(value)) => value
            _ =>
              match item_fields.get("id") {
                Some(String(value)) => value
                _ => "call-lunanexa-\{tool_calls.length()}"
              }
          }
          tool_calls.push({
            "id": call_id,
            "type": "function",
            "function": { "name": name, "arguments": arguments },
          })
        }
      }
      _ => ()
    }
  }
  (content, tool_calls)
}

///|
priv suberror OpenAiRequestIdentityError {
  OpenAiRequestEntropyUnavailable
}

///|
fn openai_request_identity_unavailable() -> HttpReply {
  api_error(
    503, "RequestIdentityUnavailable", "a request identity could not be allocated; retry shortly",
    true,
  )
}

///|
fn openai_workload(
  value : OpenAiChatRequest,
  authority : @access.ApiAuthorization,
  headers : Map[String, String],
  stream : Bool,
  now : Int64,
  budgets : @settings.RequestBudgetSettings,
  entropy~ : (Int32) -> Bytes? = @env.rand,
) -> (@contracts.WorkloadEnvelope, String) raise OpenAiRequestIdentityError {
  let explicit_key = header(headers, "idempotency-key")
  let request_identity : Array[Json] = [
    Json(body_identity(value)),
    Json(authority.tenant_ref),
    Json(authority.key_id),
    Json(explicit_key.unwrap_or("")),
    Json(now),
  ]
  // Matching requests without an explicit retry key can arrive in the same
  // millisecond. Allocate an independent identity for each arrival.
  if explicit_key is None {
    guard entropy(16) is Some(nonce) else {
      raise OpenAiRequestEntropyUnavailable
    }
    request_identity.push(Json(@crypto.bytes_to_hex_string(nonce)))
  }
  let request_digest = digest_hex(Json(request_identity).stringify())
  let requested_output = value.max_tokens
    .unwrap_or(budgets.openai_default_output_units)
    .clamp(min=1, max=budgets.openai_max_output_units)
  let idempotency = explicit_key.unwrap_or("openai-\{request_digest[:32]}")
  // This tag classifies portal self-tests only. It changes no quota, route or charge.
  let source = if value.lunanexa_probe == Some(true) {
    "probe"
  } else {
    "client"
  }
  let workload_id = "openai-\{source}-\{request_digest[32:64]}"
  let payload_fields : Map[String, Json] = { "messages": Json(value.messages) }
  // Explicit compute-state opt-in, separate from payload/response retention.
  // The default ephemeral/no-cache API contract remains unchanged.
  if value.runtime_prefix_cache == Some(true) ||
    header(headers, "x-lunanexa-prefix-cache") == Some("tenant") {
    payload_fields["runtime_prefix_cache"] = true
  }
  if value.tools is Some(tools) {
    payload_fields["tools"] = Json(tools)
  }
  if value.tool_choice is Some(tool_choice) {
    payload_fields["tool_choice"] = tool_choice
  }
  if value.parallel_tool_calls is Some(parallel_tool_calls) {
    payload_fields["parallel_tool_calls"] = Json(parallel_tool_calls)
  }
  if value.temperature is Some(temperature) {
    payload_fields["temperature"] = Json(temperature)
  }
  if value.top_p is Some(top_p) {
    payload_fields["top_p"] = Json(top_p)
  }
  let payload = Json::object(payload_fields)
  // Declare the actual canonical byte count. Clamping here understates large
  // requests and turns a policy refusal into a misleading malformed-envelope
  // error in workspace admission.
  let input_units = @utf8.encode(payload.stringify()).length().max(1)
  let request : @contracts.WorkloadEnvelope = {
    version: @contracts.contract_version,
    idempotency_key: idempotency,
    workload_id,
    tenant_ref: authority.tenant_ref,
    credential_scope: "api-key:\{authority.key_id}",
    capability: TextGenerate,
    model_selector: value.model,
    payload,
    data_policy: {
      classification: Confidential,
      retention: Ephemeral,
      allow_cache: false,
      allow_training_reuse: false,
    },
    deadline_unix_ms: now + budgets.openai_default_deadline_ms,
    priority: Interactive,
    latency_class: Realtime,
    resource_ceiling: {
      max_input_units: input_units,
      max_output_units: requested_output,
      max_runtime_ms: budgets.openai_default_deadline_ms,
      max_accelerator_memory_mib: budgets.openai_max_accelerator_memory_mib,
    },
    stream,
    output_format: "openai.chat.completion",
    trace_token: "trace-\{request_digest[:32]}",
  }
  (request, request_digest)
}

///|
fn body_identity(value : OpenAiChatRequest) -> String {
  let identity : Json = {
    "model": value.model,
    "messages": Json(value.messages),
    "max_tokens": Json(value.max_tokens),
    "tools": Json(value.tools),
    "tool_choice": Json(value.tool_choice),
    "parallel_tool_calls": Json(value.parallel_tool_calls),
    "temperature": Json(value.temperature),
    "top_p": Json(value.top_p),
    "runtime_prefix_cache": Json(value.runtime_prefix_cache),
  }
  identity.stringify()
}
