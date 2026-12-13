///|
fn failure(code : String) -> V {
  obj([("ok", v(false)), ("error_code", v(code))])
}

///|
fn resolved(value : V) -> V {
  @web.call(@web.global("Promise"), "resolve", [value])
}

///|
fn decode(text : String) -> V {
  if bytes(text) > max_input {
    return failure("ResponseTooLarge")
  }
  let value : V = @js.Error_::wrap(() => {
    @web.call(@web.global("JSON"), "parse", [v(text)])
  }) catch {
    _ => return failure("MalformedResponse")
  }
  obj([("ok", v(true)), ("value", value)])
}

///|
/// Read one chunk at a time. Reject a payload before decoding an over-budget
/// chunk. The decoder keeps incomplete UTF-8 sequences between chunks.
fn read_stream(body : V) -> V {
  let reader = @web.call(body, "getReader", [])
  let decoder : V = @web.global("TextDecoder").new([
    v("utf-8"),
    obj([("fatal", v(true))]),
  ])
  let parts : Array[String] = []
  let mut total = 0.0
  fn cancel(code : String) -> V {
    let result = failure(code)
    @js.Error_::wrap(() => {
      let cancelled = @web.call(reader, "cancel", [
        v("invalid or oversized diagnostic input"),
      ])
      let done = v((_ : V) => result)
      @web.call(cancelled, "then", [done, done])
    }) catch {
      _ => result
    }
  }
  fn next(chunk : V) -> V {
    if truthy(get(chunk, "done")) {
      parts.push(decoder.apply_with_string("decode", ([] : FixedArray[V])))
      return decode(parts.join(""))
    }
    let value = get(chunk, "value")
    total += number(get(value, "byteLength"))
    if total > max_input.to_double() {
      return cancel("ResponseTooLarge")
    }
    parts.push(
      decoder.apply_with_string("decode", [value, obj([("stream", v(true))])]),
    )
    @web.call(@web.call(reader, "read", []), "then", [v(next)])
  }
  let read = @web.call(@web.call(reader, "read", []), "then", [v(next)])
  @web.call(read, "catch", [v((_ : V) => cancel("MalformedResponse"))])
}

///|
fn read_response(response : V) -> V {
  if !truthy(get(response, "ok")) {
    let status = count(get(response, "status"))
    return failure(
      if status == 401.0 || status == 403.0 {
        "Unauthorized"
      } else {
        "Unavailable"
      },
    )
  }
  if @web.exists(get(response, "body.getReader")) {
    return read_stream(get(response, "body"))
  }
  let content = @web.call(response, "text", [])
  @web.call(content, "then", [v(decode)])
}

///|
fn request(fetcher : V, url : String, token : String, timeout : Double) -> V {
  let headers = obj([("Accept", v("application/json"))])
  if token != "" {
    headers.set_with_string("Authorization", "Bearer " + token)
  }
  let pending : V = @js.Error_::wrap(() => {
    let options = obj([
      ("method", v("GET")),
      ("headers", headers),
      ("redirect", v("error")),
      ("signal", @web.call(@web.global("AbortSignal"), "timeout", [v(timeout)])),
    ])
    fetcher.apply([v(url), options])
  }) catch {
    _ => return resolved(failure("Unavailable"))
  }
  let accepted = @web.call(resolved(pending), "then", [v(read_response)])
  @web.call(accepted, "catch", [v((_ : V) => failure("Unavailable"))])
}

///|
#export_name("collectControllerDiagnostics")
pub fn collect(options : V) -> V {
  let supplied = get(options, "timeoutMs")
  let timeout = if safe_number(supplied) &&
    number(supplied) >= 500.0 &&
    number(supplied) <= 10000.0 {
    number(supplied)
  } else {
    2500.0
  }
  let origin = text(options, "origin")
  let fetcher = if get(options, "fetcher").is_undefined() {
    @web.global("fetch")
  } else {
    get(options, "fetcher")
  }
  let pending : FixedArray[V] = [
    request(fetcher, origin + "/health", "", timeout),
    request(
      fetcher,
      origin + "/v1/guide-diagnostics/aggregate",
      text(options, "operatorToken"),
      timeout,
    ),
  ]
  let all = @web.call(@web.global("Promise"), "all", [v(pending)])
  @web.call(all, "then", [
    v((entries : V) => {
      obj([("health", get(entries, "0")), ("aggregate", get(entries, "1"))])
    }),
  ])
}
