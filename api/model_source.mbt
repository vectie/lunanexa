///|
/// Per-request selection. Only a reviewed company or shared pool is pinned
/// on a key. Orders, handoffs and provider offers keep their own authority.
priv enum CompanyTarget {
  Original
  Published(@deployment.ModelServiceInstance, @deployment.CompanyModelRevision)
  Replaced
  Ambiguous
}

///|
priv enum TextSource {
  Default
  Bound
  Company(CompanyTarget)
  Shared(SharedTrialOffering)
  ChooseSource
  SourceUnavailable
}

///|
async fn ApiService::company_target(
  self : ApiService,
  tenant : String,
  org : String,
  model : String,
) -> CompanyTarget? {
  let mut replaced = false
  let mut published = None
  for (service, revision) in self.company_active_models(tenant, org) {
    if revision.model_alias == model {
      if published is Some(_) {
        return Some(Ambiguous)
      }
      published = Some(CompanyTarget::Published(service, revision))
    } else if service.model_alias == model {
      replaced = true
    }
  }
  if published is Some(_) {
    return published
  }
  if replaced {
    return Some(Replaced)
  }
  guard self.external_text_route is Some(route) &&
    route.tenant_ref == tenant &&
    route.model_alias == model else {
    return None
  }
  if self.deployment_store is Some(store) {
    let owners = store
      .services()
      .filter(instance => route.service_scope_matches(instance))
    if !owners.is_empty() &&
      !owners.any(instance => instance.owner.organization_id == org) {
      return None
    }
  }
  Some(Original)
}

///|
async fn ApiService::has_shared_route(
  self : ApiService,
  offering : SharedTrialOffering,
) -> Bool {
  self.shared_trial_text_route.map_or(false, route => {
    route.tenant_ref == offering.tenant_ref &&
    route.model_alias == offering.model_alias &&
    route.node_id == offering.node_id
  }) ||
  self.managed_shared_trial_operation(
    offering.node_id,
    model=Some(offering.model_alias),
  )
  is Some(_)
}

///|
/// Resolve independently of transient health. A stopped binding must not
/// silently fall through to a different machine or price.
async fn ApiService::text_source(
  self : ApiService,
  authority : @access.ApiAuthorization,
  model : String,
) -> TextSource {
  if self.selected_source is Some(selection) {
    return selection
  }
  if self.is_hosted_model(model) {
    return Default
  }
  if self.delivery_key_binding(authority.key_id) is Some(_) ||
    (
      self.machine_commerce_store is Some(commerce) &&
      commerce.order_for_access_key(authority.key_id) is Some(_)
    ) {
    return Bound
  }
  let key = match self.access_store {
    Some(access) => access.credential(authority.key_id)
    None => None
  }
  let selected = key
    .bind(k => k.model_sources)
    .bind(choices => choices.get(model))
  let company = self.company_target(
    authority.tenant_ref,
    authority.organization_id,
    model,
  )
  if selected == Some("company") {
    return company.map_or(SourceUnavailable, target => Company(target))
  }
  let shared = self.shared_trial_grant(authority, model)
  if selected == Some("shared") {
    return shared.map_or(SourceUnavailable, slot => Shared(slot))
  }
  match (company, shared) {
    (Some(target), Some(slot)) => {
      if key is None {
        return Shared(slot)
      }
      if !self.has_shared_route(slot) {
        return if self.private_cloud_workspace_access &&
          !self.private_workspace_key_authorized(
            authority.key_id,
            authority.tenant_ref,
            authority.subject_ref,
            @async.now(),
          ) {
          SourceUnavailable
        } else {
          Company(target)
        }
      }
      if !self.private_workspace_key_authorized(
          authority.key_id,
          authority.tenant_ref,
          authority.subject_ref,
          @async.now(),
        ) {
        return Shared(slot)
      }
      ChooseSource
    }
    (Some(target), None) => Company(target)
    (None, Some(slot)) => Shared(slot)
    (None, None) if self.external_text_route is Some(route) &&
      route.tenant_ref == authority.tenant_ref &&
      route.model_alias == model &&
      authority.key_id != "static-inference-authority" => SourceUnavailable
    (None, None) => Default
  }
}

