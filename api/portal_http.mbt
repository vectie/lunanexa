///|
fn enterprise_portal_path(path : String) -> Bool {
  path == "/v1/portal" || path.has_prefix("/v1/portal/")
}

///|
fn key_secret_unavailable() -> HttpReply {
  api_error(
    404, "KeySecretUnavailable", "this key is expired, revoked, unavailable, or not owned by this account",
    false,
  )
}

///|
fn decode_portal_membership(body : String) -> @portal.EnterpriseMembership? {
  Some(@json.from_json(@json.parse(body))) catch {
    _ => None
  }
}

///|
fn decode_membership_revocation(
  body : String,
) -> (String, @portal.EnterpriseMembership?)? {
  try {
    let value = @json.parse(body)
    guard value is { "membership_id": String(membership_id), .. } &&
      membership_id != "" else {
      return None
    }
    let expected = match value {
      { "expected_membership": reviewed, .. } => Some(@json.from_json(reviewed))
      _ => None
    }
    Some((membership_id, expected))
  } catch {
    _ => None
  }
}

///|
fn decode_portal_agreement(body : String) -> @portal.PortalAgreement? {
  Some(@json.from_json(@json.parse(body))) catch {
    _ => None
  }
}

///|
fn decode_signature_request(body : String) -> @portal.SignatureRequest? {
  Some(@json.from_json(@json.parse(body))) catch {
    _ => None
  }
}

///|
fn decode_lease_submission(body : String) -> @portal.LeaseRequestSubmission? {
  try {
    let value = @json.parse(body)
    if json_has_forbidden_lease_field(value) {
      None
    } else {
      Some(@json.from_json(value))
    }
  } catch {
    _ => None
  }
}

///|
fn json_has_forbidden_lease_field(value : Json) -> Bool {
  match value {
    Object(fields) => {
      for key, child in fields {
        let normalized = key.to_lower()
        if normalized == "password" ||
          normalized == "private_key" ||
          normalized == "privatekey" ||
          normalized == "secret" ||
          normalized == "credential" ||
          normalized == "access_credential_ref" ||
          normalized == "node_id" ||
          json_has_forbidden_lease_field(child) {
          return true
        }
      }
      false
    }
    Array(values) => values.any(json_has_forbidden_lease_field)
    _ => false
  }
}

///|
fn decode_lease_review(body : String) -> @portal.LeaseReview? {
  Some(@json.from_json(@json.parse(body))) catch {
    _ => None
  }
}

///|
#derive(FromJson)
priv struct PortalApiKeyIntent {
  model_sources : Map[String, String]?
  key_id : String
  project_id : String
  display_name : String
  scopes : Array[@access.ApiKeyScope]
  allowed_models : Array[String]
  expires_unix_ms : Int64
  lifetime_days : Int32?
  maximum_requests : Int64
  expected_membership_id : String?
  expected_order_id : String?
  expected_hosted_offer : @commercial.HostedApiOffer?
}

///|
fn decode_portal_api_key(body : String) -> PortalApiKeyIntent? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn portal_error_reply(error : Error) -> HttpReply {
  match error {
    @portal.PortalError::Unauthorized(_) =>
      api_error(
        403, "PortalAccessDenied", "enterprise role is insufficient", false,
      )
    @portal.PortalError::OrganizationSelectionRequired =>
      api_error(
        409, "OrganizationSelectionRequired", "select an active organization before using this route",
        false,
      )
    @portal.PortalError::TenantMismatch =>
      api_error(
        403, "TenantMismatch", "request crosses the tenant boundary", false,
      )
    @portal.PortalError::AgreementRequired =>
      api_error(
        409, "AgreementRequired", "an executed agreement is required before requesting a lease",
        false,
      )
    @portal.PortalError::StaleGeneration =>
      api_error(
        409, "StaleGeneration", "portal state changed; refresh before retrying",
        true,
      )
    @portal.PortalError::IdempotencyConflict(_) =>
      api_error(
        409, "IdempotencyConflict", "idempotency key identifies a different request",
        false,
      )
    @portal.PortalError::AlreadyExists(_) =>
      api_error(409, "AlreadyExists", "portal record already exists", false)
    @portal.PortalError::NotFound(_) =>
      api_error(404, "NotFound", "portal record was not found", false)
    _ => api_error(400, "PortalRejected", "portal request was rejected", false)
  }
}

///|
async fn ApiService::portal_subject(
  self : ApiService,
  headers : Map[String, String],
  allow_asserted_subject : Bool,
) -> String? {
  match self.enterprise_session_subject(headers) {
    Some(subject_ref) => return Some(subject_ref)
    None => ()
  }
  if !bearer_authorized(headers, self.inference_token) {
    return None
  }
  trusted_workspace_subject(headers, allow_asserted_subject)
}

