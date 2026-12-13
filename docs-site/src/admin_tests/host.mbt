///|
/// A local browser host. Selectors come from the packaged HTML rather than a
/// second hardcoded DOM. Requests, storage, and object URLs stay in memory.
priv struct Host {
  selectors : Map[String, V]
  sections : Array[V]
  downloads : Array[V]
  urls : Map[String, V]
  revocations : Array[String]
  timers : Array[V]
  writes : Array[(String, String)]
  body : V
  mut focused : V
  mut response : V
  mut calls : Int32
  mut refuse : Bool
}

///|
fn Host::field(self : Host, key : String) -> V {
  self.selectors["[data-" + key + "]"]
}

///|
fn Host::content(self : Host, key : String) -> String {
  @web.text(self.field(key), "textContent")
}

///|
fn trigger(node : V, event : String) -> V {
  let callback = get(node, "listeners." + event)
  if !@web.exists(callback) || (@web.flag(node, "disabled") && event == "click") {
    return @web.value(())
  }
  callback.apply([obj([("target", node)])])
}

///|
fn Host::click(self : Host, key : String) -> Unit {
  trigger(self.field(key), "click") |> ignore
}

///|
fn Host::choose(self : Host, keys : Array[String]) -> Unit {
  for section in self.sections {
    let key = @web.text(get(section, "dataset"), "reportSection")
    section.set_with_string("checked", keys.contains(key))
  }
  trigger(self.sections[0], "change") |> ignore
}

///|
fn Host::locale(self : Host, locale : String) -> Unit {
  self.field("locale").set_with_string("value", locale)
  trigger(self.field("locale"), "change") |> ignore
}

///|
fn Host::expire(self : Host) -> Unit {
  for timer in self.timers {
    let _ : V = timer.apply(([] : FixedArray[V]))
  }
}

///|
fn Host::element(self : Host, tag : String) -> V {
  let listeners = obj([])
  let attrs = obj([])
  let children = parse("[]")
  let node = obj([
    ("tagName", v(tag)),
    ("dataset", obj([])),
    ("children", children),
    ("attrs", attrs),
    ("listeners", listeners),
    ("textContent", v("")),
    ("hidden", v(false)),
    ("disabled", v(false)),
    ("checked", v(false)),
    (
      "setAttribute",
      v((key : String, value : V) => attrs.set_with_string(key, value)),
    ),
    (
      "addEventListener",
      v((event : String, callback : V) => {
        listeners.set_with_string(event, callback)
      }),
    ),
  ])
  node.set_with_string("focus", () => self.focused = node)
  node.set_with_string("append", (a : V, b : V, c : V) => {
    for child in [a, b, c] {
      if @web.exists(child) {
        child.set_with_string("parent", node)
        @web.invoke(children, "push", [child])
      }
    }
    node.set_with_string("firstChild", get(children, "0"))
  })
  node.set_with_string("remove", () => {
    let parent = get(node, "parent")
    if @web.exists(parent) {
      let siblings = get(parent, "children")
      let index = @web.call(siblings, "indexOf", [node])
      @web.invoke(siblings, "splice", [index, v(1)])
      parent.set_with_string("firstChild", get(siblings, "0"))
    }
  })
  node.set_with_string("click", () => {
    if tag == "a" {
      if self.refuse {
        abort("download refused")
      }
      attrs.set_with_string("blob", self.urls[@web.text(attrs, "href")])
      self.downloads.push(attrs)
    } else {
      trigger(node, "click") |> ignore
    }
  })
  node
}

///|
fn matches(source : String, pattern : String) -> Array[V] {
  let re : V = @web.global("RegExp").new([pattern, "gi"])
  let results : Array[V] = []
  while true {
    let row = @web.call(re, "exec", [v(source)])
    if row.is_null() {
      break
    }
    results.push(row)
  }
  results
}

///|
fn dataset_key(raw : String) -> String {
  let mut result = ""
  for part in raw.split("-") {
    if result == "" {
      result = part.to_owned()
    } else {
      result += part[:1].to_owned().to_upper() + part[1:].to_owned()
    }
  }
  result
}

