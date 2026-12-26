///|
pub fn clipped(text : String, size : Int32) -> String {
  if text.length() <= size {
    return text
  }
  let end = if size > 0 && text[size - 1] >= 0xd800 && text[size - 1] <= 0xdbff {
    size - 1
  } else {
    size
  }
  text[:end].to_owned()
}

///|
pub fn first(items : @js.Value) -> @js.Value {
  if exists(items) {
    items.get_with_index(0)
  } else {
    undef()
  }
}

///|
pub fn as_array(items : Array[@js.Value]) -> @js.Value {
  let output = @js.JsArray::new()
  for item in items {
    output.push(item)
  }
  value(output)
}

///|
pub fn byte_length(text : String) -> Int32 {
  get(call(create("TextEncoder", []), "encode", [value(text)]), "byteLength").cast()
}

///|
pub fn number(x : @js.Value) -> Double {
  global("Number").apply([x])
}

///|
pub fn integer(x : @js.Value) -> Bool {
  call(global("Number"), "isSafeInteger", [x]).cast()
}

///|
pub fn ignore_rejection(pending : @js.Value) -> Unit {
  if exists(pending) && exists(opt(pending, "catch")) {
    invoke(pending, "catch", [value((_ : @js.Value) => ())])
  }
}

///|
pub async fn read_events(
  response : @js.Value,
  limit : Int32,
  consume : (String) -> Bool raise,
  lines~ : Bool = false,
) -> Unit {
  let reader = checked(() => call(get(response, "body"), "getReader", []))
  defer {
    ignore_rejection(attempt(() => call(reader, "cancel", [])))
    attempt(() => call(reader, "releaseLock", [])) |> ignore
  }
  let decoder = create("TextDecoder", [])
  let mut pending = ""
  let separator = if lines { "\n" } else { "\n\n" }
  while true {
    let part = run(reader, "read", [])
    let done = truth(opt(part, "done"))
    let chunk = opt(part, "value")
    let data = if exists(chunk) { chunk } else { create("Uint8Array", []) }
    pending += string_or(
      checked(() => {
        call(decoder, "decode", [data, obj({ "stream": value(!done) })])
      }),
    )
    pending = pending.replace_all(old="\r\n", new="\n")
    guard pending.length() <= limit else {
      fail("stream framing limit exceeded")
    }
    let mut rest = pending[:]
    while rest.find(separator) is Some(end) {
      let frame = rest[:end]
      rest = rest[end + separator.length():]
      for row in frame.split("\n") {
        if row.has_prefix("data:") && consume(row[5:].trim().to_owned()) {
          return
        }
      }
    }
    pending = rest.to_owned()
    if done {
      break
    }
  }
}

///|
pub fn portal_request(
  verb : String,
  path : String,
  token : String,
  subject : String,
  body : String,
  timeout : Int32,
  enterprise~ : Bool = false,
  organization~ : String = "",
) -> @js.Promise[@js.Value] {
  promise(() => {
    let h = headers(token, subject~, organization~, json=true)
    h.set_with_string("Authorization", "Bearer " + token)
    let control = controller()
    let timer = if timeout > 0 {
      Some(deadline(control, timeout))
    } else {
      None
    }
    defer clear(timer)
    let options = request_options(verb, h)
    if timeout > 0 {
      options.set_with_string("signal", get(control, "signal"))
    }
    if verb != "GET" {
      options.set_with_string("body", body)
    }
    let mut response = undef()
    let text = try {
      response = fetch(path, options)
      read_text(response)
    } catch {
      e => {
        if !aborted(control) {
          raise e
        }
        if exists(response) && !flag(response, "ok") {
          fail("HTTP \{status(response)}")
        }
        fail("Request timed out")
      }
    }
    if !flag(response, "ok") {
      let mut reason = "HTTP \{status(response)}"
      let detail = if enterprise {
        let error = opt(parse(text), "error")
        let code = field(error, "code")
        if matches(code, "^[A-Za-z0-9]{1,80}$") {
          reason += " " + code
        }
        field(error, "message")
      } else {
        let pattern = create("RegExp", [value("[\\r\\n\\t]+"), value("g")])
        string_or(
          call(value(clipped(text, 1024)), "replace", [pattern, value(" ")]),
        )
      }
      if detail != "" {
        reason += ": " + detail
      }
      fail(reason)
    }
    value(text)
  })
}

///|
/// Preserve the gateway origin and portal prefix. MoonBit slices do not
/// interpret negative end offsets relative to the end of the string.
pub fn portal_base(endpoint : String) -> String {
  if endpoint.has_suffix("/") {
    endpoint[:endpoint.length() - 1].to_owned()
  } else {
    endpoint
  }
}
