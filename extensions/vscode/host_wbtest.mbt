///|
/// VS Code host contract fixture. No editor, secret storage or network access.
priv struct Fixture {
  host : Host
  commands : Map[String, @js.Value]
  values : @js.Value
  shown : Array[@js.Value]
  errors : Array[String]
  messages : Array[String]
  requests : Array[(String, @js.Value)]
  document : @js.Value
  stored : @js.Value
  editor : @js.Value
  controls : @js.Value
}

///|
fn fixture() -> Fixture raise {
  let commands : Map[String, @js.Value] = Map([])
  let values = obj({
    "apiBaseUrl": v(BASE),
    "subjectRef": v("subject-1"),
    "modelAlias": v("text.default"),
    "deadlineSeconds": v(60),
    "maxOutputUnits": v(512),
  })
  let shown : Array[@js.Value] = []
  let errors : Array[String] = []
  let messages : Array[String] = []
  let requests : Array[(String, @js.Value)] = []
  let stored = @js.Object::new().to_value()
  let controls = obj({
    "approve": v(true),
    "instruction": v("Explain this"),
    "text": v("only selected text"),
    "state": v("Succeeded"),
  })
  let document = obj({
    "uri": v("file:///private-path"),
    "version": v(1),
    "getText": v(() => g(controls, "text")),
  })
  let editor = obj({
    "document": document,
    "selection": obj({ "isEmpty": v(false) }),
  })
  let token_key = s(token_binding(v(BASE)), "secretKey")
  let storage = obj({
    "get": v((key : String) => g(stored, key)),
    "update": v((key : String, data : @js.Value) => {
      if flag(controls, "failStorage") {
        return call(global("Promise"), "reject", [v("private host failure")])
      }
      stored.set_with_string(key, data)
      undef()
    }),
  })
  let secrets = obj({
    "get": v((key : String) => {
      if key == token_key {
        v("fixture")
      } else {
        undef()
      }
    }),
  })
  let context = obj({
    "subscriptions": arr([]),
    "globalState": storage,
    "secrets": secrets,
  })
  let disposable = obj({
    "dispose": v(() => controls.set_with_string("disposed", true)),
  })
  fn register(name : String, callback : @js.Value) -> @js.Value {
    commands[name] = callback
    disposable
  }
  fn open_doc(input : @js.Value) -> @js.Value {
    if exists(g(input, "content")) {
      return merge(input, obj({ "uri": v("untitled:/fixture") }))
    }
    obj({ "uri": input })
  }
  fn display(doc : @js.Value) -> @js.Value {
    shown.push(doc)
    if same(document, doc) {
      editor
    } else {
      undef()
    }
  }
  fn progress(_opts : @js.Value, task : @js.Value) -> @js.Value {
    let cancel = obj({
      "isCancellationRequested": g(controls, "cancelled"),
      "onCancellationRequested": v((listener : @js.Value) => {
        controls.set_with_string("cancel", listener)
        disposable
      }),
    })
    apply(task, [@js.Object::new().to_value(), cancel])
  }
  fn warning(
    message : String,
    _options : @js.Value,
    action : @js.Value,
  ) -> @js.Value {
    messages.push(message)
    let hook = g(controls, "onWarning")
    if exists(hook) {
      apply(hook, [action]) |> ignore
    }
    if flag(controls, "approve") {
      action
    } else {
      undef()
    }
  }
  fn choose(items : @js.Value, opts : @js.Value) -> @js.Value {
    if flag(controls, "dismiss") {
      return undef()
    }
    if flag(opts, "canPickMany") {
      return items
    }
    let index = if flag(controls, "csv") &&
      s(opts, "title") == "Choose activity report format" {
      1
    } else {
      0
    }
    items.get_with_index(index)
  }
  let window = obj({
    "activeTextEditor": editor,
    "showTextDocument": v(display),
    "withProgress": v(progress),
    "showErrorMessage": v((text : String) => errors.push(text)),
    "showInformationMessage": v((text : String) => messages.push(text)),
    "showWarningMessage": v(warning),
    "showQuickPick": v(choose),
    "showInputBox": v(() => g(controls, "instruction")),
  })
  let config = obj({
    "get": v((key : String) => g(values, key)),
    "inspect": v(undef),
  })
  let workspace = obj({
    "getConfiguration": v(() => config),
    "openTextDocument": v(open_doc),
    "registerTextDocumentContentProvider": v(() => disposable),
    "onDidCloseTextDocument": v((callback : @js.Value) => {
      controls.set_with_string("close", callback)
      disposable
    }),
  })
  fn diff(_name : String, original : @js.Value, proposed : @js.Value) {
    controls.set_with_string("original", original)
    controls.set_with_string("proposed", proposed)
  }
  fn edit(build : @js.Value, options : @js.Value) -> Bool {
    if flag(controls, "failEdit") {
      return false
    }
    controls.set_with_string("undo", options)
    let builder = obj({
      "replace": v((range : @js.Value, text : String) => {
        controls.set_with_string("range", range)
        controls.set_with_string("replacement", text)
      }),
    })
    apply(build, [builder]) |> ignore
    true
  }
  editor.set_with_string("edit", edit)
  let code = obj({
    "window": window,
    "workspace": workspace,
    "EventEmitter": g(@js.require("node:events"), "EventEmitter"),
    "commands": obj({
      "registerCommand": v(register),
      "executeCommand": v(diff),
    }),
    "Uri": obj({ "parse": v((url : String) => v(url)) }),
    "ProgressLocation": obj({ "Notification": v(15) }),
  })
  fn send(url : @js.Value, init : @js.Value) -> @js.Value {
    let path = url.to_string()
    requests.push((path, init))
    let hook = g(controls, "onFetch")
    if exists(hook) {
      apply(hook, [v(path)]) |> ignore
    }
    if path.has_suffix("/self") {
      let capability = obj({
        "capability": v("TextGenerate"),
        "max_input_units_per_request": v(100000),
        "max_output_units_per_request": v(512),
      })
      let lease = obj({
        "tenant_ref": v("tenant-1"),
        "limits": obj({ "capabilities": arr([capability]) }),
      })
      return response(
        obj({
          "authorized": v(!flag(controls, "denied")),
          "active_lease": lease,
        }),
      )
    }
    if path.has_suffix(":stream") {
      return stream_response(
        event("Chunk", 1, "answer <img src=secret>") +
        (if flag(controls, "partial") { "" } else { event("Completed", 2, "") }),
      )
    }
    if path.has_suffix("/cancel") {
      return response(
        obj({
          "workload_id": v(ID),
          "accepted": v(true),
          "receipt": v("cancel-receipt"),
        }),
        status=202,
      )
    }
    if flag(controls, "missing") {
      return response(nil(), status=404)
    }
    let output = if exists(g(controls, "output")) {
      g(controls, "output")
    } else {
      v("answer")
    }
    response(
      merge(
        result(ID, s(controls, "state")),
        obj({
          "output": output,
          "usage": obj({
            "input_units": v("9223372036854775807"),
            "output_units": v(0),
          }),
        }),
      ),
    )
  }
  let options = obj({
    "fetchImpl": v(send),
    "now": v(() => 1000),
    "makeId": v(() => "test-1"),
  })
  let host = start(code, options, context)
  host.changes.set_with_string("fire", () => ())
  host.prompts.set_with_string("fire", () => ())
  {
    host,
    commands,
    values,
    shown,
    errors,
    messages,
    requests,
    document,
    stored,
    editor,
    controls,
  }
}

