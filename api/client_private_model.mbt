///|
/// A deployment grant is not a public registry alias. A client must opt in
/// explicitly, even when its default catalog includes all registry models.
fn ApiService::client_grant_enabled(
  self : ApiService,
  client : String,
  model : String,
) -> Bool {
  self.client_model_policies
  .get(client)
  .map_or(false, models => models.contains(model))
}

///|
async fn ApiService::client_private_ready(
  self : ApiService,
  grant : PrivateChatGrant,
  tenant : String,
  organization : String,
  subject : String,
  pending : Array[String]?,
) -> Bool {
  guard grant.allows_subject(tenant, organization, subject) &&
    self.private_workspace_authorized(tenant, subject, @async.now()) else {
    return false
  }
  self.client_probe(pending, PrivateText(grant.model), grant.model, () => {
    let limits = self.global_settings.request_budgets
    grant.portal_model(
      limits.openai_max_input_units.min(limits.maximum_request_body_bytes),
    )
    is { "ready": true, .. }
  })
}

///|
/// A mixed client scope can contain public offerings and the member's named
/// private grant. Never promote a commercial or arbitrary registry alias.
async fn ApiService::client_text_scope(
  self : ApiService,
  organization : String,
  tenant : String,
  subject : String,
  client : String,
  models : Array[String],
) -> Bool {
  for model in models {
    if self.client_grant_enabled(client, model) &&
      private_chat_allowed(tenant, organization, subject, model) &&
      self.private_workspace_authorized(tenant, subject, @async.now()) {
      continue
    }
    if self.shared_trial_text_offering(organization, tenant, model) is None {
      return false
    }
  }
  !models.is_empty()
}

///|
/// Called only after the bearer was authenticated by the handoff store.
/// Bind it to the exact application, project and explicitly granted subject.
/// The original personal-key compatibility entitlement never applies here.
fn ApiService::client_grant_matches(
  self : ApiService,
  grant : PrivateChatGrant,
  principal : @access.ApiAuthorization,
  key : @client_handoff.ClientCredential,
  now : Int64,
) -> Bool {
  grant.allows_subject(
    principal.tenant_ref,
    principal.organization_id,
    principal.subject_ref,
  ) &&
  key.key_id == principal.key_id &&
  key.key_id != grant.key_id &&
  key.tenant_ref == principal.tenant_ref &&
  key.organization_id == Some(principal.organization_id) &&
  key.subject_ref == principal.subject_ref &&
  key.project_id == Some(principal.project_id) &&
  key.delivery_id is None &&
  key.revoked_unix_ms is None &&
  key.expires_unix_ms > now &&
  key.maximum_requests == 0L &&
  key.allowed_models.contains(grant.model) &&
  self.client_grant_enabled(key.client_id, grant.model)
}

///|
async fn ApiService::client_grant_active(
  self : ApiService,
  grant : PrivateChatGrant,
  principal : @access.ApiAuthorization,
) -> Bool {
  guard self.client_handoff_store is Some(store) &&
    grant.allows_subject(
      principal.tenant_ref,
      principal.organization_id,
      principal.subject_ref,
    ) else {
    return false
  }
  let now = @async.now()
  store.snapshot().credentials.any(key => {
    self.client_grant_matches(grant, principal, key, now)
  }) &&
  self.private_workspace_key_authorized(
    principal.key_id,
    principal.tenant_ref,
    principal.subject_ref,
    now,
  )
}
