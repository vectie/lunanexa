///|
const BASE = "https://cluster.example/control"

///|
const ID = "vscode-test-1"

///|
fn request_args() -> @js.Value {
  obj({
    "base": v(BASE),
    "workloadId": v(ID),
    "subjectRef": v("subject-1"),
    "token": v("fixture"),
    "timeoutMs": v(50),
  })
}

///|
fn entry(id : String) -> @js.Value {
  obj({
    "baseUrl": v(BASE),
    "subjectRef": v("subject-1"),
    "workloadId": v(id),
    "createdAt": v(1000),
    "mode": v("stream"),
  })
}

///|
fn result(id : String, state : String) -> @js.Value {
  obj({
    "version": v("lunanexa.v1"),
    "workload_id": v(id),
    "state": v(state),
    "audit_receipt": v("audit-test"),
  })
}

///|
fn response(value : @js.Value, status~ : Int32 = 200) -> @js.Value {
  call(global("Response"), "json", [value, obj({ "status": v(status) })])
}

///|
fn event(
  kind : String,
  sequence : Int32,
  delta : String,
  state~ : String = "Succeeded",
  id~ : String = ID,
) -> String {
  let item = obj({
    "kind": v(kind),
    "workload_id": v(id),
    "sequence": v(sequence),
    "output": obj({ "text_delta": v(delta), "never": v("metadata") }),
    "response": result(id, state),
  })
  "data: " + json(item) + "\n\n"
}

///|
fn stream_response(text : String, split~ : Bool = false) -> @js.Value {
  let body = if split {
    let encoded = call(create("TextEncoder", []), "encode", [v(text)])
    fn start(reader : @js.Value) {
      let size : Int32 = encoded.get_with_string("length")
      for i in 0..<size {
        invoke(reader, "enqueue", [call(encoded, "slice", [v(i), v(i + 1)])])
      }
      invoke(reader, "close", [])
    }
    create("ReadableStream", [obj({ "start": v(start) })])
  } else {
    v(text)
  }
  create("Response", [
    body,
    obj({
      "headers": obj({ "content-type": v("text/event-stream; charset=utf-8") }),
    }),
  ])
}

///|
fn timeout_fetch(_url : @js.Value, init : @js.Value) -> @js.Value {
  fn executor(_resolve : @js.Value, reject : @js.Value) {
    fn stop() {
      apply(reject, [v("private failure details")]) |> ignore
    }
    invoke(g(init, "signal"), "addEventListener", [v("abort"), v(stop)])
  }
  create("Promise", [v(executor)])
}

///|
async fn expect_error(work : async () -> @js.Value, fragment : String) -> Unit {
  let _ = work() catch {
    error => {
      assert_true(error.to_string().contains(fragment), msg=error.to_string())
      return
    }
  }
  fail("Expected " + fragment)
}

///|
test "workspace settings and insecure origins fail closed" {
  for
    field in [
      "workspaceValue", "workspaceFolderValue", "workspaceLanguageValue", "workspaceFolderLanguageValue",
    ] {
    let settings = @js.Object::new().to_value()
    settings.set_with_string(field, "")
    assert_true(override_exists(settings))
  }
  assert_false(override_exists(obj({ "globalValue": v("user") })))
  assert_false(override_exists(undef()))
  for
    url in [
      "https://token@host", "https://host/?next=bad", "https://host/#fragment", "http://host",
      "relative", "javascript:noop",
    ] {
    let _ = secure_url(v(url), "API") catch { _ => continue }
    fail("Unexpectedly accepted " + url)
  }
  for url in ["http://localhost:8000", "http://[::1]:8080", "http://127.0.0.1"] {
    secure_url(v(url), "API") |> ignore
  }
}

///|
test "bounded normalized output only includes the canonical output field" {
  for
    output in [
      v("abc"),
      obj({ "text": v("abc"), "output_text": v("upstream") }),
      obj({ "output_text": v("abc") }),
    ] {
    let value = normalized(
      obj({ "output": output, "audit_receipt": v("private") }),
      2,
    )
    assert_eq(s(value, "text"), "ab")
    assert_true(flag(value, "truncated"))
  }
  let generic = normalized(
    obj({ "output": obj({ "value": v(7) }), "audit_receipt": v("private") }),
    100,
  )
  assert_eq(s(generic, "text"), "{\n  \"value\": 7\n}")
  assert_false(flag(generic, "truncated"))
}

///|
test "no traversal or foreign request names enter the history" {
  for
    id in [
      ".",
      "..",
      "../other",
      "x/y",
      "",
      "x?secret",
      "x#fragment",
      "a".repeat(257),
    ] {
    assert_false(exists(metadata(entry(id))))
    let _ = operation_endpoint(v(BASE), id, "cancel") catch { _ => continue }
    fail("Unsafe ID")
  }
  for id in ["other-1", "vscode-", "vscode-1.2", "vscode-1:2"] {
    assert_false(exists(metadata(entry(id))))
  }
  assert_true(time_label(v(1000)).contains("08:00:01"))
}

