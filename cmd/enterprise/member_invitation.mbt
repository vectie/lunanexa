///|
priv struct MemberInvitationAttempt {
  request_id : String
  membership_id : String
  organization_id : String
  tenant_ref : String
  email : String
}

///|
#derive(FromJson)
priv struct MemberInvitationReceipt {
  organization_id : String
  tenant_ref : String
  email : String
}

///|
#derive(FromJson)
priv struct IssuedMemberInvitationResponse {
  invitation : MemberInvitationReceipt
  secret : String
}

///|
priv enum MemberInvitationResult {
  InvitationIssued(String)
  InvitationAlreadyPending
  InvitationRejected
  InvitationUnconfirmed
  InvitationSessionExpired
}

///|
async fn request_member_invitation(
  model : AppModel,
  attempt : MemberInvitationAttempt,
) -> MemberInvitationResult noraise {
  try {
    let body = ({ "email": attempt.email } : Json).stringify()
    let response = model.request(
      "POST",
      "/v1/portal/self/invitations",
      body~,
      timeout_ms=15000,
    )
    let issued : IssuedMemberInvitationResponse = @json.from_json(
      @json.parse(response),
    )
    let receipt = issued.invitation
    if receipt.organization_id == attempt.organization_id &&
      receipt.tenant_ref == attempt.tenant_ref &&
      receipt.email.trim().to_lower() == attempt.email &&
      issued.secret.has_prefix("lnxi_") &&
      issued.secret.length() == 69 {
      InvitationIssued(issued.secret)
    } else {
      InvitationUnconfirmed
    }
  } catch {
    error => {
      let message = error.to_string()
      if message.contains("HTTP 401") {
        InvitationSessionExpired
      } else if message.contains("HTTP 409 MemberInvitationAlreadyPending:") {
        InvitationAlreadyPending
      } else if ["HTTP 400", "HTTP 403", "HTTP 409"].any(status => {
          message.contains(status)
        }) {
        InvitationRejected
      } else {
        InvitationUnconfirmed
      }
    }
  }
}

///|
fn start_member_invitation(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let portal = model.portal
  guard !model.demo_mode &&
    !model.connecting &&
    model.token.has_prefix("lnxs_") &&
    @enterprise_ui.member_invite_ready(portal) &&
    portal.membership is Some(membership) else {
    return (model, @rabbita.none)
  }
  let attempt : MemberInvitationAttempt = {
    request_id: random_identifier("member-invitation"),
    membership_id: membership.membership_id,
    organization_id: membership.organization_id,
    tenant_ref: membership.tenant_ref,
    email: portal.member_invite_email.trim().to_lower().to_owned(),
  }
  let next = {
    ..model,
    portal: {
      ..portal,
      member_invite_secret: None,
      member_invite_status: MemberInviteSubmitting(attempt.request_id),
    },
  }
  let cmd = @rabbita.perform(
    result => {
      emit(scoped_outcome(model, MemberInvitationFinished(attempt, result)))
    },
    async fn() noraise { request_member_invitation(model, attempt) },
  )
  (next, cmd)
}

///|
fn finish_member_invitation(
  model : AppModel,
  attempt : MemberInvitationAttempt,
  result : MemberInvitationResult,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let portal = model.portal
  guard portal.member_invite_status is MemberInviteSubmitting(request_id) &&
    request_id == attempt.request_id else {
    return (model, @rabbita.none)
  }
  guard portal.membership is Some(membership) &&
    membership.active &&
    membership.roles.contains(OrganizationAdministrator) &&
    membership.membership_id == attempt.membership_id &&
    membership.organization_id == attempt.organization_id &&
    membership.tenant_ref == attempt.tenant_ref &&
    @enterprise_ui.selected_organization_header(portal) ==
    Some(attempt.organization_id) else {
    return (
      {
        ..model,
        portal: { ..portal, member_invite_status: MemberInviteIdle, },
      },
      @rabbita.none,
    )
  }
  let next = match result {
    InvitationSessionExpired =>
      return update(model, Outcome(Failed(portal.locale, "HTTP 401")), emit)
    InvitationIssued(secret) =>
      {
        ..portal,
        member_invite_email: "",
        member_invite_secret: Some(secret),
        member_invite_status: MemberInviteIdle,
      }
    InvitationAlreadyPending =>
      { ..portal, member_invite_status: MemberInviteAlreadyPending, }
    InvitationRejected =>
      { ..portal, member_invite_status: MemberInviteRejected, }
    InvitationUnconfirmed =>
      { ..portal, member_invite_status: MemberInviteUnconfirmed, }
  }
  ({ ..model, portal: next, }, @rabbita.none)
}

///|
fn copy_member_invitation(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  guard model.portal.route == AccountAccess &&
    model.portal.membership is Some(membership) &&
    membership.active &&
    membership.roles.contains(OrganizationAdministrator) &&
    model.portal.member_invite_secret is Some(secret) else {
    return @rabbita.none
  }
  @rabbita.perform(
    copied => {
      emit(
        scoped_outcome(model, MemberInvitationClipboardFinished(secret, copied)),
      )
    },
    async fn() noraise {
      try @browser_transport.copy_text(secret).wait() catch {
        _ => false
      } noraise {
        _ => true
      }
    },
  )
}

///|
fn finish_member_invitation_copy(
  model : AppModel,
  secret : String,
  copied : Bool,
) -> AppModel {
  guard model.portal.route == AccountAccess &&
    model.portal.member_invite_secret == Some(secret) else {
    return model
  }
  {
    ..model,
    portal: {
      ..model.portal,
      member_invite_status: if copied {
        MemberInviteCopied
      } else {
        MemberInviteCopyFailed
      },
    },
  }
}
