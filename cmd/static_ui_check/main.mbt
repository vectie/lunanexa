///|
/// Loaded only by local copies of the static HTML. Stub both browser APIs
/// before the product scripts install handlers. Tests never contact a server.
fn main {
  let doc = @web.global("document")
  let mut calls = 0
  let mut copied = ""
  let mut reject_clipboard = false
  let clipboard = @js.Object::new()
  clipboard["writeText"] = (text : String) => {
    copied = text
    @web.call(
      @web.global("Promise"),
      if reject_clipboard {
        "reject"
      } else {
        "resolve"
      },
      [],
    )
  }
  let descriptor = @js.Object::new()
  descriptor["value"] = clipboard.to_value()
  @web.invoke(@web.global("Object"), "defineProperty", [
    @web.global("navigator"),
    @web.value("clipboard"),
    descriptor.to_value(),
  ])
  @js.globalThis.set_with_string("fetch", (url : String, options : @js.Value) => {
    if url == "bridge.html" || url == "stop" {
      let request = @web.field(options, "method") == "POST" &&
        @web.field(options, "credentials") == "same-origin"
      let body = @web.parse(@web.field(options, "body"))
      let bound = @web.location("hash") == "" &&
        @web.field(@web.get(options, "headers"), "X-WebIDE-CSRF") ==
        "offline-only" &&
        @web.field(body, "handoff_code") == "lnxc_offline"
      if request && (url == "stop" || bound) {
        calls += 1
      }
      return @web.call(@web.global("Promise"), "resolve", [
        @web.obj({ "ok": @web.value(url != "stop") }),
      ])
    }
    if url == "#opened" &&
      @web.text(options, "mode") == "no-cors" &&
      @web.text(options, "cache") == "no-store" &&
      @web.text(options, "credentials") == "include" &&
      @web.exists(@web.get(options, "signal")) {
      calls += 1
    }
    let error = @js.Object::new()
    error["name"] = "AbortError"
    @web.call(
      @web.global("Promise"),
      if calls == 1 {
        "reject"
      } else {
        "resolve"
      },
      [error.to_value()],
    )
  })
  fn click(selector : String) {
    @web.invoke(@web.query(selector), "click", [])
  }
  fn passed() {
    @web.attr(@web.get(doc, "body"), "data-check", "passed")
  }
  fn after(action : () -> Unit) {
    @web.timer(50, action) |> ignore
  }
  @web.on(@js.globalThis, "load", _ => {
    after(() => {
      if @web.exists(@web.query("#stop")) {
        click("#stop")
        after(() => {
          if calls == 1 &&
            !@web.flag(@web.query("#stop"), "disabled") &&
            @web.field(@web.query("#status"), "textContent").contains(
              "停止失败",
            ) {
            passed()
          }
        })
      } else if @web.exists(@web.query("#status")) {
        if calls == 1 &&
          @web.location("hash") == "#control" &&
          @web.string_or(@web.global("__MOONTOWN_ACCOUNT_SCOPE")) ==
          "fixture-workspace" {
          passed()
        }
      } else if @web.exists(@web.query("#attempt-state")) {
        let status = @web.text(@web.query("#attempt-state"), "textContent")
        if status == "Invalid desktop release configuration" && calls == 0 {
          passed()
        } else if calls == 1 &&
          status == "Connection timed out" &&
          !@web.flag(@web.query("#retry-button"), "disabled") {
          click("#retry-button")
          after(() => {
            if calls == 2 &&
              @web.text(@web.global("location"), "hash") == "#opened" &&
              @web.flag(@web.query("#retry-button"), "hidden") {
              passed()
            }
          })
        }
      } else if @web.exists(@web.query("#api-copy-status")) {
        click("[data-copy=all]")
        after(() => {
          guard copied.contains("API Key: offline-only") &&
            copied.contains("max_tokens: 16384") &&
            @web.text(@web.query("#api-copy-status"), "textContent").contains(
              "全部配置已复制",
            ) else {
            return
          }
          reject_clipboard = true
          click("[data-copy=public-api-key]")
          after(() => {
            if copied == "offline-only" &&
              @web.text(@web.get(doc, "activeElement"), "id") ==
              "public-api-key" &&
              @web.text(@web.query("#api-copy-status"), "textContent").contains(
                "手动复制",
              ) {
              passed()
            }
          })
        })
      } else {
        click("#previous")
        guard @web.exists(@web.query(".slide:nth-child(3).active:not([inert])")) else {
          return
        }
        click(".dot:nth-child(2)")
        guard @web.exists(@web.query(".dot:nth-child(2)[aria-current=true]")) &&
          @web.text(@web.query("#announcement"), "textContent").contains(
            "第 2 张",
          ) else {
          return
        }
        click("#next")
        let image = @web.query(".slide img")
        let error : @js.Value = @web.global("Event").new(["error"])
        @web.invoke(image, "dispatchEvent", [error])
        if !@web.flag(@web.query("#load-error"), "hidden") &&
          @web.exists(@web.query("#play[aria-label=播放轮播]")) &&
          @web.exists(@web.query(".slide:nth-child(3).active")) {
          passed()
        }
      }
    })
  })
}