///|
async test "SSE handles a UTF-8 code point split across four reads and terminal replays" {
  let updates : Array[@js.Value] = []
  let wire = ": keepalive\r\n" +
    event("Chunk", 1, "hello 🐈\n").replace(old=",", new=",\r\ndata: ") +
    event("Chunk", 2, "world") +
    event("Completed", 3, "")
  let snapshot_end = read_stream(
    stream_response(wire, split=true),
    ID,
    v((item : @js.Value) => updates.push(item)),
  )
  assert_eq(updates.length(), 3)
  assert_eq(s(updates[0], "text"), "hello 🐈\n")
  assert_false(flag(updates[0], "complete"))
  assert_eq(s(snapshot_end, "text"), "hello 🐈\nworld")
  assert_false(json(snapshot_end).contains("metadata"))
  for state in ["Succeeded", "Failed", "Cancelled", "Rejected"] {
    let snapshot = read_stream(
      stream_response(event("Completed", 1, "", state~)),
      ID,
      undef(),
    )
    assert_eq(s(snapshot, "state"), state)
    assert_true(flag(snapshot, "complete"))
  }
}

///|
async test "SSE rejects noncanonical, mismatched, malformed and incomplete frames" {
  for
    (wire, reason) in [
      (event("Chunk", 1, "wrong", id="other"), "identity"),
      (event("Chunk", 1, "x") + event("Chunk", 1, "x"), "sequence"),
      (event("Chunk", 0, "x"), "sequence"),
      (event("ProviderEvent", 1, ""), "kind"),
      (event("Completed", 1, "", state="Running"), "inconsistent"),
      (event("Cancelled", 1, "", state="Failed"), "inconsistent"),
      ("data: {malformed}\n\n", "invalid"),
      (event("Chunk", 1, "partial"), "before a terminal"),
      (event("Completed", 1, "").trim_end().to_owned(), "before a terminal"),
      ("data: " + "x".repeat(MAX_RESPONSE), "1 MiB"),
    ] {
    expect_error(() => read_stream(stream_response(wire), ID, undef()), reason)
  }
}

///|
async test "SSE truncation keeps Unicode intact" {
  let stream = event("Chunk", 1, "x".repeat(MAX_DISPLAY - 1) + "🐈") +
    event("Chunk", 2, "extra") +
    event("Completed", 3, "")
  let value = read_stream(stream_response(stream), ID, undef())
  assert_true(flag(value, "truncated"))
  assert_eq(s(value, "text").length(), MAX_DISPLAY - 1)
}

///|
async test "transport deadlines and public responses hide diagnostics" {
  let args = request_args()
  args.set_with_string("fetchImpl", timeout_fetch)
  args.set_with_string("timeoutMs", 5)
  expect_error(() => invoke_stream(args), "local deadline")
  args.set_with_string("entry", entry(ID))
  expect_error(() => check_outcome(args), "outcome is still unknown")
  let cancel = cancellation(args)
  let receipt = host_call(cancel, "request", [])
  assert_eq(s(receipt, "state"), "unconfirmed")
  assert_false(s(receipt, "message").contains("private"))
  args.set_with_string("fetchImpl", () => {
    response(
      obj({ "error": obj({ "code": v("Denied"), "message": v("No lease") }) }),
      status=403,
    )
  })
  expect_error(() => invoke_stream(args), "Denied: No lease")
}

///|
async test "only the accepted bound cancellation receipt is authoritative" {
  let valid = obj({
    "workload_id": v(ID),
    "accepted": v(true),
    "receipt": v("cancel-receipt"),
  })
  for
    item in [
      valid,
      merge(valid, obj({ "workload_id": v("other") })),
      merge(valid, obj({ "accepted": v(false) })),
      merge(valid, obj({ "receipt": v("x\nforged") })),
      merge(valid, obj({ "receipt": undef() })),
    ] {
    let args = request_args()
    let mut sends = 0
    let mut address = ""
    let mut options = undef()
    args.set_with_string("fetchImpl", (url : @js.Value, init : @js.Value) => {
      sends += 1
      address = url.to_string()
      options = init
      response(item, status=202)
    })
    let cancel = cancellation(args)
    let pending = call(cancel, "request", [])
    assert_true(same(pending, call(cancel, "request", [])))
    let receipt = wait(() => pending)
    assert_eq(sends, 1)
    assert_eq(address, BASE + "/v1/workloads/" + ID + "/cancel")
    assert_eq(s(options, "method"), "POST")
    assert_eq(s(options, "redirect"), "error")
    assert_eq(s(g(options, "headers"), "Authorization"), "Bearer fixture")
    assert_eq(
      s(receipt, "state"),
      if same(item, valid) {
        "accepted"
      } else {
        "unconfirmed"
      },
    )
    invoke(cancel, "finish", [])
    assert_eq(s(host_call(cancel, "request", []), "state"), "ignored")
  }
}

///|
async test "finishing a queued cancellation fences dispatch" {
  let args = request_args()
  let mut sends = 0
  args.set_with_string("fetchImpl", () => {
    sends += 1
    undef()
  })
  let cancel = cancellation(args)
  let pending = call(cancel, "request", [])
  invoke(cancel, "finish", [])
  assert_eq(s(wait(() => pending), "state"), "ignored")
  assert_eq(sends, 0)
}
