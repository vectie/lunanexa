///|
test "conversation scheduling is scoped to a principal and independent of prompt reuse" {
  let h = { "x-conversation-id": "turns", "X-LunaFlux-Session": "untrusted" }
  let c = private_chat_session(h, Some("shared"), false, "a")
  assert_true(c is Some(value) && value.length() == 64)
  assert_eq(c, private_chat_session(h, Some("changed"), true, "a"))
  assert_true(c != private_chat_session(h, None, false, "b"))
  assert_eq(private_chat_session({}, Some("turns"), false, "a"), None)
  assert_eq(private_chat_session({}, None, true, "a"), None)
  let other = private_chat_session({}, Some("turns"), true, "a")
  assert_true(other is Some(_) && other != c)
  assert_true(other != private_chat_session({}, Some("other"), true, "a"))
}

///|
test "a private extension preserves the legacy key and requires an explicit company alias for subject grants" {
  let g : PrivateChatGrant = {
    key_id: "key-a",
    subjects: None,
    tenant_ref: "tenant-a",
    organization_id: "org-a",
    entitlement: "model-a",
    model: "model-b",
    origin: "http://127.0.0.1:18914",
    capabilities: None,
  }
  let a : @access.ApiAuthorization = {
    key_id: "key-a",
    tenant_ref: "tenant-a",
    organization_id: "org-a",
    subject_ref: "subject-a",
    project_id: "project-a",
  }
  assert_eq(g.model_description(), {
    "id": "model-b",
    "object": "model",
    "owned_by": "lunanexa",
  })
  let vision = {
    ..g,
    capabilities: Some({
      image_input: true,
      tool_calls: None,
      prompt_cache: None,
      max_input_tokens: 524288,
      max_output_tokens: 16384,
    }),
  }
  assert_eq(vision.model_description(), {
    "id": "model-b",
    "object": "model",
    "owned_by": "lunanexa",
    "input_modalities": ["text", "image"],
    "output_modalities": ["text"],
    "max_input_tokens": 524288,
    "default_output_tokens": 16384,
    "max_output_tokens": 16384,
  })
  let tools : Json = [
    {
      "type": "function",
      "function": { "name": "fetch", "parameters": { "type": "object" } },
    },
  ]
  let choice : Json = { "type": "function", "function": { "name": "fetch" } }
  let messages : Json = [
    { "role": "user", "content": "query" },
    {
      "role": "assistant",
      "content": Json::null(),
      "tool_calls": [
        {
          "id": "call_1",
          "type": "function",
          "function": { "name": "fetch", "arguments": "{}" },
        },
      ],
    },
    { "role": "tool", "tool_call_id": "call_1", "content": "ok" },
  ]
  let request : Json = {
    "model": "model-b",
    "messages": messages,
    "tools": tools,
    "tool_choice": choice,
    "parallel_tool_calls": false,
    "stream": true,
    "max_tokens": 300,
  }
  guard decode_openai_chat(request.stringify()) is Some(chat) else {
    fail("tool request")
  }
  assert_false(g.supports_request(chat))
  assert_false(vision.supports_request(chat))
  let enabled = {
    ..vision,
    capabilities: Some({
      ..vision.capabilities.unwrap(),
      tool_calls: Some(true),
    }),
  }
  assert_true(enabled.supports_request(chat))
  assert_true(
    enabled.model_description() is { "supports_tool_calls": true, .. },
  )
  assert_eq(private_chat_payload(chat), request)
  let wide = {
    ..vision,
    capabilities: Some({
      ..vision.capabilities.unwrap(),
      max_output_tokens: 131072,
    }),
  }
  assert_true(
    wide.bounded(131072, Some(131072)).model_description()
    is { "default_output_tokens": 32768, "max_output_tokens": 131072, .. },
  )
  assert_true(
    wide.bounded(131072, Some(16384)).model_description()
    is { "default_output_tokens": 16384, "max_output_tokens": 16384, .. },
  )
  assert_true(
    wide.bounded(8192, None).model_description()
    is { "default_output_tokens": 8192, "max_output_tokens": 8192, .. },
  )
  let omitted = { ..chat, max_tokens: None, }
  assert_true(
    private_chat_payload(omitted, ceiling=131072) is { "max_tokens": 32768, .. },
  )
  assert_true(
    private_chat_payload(omitted, ceiling=8192) is { "max_tokens": 8192, .. },
  )
  assert_true(
    private_chat_payload({ ..chat, max_tokens: Some(131072), }, ceiling=131072)
    is { "max_tokens": 131072, .. },
  )
  let cached = {
    ..enabled,
    capabilities: Some({
      ..enabled.capabilities.unwrap(),
      prompt_cache: Some(true),
    }),
  }
  assert_true(
    cached.model_description() is { "supports_prompt_cache": true, .. },
  )
  assert_true(g.matches(a))
  let enabled = { ..g, subjects: Some([a.subject_ref]), }
  let other_key = { ..a, key_id: "key-b", }
  assert_true(enabled.matches(other_key))
  assert_eq(enabled.scope_model(a), g.entitlement)
  assert_eq(enabled.scope_model(other_key), g.model)
  assert_true(g.covers_scope(a, [g.entitlement], None))
  assert_false(g.covers_scope(other_key, [g.model], None))
  assert_false(enabled.covers_scope(other_key, [], None))
  assert_false(enabled.covers_scope(other_key, [g.entitlement], None))
  assert_true(enabled.covers_scope(other_key, [g.model], None))
  assert_true(
    enabled.covers_scope(
      other_key,
      [g.model, "shared-model"],
      Some({ "model-b": "company", "shared-model": "shared" }),
    ),
  )
  assert_false(
    enabled.covers_scope(other_key, [g.model], Some({ "model-b": "shared" })),
  )
  assert_false(enabled.matches({ ..other_key, subject_ref: "other", }))
  assert_false(enabled.matches({ ..other_key, organization_id: "other", }))
  assert_false(enabled.matches({ ..other_key, tenant_ref: "other", }))
  assert_false(enabled.allows_subject(a.tenant_ref, a.organization_id, ""))
  assert_false(g.matches({ ..a, key_id: "key-b", }))
  assert_false(g.matches({ ..a, tenant_ref: "tenant-b", }))
  assert_false(g.matches({ ..a, organization_id: "org-b", }))
}

