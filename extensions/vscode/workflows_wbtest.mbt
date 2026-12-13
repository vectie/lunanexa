///|
async test "reviewed replacement requires a current diff and confirmation, then one isolated edit" {
  for scenario in ["apply", "refuse", "stale", "close", "retry"] {
    let f = fixture()
    f.run("sendSelection")
    f.focus(f.shown[0])
    f.run("reviewSelectionReplacement")
    assert_eq(f.host.edits.length(), 2)
    f.focus(obj({ "uri": g(f.controls, "proposed") }))
    f.controls.set_with_string("onWarning", () => {
      match scenario {
        "refuse" => f.controls.set_with_string("approve", false)
        "stale" => f.document.set_with_string("version", 2)
        "close" => apply(g(f.controls, "close"), [f.shown[0]]) |> ignore
        _ => ()
      }
    })
    if scenario == "retry" {
      f.controls.set_with_string("failEdit", true)
    }
    f.run("applyReviewedReplacement")
    if scenario == "retry" {
      assert_eq(f.host.edits.length(), 2)
      f.controls.set_with_string("failEdit", false)
      f.run("applyReviewedReplacement")
    }
    if scenario is ("apply" | "retry") {
      assert_eq(s(f.controls, "replacement"), "answer")
      assert_true(same(g(f.controls, "range"), g(f.editor, "selection")))
      assert_true(flag(g(f.controls, "undo"), "undoStopBefore"))
      assert_true(flag(g(f.controls, "undo"), "undoStopAfter"))
      assert_true(f.host.edits.is_empty())
    } else {
      assert_false(exists(g(f.controls, "replacement")))
    }
  }
}

///|
async test "failed, empty, generic and truncated results never become edits" {
  for mode in ["failed", "empty", "generic", "truncated"] {
    let f = fixture()
    match mode {
      "failed" => f.controls.set_with_string("state", "Failed")
      "empty" => f.controls.set_with_string("output", "")
      "generic" => f.controls.set_with_string("output", obj({ "value": v(7) }))
      _ => f.controls.set_with_string("output", "x".repeat(MAX_DISPLAY + 1))
    }
    f.run("sendSelection")
    assert_true(f.host.results.is_empty())
  }
}

///|
async test "serialized history projects at most twenty unique requests from the selected scope" {
  let f = fixture()
  let writes : Array[@js.Value] = []
  for index in 0..<24 {
    let item = entry("vscode-" + index.to_string())
    item.set_with_string("token", "private")
    writes.push(call(f.host.journal, "record", [item]))
  }
  host_call(global("Promise"), "all", [arr(writes)]) |> ignore
  let items = array(g(f.stored, HISTORY_KEY))
  assert_eq(items.length(), 20)
  assert_eq(s(items[0], "workloadId"), "vscode-23")
  assert_false(json(f.stored).contains("private"))
  assert_true(
    array(call(f.host.journal, "list", [v(BASE), v("other")])).is_empty(),
  )
}

///|
async test "one read-only recovery command omits generated output and preserves exact units" {
  for mode in ["read", "missing", "dismiss", "foreign"] {
    let f = fixture()
    f.record()
    if mode == "foreign" {
      f.values.set_with_string("subjectRef", "other")
    } else {
      f.controls.set_with_string(mode, true)
    }
    f.run("checkRequestOutcome")
    if mode is ("dismiss" | "foreign") {
      assert_true(f.requests.is_empty())
      continue
    }
    assert_eq(f.requests.length(), 1)
    assert_eq(s(f.requests[0].1, "method"), "GET")
    let view = f.host.views.values().next().unwrap()
    assert_false(view.contains("answer"))
    assert_true(
      view.contains(
        if mode == "missing" {
          "Unknown"
        } else {
          "9223372036854775807"
        },
      ),
    )
  }
}