///|
async fn Fixture::run(self : Fixture, name : String) -> Unit {
  wait(() => apply(self.commands["lunanexa." + name], [])) |> ignore
}

///|
fn Fixture::focus(self : Fixture, doc : @js.Value) -> Unit {
  self.host.window.set_with_string("activeTextEditor", obj({ "document": doc }))
}

///|
async fn Fixture::record(self : Fixture) -> Unit {
  host_call(self.host.journal, "record", [entry(ID)]) |> ignore
}

///|
async test "registration and selected stream preserve confidential scoped payload" {
  let f = fixture()
  assert_eq(f.commands.length(), 10)
  f.run("streamSelection")
  assert_eq(f.errors.length(), 0)
  assert_eq(f.requests.length(), 2)
  let (url, init) = f.requests[1]
  assert_eq(url, BASE + "/v1/workloads:stream")
  let payload = parse(s(init, "body"))
  assert_eq(json(g(payload, "payload")), "{\"input\":\"only selected text\"}")
  assert_eq(s(payload, "tenant_ref"), "tenant-1")
  assert_eq(s(payload, "deadline_unix_ms"), "61000")
  assert_false(flag(g(payload, "data_policy"), "allow_training_reuse"))
  let view = f.host.views["lunanexa-result:/" + ID + ".txt"]
  for expected in ["State: Succeeded", "answer <img src=secret>", "audit-test"] {
    assert_true(view.contains(expected))
  }
  assert_eq(f.shown.length(), 1)
  let stored = json(f.stored)
  for forbidden in ["only selected", "answer", "fixture", "private-path"] {
    assert_false(stored.contains(forbidden))
  }
}