///|
test "private chat preserves interleaved images, positions and output budget" {
  let messages : Json = [
    { "role": "system", "content": "Respond briefly" },
    {
      "role": "user",
      "content": [
        {
          "type": "image_url",
          "image_url": { "url": "data:image/png;base64,AAAA" },
        },
        { "type": "text", "text": "compare" },
        {
          "type": "image_url",
          "image_url": { "url": "data:image/webp;base64,BBBB" },
        },
      ],
    },
  ]
  let body : Json = {
    "model": "model-b",
    "messages": messages,
    "stream": true,
    "max_completion_tokens": 16384,
    "max_tokens": Json::null(),
    "extra": "discard",
  }
  guard decode_openai_chat(body.stringify()) is Some(chat) else {
    fail("invalid mixed prompt")
  }
  assert_eq(private_chat_payload(chat), {
    "model": "model-b",
    "messages": messages,
    "stream": true,
    "max_tokens": 16384,
  })
  let budgets = @settings.default_global_admin_settings().request_budgets
  assert_false(
    valid_openai_request_budget(chat, {
      ..budgets,
      openai_max_output_units: 16383,
    }),
  )
}

///|
test "both completion limit spellings agree or fail explicitly" {
  for
    (a, b, accepted) in [
      (Json(5), Json(5), true),
      (Json(5), Json::null(), true),
      (Json(5), Json(6), false),
      (Json::null(), Json("5"), false),
    ] {
    let body : Json = {
      "model": "model-b",
      "messages": [{ "role": "user", "content": "hi" }],
      "max_tokens": a,
      "max_completion_tokens": b,
    }
    match decode_openai_chat(body.stringify()) {
      Some(chat) => {
        assert_true(accepted)
        assert_eq(chat.max_tokens, Some(5))
      }
      None => assert_false(accepted)
    }
  }
}

///|
test "private chat cache is opt in and separate from legacy runtime flags" {
  let request : Json = {
    "model": "model-b",
    "messages": [{ "role": "user", "content": "question" }],
    "max_completion_tokens": 16384,
    "cache_prompt": true,
    "prompt_cache_key": "private-test",
    "stream": true,
    "runtime_prefix_cache": true,
  }
  guard decode_openai_chat(request.stringify()) is Some(chat) else {
    fail("cache request")
  }
  let bare : Json = {
    "model": "model-b",
    "messages": Json::array(chat.messages),
    "max_tokens": 16384,
    "stream": true,
  }
  assert_eq(private_chat_payload(chat), bare)
  assert_eq(private_chat_payload(chat, cache=true), {
    "model": "model-b",
    "messages": Json::array(chat.messages),
    "max_tokens": 16384,
    "stream": true,
    "cache_prompt": true,
    "prompt_cache_key": "private-test",
  })
  guard request is Object(fields) else { fail("object") }
  fields["prompt_cache_key"] = Json::null()
  fields["cache_prompt"] = Json::null()
  guard decode_openai_chat(request.stringify()) is Some(clean) else {
    fail("nulls")
  }
  assert_eq(private_chat_payload(clean, cache=true), bare)
  fields["cache_prompt"] = "yes"
  assert_true(decode_openai_chat(request.stringify()) is None)
}