///|
async test "recorded cancellation checks status and context around the only mutation" {
  for
    mode in ["cancel", "refuse", "terminal", "missing", "change", "deactivate"] {
    let f = fixture()
    f.record()
    if mode != "terminal" {
      f.controls.set_with_string("state", "Running")
    }
    if mode == "missing" {
      f.controls.set_with_string("missing", true)
    }
    f.controls.set_with_string("onWarning", () => {
      match mode {
        "refuse" => f.controls.set_with_string("approve", false)
        "change" => f.values.set_with_string("subjectRef", "other")
        "deactivate" => f.host.deactivate()
        _ => ()
      }
    })
    f.run("cancelRecordedRequest")
    assert_eq(f.requests.length(), if mode == "cancel" { 3 } else { 1 })
    if mode == "cancel" {
      assert_eq(s(f.requests[1].1, "method"), "POST")
      assert_eq(s(f.requests[2].1, "method"), "GET")
      let text = s(f.shown[0], "content")
      assert_true(
        text.contains("cancel-receipt") && text.contains("State: Running"),
      )
    }
  }
}

///|
async test "registered activity export is local, scoped and read only" {
  for mode in ["csv", "json", "dismiss", "cancelled", "empty"] {
    let f = fixture()
    if mode != "empty" {
      f.record()
    }
    f.controls.set_with_string(mode, true)
    let before = json(f.stored)
    f.run("exportActivityReport")
    assert_eq(before, json(f.stored))
    if mode is ("csv" | "json") {
      assert_eq(f.requests.length(), 1)
      assert_eq(s(f.requests[0].1, "method"), "GET")
      assert_eq(s(f.shown[0], "language"), "plaintext")
      assert_true(
        f.messages.any(message => message.contains("Save As with ." + mode)),
      )
      let text = s(f.shown[0], "content")
      assert_true(text.contains("9223372036854775807"))
      assert_false(text.contains("answer"))
      if mode == "json" {
        let summary = g(parse(text), "summary")
        assert_eq(n(g(summary, "observed")), 1.0)
        assert_eq(
          n(g(g(g(summary, "usage_coverage"), "queue_ms"), "missing")),
          1.0,
        )
      }
    } else {
      assert_true(f.requests.is_empty())
      assert_true(f.shown.is_empty())
    }
  }
}

///|
async test "activity evidence separates unavailable checks, missing rows and terminal receipts" {
  let args = request_args()
  let mut reads = 0
  fn send(url : @js.Value, _init : @js.Value) -> @js.Value {
    reads += 1
    let path = url.to_string()
    if path.has_suffix("missing") {
      return response(nil(), status=404)
    }
    if path.has_suffix("denied") {
      return response(obj({ "message": v("private") }), status=403)
    }
    let body = result(ID, "Succeeded")
    body.set_with_string("audit_receipt", "=SUM(1,2) \"你好\"")
    body.set_with_string("usage", obj({ "input_units": v(0) }))
    response(body)
  }
  args.set_with_string("fetchImpl", send)
  args.set_with_string(
    "entries",
    arr([entry(ID), entry("vscode-missing"), entry("vscode-denied")]),
  )
  let report = collect_report(args)
  let summary = g(report, "summary")
  for key in ["terminal", "observed", "not_found", "check_failed"] {
    assert_eq(n(g(summary, key)), 1.0)
  }
  assert_false(report_json(report).contains("private"))
  assert_true(
    report_csv(report).contains("\"'=SUM(1,2) \"\"你好\"\"\",\"0\",,,\r\n"),
  )
  for
    selection in [
      arr([]),
      arr([entry(ID), entry(ID)]),
      arr([entry("other")]),
      arr(Array::make(21, entry(ID))),
    ] {
    args.set_with_string("entries", selection)
    expect_error(
      () => collect_report(args),
      if n(g(selection, "length")) is (1.0 | 2.0) {
        "unique"
      } else {
        "between"
      },
    )
  }
  assert_eq(reads, 3)
}
