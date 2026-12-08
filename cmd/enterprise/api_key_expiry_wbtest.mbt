///|
test "company API key lifetime is independent of an expired personal trial" {
  let portal = @enterprise_ui.demo_state()
  let membership = portal.membership.unwrap()
  let now = portal.machine_access.now_unix_ms
  let trial : @enterprise_ui.TrialEntitlementView = {
    consumed_requests: None,
    max_output_tokens: None,
    trial_id: "expired-personal-trial",
    organization_id: "personal-trial-organization",
    tenant_ref: "personal-trial-tenant",
    project_id: "personal-trial-project",
    allowed_models: ["text.qwen"],
    maximum_requests: 100L,
    starts_unix_ms: now - 86400000L,
    expires_unix_ms: now - 1000L,
    api_key_id: None,
    revoked_unix_ms: None,
  }
  let state = { ..portal, trial: Some(trial), }
  let requested_expiry = now +
    portal.api_key_issue_draft.lifetime_days.to_int64() * 86400000L
  assert_eq(api_key_issue_expiry(state, now), requested_expiry)
  let same_scope = {
    ..trial,
    organization_id: membership.organization_id,
    tenant_ref: membership.tenant_ref,
    project_id: portal.project_id,
    expires_unix_ms: now + 3600000L,
  }
  assert_eq(
    api_key_issue_expiry({ ..portal, trial: Some(same_scope), }, now),
    same_scope.expires_unix_ms,
  )
  for expiry in [now - 1000L, now] {
    assert_eq(
      api_key_issue_expiry(
        { ..portal, trial: Some({ ..same_scope, expires_unix_ms: expiry, }), },
        now,
      ),
      requested_expiry,
    )
  }
  assert_eq(
    api_key_issue_expiry(
      {
        ..portal,
        trial: Some({ ..same_scope, project_id: "another-project", }),
      },
      now,
    ),
    requested_expiry,
  )
  assert_eq(
    api_key_issue_expiry(
      {
        ..portal,
        trial: Some({ ..same_scope, tenant_ref: "another-tenant", }),
      },
      now,
    ),
    requested_expiry,
  )
  assert_eq(
    api_key_issue_expiry(
      { ..portal, trial: Some({ ..same_scope, revoked_unix_ms: Some(now), }), },
      now,
    ),
    requested_expiry,
  )
}

///|
test "successful key issuance closes the creation form and reveals only the one-time result" {
  let base = gateway_auth_test_model()
  let portal = @enterprise_ui.demo_state()
  let model = {
    ..base,
    portal: {
      ..portal,
      route: Models,
      api_key_issue_open: true,
      loading: true,
    },
  }
  let issued : @enterprise_ui.IssuedApiKeyView = {
    credential: { ..portal.api_keys[0], maximum_requests: 0L, },
    secret: "fixture-only-secret",
    api_base_url: Some("https://api.example.invalid"),
    trial_id: None,
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (updated, _) = update(
    model,
    Outcome(ApiKeyIssued(model.session_generation, issued, None)),
    emit,
  )
  assert_false(updated.portal.api_key_issue_open)
  assert_false(updated.portal.loading)
  assert_eq(updated.portal.route, Models)
  assert_eq(updated.portal.api_keys[0].maximum_requests, 0L)
  assert_true(updated.portal.one_time_api_key_secret is Some(_))
}

///|
test "successful key issuance updates only its returned personal trial binding" {
  let base = gateway_auth_test_model()
  let portal = @enterprise_ui.demo_state()
  let membership = portal.membership.unwrap()
  let now = portal.machine_access.now_unix_ms
  let trial : @enterprise_ui.TrialEntitlementView = {
    consumed_requests: None,
    max_output_tokens: Some(1024),
    trial_id: "issued-trial",
    organization_id: membership.organization_id,
    tenant_ref: membership.tenant_ref,
    project_id: portal.project_id,
    allowed_models: ["text.qwen"],
    maximum_requests: 100L,
    starts_unix_ms: now - 1L,
    expires_unix_ms: now + 3600000L,
    api_key_id: None,
    revoked_unix_ms: None,
  }
  let model = { ..base, portal: { ..portal, trial: Some(trial), }, }
  let credential = { ..portal.api_keys[0], allowed_models: ["text.qwen"], }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  for trial_id in [None, Some("another-trial"), Some(trial.trial_id)] {
    let issued : @enterprise_ui.IssuedApiKeyView = {
      credential,
      secret: "fixture-only-secret",
      api_base_url: None,
      trial_id,
    }
    let (updated, _) = update(
      model,
      Outcome(ApiKeyIssued(model.session_generation, issued, None)),
      emit,
    )
    assert_eq(
      updated.portal.trial.unwrap().api_key_id,
      if trial_id == Some(trial.trial_id) {
        Some(credential.key_id)
      } else {
        None
      },
    )
  }
}

///|
test "a 100-day key uses the explicit expiry contract" {
  let portal = @enterprise_ui.demo_state()
  let now = portal.machine_access.now_unix_ms
  let state = {
    ..portal,
    api_key_issue_draft: { ..portal.api_key_issue_draft, lifetime_days: 100, },
  }
  let intent = portal_api_key_issue_intent(state, "fixture-key", now)
  assert_eq(intent.expires_unix_ms, now + 8640000000L)
  assert_eq(intent.lifetime_days, None)
  assert_true(
    intent.to_json() is Object(fields) && !fields.contains("lifetime_days"),
  )
}
