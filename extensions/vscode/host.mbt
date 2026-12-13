///|
priv struct Host {
  code : @js.Value
  options : @js.Value
  window : @js.Value
  workspace : @js.Value
  context : @js.Value
  journal : @js.Value
  changes : @js.Value
  prompts : @js.Value
  views : Map[String, String]
  drafts : Map[String, String]
  results : Map[String, @js.Value]
  reviews : Map[String, @js.Value]
  edits : Map[String, String]
  mut active : Bool
  mut index : Int32
  mut asking : Bool
  mut editing : Bool
  mut checking : Int32
  mut cancelling : Bool
  mut cancel_generation : Int32
  mut reporting : Int32
  mut report_controller : @js.Value
}

///|
fn emitter(code : @js.Value) -> @js.Value {
  let ctor = g(code, "EventEmitter")
  ctor.new(FixedArray::make(0, code))
}

///|
fn Host::uri(self : Host, name : String) -> @js.Value {
  call(g(self.code, "Uri"), "parse", [v(name)])
}

///|
fn doc_uri(document : @js.Value) -> String {
  let uri = g(document, "uri")
  if exists(uri) {
    uri.to_string()
  } else {
    ""
  }
}

///|
fn Host::subscribe(self : Host, item : @js.Value) -> Unit {
  invoke(g(self.context, "subscriptions"), "push", [item])
}

///|
fn Host::provider(
  self : Host,
  scheme : String,
  content : Map[String, String],
  expired : String,
  changes? : @js.Value,
) -> Unit {
  let provider = obj({
    "provideTextDocumentContent": v((uri : @js.Value) => {
      content.get(uri.to_string()).unwrap_or(expired)
    }),
  })
  if changes is Some(events) {
    self.subscribe(events)
    provider.set_with_string("onDidChange", g(events, "event"))
  }
  self.subscribe(
    call(self.workspace, "registerTextDocumentContentProvider", [
      v(scheme),
      provider,
    ]),
  )
}

///|
fn Host::command(self : Host, name : String, work : async () -> Unit) -> Unit {
  fn run() -> @js.Value {
    promise(() => {
      work() catch {
        err => {
          let reason = if err is ClientError(message) {
            message
          } else if name
            is ("reviewSelectionReplacement" | "applyReviewedReplacement") {
            "The local replacement could not be completed."
          } else {
            "The LunaNexa operation failed."
          }
          self.notify("showErrorMessage", reason)
        }
      }
      undef()
    })
  }
  self.subscribe(
    call(g(self.code, "commands"), "registerCommand", [
      v("lunanexa." + name),
      v(run),
    ]),
  )
}

///|
async fn Host::notify(self : Host, key : String, message : String) -> Unit {
  host_call(self.window, key, [v(message)]) |> ignore
}

///|
async fn Host::confirm(
  self : Host,
  message : String,
  detail : String,
  action : String,
) -> Bool {
  str(
    host_call(self.window, "showWarningMessage", [
      v(message),
      obj({ "modal": v(true), "detail": v(detail) }),
      v(action),
    ]),
  ) ==
  action
}

///|
async fn Host::show(
  self : Host,
  input : @js.Value,
  preview~ : Bool = true,
) -> @js.Value {
  let document = host_call(self.workspace, "openTextDocument", [input])
  host_call(self.window, "showTextDocument", [
    document,
    obj({ "preview": v(preview) }),
  ])
  |> ignore
  document
}

///|
async fn Host::plain(self : Host, text : String) -> @js.Value {
  self.show(obj({ "language": v("plaintext"), "content": v(text) }))
}

///|
fn Host::deactivate(self : Host) -> Unit {
  self.active = false
  self.checking += 1
  self.reporting += 1
  self.cancel_generation += 1
  if exists(self.report_controller) {
    invoke(self.report_controller, "abort", [])
  }
  let keys = self.drafts.keys().to_array()
  self.drafts.clear()
  for key in keys {
    invoke(self.prompts, "fire", [self.uri(key)])
  }
  self.results.clear()
  self.reviews.clear()
  self.edits.clear()
  self.views.clear()
}

///|
fn start(code : @js.Value, options : @js.Value, context : @js.Value) -> Host {
  let host : Host = {
    code,
    options,
    context,
    window: g(code, "window"),
    workspace: g(code, "workspace"),
    journal: history(g(context, "globalState")),
    changes: emitter(code),
    prompts: emitter(code),
    views: Map([]),
    drafts: Map([]),
    results: Map([]),
    reviews: Map([]),
    edits: Map([]),
    active: true,
    index: 0,
    asking: false,
    editing: false,
    checking: 0,
    cancelling: false,
    cancel_generation: 0,
    reporting: 0,
    report_controller: undef(),
  }
  host.provider(
    "lunanexa-replacement",
    host.edits,
    "This replacement review is no longer available.",
  )
  host.provider(
    "lunanexa-prompt",
    host.drafts,
    "This prompt review is closed. Select source text and run Ask About Selected Text again.",
    changes=host.prompts,
  )
  host.provider(
    "lunanexa-result",
    host.views,
    "This LunaNexa preview is no longer available.",
    changes=host.changes,
  )
  fn close(document : @js.Value) {
    let key = doc_uri(document)
    host.views.remove(key)
    host.drafts.remove(key)
    if host.results.contains(key) {
      host.forget(key)
    }
    host.reviews.remove(key)
    host.edits.remove(key)
  }
  host.subscribe(call(host.workspace, "onDidCloseTextDocument", [v(close)]))
  host.command("configureToken", () => host.configure(host.base()) |> ignore)
  host.command("openWorkbench", () => {
    let url = secure_url(host.setting("workbenchUrl", v("")), "Workbench URL")
    host_call(g(code, "env"), "openExternal", [host.uri(url.to_string())])
    |> ignore
  })
  host.command("reviewSelectionReplacement", () => host.replace(false))
  host.command("applyReviewedReplacement", () => host.replace(true))
  host.command("askSelection", () => host.send(false, true))
  host.command("sendSelection", () => host.send(false, false))
  host.command("streamSelection", () => host.send(true, false))
  host.command("checkRequestOutcome", () => host.check_request())
  host.command("cancelRecordedRequest", () => host.cancel_recorded())
  host.command("exportActivityReport", () => host.report())
  host
}
