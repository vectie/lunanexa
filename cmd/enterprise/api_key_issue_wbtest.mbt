///|
fn install_key_issue_fetch(
  credential_json : String,
  secret : String,
  lose_receipt : Bool,
  lose_first_read : Bool,
  retry_error_code : String,
  reject_first~ : Bool = false,
) -> (Bool) -> String {
  let restore = @fixture.save(["fetch"])
  let calls : Array[@js.Value] = []
  let credential = @web.parse(credential_json)
  let key = @web.field(credential, "key_id")
  let bodies : Array[@js.Value] = []
  let mut created = false
  let mut lost = false
  fn fetch(url : String, options : @js.Value) -> @js.Value {
    let target = @web.url(url)
    let route = @web.field(target, "pathname")
    let verb = @web.field(options, "method")
    let headers = @web.get(options, "headers")
    let scope = @web.field(headers, "X-LunaNexa-Organization")
    guard scope == @web.field(credential, "organization_id") else {
      return @fixture.reject("wrong organization")
    }
    calls.push(@web.value(verb + " " + route))
    let path = "/v1/portal/self/api-keys"
    if route == path && verb == "POST" {
      bodies.push(@web.get(options, "body"))
      guard @web.field(@fixture.body(options), "key_id") == key else {
        return @fixture.reject("different key identity")
      }
      if created || reject_first {
        let error = @web.obj({
          "code": @web.value(retry_error_code),
          "message": @web.value("fixture refused issuance"),
        })
        return @fixture.reply(409, @web.stringify(@web.obj({ "error": error })))
      }
      created = true
      if lose_receipt {
        return @fixture.reject("connection reset after commit")
      }
      return @fixture.reply(
        201,
        @web.stringify(
          @web.obj({
            "credential": credential,
            "secret": @web.value(secret),
            "trial_id": @web.parse("null"),
            "api_base_url": @web.parse("null"),
          }),
        ),
      )
    }
    if route == path && verb == "GET" {
      if lose_first_read && !lost {
        lost = true
        return @fixture.reply(503, "{}")
      }
      return @fixture.reply(
        200,
        if created {
          "[" + credential_json + "]"
        } else {
          "[]"
        },
      )
    }
    if route == path + "/" + key + ":secret" && created {
      return @fixture.reply(
        200,
        @web.stringify(
          @web.obj({ "key_id": @web.value(key), "secret": @web.value(secret) }),
        ),
      )
    }
    @fixture.reply(404, "{}")
  }
  @fixture.set("fetch", @web.value(fetch))
  fn read(finished : Bool) -> String {
    if finished {
      restore()
    }
    @web.stringify(
      @web.obj({
        "calls": @web.as_array(calls),
        "bodies": @web.as_array(bodies),
      }),
    )
  }
  read
}

