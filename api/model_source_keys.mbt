///|
/// Persist selection, never implicit permission. Legacy contracts and dedicated
/// orders continue to resolve through their existing bindings.
async fn ApiService::issue_model_sources(
  self : ApiService,
  membership : @portal.EnterpriseMembership,
  intent : PortalApiKeyIntent,
  private_access : Bool,
  bound : Bool,
) -> Result[Map[String, String], Unit] {
  let sources = Map([])
  let choices = intent.model_sources.unwrap_or(Map([]))
  if bound {
    return if choices.is_empty() { Ok(sources) } else { Err(()) }
  }
  for key, _ in choices {
    if !intent.allowed_models.contains(key) {
      return Err(())
    }
  }
  for model in intent.allowed_models {
    let company = private_access &&
      (
        private_chat_allowed(
          membership.tenant_ref,
          membership.organization_id,
          membership.subject_ref,
          model,
        ) ||
        self.company_target(
          membership.tenant_ref,
          membership.organization_id,
          model,
        )
        is Some(Original | Published(_, _))
      )
    let slot = self.shared_trial_text_offering(
      membership.organization_id,
      membership.tenant_ref,
      model,
    )
    let shared = slot is Some(s) && (!company || self.has_shared_route(s))
    match choices.get(model) {
      Some("shared") if shared => sources[model] = "shared"
      Some("company") if company => sources[model] = "company"
      Some(_) => return Err(())
      None if company && shared => return Err(())
      None if company => sources[model] = "company"
      None if shared => sources[model] = "shared"
      None => ()
    }
  }
  Ok(sources)
}

///|
async fn ApiService::bind_existing_source(
  self : ApiService,
  store : @access.AccessStore,
  membership : @portal.EnterpriseMembership,
  key : @access.ApiCredential,
  body : String,
) -> HttpReply {
  let value = @json.parse(body) catch { _ => Json::null() }
  let now = @async.now()
  guard value is { "model": String(model), "source": String(source), .. } &&
    source is ("company" | "shared") &&
    key.project_id is Some(project_id) &&
    @portal.role_allows(membership.roles, Developer) &&
    key.allowed_models.contains(model) &&
    key.membership_id.map_or(true, id => id == membership.membership_id) else {
    return key_secret_unavailable()
  }
  let authority : @access.ApiAuthorization = {
    tenant_ref: membership.tenant_ref,
    subject_ref: membership.subject_ref,
    organization_id: membership.organization_id,
    key_id: key.key_id,
    project_id,
  }
  guard self.review_key_access(store, authority, Inference, Some(model), now)
    is KeyAuthorized(_) &&
    (
      key.model_sources.bind(choices => choices.get(model)) == Some(source) ||
      self.text_source(authority, model) is ChooseSource
    ) else {
    return missing_source_reply()
  }
  let updated = store.bind_model_source(key, model, source, now) catch {
    _ => return missing_source_reply()
  }
  json_reply(200, Json(self.key_source_view(updated)))
}

///|
/// Project legacy overlapping keys without rewriting them on a GET.
async fn ApiService::key_source_view(
  self : ApiService,
  key : @access.ApiCredentialView,
) -> @access.ApiCredentialView {
  guard key.revoked_unix_ms is None &&
    key.expires_unix_ms > @async.now() &&
    key.organization_id is Some(organization_id) &&
    key.project_id is Some(project_id) &&
    !self.shared_trial_offerings.is_empty() else {
    return key
  }
  let authority : @access.ApiAuthorization = {
    organization_id,
    project_id,
    subject_ref: key.subject_ref,
    tenant_ref: key.tenant_ref,
    key_id: key.key_id,
  }
  let pins = key.model_sources.map_or(Map([]), values => values.copy())
  for model in key.allowed_models {
    if pins.get(model) is None &&
      self.shared_trial_text_offering(organization_id, key.tenant_ref, model)
      is Some(_) {
      match self.text_source(authority, model) {
        ChooseSource => pins[model] = "choose"
        Shared(_) => pins[model] = "shared"
        Company(_) => pins[model] = "company"
        _ => ()
      }
    }
  }
  if pins.is_empty() {
    key
  } else {
    { ..key, model_sources: Some(pins), }
  }
}
