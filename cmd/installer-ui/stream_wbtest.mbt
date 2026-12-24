///|
priv struct StreamFixture {
  restore : () -> Unit
  log : @js.Value
  mut requests : Int32
}

///|
fn install_stream_fixture(mode : String) -> StreamFixture {
  let log = @web.obj({
    "textContent": @web.value(""),
    "scrollTop": @web.value(0),
    "scrollHeight": @web.value(0),
  })
  let fixture : StreamFixture = {
    restore: @fixture.save(["document", "fetch"]),
    log,
    requests: 0,
  }
  fn line(text : String) -> String {
    "data: " +
    @web.stringify(
      @web.obj({ "kind": @web.value("line"), "text": @web.value(text) }),
    ) +
    "\n\n"
  }
  fn terminal(ok : @js.Value, code : Int32) -> String {
    "data: " +
    @web.stringify(
      @web.obj({
        "kind": @web.value("complete"),
        "ok": ok,
        "exit_code": @web.value(code),
      }),
    ) +
    "\n\n"
  }
  let doc = @js.Object::new().to_value()
  if mode != "dom-failure" {
    doc.set_with_string("querySelector", () => log)
  }
  @fixture.set("document", doc)
  fn fetch(url : String, options : @js.Value) -> @js.Value {
    fixture.requests += 1
    guard url == "http://127.0.0.1:4198/v1/install:run" &&
      @web.field(options, "method") == "POST" else {
      return @fixture.reject("unexpected fixture request")
    }
    if mode == "post-transport" {
      return @fixture.reject("synthetic transport failure")
    }
    let status = if mode.has_prefix("http-") {
      @web.number(@web.value(mode[5:].to_owned())).to_int()
    } else {
      200
    }
    let chunks = [line("[stage] received safe output")]
    let success = terminal(@web.value(true), 0)
    let split = mode is ("split-unicode" | "dom-failure" | "cleanup-failure")
    match mode {
      "success" | "terminal-disconnect" => chunks.push(success)
      "failure" => chunks.push(terminal(@web.value(false), 7))
      "malformed" => chunks.push("data: {broken\n\n")
      "invalid-terminal" => chunks.push(terminal(@web.value(true), 7))
      "wrong-terminal-type" => chunks.push(terminal(@web.value("true"), 0))
      "truncated-terminal" => chunks.push("data: {\"kind\":\"complete\"")
      "line-limit" =>
        for index in 0..<501 {
          chunks.push(line("line-" + index.to_string()))
        }
      "byte-limit" =>
        for _ in 0..<260 {
          chunks.push(line("x".repeat(4096)))
        }
      "framing-limit" => chunks.push("x".repeat(1048577))
      "redacted" =>
        chunks.push(line("Bearer fixture-session-value-00000000000"))
      "crlf-boundary" =>
        chunks.append([
          "data: {\"kind\":\"line\",\"text\":\"split CRLF\"}\r",
          "\n\r",
          "\n" + success,
        ])
      _ => if split { chunks.append([line("safe unicode 🌙"), success]) }
    }
    let encoder = @web.create("TextEncoder", [])
    let data = if split {
      @web.call(encoder, "encode", [@web.value(chunks.join(""))])
    } else {
      @web.undef()
    }
    let mut index = 0
    fn read() -> @js.Value {
      let bytes = if split {
        guard index < data.get_with_string("length") else {
          return @fixture.reject(
            "must return at terminal before later transport failure",
          )
        }
        @web.call(data, "slice", [@web.value(index), @web.value(index + 1)])
      } else if index < chunks.length() {
        @web.call(encoder, "encode", [@web.value(chunks[index])])
      } else if mode is ("disconnect" | "terminal-disconnect") {
        return @fixture.reject("synthetic disconnect")
      } else {
        return @web.obj({ "done": @web.value(true) })
      }
      index += 1
      @web.obj({ "value": bytes, "done": @web.value(false) })
    }
    fn cancel() -> @js.Value {
      if mode == "cleanup-failure" {
        @fixture.reject("synthetic cleanup failure")
      } else {
        @fixture.resolve(@web.undef())
      }
    }
    let reader = @web.obj({
      "read": @web.value(read),
      "cancel": @web.value(cancel),
    })
    if mode != "cleanup-failure" {
      reader.set_with_string("releaseLock", () => ())
    }
    let body = if mode == "no-body" {
      @web.parse("null")
    } else {
      @web.obj({ "getReader": @web.value(() => reader) })
    }
    @web.obj({
      "ok": @web.value(status == 200),
      "status": @web.value(status),
      "body": body,
    })
  }
  @fixture.set("fetch", @web.value(fetch))
  fixture
}

///|
fn restore_stream_fixture(fixture : StreamFixture) -> Unit {
  (fixture.restore)()
}

///|
fn fixture_requests(fixture : StreamFixture) -> Int32 {
  fixture.requests
}

///|
fn fixture_log(fixture : StreamFixture) -> String {
  @web.field(fixture.log, "textContent")
}

