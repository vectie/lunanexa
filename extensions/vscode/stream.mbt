///|
/// Incremental SSE decoding never accepts provider events, partial frames,
/// missing receipts at EOF, or events belonging to a different workload.
async fn read_stream(
  response : @js.Value,
  workload : String,
  update : @js.Value,
) -> @js.Value {
  if !flag(response, "ok") {
    raise reject_response(response)
  }
  let mime = str(call(g(response, "headers"), "get", [v("content-type")]))
  guard matches(mime.to_lower(), "^text/event-stream(?:\\s*;|$)") else {
    raise ClientError("LunaNexa did not return a canonical event stream.")
  }
  let reader = reader_for(response, "LunaNexa returned an empty event stream.")
  defer @async.protect_from_cancel(() => release(reader))
  let utf8 = decoder()
  let mut pending = ""
  let data : Array[String] = []
  let mut frame_size = 0
  let mut total = 0
  let mut events = 0
  let mut sequence = 0.0
  let mut complete = false
  let mut text = ""
  let mut truncated = false
  let mut status = obj({ "state": v("Streaming"), "receipt": v("") })
  let limit = "LunaNexa stream event exceeded the 1 MiB limit."
  fn append(delta : String) {
    if !truncated {
      let combined = text + delta
      text = clip(combined, MAX_DISPLAY)
      truncated = combined.length() > text.length()
    }
  }
  fn snapshot() -> @js.Value {
    merge(
      status,
      obj({
        "text": v(text),
        "truncated": v(truncated),
        "complete": v(complete),
      }),
    )
  }
  fn frame() -> Unit raise {
    frame_size = 0
    if data.is_empty() {
      return
    }
    events += 1
    guard events <= 65536 else {
      raise ClientError("LunaNexa stream exceeded its event limit.")
    }
    let event = parse(data.join("\n")) catch {
      _ =>
        raise ClientError(
          "LunaNexa returned an invalid canonical stream event.",
        )
    }
    data.clear()
    let number = g(event, "sequence")
    let kind = s(event, "kind")
    guard s(event, "workload_id") == workload &&
      int(number) &&
      n(number) > sequence &&
      kind is ("Chunk" | "Completed" | "Failed" | "Cancelled") else {
      raise ClientError(
        "LunaNexa stream identity, sequence, or kind is invalid.",
      )
    }
    sequence = n(number)
    if kind == "Chunk" {
      let output = g(event, "output")
      append(str(g(output, "text_delta"), default=s(output, "text")))
    } else {
      let result = canonical(g(event, "response"), workload)
      let state = s(result, "state")
      let compatible = if kind == "Completed" {
        state is ("Succeeded" | "Failed" | "Cancelled" | "Rejected")
      } else {
        state == kind
      }
      guard compatible else {
        raise ClientError("LunaNexa terminal stream state is inconsistent.")
      }
      if text.is_empty() {
        append(output_text(g(result, "output")))
      }
      complete = true
      status = obj({
        "state": v(state),
        "receipt": v(public_text(g(result, "audit_receipt"), 512)),
        "error": v(public_text(g(g(result, "error"), "message"), 400)),
      })
    }
    if exists(update) {
      apply(update, [snapshot()]) |> ignore
    }
  }
  fn line(value : StringView) -> Unit raise {
    let clean = if value.has_suffix("\r") {
      value[:value.length() - 1]
    } else {
      value
    }
    frame_size += bytes(clean.to_owned()) + 1
    guard frame_size <= MAX_RESPONSE else { raise ClientError(limit) }
    if clean.is_empty() {
      frame()
    } else if clean.has_prefix("data:") {
      let start = if clean.has_prefix("data: ") { 6 } else { 5 }
      data.push(clean[start:].to_owned())
    }
  }
  while !complete {
    let next = host_call(reader, "read", [])
    if flag(next, "done") {
      pending += decode(utf8, undef())
      if !pending.is_empty() {
        line(pending[:])
      }
      break
    }
    let val = g(next, "value")
    total += val.get_with_string("byteLength")
    guard total <= 16 * MAX_RESPONSE else {
      raise ClientError("LunaNexa stream exceeded its 16 MiB session limit.")
    }
    pending += decode(utf8, val)
    let mut remaining = pending[:]
    while !complete {
      guard remaining.find("\n") is Some(end) else { break }
      line(remaining[:end])
      remaining = remaining[end + 1:]
    }
    pending = remaining.to_owned()
    guard bytes(pending) <= MAX_RESPONSE else { raise ClientError(limit) }
  }
  guard complete else {
    raise ClientError(
      "LunaNexa stream ended before a terminal event. Received text is incomplete.",
    )
  }
  snapshot()
}

///|
async fn invoke_stream(args : @js.Value) -> @js.Value {
  let controller = create("AbortController", [])
  let timer = deadline(controller, positive_int(g(args, "timeoutMs"), 10000))
  defer @web.clear(Some(timer))
  try {
    let envelope = merge(g(args, "envelope"), obj({ "stream": v(true) }))
    let response = fetch(
      args,
      g(args, "endpoint"),
      controller,
      body=json(envelope),
      stream=true,
    )
    read_stream(response, s(envelope, "workload_id"), g(args, "onUpdate"))
  } catch {
    ClientError(message) => raise ClientError(message)
    _ =>
      if aborted(controller) {
        raise ClientError(
          "The LunaNexa stream reached its local deadline. Received text is incomplete.",
        )
      } else {
        raise ClientError(
          "The LunaNexa stream was interrupted. Received text is incomplete.",
        )
      }
  }
}
