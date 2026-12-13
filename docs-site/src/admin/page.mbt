///|
priv struct State {
  mut locale : String
  mut pending : Bool
  mut payload : @js.Value?
  mut report : @js.Value?
}

///|
let state : State = {
  locale: "en",
  pending: false,
  payload: None,
  report: None,
}

///|
let doc : @js.Value = @web.global("document")

///|
let root : @js.Value = @web.get(doc, "documentElement")

///|
let enabled : Bool = @web.text(
    @web.get(root, "dataset"),
    "coursebookDiagnostics",
  ) ==
  "enabled"

///|
fn field(key : String) -> @js.Value {
  @web.query("[data-\{key}]")
}

///|
fn put(key : String, text : String) -> Unit {
  field(key).set_with_string("textContent", text)
}

///|
fn hide(key : String, hidden : Bool) -> Unit {
  field(key).set_with_string("hidden", hidden)
}

///|
fn disable(key : String, disabled : Bool) -> Unit {
  field(key).set_with_string("disabled", disabled)
}

///|
fn clear(key : String) -> @js.Value {
  let n = field(key)
  while @web.exists(@web.get(n, "firstChild")) {
    @web.invoke(@web.get(n, "firstChild"), "remove", [])
  }
  n
}

///|
fn text(v : @js.Value, key : String) -> String {
  let s = @web.get(v, key)
  if @web.exists(s) {
    s.to_string()
  } else {
    ""
  }
}

///|
fn rows(v : @js.Value, key : String) -> Array[@js.Value] {
  let xs = @web.get(v, key)
  guard (@web.global("Array").apply_with_string("isArray", [xs]) : Bool) else {
    return []
  }
  Array::makei(xs.get_with_string("length"), i => xs.get_with_index(i))
}

///|
fn translation(key : String) -> String {
  if state.locale == "zh-CN" && chinese.get(key) is Some(value) {
    return value
  }
  english.get(key).unwrap_or(key)
}

///|
fn format(key : String, value : String) -> String {
  translation(key)
  .replace(old="{value}", new=value)
  .replace(old="{count}", new=value)
}

///|
fn element(
  tag : String,
  class_name~ : String = "",
  content~ : String = "",
  attrs~ : Array[(String, String)] = [],
) -> @js.Value {
  let node = @web.call(doc, "createElement", [@web.value(tag)])
  if class_name != "" {
    node.set_with_string("className", class_name)
  }
  if content != "" {
    node.set_with_string("textContent", content)
  }
  for (key, value) in attrs {
    @web.attr(node, key, value)
  }
  node
}

///|
fn append(parent : @js.Value, children : FixedArray[@js.Value]) -> Unit {
  @web.invoke(parent, "append", children)
}

///|
fn status(value : String) -> String {
  let zh = state.locale == "zh-CN"
  match value {
    "healthy" => if zh { "健康" } else { "Healthy" }
    "degraded" => if zh { "降级" } else { "Degraded" }
    "unavailable" => if zh { "不可用" } else { "Unavailable" }
    "stale" => if zh { "已过期" } else { "Stale" }
    "disabled" => if zh { "未启用" } else { "Disabled" }
    _ => value
  }
}

///|
fn runbook(item : @js.Value) -> @js.Value {
  let page_id = text(item, "runbook_page_id")
  let advanced = if page_id == "source-ledger" { "&view=advanced" } else { "" }
  let encoded : String = @web.global("encodeURIComponent").apply([page_id])
  element("a", content=translation("runbook"), attrs=[
    ("href", "./?page=\{encoded}\{advanced}"),
  ])
}

///|
fn chrome() -> Unit {
  root.set_with_string("lang", state.locale)
  doc.set_with_string(
    "title",
    "能源谷“创未来”生态街区 · " + translation("title"),
  )
  put("language-label", translation("language"))
  put(
    "coursebook-link",
    translation(if enabled { "coursebook" } else { "back_to_guide" }),
  )
  put("title", translation("title"))
  if !enabled {
    return put("diagnostics-unavailable", translation("site_disabled"))
  }
  for key in ["kicker", "summary", "boundary", "loading"] {
    put(key, translation(key))
  }
  put(
    "refresh-label",
    translation(if state.pending { "refreshing" } else { "refresh" }),
  )
  put("error-title", translation("unavailable"))
  put("error-message", translation("unavailable_detail"))
  for (name, key) in headings {
    put(name, translation(key))
  }
}

///|
fn discard() -> Unit {
  state.report = None
  put("report-content", "")
  hide("report-preview", true)
  disable("report-download", true)
  put("report-status", "")
}

///|
fn review() -> Unit {
  discard()
  guard !state.pending && state.payload is Some(payload) else { return }
  let selected = @web.list("[data-report-section]")
    .filter(n => @web.flag(n, "checked"))
    .map(n => @web.text(@web.get(n, "dataset"), "reportSection"))
  if selected.is_empty() {
    return put("report-status", translation("report_choose"))
  }
  let report : @js.Value = @js.Error_::wrap(() => {
    @web.call(@web.global("LunaNexaDiagnosticReport"), "build", [
      payload,
      @web.value(FixedArray::makei(selected.length(), i => selected[i])),
    ])
  }) catch {
    _ => return put("report-status", translation("report_failed"))
  }
  state.report = Some(report)
  put("report-content", text(report, "content"))
  hide("report-preview", false)
  disable("report-download", false)
  @web.invoke(field("report-content"), "focus", [])
}

///|
fn focus_review() -> Unit {
  @web.invoke(field("report-review"), "focus", [])
}