///|
fn Host::load_html(self : Host) -> Unit {
  for tag in matches(html, "<([a-z][a-z0-9]*)\\b([^>]*\\bdata-[^>]*)>") {
    let node = self.element(@web.text(tag, "1"))
    let attributes = @web.text(tag, "2")
    for key in ["disabled", "hidden", "checked"] {
      node.set_with_string(
        key,
        !matches(attributes, "\\b" + key + "(?:\\s|>|$)").is_empty(),
      )
    }
    for row in matches(attributes, "\\b(data-[a-z-]+)(?:=\"([^\"]*)\")?") {
      let key = @web.text(row, "1")
      self.selectors["[" + key + "]"] = node
      let value = if get(row, "2").is_undefined() {
        ""
      } else {
        @web.text(row, "2")
      }
      get(node, "dataset").set_with_string(
        dataset_key(key[5:].to_owned()),
        value,
      )
    }
    if @web.exists(get(node, "dataset.reportSection")) {
      self.sections.push(node)
    }
  }
}

///|
fn resolve(value : V) -> V {
  @web.call(@web.global("Promise"), "resolve", [value])
}

///|
async fn host(
  initial~ : V = payload(),
  locale~ : String = "en",
  enabled~ : Bool = true,
) -> Host {
  let state : Host = {
    selectors: {},
    sections: [],
    downloads: [],
    urls: {},
    revocations: [],
    timers: [],
    writes: [],
    body: obj([]),
    focused: obj([]),
    response: initial,
    calls: 0,
    refuse: false,
  }
  state.load_html()
  let body = state.element("body")
  state.body.set_with_string("children", get(body, "children"))
  let root = state.field("coursebook-diagnostics")
  if enabled {
    get(root, "dataset").set_with_string("coursebookDiagnostics", "enabled")
  }
  let document = obj([
    ("body", body),
    ("documentElement", root),
    ("createElement", v((tag : String) => state.element(tag))),
    ("querySelector", v((key : String) => state.selectors[key])),
    (
      "querySelectorAll",
      v((key : String) => {
        expect(key, "[data-report-section]")
        FixedArray::makei(state.sections.length(), i => state.sections[i])
      }),
    ),
  ])
  let mut ready = obj([])
  let window = obj([
    (
      "addEventListener",
      v((name : String, callback : V) => {
        expect(name, "DOMContentLoaded")
        ready = callback
      }),
    ),
  ])
  let storage = obj([
    ("getItem", v(() => locale)),
    (
      "setItem",
      v((key : String, value : String) => state.writes.push((key, value))),
    ),
  ])
  let url = obj([
    (
      "createObjectURL",
      v((blob : V) => {
        let key = "blob:local-" + state.urls.length().to_string()
        state.urls[key] = blob
        key
      }),
    ),
    ("revokeObjectURL", v((key : String) => state.revocations.push(key))),
  ])
  fn fetch(path : String, options : V) -> V {
    expect(path, "./api/coursebook/admin/diagnostics?category=overview")
    expect(get(options, "cache"), "no-store")
    expect(get(options, "headers.Accept"), "application/json")
    state.calls += 1
    let response = state.response
    state.response = parse("null")
    @web.call(resolve(response), "then", [
      v((value : V) => {
        obj([("ok", get(value, "ok")), ("json", v(() => resolve(value)))])
      }),
    ])
  }
  let sandbox = context(
    obj([
      ("document", document),
      ("window", window),
      ("URL", url),
      ("localStorage", storage),
      ("Date", obj([("now", v(() => created))])),
      ("fetch", v(fetch)),
      ("TextEncoder", @web.global("TextEncoder")),
      ("Blob", @web.global("Blob")),
      ("setTimeout", v((callback : V) => state.timers.push(callback))),
    ]),
  )
  execute(core, sandbox) |> ignore
  execute(frontend, sandbox) |> ignore
  let _ : V = ready.apply(([] : FixedArray[V]))
  @async.sleep(1)
  state
}
