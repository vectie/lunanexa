///|
async test "text Chat transport preserves conversation budget usage JSON and SSE" {
  let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, allow_failure=true, () => {
      server.run_forever((request, body, connection) => {
        assert_eq(request.path, "/v1/chat/completions")
        assert_eq(
          request.headers.get("authorization"),
          Some("Bearer test-backend"),
        )
        let text = body.read_all().text()
        assert_eq(request.headers.get("transfer-encoding"), None)
        assert_eq(
          request.headers.get("content-length"),
          Some(@utf8.encode(text).length().to_string()),
        )
        let value = @json.parse(text)
        guard value is Object(fields) else { fail("request object") }
        assert_eq(fields.get("max_tokens"), Some(Json::number(20)))
        assert_false(fields.contains("metadata"))
        assert_false(fields.contains("input"))
        assert_eq(
          fields.get("messages"),
          Some([
            { "role": "system", "content": "Be precise 精确" },
            { "role": "user", "content": "17 times 19" },
          ]),
        )
        let streaming = fields.get("stream") is Some(True)
        assert_eq(
          fields.get("stream_options"),
          if streaming {
            Some({ "include_usage": true })
          } else {
            None
          },
        )
        connection.send_response(200, "OK", extra_headers={
          "Content-Type": if streaming {
            "text/event-stream"
          } else {
            "application/json"
          },
        })
        connection.write_string(
          if streaming {
            "data: {\"choices\":[{\"delta\":{\"reasoning_content\":\"Compute product.\"}}]}\n\ndata: {\"choices\":[{\"delta\":{\"content\":\"323\"}}]}\n\ndata: {\"choices\":[{\"delta\":{},\"finish_reason\":\"length\"}],\"usage\":null}\n\ndata: {\"choices\":[],\"usage\":{\"prompt_tokens\":9,\"completion_tokens\":2,\"total_tokens\":11}}\n\ndata: [DONE]\n\n"
          } else {
            "{\"choices\":[{\"message\":{\"content\":\"323\"},\"finish_reason\":\"stop\"}],\"usage\":{\"prompt_tokens\":9,\"completion_tokens\":2}}"
          },
        )
        connection.end_response()
      })
    })
    let runtime = @runtimes.OpenAiTextRuntime::native(
        "http://\{server.addr}/v1/chat/completions",
        "test-backend",
        "native-v1",
        "1".repeat(40),
        "sha256:" + "a".repeat(64),
        allow_http_loopback=true,
      )
      .with_text_chat_completions()
      .with_served_model_name("glm-5.3")
    let request = {
      ..remote_request(),
      payload: {
        "messages": [
          { "role": "system", "content": "Be precise 精确" },
          {
            "role": "user",
            "content": [{ "type": "text", "text": "17 times 19" }],
          },
        ],
      },
    }
    let result = runtime.invoke(request)
    assert_eq(result.output, { "output_text": "323", "finish_reason": "stop" })
    assert_eq((result.input_units, result.output_units), (9, 2))
    let chunks = []
    let result = runtime.invoke_stream(request, chunk => chunks.push(chunk))
    assert_eq(result.output, { "output_text": "323", "finish_reason": "length" })
    assert_eq(chunks, [
      { "reasoning_delta": "Compute product." },
      { "text_delta": "323" },
    ])
    assert_eq((result.input_units, result.output_units), (9, 2))
    let unsupported : Array[Json] = [
      { "messages": [{ "role": "unknown_role", "content": "x" }] },
      {
        "messages": [
          {
            "role": "user",
            "content": [
              { "type": "image_url", "image_url": { "url": "https://x" } },
            ],
          },
        ],
      },
    ]
    for payload in unsupported {
      try runtime.invoke({ ..request, payload, }) catch {
        @runtimes.RemoteRuntimeError::UnsupportedCapability => ()
        e => fail("unexpected error \{Repr(e)}")
      } noraise {
        _ => fail("unsupported input silently accepted")
      }
    }
    server.close()
  })
}

