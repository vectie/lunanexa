///|
test "hosted text accepts HTTPS configuration without claiming a GPU artifact" {
  let runtime = OpenAiTextRuntime::hosted_chat(
    "https://api.vendor.invalid/v1", "publisher/model-2", "fixture-auth", "v1",
  )
  assert_eq(runtime.endpoint, "https://api.vendor.invalid/v1/chat/completions")
  assert_eq(runtime.artifact_digest(), "")
  assert_eq(runtime.image_digest(), "")
  for
    base in [
      "http://api.vendor.invalid/v1", "https://user@api.vendor.invalid/v1", "https://api.vendor.invalid/v1?a=b",
      "https://api.vendor.invalid\\v1",
    ] {
    let rejected = Some(
      OpenAiTextRuntime::hosted_chat(base, "model", "fixture-auth", "v1"),
    ) catch {
      _ => None
    }
    assert_true(rejected is None)
  }
}

///|
fn hosted_text_test_request() -> @contracts.WorkloadEnvelope {
  {
    version: @contracts.contract_version,
    workload_id: "fixture-work",
    idempotency_key: "fixture-attempt",
    tenant_ref: "fixture-tenant",
    credential_scope: "fixture-key",
    capability: TextGenerate,
    model_selector: "hosted-fixture",
    payload: { "prompt": "hello" },
    data_policy: {
      classification: Confidential,
      retention: Ephemeral,
      allow_cache: false,
      allow_training_reuse: false,
    },
    deadline_unix_ms: 10000L,
    priority: Interactive,
    latency_class: Realtime,
    resource_ceiling: {
      max_input_units: 20,
      max_output_units: 10,
      max_runtime_ms: 1000L,
      max_accelerator_memory_mib: 1,
    },
    stream: false,
    output_format: "text",
    trace_token: "fixture-trace",
  }
}

///|
async test "hosted JSON and SSE forward an opaque request ID and bound response bytes" {
  let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  let request = hosted_text_test_request()
  let runtime = OpenAiTextRuntime::hosted_chat(
    "https://api.vendor.invalid/v1", "publisher/model-2", "fixture-auth", "v1",
  ).with_response_budgets(65536, 131072)
  let runtime = {
    ..runtime,
    endpoint: "http://\{server.addr}/v1/chat/completions",
  }
  let request_id = runtime.hosted_request_id(request)
  assert_true(
    request_id !=
    runtime.hosted_request_id({ ..request, tenant_ref: "other-tenant", }),
  )
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, () => {
      server.run_forever() <| ((head, body, connection) => {
        assert_eq(head.path, "/v1/chat/completions")
        assert_eq(
          head.headers.get("authorization"),
          Some("Bearer fixture-auth"),
        )
        assert_eq(head.headers.get("x-lunanexa-target-node"), None)
        assert_true(head.headers.get("idempotency-key").unwrap().length() == 64)
        let data = @json.parse(body.read_all().text())
        assert_false(data is { "stream_options": _, .. })
        assert_true(
          data is { "model": "publisher/model-2", "max_tokens": 10, .. },
        )
        if data is { "messages": [{ "content": "reject", .. }], .. } {
          connection.send_response(502, "Bad Gateway", extra_headers={})
          connection.write_string("provider diagnostic must stay private")
        } else if data is { "messages": [{ "content": "oversize", .. }], .. } {
          connection.send_response(200, "OK", extra_headers={})
          connection.write_string("x".repeat(131073))
        } else if data is { "stream": true, .. } {
          assert_eq(head.headers.get("idempotency-key"), Some(request_id))
          connection.send_response(200, "OK", extra_headers={
            "Content-Type": "text/event-stream",
          })
          connection.write_string(
            "data: {\"choices\":[{\"delta\":{\"content\":\"你\"}}]}\r\n\r\n",
          )
          connection.write_string("data: [DONE]\n\n")
        } else {
          assert_eq(head.headers.get("idempotency-key"), Some(request_id))
          connection.send_response(200, "OK", extra_headers={
            "Content-Type": "application/json",
          })
          connection.write_string(
            "{\"choices\":[{\"message\":{\"content\":\"你好\"},\"finish_reason\":\"stop\"}]}",
          )
        }
        connection.end_response()
      })
    })
    let answer = runtime.invoke(request)
    assert_true(answer.output is { "output_text": "你好", .. })
    let chunks = []
    ignore(runtime.invoke_stream(request, chunk => chunks.push(chunk)))
    assert_true(chunks[0] is { "text_delta": "你", .. })
    let denied = Ok(
      runtime.invoke({ ..request, payload: { "prompt": "reject" }, }),
    ) catch {
      error => Err(error)
    }
    assert_true(
      denied is Err(UpstreamRejected(status=502, body="hosted chat rejected")),
    )
    let oversized_request = { ..request, payload: { "prompt": "oversize" }, }
    let oversized = Ok(runtime.invoke(oversized_request)) catch {
      error => Err(error)
    }
    assert_true(oversized is Err(InvalidUpstreamResponse(_)))
    let oversized_line = Ok(runtime.invoke_stream(oversized_request, _ => ())) catch {
      error => Err(error)
    }
    assert_true(oversized_line is Err(InvalidUpstreamResponse(_)))
  })
}
