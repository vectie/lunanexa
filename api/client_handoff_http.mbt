///|
fn client_handoff_path(path : String) -> Bool {
  path == "/v1/client-handoffs:redeem" ||
  path == "/v1/portal/self/client" ||
  path == "/v1/portal/self/clients" ||
  path == "/v1/portal/self/client-handoffs" ||
  (
    path.has_prefix("/v1/portal/self/client-handoffs/") &&
    path.has_suffix(":revoke")
  )
}

///|
fn ApiService::client_launch_uri(
  self : ApiService,
  config : @client_handoff.ClientLaunchConfig,
  subject_ref : String,
) -> String? {
  if config.client_id != "desktop-workspace" {
    return Some(config.launch_uri)
  }
  self.personal_desktop_launches
  .iter()
  .find_first(launch => launch.subject_ref == subject_ref)
  .map(launch => launch.launch_uri)
}

///|
#derive(FromJson)
priv struct PortalClientHandoffIntent {
  request_id : String
  client_id : String
  project_id : String
  allowed_models : Array[String]
  order_id : String?
  delivery_id : String?
}

///|
#derive(FromJson)
priv struct ClientHandoffRedemptionRequest {
  client_id : String
  handoff_code : String
}

///|
fn decode_portal_client_handoff(body : String) -> PortalClientHandoffIntent? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_client_handoff_redemption(
  body : String,
) -> ClientHandoffRedemptionRequest? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn client_handoff_error_reply(error : Error) -> HttpReply {
  match error {
    @client_handoff.ClientHandoffError::AlreadyRedeemed =>
      api_error(
        409, "HandoffAlreadyRedeemed", "client handoff is single use", false,
      )
    @client_handoff.ClientHandoffError::Expired =>
      api_error(409, "HandoffExpired", "client handoff has expired", false)
    @client_handoff.ClientHandoffError::Revoked =>
      api_error(409, "HandoffRevoked", "client handoff was revoked", false)
    @client_handoff.ClientHandoffError::ClientMismatch =>
      api_error(
        403, "ClientMismatch", "client handoff is bound to another client", false,
      )
    @client_handoff.ClientHandoffError::IdempotencyConflict =>
      api_error(
        409, "IdempotencyConflict", "request identifier is already bound", false,
      )
    @client_handoff.ClientHandoffError::QuotaExceeded =>
      api_error(
        429, "QuotaExceeded", "client credential quota is exhausted", false,
      )
    @client_handoff.ClientHandoffError::NotFound
    | @client_handoff.ClientHandoffError::Unauthorized =>
      api_error(404, "NotFound", "client handoff was not found", false)
    _ =>
      api_error(
        400, "ClientHandoffRejected", "client handoff was rejected", false,
      )
  }
}

///|
async fn ApiService::configured_model_allowed(
  self : ApiService,
  model : String,
) -> Bool {
  if !@contracts.valid_identifier(model) {
    return false
  }
  match self.registry {
    Some(registry) =>
      registry.snapshot().aliases.any(model_alias => model_alias.name == model) catch {
        _ => false
      }
    None => false
  }
}

///|
/// Limit health checks to aliases that can actually appear in this catalog.
/// A client without a policy still sees the full approved set.
fn ApiService::catalog_candidates(
  self : ApiService,
  approved : Array[String],
  clients : Array[String],
) -> Array[String] {
  approved.filter(model_id => {
    clients.any(client => {
      self.client_model_policies
      .get(client)
      .map_or(true, policy => policy.contains(model_id))
    })
  })
}

