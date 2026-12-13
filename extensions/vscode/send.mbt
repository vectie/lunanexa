///|
fn nonempty(text : String, fallback : String) -> String {
  if text == "" {
    fallback
  } else {
    text
  }
}

///|
fn instant(options : @js.Value) -> @js.Value {
  let source = g(options, "now")
  if exists(source) {
    apply(source, [])
  } else {
    call(global("Date"), "now", [])
  }
}

///|
async fn unary(
  args : @js.Value,
  url : @js.Value,
  discovery : Bool,
) -> @js.Value {
  let controller = create("AbortController", [])
  let timer = deadline(controller, g(args, "timeoutMs").cast())
  defer @web.clear(Some(timer))
  try {
    let response = if discovery {
      fetch(args, url, controller)
    } else {
      fetch(args, url, controller, body=json(g(args, "envelope")))
    }
    let body = bounded_json(response)
    if !flag(response, "ok") {
      let details = if exists(g(body, "error")) {
        g(body, "error")
      } else {
        body
      }
      let code = nonempty(
        public_text(g(details, "code"), 80),
        "HTTP " + g(response, "status").to_string(),
      )
      let message = nonempty(
        public_text(g(details, "message"), 400),
        if discovery {
          "Workspace authority was rejected."
        } else {
          "Request rejected."
        },
      )
      let receipt = public_text(g(details, "correlation_receipt"), 256)
      raise ClientError(
        code +
        ": " +
        message +
        (if discovery || receipt == "" { "" } else { " Receipt: " + receipt }),
      )
    }
    body
  } catch {
    ClientError(message) => raise ClientError(message)
    _ =>
      if aborted(controller) {
        raise ClientError(
          if discovery {
            "Workspace discovery reached its local deadline."
          } else {
            "The LunaNexa request reached its local deadline."
          },
        )
      } else {
        raise ClientError(
          if discovery {
            "Workspace authority could not be loaded."
          } else {
            "The LunaNexa request could not be completed."
          },
        )
      }
  }
}

///|
fn lease_limits(response : @js.Value) -> (String, Int32, Int32) raise {
  let lease = g(response, "active_lease")
  if flag(response, "authorized") {
    for limit in array(g(g(lease, "limits"), "capabilities")) {
      if s(limit, "capability") == "TextGenerate" {
        let input = bounded(
          g(limit, "max_input_units_per_request"),
          1,
          10000000,
          "Workspace input limit",
        )
        let output = bounded(
          g(limit, "max_output_units_per_request"),
          1,
          1000000,
          "Workspace output limit",
        )
        return (
          identifier(g(lease, "tenant_ref"), "Authorized tenant reference"),
          input,
          output,
        )
      }
    }
  }
  raise ClientError("An active text-generation workspace lease is required.")
}

///|
fn result_text(response : @js.Value) -> String {
  let state = nonempty(public_text(g(response, "state"), 40), "Unknown")
  let receipt = nonempty(
    public_text(g(response, "audit_receipt"), 512),
    "Unavailable",
  )
  let result = normalized(response, MAX_DISPLAY)
  let error = g(response, "error")
  let code = clip(s(error, "code"), 80)
  let message = clip(s(error, "message"), 500)
  let failed = code != "" || message != ""
  let output = if failed {
    nonempty(code, "Request failed") +
    ": " +
    nonempty(message, "No public error details returned.")
  } else {
    nonempty(s(result, "text"), "No text output returned.")
  }
  "LunaNexa result\n\nState: \{state}\nAudit receipt: \{receipt}\nOutput bounded to: \{MAX_DISPLAY} characters\n\nNormalized text output\n\n" +
  output +
  (if !failed && flag(result, "truncated") {
    "\n\nOutput was truncated locally."
  } else {
    ""
  })
}

///|
fn stream_text(snapshot : @js.Value) -> String {
  let lines = [
    "LunaNexa streaming result",
    "",
    "State: " + s(snapshot, "state"),
    "Audit receipt: " + nonempty(s(snapshot, "receipt"), "Not yet available"),
  ]
  let cancel = g(snapshot, "cancellation")
  let complete = flag(snapshot, "complete")
  if s(snapshot, "error") != "" {
    lines.push("Public error: " + s(snapshot, "error"))
  }
  if exists(cancel) {
    lines.push(
      "Cancellation: " +
      (if complete {
        "Cancellation was requested; the terminal outcome is shown above."
      } else {
        s(cancel, "message")
      }),
    )
  }
  if s(cancel, "receipt") != "" {
    lines.push("Cancellation receipt: " + s(cancel, "receipt"))
  }
  lines.push(
    if complete {
      "A canonical terminal event was received."
    } else {
      "Received text is incomplete until a canonical terminal event arrives."
    },
  )
  lines.append([
    "Output bounded to: \{MAX_DISPLAY} characters",
    "",
    "Normalized text output",
    "",
    s(snapshot, "text"),
  ])
  if flag(snapshot, "truncated") {
    lines.append(["", "Output was truncated locally."])
  }
  lines.join("\n")
}