///|
async test "API key submission recovers an accepted receipt and reuses the exact intent after a failed read" {
  let base = gateway_auth_test_model()
  let demo = @enterprise_ui.demo_state()
  let company = demo.membership.unwrap()
  let model = {
    ..base,
    token: "lnxs_fixture",
    portal: {
      ..demo,
      route: AccountAccess,
      api_keys: [],
      api_key_issue_open: true,
      api_key_issue_draft: {
        ..demo.api_key_issue_draft,
        display_name: "Fixture client",
      },
    },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (pending, _) = update(model, Portal(SubmitApiKeyIssue), emit)
  let attempt = pending.pending_api_key_issue.unwrap()
  let intent = attempt.intent
  let credential = {
    ..demo.api_keys[0],
    key_id: intent.key_id,
    tenant_ref: company.tenant_ref,
    organization_id: Some(company.organization_id),
    subject_ref: company.subject_ref,
    project_id: Some(intent.project_id),
    display_name: intent.display_name,
    scopes: intent.scopes,
    allowed_models: intent.allowed_models,
    expires_unix_ms: intent.expires_unix_ms,
    revoked_unix_ms: None,
  }
  let secret = "lnx_" + "a".repeat(64)
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  for (lost, read_failure) in [(false, false), (true, false), (true, true)] {
    let inspect = install_key_issue_fetch(
      Json(credential).stringify(),
      secret,
      lost,
      read_failure,
      "ApiKeyRejected",
    )
    defer ignore(inspect(true))
    let first = submit_api_key_issue(model, attempt, false)
    let completed = if read_failure {
      assert_true(first is KeyIssueUnconfirmed)
      let (unconfirmed, _) = update(
        pending,
        scoped_outcome(pending, ApiKeyIssueCompleted(intent.key_id, first)),
        emit,
      )
      assert_false(unconfirmed.portal.loading)
      assert_true(unconfirmed.portal.api_key_issue_open)
      let (retried, _) = update(unconfirmed, Portal(SubmitApiKeyIssue), emit)
      let retry = retried.pending_api_key_issue.unwrap()
      assert_true(retry.intent == attempt.intent)
      assert_true(update(retried, Portal(SubmitApiKeyIssue), emit).0 == retried)
      let result = submit_api_key_issue(model, retry, true)
      update(
        retried,
        scoped_outcome(retried, ApiKeyIssueCompleted(intent.key_id, result)),
        emit,
      ).0
    } else {
      update(
        pending,
        scoped_outcome(pending, ApiKeyIssueCompleted(intent.key_id, first)),
        emit,
      ).0
    }
    assert_true(completed.pending_api_key_issue is None)
    assert_false(completed.portal.api_key_issue_open)
    assert_eq(completed.portal.api_keys.length(), 1)
    assert_eq(completed.portal.one_time_api_key_secret.unwrap().secret, secret)
    guard @json.parse(inspect(false))
      is { "calls": Array(calls), "bodies": Array(bodies), .. } else {
      fail("missing captured requests")
    }
    assert_eq(
      calls.length(),
      if read_failure {
        5
      } else if lost {
        3
      } else {
        1
      },
    )
    assert_eq(bodies.length(), if read_failure { 2 } else { 1 })
    assert_true(
      bodies.all(value => value == Json(intent.to_json().stringify())),
    )
  }
  let signed_out = signed_out_model(pending)
  let (late, _) = update(
    signed_out,
    scoped_outcome(
      pending,
      ApiKeyIssueCompleted(intent.key_id, KeyIssueUnconfirmed),
    ),
    emit,
  )
  assert_true(late == signed_out)
  let first_company = model.portal.organizations[0]
  let other_company = {
    ..first_company,
    organization: {
      ..first_company.organization,
      organization_id: "another-company",
    },
    membership: {
      ..first_company.membership,
      organization_id: "another-company",
      tenant_ref: "another-tenant",
    },
  }
  let pending = {
    ..pending,
    portal: { ..pending.portal, organizations: [first_company, other_company], },
  }
  let (switched, _) = update(
    pending,
    Portal(SelfService(SelectOrganization("another-company"))),
    emit,
  )
  assert_true(switched.pending_api_key_issue is None)
  let late_receipt = KeyIssueAccepted({
    credential,
    secret,
    api_base_url: None,
    trial_id: None,
  })
  let (ignored, _) = update(
    switched,
    scoped_outcome(pending, ApiKeyIssueCompleted(intent.key_id, late_receipt)),
    emit,
  )
  assert_true(ignored == switched)
  assert_true(ignored.portal.one_time_api_key_secret is None)
  assert_true(ignored.portal.api_keys.is_empty())
}

///|
async test "a changed membership closes key creation and refreshes the original company without exposing a late secret" {
  let demo = @enterprise_ui.demo_state()
  let membership = demo.membership.unwrap()
  let portal = {
    ..demo,
    route: AccountAccess,
    api_key_issue_open: true,
    api_key_issue_draft: {
      ..demo.api_key_issue_draft,
      display_name: "Fixture client",
    },
  }
  let model = { ..gateway_auth_test_model(), token: "lnxs_fixture", portal, }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (pending, _) = update(model, Portal(SubmitApiKeyIssue), emit)
  let attempt = pending.pending_api_key_issue.unwrap()
  let intent = attempt.intent
  assert_eq(intent.expected_membership_id, Some(membership.membership_id))
  let credential = {
    ..demo.api_keys[0],
    key_id: intent.key_id,
    organization_id: Some(membership.organization_id),
    tenant_ref: membership.tenant_ref,
    subject_ref: membership.subject_ref,
    project_id: Some(intent.project_id),
    display_name: intent.display_name,
    scopes: intent.scopes,
    allowed_models: intent.allowed_models,
  }
  let secret = "lnx_" + "a".repeat(64)
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  let inspect = install_key_issue_fetch(
    Json(credential).stringify(),
    secret,
    false,
    false,
    "MembershipChanged",
    reject_first=true,
  )
  defer ignore(inspect(true))
  let result = submit_api_key_issue(model, attempt, false)
  assert_true(result is KeyIssueMembershipChanged)
  assert_true(
    @json.parse(inspect(false))
    is { "calls": ["POST /v1/portal/self/api-keys"], .. },
  )
  let (refreshing, _) = complete_api_key_issue(
    pending,
    intent.key_id,
    result,
    emit,
  )
  assert_true(refreshing.connecting)
  assert_eq(refreshing.token, model.token)
  assert_eq(refreshing.session_generation, model.session_generation + 1L)
  assert_eq(
    @enterprise_ui.selected_organization_header(refreshing.portal),
    Some(membership.organization_id),
  )
  assert_true(refreshing.pending_api_key_issue is None)
  assert_false(refreshing.portal.api_key_issue_open)
  assert_true(refreshing.portal.api_keys.is_empty())
  let rejoined = {
    ..pending,
    portal: {
      ..pending.portal,
      membership: Some({
        ..membership,
        membership_id: "replacement-membership",
      }),
    },
  }
  let late = KeyIssueAccepted({
    credential,
    secret,
    api_base_url: None,
    trial_id: None,
  })
  let (unchanged, _) = complete_api_key_issue(
    rejoined,
    intent.key_id,
    late,
    emit,
  )
  assert_true(unchanged == rejoined)
  assert_true(unchanged.portal.one_time_api_key_secret is None)
}

///|
async test "a repriced hosted offer does not discard a committed key with a lost receipt" {
  let demo = @enterprise_ui.demo_state()
  let offer = hosted_api_test_offer()
  let project = demo.project_id
  let portal = {
    ..demo,
    route: Models,
    api_keys: [],
    hosted_api_offers: Offers({
      offers: [offer],
      billing_projects: Map([
        (offer.model_alias, [{ project_id: project, display_name: "Fixture", }]),
      ]),
    }),
  }.update(CreateHostedApiKey(offer.model_alias))
  let model = { ..gateway_auth_test_model(), token: "lnxs_fixture", portal, }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let pending = update(model, Portal(SubmitApiKeyIssue), emit).0
  let attempt = pending.pending_api_key_issue.unwrap()
  let membership = portal.membership.unwrap()
  let intent = attempt.intent
  let credential = {
    ..demo.api_keys[0],
    key_id: intent.key_id,
    organization_id: Some(membership.organization_id),
    tenant_ref: membership.tenant_ref,
    subject_ref: membership.subject_ref,
    project_id: Some(project),
    display_name: intent.display_name,
    maximum_requests: intent.maximum_requests,
    scopes: intent.scopes,
    allowed_models: intent.allowed_models,
    expires_unix_ms: intent.expires_unix_ms,
    revoked_unix_ms: None,
  }
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  let inspect = install_key_issue_fetch(
    Json(credential).stringify(),
    "lnx_" + "a".repeat(64),
    true,
    true,
    "HostedApiOfferChanged",
  )
  defer ignore(inspect(true))
  assert_true(
    submit_api_key_issue(model, attempt, false) is KeyIssueUnconfirmed,
  )
  assert_true(submit_api_key_issue(model, attempt, true) is KeyIssueAccepted(_))
  guard @json.parse(inspect(false))
    is { "bodies": [String(first), String(second)], .. } else {
    fail("expected two attempts")
  }
  assert_eq(first, second)
  assert_eq(intent.expected_hosted_offer, Some(offer))
}