///|
fn download() -> Unit {
  guard !state.pending &&
    state.payload is Some(_) &&
    state.report is Some(report) else {
    return
  }
  let mut anchor : @js.Value? = None
  let mut revoke : @js.Value? = None
  defer {
    if anchor is Some(link) {
      @web.invoke(link, "remove", [])
    }
    if revoke is Some(url) {
      @web.timer(1000, () => {
        @web.invoke(@web.global("URL"), "revokeObjectURL", [url])
      })
      |> ignore
    }
    focus_review()
  }
  let _ : @js.Value = @js.Error_::wrap(() => {
    let options = @js.Object::new()
    options["type"] = "application/json;charset=utf-8"
    let chunks : FixedArray[String] = [text(report, "content")]
    let blob : @js.Value = @web.global("Blob").new([
      @web.value(chunks),
      options.to_value(),
    ])
    let url = @web.call(@web.global("URL"), "createObjectURL", [blob])
    revoke = Some(url)
    let link = element("a", attrs=[
      ("href", url.to_string()),
      ("download", text(report, "filename")),
    ])
    anchor = Some(link)
    link.set_with_string("hidden", true)
    append(@web.get(doc, "body"), [link])
    @web.call(link, "click", [])
  }) catch {
    _ => {
      discard()
      return put("report-status", translation("report_failed"))
    }
  }
  discard()
  put("report-status", translation("report_requested"))
}

///|
fn render_states(
  parent : @js.Value,
  title : String,
  summary : @js.Value,
) -> Unit {
  let section = element("section", class_name="state-summary")
  let heading = element("div", class_name="state-heading")
  let key = if @web.flag(summary, "truncated") { "truncated" } else { "total" }
  append(heading, [
    element("strong", content=title),
    element("span", content=format(key, text(summary, "total"))),
  ])
  let chips = element("div", class_name="chips")
  let states = rows(summary, "by_state")
  for row in states {
    append(chips, [
      element("span", content=text(row, "code") + " " + text(row, "count")),
    ])
  }
  if states.is_empty() {
    append(chips, [element("span", content=translation("none"))])
  }
  append(section, [heading, chips])
  append(parent, [section])
}

///|
fn render_skill(skill : @js.Value) -> @js.Value {
  let card = element("article", class_name="skill-card")
  let header = element("header")
  let identity = element("div")
  append(identity, [
    element("strong", content=text(skill, "name")),
    element(
      "small",
      content=text(skill, "id") + " · " + text(skill, "version"),
    ),
  ])
  let active = translation(
    if @web.flag(skill, "enabled") {
      "enabled"
    } else {
      "disabled"
    },
  )
  append(header, [
    identity,
    element("span", content=active, attrs=[
      ("data-health", text(skill, "health")),
    ]),
  ])
  let details = element("dl")
  for
    (label, key) in [
      ("required", "required_evidence"),
      ("tools", "allowed_tools"),
      ("data", "allowed_data"),
    ] {
    let values = rows(skill, key).map(v => v.to_string()).join(", ")
    append(details, [
      element("dt", content=translation(label)),
      element(
        "dd",
        content=if values == "" { translation("none") } else { values },
      ),
    ])
  }
  append(card, [header, details])
  let missing = rows(skill, "missing_evidence")
  if !missing.is_empty() {
    append(card, [
      element(
        "p",
        class_name="missing",
        content=format("missing", missing.map(v => v.to_string()).join(", ")),
      ),
    ])
  }
  append(card, [runbook(skill)])
  card
}

///|
fn render(payload : @js.Value) -> Unit {
  let v = @web.get(payload, "diagnostics")
  hide("dashboard", false)
  hide("error", true)
  hide("loading", true)
  let health = text(@web.get(v, "adapter"), "health")
  put("adapter-health", status(health))
  @web.get(field("adapter-health"), "dataset").set_with_string("health", health)
  put(
    "correlation",
    format("correlation", text(payload, "correlation_receipt")),
  )
  let active = @web.get(v, "active_alerts")
  put("alert-count", text(active, "total"))
  put("critical-count", format("critical", text(active, "critical")))
  let pending = text(@web.get(v, "reconciliation"), "pending_actions")
  put("backlog-count", pending)
  put("backlog-detail", format("actions", pending))
  let knowledge = @web.get(v, "knowledge")
  put("revision", text(knowledge, "revision"))
  let index = text(knowledge, "last_successful_index_build")
  put(
    "index-build",
    format("index_build", if index == "" { "—" } else { index }),
  )
  let components = clear("components")
  for item in rows(v, "components") {
    let card = element("article", class_name="component")
    let value = text(item, "health")
    append(card, [
      element("strong", content=text(item, "code")),
      element("span", content=status(value), attrs=[("data-health", value)]),
      runbook(item),
    ])
    append(components, [card])
  }
  let cluster = clear("cluster")
  render_states(cluster, translation("nodes"), @web.get(v, "nodes"))
  render_states(cluster, translation("leases"), @web.get(v, "exclusive_leases"))
  let alerts = clear("alert-codes")
  let codes = rows(active, "by_code")
  if codes.is_empty() {
    append(alerts, [
      element("p", class_name="empty", content=translation("no_alerts")),
    ])
  }
  for alert in codes {
    let row = element("div", class_name="alert-row")
    append(row, [
      element("strong", content=text(alert, "code")),
      element("span", content=text(alert, "count")),
      runbook(alert),
    ])
    append(alerts, [row])
  }
  let skills = clear("skills")
  for skill in rows(v, "skills") {
    append(skills, [render_skill(skill)])
  }
  let missing = clear("missing-evidence")
  let items = rows(v, "missing_evidence")
  if items.is_empty() {
    append(missing, [
      element("p", class_name="empty", content=translation("no_missing")),
    ])
  } else {
    let list = element("ul")
    for item in items {
      append(list, [element("li", content=item.to_string())])
    }
    append(missing, [list])
  }
}