///|
async fn stream_fixture_result(
  mode : String,
  endpoint~ : String = "http://127.0.0.1:4198",
) -> RunResult {
  let fixture = install_stream_fixture(mode)
  defer restore_stream_fixture(fixture)
  let value = stream_install_promise(
    endpoint, "fixture-session-value-00000000000", "{}",
  ).wait()
  let text : String = value.cast()
  let result : RunResult = @json.from_json(@json.parse(text))
  assert_eq(
    fixture_requests(fixture),
    if mode == "invalid-endpoint" {
      0
    } else {
      1
    },
  )
  if result.lines.length() > 0 && mode != "dom-failure" {
    assert_true(fixture_log(fixture).contains(result.lines[0]))
  }
  assert_false(
    fixture_log(fixture).contains("fixture-session-value-00000000000"),
  )
  result
}

///|
// This is the sole async test that owns fetch/document fixtures. Keep all stream
// cases in this sequential harness: MoonBit runs separate async tests together.
// Each stream_fixture_result scope restores both globals before the next case.
async test "in-memory streams distinguish preflight rejection from unknown and confirmed outcomes without retry" {
  for
    mode in [
      "disconnect", "malformed", "invalid-terminal", "wrong-terminal-type", "truncated-terminal",
      "line-limit", "byte-limit", "framing-limit", "missing-terminal", "redacted",
    ] {
    let result = stream_fixture_result(mode)
    assert_eq(result.outcome, "unknown")
    assert_true(result.lines.contains("[stage] received safe output"))
    assert_true(result.lines.length() <= 500)
    assert_false(
      result.lines.join("\n").contains("fixture-session-value-00000000000"),
    )
    if mode == "redacted" {
      assert_true(result.lines.contains("[redacted sensitive output]"))
    }
    let state = apply_outcome(
      @installer_ui.default_state(locale=English),
      result,
    )
    assert_eq(state.run_state, OutcomeUnknown)
    assert_true(
      state.terminal_lines.join("\n").contains("[stage] received safe output"),
    )
    assert_false(state.terminal_lines.join("\n").contains("[blocked]"))
    assert_false(state.preview_verified)
  }
  for mode in ["post-transport", "no-body", "http-429", "http-500", "http-502"] {
    assert_eq(stream_fixture_result(mode).outcome, "unknown")
  }
  for mode in ["http-400", "http-401", "http-403", "http-404", "http-413"] {
    let result = stream_fixture_result(mode)
    assert_eq(result.outcome, "rejected")
    let state = apply_outcome(
      @installer_ui.default_state(locale=English),
      result,
    )
    assert_eq(state.run_state, Failed)
    assert_true(state.terminal_lines.join("\n").contains("[blocked]"))
    assert_false(state.preview_verified)
  }
  assert_eq(
    stream_fixture_result(
      "invalid-endpoint",
      endpoint="https://example.invalid",
    ).outcome,
    "rejected",
  )
  for
    mode in [
      "success", "failure", "terminal-disconnect", "crlf-boundary", "split-unicode",
      "dom-failure", "cleanup-failure",
    ] {
    let result = stream_fixture_result(mode)
    assert_eq(result.outcome, "complete")
    assert_eq(result.ok, mode != "failure")
    assert_true(result.lines.contains("[stage] received safe output"))
    if mode == "split-unicode" ||
      mode == "dom-failure" ||
      mode == "cleanup-failure" {
      assert_true(result.lines.contains("safe unicode 🌙"))
    }
    let state = apply_outcome(
      @installer_ui.default_state(locale=English),
      result,
    )
    assert_eq(
      state.run_state,
      if mode == "failure" {
        Failed
      } else {
        Succeeded
      },
    )
    assert_true(
      state.terminal_lines.join("\n").contains("[stage] received safe output"),
    )
  }
}

///|
test "application dispatch suppresses invalid duplicate and unresolved requests" {
  let empty = @installer_ui.default_state(locale=English)
  let ready = @installer_ui.update(
    @installer_ui.update(empty, DeploymentTargetChanged("local-colima")),
    SessionTokenChanged("fixture-session-value-00000000000"),
  )
  let running = @installer_ui.update(ready, PreviewRequested)
  let verified = @installer_ui.update(running, RunFinished(true, 0))
  let confirmed = @installer_ui.update(
    verified,
    ConfirmationChanged("RECONCILE SIMULATION"),
  )
  let applying = @installer_ui.update(confirmed, ApplyRequested)
  let unknown = @installer_ui.update(applying, RunOutcomeUnknown)
  for state in [empty, running, applying, unknown] {
    for message in [@installer_ui.PreviewRequested, ApplyRequested] {
      let (next, _) = update(state, Installer(message), _ => @rabbita.none)
      assert_eq(next, state)
    }
  }
  let (next, _) = update(ready, Installer(ApplyRequested), _ => @rabbita.none)
  assert_eq(next, ready)
}