///|
async fn Host::progress(
  self : Host,
  title : String,
  task : async (@js.Value, @js.Value) -> @js.Value,
) -> @js.Value {
  let mut failure : Error? = None
  fn run(progress : @js.Value, token : @js.Value) -> @js.Value {
    promise(() => {
      task(progress, token) catch {
        error => {
          failure = Some(error)
          undef()
        }
      }
    })
  }
  let options = obj({
    "location": g(g(self.code, "ProgressLocation"), "Notification"),
    "title": v(title),
    "cancellable": v(true),
  })
  let value = host_call(self.window, "withProgress", [options, v(run)])
  if failure is Some(error) {
    raise error
  }
  value
}

///|
fn listen_cancel(token : @js.Value, action : () -> Unit) -> @js.Value {
  if exists(g(token, "onCancellationRequested")) {
    call(token, "onCancellationRequested", [v(action)])
  } else {
    undef()
  }
}

///|
fn dispose(listener : @js.Value) -> Unit {
  if exists(listener) {
    invoke(listener, "dispose", [])
  }
}

///|
fn report_progress(progress : @js.Value, text : String) -> Unit {
  if exists(g(progress, "report")) {
    invoke(progress, "report", [obj({ "message": v(text) })])
  }
}

///|
async fn Host::dispatch(
  self : Host,
  args : @js.Value,
  entry : @js.Value,
  validate : () -> Unit raise,
  on_cancel : (@js.Value) -> Unit,
) -> @js.Value {
  let streaming = s(entry, "mode") == "stream"
  let title = if streaming {
    "Streaming selected text from LunaNexa"
  } else {
    "Sending selected text to LunaNexa"
  }
  self.progress(title, (progress, token) => {
    let mut sent = false
    let mut cancelled = false
    fn status(item : @js.Value) {
      report_progress(progress, s(item, "message"))
      on_cancel(item)
    }
    let cancel = cancellation(
      merge(
        args,
        obj({
          "workloadId": g(entry, "workloadId"),
          "onStatus": v(status),
          "timeoutMs": v(10000),
        }),
      ),
    )
    defer invoke(cancel, "finish", [])
    let listener = listen_cancel(token, () => {
      if sent {
        invoke(cancel, "request", [])
      } else {
        cancelled = true
      }
    })
    defer dispose(listener)
    fn ready() -> Unit raise {
      if cancelled || flag(token, "isCancellationRequested") {
        raise ClientError(
          "Request cancelled before submission. No workload was sent.",
        )
      }
      validate()
    }
    ready()
    let _ = host_call(self.journal, "record", [entry]) catch {
      _ =>
        raise ClientError(
          "Request recovery metadata could not be saved. No workload was submitted.",
        )
    }
    ready()
    sent = true
    if streaming {
      invoke_stream(args)
    } else {
      unary(args, g(args, "endpoint"), false)
    }
  })
}

