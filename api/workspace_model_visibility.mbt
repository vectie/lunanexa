///|
/// Public API-key views use zero for an unbounded request limit. A valid
/// unlimited key must remain discoverable by the personal workbench.
fn workspace_model_key_visible(
  credential : @access.ApiCredentialView,
  now_unix_ms : Int64,
) -> Bool {
  credential.revoked_unix_ms is None &&
  credential.expires_unix_ms > now_unix_ms &&
  credential.scopes.contains(Inference) &&
  (
    credential.maximum_requests == 0L ||
    credential.consumed_requests < credential.maximum_requests
  )
}

///|
async fn ApiService::workspace_credential_model_aliases(
  self : ApiService,
  tenant_ref : String,
  subject_ref : String,
  now : Int64,
) -> Array[String] {
  let allowed : Array[String] = []
  guard self.access_store is Some(access) else { return allowed }
  for view in access.views_for_subject(tenant_ref, subject_ref) {
    guard workspace_model_key_visible(view, now) &&
      view.organization_id is Some(organization_id) &&
      access.credential(view.key_id) is Some(current) &&
      workspace_model_key_visible(current.public_view(), now) &&
      self.credential_membership_active(
        subject_ref,
        tenant_ref,
        organization_id,
        current.membership_id,
      ) else {
      continue
    }
    for model in current.allowed_models {
      if !allowed.contains(model) {
        allowed.push(model)
      }
    }
  }
  allowed
}
