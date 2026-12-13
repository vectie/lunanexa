///|
fn binding(base : @js.Value, subject : String) -> @js.Value raise {
  let url = secure_url(base, "API base URL")
  let path = s(url, "pathname").trim_end(chars="/").to_owned()
  url.set_with_string("pathname", if path.is_empty() { "/" } else { path })
  guard matches(subject, "^[A-Za-z0-9_.:-]{1,256}$") else {
    raise ClientError("The workspace subject reference is invalid.")
  }
  obj({ "baseUrl": v(url.to_string()), "subjectRef": v(subject) })
}

///|
fn valid_time(val : @js.Value) -> Bool {
  int(val) && n(val) >= 0 && n(val) <= 8640000000000000.0
}

///|
/// Persist only the five fields the recovery flow needs.
fn metadata(entry : @js.Value) -> @js.Value {
  guard !is_array(entry) &&
    matches(s(entry, "workloadId"), "^vscode-[A-Za-z0-9_-]{1,249}$") &&
    valid_time(g(entry, "createdAt")) &&
    s(entry, "mode") is ("unary" | "stream") else {
    return nil()
  }
  let saved = binding(g(entry, "baseUrl"), s(entry, "subjectRef")) catch {
    _ => return nil()
  }
  for key in ["workloadId", "createdAt", "mode"] {
    saved.set_with_string(key, g(entry, key))
  }
  saved
}

///|
fn belongs(item : @js.Value, target : @js.Value) -> Bool {
  exists(item) &&
  s(item, "baseUrl") == s(target, "baseUrl") &&
  s(item, "subjectRef") == s(target, "subjectRef")
}

///|
fn read_history(storage : @js.Value) -> Array[@js.Value] raise {
  let raw = checked(() => call(storage, "get", [v(HISTORY_KEY), arr([])]))
  guard is_array(raw) else { return [] }
  let limited = call(raw, "slice", [v(0), v(20)])
  array(limited).map(metadata).filter(exists)
}

///|
fn history(storage : @js.Value) -> @js.Value {
  let mut writes = call(global("Promise"), "resolve", [])
  fn list(base : @js.Value, subject : String) -> @js.Value {
    let active = binding(base, subject) catch { _ => return arr([]) }
    let items = read_history(storage) catch { _ => return arr([]) }
    arr(items.filter(entry => belongs(entry, active)))
  }
  fn record(raw : @js.Value) -> @js.Value {
    let entry = metadata(raw)
    let previous = writes
    let result = promise(() => {
      guard exists(entry) else {
        raise ClientError(
          "Request recovery metadata is invalid. No workload was submitted.",
        )
      }
      let _ = wait(() => previous) catch { _ => undef() }
      try {
        let items = [entry]
        for item in read_history(storage) {
          if items.length() == 20 {
            break
          }
          if !belongs(item, entry) ||
            s(item, "workloadId") != s(entry, "workloadId") {
            items.push(item)
          }
        }
        host_call(storage, "update", [v(HISTORY_KEY), arr(items)])
      } catch {
        _ =>
          raise ClientError(
            "Request recovery metadata could not be saved. No workload was submitted.",
          )
      }
    })
    if exists(entry) {
      writes = result
    }
    result
  }
  obj({ "list": v(list), "record": v(record) })
}

///|
fn usage_fields() -> Array[(String, String)] {
  [
    ("input_units", "inputUnits"),
    ("output_units", "outputUnits"),
    ("accelerator_ms", "acceleratorMs"),
    ("queue_ms", "queueMs"),
  ]
}

///|
fn decimal(val : @js.Value) -> Bool {
  val.is_string() && matches(str(val), "^(0|[1-9][0-9]{0,18})$")
}

///|
fn units(val : @js.Value) -> String {
  if (int(val) && n(val) >= 0) || decimal(val) {
    val.to_string()
  } else {
    "Not reported"
  }
}

