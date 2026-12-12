///|
fn wire_route(chat : Bool) -> LunaFluxRouteManifest {
  let base = route_fixture()
  let serving = if chat {
    {
      ..base.request.serving,
      invocation_protocol: OpenAiChatNoCacheV1,
      invocation_path: "/v1/chat/completions",
    }
  } else {
    base.request.serving
  }
  { ..base, served_model: "model-x", request: { ..base.request, serving, }, }
}

///|
fn wire_runtime(manifest : LunaFluxRouteManifest) -> OpenAiTextRuntime raise {
  let policy = verifier_test_policy(manifest.rollout_digest())
  let key = verifier_test_secret()
  let verifier = LunaFluxPromotionVerifier::new(policy, key[:])
  defer verifier.close()
  verifier.bind_route(
    manifest,
    verifier_test_receipts(manifest.request, policy, key),
    "secret",
  )
}

///|
/// Only the fixture uses loopback. Capture the actual HTTP bytes before any
/// decoder, including header order, whitespace, request line and body.
async fn wire_case(name : String, messages : Json) -> Unit {
  let chat = name != "responses"
  let route = wire_route(chat)
  let listener = @socket.TcpServer(@socket.Addr::parse("127.0.0.1:0"))
  defer listener.close()
  let path = route.request.serving.invocation_path
  let runtime = {
    ..wire_runtime(route),
    endpoint: "http://\{listener.addr}\{path}",
  }
  let base = promoted_request()
  let request = {
    ..base,
    payload: { "messages": messages },
    resource_ceiling: { ..base.resource_ceiling, max_output_units: 1, },
  }
  let expected = lunaflux_request_body(request, "model-x", chat~)
  let root = "tests/fixtures/lunaflux-wire"
  let captured = @fs.read_file("\{root}/\{name}.request").text()
  let response = @fs.read_file("\{root}/\{name}.response")
  @async.with_timeout(10000, () => {
    @async.with_task_group <| group => {
      group.spawn_bg(no_wait=true) <| () => {
        let (tcp, _) = listener.accept()
        defer tcp.close()
        let buf = @buffer.Buffer(capacity=1024)
        while tcp.read_some(max_len=4096) is Some(part) {
          buf.write_bytesview(part[:])
          guard buf.length() <= 8192 else {
            fail("wire fixture request too large")
          }
          let bytes = buf.to_bytes()
          let text = @utf8.decode(bytes)
          if !text.has_suffix(@utf8.decode(expected)) {
            continue
          }
          assert_true(text.has_prefix("POST \{path} HTTP/1.1\r\n"))
          assert_true(
            text.to_lower().contains("authorization: bearer secret\r\n"),
          )
          assert_true(
            text.to_lower().contains("content-length: \{expected.length()}\r\n"),
          )
          // Replay runs on a fresh ephemeral TCP port. Compare method, path,
          // headers and complete JSON body excluding only that local port.
          let current = text
            .split("\r\n")
            .to_array()
            .filter(s => !s.has_prefix("Host: "))
          let original = captured
            .split("\r\n")
            .to_array()
            .filter(s => !s.has_prefix("Host: "))
          assert_eq(current, original)
          tcp.write(response)
          return
        }
      }
      let chunks : Array[Json] = []
      let result = if chat {
        runtime.invoke_stream_at(request, route.node_id, chunk => {
          chunks.push(chunk)
        })
      } else {
        runtime.invoke_at(request, route.node_id)
      }
      if chat {
        assert_eq(chunks, [{ "text_delta": "\u{0}" }])
      }
      assert_eq(result.output_units, 1)
      assert_eq(result.input_units, if name == "history" { 3 } else { 2 })
      assert_eq(result.output, {
        "output_text": "\u{0}",
        "chunks": [{ "text_delta": "\u{0}" }],
        "finish_reason": "length",
        "cached_input_tokens": 0,
      })
    }
  })
}

///|
async test "LunaFlux wire single user Responses" {
  wire_case("responses", [{ "role": "user", "content": "\u{1}\u{2}" }])
}

///|
async test "LunaFlux wire single user Chat" {
  wire_case("chat", [{ "role": "user", "content": "\u{3}\u{4}" }])
}

///|
async test "LunaFlux wire three message Chat history" {
  wire_case("history", [
    { "role": "user", "content": "\u{1}" },
    { "role": "assistant", "content": "\u{2}" },
    { "role": "user", "content": "\u{3}" },
  ])
}