///|
async fn ApiService::serving_client_model_aliases(
  self : ApiService,
  approved : Array[String],
  tenant_ref~ : String = "",
  organization_id~ : String = "",
  pending~ : Array[String]? = None,
) -> Array[String] {
  guard !approved.is_empty() else { return [] }
  let external_media : Array[String] = []
  let shared_trial : Array[String] = []
  if self.shared_trial_text_route is Some(route) &&
    route.tenant_ref == tenant_ref &&
    approved.contains(route.model_alias) &&
    self.shared_trial_text_offering(
      organization_id,
      tenant_ref,
      route.model_alias,
    )
    is Some(offering) &&
    offering.node_id == route.node_id &&
    self.client_probe(
      pending,
      SharedText(route.node_id, route.model_alias),
      route.model_alias,
      () => {
        self.external_route_observation(route).0 &&
        self.shared_trial_offering_view(offering, @async.now())
        is { "service_responding": true, .. }
      },
    ) {
    shared_trial.push(route.model_alias)
  }
  for provider in self.external_media_providers {
    if provider.active &&
      provider.tenant_ref == tenant_ref &&
      approved.contains(provider.profile.model) &&
      !external_media.contains(provider.profile.model) &&
      self.client_probe(
        pending,
        Media(provider.provider_id, provider.generation),
        provider.profile.model,
        () => self.external_media_ready(provider),
      ) {
      external_media.push(provider.profile.model)
    }
  }
  guard self.deployment_store is Some(deployments) else {
    if !self.external_media_providers.is_empty() {
      if self.external_text_route is Some(route) &&
        route.tenant_ref == tenant_ref &&
        approved.contains(route.model_alias) &&
        self.client_probe(pending, ExternalText, route.model_alias, () => {
          self.external_text_ready()
        }) {
        external_media.push(route.model_alias)
      }
      return approved.filter(model => {
        external_media.contains(model) || shared_trial.contains(model)
      })
    }
    return match self.external_text_route {
      Some(route) if tenant_ref == route.tenant_ref &&
        approved.contains(route.model_alias) &&
        self.client_probe(pending, ExternalText, route.model_alias, () => {
          self.external_text_ready()
        }) =>
        approved.filter(model_alias => {
          model_alias == route.model_alias || shared_trial.contains(model_alias)
        })
      Some(_) => shared_trial
      None =>
        match self.shared_trial_text_route {
          Some(route) if route.tenant_ref == tenant_ref =>
            approved.filter(model => {
              model != route.model_alias || shared_trial.contains(model)
            })
          _ => approved
        }
    }
  }
  let serving = [
    for operation in deployments.operations() if operation.state == Ready &&
    operation.endpoint is Some(_) &&
    operation.plan.intent.target_node_id is None &&
    operation.plan.template is Some(_) => {
      let template = operation.plan.template.unwrap()
      template.model_selector
    }
  ]
  for offering in self.shared_trial_offerings {
    if offering.kind == "Text" &&
      shared_trial_offering_visible(offering, organization_id, tenant_ref) &&
      self.managed_shared_trial_operation(offering.node_id) is Some(operation) &&
      self.managed_shared_trial_route(offering, operation) is Some(route) &&
      !serving.contains(route.model_alias) {
      serving.push(route.model_alias)
    }
  }
  let company_models = self.company_active_models(tenant_ref, organization_id)
  for (service, revision) in company_models {
    if approved.contains(revision.model_alias) &&
      !serving.contains(revision.model_alias) &&
      self.company_revision_route(service, revision) is Some(_) {
      serving.push(revision.model_alias)
    }
  }
  for model in external_media {
    if !serving.contains(model) {
      serving.push(model)
    }
  }
  if self.delivery_store is Some(deliveries) {
    for operation in deliveries.operations() {
      if operation.intent.kind == ModelApi &&
        operation.stage == Ready &&
        operation.intent.tenant_id == tenant_ref &&
        operation.intent.expires_at_ms > @async.now() &&
        deployments.template({
          template_id: operation.intent.template_id,
          version: operation.intent.template_version,
        })
        is Some(template) &&
        !serving.contains(template.model_selector) {
        serving.push(template.model_selector)
      }
    }
  }
  if self.external_text_route is Some(route) &&
    tenant_ref == route.tenant_ref &&
    approved.contains(route.model_alias) &&
    !serving.contains(route.model_alias) &&
    !company_models.any(value => value.0.model_alias == route.model_alias) &&
    self.client_probe(pending, ExternalText, route.model_alias, () => {
      self.external_text_ready()
    }) {
    serving.push(route.model_alias)
  }
  for model in shared_trial {
    if !serving.contains(model) {
      serving.push(model)
    }
  }
  approved.filter(model_alias => serving.contains(model_alias))
}

