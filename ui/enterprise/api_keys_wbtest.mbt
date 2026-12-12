///|
test "key creation decodes nullable and legacy array API URLs" {
  let credential = demo_state().api_keys[0].to_json()
  for
    url in [
      ("https://api.example.invalid" : Json),
      (["https://api.example.invalid"] : Json),
    ] {
    let issued : IssuedApiKeyView = @json.from_json({
      "credential": credential,
      "secret": "fixture-secret",
      "api_base_url": url,
      "trial_id": "trial-fixture",
    })
    assert_eq(issued.api_base_url, Some("https://api.example.invalid"))
    assert_eq(issued.secret, "fixture-secret")
    assert_eq(issued.trial_id, Some("trial-fixture"))
  }
  for url in [Json::null(), ([] : Json)] {
    let issued : IssuedApiKeyView = @json.from_json({
      "credential": credential,
      "secret": "fixture-secret",
      "api_base_url": url,
    })
    assert_eq(issued.api_base_url, None)
    assert_eq(issued.trial_id, None)
  }
}

///|
test "private model key form and unlimited key card omit quota controls" {
  let base = demo_state()
  let state = {
    ..base,
    route: Models,
    deliveries: {
      ..base.deliveries,
      external_model: Some({
        model_alias: "glm-5.3.flash",
        state: "Running",
        can_stop: true,
        ready: true,
        service_id: "fixture-model-service",
        context_window_tokens: Some(850000),
        connection: None,
        can_switch: false,
        restore: None,
        transition: None,
      }),
    },
    api_key_issue_draft: {
      ..base.api_key_issue_draft,
      allowed_models: "glm-5.3.flash",
      display_name: "GLM",
    },
    api_key_issue_open: true,
  }
  assert_true(api_key_uses_unmetered_model(state))
  let form = render(state)
  assert_false(form.contains("api-key-maximum-requests"))
  assert_true(form.contains("api-key-lifetime"))
  let shared = {
    ..state,
    api_key_issue_draft: {
      ..state.api_key_issue_draft,
      allowed_models: "shared.model",
    },
  }
  assert_false(api_key_uses_unmetered_model(shared))
  let shared_form = render(shared)
  assert_true(shared_form.contains("api-key-maximum-requests"))
  let shared_trial = {
    ..shared,
    deliveries: {
      ..shared.deliveries,
      options: {
        ..shared.deliveries.options,
        shared_trials: [
          {
            node_id: "trial-node-text",
            node_label: "Shared Spark 2",
            model_alias: "text.qwen",
            model_name: "Qwen 27B",
            kind: "Text",
            node_online: true,
            service_responding: false,
            public_url: "https://example.test/user/",
            shared: true,
            connection: None,
            request_limit: "none",
          },
        ],
      },
    },
  }.update(OpenSharedTrialApiKey("text.qwen"))
  assert_eq(shared_trial.route, Models)
  assert_eq(shared_trial.api_key_issue_draft.allowed_models, "text.qwen")
  assert_true(api_key_uses_unmetered_model(shared_trial))
  let alias_name = "glm-5.3.flash"
  let overlap = {
    ..shared_trial,
    deliveries: {
      ..shared_trial.deliveries,
      options: {
        ..shared_trial.deliveries.options,
        shared_trials: [
          {
            ..shared_trial.deliveries.options.shared_trials[0],
            model_alias: alias_name,
          },
        ],
      },
    },
  }
  let manual = overlap.update(ApiKeyAllowedModelsChanged(alias_name))
  let unresolved = {
    ..manual,
    api_keys: [
      {
        ..manual.api_keys[0],
        allowed_models: [alias_name],
        maximum_requests: 0L,
        model_sources: Some(source_for_model(alias_name, "choose")),
      },
    ],
  }
  assert_eq(reusable_keys(unresolved, alias_name, false).length(), 1)
  assert_eq(reusable_keys(unresolved, alias_name, true).length(), 1)
  assert_false(
    company_probe_eligible(unresolved, alias_name, unresolved.api_keys[0]),
  )
  assert_false(
    connection_key_eligible(unresolved, alias_name, unresolved.api_keys[0]),
  )
  assert_false(api_key_issue_valid(manual))
  assert_true(render(manual).contains("Choose service"))
  for
    (event, source) in [
      (CreateModelApiKey(alias_name), "company"),
      (OpenSharedTrialApiKey(alias_name), "shared"),
    ] {
    let chosen = overlap.update(event)
    assert_eq(api_key_sources(chosen).unwrap().get(alias_name), Some(source))
    assert_eq(
      api_key_sources(manual.update(SelectModelSource(alias_name, source))),
      api_key_sources(chosen),
    )
    let key = { ..chosen.api_keys[0], model_sources: api_key_sources(chosen), }
    assert_eq(key.serves(alias_name, true), source == "shared")
    assert_eq(key.serves(alias_name, false), source == "company")
    let (window, _) = connection_settings(
      { ..chosen, api_keys: [key], },
      alias_name,
      key_id=Some(key.key_id),
    )
    assert_eq(window, if source == "company" { Some(850000) } else { None })
  }
  assert_false(render(shared_trial).contains("api-key-maximum-requests"))
  let mixed = {
    ..shared_trial,
    api_key_issue_draft: {
      ..shared_trial.api_key_issue_draft,
      allowed_models: "glm-5.3.flash, text.qwen",
    },
  }
  assert_true(api_key_uses_unmetered_model(mixed))
  assert_false(render(mixed).contains("api-key-maximum-requests"))
  let advanced_start = shared_form
    .find("<details class=\"api-key-advanced\">")
    .unwrap()
  let advanced_rest = shared_form[advanced_start:]
  let advanced = advanced_rest[:advanced_rest
    .to_owned()
    .find("</details>")
    .unwrap()]
  assert_true(advanced.contains("<summary>Advanced</summary>"))
  for id in ["api-key-project-id", "api-key-models", "api-key-maximum-requests"] {
    assert_true(advanced.contains(id))
  }
  assert_true(advanced.contains("scope-picker"))
  assert_false(advanced.contains("api-key-display-name"))
  assert_false(advanced.contains("api-key-lifetime"))
  assert_false(shared_form.contains("Trial keys follow trial limits"))
  let key = {
    ..base.api_keys[0],
    maximum_requests: 0L,
    consumed_requests: 1000001L,
  }
  assert_eq(
    api_key_state(English, key, base.machine_access.now_unix_ms).1,
    "active",
  )
  let account = render({ ..base, route: AccountAccess, api_keys: [key], })
  assert_false(account.contains("role=\"progressbar\""))
  assert_false(account.contains("1000001 / 0"))
}

///|
test "key creation error is visible inside its dialog" {
  let base = demo_state()
  let dialog = render({
    ..base,
    route: Models,
    api_key_issue_open: true,
    error_message: Some("Key creation failed"),
  })
  assert_true(dialog.contains("role=\"alert\""))
  assert_true(dialog.contains("Key creation failed"))
}

///|
test "company overview omits an unrelated expired personal trial" {
  let base = demo_state()
  let trial : TrialEntitlementView = {
    consumed_requests: None,
    max_output_tokens: None,
    trial_id: "old-trial",
    organization_id: "old-trial-org",
    tenant_ref: "old-trial-tenant",
    project_id: "old-trial-project",
    allowed_models: ["text.qwen"],
    maximum_requests: 100L,
    starts_unix_ms: base.machine_access.now_unix_ms - 7200000L,
    expires_unix_ms: base.machine_access.now_unix_ms - 3600000L,
    api_key_id: None,
    revoked_unix_ms: None,
  }
  let page = render({ ..base, route: Overview, trial: Some(trial), })
  assert_false(page.contains("text.qwen"))
  assert_false(page.contains("Create trial API key"))
}
