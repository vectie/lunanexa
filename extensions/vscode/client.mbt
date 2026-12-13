///|
const MAX_RESPONSE = 1048576

///|
const MAX_DISPLAY = 32768

///|
const HISTORY_KEY = "lunanexa.requestHistory.v1"

///|
fn matches(text : String, pattern : String) -> Bool {
  call(create("RegExp", [v(pattern)]), "test", [v(text)]).cast()
}

///|
fn secure_url(raw : @js.Value, label : String) -> @js.Value raise {
  let url = checked(() => create("URL", [raw])) catch {
    _ => raise ClientError(label + " is not a valid absolute URL.")
  }
  for key in ["username", "password", "search", "hash"] {
    guard s(url, key) == "" else {
      raise ClientError(
        label +
        " must not contain credentials, query parameters, or a fragment.",
      )
    }
  }
  let loopback = s(url, "hostname") is ("localhost" | "127.0.0.1" | "[::1]")
  guard s(url, "protocol") == "https:" ||
    (loopback && s(url, "protocol") == "http:") else {
    raise ClientError(
      label +
      " must use HTTPS (HTTP is permitted only for loopback development).",
    )
  }
  url
}

///|
fn token_binding(raw : @js.Value) -> @js.Value raise {
  let origin = s(secure_url(raw, "API base URL"), "origin")
  let hash = call(@js.require("node:crypto"), "createHash", [v("sha256")])
  invoke(hash, "update", [v(origin), v("utf8")])
  let digest = str(call(hash, "digest", [v("hex")]))
  obj({
    "origin": v(origin),
    "secretKey": v("lunanexa.inferenceBearerToken.v2." + digest),
  })
}

///|
fn override_exists(inspected : @js.Value) -> Bool {
  for
    key in [
      "workspaceValue", "workspaceFolderValue", "workspaceLanguageValue", "workspaceFolderLanguageValue",
    ] {
    if !g(inspected, key).is_undefined() {
      return true
    }
  }
  false
}

///|
fn clip(text : String, maximum : Int32) -> String {
  if text.length() <= maximum {
    return text
  }
  let end = if maximum > 0 &&
    text[maximum - 1] >= 0xd800 &&
    text[maximum - 1] <= 0xdbff {
    maximum - 1
  } else {
    maximum
  }
  text[:end].to_owned()
}

///|
fn public_text(
  val : @js.Value,
  maximum : Int32,
  default~ : String = "",
) -> String {
  clip(str(val, default~), maximum)
  .replace_all(old="\r", new=" ")
  .replace_all(old="\n", new=" ")
  .replace_all(old="\u2028", new=" ")
  .replace_all(old="\u2029", new=" ")
}

///|
fn output_text(output : @js.Value, generic~ : Bool = false) -> String {
  for key in ["text", "output_text"] {
    if g(output, key).is_string() {
      return s(output, key)
    }
  }
  if output.is_string() {
    return str(output)
  }
  if generic && exists(output) {
    let encoded = checked(() => {
      call(global("JSON"), "stringify", [output, nil(), v(2)])
    }) catch {
      _ => return ""
    }
    return str(encoded)
  }
  ""
}

///|
fn normalized(response : @js.Value, max : Int32) -> @js.Value {
  let text = output_text(g(response, "output"), generic=true)
  obj({ "text": v(clip(text, max)), "truncated": v(text.length() > max) })
}

///|
fn operation_endpoint(
  base : @js.Value,
  workload : String,
  operation : String,
) -> @js.Value raise {
  guard workload != "." &&
    workload != ".." &&
    matches(workload, "^[A-Za-z0-9_.:-]{1,256}$") else {
    raise ClientError("The workload reference is invalid.")
  }
  let encoded = str(apply(global("encodeURIComponent"), [v(workload)]))
  endpoint(
    base,
    "/v1/workloads/" +
    encoded +
    (if operation == "cancel" { "/cancel" } else { "" }),
  )
}

///|
fn endpoint(base : @js.Value, path : String) -> @js.Value raise {
  let url = secure_url(base, "API base URL")
  let p = s(url, "pathname")
  let prefix = if p.has_suffix("/") { p[:p.length() - 1].to_owned() } else { p }
  url.set_with_string("pathname", prefix + path)
  url
}

