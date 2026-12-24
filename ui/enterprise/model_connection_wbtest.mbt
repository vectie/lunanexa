///|
test "MaaS connection metadata accepts live and older controller responses" {
  let live : ExternalModelServiceView = @json.from_json({
    "model_alias": "glm-5.3.flash",
    "state": "Running",
    "can_stop": true,
    "ready": true,
    "context_window_tokens": [850000],
  })
  assert_eq(live.context_window_tokens, Some(850000))
  assert_eq(model_context_label(live.context_window_tokens), "850000")
  let nullable : ExternalModelServiceView = @json.from_json({
    "model_alias": "glm-5.3.flash",
    "state": "Running",
    "can_stop": true,
    "ready": true,
    "context_window_tokens": 65536,
  })
  assert_eq(model_context_label(nullable.context_window_tokens), "64K")
  let older : ExternalModelServiceView = @json.from_json({
    "model_alias": "glm-5.3.flash",
    "state": "Running",
    "can_stop": true,
    "ready": false,
  })
  assert_eq(older.context_window_tokens, None)
  assert_true(older.transition is None)
  assert_eq(model_context_label(older.context_window_tokens), "—")
}

///|
test "private model call example uses chat completion without secrets or infrastructure prerequisites" {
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
  }
  let value : OneTimeApiKeySecret = {
    key_id: "test-key",
    display_name: "GLM",
    secret: "never-copy-this",
    allowed_models: ["glm-5.3.flash"],
    api_base_url: Some("https://api.example.invalid"),
    tenant_ref: "company",
    memory_ceiling_mib: None,
    hosted_output_limit: None,
  }
  let example = api_key_first_call_example(state, value)
  assert_true(example.contains("/user/v1/chat/completions"))
  assert_true(example.contains("glm-5.3.flash"))
  assert_true(example.contains("$API_KEY"))
  for hidden in ["never-copy-this", "uuidgen", "memory_mib", "/workloads", "jq"] {
    assert_false(example.contains(hidden))
  }
  let page = render(state)
  assert_true(page.contains("Manage API keys"))
  assert_true(page.contains("Copy Call example"))
  assert_true(page.contains("TRAE"))
  assert_true(page.contains("Copy Base URL"))
  assert_false(page.contains("Full URL: on"))
  let trae = render(state.update(ModelDesk(ChooseClient(Trae))))
  assert_true(trae.contains("Full URL: on"))
  assert_true(trae.contains("16384"))
  assert_true(trae.contains("Multimodal: off"))
  assert_true(trae.contains("/chat/completions"))
  assert_true(trae.contains("/docs/?page=client-api#trae"))
  assert_false(trae.contains("Copy Base URL"))
  assert_false(page.contains("<details class=\"ln-advanced\" open"))
  assert_true(page.contains("/docs/?page=client-api"))
  let overview = render({
    ..state,
    route: Overview,
    deliveries: { ..state.deliveries, loaded: true, },
  })
  assert_true(overview.contains("API ready"))
  assert_true(overview.contains("glm-5.3.flash"))
  assert_false(overview.contains("No dedicated service has been started"))
  let reserved = {
    ..state,
    route: MachineAccess,
    machine_access: { ..state.machine_access, machines: [], },
    deliveries: {
      ..state.deliveries,
      options: {
        reservations: [
          {
            reservation_id: "company-reservation",
            label: "company machines",
            node_count: 2,
            expires_at_ms: state.machine_access.now_unix_ms + 86400000L,
          },
        ],
        templates: [],
        shared_trials: [],
      },
    },
  }
  let machines = render(reserved)
  assert_true(machines.contains("Company reserved machines"))
  assert_true(machines.contains("Open model API"))
  assert_false(machines.contains("No published delivery templates"))
  let expired = {
    ..reserved,
    deliveries: {
      ..reserved.deliveries,
      options: {
        ..reserved.deliveries.options,
        reservations: [
          { ..reserved.deliveries.options.reservations[0], expires_at_ms: 1L, },
        ],
      },
    },
  }
  assert_false(render(expired).contains("Company reserved machines"))
  let trial = {
    ..reserved,
    deliveries: {
      ..reserved.deliveries,
      options: {
        ..reserved.deliveries.options,
        shared_trials: [
          {
            node_id: "spark-trial-a",
            node_label: "Spark trial 1",
            model_alias: "MiniMax-H3",
            model_name: "MiniMax-H3",
            kind: "Video",
            node_online: true,
            service_responding: true,
            public_url: "https://example.test/comfyui/",
            shared: true,
            connection: None,
            request_limit: "none",
          },
          {
            node_id: "spark-trial-b",
            node_label: "Spark trial 2",
            model_alias: "Qwen3.8-27B",
            model_name: "Qwen3.8-27B",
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
  }
  let trial_html = render(trial)
  assert_true(trial_html.contains("Shared trial machines"))
  assert_true(trial_html.contains("MiniMax-H3"))
  assert_true(trial_html.contains("Qwen3.8-27B"))
  assert_true(trial_html.contains("model service not responding"))
  assert_true(trial_html.contains("https://example.test/comfyui/"))
  assert_false(trial_html.contains("https://example.test/user/"))
  let text_responding = {
    ..trial,
    deliveries: {
      ..trial.deliveries,
      options: {
        ..trial.deliveries.options,
        shared_trials: [
          trial.deliveries.options.shared_trials[0],
          {
            ..trial.deliveries.options.shared_trials[1],
            service_responding: true,
          },
        ],
      },
    },
  }
  assert_false(render(text_responding).contains("https://example.test/user/"))
  assert_true(render({ ..trial, route: Models, }).contains("Qwen3.8-27B"))
  assert_true(
    render({ ..trial, route: Models, }.update(ModelDesk(OpenSection(Discover)))).contains(
      "Shared trial machines",
    ),
  )
  let shared = api_key_first_call_example(state, {
    ..value,
    allowed_models: ["text.qwen"],
  })
  assert_true(shared.contains("/v1/workloads"))
  let hostile = model_api_example(
    "https://api.example.invalid/v1", "model'$(never-run)",
  )
  assert_true(hostile.contains("'\"'\"'"))
}

///|
test "connection examples retain safe credential handling for normal stream and discovery" {
  let base = "https://suanli.kechuangfuwu.com:8443/user/v1/"
  let unary = model_api_example(base, "glm-5.3.flash")
  let streaming = model_api_example(base, "glm-5.3.flash", stream=true)
  assert_true(unary.contains("test -n \"$API_KEY\" && curl"))
  assert_true(unary.contains("\"max_tokens\":1024"))
  assert_true(unary.contains("\"stream\":false"))
  assert_true(streaming.contains("--no-buffer"))
  assert_true(streaming.contains("\"stream\":true"))
  let discovery = model_discovery_example(base)
  assert_true(discovery.contains("/user/v1/models'"))
  for example in [unary, streaming, discovery] {
    assert_true(example.contains("Authorization: Bearer $API_KEY"))
    assert_false(example.contains("//chat"))
    assert_false(example.contains("//models"))
    assert_false(example.contains("api-key-"))
  }
}

///|
test "model card reuses explicit keys of any size and excludes stale grants" {
  let base = demo_state()
  let service : ExternalModelServiceView = @json.from_json({
    "model_alias": "chosen",
    "connection": {
      "input_bytes": 65536,
      "output_tokens": 100,
      "context": 1024,
      "revision": "current",
      "image": false,
    },
    "state": "Running",
    "can_stop": false,
    "ready": true,
  })
  let state = {
    ..base,
    route: Models,
    deliveries: { ..base.deliveries, external_model: Some(service), },
  }
  for names in [["chosen"], ["other", "chosen"], ["one", "two", "chosen"]] {
    let key = {
      ..base.api_keys[0],
      scopes: [Inference],
      allowed_models: names,
    }
    assert_true(company_probe_eligible(state, "chosen", key))
    let retry = {
      ..state,
      api_keys: [{ ..key, maximum_requests: 1L, consumed_requests: 0L, }],
      company_probe: Some({
        key_id: key.key_id,
        model: "chosen",
        revision: "current",
        retry_stream: true,
        passed: false,
        summary: "Chat ✓",
        case_ref: "runtime-1234567890abcdef",
      }),
    }
    assert_true(retry_stream_available(retry, key.key_id, "chosen"))
    assert_false(retry_stream_available(retry, "another", "chosen"))
    assert_true(render(retry).contains("Retry stream"))
    let reopen = retry
      .update(ModelDesk(ShowQr("chosen", false)))
      .update(DismissModelConnectionQr)
    assert_true(retry_stream_available(reopen, key.key_id, "chosen"))
    assert_true(render(reopen).contains("Retry stream"))
    assert_true(render(retry).contains("runtime-1234567890abcdef"))
    let stale = {
      ..retry,
      company_probe: Some({
        ..retry.company_probe.unwrap(),
        revision: "previous",
      }),
    }
    assert_false(render(stale).contains("Retry stream"))
    assert_false(render(stale).contains("runtime-1234567890abcdef"))
    assert_false(
      company_probe_eligible(state, "chosen", {
        ..key,
        revoked_unix_ms: Some(1L),
      }),
    )
    assert_false(
      company_probe_eligible(state, "chosen", { ..key, expires_unix_ms: 1L, }),
    )
    assert_false(
      company_probe_eligible(state, "chosen", { ..key, subject_ref: "foreign", }),
    )
    let html = render({ ..state, api_keys: [key], })
    assert_true(html.contains("Test connection"))
    assert_false(html.contains("Test one"))
    let example = api_key_first_call_example(state, {
      key_id: key.key_id,
      display_name: "Private",
      secret: "not-in-example",
      allowed_models: names,
      api_base_url: None,
      tenant_ref: key.tenant_ref,
      memory_ceiling_mib: None,
      hosted_output_limit: None,
    })
    assert_true(example.contains("/user/v1/chat/completions"))
    assert_true(example.contains("chosen"))
    assert_false(example.contains("not-in-example"))
  }
  assert_false(
    company_probe_eligible(state, "chosen", {
      ..base.api_keys[0],
      allowed_models: [],
    }),
  )
}

///|
test "configuration, examples and private QR share the active service budget" {
  let live : ExternalModelServiceView = @json.from_json({
    "model_alias": "vision",
    "state": "Running",
    "ready": true,
    "can_stop": true,
    "context_window_tokens": 524288,
    "connection": {
      "image": true,
      "context": 524288,
      "output_tokens": 32768,
      "input_bytes": 1048576,
    },
  })
  let base = demo_state()
  let state = {
    ..base,
    route: Models,
    deliveries: { ..base.deliveries, external_model: Some(live), },
  }
  assert_eq(connection_output_budget(state, "vision"), 16384)
  let (window, limits) = connection_settings(state, "vision")
  let qr = model_connection_import_json(
    public_maas_base_url(),
    "vision",
    "redacted",
    window~,
    limits~,
    max_output_tokens=suggested_output(window, limits),
  )
  assert_true(
    qr
    is {
      "max_input_tokens": 507904,
      "max_output_tokens": 16384,
      "image_input": true,
      "max_input_bytes": 1048576,
      ..
    },
  )
  assert_false(qr is { "tool_calling": _, .. })
  assert_false(qr.stringify().contains("chat/completions"))
  let page = render(state.update(ModelDesk(ChooseClient(WorkBuddy))))
  assert_false(page.contains("Copy Base URL"))
  for
    value in [
      "507904", "WorkBuddy", "Image input on", "1048576", "/docs/?page=client-api#workbuddy",
    ] {
    assert_true(page.contains(value))
  }
  assert_eq(suggested_output(Some(4096), live.connection), 2048)
  let paired = Some({
    ..live.connection.unwrap(),
    output_tokens: 131072,
    independent_input_tokens: Some(524288),
  })
  assert_eq(suggested_output(window, paired), 32768)
  let imported = model_connection_import_json(
    public_maas_base_url(),
    "independent",
    "redacted",
    window~,
    limits=paired,
    max_output_tokens=suggested_output(window, paired),
  )
  assert_true(
    imported is { "max_input_tokens": 524288, "max_output_tokens": 32768, .. },
  )
  assert_eq(
    suggested_output(
      Some(524288),
      Some({ ..live.connection.unwrap(), output_tokens: 512, }),
    ),
    512,
  )
}