///|
/// A single status read. Never recover generated text or replay a request.
async fn check_outcome(args : @js.Value) -> @js.Value {
  let saved = metadata(g(args, "entry"))
  let current = binding(g(args, "base"), s(args, "subjectRef"))
  guard belongs(saved, current) else {
    raise ClientError(
      "This request belongs to a different API base or workspace subject.",
    )
  }
  let workload = s(saved, "workloadId")
  let url = operation_endpoint(g(current, "baseUrl"), workload, "")
  let controller = create("AbortController", [])
  let signal = g(args, "signal")
  let cancel = v(() => invoke(controller, "abort", []))
  let cancelled = "The status check was cancelled. The workload outcome is still unknown."
  guard !flag(signal, "aborted") else { raise ClientError(cancelled) }
  if exists(signal) {
    invoke(signal, "addEventListener", [
      v("abort"),
      cancel,
      obj({ "once": v(true) }),
    ])
  }
  defer (if exists(signal) {
    invoke(signal, "removeEventListener", [v("abort"), cancel])
  })
  let timer = deadline(controller, positive_int(g(args, "timeoutMs"), 10000))
  defer @web.clear(Some(timer))
  try {
    let response = fetch(args, url, controller)
    if n(g(response, "status")) == 404 {
      cancel_body(g(response, "body"))
      return obj({
        "state": v("Unknown"),
        "receipt": v("Not available"),
        "found": v(false),
      })
    }
    if !flag(response, "ok") {
      raise reject_response(response)
    }
    let result = canonical(bounded_json(response), workload)
    guard s(result, "state")
      is ("Submitted"
      | "Admitted"
      | "Queued"
      | "Running"
      | "Streaming"
      | "Succeeded"
      | "Failed"
      | "Cancelled"
      | "Rejected") else {
      raise ClientError("LunaNexa returned an invalid workload state.")
    }
    let reason = g(result, "error")
    let outcome = obj({
      "state": g(result, "state"),
      "found": v(true),
      "receipt": v(
        public_text(g(result, "audit_receipt"), 512, default="Not reported"),
      ),
      "error": v(
        if exists(reason) {
          public_text(g(reason, "message"), 400, default="Not reported")
        } else {
          ""
        },
      ),
    })
    for (key, field) in usage_fields() {
      outcome.set_with_string(field, units(g(g(result, "usage"), key)))
    }
    outcome
  } catch {
    error => {
      if flag(signal, "aborted") {
        raise ClientError(cancelled)
      }
      if aborted(controller) {
        raise ClientError(
          "The status check reached its local deadline. The workload outcome is still unknown.",
        )
      }
      if error is ClientError(message) {
        raise ClientError(message)
      }
      raise ClientError(
        "The status check could not be completed. The workload outcome is still unknown.",
      )
    }
  }
}

///|
fn outcome_preview(entry : @js.Value, outcome : @js.Value) -> String {
  let lines = [
    "LunaNexa request outcome",
    "",
    "Workload: " + s(entry, "workloadId"),
    "API base: " + s(entry, "baseUrl"),
    "State: " + s(outcome, "state"),
    "Audit receipt: " + s(outcome, "receipt"),
  ]
  if flag(outcome, "found") {
    lines.append([
      "Input units: " + s(outcome, "inputUnits"),
      "Output units: " + s(outcome, "outputUnits"),
      "Accelerator time (ms): " + s(outcome, "acceleratorMs"),
      "Queue time (ms): " + s(outcome, "queueMs"),
    ])
  } else {
    lines.push(
      "No receipt is currently available. This does not prove the request was never admitted.",
    )
  }
  if s(outcome, "error") != "" {
    lines.push("Public error: " + s(outcome, "error"))
  }
  lines.append([
    "", "This is a status-only check. No workload was resubmitted.", "Generated output is not recovered. Any missing streamed text remains unavailable.",
  ])
  lines.join("\n")
}

///|
fn time_label(created : @js.Value) -> String {
  let options = obj({
    "timeZone": v("Asia/Shanghai"),
    "year": v("numeric"),
    "month": v("2-digit"),
    "day": v("2-digit"),
    "hour": v("2-digit"),
    "minute": v("2-digit"),
    "second": v("2-digit"),
    "hourCycle": v("h23"),
  })
  let formatter : @js.Value = g(global("Intl"), "DateTimeFormat").new([
    v("en-GB"),
    options,
  ])
  str(call(formatter, "format", [created])) + " (Asia/Shanghai, UTC+08:00)"
}
