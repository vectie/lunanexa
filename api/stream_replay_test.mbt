///|
async fn request_chat_stream(
  address : @socket.Addr,
  id : String,
  stream~ : Bool = true,
) -> (Int32, String) {
  let client = @http.post_stream("http://\{address}/v1/chat/completions", headers={
    "Authorization": "Bearer inference-token",
    "Content-Type": "application/json",
    "Idempotency-Key": id,
  })
  defer client.close()
  let body : Json = {
    "model": "text.default",
    "messages": [{ "role": "user", "content": id }],
    "stream": stream,
  }
  client.write(body)
  let response = client.end_request()
  (response.code, client.read_all().text())
}

///|
fn replay_fixture_deltas(body : String) -> Array[Json] raise {
  let deltas = []
  for line in body.split("\n") {
    if line.has_prefix("data: {") &&
      @json.parse(line[6:].to_owned())
      is { "choices": [{ "delta": delta, "finish_reason": Null, .. }], .. } {
      deltas.push(delta)
    }
  }
  deltas
}

///|
async test "Chat stream replays ordered deltas and typed outcomes without another upstream request" {
  let directory = @fs.tmpdir(prefix="lunanexa-stream-replay-")
  let state = "\{directory}/state.json"
  let upstream = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  let entrance = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  let restarted = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  let pending = @async.Queue(kind=Unbounded)
  let finish_pending = @async.Queue(kind=Unbounded)
  let large_delta = "x".repeat(350000)
  let mut calls = 0
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, allow_failure=true, () => {
      upstream.run_forever((_, body, connection) => {
        calls += 1
        let request = body.read_all().text()
        let wire = @json.parse(request)
        if wire is { "stream": true, .. } {
          assert_true(
            wire is { "stream_options": { "include_usage": true, .. }, .. },
          )
        } else {
          assert_false(wire is { "stream_options": _, .. })
        }
        if request.contains("stream-replay-ordinary") {
          connection.send_response(200, "OK", extra_headers={
            "Content-Type": "application/json",
          })
          connection.write_string(
            "{\"choices\":[{\"message\":{\"content\":\"ordinary\"},\"finish_reason\":\"length\"}],\"usage\":{\"prompt_tokens\":3,\"completion_tokens\":1}}",
          )
          connection.end_response()
          return
        }
        if request.contains("stream-replay-pending") {
          pending.put(())
          finish_pending.get()
        }
        connection.send_response(200, "OK", extra_headers={
          "Content-Type": "text/event-stream",
        })
        if request.contains("stream-replay-failed") {
          connection.write_string(
            "data: {\"choices\":[{\"delta\":{\"content\":\"partial\"}}]}\n\ndata: {\"error\":{\"code\":\"fixture-upstream-failure\"}}\n\n",
          )
        } else if request.contains("stream-replay-large") {
          for _ in 0..<5 {
            connection.write_string(
              "data: {\"choices\":[{\"delta\":{\"content\":\"\{large_delta}\"}}]}\n\n",
            )
          }
          connection.write_string(
            "data: {\"choices\":[{\"delta\":{},\"finish_reason\":\"stop\"}]}\n\ndata: [DONE]\n\n",
          )
        } else if request.contains("stream-replay-empty") {
          connection.write_string(
            "data: {\"choices\":[{\"delta\":{},\"finish_reason\":\"stop\"}],\"usage\":{\"prompt_tokens\":3,\"completion_tokens\":0}}\n\ndata: [DONE]\n\n",
          )
        } else {
          connection.write_string(
            "data: {\"choices\":[{\"delta\":{\"reasoning_content\":\"planning\"}}]}\n\ndata: {\"choices\":[{\"delta\":{\"content\":\"prefix\"}}]}\n\ndata: {\"choices\":[{\"delta\":{\"tool_calls\":[{\"index\":0,\"id\":\"call-1\",\"type\":\"function\",\"function\":{\"name\":\"lookup\",\"arguments\":\"\"}}]}}]}\n\ndata: {\"choices\":[{\"delta\":{\"tool_calls\":[{\"index\":0,\"function\":{\"arguments\":\"{\\\"query\\\":\\\"fixture\\\"}\"}}]}}]}\n\ndata: {\"choices\":[{\"delta\":{},\"finish_reason\":\"length\"}],\"usage\":null}\n\ndata: {\"choices\":[],\"usage\":{\"prompt_tokens\":3,\"completion_tokens\":4}}\n\ndata: [DONE]\n\n",
          )
        }
        connection.end_response()
      })
    })
    let durable = @store.FileStore::open(state)
    durable.fence_controller(1L)
    let runtime = @runtimes.OpenAiTextRuntime::native(
      "http://\{upstream.addr}/v1/chat/completions",
      "fixture-upstream-token",
      "fixture-runtime",
      "1".repeat(40),
      "sha256:" + "a".repeat(64),
      allow_http_loopback=true,
    ).with_text_chat_completions()
    let service = @api.ApiService::new(
      durable, runtime, "operator-token", "inference-token", "node-token", "0.1.0",
    )
    group.spawn_bg(no_wait=true, allow_failure=true, () => {
      service.serve_on(entrance)
    })

    let (status, initial) = request_chat_stream(
      entrance.addr,
      "stream-replay-ok",
    )
    assert_eq(status, 200, msg=initial)
    let (status, replay) = request_chat_stream(
      entrance.addr,
      "stream-replay-ok",
    )
    assert_eq(status, 200, msg=replay)
    assert_eq(replay_fixture_deltas(initial).length(), 4)
    assert_eq(replay_fixture_deltas(replay), replay_fixture_deltas(initial))
    for body in [initial, replay] {
      assert_true(body.contains("\"reasoning_content\":\"planning\""))
      assert_true(body.contains("\"content\":\"prefix\""))
      assert_true(body.contains("\"tool_calls\":["))
      assert_true(body.contains("\"name\":\"lookup\""))
      assert_true(body.contains("fixture\\\"}"))
      assert_true(body.contains("\"finish_reason\":\"length\""))
      assert_true(body.contains("\"prompt_tokens\":3"))
      assert_true(body.contains("\"completion_tokens\":4"))
      assert_true(body.contains("\"total_tokens\":7"))
      assert_eq(body.split("\"usage\":").to_array().length(), 2)
      assert_eq(body.split("data: [DONE]").to_array().length(), 2)
      assert_false(body.contains("execution_node_id"))
    }
    let (status, replay_nonstream) = request_chat_stream(
      entrance.addr,
      "stream-replay-ok",
      stream=false,
    )
    assert_eq(status, 200, msg=replay_nonstream)
    assert_true(
      @json.parse(replay_nonstream)
      is {
        "choices": [
          {
            "message": {
              "content": "prefix",
              "tool_calls": [
                {
                  "id": "call-1",
                  "function": {
                    "name": "lookup",
                    "arguments": "{\"query\":\"fixture\"}",
                    ..
                  },
                  ..
                },
              ],
              ..
            },
            "finish_reason": "length",
            ..
          },
        ],
        ..
      },
    )
    let canonical_request = {
      ..api_request(),
      workload_id: "canonical-replay",
      idempotency_key: "stream-replay-ok",
      tenant_ref: "default-tenant",
      credential_scope: "api-key:static-inference-authority",
    }
    let (response, canonical_body) = @http.post(
      "http://\{entrance.addr}/v1/workloads",
      canonical_request.to_json().stringify(),
      headers={
        "Authorization": "Bearer inference-token",
        "Content-Type": "application/json",
      },
    )
    assert_eq(response.code, 200, msg=canonical_body.text())
    let canonical : @contracts.WorkloadResponse = @json.from_json(
      @json.parse(canonical_body.text()),
    )
    assert_eq(
      canonical.output,
      Some({ "output_text": "prefix", "finish_reason": "length" }),
    )
    let (status, first_nonstream) = request_chat_stream(
      entrance.addr,
      "stream-replay-ordinary",
      stream=false,
    )
    assert_eq(status, 200, msg=first_nonstream)
    let (status, replay_stream) = request_chat_stream(
      entrance.addr,
      "stream-replay-ordinary",
    )
    assert_eq(status, 200, msg=replay_stream)
    assert_eq(replay_fixture_deltas(replay_stream), [{ "content": "ordinary" }])
    assert_true(replay_stream.contains("\"finish_reason\":\"length\""))
    let running = group.spawn(() => {
      request_chat_stream(entrance.addr, "stream-replay-pending")
    })
    @async.with_timeout(2000, () => pending.get())
    for stream in [true, false] {
      let (status, in_progress) = @async.with_timeout(2000, () => {
        request_chat_stream(entrance.addr, "stream-replay-pending", stream~)
      })
      assert_eq(status, 409, msg=in_progress)
      assert_true(
        @json.parse(in_progress)
        is {
          "error": { "code": "WorkloadAlreadyActive", "retryable": true, .. },
          ..
        },
      )
    }
    finish_pending.put(())
    let (status, pending_result) = running.wait()
    assert_eq(status, 200, msg=pending_result)
    let (status, failed) = request_chat_stream(
      entrance.addr,
      "stream-replay-failed",
    )
    assert_eq(status, 200, msg=failed)
    assert_true(failed.contains("\"content\":\"partial\""))
    let (status, failed_replay) = request_chat_stream(
      entrance.addr,
      "stream-replay-failed",
    )
    assert_eq(status, 200, msg=failed_replay)
    assert_false(failed_replay.contains("\"content\":"))
    assert_false(failed_replay.contains("\"usage\":"))
    for body in [failed, failed_replay] {
      assert_true(body.contains("\"code\":\"RuntimeUnavailable\""))
      assert_eq(body.split("data: [DONE]").to_array().length(), 2)
    }
    for _ in 0..<2 {
      let (status, empty) = request_chat_stream(
        entrance.addr,
        "stream-replay-empty",
      )
      assert_eq(status, 200, msg=empty)
      assert_true(empty.contains("\"completion_tokens\":0"))
      assert_true(empty.contains("\"finish_reason\":\"stop\""))
      assert_eq(empty.split("data: [DONE]").to_array().length(), 2)
      assert_false(empty.contains("\"content\":"))
    }
    assert_eq(calls, 5)
    for index in 0..<5 {
      let (status, large) = request_chat_stream(
        entrance.addr,
        "stream-replay-large-\{index}",
      )
      assert_eq(status, 200)
      assert_true(large.contains(large_delta))
      assert_true(large.contains("data: [DONE]"))
    }
    let (status, evicted) = request_chat_stream(
      entrance.addr,
      "stream-replay-ok",
    )
    assert_eq(status, 409, msg=evicted)
    assert_true(evicted.contains("IdempotentStreamOutputUnavailable"))
    let (status, retained) = request_chat_stream(
      entrance.addr,
      "stream-replay-large-4",
    )
    assert_eq(status, 200)
    assert_true(retained.contains(large_delta))
    let (status, ordinary_retained) = request_chat_stream(
      entrance.addr,
      "stream-replay-ordinary",
      stream=false,
    )
    assert_eq(status, 200)
    assert_true(ordinary_retained.contains("\"content\":\"ordinary\""))
    assert_eq(calls, 10)
    entrance.close()

    let service = @api.ApiService::new(
      @store.FileStore::open(state),
      runtime,
      "operator-token",
      "inference-token",
      "node-token",
      "0.1.0",
    )
    group.spawn_bg(no_wait=true, allow_failure=true, () => {
      service.serve_on(restarted)
    })
    let (status, receipt_only) = request_chat_stream(
      restarted.addr,
      "stream-replay-ok",
    )
    assert_eq(status, 409, msg=receipt_only)
    assert_true(receipt_only.contains("IdempotentStreamOutputUnavailable"))
    assert_false(receipt_only.contains("prefix"))
    let (status, failed) = request_chat_stream(
      restarted.addr,
      "stream-replay-failed",
    )
    assert_eq(status, 200, msg=failed)
    assert_true(failed.contains("\"code\":\"RuntimeUnavailable\""))
    assert_eq(calls, 10)
    restarted.close()
    upstream.close()
  })
  @fs.rmdir(directory, recursive=true)
}