///|
async fn ApiService::approve_portal_lease(
  self : ApiService,
  portal : @portal_store.FilePortalStore,
  review : @portal.LeaseReview,
) -> HttpReply {
  guard review.node_id is Some(node_id) else {
    return api_error(
      400, "InvalidRequest", "approval requires an assigned node", false,
    )
  }
  guard self.exclusive_lease_store is Some(exclusive_leases) else {
    return api_error(
      503, "ExclusiveLeaseUnavailable", "durable exclusive-node lease authority is unavailable",
      true,
    )
  }
  // Approval and rejection share this fence. Reserve only after the current
  // portal request has passed the same checks used for its durable review.
  self.resource_mutex.acquire()
  defer self.resource_mutex.release()
  let now_unix_ms = @async.now()
  guard portal.lease_request(review.request_id) is Some(request) else {
    return api_error(404, "NotFound", "lease request was not found", false)
  }
  if request.state == Approved &&
    request.assigned_node_id == Some(node_id) &&
    request.decision_receipt == Some(review.evidence_receipt) {
    return json_reply(200, request.to_json())
  }
  if request.state != Submitted ||
    request.generation != review.expected_generation {
    return api_error(
      409, "StaleGeneration", "lease request changed; refresh before retrying", true,
    )
  }
  let exclusive_lease_id = "exclusive-\{review.request_id}"
  ignore(request.review(review, Some(exclusive_lease_id), now_unix_ms)) catch {
    error => return portal_error_reply(error)
  }
  if !self.node_exists(node_id) {
    return api_error(
      409, "NodeUnavailable", "assigned node is not enrolled", false,
    )
  }
  if !self.machine_helper_ready_for_node(node_id, now_unix_ms) {
    return api_error(
      503, "MachineHelperUnavailable", "node-side exclusive lease provision, revoke and sanitization have not been verified for this node",
      true,
    )
  }
  if self.management_database is Some(_) {
    let duration_milliseconds = request.submission.expires_unix_ms -
      request.submission.starts_unix_ms
    let expected_seconds = (duration_milliseconds + 999L) / 1000L
    let expected_cost = try
      @commercial.estimate_cost(
        expected_seconds,
        self.exclusive_lease_unit_price,
      )
    catch {
      _ =>
        return api_error(
          409, "CommercialAdmissionDenied", "lease price estimate is invalid", false,
        )
    } noraise {
      value => value
    }
    let admission = try
      self.commercial_store.admit({
        organization_id: request.submission.organization_id,
        project_id: request.submission.project_id,
        meter: "exclusive-node-second",
        expected_quantity: expected_seconds,
        expected_cost,
        required_capacity_units: 0L,
        required_agreement_types: [],
        now_unix_ms,
      })
    catch {
      _ =>
        return api_error(
          409, "CommercialAdmissionDenied", "organization, project, or commercial policy is not eligible",
          false,
        )
    } noraise {
      value => value
    }
    match admission.kind {
      Allowed => ()
      ApprovalRequired =>
        return api_error(
          409, "CommercialApprovalRequired", "budget policy requires commercial approval before lease start",
          false,
        )
      Blocked =>
        return api_error(
          409,
          "CommercialAdmissionDenied",
          admission.reasons.join("; "),
          false,
        )
    }
  }
  if self.scheduler is Some(scheduler) && scheduler.node_is_reserved(node_id) {
    return api_error(
      409, "NodeUnavailable", "node belongs to an exclusive resource reservation",
      false,
    )
  }
  let intent : @nodelease.ExclusiveNodeLeaseIntent = {
    version: @nodelease.contract_version,
    idempotency_key: portal_lease_idempotency_prefix + review.request_id,
    lease_id: exclusive_lease_id,
    node_id,
    subject_ref: request.subject_ref,
    unix_username: request.submission.unix_username,
    access_credential_ref: "ssh-cert:\{exclusive_lease_id}",
    starts_unix_ms: request.submission.starts_unix_ms,
    expires_unix_ms: request.submission.expires_unix_ms,
  }
  let exclusive = try exclusive_leases.issue(intent, now_unix_ms) catch {
    @nodelease_store.ExclusiveLeaseStoreError::NodeUnavailable(_) =>
      return api_error(
        409, "NodeUnavailable", "node already has an exclusive lease", false,
      )
    @nodelease_store.ExclusiveLeaseStoreError::IdempotencyConflict(_) =>
      return api_error(
        409, "IdempotencyConflict", "approval identity conflicts with another lease",
        false,
      )
    _ =>
      return api_error(
        409, "ExclusiveLeaseRejected", "exclusive lease reservation was rejected",
        false,
      )
  } noraise {
    value => value
  }
  let approved = try
    portal.review_lease_request(review, Some(exclusive_lease_id), now_unix_ms)
  catch {
    error => return portal_error_reply(error)
  } noraise {
    value => value
  }
  self.publish_exclusive_lease_directive(exclusive, Cordoned)
  self.operator_audit(
    "portal.lease.approve",
    review.request_id,
    review.evidence_receipt,
  )
  json_reply(200, approved.to_json())
}

