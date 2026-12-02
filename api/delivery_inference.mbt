///|
async fn ApiService::delivery_key_binding(
  self : ApiService,
  key_id : String,
) -> String? {
  guard self.client_handoff_store is Some(handoffs) else { return None }
  handoffs.snapshot().credentials
  .iter()
  .find_first(value => value.key_id == key_id)
  .bind(value => value.delivery_id)
}

///|
/// A bound credential never falls back to shared placement when its delivery
/// becomes unavailable. All callers, including cached-result paths, can use this
/// check before accepting a key or consuming quota.
async fn ApiService::delivery_binding(
  self : ApiService,
  authority : @access.ApiAuthorization,
) -> (@delivery.Operation?, HttpReply?) {
  guard self.delivery_key_binding(authority.key_id) is Some(id) else {
    return (None, None)
  }
  let denied = api_error(
    403, "DeliveryUnavailable", "the credential's delivery is not active", false,
  )
  guard self.delivery_store is Some(deliveries) &&
    self.scheduler is Some(scheduler) &&
    deliveries.operation(id) is Some(operation) &&
    (operation.stage == Ready || operation.stage == StartingWorkspace) &&
    operation.intent.tenant_id == authority.tenant_ref &&
    operation.intent.organization_id == authority.organization_id &&
    operation.intent.project_id == authority.project_id &&
    operation.intent.expires_at_ms > @async.now() &&
    operation.reservation_id is Some(reservation_id) &&
    scheduler.node_reservation(reservation_id) is Some(reservation) &&
    reservation.state == Reserved &&
    reservation.request.tenant_ref == authority.tenant_ref &&
    reservation.request.organization_id == authority.organization_id &&
    self.delivery_reservation_authorized(
      reservation,
      authority.tenant_ref,
      authority.organization_id,
      operation.intent.lease_id,
      operation.intent.authorization_ref,
      @async.now(),
    ) else {
    return (None, Some(denied))
  }
  guard self.workspace_directory is Some(directory) else {
    return (None, Some(denied))
  }
  if operation.model_service_id is Some(service_id) &&
    deliveries.model_service(service_id) is Some(service) {
    if service.runtime.stage != Ready ||
      !service.consumer_ids.contains(operation.operation_id) ||
      service.runtime.intent.expires_at_ms <= @async.now() {
      return (None, Some(denied))
    }
  }
  let source = directory.snapshot(@async.now()).leases
    .iter()
    .find_first(lease => lease.lease_id == operation.intent.lease_id)
  let source_active = match source {
    Some(lease) =>
      try {
        ignore(
          directory.authorize_subject_for_tenant_lease(
            lease.subject_ref,
            authority.tenant_ref,
            operation.intent.lease_id,
            Developer,
            @async.now(),
            grant_id=operation.intent.authorization_ref,
          ),
        )
        true
      } catch {
        _ => false
      }
    None => false
  }
  if !source_active {
    return (None, Some(denied))
  }
  let consumer_active = if operation.intent.kind == ModelApi {
    match self.deployment_store {
      Some(catalog) =>
        match
          catalog.template({
            template_id: operation.intent.template_id,
            version: operation.intent.template_version,
          }) {
          Some(template) =>
            match workspace_capability(template.capability) {
              Some(capability) =>
                try {
                  ignore(
                    directory.authorize_subject_for_tenant_capability(
                      authority.subject_ref,
                      authority.tenant_ref,
                      capability,
                      @async.now(),
                    ),
                  )
                  true
                } catch {
                  _ => false
                }
              None => false
            }
          None => false
        }
      None => false
    }
  } else {
    try {
      ignore(
        directory.authorize_subject_for_tenant_lease(
          authority.subject_ref,
          authority.tenant_ref,
          operation.intent.lease_id,
          Developer,
          @async.now(),
          grant_id=operation.intent.authorization_ref,
        ),
      )
      true
    } catch {
      _ => false
    }
  }
  if !consumer_active {
    return (None, Some(denied))
  }
  (Some(operation), None)
}
