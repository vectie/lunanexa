///|
test "Chat keeps the launch template in LunaFlux and strips local routing identity" {
  let base = promoted_request()
  let messages : Json = [
    { "role": "system", "content": "rules" },
    { "role": "user", "content": "first" },
    { "role": "assistant", "content": "answer" },
    {
      "role": "user",
      "content": [
        { "type": "text", "text": "你" },
        { "type": "input_text", "text": "好" },
      ],
    },
  ]
  let body = lunaflux_request_body(
    {
      ..base,
      payload: {
        "messages": messages,
        "temperature": 0,
        "top_p": 0.9,
        "seed": 42,
        "stop": ["end"],
      },
    },
    "model-x",
    chat=true,
  )
  assert_eq(@json.parse(@utf8.decode(body)), {
    "model": "model-x",
    "messages": [
      { "role": "system", "content": "rules" },
      { "role": "user", "content": "first" },
      { "role": "assistant", "content": "answer" },
      { "role": "user", "content": "你好" },
    ],
    "max_tokens": 2,
    "stream": true,
    "temperature": 0,
    "top_p": 0.9,
    "seed": 42,
    "stop": ["end"],
  })
  assert_eq(lunaflux_chat_messages("hello"), [
    { "role": "user", "content": "hello" },
  ])
}

///|
test "Chat refuses lossy message conversion, cache opt-ins and unsupported controls" {
  let base = promoted_request()
  let system : Json = { "role": "system", "content": "rules" }
  let user : Json = { "role": "user", "content": "hello" }
  let answer : Json = { "role": "assistant", "content": "answer" }
  let turns = [system]
  for _ in 0..<31 {
    turns.push(user)
    turns.push(answer)
  }
  turns.push(user)
  assert_eq(lunaflux_chat_messages(Json::array(turns)), Json::array(turns))
  turns.push(answer)
  turns.push(user)
  let bad : Array[Json] = [
    { "messages": [] },
    { "messages": [system] },
    { "messages": [user, answer] },
    { "messages": [user, user] },
    { "messages": [user, system, user] },
    { "messages": Json::array(turns) },
    { "messages": [{ "role": "user", "content": "" }] },
    { "messages": [{ "role": "user", "name": "other", "content": "hello" }] },
    {
      "messages": [
        {
          "role": "user",
          "content": [{ "type": "image_url", "image_url": "x" }],
        },
      ],
    },
    { "messages": [user], "runtime_prefix_cache": true },
    { "messages": [user], "tools": [{ "type": "function" }] },
    { "messages": [user], "tool_choice": "required" },
  ]
  for payload in bad {
    try
      lunaflux_request_body({ ..base, payload, }, "model-x", chat=true)
    catch {
      UnsupportedCapability => ()
      e => raise e
    } noraise {
      _ => fail("accepted unsupported chat input")
    }
  }
}

///|
test "Chat and Responses receipts cannot substitute for one another" {
  let chat = wire_route(true)
  let responses = wire_route(false)
  assert_true(
    lunaflux_invocation_approval_digest(
      chat.request.candidate,
      chat.request.serving,
    ) !=
    lunaflux_invocation_approval_digest(
      responses.request.candidate,
      responses.request.serving,
    ),
  )
  let key = verifier_test_secret()
  let policy = verifier_test_policy(chat.rollout_digest())
  let verifier = LunaFluxPromotionVerifier::new(policy, key[:])
  defer verifier.close()
  try
    verifier.bind_route(
      chat,
      verifier_test_receipts(responses.request, policy, key),
      "secret",
    )
  catch {
    InvalidNodeRouting(_) => ()
    e => raise e
  } noraise {
    _ => fail("replayed Responses authorization on a Chat listener")
  }
  let wrong = {
    ..chat,
    request: {
      ..chat.request,
      serving: { ..chat.request.serving, invocation_path: "/v1/responses", },
    },
  }
  try wire_runtime(wrong) catch {
    InvalidNodeRouting(_) => ()
    e => raise e
  } noraise {
    _ => fail("approved a mismatched invocation path")
  }
}

///|
test "Chat fails closed for unexpected model, role, cache, tools or truncated completion" {
  let begin = b"data: {\"id\":\"x\",\"model\":\"model-x\",\"object\":\"chat.completion.chunk\",\"choices\":[{\"index\":0,\"delta\":{\"role\":\"assistant\"},\"finish_reason\":null}]}"
  let state = LunaFluxStream::new("model-x", 1)
  assert_eq(state.consume(begin, chat=true), None)
  for
    line in [
      begin, b"data: {\"id\":\"x\",\"model\":\"model-y\",\"object\":\"chat.completion.chunk\",\"choices\":[{\"index\":0,\"delta\":{\"content\":\"x\"},\"finish_reason\":null}]}",
      b"data: {\"id\":\"y\",\"model\":\"model-x\",\"object\":\"chat.completion.chunk\",\"choices\":[{\"index\":0,\"delta\":{\"content\":\"x\"},\"finish_reason\":null}]}",
      b"data: {\"id\":\"x\",\"model\":\"model-x\",\"object\":\"chat.completion.chunk\",\"choices\":[{\"index\":0,\"delta\":{\"content\":\"x\",\"tool_calls\":[]},\"finish_reason\":null}]}",
      b"data: {\"id\":\"x\",\"model\":\"model-x\",\"object\":\"chat.completion.chunk\",\"choices\":[],\"usage\":{\"prompt_tokens\":2,\"cached_tokens\":1,\"completion_tokens\":1,\"total_tokens\":3}}",
      b"data: [DONE]",
    ] {
    try state.consume(line, chat=true) catch {
      InvalidUpstreamResponse(_) => ()
      e => raise e
    } noraise {
      _ => fail("invalid chat event accepted")
    }
  }
}

///|
test "Event replicas require four independent signed Chat listeners with one model" {
  let base = wire_route(true)
  let replicas = []
  for slot in 1..<=4 {
    let origin = "https://node-\{slot}.runtime.invalid:8443"
    let serving = { ..base.request.serving, listener_origin: origin, }
    let manifest = {
      ..base,
      node_id: "node-\{slot}",
      request: { ..base.request, serving, },
    }
    replicas.push(wire_runtime(manifest))
  }
  validate_lunaflux_event_pool(replicas)
  let first = replicas[0]
  let second = replicas[1]
  let third = replicas[2]
  for
    invalid in [
      [first, second, third],
      [first, second, third, first],
      [first, second, third, wire_runtime(base)],
      [
        first,
        second,
        third,
        wire_runtime({ ..base, node_id: "node-4", served_model: "other", }),
      ],
      [
        first,
        second,
        third,
        wire_runtime({ ..wire_route(false), node_id: "node-4", }),
      ],
      [first, second, third, replicas[3].with_thinking_disabled()],
      [first, second, third, replicas[3].with_prefix_cache_isolation()],
    ] {
    try validate_lunaflux_event_pool(invalid) catch {
      InvalidNodeRouting(_) => ()
      e => raise e
    } noraise {
      _ => fail("invalid LunaFlux pool accepted")
    }
  }
}
