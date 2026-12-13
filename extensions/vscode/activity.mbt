///|
fn report_clock(args : @js.Value) -> @js.Value raise {
  let now = instant(args)
  guard valid_time(now) else {
    raise ClientError("The local report clock is invalid.")
  }
  now
}

///|
fn report_summary(rows : Array[@js.Value]) -> @js.Value {
  fn count(key : String, value : @js.Value) -> Int32 {
    rows.filter(row => same(g(row, key), value)).length()
  }
  let names = rows.map(row => s(row, "state"))
  names.sort()
  let states = @js.Object::new()
  for name in names {
    states[name] = count("state", v(name))
  }
  let coverage = @js.Object::new()
  for (field, _) in usage_fields() {
    let reported = rows
      .filter(row => exists(g(g(row, "usage"), field)))
      .length()
    coverage[field] = obj({
      "reported": v(reported),
      "missing": v(rows.length() - reported),
    })
  }
  obj({
    "selected_attempts": v(rows.length()),
    "observed": v(count("evidence", v("observed"))),
    "not_found": v(count("evidence", v("not_found"))),
    "check_failed": v(count("evidence", v("check_failed"))),
    "terminal": v(count("terminal", v(true))),
    "nonterminal": v(count("terminal", v(false))),
    "states": states.to_value(),
    "usage_coverage": coverage.to_value(),
  })
}

///|
async fn collect_report(args : @js.Value) -> @js.Value {
  let active = binding(g(args, "base"), s(args, "subjectRef"))
  let raw = g(args, "entries")
  guard is_array(raw) && n(g(raw, "length")) >= 1 && n(g(raw, "length")) <= 20 else {
    raise ClientError("Select between 1 and 20 recent request attempts.")
  }
  let selected = array(raw).map(metadata)
  let ids : Set[String] = Set([])
  for entry in selected {
    let id = s(entry, "workloadId")
    guard belongs(entry, active) && !ids.contains(id) else {
      raise ClientError(
        "Report selection must contain unique requests from this API base and workspace subject.",
      )
    }
    ids.insert(id)
  }
  fn ensure() -> Unit raise {
    if aborted(args) {
      raise ClientError("Activity report cancelled. No workload was cancelled.")
    }
    let current = g(args, "isCurrent")
    if exists(current) && !same(apply(current, []), v(true)) {
      raise ClientError(
        "API base or workspace subject changed. The previous context's report was discarded.",
      )
    }
  }
  ensure()
  let started = report_clock(args)
  let rows : Array[@js.Value] = []
  fn progress() {
    let callback = g(args, "onProgress")
    if exists(callback) {
      apply(callback, [
        obj({ "completed": v(rows.length()), "total": v(selected.length()) }),
      ])
      |> ignore
    }
  }
  for entry in selected {
    ensure()
    progress()
    let result = check_outcome(merge(args, obj({ "entry": entry }))) catch {
      _ => undef()
    }
    ensure()
    let found = flag(result, "found")
    let evidence = if found {
      "observed"
    } else if exists(result) {
      "not_found"
    } else {
      "check_failed"
    }
    let state = nonempty(s(result, "state"), "Unknown")
    let usage = @js.Object::new()
    for (key, field) in usage_fields() {
      let value = g(result, field)
      usage[key] = if decimal(value) { value } else { nil() }
    }
    rows.push(
      obj({
        "workload_id": g(entry, "workloadId"),
        "attempted_unix_ms": g(entry, "createdAt"),
        "mode": g(entry, "mode"),
        "checked_unix_ms": report_clock(args),
        "evidence": v(evidence),
        "state": v(state),
        "terminal": if found {
          v(terminal(state))
        } else {
          nil()
        },
        "audit_receipt": if found && s(result, "receipt") != "Not reported" {
          g(result, "receipt")
        } else {
          nil()
        },
        "usage": usage.to_value(),
      }),
    )
  }
  ensure()
  progress()
  let limitations = [
    "Selected recent client attempts only; this is not an account-wide usage ledger or an invoice.",
    "Status reads occur separately and are not an atomic snapshot. Nonterminal usage can change.",
    "Not found or unavailable does not prove a request never ran. Missing usage is null, never zero.",
    "No generated output is recovered and no workload is submitted or cancelled by this report.",
    "API base, opaque subject, workload IDs and public audit receipts are included. Review before sharing.",
  ]
  obj({
    "format": v("lunanexa.client-activity-report.v1"),
    "scope": obj({
      "api_base": g(active, "baseUrl"),
      "subject_ref": g(active, "subjectRef"),
    }),
    "started_unix_ms": started,
    "finished_unix_ms": report_clock(args),
    "summary": report_summary(rows),
    "requests": arr(rows),
    "limitations": arr(limitations.map(v)),
  })
}

///|
fn report_json(report : @js.Value) -> String {
  json(report, pretty=true) + "\n"
}

///|
fn csv_cell(value : @js.Value) -> String {
  guard exists(value) else { return "" }
  let text = value.to_string()
  let prefix = if matches(text, "^\\s*[=+@-]|^[\\t\\r\\n]") { "'" } else { "" }
  "\"" + prefix + text.replace_all(old="\"", new="\"\"") + "\""
}

