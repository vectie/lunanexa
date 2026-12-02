///|
#derive(FromJson)
priv struct DeliveryAccessKeyRequest {
  request_id : String
}

///|
async fn ApiService::handle_delivery_access_key(
  self : ApiService,
  verb : ApiMethod,
  path : String,
  headers : Map[String, String],
  body : String,
  allow_asserted_subject : Bool,
) -> HttpReply {
  if verb != Post {
    return api_error(
      405, "MethodNotAllowed", "use POST to create a delivery API key", false,
    )
  }
  let prefix = "/v1/portal/self/deliveries/"
  let suffix = "/access-key"
  if !path.has_prefix(prefix) || !path.has_suffix(suffix) {
    return api_error(404, "NotFound", "delivery was not found", false)
  }
  let id = path[prefix.length():path.length() - suffix.length()].to_owned()
  let request : DeliveryAccessKeyRequest = try
    @json.from_json(@json.parse(body))
  catch {
    _ =>
      return api_error(
        400, "InvalidRequest", "a unique request_id is required", false,
      )
  } noraise {
    value => value
  }
  if !@contracts.valid_identifier(request.request_id) {
    return api_error(400, "InvalidRequest", "invalid request_id", false)
  }
  guard self.portal_store is Some(portal) &&
    self.portal_subject(headers, allow_asserted_subject) is Some(subject) else {
    return api_error(
      401, "Unauthenticated", "enterprise sign-in is required", false,
    )
  }
  let view = try portal_view_for_request(portal, subject, headers) catch {
    error => return portal_error_reply(error)
  } noraise {
    value => value
  }
  guard @portal.role_allows(view.membership.roles, Developer) &&
    self.delivery_store is Some(deliveries) &&
    self.scheduler is Some(scheduler) &&
    self.workspace_directory is Some(directory) &&
    self.client_handoff_store is Some(handoffs) &&
    self.client_launch_config is Some(config) &&
    self.deployment_store is Some(catalog) else {
    return api_error(
      403, "DeliveryAccessUnavailable", "developer access and delivery key configuration are required",
      false,
    )
  }
  guard deliveries.operation(id) is Some(operation) &&
    operation.intent.tenant_id == view.membership.tenant_ref &&
    operation.intent.organization_id == view.membership.organization_id else {
    return api_error(404, "NotFound", "delivery was not found", false)
  }
  let now = @async.now()
  guard operation.intent.kind == ModelApi &&
    operation.stage == Ready &&
    operation.intent.expires_at_ms > now &&
    operation.reservation_id is Some(reservation_id) &&
    scheduler.node_reservation(reservation_id) is Some(reservation) &&
    reservation.state == Reserved &&
    reservation.request.tenant_ref == operation.intent.tenant_id &&
    reservation.request.organization_id == operation.intent.organization_id &&
    self.delivery_reservation_authorized(
      reservation,
      operation.intent.tenant_id,
      operation.intent.organization_id,
      operation.intent.lease_id,
      operation.intent.authorization_ref,
      now,
    ) &&
    catalog.template({
      template_id: operation.intent.template_id,
      version: operation.intent.template_version,
    })
    is Some(template) else {
    return api_error(
      409, "DeliveryUnavailable", "the model API delivery is not ready or its authorization ended",
      true,
    )
  }
  // The running model belongs to the organization and project, while a key
  // belongs to one person. A colleague uses their own active capability lease;
  // the creator's lease still governs the model's physical lifetime.
  guard workspace_capability(template.capability) is Some(capability) else {
    return api_error(
      403, "CapabilityUnavailable", "this model is not a workspace inference capability",
      false,
    )
  }
  guard directory.snapshot(now).leases
    .iter()
    .find_first(lease => lease.lease_id == operation.intent.lease_id)
    is Some(source_lease) else {
    return api_error(
      409, "DeliveryUnavailable", "model service owner lease ended", false,
    )
  }
  let source_active = try {
    ignore(
      directory.authorize_subject_for_tenant_lease(
        source_lease.subject_ref,
        operation.intent.tenant_id,
        operation.intent.lease_id,
        Developer,
        now,
        grant_id=operation.intent.authorization_ref,
      ),
    )
    true
  } catch {
    _ => false
  }
  if !source_active {
    return api_error(
      409, "DeliveryUnavailable", "model service owner authority ended", false,
    )
  }
  let authorization = try
    directory.authorize_subject_for_tenant_capability(
      subject,
      view.membership.tenant_ref,
      capability,
      now,
    )
  catch {
    _ =>
      return api_error(
        403, "ActiveLeaseRequired", "an active personal model capability lease is required",
        false,
      )
  } noraise {
    value => value
  }
  if self.management_database is Some(_) &&
    !self.commercial_project_exists(
      operation.intent.organization_id,
      operation.intent.project_id,
    ) {
    return api_error(
      403, "ProjectUnavailable", "delivery project no longer belongs to this organization",
      false,
    )
  }
  if config.public_api_base_url.contains("://127.") ||
    config.public_api_base_url.contains("://localhost") ||
    config.public_api_base_url.contains("://[::1]") {
    return api_error(
      503, "PublicEndpointUnavailable", "publish the external model API endpoint first",
      false,
    )
  }
  let expiry = operation.intent.expires_at_ms
    .min(authorization.lease.expires_unix_ms)
    .min(reservation.request.expires_unix_ms)
    .min(authorization.access_grant.expires_unix_ms)
  let handoff_expiry = (now + 60000L).min(expiry - 1L)
  if handoff_expiry <= now {
    return api_error(
      409, "ActiveLeaseRequired", "delivery access is ending", false,
    )
  }
  let issued = try
    handoffs.issue(
      {
        request_id: "delivery-api-" +
        webide_access_package_fingerprint(
          id + ":" + subject,
          request.request_id,
        ),
        client_id: "delivery-model-api",
        tenant_ref: operation.intent.tenant_id,
        subject_ref: subject,
        organization_id: operation.intent.organization_id,
        project_id: operation.intent.project_id,
        display_name: "Model API delivery",
        allowed_models: [template.model_selector],
        handoff_expires_unix_ms: handoff_expiry,
        credential_expires_unix_ms: expiry,
        maximum_requests: config.maximum_requests,
      },
      now,
      delivery_id=id,
      membership_id=view.membership.membership_id,
    )
  catch {
    error => return client_handoff_error_reply(error)
  } noraise {
    value => value
  }
  let redeemed = try
    handoffs.redeem(issued.handoff_code, "delivery-model-api", now, authorize_record=record => {
      self.authorize_client_handoff_record(record)
    })
  catch {
    error => return client_handoff_error_reply(error)
  } noraise {
    value => value
  }
  if !self.issuing_membership_active(view.membership) {
    return credential_membership_changed()
  }
  if !self.credential_account_active(redeemed.subject_ref) {
    return client_handoff_error_reply(
      @client_handoff.ClientHandoffError::Unauthorized,
    )
  }
  self.operator_audit("delivery.access-key.created", id, redeemed.api_key_id)
  json_reply(201, {
    "delivery_id": id,
    "key_id": redeemed.api_key_id,
    "api_secret": redeemed.api_secret,
    "model": template.model_selector,
    "base_url": config.public_api_base_url,
    "expires_unix_ms": Json(expiry),
    "maximum_requests": Json(config.maximum_requests),
    "one_time": true,
  })
}
