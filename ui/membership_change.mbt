///|
#derive(Eq)
pub(all) struct MembershipTarget {
  account_id : String
  membership : @portal.EnterpriseMembership
  person_label : String
  organization_label : String
}

///|
pub extend MembershipTarget with Eq::{equal, not_equal}

///|
#derive(Eq)
pub(all) enum MembershipCheck {
  MembershipIdle
  MembershipReviewing(MembershipTarget)
  MembershipChecking(MembershipTarget, String)
  MembershipUnconfirmed(MembershipTarget)
}

///|
pub extend MembershipCheck with Eq::{equal, not_equal}

///|
fn membership_organization_label(
  state : ConsoleState,
  item : AccessPackageView,
) -> String {
  item.organization_label.unwrap_or_else(() => {
    state.access_organizations
    .iter()
    .find_first(org => {
      org.organization_id == item.organization_id &&
      org.tenant_ref == item.tenant_ref
    })
    .map_or(item.organization_id, org => org.display_name)
  })
}

///|
pub fn membership_revoke_target(
  state : ConsoleState,
  item : AccessPackageView,
) -> MembershipTarget? {
  guard state.route == Users &&
    state.operator_authenticated &&
    !state.loading &&
    state.remote_list_pages.get(AccessRecords) is Some(page) &&
    !page.loading &&
    !page.failed &&
    item.account_id != "" &&
    state.access_record_account == item.account_id &&
    item.membership is Some(membership) &&
    membership.active &&
    membership.membership_id != "" &&
    membership.membership_id == item.membership_id &&
    membership.subject_ref != "" &&
    membership.subject_ref == item.subject_ref &&
    membership.organization_id != "" &&
    membership.organization_id == item.organization_id &&
    membership.tenant_ref != "" &&
    membership.tenant_ref == item.tenant_ref &&
    state.access_packages.contains(item) else {
    return None
  }
  let target = {
    account_id: item.account_id,
    membership,
    person_label: "\{item.display_name} · \{item.email}",
    organization_label: membership_organization_label(state, item),
  }
  match state.membership_check {
    MembershipIdle => Some(target)
    MembershipReviewing(reviewed) if reviewed == target => Some(target)
    _ => None
  }
}

///|
fn membership_roles_label(
  locale : @i18n.Locale,
  roles : Array[@portal.EnterpriseRole],
) -> String {
  roles
  .map(role => {
    match role {
      OrganizationAdministrator =>
        localized(locale, "Company administrator", "企业管理员")
      LegalSigner => localized(locale, "Legal signer", "签约人")
      LeaseRequester => localized(locale, "Lease requester", "租用申请人")
      BillingViewer => localized(locale, "Billing viewer", "账单查看者")
      Developer => localized(locale, "Developer", "开发者")
    }
  })
  .join(localized(locale, ", ", "、"))
}

///|
pub fn membership_confirmation(
  locale : @i18n.Locale,
  target : MembershipTarget,
) -> Confirmation {
  let roles = membership_roles_label(locale, target.membership.roles)
  confirmation_receipt(
    RevokeEnterpriseMembership(target.membership.membership_id),
    "\{target.person_label} · \{target.organization_label} · \{roles}",
  )
}

///|
fn membership_confirmation_ready(state : ConsoleState) -> Bool {
  guard state.membership_check is MembershipReviewing(target) &&
    state.confirmation == Some(membership_confirmation(state.locale, target)) else {
    return false
  }
  state.access_packages.any(item => {
    membership_revoke_target(state, item) == Some(target)
  })
}

///|
fn membership_change_unresolved(
  state : ConsoleState,
  item : AccessPackageView,
) -> Bool {
  match state.membership_check {
    MembershipChecking(target, _) | MembershipUnconfirmed(target) =>
      item.account_id == target.account_id &&
      item.membership_id == target.membership.membership_id
    _ => false
  }
}

///|
fn membership_check_view(
  state : ConsoleState,
  emit : @rabbita.Emit[ConsoleMessage]?,
) -> @rabbita.Html {
  let locale = state.locale
  match state.membership_check {
    MembershipIdle | MembershipReviewing(_) => @html.nothing
    MembershipChecking(target, _) =>
      @html.p(
        class="secondary",
        attrs=@html.Attrs::build().role("status"),
        localized(
          locale,
          "Checking membership revocation · \{target.person_label} · \{target.organization_label}",
          "正在核对成员资格撤销 · \{target.person_label} · \{target.organization_label}",
        ),
      )
    MembershipUnconfirmed(target) =>
      @html.div(class="section-heading", [
        @html.p(
          attrs=@html.Attrs::build().role("status"),
          localized(
            locale,
            "Membership revocation unconfirmed · \{target.person_label} · \{target.organization_label}",
            "成员资格撤销未确认 · \{target.person_label} · \{target.organization_label}",
          ),
        ),
        @html.button(
          type_="button",
          class="quiet-button",
          disabled=state.loading || !state.operator_authenticated,
          on_click=command(emit, CheckMembershipRevocation),
          localized(locale, "Check status", "核对状态"),
        ),
      ])
  }
}
