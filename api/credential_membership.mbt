///|
async fn ApiService::credential_account_active(
  self : ApiService,
  subject_ref : String,
) -> Bool {
  match self.account_store {
    Some(accounts) =>
      accounts.active_subject_has_role(subject_ref, EnterpriseUser)
    None => self.allow_legacy_unbound_access
  }
}

///|
/// Check the issuing membership before granting use or returning a secret.
async fn ApiService::credential_membership_active(
  self : ApiService,
  subject_ref : String,
  tenant_ref : String,
  organization_id : String,
  membership_id : String?,
) -> Bool {
  match self.portal_store {
    Some(portal) =>
      portal.credential_membership_active(
        subject_ref, tenant_ref, organization_id, membership_id,
      )
    None => membership_id is None && self.allow_legacy_unbound_access
  }
}

///|
fn credential_membership_changed() -> HttpReply {
  api_error(
    409, "MembershipChanged", "company membership changed; reload company access before creating a credential",
    true,
  )
}

///|
async fn ApiService::issuing_membership_active(
  self : ApiService,
  membership : @portal.EnterpriseMembership,
) -> Bool {
  self.credential_membership_active(
    membership.subject_ref,
    membership.tenant_ref,
    membership.organization_id,
    Some(membership.membership_id),
  )
}
