///|
/// This projection never authenticates a bearer. It is shared by the verified
/// browser owner and the bearer path after the secret digest has matched.
async fn ApiService::review_key_access(
  self : ApiService,
  store : @access.AccessStore,
  preview : @access.ApiAuthorization,
  scope : @access.ApiKeyScope,
  model : String?,
  now : Int64,
  consume_secret~ : String? = None,
) -> ApiKeyCheck[ApiKeyDetails] {
  guard store.credential(preview.key_id) is Some(current) &&
    current.subject_ref == preview.subject_ref &&
    current.tenant_ref == preview.tenant_ref &&
    current.organization_id == Some(preview.organization_id) &&
    current.project_id == Some(preview.project_id) &&
    current.issued_unix_ms <= now &&
    current.expires_unix_ms > now &&
    current.scopes.contains(scope) &&
    model.map_or(true, name => {
      current.allowed_models.is_empty() || current.allowed_models.contains(name)
    }) &&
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
  // A removed shared offer cannot invalidate the private half of a mixed key.
  // An explicitly bound source must still be authorized on every invocation.
  let model_scope = if credential.model_sources is Some(pins) {
    let allowed = []
    for name in credential.allowed_models {
      if model.map_or(true, selected => selected == name) &&
        (match pins.get(name) {
          Some("company") =>
            private_access &&
            (
              private_chat_allowed(
                preview.tenant_ref,
                preview.organization_id,
                preview.subject_ref,
                name,
              ) ||
              self.company_target(
                preview.tenant_ref,
                preview.organization_id,
                name,
              )
              is Some(Original | Published(_, _))
            )
          Some("shared") => self.shared_trial_grant(preview, name) is Some(_)
          None => true
          _ => false
        }) {
        allowed.push(name)
      }
    }
    allowed
  } else {
    credential.allowed_models
  }
  if credential.model_sources is Some(_) &&
    model is Some(selected) &&
    !model_scope.contains(selected) {
    return KeyDenied
  }
  let shared_trial_model = credential.maximum_requests == 0L &&
    self.shared_trial_text_key_scope(
      preview.organization_id,
      preview.tenant_ref,
      model_scope,
    )
  let unmetered = shared_trial_model ||
    (
      private_access &&
      self.unmetered_company_key_scope(
        preview.organization_id,
        preview.tenant_ref,
        model_scope,
        private_access~,
        subject=preview.subject_ref,
        company_models=self
          .company_active_models(preview.tenant_ref, preview.organization_id)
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
          model.map_or(true, selected => trial.allowed_models.contains(selected)) =>
          Some(trial)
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
      Some(model_scope)
    }
    let bound_models = match dedicated_order {
      Some(order) =>
        Some(order.requested_model_selector.map_or([], selected => [selected]))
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
        .company_active_models(preview.tenant_ref, preview.organization_id)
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

  guard consume_secret is Some(secret) else {
    return KeyAuthorized({ authority: preview, allowed_models, })
  }
  let value = try {
    if dedicated_order is None &&
      !contract_active &&
      personal_trial is Some(trial) {
      self.consume_personal_trial_key(secret, scope, model, trial)
    } else {
      store.authorize(
        secret,
        scope,
        tenant_ref=preview.tenant_ref,
        model?,
        now,
        true,
        unlimited_requests=unmetered,
      )
    }
  } catch {
    @access.AccessError::QuotaExceeded => return KeyQuotaExceeded
    _ => return KeyDenied
  }
  KeyAuthorized({ authority: value, allowed_models, })
}