///|
async fn Host::send(self : Host, streaming : Bool, ask : Bool) -> Unit {
  let editor = g(self.window, "activeTextEditor")
  let range = g(editor, "selection")
  guard exists(range) && !flag(range, "isEmpty") else {
    return self.notify(
      "showWarningMessage", "Select the exact text to send to LunaNexa, then run this command again.",
    )
  }
  let selected = str(call(g(editor, "document"), "getText", [range]))
  let source = if streaming { undef() } else { capture(editor, selected) }
  guard payload_size(selected) <= MAX_RESPONSE else {
    raise ClientError(
      "The selected text exceeds LunaNexa's 1 MiB canonical payload limit.",
    )
  }
  let base = self.base()
  let subject = self.subject()
  let model = identifier(self.setting("modelAlias", v("")), "Model alias")
  let seconds = bounded(
    self.setting("deadlineSeconds", v(60)),
    5,
    3600,
    "Deadline",
  )
  let output = bounded(
    self.setting("maxOutputUnits", v(512)),
    1,
    8192,
    "Maximum output units",
  )
  fn validate() -> Unit raise {
    if !ask {
      return
    }
    guard self.active && fresh(source) else {
      raise ClientError(
        "The selected source changed or closed. Select its current text and start a new question.",
      )
    }
    guard self.base().to_string() == base.to_string() &&
      self.subject() == subject &&
      str(self.setting("modelAlias", v(""))) == model &&
      same(self.setting("deadlineSeconds", v(60)), v(seconds)) &&
      same(self.setting("maxOutputUnits", v(512)), v(output)) else {
      raise ClientError(
        "LunaNexa request settings changed. Start a new question to review the current destination and limits.",
      )
    }
  }
  let text = if ask {
    guard self.question(
        source,
        base.to_string(),
        model,
        seconds,
        output,
        validate,
      )
      is Some(prompt) else {
      return
    }
    prompt
  } else {
    selected
  }
  let size = payload_size(text)
  let token = self.token(base)
  guard token != "" else { return }
  validate()
  let timeout = seconds * 1000
  let args = obj({
    "base": base,
    "subjectRef": v(subject),
    "token": v(token),
    "timeoutMs": v(timeout),
    "fetchImpl": g(self.options, "fetchImpl"),
  })
  let (tenant, max_in, max_out) = lease_limits(
    unary(args, endpoint(base, "/v1/workspace/self"), true),
  )
  validate()
  guard size <= max_in else {
    raise ClientError(
      "The selected text exceeds the active workspace lease input limit.",
    )
  }
  let started = instant(self.options)
  let make_id = g(self.options, "makeId")
  let suffix = str(
    if exists(make_id) {
      apply(make_id, [])
    } else {
      call(@js.require("node:crypto"), "randomUUID", [])
    },
  )
  let workload = "vscode-" + suffix
  let envelope = obj({
    "version": v("lunanexa.v1"),
    "idempotency_key": v(workload),
    "workload_id": v(workload),
    "tenant_ref": v(tenant),
    "credential_scope": v("inference"),
    "capability": v("TextGenerate"),
    "model_selector": v(model),
    "payload": obj({ "input": v(text) }),
    "data_policy": obj({
      "classification": v("Confidential"),
      "retention": v("Ephemeral"),
      "allow_cache": v(false),
      "allow_training_reuse": v(false),
    }),
    "deadline_unix_ms": v(v(n(started) + timeout.to_double()).to_string()),
    "priority": v("Interactive"),
    "latency_class": v("Realtime"),
    "resource_ceiling": obj({
      "max_input_units": v(size),
      "max_output_units": v(Int32::min(output, max_out)),
      "max_runtime_ms": v(timeout.to_string()),
      "max_accelerator_memory_mib": v(8192),
    }),
    "stream": v(false),
    "output_format": v("text"),
    "trace_token": v("vscode:" + suffix),
  })
  args.set_with_string("envelope", envelope)
  args.set_with_string(
    "endpoint",
    endpoint(
      base,
      if streaming {
        "/v1/workloads:stream"
      } else {
        "/v1/workloads"
      },
    ),
  )
  let entry = obj({
    "baseUrl": v(base.to_string()),
    "subjectRef": v(subject),
    "workloadId": v(workload),
    "createdAt": started,
    "mode": v(if streaming { "stream" } else { "unary" }),
  })
  if streaming {
    let uri = self.uri("lunanexa-result:/" + workload + ".txt")
    let key = uri.to_string()
    let mut snapshot = obj({
      "state": v("Streaming"),
      "text": v(""),
      "receipt": v(""),
      "truncated": v(false),
      "complete": v(false),
    })
    fn update(value : @js.Value) {
      snapshot = merge(snapshot, value)
      if self.views.contains(key) {
        self.views[key] = stream_text(snapshot)
        invoke(self.changes, "fire", [uri])
      }
    }
    self.views[key] = stream_text(snapshot)
    self.show(uri) |> ignore
    args.set_with_string("onUpdate", update)
    errdefer update(obj({ "state": v("Interrupted"), "complete": v(false) }))
    let _ = self.dispatch(args, entry, validate, item => {
      update(obj({ "cancellation": item }))
    })
  } else {
    let response = self.dispatch(args, entry, validate, _ => ())
    guard exists(response) && response.is_object() else {
      raise ClientError("LunaNexa returned an invalid canonical response.")
    }
    canonical(response, workload) |> ignore
    let doc = self.plain(result_text(response))
    self.remember(doc, source, response)
  }
}
