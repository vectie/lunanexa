///|
fn member_invitation_test_model() -> AppModel {
  {
    ..gateway_auth_test_model(),
    endpoint: "https://member-invitation-fixture.invalid",
    token: "lnxs_fixture",
    portal: {
      ..@enterprise_ui.demo_state(),
      route: AccountAccess,
      member_invite_email: " Teammate@Example.Invalid ",
      success_message: Some("Unrelated success"),
      error_message: Some("Unrelated error"),
    },
  }
}

///|
fn mock_member_invitation(
  response_status : Int32,
  response_body : String,
) -> (Bool) -> String {
  let restore = @fixture.save(["fetch"])
  let calls : Array[@js.Value] = []

  fn fetch(url : String, options : @js.Value) -> @js.Value {
    let target = @web.url(url)
    let route = @web.field(target, "pathname")
    let verb = @web.field(options, "method")
    let headers = @web.get(options, "headers")
    let signal = @web.opt(options, "signal")
    let scope = @web.field(headers, "X-LunaNexa-Organization")
    let bounded = @web.exists(signal)
    guard @web.field(target, "origin") ==
      "https://member-invitation-fixture.invalid" &&
      bounded else {
      return @fixture.reject("missing deadline or invalid origin")
    }
    calls.push(
      @web.as_array([
        @web.value(verb),
        @web.value(route),
        @web.value(scope),
        @web.get(@fixture.body(options), "email"),
      ]),
    )
    let reply = @fixture.reply(response_status, response_body)
    reply.set_with_string("ok", response_status == 201)
    reply
  }
  @fixture.set("fetch", @web.value(fetch))
  fn read(finished : Bool) -> String {
    if finished {
      restore()
    }
    @web.stringify(@web.as_array(calls))
  }
  read
}

///|
async test "member invitation accepts only the submitted company tenant and email receipt" {
  let model = member_invitation_test_model()
  let membership = model.portal.membership.unwrap()
  let attempt : MemberInvitationAttempt = {
    request_id: "issue",
    membership_id: membership.membership_id,
    organization_id: membership.organization_id,
    tenant_ref: membership.tenant_ref,
    email: "teammate@example.invalid",
  }
  let secret = "lnxi_" + "a".repeat(64)
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  for
    (company, tenant, email, code, valid) in [
      (
        attempt.organization_id,
        attempt.tenant_ref,
        "TEAMMATE@example.invalid",
        secret,
        true,
      ),
      ("other-company", attempt.tenant_ref, attempt.email, secret, false),
      (attempt.organization_id, "other-tenant", attempt.email, secret, false),
      (
        attempt.organization_id,
        attempt.tenant_ref,
        "other@example.invalid",
        secret,
        false,
      ),
      (
        attempt.organization_id,
        attempt.tenant_ref,
        attempt.email,
        "lnxi_",
        false,
      ),
    ] {
    let body : Json = {
      "invitation": {
        "organization_id": company,
        "tenant_ref": tenant,
        "email": email,
      },
      "secret": code,
    }
    let probe = mock_member_invitation(201, body.stringify())
    defer ignore(probe(true))
    let result = request_member_invitation(model, attempt)
    if valid {
      guard result is InvitationIssued(actual) else {
        fail("missing exact invitation receipt")
      }
      assert_eq(actual, secret)
    } else {
      assert_true(result is InvitationUnconfirmed)
    }
    assert_eq(
      @json.parse(probe(false)),
      Json([
        [
          "POST",
          "/v1/portal/self/invitations",
          attempt.organization_id,
          attempt.email,
        ],
      ]),
    )
  }
  let duplicate : Json = {
    "error": {
      "code": "MemberInvitationAlreadyPending",
      "message": "Same company already has a pending invitation",
    },
  }
  {
    let probe = mock_member_invitation(409, duplicate.stringify())
    defer ignore(probe(true))
    assert_true(
      request_member_invitation(model, attempt) is InvitationAlreadyPending,
    )
  }
  let probe = mock_member_invitation(401, "{}")
  defer ignore(probe(true))
  assert_true(
    request_member_invitation(model, attempt) is InvitationSessionExpired,
  )
}

///|
test "member invitation keeps unrelated actions and old company replies isolated" {
  let initial = member_invitation_test_model()
  let first = initial.portal.organizations[0]
  let second = {
    ..first,
    organization: { ..first.organization, organization_id: "company-b", },
    membership: {
      ..first.membership,
      organization_id: "company-b",
      membership_id: "membership-b",
      tenant_ref: "tenant-b",
    },
  }
  let initial = {
    ..initial,
    portal: {
      ..initial.portal,
      organizations: [first, second],
      offline_commerce: { ..initial.portal.offline_commerce, loading: true, },
    },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let submit = Portal(SubmitMemberInvite)
  let (pending, _) = update(initial, submit, emit)
  guard pending.portal.member_invite_status
    is MemberInviteSubmitting(request_id) else {
    fail("member invitation did not start")
  }
  assert_true(update(pending, submit, emit).0 == pending)
  assert_true(
    update(
      pending,
      Portal(MemberInviteEmailChanged("other@example.invalid")),
      emit,
    ).0 ==
    pending,
  )
  let attempt : MemberInvitationAttempt = {
    request_id,
    membership_id: first.membership.membership_id,
    organization_id: first.organization.organization_id,
    tenant_ref: first.membership.tenant_ref,
    email: "teammate@example.invalid",
  }
  let conflict = scoped_outcome(
    initial,
    MemberInvitationFinished(attempt, InvitationAlreadyPending),
  )
  let (failed, _) = update(pending, conflict, emit)
  assert_true(failed.portal.member_invite_status is MemberInviteAlreadyPending)
  assert_eq(
    failed.portal.member_invite_email,
    initial.portal.member_invite_email,
  )
  assert_eq(failed.portal.success_message, initial.portal.success_message)
  assert_eq(failed.portal.error_message, initial.portal.error_message)
  assert_true(failed.portal.offline_commerce.loading)
  assert_true(update(failed, submit, emit).0 == failed)
  let expired = scoped_outcome(
    initial,
    MemberInvitationFinished(attempt, InvitationSessionExpired),
  )
  let (recovering, _) = update(pending, expired, emit)
  assert_eq(recovering.token, "")
  assert_true(recovering.connecting)
  let (switched, _) = update(
    pending,
    Portal(SelfService(SelectOrganization("company-b"))),
    emit,
  )
  let issued = scoped_outcome(
    initial,
    MemberInvitationFinished(
      attempt,
      InvitationIssued("lnxi_" + "a".repeat(64)),
    ),
  )
  assert_true(switched.portal.member_invite_status is MemberInviteIdle)
  assert_true(update(switched, issued, emit).0 == switched)
  assert_true(update(switched, expired, emit).0 == switched)
  let (confirmed, _) = update(pending, issued, emit)
  assert_eq(confirmed.portal.member_invite_email, "")
  assert_true(confirmed.portal.member_invite_secret is Some(_))
  assert_true(confirmed.portal.offline_commerce.loading)
  let copy_finished = scoped_outcome(
    initial,
    MemberInvitationClipboardFinished(
      confirmed.portal.member_invite_secret.unwrap(),
      true,
    ),
  )
  let (copied, _) = update(confirmed, copy_finished, emit)
  assert_true(copied.portal.member_invite_status is MemberInviteCopied)
  let (closed, _) = update(copied, Portal(DismissMemberInviteSecret), emit)
  assert_true(update(closed, copy_finished, emit).0 == closed)
}
