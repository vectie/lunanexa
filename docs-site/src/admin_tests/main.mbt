///|
fn browser(name : String, run : async () -> Unit) -> Unit {
  scenario_async(name, () => @js.Promise::from_async(run))
}

///|
fn Host::disabled(self : Host, key : String) -> Bool {
  @web.flag(self.field(key), "disabled")
}

///|
fn Host::hidden(self : Host, key : String) -> Bool {
  @web.flag(self.field(key), "hidden")
}

///|
fn Host::preview(self : Host) -> String {
  self.content("report-content")
}

///|
async fn Host::downloaded(self : Host) -> String {
  let bytes : @js.Promise[String] = get(self.downloads[0], "blob").apply_with_string(
    "text",
    ([] : FixedArray[V]),
  )
  bytes.wait()
}

///|
async fn Host::refresh(self : Host) -> Unit {
  let pending : @js.Promise[V] = trigger(self.field("refresh"), "click").cast()
  pending.wait() |> ignore
}

///|
fn main {
  projection_cases()
  browser(
    "actual page review and explicit download produce exactly the reviewed bytes without another fetch",
    () => {
      let page = host()
      expect(page.calls, 1)
      expect(page.downloads.length(), 0)
      expect(page.disabled("report-download"), true)
      page.click("report-review")
      let preview = page.preview()
      expect(page.hidden("report-preview"), false)
      expect(page.downloads.length(), 0)
      expect(
        get(parse(preview), "selected_sections"),
        (["health", "alerts", "knowledge"] : FixedArray[String]),
      )
      expect(page.focused, page.field("report-content"))
      page.click("report-download")
      expect(page.downloads.length(), 1)
      expect(page.downloaded(), preview)
      expect(
        get(page.downloads[0], "blob.type"),
        "application/json;charset=utf-8",
      )
      expect(get(page.downloads[0], "download"), filename())
      expect(page.calls, 1)
      expect(page.writes.length(), 0)
      expect(get(page.body, "children.length"), 0)
      expect(page.preview(), "")
      includes(page.content("report-status"), "saving has not been verified")
      expect(page.focused, page.field("report-review"))
      page.click("report-download")
      expect(page.downloads.length(), 1)
      page.expire()
      expect(page.revocations.length(), 1)
      expect(page.revocations[0], get(page.downloads[0], "href"))
    },
  )
  browser(
    "section selection invalidates a preview and new review contains only the selected subset",
    () => {
      let page = host()
      page.click("report-review")
      page.choose(["fleet"])
      expect(page.disabled("report-download"), true)
      expect(page.preview(), "")
      page.click("report-download")
      expect(page.downloads.length(), 0)
      page.click("report-review")
      expect(
        @web.call(@web.global("Object"), "keys", [
          get(parse(page.preview()), "sections"),
        ]),
        (["fleet"] : FixedArray[String]),
      )
      page.choose([])
      page.click("report-review")
      includes(page.content("report-status"), "at least one")
    },
  )
  browser(
    "cancel discards review without download or network and permits a deliberate new review",
    () => {
      let page = host()
      page.click("report-review")
      page.click("report-cancel")
      expect(page.preview(), "")
      expect(page.hidden("report-preview"), true)
      expect(page.disabled("report-download"), true)
      includes(page.content("report-status"), "Nothing was downloaded")
      expect(page.focused, page.field("report-review"))
      page.click("report-review")
      expect(page.disabled("report-download"), false)
      expect(page.calls, 1)
    },
  )
  browser(
    "refresh invalidates old review immediately and failed refresh cannot export stale evidence",
    () => {
      let page = host()
      page.click("report-review")
      let mut finish = obj([])
      page.response = @web.global("Promise").new([
        (resolve : V) => finish = resolve,
      ])
      let pending : @js.Promise[V] = trigger(page.field("refresh"), "click").cast()
      expect(page.preview(), "")
      expect(page.disabled("report-review"), true)
      page.click("report-download")
      let _ : V = finish.apply([obj([("ok", v(false))])])
      pending.wait() |> ignore
      expect(page.disabled("report-review"), true)
      expect(page.hidden("dashboard"), true)
      expect(page.downloads.length(), 0)
      page.response = payload()
      page.refresh()
      page.click("report-review")
      expect(page.disabled("report-download"), false)
    },
  )
  browser(
    "new successful refresh and repeated reviews never substitute a different downloaded observation",
    () => {
      let page = host()
      page.click("report-review")
      let next = payload()
      get(next, "diagnostics").set_with_string(
        "generated_unix_ms",
        observed + 5000.0,
      )
      next.set_with_string("correlation_receipt", "guide-second-receipt")
      page.response = next
      page.refresh()
      expect(page.disabled("report-download"), true)
      page.click("report-review")
      page.click("report-review")
      let preview = page.preview()
      page.click("report-download")
      expect(page.downloaded(), preview)
      expect(get(parse(preview), "observed_unix_ms"), observed + 5000.0)
      expect(get(parse(preview), "correlation_receipt"), "guide-second-receipt")
    },
  )
  browser(
    "Chinese and English report controls are live translations and language refresh clears review",
    () => {
      let page = host(locale="zh-CN")
      expect(page.content("report-download"), "下载已审阅的 JSON")
      page.click("report-review")
      page.response = payload()
      page.locale("en")
      @async.sleep(1)
      expect(page.content("report-download"), "Download reviewed JSON")
      expect(page.preview(), "")
      expect(page.writes.length(), 1)
      expect(page.writes[0], ("lunanexa.locale", "en"))
    },
  )
  browser(
    "disabled diagnostics offer a localized return path without reading diagnostics",
    () => {
      let page = host(locale="zh-CN", enabled=false)
      expect(
        page.content("diagnostics-unavailable"),
        "此入口未启用指南诊断。",
      )
      expect(page.content("coursebook-link"), "返回指南")
      includes(html, "href=\"./\" data-coursebook-link")
      for
        key in [
          "kicker", "summary", "refresh", "boundary", "loading", "error", "dashboard",
        ] {
        expect(page.hidden(key), true)
      }
      page.click("refresh")
      page.locale("en")
      expect(
        page.content("diagnostics-unavailable"),
        "Diagnostics are unavailable on this site.",
      )
      expect(page.content("coursebook-link"), "Back to guide")
      expect(page.calls, 0)
    },
  )
  browser(
    "download failure discards the review, removes temporary link and reports no save success",
    () => {
      let page = host()
      page.click("report-review")
      page.refuse = true
      page.click("report-download")
      includes(page.content("report-status"), "could not be prepared")
      expect(page.downloads.length(), 0)
      expect(get(page.body, "children.length"), 0)
      expect(page.disabled("report-download"), true)
      page.expire()
      expect(page.revocations.length(), 1)
    },
  )
  browser(
    "page reports projection failure without exposing partial preview or creating a file",
    () => {
      let source = payload()
      get(source, "diagnostics").set_with_string("generated_unix_ms", "bad")
      let page = host(initial=source)
      page.click("report-review")
      expect(page.preview(), "")
      expect(page.disabled("report-download"), true)
      includes(page.content("report-status"), "could not be prepared")
      expect(page.downloads.length(), 0)
    },
  )
  scenario(
    "report asset is ordered before the actual page script and included in existing container packaging",
    () => {
      expect(
        html.find("./admin-report.js").unwrap() <
        html.find("./admin.js").unwrap(),
        true,
      )
      includes(
        read("Containerfile"),
        "COPY --chown=node:node admin-report.js ./",
      )
      for
        forbidden in [
          "fetch(", "localStorage", "sessionStorage", "innerHTML", "XMLHttpRequest",
        ] {
        expect(core.contains(forbidden), false)
      }
      includes(html, "data-report-content tabindex=\"0\"")
    },
  )
  scenario(
    "speaker action prints only after click and tolerates missing controls",
    () => {
      let source = read("speaker-script.js")
      let mut prints = 0
      let mut click = obj([])
      let window = obj([("print", v(() => prints += 1))])
      let button = obj([
        (
          "addEventListener",
          v((event : String, callback : V) => {
            expect(event, "click")
            click = callback
          }),
        ),
      ])
      for present in [false, true] {
        let doc = obj([
          (
            "querySelector",
            v((key : String) => {
              expect(key, "[data-print-script]")
              if present {
                button
              } else {
                parse("null")
              }
            }),
          ),
        ])
        execute(source, context(obj([("document", doc), ("window", window)])))
        |> ignore
      }
      expect(prints, 0)
      let _ : V = click.apply(([] : FixedArray[V]))
      expect(prints, 1)
    },
  )
}
