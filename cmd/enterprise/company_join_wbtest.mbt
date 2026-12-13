///|
fn mock_company_join_fetch(status : Int32, body : String) -> (Bool) -> String {
  let restore = @fixture.save(["fetch"])
  let calls : Array[@js.Value] = []

  fn fetch(url : String, options : @js.Value) -> @js.Value {
    let target = @web.url(url)
    let route = @web.field(target, "pathname")
    let verb = @web.field(options, "method")
    let signal = @web.opt(options, "signal")
    let bounded = @web.exists(signal)
    guard @web.field(target, "origin") == "https://company-join-fixture.invalid" else {
      return @fixture.reject("invalid fixture origin")
    }
    calls.push(
      @web.as_array([
        @web.value(verb),
        @web.value(route),
        @web.get(@fixture.body(options), "invitation_secret"),
        @web.value(bounded),
      ]),
    )
    if status == 0 {
      return @fixture.wait_abort(signal)
    }
    let reply = @fixture.reply(status, body)
    if body == "" {
      reply.set_with_string("text", () => @fixture.wait_abort(signal))
    }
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
fn company_join_fixture() -> (AppModel, String, Json, Json) {
  let demo = @enterprise_ui.demo_state()
  let code = "lnxi_" + "1".repeat(64)
  let account = demo.account.unwrap()
  let membership : @portal.EnterpriseMembership = {
    membership_id: "membership-f90fcba316375d8c34e44197183a734a",
    tenant_ref: "fixture-second-tenant",
    organization_id: "fixture-second-company",
    subject_ref: account.subject_ref,
    roles: [Developer],
    active: true,
    created_unix_ms: 1000L,
  }
  let invite : Json = {
    "invitation_id": "invite-fixture",
    "email": account.email,
    "organization_id": membership.organization_id,
    "tenant_ref": membership.tenant_ref,
    "consumed_account_id": account.account_id,
    "consumed_unix_ms": membership.created_unix_ms,
  }
  let valid : Json = { "invitation": invite, "membership": Json(membership) }
  let wrong : Json = {
    "invitation": invite,
    "membership": Json({ ..membership, organization_id: "unrelated-company", }),
  }
  let model = {
    ..gateway_auth_test_model(),
    endpoint: "https://company-join-fixture.invalid",
    token: "lnxs_join_fixture",
    portal: {
      ..demo.update(SelfService(SelectOrganization(""))),
      locale: English,
      route: SelfService,
      self_service: {
        ..demo.self_service,
        step: Organization,
        organization_mode: JoinCompany,
        invitation_code: " \{code} ",
      },
    },
  }
  (model, code, valid, wrong)
}

///|
async test "joining checks the receipt and bounds each explicit attempt" {
  let (model, code, valid, wrong) = company_join_fixture()
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  for
    (status, body, expected) in [
      (201, valid.stringify(), "accepted"),
      (200, valid.stringify(), "accepted"),
      (201, wrong.stringify(), "unconfirmed"),
      (201, "", "unconfirmed"),
      (0, "", "unconfirmed"),
      (403, "", "rejected"),
      (403, "{\"error\":{\"code\":\"InvitationRejected\"}}", "rejected"),
      (
        409, "{\"error\":{\"code\":\"InvitationTargetUnavailable\",\"message\":\"unavailable\"}}",
        "unavailable",
      ),
      (401, "{}", "expired"),
      (401, "", "expired"),
    ] {
    let inspect = mock_company_join_fetch(status, body)
    defer ignore(inspect(true))
    let result = request_company_join(model, code, timeout_ms=10)
    match result {
      CompanyJoinAccepted(organization_id) => {
        assert_eq(expected, "accepted")
        assert_eq(organization_id, "fixture-second-company")
      }
      CompanyJoinUnconfirmed => assert_eq(expected, "unconfirmed")
      CompanyJoinRejected => assert_eq(expected, "rejected")
      CompanyJoinTargetUnavailable => assert_eq(expected, "unavailable")
      CompanyJoinSessionExpired => assert_eq(expected, "expired")
    }
    assert_eq(
      @json.parse(inspect(false)),
      Json([
        [
          Json("POST"),
          Json("/v1/portal/self/invitations:accept"),
          Json(code),
          Json(true),
        ],
      ]),
    )
  }
}

///|
test "invitation rejection and timeout stay in the form while a genuine 401 recovers session" {
  let (model, code, _, _) = company_join_fixture()
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let submit : AppMessage = Portal(SelfService(SubmitJoinCompany))
  let (pending, _) = update(model, submit, emit)
  assert_true(pending.portal.self_service.invitation_joining)
  assert_true(update(pending, submit, emit).0 == pending)
  let result = fn(value) {
    scoped_outcome(pending, CompanyJoinFinished(sha256_label(code), value))
  }
  let rejected = update(pending, result(CompanyJoinRejected), emit).0
  assert_eq(rejected.token, model.token)
  assert_eq(rejected.session_generation, model.session_generation)
  assert_eq(
    rejected.portal.selected_organization_id,
    model.portal.selected_organization_id,
  )
  assert_eq(rejected.portal.organizations, model.portal.organizations)
  assert_eq(rejected.portal.self_service.invitation_code, " \{code} ")
  assert_false(rejected.portal.self_service.invitation_joining)
  assert_eq(rejected.portal.error_message, model.portal.error_message)
  assert_true(
    @enterprise_ui.render(rejected.portal).contains(
      "The invitation is invalid or unavailable.",
    ),
  )
  let other_page = rejected.portal.update(Navigate(Overview))
  assert_false(
    @enterprise_ui.render(other_page).contains(
      "The invitation is invalid or unavailable.",
    ),
  )
  let unknown = update(pending, result(CompanyJoinUnconfirmed), emit).0
  assert_true(
    @enterprise_ui.render(unknown.portal).contains(
      "Retry with the same invitation code.",
    ),
  )
  let (retried, _) = update(unknown, submit, emit)
  assert_true(retried.portal.self_service.invitation_joining)
  assert_eq(
    retried.portal.self_service.invitation_code,
    pending.portal.self_service.invitation_code,
  )
  let (switched, _) = update(
    pending,
    Portal(
      SelfService(
        SelectOrganization(
          model.portal.organizations[0].organization.organization_id,
        ),
      ),
    ),
    emit,
  )
  assert_false(switched.portal.self_service.invitation_joining)
  assert_true(
    update(
      switched,
      result(CompanyJoinAccepted("fixture-second-company")),
      emit,
    ).0 ==
    switched,
  )
  let expired = update(pending, result(CompanyJoinSessionExpired), emit).0
  assert_eq(expired.token, "")
  assert_true(expired.connecting)
}

///|
test "a member of one company can join another from their account" {
  let (fixture, code, _, _) = company_join_fixture()
  let company = fixture.portal.organizations[0]
  let company_id = company.organization.organization_id
  let portal = {
    ..fixture.portal,
    route: AccountAccess,
    organizations: [company],
    membership: Some(company.membership),
    selected_organization_id: Some(company_id),
    self_service: {
      ..fixture.portal.self_service,
      step: ChooseService,
      organization_mode: CreateCompany,
    },
  }
  let model = { ..fixture, portal, }
  let html = @enterprise_ui.render(portal)
  assert_true(html.contains("Join another company"))
  assert_false(html.contains("id=\"enterprise-organization\""))
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let submit = Portal(SelfService(SubmitJoinCompany))
  let (pending, _) = update(model, submit, emit)
  assert_eq(pending.portal.selected_organization_id, Some(company_id))
  assert_true(pending.portal.self_service.invitation_joining)
  let rejected = update(
      pending,
      scoped_outcome(
        pending,
        CompanyJoinFinished(sha256_label(code), CompanyJoinRejected),
      ),
      emit,
    ).0
  assert_eq(rejected.portal.selected_organization_id, Some(company_id))
  assert_eq(rejected.portal.self_service.invitation_code, " \{code} ")
  assert_true(
    @enterprise_ui.render(rejected.portal).contains(
      "The invitation is invalid or unavailable.",
    ),
  )
  let (retry, _) = update(rejected, submit, emit)
  let joined = update(
      retry,
      scoped_outcome(
        retry,
        CompanyJoinFinished(
          sha256_label(code),
          CompanyJoinAccepted("fixture-second-company"),
        ),
      ),
      emit,
    ).0
  assert_eq(
    joined.portal.selected_organization_id,
    Some("fixture-second-company"),
  )
  assert_true(joined.connecting)
}