///|
fn report_csv(report : @js.Value) -> String {
  let fields = [
    "workload_id", "attempted_unix_ms", "mode", "checked_unix_ms", "evidence", "state",
    "terminal", "audit_receipt",
  ]
  let headers = [
    "report_format",
    "api_base",
    "subject_ref",
    ..fields,
    ..usage_fields().map(pair => pair.0),
  ]
  let lines = [headers.map(name => csv_cell(v(name))).join(",")]
  for row in array(g(report, "requests")) {
    let cells = [
      g(report, "format"),
      g(g(report, "scope"), "api_base"),
      g(g(report, "scope"), "subject_ref"),
    ]
    for field in fields {
      cells.push(g(row, field))
    }
    for (key, _) in usage_fields() {
      cells.push(g(g(row, "usage"), key))
    }
    lines.push(cells.map(csv_cell).join(","))
  }
  lines.join("\r\n") + "\r\n"
}

///|
async fn Host::report(self : Host) -> Unit {
  self.reporting += 1
  let generation = self.reporting
  if exists(self.report_controller) {
    invoke(self.report_controller, "abort", [])
  }
  let controller = create("AbortController", [])
  self.report_controller = controller
  defer (if generation == self.reporting { self.report_controller = undef() })
  try {
    let active = self.binding()
    fn current() -> Bool {
      let context = self.binding() catch { _ => return false }
      generation == self.reporting && belongs(active, context)
    }
    fn ensure() -> Unit raise {
      guard current() else {
        raise ClientError(
          "API base or workspace subject changed. Start the report again in its intended context.",
        )
      }
    }
    let choices = self.choices(
      active, "Read current status and usage once; no generated output or resubmission.",
    )
    if choices.is_empty() {
      return
    }
    let selected = host_call(self.window, "showQuickPick", [
      arr(choices),
      obj({
        "canPickMany": v(true),
        "title": v("Export LunaNexa request activity"),
        "placeHolder": v(
          "Select recent attempts from " +
          s(active, "baseUrl") +
          " · subject " +
          s(active, "subjectRef"),
        ),
      }),
    ])
    guard generation == self.reporting &&
      exists(selected) &&
      n(g(selected, "length")) != 0 else {
      return
    }
    guard is_array(selected) &&
      array(selected).all(choice => choices.any(item => same(choice, item))) else {
      raise ClientError("Choose request attempts from the current list.")
    }
    ensure()
    let formats = [
      obj({
        "label": v("JSON"),
        "description": v("Exact text, coverage summary and limitations"),
        "format": v("json"),
      }),
      obj({
        "label": v("CSV"),
        "description": v(
          "One row per attempt; blank usage means missing, never zero",
        ),
        "format": v("csv"),
      }),
    ]
    let format = host_call(self.window, "showQuickPick", [
      arr(formats),
      obj({
        "title": v("Choose activity report format"),
        "placeHolder": v(
          "Includes API/subject, workload IDs and public audit receipts. Review before sharing.",
        ),
      }),
    ])
    guard generation == self.reporting && exists(format) else { return }
    guard formats.any(item => same(format, item)) else {
      raise ClientError("Choose one of the report formats.")
    }
    ensure()
    let token = self.token(g(active, "baseUrl"))
    guard generation == self.reporting && token != "" else { return }
    ensure()
    let result = self.progress("Reading LunaNexa request activity", (
      progress,
      cancel,
    ) => {
      fn stop() {
        invoke(controller, "abort", [])
      }
      let listener = listen_cancel(cancel, stop)
      defer dispose(listener)
      if flag(cancel, "isCancellationRequested") {
        stop()
      }
      fn update(item : @js.Value) {
        report_progress(
          progress,
          g(item, "completed").to_string() +
          "/" +
          g(item, "total").to_string() +
          " status checks",
        )
      }
      let args = self.status_args(active, token, undef())
      args.set_with_string(
        "entries",
        arr(array(selected).map(choice => g(choice, "entry"))),
      )
      args.set_with_string("now", g(self.options, "now"))
      args.set_with_string("signal", g(controller, "signal"))
      args.set_with_string("isCurrent", current)
      args.set_with_string("onProgress", update)
      collect_report(args)
    })
    guard generation == self.reporting && !aborted(controller) else { return }
    ensure()
    let suffix = s(format, "format")
    let content = if suffix == "json" {
      report_json(result)
    } else {
      report_csv(result)
    }
    let document = host_call(self.workspace, "openTextDocument", [
      obj({ "language": v("plaintext"), "content": v(content) }),
    ])
    guard current() && !aborted(controller) else { return }
    host_call(self.window, "showTextDocument", [
      document,
      obj({ "preview": v(false) }),
    ])
    |> ignore
    guard current() else { return }
    let summary = g(result, "summary")
    self.notify(
      "showInformationMessage",
      "Activity report: " +
      g(summary, "observed").to_string() +
      "/" +
      g(summary, "selected_attempts").to_string() +
      " statuses observed. Use Save As with ." +
      suffix +
      ". Missing usage is unknown; this is not an invoice. Review before sharing.",
    )
  } catch {
    error =>
      if generation == self.reporting && !aborted(controller) {
        raise error
      }
  }
}