///|
async fn ApiService::authorize_client_handoff_record(
  self : ApiService,
  record : @client_handoff.ClientHandoffRecord,
) -> Bool {
  guard record.organization_id is Some(organization_id) else { return false }
  self.credential_membership_active(
    record.subject_ref,
    record.tenant_ref,
    organization_id,
    record.membership_id,
  ) &&
  self.credential_account_active(record.subject_ref)
}

///|
async fn ApiService::handle_client_handoff(
  self : ApiService,
  verb : ApiMethod,
  path : String,
  headers : Map[String, String],
  body : String,
  allow_asserted_subject : Bool,
) -> HttpReply {
  guard self.client_handoff_store is Some(handoffs) &&
    self.client_launch_config is Some(config) else {
    return api_error(
      503, "ClientHandoffUnavailable", "desktop workspace integration is not configured",
      true,
    )
  }
  let configs = [config, ..self.additional_client_launch_configs]
  if path == "/v1/client-handoffs:redeem" {
    if verb != Post {
      return api_error(405, "MethodNotAllowed", "POST required", false)
    }
    guard decode_client_handoff_redemption(body) is Some(request) else {
      return api_error(
        400, "InvalidRequest", "invalid client handoff redemption", false,
      )
    }
    guard configs.filter(config => config.client_id == request.client_id).get(0)
      is Some(config) else {
      return api_error(403, "ClientMismatch", "client is not configured", false)
    }
    let now = @async.now()
    let redeemed = try
      handoffs.redeem(request.handoff_code, request.client_id, now, authorize_record=record => {
        self.authorize_client_handoff_record(record)
      })
    catch {
      error => return client_handoff_error_reply(error)
    } noraise {
      value => value
    }
    // Redemption is fail-closed and burns the one-time code when the owning
    // lease or contract has disappeared. This prevents a stale browser page
    // from reactivating access after early termination.
    let authorized = match self.workspace_directory {
      Some(directory) =>
        try {
          ignore(
            directory.authorize_subject_for_tenant(
              redeemed.subject_ref,
              redeemed.tenant_ref,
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
    let contracted = self.private_workspace_key_authorized(
        redeemed.api_key_id,
        redeemed.tenant_ref,
        redeemed.subject_ref,
        now,
      ) ||
      (match self.contract_document_store {
        Some(contracts) =>
          self.has_effective_rental_authority(
            contracts,
            redeemed.tenant_ref,
            redeemed.subject_ref,
            now,
            organization_id=redeemed.organization_id,
          )
        None => false
      }) ||
      self.has_active_organization_allocation(
        redeemed.tenant_ref,
        redeemed.organization_id,
        redeemed.subject_ref,
        now,
      )
    let authority : @access.ApiAuthorization = {
      key_id: redeemed.api_key_id,
      tenant_ref: redeemed.tenant_ref,
      subject_ref: redeemed.subject_ref,
      organization_id: redeemed.organization_id,
      project_id: redeemed.project_id,
    }
    let (_, delivery_denied) = self.delivery_binding(authority)
    let (_, order_denied) = self.dedicated_order_binding(
      authority,
      None,
      @async.now(),
    )
    let owner_active = self.credential_membership_active(
        redeemed.subject_ref,
        redeemed.tenant_ref,
        redeemed.organization_id,
        redeemed.membership_id,
      ) &&
      self.credential_account_active(redeemed.subject_ref)
    if !authorized ||
      !contracted ||
      !owner_active ||
      delivery_denied is Some(_) ||
      order_denied is Some(_) ||
      !config.allows_organization(redeemed.organization_id) {
      ignore(
        try
          handoffs.revoke_for_subject(
            redeemed.handoff_id,
            redeemed.tenant_ref,
            redeemed.subject_ref,
            now,
            organization_id=redeemed.organization_id,
          )
        catch {
          _ => ()
        } noraise {
          _ => ()
        },
      )
      if !owner_active {
        return client_handoff_error_reply(
          @client_handoff.ClientHandoffError::Unauthorized,
        )
      }
      if order_denied is Some(reply) {
        return reply
      }
      return api_error(
        409, "ActiveLeaseRequired", "an active workspace lease and effective master lease are required",
        false,
      )
    }
    self.with_audit_lock(() => {
      self.store.append_audit(
        self.next_audit(
          "desktop-client:\{redeemed.client_id}",
          "workspace.client-handoff.redeem",
          redeemed.handoff_id,
          "pending",
          "redeemed",
          "accepted",
          "client-handoff:\{redeemed.api_key_id}",
          now,
        ),
      )
    })
    let response : Json = {
      "version": @client_handoff.contract_version,
      "handoff_id": redeemed.handoff_id,
      "client_id": redeemed.client_id,
      "api_key_id": redeemed.api_key_id,
      "api_secret": redeemed.api_secret,
      "api_base_url": config.public_api_base_url,
      "tenant_ref": redeemed.tenant_ref,
      "subject_ref": redeemed.subject_ref,
      "organization_id": redeemed.organization_id,
      "project_id": redeemed.project_id,
      "allowed_models": Json(redeemed.allowed_models),
      "expires_unix_ms": Json(redeemed.expires_unix_ms),
      "maximum_requests": Json(redeemed.maximum_requests),
      "one_time": true,
    }
    if redeemed.delivery_id is Some(delivery_id) && response is Object(fields) {
      fields["delivery_id"] = Json(delivery_id)
    }
    return json_reply(200, response)
  }
  guard self.portal_store is Some(portal) &&
    self.portal_subject(headers, allow_asserted_subject) is Some(subject_ref) else {
    return api_error(
      401, "Unauthenticated", "verified enterprise identity is required", false,
    )
  }
  let portal_view = try
    portal_view_for_request(portal, subject_ref, headers)
  catch {
    error => return portal_error_reply(error)
  } noraise {
    value => value
  }
  if !@portal.role_allows(portal_view.membership.roles, Developer) {
    return api_error(
      403, "PortalAccessDenied", "developer role is required", false,
    )
  }
  match (verb, path) {
    (Get, "/v1/portal/self/client" | "/v1/portal/self/clients") => {
      let now = @async.now()
      let contract_ready = self.private_cloud_workspace_access ||
        self.has_active_organization_allocation(
          portal_view.membership.tenant_ref,
          portal_view.membership.organization_id,
          subject_ref,
          now,
        ) ||
        (match self.contract_document_store {
          Some(contracts) =>
            self.has_effective_rental_authority(
              contracts,
              portal_view.membership.tenant_ref,
              subject_ref,
              now,
              organization_id=portal_view.membership.organization_id,
            )
          None => false
        })
      let workspace_ready = match self.workspace_directory {
        Some(directory) =>
          try {
            ignore(
              directory.authorize_subject_for_tenant(
                subject_ref,
                portal_view.membership.tenant_ref,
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
      let published = configs.filter(config => {
        config.allows_organization(portal_view.membership.organization_id)
      })
      let private_route = private_chat_grant()
      let pending : Array[String] = []
      let aliases = self.serving_client_model_aliases(
        self.catalog_candidates(
          access_package_approved_aliases(self.registry).filter(model => {
            !private_route.map_or(false, grant => grant.model == model)
          }),
          published.map(config => config.client_id),
        ),
        tenant_ref=portal_view.membership.tenant_ref,
        organization_id=portal_view.membership.organization_id,
        pending=Some(pending),
      )
      let private_alias = match private_route {
        Some(grant) if published.any(c => {
            self.client_grant_enabled(c.client_id, grant.model)
          }) &&
          self.client_private_ready(
            grant,
            portal_view.membership.tenant_ref,
            portal_view.membership.organization_id,
            subject_ref,
            Some(pending),
          ) => Some(grant.model)
        _ => None
      }
      let blockers : Array[String] = []
      if !contract_ready {
        blockers.push("MasterLeaseRequired")
      }
      if !workspace_ready {
        blockers.push("ActiveWorkspaceLeaseRequired")
      }
      let legacy_binding_allowed = portal.credential_membership_active(
        subject_ref,
        portal_view.membership.tenant_ref,
        portal_view.membership.organization_id,
        None,
      )
      let subject_handoffs = handoffs.views_for_subject(
        portal_view.membership.tenant_ref,
        subject_ref,
        organization_id=portal_view.membership.organization_id,
        membership_id=portal_view.membership.membership_id,
        legacy_binding_allowed~,
      )
      let views = published.map(config => {
        let aliases = self.client_models(config.client_id, aliases).copy()
        if private_alias is Some(model) &&
          self.client_grant_enabled(config.client_id, model) {
          aliases.push(model)
        }
        let launch_uri = self.client_launch_uri(config, subject_ref)
        let model_required = !self.gpu_container_offering.map_or(false, offering => {
          offering.client_id == config.client_id
        })
        let client_blockers = blockers.copy()
        let checking = model_required &&
          pending.any(model => {
            if private_route.map_or(false, g => g.model == model) {
              self.client_grant_enabled(config.client_id, model)
            } else {
              !self.client_models(config.client_id, [model]).is_empty()
            }
          })
        if model_required && aliases.is_empty() {
          client_blockers.push(
            if !checking {
              "ServingModelRequired"
            } else {
              "ModelStatusPending"
            },
          )
        }
        if launch_uri is None {
          client_blockers.push("PersonalWorkspaceNotConfigured")
        }
        (
          {
            "client_id": config.client_id,
            "display_name": config.display_name,
            "launch_uri": launch_uri.unwrap_or(""),
            "handoff_lifetime_ms": Json(config.handoff_lifetime_ms),
            "contract_required": !self.private_cloud_workspace_access,
            "contract_ready": contract_ready,
            "workspace_ready": workspace_ready,
            "models_ready": aliases.length() > 0,
            "model_required": model_required,
            "models_pending": checking,
            "ready": client_blockers.length() == 0,
            "blocker_codes": Json(client_blockers),
            "approved_model_aliases": Json(aliases),
            "handoffs": Json(
              subject_handoffs.filter(handoff => {
                handoff.client_id == config.client_id
              }),
            ),
          } : Json)
      })
      if path == "/v1/portal/self/client" {
        match views.get(0) {
          Some(view) => json_reply(200, view)
          None =>
            api_error(
              404, "NotFound", "no client is published for this organization", false,
            )
        }
      } else {
        json_reply(200, Json(views))
      }
    }
    (Post, "/v1/portal/self/client-handoffs") => {
      guard decode_portal_client_handoff(body) is Some(intent) &&
        configs.filter(config => config.client_id == intent.client_id).get(0)
        is Some(config) &&
        (intent.allowed_models.length() > 0 || intent.delivery_id is Some(_)) else {
        return api_error(
          400, "InvalidRequest", "invalid client handoff intent", false,
        )
      }
      guard config.allows_organization(portal_view.membership.organization_id) else {
        return api_error(
          404, "NotFound", "client is not published for this organization", false,
        )
      }
      guard self.client_launch_uri(config, subject_ref) is Some(launch_uri) else {
        return api_error(
          503, "PersonalWorkspaceNotConfigured", "a personal MoonDesk launch is not configured for this account",
          false,
        )
      }
      let requested = self.client_models(
        intent.client_id,
        intent.allowed_models,
      )
      let private_route = private_chat_grant()
      let serving_aliases = self.serving_client_model_aliases(
        access_package_approved_aliases(self.registry).filter(model_id => {
          requested.contains(model_id) &&
          !private_route.map_or(false, g => model_id == g.model)
        }),
        tenant_ref=portal_view.membership.tenant_ref,
        organization_id=portal_view.membership.organization_id,
      )
      for model in intent.allowed_models {
        let available = match private_route {
          Some(grant) if grant.model == model =>
            intent.delivery_id is None &&
            self.client_grant_enabled(intent.client_id, model) &&
            self.client_private_ready(
              grant,
              portal_view.membership.tenant_ref,
              portal_view.membership.organization_id,
              subject_ref,
              None,
            )
          _ =>
            serving_aliases.contains(model) &&
            self.configured_model_allowed(model)
        }
        if !requested.contains(model) || !available {
          return api_error(
            400, "InvalidRequest", "client handoff contains an unavailable model",
            false,
          )
        }
      }
      if self.management_database is Some(_) &&
        !self.commercial_project_exists(
          portal_view.membership.organization_id,
          intent.project_id,
        ) {
        return api_error(
          409, "CommercialProjectRequired", "a project owned by the enterprise organization is required",
          false,
        )
      }
      let now = @async.now()
      let paid_order = match intent.order_id {
        Some(order_id) => {
          guard self.machine_commerce_store is Some(machine_store) &&
            machine_store.order(order_id) is Some(order) &&
            order.tenant_ref == portal_view.membership.tenant_ref &&
            order.organization_id == portal_view.membership.organization_id &&
            order.project_id == intent.project_id &&
            order.purchaser_subject_ref == subject_ref else {
            return api_error(
              404, "NotFound", "dedicated machine order was not found", false,
            )
          }
          guard order.offering_kind == DedicatedEndpoint &&
            order.state == Active &&
            order.requested_model_selector is Some(selected) &&
            intent.allowed_models == [selected] &&
            order.active_started_unix_ms is Some(started) &&
            started + order.duration_seconds * 1000L > now &&
            order.target_deployment_ref is Some(deployment_id) &&
            self.deployment_store is Some(deployments) &&
            deployments.deployment(deployment_id) is Some(operation) &&
            operation.state == Ready &&
            operation.endpoint is Some(_) else {
            return api_error(
              409, "DedicatedEndpointUnavailable", "the selected paid endpoint is not active and ready",
              true,
            )
          }
          Some(order)
        }
        None => None
      }
      guard (self.private_cloud_workspace_access && paid_order is None) ||
        self.has_active_organization_allocation(
          portal_view.membership.tenant_ref,
          portal_view.membership.organization_id,
          subject_ref,
          now,
        ) ||
        (
          self.contract_document_store is Some(contract_store) &&
          self.has_effective_rental_authority(
            contract_store,
            portal_view.membership.tenant_ref,
            subject_ref,
            now,
            organization_id=portal_view.membership.organization_id,
          )
        ) else {
        return api_error(
          409, "MasterLeaseRequired", "an effective master lease is required", false,
        )
      }
      guard self.workspace_directory is Some(directory) else {
        return api_error(
          503, "WorkspaceUnavailable", "workspace authority is unavailable", true,
        )
      }
      let workspace = try
        directory.authorize_subject_for_tenant(
          subject_ref,
          portal_view.membership.tenant_ref,
          Developer,
          now,
        )
      catch {
        _ =>
          return api_error(
            409, "ActiveLeaseRequired", "an active workspace lease is required",
            false,
          )
      } noraise {
        value => value
      }
      let delivery = match intent.delivery_id {
        None => None
        Some(id) => {
          guard self.delivery_store is Some(deliveries) &&
            deliveries.operation(id) is Some(operation) &&
            operation.intent.tenant_id == portal_view.membership.tenant_ref &&
            operation.intent.organization_id ==
            portal_view.membership.organization_id &&
            operation.intent.project_id == intent.project_id &&
            (
              operation.intent.kind == ModelApi ||
              operation.intent.lease_id == workspace.lease.lease_id
            ) &&
            (operation.stage == StartingWorkspace || operation.stage == Ready) &&
            operation.intent.expires_at_ms > now &&
            paid_order is None else {
            return api_error(
              409, "DeliveryUnavailable", "selected delivery is not ready for workspace launch",
              true,
            )
          }
          if operation.intent.kind == ModelApi {
            guard self.client_launch_config is Some(webide_config) &&
              intent.client_id == webide_config.client_id &&
              operation.stage == Ready &&
              operation.reservation_id is Some(reservation_id) &&
              self.scheduler is Some(scheduler) &&
              scheduler.node_reservation(reservation_id) is Some(reservation) &&
              reservation.state == Reserved &&
              reservation.request.tenant_ref == operation.intent.tenant_id &&
              reservation.request.organization_id ==
              operation.intent.organization_id &&
              self.delivery_reservation_authorized(
                reservation,
                operation.intent.tenant_id,
                operation.intent.organization_id,
                operation.intent.lease_id,
                operation.intent.authorization_ref,
                now,
              ) &&
              self.deployment_store is Some(catalog) &&
              catalog.template({
                template_id: operation.intent.template_id,
                version: operation.intent.template_version,
              })
              is Some(template) &&
              intent.allowed_models == [template.model_selector] &&
              workspace_capability(template.capability) is Some(capability) else {
              return api_error(
                409, "DeliveryUnavailable", "shared model service is not ready",
                true,
              )
            }
            // The service owner's resource grant controls physical lifetime;
            // the colleague's own grant controls only their WebIDE access.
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
            let consumer_active = try {
              ignore(
                directory.authorize_subject_for_tenant_capability(
                  subject_ref,
                  portal_view.membership.tenant_ref,
                  capability,
                  now,
                ),
              )
              true
            } catch {
              _ => false
            }
            if !source_active || !consumer_active {
              return api_error(
                403, "ActiveLeaseRequired", "personal or service owner authority ended",
                false,
              )
            }
          } else if operation.intent.kind == GpuContainer {
            guard self.gpu_container_offering is Some(offering) &&
              offering.template_id == operation.intent.template_id &&
              offering.version == operation.intent.template_version &&
              intent.client_id == offering.client_id &&
              intent.allowed_models.is_empty() else {
              return api_error(
                409, "ContainerClientRequired", "select this container offering's terminal client without model access",
                false,
              )
            }
          } else {
            guard self.deployment_store is Some(catalog) &&
              catalog.template({
                template_id: operation.intent.template_id,
                version: operation.intent.template_version,
              })
              is Some(template) &&
              intent.allowed_models == [template.model_selector] else {
              return api_error(
                409, "DeliveryUnavailable", "workspace model scope does not match its template",
                false,
              )
            }
          }
          Some(operation)
        }
      }
      let credential_expiry = match paid_order {
        Some(order) =>
          (order.active_started_unix_ms.unwrap() +
          order.duration_seconds * 1000L).min(workspace.lease.expires_unix_ms)
        None =>
          match delivery {
            Some(operation) =>
              operation.intent.expires_at_ms.min(
                workspace.lease.expires_unix_ms,
              )
            None => workspace.lease.expires_unix_ms
          }
      }
      let requested_handoff_expiry = now + config.handoff_lifetime_ms
      let handoff_expiry = if requested_handoff_expiry < credential_expiry {
        requested_handoff_expiry
      } else {
        credential_expiry - 1L
      }
      if handoff_expiry <= now {
        return api_error(
          409, "ActiveLeaseRequired", "the workspace lease is ending", false,
        )
      }
      let issued = try
        handoffs.issue(
          {
            request_id: intent.request_id,
            client_id: intent.client_id,
            tenant_ref: portal_view.membership.tenant_ref,
            subject_ref,
            organization_id: portal_view.membership.organization_id,
            project_id: intent.project_id,
            display_name: config.display_name,
            allowed_models: intent.allowed_models,
            handoff_expires_unix_ms: handoff_expiry,
            credential_expires_unix_ms: credential_expiry,
            maximum_requests: if paid_order is None &&
              delivery is None &&
              self.client_text_scope(
                portal_view.membership.organization_id,
                portal_view.membership.tenant_ref,
                subject_ref,
                intent.client_id,
                intent.allowed_models,
              ) {
              0L
            } else {
              config.maximum_requests
            },
          },
          now,
          delivery_id?=intent.delivery_id,
          membership_id=portal_view.membership.membership_id,
          allow_model_free=delivery.map_or(false, operation => {
            operation.intent.kind == GpuContainer
          }),
        )
      catch {
        error => return client_handoff_error_reply(error)
      } noraise {
        value => value
      }
      // The one-time code is not exposed until the identifier binding is
      // durable. A partial failure leaves an unusable, revoked credential,
      // never an accidentally shared-model fallback for a paid launch.
      if paid_order is Some(order) {
        let binding_ok = try {
          guard self.machine_commerce_store is Some(machine_store) &&
            handoffs
            .views_for_subject(
              order.tenant_ref,
              subject_ref,
              organization_id=order.organization_id,
              membership_id=portal_view.membership.membership_id,
              legacy_binding_allowed=false,
            )
            .filter(view => view.handoff_id == issued.handoff_id)
            .get(0)
            is Some(view) else {
            raise Failure("handoff binding unavailable")
          }
          ignore(
            machine_store.bind_access_key(
              order.order_id,
              subject_ref,
              view.api_key_id,
              now,
            ),
          )
          let (_, denied) = self.dedicated_order_binding(
            {
              key_id: view.api_key_id,
              tenant_ref: order.tenant_ref,
              subject_ref,
              organization_id: order.organization_id,
              project_id: order.project_id,
            },
            order.requested_model_selector,
            @async.now(),
          )
          denied is None
        } catch {
          _ => false
        }
        if !binding_ok {
          ignore(
            handoffs.revoke_for_subject(
              issued.handoff_id,
              order.tenant_ref,
              subject_ref,
              @async.now(),
              organization_id=order.organization_id,
            ),
          ) catch {
            _ => ()
          }
          return api_error(
            503, "DedicatedHandoffBindingFailed", "the paid workspace handoff could not be bound",
            true,
          )
        }
      }
      if !self.issuing_membership_active(portal_view.membership) {
        return credential_membership_changed()
      }
      json_reply(201, {
        "handoff_id": issued.handoff_id,
        "client_id": issued.client_id,
        "display_name": config.display_name,
        "launch_uri": launch_uri,
        "public_api_base_url": config.public_api_base_url,
        "handoff_code": issued.handoff_code,
        "redemption_path": issued.redemption_path,
        "handoff_expires_unix_ms": Json(issued.handoff_expires_unix_ms),
        "credential_expires_unix_ms": Json(issued.credential_expires_unix_ms),
        "one_time": true,
      })
    }
    (Post, _) if path.has_prefix("/v1/portal/self/client-handoffs/") &&
      path.has_suffix(":revoke") => {
      let prefix = "/v1/portal/self/client-handoffs/".length()
      let suffix = ":revoke".length()
      if path.length() <= prefix + suffix {
        return api_error(404, "NotFound", "client handoff was not found", false)
      }
      let handoff_id = path[prefix:path.length() - suffix].to_owned()
      let legacy_binding_allowed = portal.credential_membership_active(
        subject_ref,
        portal_view.membership.tenant_ref,
        portal_view.membership.organization_id,
        None,
      )
      let revoked = try
        handoffs.revoke_for_subject(
          handoff_id,
          portal_view.membership.tenant_ref,
          subject_ref,
          @async.now(),
          organization_id=portal_view.membership.organization_id,
          membership_id=portal_view.membership.membership_id,
          legacy_binding_allowed~,
        )
      catch {
        error => return client_handoff_error_reply(error)
      } noraise {
        value => value
      }
      json_reply(200, revoked.to_json())
    }
    _ => api_error(404, "NotFound", "client handoff route was not found", false)
  }
}
