///|
fn mock_browser_probe(faulty : String) -> (Bool) -> String {
  let restore = @fixture.save(["fetch", "location"])
  let calls : Array[String] = []
  let origin = "https://portal.example.invalid"
  @fixture.set("location", @web.obj({ "origin": @web.value(origin) }))
  fn response(text : String) -> @js.Value {
    @web.call(@web.global("Response"), "json", [@web.parse(text)])
  }
  fn fetch(url : @js.Value, options : @js.Value) -> @js.Value {
    guard @web.field(url, "origin") == origin &&
      @web.field(options, "credentials") == "omit" &&
      @web.field(options, "redirect") == "error" &&
      @web.exists(@web.get(options, "signal")) else {
      return @fixture.reject("probe isolation")
    }
    let path = @web.field(url, "pathname")
    if path == "/user/v1/models" {
      calls.push("list")
      return response("{\"data\":[{\"id\":\"chosen\"},{\"id\":\"other\"}]}")
    }
    guard path == "/user/v1/chat/completions" else {
      return @fixture.reject("unexpected path")
    }
    let body = @fixture.body(options)
    let stream = @web.flag(body, "stream")
    calls.push(
      @web.field(body, "model") + (if stream { "/stream" } else { "/chat" }),
    )
    guard @web.flag(body, "lunanexa_probe") else {
      return @fixture.reject("missing probe flag")
    }
    if !stream {
      return response(
        "{\"model\":\"chosen\",\"choices\":[{\"message\":{\"content\":\"4\"}}]}",
      )
    }
    let choice = @web.obj({
      "delta": @web.obj({ "content": @web.value("4") }),
      "finish_reason": @web.value("stop"),
    })
    let chunk = @web.obj({
      "model": @web.value(if faulty == "wrong" { "other" } else { "chosen" }),
      "choices": @web.as_array([choice]),
    })
    let text = "data: " +
      @web.stringify(chunk) +
      "\n\n" +
      (if faulty == "short" { "" } else { "data: [DONE]\n\n" })
    @web.create("Response", [
      @web.value(text),
      @web.obj({
        "headers": @web.obj({ "Content-Type": @web.value("text/event-stream") }),
      }),
    ])
  }
  @fixture.set("fetch", @web.value(fetch))
  fn read(finished : Bool) -> String {
    if finished {
      restore()
    }
    calls.join(",")
  }
  read
}

///|
async test "versionless controllers only test the chosen model, with no session cookies" {
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  for mode in ["list", "inference", "wrong", "short"] {
    let track = mock_browser_probe(mode)
    defer ignore(track(true))
    let value = browser_api_test_promise(
      "fixture",
      "chosen",
      true,
      mode == "list",
    ).wait()
    let body : String = value.cast()
    let result : TrialApiTestResult = @json.from_json(@json.parse(body))
    assert_eq(result.ok, mode == "list" || mode == "inference")
    let prefix = if mode == "list" { "list," } else { "" }
    assert_eq(track(false), prefix + "chosen/chat,chosen/stream")
  }
}

///|
test "listing a stopped model never reports success or recommends replacing the key" {
  let receipt : Json = {
    "ok": false,
    "discovery": true,
    "passed": ["models"],
    "model": "selected",
    "stage": "completion",
    "status": 503,
  }
  guard company_probe_summary(receipt, "selected", ChineseSimplified, "A")
    is Err(msg) else {
    fail("expected unavailable service")
  }
  assert_true(msg.contains("列表 ✓"))
  assert_true(msg.contains("普通推理"))
  assert_true(msg.contains("服务暂不可用"))
  assert_true(msg.contains("HTTP 503"))
  assert_false(msg.contains("密钥"))
  assert_true(
    company_probe_error(401, ChineseSimplified).contains("有效密钥"),
  )
  assert_true(
    company_probe_error(403, ChineseSimplified).contains("模型权限"),
  )
  assert_true(company_probe_error(503, English).contains("Refresh status"))
}

///|
test "probe receipts keep partial progress and bind the selected model" {
  let partial : Json = {
    "ok": false,
    "discovery": true,
    "passed": ["models", "completion"],
    "model": "selected",
    "stage": "stream",
    "status": 200,
  }
  guard company_probe_summary(partial, "selected", English, "A") is Err(msg) else {
    fail("broken stream")
  }
  assert_true(msg.contains("Chat ✓"))
  assert_true(msg.contains("Stream"))
  let inference_only : Json = {
    "stream_revision": "A",
    "completion_revision": "A",
    "ok": true,
    "discovery": false,
    "passed": ["completion", "stream"],
    "model": "selected",
    "stage": "complete",
    "status": 200,
  }
  assert_true(
    company_probe_summary(inference_only, "selected", English, "A") is Ok(_),
  )
  assert_true(
    company_probe_summary(inference_only, "another", English, "A") is Err(_),
  )
  // Even if the page returns to A after B, neither observation alone is proof.
  guard inference_only is Object(fields) else { fail("object") }
  fields["stream_revision"] = "B"
  assert_true(
    company_probe_summary(inference_only, "selected", English, "A") is Err(_),
  )
  assert_true(
    company_probe_summary(inference_only, "selected", English, "B") is Err(_),
  )
  fields.remove("stream_revision")
  assert_true(
    company_probe_summary(inference_only, "selected", English, "A") is Err(_),
  )
}

///|
test "retry validates only the stream receipt and never certifies a full check" {
  let result : Json = {
    "stream_revision": "A",
    "ok": true,
    "discovery": false,
    "passed": ["stream"],
    "model": "selected",
    "stream_only": true,
    "stage": "complete",
    "status": 200,
  }
  assert_true(company_probe_summary(result, "selected", English, "A") is Err(_))
  guard company_probe_summary(
      result,
      "selected",
      English,
      "A",
      stream_only=true,
    )
    is Ok(message) else {
    fail("stream retry")
  }
  assert_true(message.contains("Stream ✓"))
  assert_false(message.contains("Chat"))
  assert_false(message.contains("Listing"))
}
