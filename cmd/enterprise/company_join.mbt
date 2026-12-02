///|
#derive(FromJson)
priv struct CompanyJoinInvitationReceipt {
  invitation_id : String
  email : String
  organization_id : String
  tenant_ref : String
  consumed_account_id : String?
  consumed_unix_ms : Int64?
}

///|
#derive(FromJson)
priv struct CompanyJoinReceipt {
  invitation : CompanyJoinInvitationReceipt
  membership : @portal.EnterpriseMembership
}

///|
priv enum CompanyJoinResult {
  CompanyJoinAccepted(String)
  CompanyJoinRejected
  CompanyJoinTargetUnavailable
  CompanyJoinUnconfirmed
  CompanyJoinSessionExpired
}

///|
fn company_join_open(portal : @enterprise_ui.EnterpriseState) -> Bool {
  if portal.route == AccountAccess {
    portal.account is Some({ state: Active, .. }) &&
    portal.membership is Some(_)
  } else {
    portal.route == SelfService &&
    portal.self_service.step == Organization &&
    portal.self_service.organization_mode == JoinCompany
  }
}

///|
async fn request_company_join(
  model : AppModel,
  code : String,
  timeout_ms~ : Int32 = 15000,
) -> CompanyJoinResult noraise {
  guard model.portal.account is Some(account) else {
    return CompanyJoinUnconfirmed
  }
  try {
    let body : Json = { "invitation_secret": code }
    let receipt : CompanyJoinReceipt = @json.from_json(
      @json.parse(
        model.request(
          "POST",
          "/v1/portal/self/invitations:accept",
          body=body.stringify(),
          timeout_ms~,
        ),
      ),
    )
    let invitation = receipt.invitation
    let membership = receipt.membership
    let fingerprint = sha256_label(
      "lunanexa.existing-account-invitation.v1\n\{account.account_id}\n\{invitation.invitation_id}",
    )[7:39].to_owned()
    guard invitation.invitation_id != "" &&
      invitation.consumed_account_id == Some(account.account_id) &&
      invitation.email.trim().to_lower() == account.email.trim().to_lower() &&
      invitation.consumed_unix_ms == Some(membership.created_unix_ms) &&
      membership.created_unix_ms > 0L &&
      membership.membership_id == "membership-" + fingerprint &&
      membership.subject_ref == account.subject_ref &&
      membership.active &&
      membership.organization_id == invitation.organization_id &&
      membership.tenant_ref == invitation.tenant_ref &&
      @portal.role_allows(membership.roles, Developer) else {
      return CompanyJoinUnconfirmed
    }
    CompanyJoinAccepted(membership.organization_id)
  } catch {
    error => {
      let message = error.to_string()
      if message.contains("HTTP 401") {
        CompanyJoinSessionExpired
      } else if message.contains("HTTP 409 InvitationTargetUnavailable:") {
        CompanyJoinTargetUnavailable
      } else if ["HTTP 400", "HTTP 403", "HTTP 409"].any(status => {
          message.contains(status)
        }) {
        CompanyJoinRejected
      } else {
        CompanyJoinUnconfirmed
      }
    }
  }
}

///|
fn organization_join_command(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  let code = model.portal.self_service.invitation_code.trim().to_owned()
  let code_digest = sha256_label(code)
  @rabbita.perform(
    result => {
      emit(scoped_outcome(model, CompanyJoinFinished(code_digest, result)))
    },
    () => request_company_join(model, code),
  )
}

///|
fn finish_company_join(
  model : AppModel,
  code_digest : String,
  result : CompanyJoinResult,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let portal = model.portal
  let draft = portal.self_service
  guard draft.invitation_joining &&
    code_digest == sha256_label(draft.invitation_code.trim().to_owned()) else {
    return (model, @rabbita.none)
  }
  let message = match result {
    CompanyJoinSessionExpired =>
      return update(model, Outcome(Failed(portal.locale, "HTTP 401")), emit)
    CompanyJoinAccepted(organization_id) if company_join_open(portal) => {
      let next = {
        ..model,
        portal: { ..portal, self_service: { ..draft, invitation_code: "", }, },
      }
      return reload_added_organization(next, organization_id, emit)
    }
    CompanyJoinAccepted(_) => None
    CompanyJoinRejected =>
      Some(
        portal_copy(
          portal.locale,
          "The invitation is invalid or unavailable. Check the code or ask your company administrator for a new one.",
          "邀请码无效或不可用，请核对邀请码，或联系企业管理员获取新邀请码。",
        ),
      )
    CompanyJoinTargetUnavailable =>
      Some(
        portal_copy(
          portal.locale,
          "This company is temporarily unavailable. Ask its administrator before retrying.",
          "该企业暂不可加入，请联系企业管理员后重试。",
        ),
      )
    CompanyJoinUnconfirmed =>
      Some(
        portal_copy(
          portal.locale,
          "Joining could not be confirmed. Retry with the same invitation code.",
          "暂未确认是否加入成功，请使用原邀请码重试。",
        ),
      )
  }
  (
    {
      ..model,
      portal: {
        ..portal,
        self_service: {
          ..draft,
          invitation_joining: false,
          invitation_error: message,
        },
      },
    },
    @rabbita.none,
  )
}