///|
fn canonical(val : @js.Value, workload : String) -> @js.Value raise {
  guard !is_array(val) &&
    s(val, "version") == "lunanexa.v1" &&
    s(val, "workload_id") == workload else {
    raise ClientError("LunaNexa returned a mismatched canonical response.")
  }
  val
}

///|
fn deadline(controller : @js.Value, timeout : Int32) -> @js.Value {
  @web.timer(timeout, () => invoke(controller, "abort", []))
}

///|
fn aborted(controller : @js.Value) -> Bool {
  flag(g(controller, "signal"), "aborted")
}

///|
async fn fetch(
  args : @js.Value,
  endpoint : @js.Value,
  controller : @js.Value,
  body? : String,
  stream~ : Bool = false,
) -> @js.Value {
  let provider = if exists(g(args, "fetchImpl")) {
    g(args, "fetchImpl")
  } else {
    global("fetch")
  }
  let headers = obj({
    "Accept": v(if stream { "text/event-stream" } else { "application/json" }),
    "Authorization": v("Bearer " + s(args, "token")),
    "X-LunaNexa-Subject": g(args, "subjectRef"),
  })
  let options = obj({
    "method": v(if body is Some(_) { "POST" } else { "GET" }),
    "redirect": v("error"),
    "signal": g(controller, "signal"),
    "headers": headers,
  })
  if body is Some(content) {
    if content != "" {
      headers.set_with_string("Content-Type", "application/json")
    }
    options.set_with_string("body", content)
  }
  wait(() => apply(provider, [endpoint, options]))
}

///|
fn reader_for(response : @js.Value, message : String) -> @js.Value raise {
  let body = g(response, "body")
  guard exists(body) else { raise ClientError(message) }
  checked(() => call(body, "getReader", []))
}

///|
async fn cancel_body(body : @js.Value) -> Unit {
  if exists(body) {
    let _ = host_call(body, "cancel", []) catch { _ => undef() }
  }
}

///|
async fn release(reader : @js.Value) -> Unit {
  cancel_body(reader)
  invoke(reader, "releaseLock", [])
}

///|
fn decoder() -> @js.Value {
  create("TextDecoder", [v("utf-8"), obj({ "fatal": v(true) })])
}

///|
fn decode(decoder : @js.Value, val : @js.Value) -> String raise {
  str(
    checked(() => {
      call(
        decoder,
        "decode",
        if exists(val) {
          [val, obj({ "stream": v(true) })]
        } else {
          []
        },
      )
    }),
  )
}

///|
async fn bounded_json(response : @js.Value) -> @js.Value {
  let length = call(g(response, "headers"), "get", [v("content-length")])
  let size : Double = apply(global("Number"), [length]).cast()
  let large = "LunaNexa returned an unexpectedly large response."
  guard !(size > MAX_RESPONSE.to_double()) else { raise ClientError(large) }
  let invalid = "LunaNexa returned an invalid JSON response."
  let reader = reader_for(response, invalid)
  defer @async.protect_from_cancel(() => release(reader))
  let utf8 = decoder()
  let text = StringBuilder()
  let mut total = 0
  try {
    while true {
      let item = host_call(reader, "read", [])
      if flag(item, "done") {
        break
      }
      let data = g(item, "value")
      total += data.get_with_string("byteLength")
      guard total <= MAX_RESPONSE else { raise ClientError(large) }
      text.write_string(decode(utf8, data))
    }
    text.write_string(decode(utf8, undef()))
    parse(text.to_string())
  } catch {
    ClientError(message) => raise ClientError(message)
    _ => raise ClientError(invalid)
  }
}

///|
async fn reject_response(response : @js.Value) -> ClientError {
  let body = bounded_json(response)
  let data = if exists(g(body, "error")) && g(body, "error").is_object() {
    g(body, "error")
  } else {
    body
  }
  let code = public_text(g(data, "code"), 80)
  let message = public_text(g(data, "message"), 400)
  ClientError(
    (if code == "" {
      "HTTP " + g(response, "status").to_string()
    } else {
      code
    }) +
    ": " +
    (if message == "" { "Request rejected." } else { message }),
  )
}