///|
async fn ApiService::handle_enterprise_portal(
  self : ApiService,
  verb : ApiMethod,
  path : String,
  headers : Map[String, String],
  body : String,
  allow_asserted_subject : Bool,
) -> HttpReply {
  guard self.portal_store is Some(portal) else {
    return api_error(
      503, "PortalUnavailable", "durable enterprise portal state is unavailable",
      true,
    )
  }
  if self_service_portal_account_path(path) {
    return self.handle_self_service_organizations(
      verb, path, headers, body, portal,
    )
  }
  if path.has_prefix("/v1/portal/operator/") {
    if !self.operator_authorized(headers) {
      return api_error(
        401, "Unauthenticated", "valid operator authority is required", false,
      )
    }
    match (verb, path) {
      (Get, "/v1/portal/operator/snapshot") =>
        return json_reply(200, portal.snapshot().to_json())
      (Get, _) if path.has_prefix("/v1/portal/operator/lease-requests/") => {
        guard path_identifier(path, "/v1/portal/operator/lease-requests/", "")
          is Some(request_id) &&
          portal.lease_request(request_id) is Some(lease_request) else {
          return api_error(
            404, "NotFound", "portal record was not found", false,
          )
        }
        return json_reply(200, lease_request.to_json())
      }
      (Get, _) if path.has_prefix("/v1/portal/operator/memberships/") => {
        guard path_identifier(path, "/v1/portal/operator/memberships/", "")
          is Some(membership_id) &&
          portal.membership(membership_id) is Some(membership) else {
          return api_error(
            404, "NotFound", "portal record was not found", false,
          )
        }
        return json_reply(200, membership.to_json())
      }
      (Post, "/v1/portal/operator/memberships") => {
        guard decode_portal_membership(body) is Some(membership) else {
          return api_error(400, "InvalidRequest", "invalid membership", false)
        }
        let persisted = try portal.put_membership(membership) catch {
          error => return portal_error_reply(error)
        } noraise {
          value => value
        }
        self.operator_audit(
          "portal.membership.create",
          persisted.membership_id,
          "portal:membership:\{persisted.membership_id}",
        )
        return json_reply(201, persisted.to_json())
      }
      (Post, "/v1/portal/operator/memberships:revoke") => {
        guard decode_membership_revocation(body)
          is Some((membership_id, expected_membership)) else {
          return api_error(
            400, "InvalidRequest", "invalid membership revocation", false,
          )
        }
        let revoked = try
          portal.revoke_membership(membership_id, expected_membership?)
        catch {
          @portal.PortalError::StaleGeneration =>
            return api_error(
              409, "MembershipChanged", "membership changed; refresh before retrying",
              true,
            )
          error => return portal_error_reply(error)
        } noraise {
          value => value
        }
        self.operator_audit(
          "portal.membership.revoke",
          revoked.membership_id,
          "portal:membership:\{revoked.membership_id}",
        )
        return json_reply(200, revoked.to_json())
      }
      (Post, "/v1/portal/operator/agreements") => {
        guard decode_portal_agreement(body) is Some(agreement) else {
          return api_error(
            400, "InvalidRequest", "invalid portal agreement", false,
          )
        }
        let persisted = try portal.publish_agreement(agreement) catch {
          error => return portal_error_reply(error)
        } noraise {
          value => value
        }
        self.operator_audit(
          "portal.agreement.publish",
          persisted.agreement_id,
          persisted.rendered_document_hash,
        )
        return json_reply(201, persisted.to_json())
      }
      (Post, "/v1/portal/operator/agreement-executions") =>
        return api_error(
          409, "VerifiedTransportRequired", "portal agreements execute only through the signed qualified-signature callback boundary",
          false,
        )
      (Post, "/v1/portal/operator/lease-reviews") => {
        guard decode_lease_review(body) is Some(review) else {
          return api_error(400, "InvalidRequest", "invalid lease review", false)
        }
        match review.decision {
          Approve => return self.approve_portal_lease(portal, review)
          Reject => {
            if review.node_id is Some(_) {
              return api_error(
                400, "InvalidRequest", "rejection cannot assign a node", false,
              )
            }
            let rejected = try {
              self.resource_mutex.acquire()
              defer self.resource_mutex.release()
              let now = @async.now()
              let rejected = portal.review_lease_request(review, None, now)
              if self.exclusive_lease_store is Some(leases) &&
                leases.lease("exclusive-" + review.request_id) is Some(lease) {
                self.cancel_undelivered_portal_lease(
                  leases, rejected, lease, now,
                )
              }
              rejected
            } catch {
              error => return portal_error_reply(error)
            } noraise {
              value => value
            }
            self.operator_audit(
              "portal.lease.reject",
              review.request_id,
              review.evidence_receipt,
            )
            return json_reply(200, rejected.to_json())
          }
        }
      }
      _ => return api_error(404, "NotFound", "route was not found", false)
    }
  }
  guard self.portal_subject(headers, allow_asserted_subject)
    is Some(subject_ref) else {
    return api_error(
      401, "Unauthenticated", "valid inference authority and verified enterprise identity are required",
      false,
    )
  }
  match (verb, path) {
    (Get, "/v1/portal/self/api-keys") => {
      guard self.access_store is Some(access) else {
        return api_error(
          503, "AccessStoreUnavailable", "API key state is unavailable", true,
        )
      }
      let view = try
        portal_view_for_request(portal, subject_ref, headers)
      catch {
        error => return portal_error_reply(error)
      } noraise {
        value => value
      }
      if !@portal.role_allows(view.membership.roles, Developer) {
        return json_reply(200, [])
      }
      let include_unbound = portal.credential_membership_active(
        subject_ref,
        view.membership.tenant_ref,
        view.membership.organization_id,
        None,
      )
      let private_access = self.private_workspace_authorized(
        view.membership.tenant_ref,
        subject_ref,
        @async.now(),
      )
      let company_models = self
        .company_active_models(
          view.membership.tenant_ref,
          view.membership.organization_id,
        )
        .map(value => value.1.model_alias)
      let keys = access.views_for_subject(
        view.membership.tenant_ref,
        subject_ref,
        organization_id=view.membership.organization_id,
        membership_id=view.membership.membership_id,
        include_unbound~,
      )
      let recent = self.recent_key_calls(keys)
      let rate = metered_rate_hint(self.inference_rate_card, @async.now())
      json_reply(
        200,
        Json::array(
          [
            for original in keys => {
              let key = self.key_source_view(original)
              let visible = if (
                  private_access &&
                  self.private_model_key_scope(
                    view.membership.tenant_ref,
                    key.allowed_models,
                    company_models~,
                  )
                ) ||
                (
                  key.maximum_requests == 0L &&
                  self.shared_trial_text_key_scope(
                    view.membership.organization_id,
                    view.membership.tenant_ref,
                    key.allowed_models,
                  )
                ) {
                { ..key, maximum_requests: 0L, }
              } else {
                key
              }
              with_recent_calls(visible, recent.get(key.key_id), rate~)
            }
          ],
        ),
      )
    }
    (Post, "/v1/portal/self/api-keys") => {
      guard decode_portal_api_key(body) is Some(intent) else {
        return api_error(
          400, "InvalidRequest", "invalid self-service API key intent", false,
        )
      }
      guard self.access_store is Some(access) else {
        return api_error(
          503, "AccessStoreUnavailable", "API key state is unavailable", true,
        )
      }
      let view = try
        portal_view_for_request(portal, subject_ref, headers)
      catch {
        error => return portal_error_reply(error)
      } noraise {
        value => value
      }
      if intent.expected_membership_id.map_or(false, id => {
          id != view.membership.membership_id
        }) {
        return credential_membership_changed()
      }
      if !@portal.role_allows(view.membership.roles, Developer) {
        return api_error(
          403, "PortalAccessDenied", "developer role is required", false,
        )
      }
      if self.management_database is Some(_) &&
        !self.commercial_project_exists(
          view.membership.organization_id,
          intent.project_id,
        ) {
        return api_error(
          409, "CommercialProjectRequired", "a project owned by the enterprise organization is required",
          false,
        )
      }
      let now = @async.now()
      let has_hosted_model = intent.allowed_models.any(model => {
        self.is_hosted_model(model)
      })
      let hosted_authority : @access.ApiAuthorization = {
        key_id: intent.key_id,
        tenant_ref: view.membership.tenant_ref,
        subject_ref,
        organization_id: view.membership.organization_id,
        project_id: intent.project_id,
      }
      if intent.expected_hosted_offer is Some(expected) &&
        (
          intent.allowed_models != [expected.model_alias] ||
          self.commercial_store
          .organization(view.membership.organization_id)
          .map_or(true, organization => {
            organization.state != Active ||
            organization.verification_ref is None
          }) ||
          self.hosted_offer_for(expected.model_alias, hosted_authority, now) !=
          Some(expected)
        ) {
        return api_error(
          409, "HostedApiOfferChanged", "reload the current offer and billing project before issuing a key",
          false,
        )
      }
      if has_hosted_model &&
        (
          intent.maximum_requests <= 0L ||
          intent.scopes.is_empty() ||
          !intent.scopes.all(scope => scope == ModelList || scope == Inference) ||
          !intent.allowed_models.all(model => {
            self.hosted_offer_for(model, hosted_authority, now) is Some(_)
          })
        ) {
        return api_error(
          403, "HostedApiAccessDenied", "choose the granted project, hosted models and a finite request quota",
          false,
        )
      }
      let duration_expires = match intent.lifetime_days {
        Some(days) if [1, 7, 30, 90, 365].contains(days) =>
          now + days.to_int64() * 86400000L
        Some(_) =>
          return api_error(
            400, "ApiKeyLifetimeInvalid", "API key lifetime must be 1, 7, 30, 90, or 365 days",
            false,
          )
        None => intent.expires_unix_ms
      }
      let private_access = self.private_workspace_authorized(
        view.membership.tenant_ref,
        subject_ref,
        now,
      )
      let dedicated = intent.expected_order_id is Some(_)
      if dedicated && (has_hosted_model || intent.maximum_requests <= 0L) {
        return api_error(
          400, "DedicatedKeyInvalid", "use a finite quota and the ordered model",
          false,
        )
      }
      let shared_trial_access = !dedicated &&
        self.shared_trial_text_key_scope(
          view.membership.organization_id,
          view.membership.tenant_ref,
          intent.allowed_models,
        )
      let trial = match self.account_store {
        Some(accounts) => accounts.active_trial_for_subject(subject_ref, now)
        None => None
      }
      if shared_trial_access && intent.maximum_requests != 0L {
        return api_error(
          400, "SharedTrialQuotaInvalid", "shared trial API keys must use the organization trial policy",
          false,
        )
      }
      let contract_active = has_hosted_model ||
        private_access ||
        shared_trial_access ||
        (match self.contract_document_store {
          Some(contract_store) =>
            self.has_effective_rental_authority(
              contract_store,
              view.membership.tenant_ref,
              subject_ref,
              now,
              organization_id=view.membership.organization_id,
            )
          None => false
        })
      let trial_expires = match (intent.lifetime_days, trial) {
        (Some(_), Some(value)) if !contract_active &&
          value.tenant_ref == view.membership.tenant_ref &&
          value.organization_id == view.membership.organization_id &&
          value.project_id == intent.project_id =>
          duration_expires.min(value.expires_unix_ms)
        _ => duration_expires
      }
      let trial_authority = match trial {
        Some(value) if !dedicated &&
          !contract_active &&
          value.tenant_ref == view.membership.tenant_ref &&
          value.organization_id == view.membership.organization_id &&
          value.project_id == intent.project_id &&
          value.api_key_id is None &&
          trial_expires <= value.expires_unix_ms &&
          (if value.maximum_requests == 0L {
            intent.maximum_requests == 0L
          } else {
            intent.maximum_requests > 0L &&
            intent.maximum_requests <= value.maximum_requests
          }) &&
          intent.scopes.all(scope => scope == ModelList || scope == Inference) &&
          intent.allowed_models.length() > 0 &&
          intent.allowed_models.all(model => {
            value.allowed_models.contains(model)
          }) => Some(value)
        _ => None
      }
      let unlimited_requests = (
          !dedicated &&
          self.unmetered_company_key_scope(
            view.membership.organization_id,
            view.membership.tenant_ref,
            intent.allowed_models,
            private_access~,
            subject=subject_ref,
            company_models=self
              .company_active_models(
                view.membership.tenant_ref,
                view.membership.organization_id,
              )
              .map(value => value.1.model_alias),
          )
        ) ||
        trial_authority.map_or(false, value => value.maximum_requests == 0L)
      if intent.maximum_requests == 0L && !unlimited_requests {
        return api_error(
          403, "RequestQuotaRequired", "unlimited keys require an authorized company model or shared trial model",
          false,
        )
      }
      let dedicated_order = if dedicated ||
        (!contract_active && trial_authority is None) {
        match (self.machine_commerce_store, self.deployment_store) {
          (Some(machine_store), Some(deployments)) => {
            let ready_deployment_ids : Map[String, Unit] = Map([])
            for operation in deployments.operations() {
              if operation.state == Ready && operation.endpoint is Some(_) {
                ready_deployment_ids[operation.deployment_id] = ()
              }
            }
            machine_store
            .orders_for_subject(subject_ref)
            .iter()
            .find_first(order => {
              intent.expected_order_id.map_or(true, id => order.order_id == id) &&
              order.offering_kind == DedicatedEndpoint &&
              order.state == Active &&
              order.organization_id == view.membership.organization_id &&
              order.tenant_ref == view.membership.tenant_ref &&
              order.project_id == intent.project_id &&
              order.active_started_unix_ms.map_or(false, started => {
                now < started + order.duration_seconds * 1000L
              }) &&
              order.requested_model_selector.map_or(false, model => {
                intent.allowed_models.length() == 1 &&
                intent.allowed_models[0] == model
              }) &&
              intent.scopes.length() > 0 &&
              intent.scopes.all(scope => {
                scope == ModelList || scope == Inference
              }) &&
              order.target_deployment_ref.map_or(false, deployment_id => {
                ready_deployment_ids.contains(deployment_id)
              })
            })
          }
          _ => None
        }
      } else {
        None
      }
      if dedicated && dedicated_order is None {
        return api_error(
          409, "DedicatedEndpointUnavailable", "refresh the selected order and check deployment readiness",
          true,
        )
      }
      if !contract_active && trial_authority is None && dedicated_order is None {
        return api_error(
          409, "EntitlementRequired", "an effective master lease, active trial, or paid dedicated order is required before issuing an API key",
          false,
        )
      }
      let reserve_binding : (async () -> Unit)? = match dedicated_order {
        Some(order) =>
          Some(() => {
            reserve_dedicated_key_binding(
              self.machine_commerce_store.unwrap(),
              order,
              intent.key_id,
              now,
            )
          })
        None => None
      }
      let effective_expires_unix_ms = match dedicated_order {
        Some(order) =>
          order.active_started_unix_ms
          .map(started => started + order.duration_seconds * 1000L)
          .unwrap_or(duration_expires)
          .min(duration_expires)
        None =>
          if trial_authority is Some(_) {
            trial_expires
          } else {
            duration_expires
          }
      }
      let model_sources = self.issue_model_sources(
        view.membership,
        intent,
        private_access,
        dedicated_order is Some(_) ||
        trial_authority is Some(_) ||
        has_hosted_model,
      )
      guard model_sources is Ok(sources) else { return missing_source_reply() }
      let model_sources = if sources.is_empty() { None } else { Some(sources) }
      let issued = try
        access.issue(
          {
            key_id: intent.key_id,
            tenant_ref: view.membership.tenant_ref,
            subject_ref,
            organization_id: view.membership.organization_id,
            project_id: intent.project_id,
            display_name: intent.display_name,
            scopes: intent.scopes,
            allowed_models: intent.allowed_models,
            expires_unix_ms: effective_expires_unix_ms,
            maximum_requests: if unlimited_requests {
              0L
            } else {
              intent.maximum_requests
            },
          },
          now,
          reserve_binding?,
          model_sources?,
          membership_id=view.membership.membership_id,
        )
      catch {
        DedicatedKeyBindingRejected =>
          return api_error(
            409, "ApiKeyBindingRejected", "the API key could not be bound to the paid dedicated order",
            true,
          )
        _ =>
          return api_error(
            409, "ApiKeyRejected", "self-service API key was rejected", false,
          )
      } noraise {
        value => value
      }
      if !self.issuing_membership_active(view.membership) {
        return credential_membership_changed()
      }
      match trial_authority {
        Some(value) =>
          match self.account_store {
            Some(accounts) =>
              ignore(
                accounts.bind_trial_api_key(
                  value.trial_id,
                  issued.credential.key_id,
                  now,
                ),
              ) catch {
                _ => {
                  ignore(
                    access.revoke_for_subject(
                      issued.credential.key_id,
                      view.membership.tenant_ref,
                      subject_ref,
                      now,
                      organization_id=view.membership.organization_id,
                    ),
                  ) catch {
                    _ => ()
                  }
                  return api_error(
                    409, "TrialApiKeyRejected", "the one-time trial API key was already issued",
                    false,
                  )
                }
              }
            None => ()
          }
        _ => ()
      }
      if trial_authority is Some(_) &&
        !self.issuing_membership_active(view.membership) {
        return credential_membership_changed()
      }
      json_reply(201, {
        "credential": issued.public_view().credential.to_json(),
        "secret": issued.secret,
        "allowed_models": Json(issued.credential.allowed_models),
        "trial_id": match trial_authority {
          Some(value) => Json::string(value.trial_id)
          None => Json::null()
        },
        "api_base_url": match self.client_launch_config {
          Some(config) => Json::string(config.public_api_base_url)
          None => Json::null()
        },
      })
    }
    (Post, _) if path.has_prefix("/v1/portal/self/api-keys/") &&
      (
        path.has_suffix(":source") ||
        path.has_suffix(":secret") ||
        path.has_suffix(":test") ||
        path.has_suffix(":test-stream")
      ) => {
      guard self.access_store is Some(access) else {
        return api_error(
          503, "AccessStoreUnavailable", "API key state is unavailable", true,
        )
      }
      let stream_only = path.has_suffix(":test-stream")
      let probe = stream_only || path.has_suffix(":test")
      let suffix = if path.has_suffix(":source") {
        ":source"
      } else if stream_only {
        ":test-stream"
      } else if probe {
        ":test"
      } else {
        ":secret"
      }
      let key_id = path["/v1/portal/self/api-keys/".length():path.length() -
      suffix.length()].to_owned()
      let view = try
        portal_view_for_request(portal, subject_ref, headers)
      catch {
        error => return portal_error_reply(error)
      } noraise {
        value => value
      }
      guard access.credential(key_id) is Some(credential) &&
        credential.subject_ref == subject_ref &&
        credential.tenant_ref == view.membership.tenant_ref &&
        credential.organization_id == Some(view.membership.organization_id) else {
        return key_secret_unavailable()
      }
      if suffix == ":source" {
        return self.bind_existing_source(
          access,
          view.membership,
          credential,
          body,
        )
      }
      let secret = try
        access.secret_for_subject(
          key_id,
          view.membership.tenant_ref,
          subject_ref,
          @async.now(),
          organization_id=view.membership.organization_id,
        )
      catch {
        _ => return key_secret_unavailable()
      } noraise {
        value => value
      }
      if !portal.credential_membership_active(
          subject_ref,
          view.membership.tenant_ref,
          view.membership.organization_id,
          credential.membership_id,
        ) {
        return key_secret_unavailable()
      }
      if probe {
        return self.test_company_api_key(secret, credential, body, stream_only~)
      }
      json_reply(200, { "key_id": key_id, "secret": secret })
    }
    (Post, _) if path.has_prefix("/v1/portal/self/api-keys/") &&
      path.has_suffix(":revoke") => {
      guard self.access_store is Some(access) else {
        return api_error(
          503, "AccessStoreUnavailable", "API key state is unavailable", true,
        )
      }
      let prefix = "/v1/portal/self/api-keys/".length()
      let suffix = ":revoke".length()
      let key_id = path[prefix:path.length() - suffix].to_owned()
      let view = try
        portal_view_for_request(portal, subject_ref, headers)
      catch {
        error => return portal_error_reply(error)
      } noraise {
        value => value
      }
      let revoked = try
        access.revoke_for_subject(
          key_id,
          view.membership.tenant_ref,
          subject_ref,
          @async.now(),
          organization_id=view.membership.organization_id,
        )
      catch {
        _ => return api_error(404, "NotFound", "API key was not found", false)
      } noraise {
        value => value
      }
      json_reply(200, {
        "key_id": revoked.key_id,
        "revoked_unix_ms": Json(revoked.revoked_unix_ms),
      })
    }
    (Get, "/v1/portal/self") => {
      let view = try
        portal_view_for_request(portal, subject_ref, headers)
      catch {
        error => return portal_error_reply(error)
      } noraise {
        value => value
      }
      json_reply(200, view.to_json())
    }
    (Get, "/v1/portal/self/commercial") => {
      let view = try
        portal_view_for_request(portal, subject_ref, headers)
      catch {
        error => return portal_error_reply(error)
      } noraise {
        value => value
      }
      if !@portal.role_allows(view.membership.roles, BillingViewer) {
        return api_error(
          403, "PortalAccessDenied", "billing role is required", false,
        )
      }
      let snapshot = try
        self.commercial_store.snapshot(view.membership.organization_id)
      catch {
        _ =>
          return api_error(
            404, "CommercialStateUnavailable", "organization commercial state is not configured",
            false,
          )
      } noraise {
        value => value
      }
      let customer_snapshot = {
        ..snapshot,
        usage_observations: [],
        role_grants: if view.membership.roles.contains(
            OrganizationAdministrator,
          ) {
          snapshot.role_grants
        } else {
          []
        },
      }
      json_reply(200, customer_snapshot.to_json())
    }
    (Get, "/v1/portal/self/provider-requests") => {
      let view = try
        portal_view_for_request(portal, subject_ref, headers)
      catch {
        error => return portal_error_reply(error)
      } noraise {
        value => value
      }
      self.commercial_mutex.acquire()
      defer self.commercial_mutex.release()
      let snapshot = self.commercial_integrations.snapshot(
        view.membership.organization_id,
      )
      let records = snapshot.records.filter(record => {
        match record.kind {
          Payment | PaymentRefund | TaxInvoice =>
            @portal.role_allows(view.membership.roles, BillingViewer)
          IdentityVerification =>
            view.membership.roles.contains(OrganizationAdministrator)
          QualifiedSignature =>
            if !@portal.role_allows(view.membership.roles, LegalSigner) {
              false
            } else {
              match
                self.commercial_integrations.record_by_id(record.record_id) {
                Some(raw) =>
                  match raw.entitlement_transaction_ref {
                    Some(link) if link.has_prefix("portal-agreement:") => {
                      let agreement_id = link["portal-agreement:".length():].to_owned()
                      view.agreements.any(agreement => {
                        agreement.agreement_id == agreement_id &&
                        agreement.signer_subject_ref == Some(subject_ref)
                      })
                    }
                    _ => false
                  }
                None => false
              }
            }
        }
      })
      let closed = self.closed_machine_checkouts(
        [
          for record in records if record.kind == Payment &&
          record.action_url is Some(_) => record.record_id
        ],
      )
      let records = records.map(record => {
        if closed.contains(record.record_id) {
          { ..record, action_url: None, action_expires_unix_ms: None, }
        } else {
          record
        }
      })
      json_reply(200, { ..snapshot, records, }.to_json())
    }
    (Post, "/v1/portal/payment-checkouts") => {
      let intent : ProviderPaymentCheckoutIntent? = try
        @json.from_json(@json.parse(body))
      catch {
        _ => None
      } noraise {
        value => Some(value)
      }
      guard intent is Some(value) else {
        return api_error(
          400, "InvalidRequest", "invalid payment checkout intent", false,
        )
      }
      self.create_payment_checkout(subject_ref, headers, value)
    }
    (Get, "/v1/portal/self/models") => {
      ignore(
        try portal_view_for_request(portal, subject_ref, headers) catch {
          error => return portal_error_reply(error)
        } noraise {
          value => value
        },
      )
      guard self.registry is Some(registry) else {
        return json_reply(
          200,
          Json(([] : Array[@portal.EnterpriseModelSummary])),
        )
      }
      let snapshot = registry.snapshot()
      let models : Array[@portal.EnterpriseModelSummary] = [
        for model in snapshot.models if model.state == Approved => {
          let alias_name = snapshot.aliases
            .iter()
            .find_first(value => {
              value.model_id == model.model_id && value.version == model.version
            })
            .map(value => value.name)
          {
            model_id: model.model_id,
            version: model.version,
            alias_name,
            compatible_architectures: model.compatible_architectures,
            minimum_memory_mib: model.minimum_memory_mib,
          }
        }
      ]
      json_reply(200, Json(models))
    }
    (Post, "/v1/portal/signature-requests") => {
      guard decode_signature_request(body) is Some(request) else {
        return api_error(
          400, "InvalidRequest", "invalid signature request", false,
        )
      }
      if !@contracts.valid_identifier(request.idempotency_key) {
        return api_error(
          400, "InvalidRequest", "invalid signature request idempotency key", false,
        )
      }
      if !self.commercial_provider_adapter_ready() {
        return api_error(
          503, "CommercialProviderUnavailable", "qualified-signature provider adapter is not ready",
          true,
        )
      }
      let self_view = try
        portal_view_for_request(portal, subject_ref, headers)
      catch {
        error => return portal_error_reply(error)
      } noraise {
        value => value
      }
      let existing = self_view.agreements
        .iter()
        .find_first(value => value.agreement_id == request.agreement_id)
      // Forward-repair a crash after the portal transition but before the
      // integration outbox commit. A same signer can safely requeue the stable
      // agreement generation even if the browser generated a new retry key.
      let persisted = match existing {
        Some(value) if value.state == SignatureRequested &&
          value.signer_subject_ref == Some(subject_ref) => value
        _ =>
          try
            portal.request_signature(subject_ref, request, @async.now())
          catch {
            error => return portal_error_reply(error)
          } noraise {
            value => value
          }
      }
      let stable_request_key = "\{persisted.agreement_id}:\{persisted.generation}:\{persisted.rendered_document_hash}"
      let digest = provider_request_digest(
        persisted.organization_id,
        stable_request_key,
      )
      let queued = try
        self.queue_provider_record({
          record_id: "signature-\{digest}",
          organization_id: persisted.organization_id,
          kind: QualifiedSignature,
          provider: self.commercial_provider_name.unwrap_or(""),
          environment: self.commercial_provider_environment.unwrap_or(""),
          external_ref: "envelope-\{digest}",
          state: Pending,
          expected_amount_minor: None,
          currency: None,
          money_scale: None,
          expected_document_hash: Some(persisted.rendered_document_hash),
          entitlement_transaction_ref: Some(
            "portal-agreement:\{persisted.agreement_id}",
          ),
          created_unix_ms: persisted.updated_unix_ms,
          updated_unix_ms: persisted.updated_unix_ms,
        })
      catch {
        _ =>
          return api_error(
            503, "CommercialPersistenceFailed", "signature request was retained but provider dispatch could not be queued",
            true,
          )
      } noraise {
        value => value
      }
      ignore(queued)
      json_reply(202, persisted.to_json())
    }
    (Post, "/v1/portal/lease-requests") => {
      guard decode_lease_submission(body) is Some(submission) else {
        return api_error(400, "InvalidRequest", "invalid lease request", false)
      }
      let persisted = try
        portal.submit_lease_request(subject_ref, submission, @async.now())
      catch {
        error => return portal_error_reply(error)
      } noraise {
        value => value
      }
      json_reply(201, persisted.to_json())
    }
    _ => api_error(404, "NotFound", "route was not found", false)
  }
}