///|
async test "interruption retains partial text and closing a stream never reopens the preview" {
  for close in [false, true] {
    let f = fixture()
    f.controls.set_with_string("partial", true)
    if close {
      f.controls.set_with_string("onFetch", (path : String) => {
        if path.has_suffix(":stream") {
          apply(g(f.controls, "close"), [f.shown[0]]) |> ignore
        }
      })
    }
    f.run("streamSelection")
    assert_eq(f.shown.length(), 1)
    if close {
      assert_true(f.host.views.is_empty())
    } else {
      let text = f.host.views["lunanexa-result:/" + ID + ".txt"]
      assert_true(text.contains("Interrupted") && text.contains("incomplete"))
    }
  }
}

///|
async test "empty selection, denial, storage failure and early cancellation prevent dispatch" {
  for mode in ["empty", "denied", "failStorage", "cancelled"] {
    let f = fixture()
    if mode == "empty" {
      g(f.editor, "selection").set_with_string("isEmpty", true)
    } else {
      f.controls.set_with_string(mode, true)
    }
    f.run("sendSelection")
    assert_eq(f.requests.length(), if mode == "empty" { 0 } else { 1 })
    assert_eq(f.shown.length(), 0)
  }
}

///|
async test "reviewed questions quote source and erase the draft after review" {
  let f = fixture()
  f.run("askSelection")
  assert_eq(f.errors.length(), 0)
  assert_true(f.host.drafts.is_empty())
  let payload = parse(s(f.requests[1].1, "body"))
  assert_eq(
    s(g(payload, "payload"), "input"),
    selected_prompt(v("Explain this"), "only selected text"),
  )
  assert_false(json(payload).contains("private-path"))
}

///|
async test "question input, approval, current document and settings are all required" {
  for text in ["", "  ", "x".repeat(4097), "bad\u0000input"] {
    let f = fixture()
    f.controls.set_with_string("instruction", text)
    f.run("askSelection")
    assert_eq(f.requests.length(), 0)
  }
  for
    mode in [
      "dismiss", "source", "closed", "deactivate", "apiBaseUrl", "subjectRef", "modelAlias",
      "deadlineSeconds", "maxOutputUnits",
    ] {
    let f = fixture()
    f.controls.set_with_string("onWarning", () => {
      match mode {
        "dismiss" => f.controls.set_with_string("approve", false)
        "source" => f.document.set_with_string("version", 2)
        "closed" => f.document.set_with_string("isClosed", true)
        "deactivate" => f.host.deactivate()
        "apiBaseUrl" => f.values.set_with_string(mode, "https://other.example")
        _ => f.values.set_with_string(mode, "changed")
      }
    })
    f.run("askSelection")
    assert_eq(f.requests.length(), 0)
    assert_true(f.host.drafts.is_empty())
  }
}

///|
async test "an edit during lease discovery invalidates reviewed text" {
  let f = fixture()
  f.controls.set_with_string("onFetch", () => {
    f.document.set_with_string("version", 2)
  })
  f.run("askSelection")
  assert_eq(f.requests.length(), 1)
  assert_eq(f.errors.length(), 1)
}
