///|
/// Consume the fragment before any network action. The nonce is also the
/// single-use CSRF challenge and is never copied to the document content.
fn connect(script : @js.Value, data : @js.Value) -> Unit {
  let fragment = @web.location("hash")
  let raw = if fragment.has_prefix("#") {
    fragment[1:].to_owned()
  } else {
    fragment
  }
  let params = @web.create("URLSearchParams", [@web.value(raw)])
  let code = @web.string_or(
    @web.call(params, "get", [@web.value("lunanexa_handoff")]),
  )
  let controls = @web.string_or(
      @web.call(params, "get", [@web.value("lunanexa_control")]),
    ) ==
    "1"
  let path = @web.get(data, "connect")
  @web.invoke(@web.global("history"), "replaceState", [
    @web.parse("null"),
    @web.value(""),
    path,
  ])
  fn failure() {
    @web.label(
      "#status", "工作台连接失败。请确认权限和服务状态，然后从用户门户重新启动。",
    )
  }
  let nonce = @web.field(script, "nonce")
  guard code != "" && nonce != "" else { return failure() }
  let headers = @web.obj({
    "Content-Type": @web.value("application/json"),
    "X-WebIDE-CSRF": @web.value(nonce),
  })
  let payload = @web.stringify(@web.obj({ "handoff_code": @web.value(code) }))
  let options = @web.request_options("POST", headers, body=@web.value(payload))
  @web.request(
    () => @web.call(@js.globalThis, "fetch", [path, options]),
    response => {
      guard @web.flag(response, "ok") else { return failure() }
      let target = @web.get(data, if controls { "controls" } else { "home" })
      @web.invoke(@web.global("location"), "replace", [target])
    },
    _ => failure(),
  )
}

///|
fn stop(path : @js.Value) -> Unit {
  let doc = @web.global("document")
  let button = @web.query("#stop")
  fn failure() {
    @web.label(
      "#status", "停止失败。请刷新页面后重试，或联系管理员。",
    )
    button.set_with_string("disabled", false)
  }
  @web.on(button, "click", _ => {
    if @web.flag(button, "disabled") {
      return
    }
    button.set_with_string("disabled", true)
    @web.label("#status", "正在停止工作台…")
    let options = @web.request_options("POST", @js.Object::new().to_value())
    @web.request(
      () => @web.call(@js.globalThis, "fetch", [path, options]),
      response => {
        guard @web.flag(response, "ok") else { return failure() }
        @web.request(
          () => @web.call(response, "text", []),
          text => {
            @web.invoke(doc, "open", [])
            @web.invoke(doc, "write", [text])
            @web.invoke(doc, "close", [])
          },
          _ => failure(),
        )
      },
      _ => failure(),
    )
  })
}

///|
fn main {
  let script = @web.get(@web.global("document"), "currentScript")
  let data = @web.get(script, "dataset")
  if @web.exists(@web.get(data, "connect")) {
    connect(script, data)
  } else {
    stop(@web.get(data, "stop"))
  }
}
