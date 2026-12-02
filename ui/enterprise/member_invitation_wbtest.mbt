///|
test "member invitation shows a localized inline conflict and preserves email for correction" {
  let state = {
    ..demo_state(),
    route: AccountAccess,
    locale: English,
    member_invite_email: "teammate@example.invalid",
    member_invite_status: MemberInviteAlreadyPending,
  }
  let html = render(state)
  assert_true(
    html.contains(
      "This email already has a pending invitation for this company.",
    ),
  )
  assert_true(html.contains("aria-describedby=\"member-invite-error\""))
  assert_true(html.contains("value=\"teammate@example.invalid\""))
  assert_false(member_invite_ready(state))
  let chinese = render({ ..state, locale: ChineseSimplified, })
  assert_true(
    chinese.contains("此邮箱在本企业已有待接受的邀请。"),
  )
  let corrected = state.update(
    MemberInviteEmailChanged("other@example.invalid"),
  )
  assert_true(member_invite_ready(corrected))
  assert_false(render(corrected).contains("member-invite-error"))
}

///|
test "successful invitation shows a copy control and closes without retaining the code" {
  let state = {
    ..demo_state(),
    route: AccountAccess,
    locale: English,
    member_invite_secret: Some("invitation-code-fixture"),
    member_invite_status: MemberInviteCopyFailed,
  }
  let html = render(state)
  assert_true(html.contains("Copy invitation code"))
  assert_true(html.contains("Select and copy the code manually."))
  let closed = state.update(DismissMemberInviteSecret)
  assert_false(render(closed).contains("invitation-code-fixture"))
  assert_true(closed.member_invite_status is MemberInviteIdle)
}
