///|
using @testkit {
  type V,
  scenario,
  scenario_async,
  get,
  obj,
  v,
  expect,
  includes,
  read,
  parse,
  stringify,
  context,
  execute,
  throws,
  book,
  manifest,
  evidence,
  observed,
  diagnostics,
}

///|
let core : String = read("admin-report.js")

///|
let frontend : String = read("admin.js")

///|
let html : String = read("admin.html")

///|
let created : Double = observed + 60000.0

///|
fn payload(overrides~ : Array[(String, V)] = []) -> V {
  let snapshots = parse(
    (
      #|{"health":{"ok":true,"value":{"status":"ok"}},
      #|"alerts":{"ok":true,"value":[{"lifecycle":"Unread","event":{"code":"NodeUnreachable","severity":"Critical","parameters":{"node_ref":"private-node"}}}]},
      #|"nodes":{"ok":true,"value":[{"state":"Active","node_id":"private-node"}]},
      #|"leases":{"ok":true,"value":[]},
      #|"recovery":{"ok":true,"value":{"actions":[{"private_assignment":"not-exported"}]}}}
    ),
  )
  for (key, value) in overrides {
    snapshots.set_with_string(key, value)
  }
  let projection = diagnostics(
    obj([
      ("book", book),
      ("evidence", evidence),
      ("manifest", manifest),
      ("now", v(observed)),
      ("snapshots", snapshots),
    ]),
  )
  obj([
    ("ok", v(true)),
    ("category", v("overview")),
    ("correlation_receipt", v("guide-test-receipt")),
    ("diagnostics", projection),
  ])
}

///|
fn build(source : V, selected : FixedArray[String]) -> V {
  let sandbox = context(obj([("TextEncoder", @web.global("TextEncoder"))]))
  execute(core, sandbox) |> ignore
  @web.call(get(sandbox, "LunaNexaDiagnosticReport"), "build", [
    source,
    v(selected),
    v(created),
  ])
}

///|
fn report(source : V, selected : FixedArray[String]) -> V {
  parse(@web.text(build(source, selected), "content"))
}