///|
async test "text Chat transport forwards OpenAI tools and tool call responses" {
  let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, allow_failure=true, () => {
      server.run_forever((_request, body, connection) => {
        let value = @json.parse(body.read_all().text())
        guard value is Object(fields) else { fail("request object") }
        assert_true(fields.contains("tools"))
        assert_eq(fields.get("tool_choice"), Some(Json::string("auto")))
        assert_eq(fields.get("parallel_tool_calls"), Some(false))
        assert_eq(
          fields.get("messages"),
          Some([
            { "role": "developer", "content": "Use the supplied tools." },
            { "role": "user", "content": "check" },
            {
              "role": "assistant",
              "content": null,
              "tool_calls": [
                {
                  "id": "call_0",
                  "type": "function",
                  "function": { "name": "ping", "arguments": "{}" },
                },
              ],
            },
            { "role": "tool", "tool_call_id": "call_0", "content": "pong ✓" },
          ]),
        )
        let streaming = fields.get("stream") is Some(True)
        connection.send_response(200, "OK", extra_headers={
          "Content-Type": if streaming {
            "text/event-stream"
          } else {
            "application/json"
          },
        })
        if streaming {
          let events : Array[Json] = [
            {
              "choices": [
                {
                  "delta": {
                    "tool_calls": [
                      {
                        "index": 0,
                        "id": "call_1",
                        "type": "function",
                        "function": { "name": "finish", "arguments": "" },
                      },
                    ],
                  },
                },
              ],
            },
            {
              "choices": [
                {
                  "delta": {
                    "tool_calls": [
                      { "index": 0, "function": { "arguments": "{\"ok\":" } },
                    ],
                  },
                },
              ],
            },
            {
              "choices": [
                {
                  "delta": {
                    "tool_calls": [
                      { "index": 0, "function": { "arguments": "true}" } },
                    ],
                  },
                },
              ],
            },
            {
              "choices": [{ "delta": {}, "finish_reason": "tool_calls" }],
              "usage": { "prompt_tokens": 12, "completion_tokens": 6 },
            },
          ]
          for event in events {
            connection.write_string("data: \{event.stringify()}\n\n")
          }
          connection.write_string("data: [DONE]\n\n")
        } else {
          connection.write_string(
            "{\"choices\":[{\"message\":{\"role\":\"assistant\",\"content\":null,\"tool_calls\":[{\"id\":\"call_1\",\"type\":\"function\",\"function\":{\"name\":\"finish\",\"arguments\":\"{\\\"ok\\\":true}\"}}]},\"finish_reason\":\"tool_calls\"}],\"usage\":{\"prompt_tokens\":12,\"completion_tokens\":6}}",
          )
        }
        connection.end_response()
      })
    })
    let runtime = @runtimes.OpenAiTextRuntime::native(
        "http://\{server.addr}/v1/chat/completions",
        "test-backend",
        "native-v1",
        "1".repeat(40),
        "sha256:" + "a".repeat(64),
        allow_http_loopback=true,
      )
      .with_text_chat_completions()
      .with_served_model_name("glm-5.3")
    let request = {
      ..remote_request(),
      payload: {
        "messages": [
          {
            "role": "developer",
            "content": [{ "type": "text", "text": "Use the supplied tools." }],
          },
          { "role": "user", "content": "check" },
          {
            "role": "assistant",
            "content": null,
            "tool_calls": [
              {
                "id": "call_0",
                "type": "function",
                "function": { "name": "ping", "arguments": "{}" },
              },
            ],
          },
          {
            "role": "tool",
            "tool_call_id": "call_0",
            "content": [{ "type": "text", "text": "pong ✓" }],
          },
        ],
        "tools": [
          {
            "type": "function",
            "function": { "name": "finish", "parameters": { "type": "object" } },
          },
        ],
        "tool_choice": "auto",
        "parallel_tool_calls": false,
      },
    }
    let result = runtime.invoke(request)
    assert_eq(result.output, {
      "output_text": "",
      "finish_reason": "tool_calls",
      "output": [
        {
          "type": "function_call",
          "call_id": "call_1",
          "name": "finish",
          "arguments": "{\"ok\":true}",
        },
      ],
    })
    let chunks = []
    let streamed = runtime.invoke_stream(request, chunk => chunks.push(chunk))
    assert_eq(streamed.output, {
      "output_text": "",
      "finish_reason": "tool_calls",
    })
    assert_eq(chunks, [
      {
        "tool_call_delta": {
          "index": 0,
          "id": "call_1",
          "type": "function",
          "function": { "name": "finish", "arguments": "" },
        },
      },
      {
        "tool_call_delta": {
          "index": 0,
          "function": { "arguments": "{\"ok\":" },
        },
      },
      {
        "tool_call_delta": { "index": 0, "function": { "arguments": "true}" } },
      },
    ])
    server.close()
  })
}

///|
async test "text Chat transport rejects truncated stream" {
  let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, allow_failure=true, () => {
      server.run_forever((_request, body, connection) => {
        ignore(body.read_all())
        connection.send_response(200, "OK", extra_headers={
          "Content-Type": "text/event-stream",
        })
        connection.write_string(
          "data: {\"choices\":[{\"delta\":{\"content\":\"partial\"}}]}\n\n",
        )
        connection.end_response()
      })
    })
    let runtime = @runtimes.OpenAiTextRuntime::native(
      "http://\{server.addr}/v1/chat/completions",
      "",
      "native-v1",
      "1".repeat(40),
      "sha256:" + "a".repeat(64),
      allow_http_loopback=true,
    ).with_text_chat_completions()
    try runtime.invoke_stream(remote_request(), _ => ()) catch {
      @runtimes.RemoteRuntimeError::InvalidUpstreamResponse(_) => ()
      e => fail("unexpected error \{Repr(e)}")
    } noraise {
      _ => fail("missing DONE accepted")
    }
    server.close()
  })
}
