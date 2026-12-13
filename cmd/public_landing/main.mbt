///|
fn element(name : String) -> @js.Value {
  @web.call(@web.global("document"), "getElementById", [@web.value(name)])
}

///|
/// Clipboard only. Never send prompts or invoke a model.
fn copy(event : @js.Value) -> Unit {
  let button = @web.call(@web.get(event, "target"), "closest", [
    @web.value("button[data-copy]"),
  ])
  guard @web.exists(button) else { return }
  let target = @web.text(@web.get(button, "dataset"), "copy")
  let status = element("api-copy-status")
  let base = element("public-api-base")
  let model = element("public-api-model")
  let key = element("public-api-key")
  guard @web.exists(status) &&
    @web.exists(base) &&
    @web.exists(model) &&
    @web.exists(key) else {
    return
  }
  let all = target == "all"
  let field = if all { None } else { Some(element(target)) }
  let content = match field {
    Some(input) => {
      guard @web.exists(input) else { return }
      @web.text(input, "value")
    }
    None => {
      let api = @web.text(base, "value")
      let id = @web.text(model, "value")
      let token = @web.text(key, "value")
      "API 协议: OpenAI Chat Completions\nBase URL: \{api}\nModel ID: \{id}\nAPI Key: \{token}\nmax_tokens: 16384"
    }
  }
  @web.request(
    () => {
      @web.call(@web.get(@web.global("navigator"), "clipboard"), "writeText", [
        @web.value(content),
      ])
    },
    _ => {
      status.set_with_string(
        "textContent",
        if all {
          "全部配置已复制，可粘贴到你的客户端。"
        } else {
          "已复制。"
        },
      )
    },
    _ => {
      if field is Some(input) {
        @web.invoke(input, "focus", [])
        @web.invoke(input, "select", [])
      }
      status.set_with_string(
        "textContent", "浏览器未允许自动复制，请选中配置后手动复制。",
      )
    },
  )
}

///|
fn main {
  @web.on(@web.global("document"), "click", copy)
}
