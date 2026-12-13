///|
/// Only acknowledge a completed clipboard write. Never attach the copied
/// value to the DOM, a timeout or a shared application state field.
pub fn copy_text(value : String) -> @js.Promise[@js.Value] {
  @web.promise(() => {
    let active = @web.opt(@web.global("document"), "activeElement")
    let button = @web.attempt(() => {
      @web.call(active, "closest", [@web.value(".ln-copy")])
    })
    let clipboard = @web.opt(@web.global("navigator"), "clipboard")
    guard @web.exists(@web.opt(clipboard, "writeText")) else {
      fail("Clipboard unavailable")
    }
    @web.run(clipboard, "writeText", [@web.value(value)]) |> ignore
    if @web.truth(@web.opt(button, "isConnected")) {
      let classes = @web.get(button, "classList")
      @web.invoke(classes, "add", [@web.value("ln-copied")])
      @web.timer(1500, () => {
        @web.invoke(classes, "remove", [@web.value("ln-copied")])
      })
      |> ignore
    }
    @web.undef()
  })
}

///|
/// Validate a browser API origin. Public HTTP requires an exact deployment
/// opt-in matching both the page and API origin; it never permits cross-origin
/// plaintext credentials. This UI policy is not a replacement for gateway auth.
pub fn allows(
  endpoint : String,
  page_origin : String,
  public_http_origin : String,
) -> Bool {
  let url = @web.url(endpoint)
  guard @web.exists(url) &&
    @web.field(url, "username") == "" &&
    @web.field(url, "password") == "" &&
    @web.field(url, "search") == "" &&
    @web.field(url, "hash") == "" else {
    return false
  }
  let scheme = @web.field(url, "protocol")
  let path = @web.field(url, "pathname")
  let same = @web.field(url, "origin") == page_origin
  guard path == "/" ||
    (scheme == "https:" && same && path is ("/mana" | "/user")) else {
    return false
  }
  if scheme == "https:" {
    return true
  }
  guard scheme == "http:" else { return false }
  if @web.field(url, "hostname") is ("localhost" | "127.0.0.1" | "[::1]") {
    return true
  }
  same && public_http_origin.split(",").any(item => item == page_origin[:])
}

///|
fn page_origin() -> String {
  @web.location("origin")
}

///|
fn configured_http_origin() -> String {
  @web.meta("lunanexa-public-http-origin")
}

///|
/// A password manager can fill the input without firing input events.
/// Read the current value only on form submission. Never persist credentials.
pub fn submitted_field(id : String, fallback : String) -> String {
  let input = @web.attempt(() => {
    @web.call(@web.global("document"), "getElementById", [@web.value(id)])
  })
  @web.string_or(@web.opt(input, "value"), fallback~)
}

///|
/// Read deployment metadata, never query parameters or browser storage.
pub fn endpoint_allowed(endpoint : String) -> Bool {
  allows(endpoint, page_origin(), configured_http_origin())
}

///|
/// Read a small same-origin authentication reply, including its HTTP status.
/// The deadline includes body delivery and applies equally to failed replies.
pub fn gateway_request(
  site : String,
  path : String,
  body : String,
  timeout_ms : Int32,
) -> @js.Promise[@js.Value] {
  @web.promise(() => {
    let prefix = if @web.location("pathname").has_prefix(site + "/") {
      site
    } else {
      ""
    }
    let controller = @web.controller()
    let timer = @web.deadline(controller, timeout_ms)
    defer @web.clear(Some(timer))
    let headers = @web.obj({ "Accept": @web.value("application/json") })
    let options = @web.request_options(
      if body == "" {
        "GET"
      } else {
        "POST"
      },
      headers,
      controller~,
    )
    if body != "" {
      headers.set_with_string("Content-Type", "application/json")
      options.set_with_string("body", body)
    }
    try {
      let response = @web.fetch(prefix + path, options)
      let content = @web.read_text(response)
      guard content.length() <= 4096 else {
        fail("gateway reply exceeds its bound")
      }
      @web.value(
        @web.stringify(
          @web.obj({
            "status": @web.get(response, "status"),
            "body": @web.value(content),
          }),
        ),
      )
    } catch {
      error =>
        if @web.aborted(controller) {
          @web.value("{\"status\":0,\"body\":\"\"}")
        } else {
          raise error
        }
    }
  })
}
