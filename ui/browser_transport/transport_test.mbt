///|
test "HTTP opt-in is exact and same-origin only" {
  let origin = "http://platform.example:5003"
  assert_false(@browser_transport.allows(origin, origin, ""))
  assert_true(@browser_transport.allows(origin, origin, origin))
  assert_true(@browser_transport.allows(origin + "/", origin, origin))
  assert_true(
    @browser_transport.allows(
      origin,
      origin,
      "http://internal.example:4174," + origin,
    ),
  )
  assert_false(
    @browser_transport.allows(
      "http://internal.example:4174",
      origin,
      "http://internal.example:4174," + origin,
    ),
  )
  for
    endpoint in [
      "http://other.example:5003",
      "http://platform.example:5005",
      "http://platform.example:5003@evil.example",
      "http://user:password@platform.example:5003",
      origin + "/api",
      origin + "?allow_http=true",
      origin + "#token",
      "javascript:alert(1)",
      "not a URL",
    ] {
    assert_false(@browser_transport.allows(endpoint, origin, origin))
  }
  assert_false(
    @browser_transport.allows(origin, "http://other.example", origin),
  )
  assert_false(@browser_transport.allows(origin, origin, origin + "/"))
  assert_false(@browser_transport.allows(origin, origin, "true"))
}

///|
test "HTTPS and loopback remain supported without opt-in" {
  for
    endpoint in [
      "https://platform.example", "http://localhost:8080", "http://127.0.0.1:8080",
      "http://[::1]:8080",
    ] {
    assert_true(@browser_transport.allows(endpoint, "", ""))
  }
  assert_false(
    @browser_transport.allows("https://user:secret@platform.example", "", ""),
  )
  assert_true(
    @browser_transport.allows(
      "https://platform.example/mana", "https://platform.example", "",
    ),
  )
  assert_true(
    @browser_transport.allows(
      "https://platform.example/user", "https://platform.example", "",
    ),
  )
  assert_false(
    @browser_transport.allows(
      "https://other.example/mana", "https://platform.example", "",
    ),
  )
  assert_false(
    @browser_transport.allows(
      "https://platform.example/private", "https://platform.example", "",
    ),
  )
  assert_false(@browser_transport.endpoint_allowed("http://platform.example"))
}

///|
fn with_http_metadata(check : () -> Bool) -> Bool {
  @fixture.meta(
    "http://platform.example:5003", "lunanexa-public-http-origin", "http://platform.example:5003",
    check,
  )
}

///|
test "deployment metadata enables only the page API origin" {
  assert_true(
    with_http_metadata(() => {
      @browser_transport.endpoint_allowed("http://platform.example:5003") &&
      !@browser_transport.endpoint_allowed("http://platform.example:5005") &&
      !@browser_transport.endpoint_allowed("http://other.example:5003")
    }),
  )
  assert_false(
    @browser_transport.endpoint_allowed("http://platform.example:5003"),
  )
}

///|
fn install_gateway_fixture() -> () -> Unit {
  let restore = @fixture.save(["location", "fetch"])
  @fixture.set("location", @web.obj({ "pathname": @web.value("/mana/") }))
  fn fetch(url : String, options : @js.Value) -> @js.Value {
    guard @web.field(options, "credentials") == "same-origin" &&
      @web.field(options, "redirect") == "error" else {
      return @fixture.reject("invalid gateway policy")
    }
    let signal = @web.get(options, "signal")
    match (url, @web.field(options, "method")) {
      ("/mana/auth/session", "GET") => @fixture.wait_abort(signal)
      ("/mana/auth/password", "POST") =>
        @web.obj({
          "status": @web.value(200),
          "text": @web.value(() => @fixture.wait_abort(signal)),
        })
      ("/mana/auth/rejected", _) => @fixture.reply(403, "denied")
      _ => @fixture.reject("unexpected gateway request")
    }
  }
  @fixture.set("fetch", @web.value(fetch))
  restore
}

///|
async test "gateway deadline covers headers and bodies while preserving a real denial" {
  let restore = install_gateway_fixture()
  defer restore()
  for (path, payload) in [("/auth/session", ""), ("/auth/password", "{}")] {
    let timed_out : String = @browser_transport.gateway_request(
        "/mana", path, payload, 20,
      )
      .wait()
      .cast()
    assert_eq(timed_out, "{\"status\":0,\"body\":\"\"}")
  }
  let denied : String = @browser_transport.gateway_request(
      "/mana", "/auth/rejected", "", 1000,
    )
    .wait()
    .cast()
  assert_eq(denied, "{\"status\":403,\"body\":\"denied\"}")
}
