///|
#derive(Eq)
pub(all) enum MemberInviteStatus {
  MemberInviteIdle
  MemberInviteSubmitting(String)
  MemberInviteAlreadyPending
  MemberInviteRejected
  MemberInviteUnconfirmed
  MemberInviteCopied
  MemberInviteCopyFailed
}

///|
fn member_invite_company_state(
  state : EnterpriseState,
  membership : @portal.EnterpriseMembership,
) -> @commercial.OrganizationState? {
  guard selected_organization_header(state) == Some(membership.organization_id) else {
    return None
  }
  state.organizations
  .iter()
  .find_first(entry => {
    entry.organization.organization_id == membership.organization_id
  })
  .map(entry => entry.organization.state)
}

///|
pub fn member_invite_ready(state : EnterpriseState) -> Bool {
  guard state.route == AccountAccess && state.membership is Some(membership) else {
    return false
  }
  membership.active &&
  membership.roles.contains(OrganizationAdministrator) &&
  member_invite_company_state(state, membership) == Some(Active) &&
  !(state.member_invite_status
  is (MemberInviteSubmitting(_) | MemberInviteAlreadyPending)) &&
  state.member_invite_email.contains("@") &&
  state.member_invite_email.length() <= 320
}

///|
fn member_invite_error(state : EnterpriseState) -> String? {
  let locale = state.locale
  match state.member_invite_status {
    MemberInviteAlreadyPending =>
      Some(
        copy(
          locale, "This email already has a pending invitation for this company.",
          "此邮箱在本企业已有待接受的邀请。",
        ),
      )
    MemberInviteRejected =>
      Some(
        copy(
          locale, "Could not create the invitation. Check the email and company access.",
          "无法创建邀请，请核对邮箱和企业权限。",
        ),
      )
    MemberInviteUnconfirmed =>
      Some(
        copy(
          locale, "Could not confirm that the invitation was created.", "暂未确认邀请是否创建成功。",
        ),
      )
    _ => None
  }
}

///|
fn member_invite_view(
  state : EnterpriseState,
  membership : @portal.EnterpriseMembership,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  guard membership.active &&
    membership.roles.contains(OrganizationAdministrator) else {
    return @html.nothing
  }
  let locale = state.locale
  let busy = state.member_invite_status is MemberInviteSubmitting(_)
  let error = member_invite_error(state)
  @html.details(
    class="api-key-panel ln-advanced",
    open=busy ||
      state.member_invite_secret is Some(_) ||
      state.member_invite_email != "" ||
      error is Some(_),
    [
      @html.summary(
        copy(locale, "Invite a company member", "邀请企业成员"),
      ),
      @html.form(on_submit=command(emit, SubmitMemberInvite), [
        @html.div(class="field", [
          @html.label(
            for_="member-invite-email",
            copy(locale, "Teammate email", "同事邮箱"),
          ),
          @html.input(
            id="member-invite-email",
            input_type=Email,
            value=state.member_invite_email,
            maxlength=320,
            attrs={
              let attrs = @html.Attrs::build().disabled(busy)
              if error is Some(_) {
                attrs.aria_describedby("member-invite-error")
              } else {
                attrs
              }
            },
            on_input=text_command(emit, value => MemberInviteEmailChanged(value)),
          ),
          match error {
            Some(message) =>
              @html.p(
                id="member-invite-error",
                class="notice is-error",
                attrs=@html.Attrs::build().role("alert"),
                message,
              )
            None => @html.nothing
          },
        ]),
        match member_invite_company_state(state, membership) {
          Some(Active) => @html.nothing
          Some(PendingVerification) =>
            @html.p(
              class="notice is-warning",
              copy(
                locale, "Company registration is awaiting platform review.", "企业注册正在等待平台审核。",
              ),
            )
          _ =>
            @html.p(
              class="notice is-warning",
              copy(
                locale, "The company must be active to invite members.", "企业启用后才能邀请成员。",
              ),
            )
        },
        @html.button(
          id="member-invite-submit",
          type_="submit",
          class="primary-button",
          disabled=!member_invite_ready(state),
          if busy {
            copy(locale, "Creating invitation…", "正在创建邀请…")
          } else {
            copy(locale, "Create member invitation", "创建成员邀请")
          },
        ),
      ]),
      match state.member_invite_secret {
        Some(secret) =>
          @html.div(class="terms-acceptance", [
            @html.p(
              copy(
                locale, "Copy this one-time code before closing and send it to your teammate.",
                "关闭前请复制一次性邀请码，发给同事。",
              ),
            ),
            @html.span(class="copy-detail", [
              @html.code(class="mono", secret),
              @controls.icon_button(
                Copy,
                copy(locale, "Copy invitation code", "复制邀请码"),
                command(emit, CopyMemberInviteSecret),
              ),
            ]),
            if state.member_invite_status is MemberInviteCopied {
              @html.p(
                attrs=@html.Attrs::build().role("status"),
                copy(locale, "Copied", "已复制"),
              )
            } else if state.member_invite_status is MemberInviteCopyFailed {
              @html.p(
                attrs=@html.Attrs::build().role("alert"),
                copy(
                  locale, "Select and copy the code manually.", "请选中邀请码并手动复制。",
                ),
              )
            } else {
              @html.nothing
            },
            @html.button(
              type_="button",
              class="quiet-button",
              on_click=command(emit, DismissMemberInviteSecret),
              copy(locale, "Done", "完成"),
            ),
          ])
        None => @html.nothing
      },
    ],
  )
}
