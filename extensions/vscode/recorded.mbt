///|
fn terminal(state : String) -> Bool {
  state is ("Succeeded" | "Failed" | "Cancelled" | "Rejected")
}

///|
fn Host::binding(self : Host) -> @js.Value raise {
  binding(self.base(), self.subject())
}

///|
async fn Host::choices(
  self : Host,
  active : @js.Value,
  detail : String,
) -> Array[@js.Value] {
  let entries = array(
    call(self.journal, "list", [g(active, "baseUrl"), g(active, "subjectRef")]),
  )
  if entries.is_empty() {
    self.notify(
      "showInformationMessage", "No recorded LunaNexa requests for this API base and workspace subject.",
    )
  }
  entries.map(entry => {
    obj({
      "label": v(time_label(g(entry, "createdAt")) + " · " + s(entry, "mode")),
      "description": g(entry, "workloadId"),
      "detail": v(detail),
      "entry": entry,
    })
  })
}

///|
fn Host::status_args(
  self : Host,
  active : @js.Value,
  token : String,
  entry : @js.Value,
) -> @js.Value {
  obj({
    "entry": entry,
    "base": g(active, "baseUrl"),
    "subjectRef": g(active, "subjectRef"),
    "token": v(token),
    "fetchImpl": g(self.options, "fetchImpl"),
    "workloadId": g(entry, "workloadId"),
  })
}

///|
async fn Host::check_request(self : Host) -> Unit {
  self.checking += 1
  let current = self.checking
  try {
    let active = self.binding()
    let choices = self.choices(
      active, "Inspect status and receipt only; generated output is not recovered.",
    )
    if choices.is_empty() {
      return
    }
    let choice = host_call(self.window, "showQuickPick", [
      arr(choices),
      obj({
        "title": v("Check a LunaNexa request outcome"),
        "placeHolder": v("Choose a recorded request attempt"),
      }),
    ])
    guard current == self.checking && choices.any(item => same(choice, item)) else {
      return
    }
    guard belongs(active, self.binding()) else {
      raise ClientError(
        "API base or workspace subject changed. Choose the request again in its original context.",
      )
    }
    let token = self.token(g(active, "baseUrl"))
    guard current == self.checking && token != "" else { return }
    guard belongs(active, self.binding()) else {
      raise ClientError(
        "API base or workspace subject changed. The status check was not sent.",
      )
    }
    let entry = g(choice, "entry")
    let outcome = check_outcome(self.status_args(active, token, entry))
    guard current == self.checking else { return }
    guard belongs(active, self.binding()) else {
      raise ClientError(
        "API base or workspace subject changed. The previous context's result was not displayed.",
      )
    }
    let uri = self.uri(
      "lunanexa-result:/status/" +
      s(entry, "workloadId") +
      "-" +
      current.to_string() +
      ".txt",
    )
    self.views[uri.to_string()] = outcome_preview(entry, outcome)
    let document = host_call(self.workspace, "openTextDocument", [uri])
    guard current == self.checking && belongs(active, self.binding()) else {
      self.views.remove(uri.to_string())
      return
    }
    host_call(self.window, "showTextDocument", [
      document,
      obj({ "preview": v(true) }),
    ])
    |> ignore
  } catch {
    error => if current == self.checking { raise error }
  }
}

///|
async fn Host::cancel_recorded(self : Host) -> Unit {
  if self.cancelling {
    return self.notify(
      "showInformationMessage", "A recorded-request cancellation is already in progress.",
    )
  }
  self.cancelling = true
  defer {
    self.cancelling = false
  }
  self.cancel_generation += 1
  let generation = self.cancel_generation
  try {
    let active = self.binding()
    fn ensure() -> Unit raise {
      guard generation == self.cancel_generation &&
        belongs(active, self.binding()) else {
        raise ClientError(
          "API base or workspace subject changed. Start cancellation again in its original context.",
        )
      }
    }
    let choices = self.choices(
      active, "Read current status before requesting cancellation.",
    )
    if choices.is_empty() {
      return
    }
    let selected = host_call(self.window, "showQuickPick", [
      arr(choices),
      obj({ "title": v("Cancel a recorded LunaNexa request") }),
    ])
    guard exists(selected) else { return }
    guard choices.any(item => same(selected, item)) else {
      raise ClientError("Choose a request from the current list.")
    }
    ensure()
    let token = self.token(g(active, "baseUrl"))
    guard token != "" else { return }
    ensure()
    let entry = g(selected, "entry")
    let args = self.status_args(active, token, entry)
    let id = s(entry, "workloadId")
    let outcome = check_outcome(args)
    ensure()
    guard flag(outcome, "found") else {
      return self.notify(
        "showWarningMessage", "This workload was not found. No cancellation was sent; its execution outcome remains unknown.",
      )
    }
    let state = s(outcome, "state")
    if terminal(state) {
      return self.notify(
        "showInformationMessage",
        "Workload \{id} is already \{state}. No cancellation was sent.",
      )
    }
    let base = s(active, "baseUrl")
    let subject = s(active, "subjectRef")
    guard self.confirm(
      "Cancel LunaNexa workload \{id}?",
      "API: \{base}\nSubject: \{subject}\nObserved state: \{state}\nThis can stop queued or running generation. An accepted request does not prove termination. Work may complete before cancellation arrives.",
      "Request cancellation",
    ) else {
      return
    }
    ensure()
    let cancel = cancellation(args)
    defer invoke(cancel, "finish", [])
    let receipt = host_call(cancel, "request", [])
    ensure()
    let latest = check_outcome(args) catch { _ => undef() }
    ensure()
    let lines = [
      "LunaNexa recorded-request cancellation",
      "",
      "Workload: " + id,
      "API base: " + base,
      "Subject: " + subject,
      "Cancellation request: " + s(receipt, "state"),
    ]
    if s(receipt, "receipt") != "" {
      lines.push("Cancellation receipt: " + s(receipt, "receipt"))
    }
    lines.append([
      s(receipt, "message"),
      "",
      if exists(latest) {
        outcome_preview(entry, latest)
      } else {
        "Follow-up status unavailable. The workload outcome remains unknown."
      },
      "",
      "Cancellation acceptance is not terminal execution evidence. Use Check Request Outcome for another explicit status read.",
      "No workload was resubmitted. No automatic retry or polling was started.",
    ])
    let document = host_call(self.workspace, "openTextDocument", [
      obj({ "language": v("plaintext"), "content": v(lines.join("\n")) }),
    ])
    ensure()
    host_call(self.window, "showTextDocument", [
      document,
      obj({ "preview": v(false) }),
    ])
    |> ignore
  } catch {
    error => if generation == self.cancel_generation { raise error }
  }
}
