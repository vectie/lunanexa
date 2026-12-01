///|
extern "js" fn install_key_issue_fetch(
  credential_json : String,
  secret : String,
  lose_receipt : Bool,
  lose_first_read : Bool,
) -> (Bool) -> String =
  #| (credentialJson, secret, loseReceipt, loseFirstRead) => {
  #|   const previous = globalThis.fetch;
  #|   const credential = JSON.parse(credentialJson);
  #|   const bodies = [];
  #|   const calls = [];
  #|   let created = false;
  #|   let lostRead = false;
  #|   const response = (status, value) => ({ ok: status < 400, status, text: async () => JSON.stringify(value) });
  #|   globalThis.fetch = async (url, options) => {
  #|     const path = new URL(url).pathname;
  #|     const company = options.headers["X-LunaNexa-Organization"];
  #|     if (company !== credential.organization_id) throw new Error("wrong organization");
  #|     calls.push(`${options.method} ${path}`);
  #|     if (path === "/v1/portal/self/api-keys" && options.method === "POST") {
  #|       bodies.push(options.body);
  #|       if (JSON.parse(options.body).key_id !== credential.key_id) throw new Error("different key identity");
  #|       if (created) return response(409, { error: { code: "ApiKeyRejected" } });
  #|       created = true;
  #|       if (loseReceipt) throw new Error("connection reset after commit");
  #|       return response(201, { credential, secret, trial_id: null, api_base_url: null });
  #|     }
  #|     if (path === "/v1/portal/self/api-keys" && options.method === "GET") {
  #|       if (loseFirstRead && !lostRead) {
  #|         lostRead = true;
  #|         return response(503, {});
  #|       }
  #|       return response(200, created ? [credential] : []);
  #|     }
  #|     if (path === `/v1/portal/self/api-keys/${credential.key_id}:secret` && created) {
  #|       return response(200, { key_id: credential.key_id, secret });
  #|     }
  #|     return response(404, {});
  #|   };
  #|   return restore => {
  #|     if (restore) globalThis.fetch = previous;
  #|     return JSON.stringify({ calls, bodies });
  #|   };
  #| }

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