///|
async fn ApiService::listed_text_source(
  self : ApiService,
  authority : @access.ApiAuthorization,
  model : String,
) -> Bool {
  match self.text_source(authority, model) {
    Company(Replaced | Ambiguous) | ChooseSource | SourceUnavailable => false
    Company(Published(service, revision)) =>
      self.company_revision_route(service, revision) is Some(_)
    Company(Original) => {
      if self.deployment_store is Some(store) &&
        self.external_text_route is Some(route) {
        let bindings = store
          .services()
          .filter(instance => route.service_scope_matches(instance))
        return bindings.is_empty() ||
          bindings.any(s => {
            s.owner.organization_id == authority.organization_id &&
            s.desired_running &&
            s.observed == Running
          })
      }
      true
    }
    Shared(slot) => {
      if self.managed_shared_trial_operation(slot.node_id, model=Some(model))
        is Some(op) {
        return self.managed_shared_trial_route(slot, op) is Some(_)
      }
      self.shared_trial_text_route.map_or(false, route => {
        route.model_alias == model &&
        route.tenant_ref == authority.tenant_ref &&
        route.node_id == slot.node_id
      })
    }
    Bound | Default => true
  }
}

///|
async fn ApiService::shared_trial_authorized_key(
  self : ApiService,
  authority : @access.ApiAuthorization,
  model : String,
) -> SharedTrialOffering? {
  match self.text_source(authority, model) {
    Shared(slot) => Some(slot)
    _ => None
  }
}

///|
fn missing_source_reply() -> HttpReply {
  api_error(
    409, "ModelSourceRequired", "select the company or shared service for this model in MaaS",
    false,
  )
}

///|
async fn ApiService::company_inference_service(
  self : ApiService,
  authority : @access.ApiAuthorization,
  model : String,
) -> (ApiService, HttpReply?) {
  let source = self.text_source(authority, model)
  let scoped = { ..self, selected_source: Some(source), }
  match source {
    Bound =>
      (
        { ..scoped, external_text_route: None, shared_trial_text_route: None, },
        None,
      )
    Default => (scoped, None)
    ChooseSource | Company(Ambiguous) => (self, Some(missing_source_reply()))
    SourceUnavailable | Company(Replaced) =>
      (
        self,
        Some(
          api_error(
            404, "CompanyModelReplaced", "the selected model is no longer offered by this service",
            false,
          ),
        ),
      )
    Company(Original) => ({ ..scoped, shared_trial_text_route: None, }, None)
    Company(Published(service, revision)) => {
      guard self.company_revision_route(service, revision) is Some((route, _)) else {
        return (
          self,
          Some(
            api_error(
              503, "CompanyModelUnavailable", "the company model is not serving",
              true,
            ),
          ),
        )
      }
      (
        {
          ..scoped,
          external_text_route: Some(route),
          shared_trial_text_route: None,
        },
        None,
      )
    }
    Shared(slot) => {
      let route = match
        self.managed_shared_trial_operation(slot.node_id, model=Some(model)) {
        Some(operation) => self.managed_shared_trial_route(slot, operation)
        None =>
          self.shared_trial_text_route.filter(route => {
            route.node_id == slot.node_id &&
            route.model_alias == model &&
            route.tenant_ref == authority.tenant_ref
          })
      }
      guard route is Some(_) else {
        return (
          self,
          Some(
            api_error(
              503, "SharedTrialModelUnavailable", "the shared model is not serving",
              true,
            ),
          ),
        )
      }
      (
        { ..scoped, external_text_route: None, shared_trial_text_route: route, },
        None,
      )
    }
  }
}
