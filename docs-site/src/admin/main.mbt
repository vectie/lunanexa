///|
fn failed() -> Unit {
  hide("dashboard", true)
  hide("loading", true)
  hide("error", false)
}

///|
fn finished() -> Unit {
  state.pending = false
  disable("refresh", false)
  chrome()
}

///|
fn refresh() -> @js.Value {
  if state.pending {
    return @web.value(())
  }
  state.payload = None
  discard()
  disable("report-review", true)
  state.pending = true
  chrome()
  disable("refresh", true)
  hide("error", true)
  let headers = @js.Object::new()
  headers["Accept"] = "application/json"
  let options = @js.Object::new()
  options["headers"] = headers
  options["cache"] = "no-store"
  let request : @js.Value = @js.Error_::wrap(() => {
    @web.call(@js.globalThis, "fetch", [
      @web.value("./api/coursebook/admin/diagnostics?category=overview"),
      options.to_value(),
    ])
  }) catch {
    _ => {
      failed()
      finished()
      return @web.value(())
    }
  }
  fn accept(payload : @js.Value) -> Unit {
    let ok = @web.get(payload, "ok")
    guard ok.is_bool() && @web.flag(payload, "ok") else { return failed() }
    render(payload)
    state.payload = Some(payload)
    disable("report-review", false)
  }
  fn decode(response : @js.Value) -> @js.Value {
    guard @web.flag(response, "ok") else {
      failed()
      return @web.value(())
    }
    @web.call(@web.call(response, "json", []), "then", [@web.value(accept)])
  }
  let result = @web.call(request, "then", [@web.value(decode)])
  let recover = @web.call(result, "catch", [
    @web.value((_ : @js.Value) => failed()),
  ])
  @web.call(recover, "finally", [@web.value(finished)])
}

///|
fn initialize() -> Unit {
  let locale : @js.Value = @js.Error_::wrap(() => {
    @web.call(@web.global("localStorage"), "getItem", [
      @web.value("lunanexa.locale"),
    ])
  }) catch {
    _ => @web.value("zh-CN")
  }
  state.locale = if locale.is_string() && locale.to_string() == "en" {
    "en"
  } else {
    "zh-CN"
  }
  field("locale").set_with_string("value", state.locale)
  @web.on(field("locale"), "change", event => {
    state.locale = if text(@web.get(event, "target"), "value") == "zh-CN" {
      "zh-CN"
    } else {
      "en"
    }
    let _ : @js.Value = @js.Error_::wrap(() => {
      @web.call(@web.global("localStorage"), "setItem", [
        @web.value("lunanexa.locale"),
        @web.value(state.locale),
      ])
    }) catch {
      _ => @web.value(())
    }
    chrome()
    if enabled {
      refresh() |> ignore
    }
  })
  chrome()
  if !enabled {
    return
  }
  hide("diagnostics-unavailable", true)
  for key in ["kicker", "summary", "refresh", "boundary", "loading"] {
    hide(key, false)
  }
  @web.invoke(field("refresh"), "addEventListener", [
    @web.value("click"),
    @web.value(refresh),
  ])
  @web.on(field("report-review"), "click", _ => review())
  @web.on(field("report-download"), "click", _ => download())
  @web.on(field("report-cancel"), "click", _ => {
    discard()
    put("report-status", translation("report_cancelled"))
    focus_review()
  })
  for input in @web.list("[data-report-section]") {
    @web.on(input, "change", _ => discard())
  }
  refresh() |> ignore
}

///|
fn main {
  @web.on(@web.global("window"), "DOMContentLoaded", _ => initialize())
}
