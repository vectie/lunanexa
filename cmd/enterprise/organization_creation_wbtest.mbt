///|
fn mock_company_creation_fetch(
  post_status : Int32,
  post_body : String,
  get_status : Int32,
  get_body : String,
) -> (Bool) -> String {
  let restore = @fixture.save(["fetch"])
  let calls : Array[@js.Value] = []

  fn fetch(url : String, options : @js.Value) -> @js.Value {
    let target = @web.url(url)
    let route = @web.field(target, "pathname")
    let verb = @web.field(options, "method")
    let headers = @web.get(options, "headers")
    let signal = @web.opt(options, "signal")
    let authority = @web.field(headers, "Authorization")
    let post = verb == "POST"
    let bounded = @web.exists(signal)
    guard @web.field(target, "origin") ==
      "https://company-creation-fixture.invalid" else {
      return @fixture.reject("invalid fixture origin")
    }
    let (status, content) = if post {
      (post_status, post_body)
    } else {
      (get_status, get_body)
    }
    calls.push(
      @web.as_array([
        @web.value(verb),
        @web.value(route),
        @web.value(bounded),
        @web.value(authority),
        if post {
          @web.get(@fixture.body(options), "idempotency_key")
        } else {
          @web.parse("null")
        },
      ]),
    )
    let reply = @fixture.reply(status, content)
    if content == "" {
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
fn company_creation_fixture() -> (
  AppModel,
  SelfServiceOrganizationCreateIntent,
  Json,
  Json,
) {
  let portal = @enterprise_ui.demo_state()
  let draft = {
    ..portal.self_service,
    step: Organization,
    subject_kind: "Company",
    legal_name: "Research Company Ltd",
    display_name: "Research Company",
    registration_number: "fixture-only-registration",
    country_region: "CN",
    registered_address: "1 Fixture Street",
    billing_contact_name: "Fixture Contact",
    billing_email: "finance@example.invalid",
  }
  let (intent, retry) = company_creation_intent(draft, () => "company-fixture")
  // SHA-256 of the controller's subject and registration intent, shortened as
  // in the native organization API. Keep it independent of the browser helper.
  let fingerprint = "4a42c143b641785a5f5e31f4c7d79237"
  let organization_id = "organization-" + fingerprint
  let membership = {
    ..portal.membership.unwrap(),
    membership_id: "membership-" + fingerprint,
    tenant_ref: "tenant-" + fingerprint,
    organization_id,
  }
  let summary : Json = {
    "organization_id": organization_id,
    "display_name": intent.display_name,
    "state": "PendingVerification",
    "legal_profile": Json(intent.legal_profile),
  }
  let company : Json = {
    "organization": summary,
    "membership": Json(membership),
    "default_project_id": "project-" + fingerprint,
  }
  let foreign : Json = {
    "organization": summary,
    "membership": Json({ ..membership, subject_ref: "other-subject", }),
  }
  let model = {
    ..gateway_auth_test_model(),
    token: "lnxs_company_fixture",
    endpoint: "https://company-creation-fixture.invalid",
    portal: {
      ..portal,
      route: SelfService,
      self_service: {
        ..draft,
        action_loading: true,
        action_error: None,
        company_creation_retry: Some(retry),
      },
    },
  }
  (model, intent, company, foreign)
}

///|
async test "company creation keeps one normal POST and recovers an ambiguous response with one exact GET" {
  let (model, intent, company, foreign) = company_creation_fixture()
  let catalog = fn(organizations : Array[Json]) {
    let body : Json = {
      "version": "fixture",
      "organizations": Json(organizations),
    }
    body.stringify()
  }
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  for
    (post_status, post_json, read_status, read_json, reads, expected) in [
      (201, company.stringify(), 500, "{}", 0, "confirmed"),
      (201, "", 200, catalog([foreign, company]), 1, "confirmed"),
      (201, foreign.stringify(), 200, catalog([company]), 1, "confirmed"),
      (201, "", 200, catalog([foreign]), 1, "unconfirmed"),
      (201, "", 503, "{}", 1, "unconfirmed"),
      (201, "", 401, "{}", 1, "HTTP 401"),
      (401, "{}", 500, "{}", 0, "HTTP 401"),
      (409, "{}", 500, "{}", 0, "HTTP 409"),
    ] {
    let inspect = mock_company_creation_fetch(
      post_status, post_json, read_status, read_json,
    )
    defer ignore(inspect(true))
    let result = submit_company_creation(model, intent, timeout_ms=10)
    match result {
      CompanyCreationConfirmed(value) => {
        assert_eq(expected, "confirmed")
        assert_eq(
          value.membership.subject_ref,
          model.portal.account.unwrap().subject_ref,
        )
      }
      CompanyCreationUnconfirmed => assert_eq(expected, "unconfirmed")
      CompanyCreationRejected(error) => assert_true(error.contains(expected))
    }
    guard @json.parse(inspect(false)) is Array(calls) else {
      fail("missing HTTP trace")
    }
    assert_eq(calls.length(), 1 + reads)
    let path = "/v1/portal/self/organizations"
    let bearer = "Bearer " + model.token
    assert_eq(
      calls[0],
      Json([
        Json("POST"),
        Json(path),
        Json(true),
        Json(bearer),
        Json(intent.idempotency_key),
      ]),
    )
    if reads > 0 {
      assert_eq(
        calls[1],
        Json([Json("GET"), Json(path), Json(true), Json(bearer), Json::null()]),
      )
    }
  }
}

///|
test "company creation recovery retains the draft and fences stale receipts" {
  let (model, intent, company, _) = company_creation_fixture()
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  assert_false(@enterprise_ui.company_creation_valid(model.portal.self_service))
  let receipt = scoped_outcome(
    model,
    OrganizationCreationChecked(
      intent.idempotency_key,
      CompanyCreationUnconfirmed,
    ),
  )
  let switched = { ..model, session_generation: model.session_generation + 1L, }
  assert_true(update(switched, receipt, emit).0 == switched)
  let retryable = update(model, receipt, emit).0
  assert_true(
    @enterprise_ui.company_creation_valid(retryable.portal.self_service),
  )
  assert_true(retryable.portal.self_service.action_error is Some(_))
  let (retry, _) = company_creation_intent(retryable.portal.self_service, () => {
    "new-intent"
  })
  assert_eq(retry.to_json(), intent.to_json())
  let created : @enterprise_ui.SelfServiceOrganizationView = @json.from_json(
    company,
  )
  let confirmed = CompanyCreationConfirmed(created)
  let obsolete = scoped_outcome(
    model,
    OrganizationCreationChecked("previous-intent", confirmed),
  )
  assert_true(update(model, obsolete, emit).0 == model)
  let current = scoped_outcome(
    model,
    OrganizationCreationChecked(intent.idempotency_key, confirmed),
  )
  let selected = update(model, current, emit).0
  assert_eq(
    selected.portal.selected_organization_id,
    Some(created.organization.organization_id),
  )
  assert_eq(selected.portal.self_service.company_creation_retry, None)
  assert_false(selected.portal.self_service.action_loading)
}
