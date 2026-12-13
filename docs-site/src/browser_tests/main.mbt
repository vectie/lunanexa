///|
using @values {type V, v, truthy, number, string, obj}

///|
using @host {same}

///|
let file_meta : V = @testkit.file_meta()

///|
async fn await_value(promise : V) -> V {
  @web.wait(() => promise)
}

///|
async fn metric(page : V, key : String) -> V {
  let info = await_value(
    @web.call(page, "evaluate", [v(@testkit.read("browser-probe.js"))]),
  )
  @web.get(info, key)
}

///|
let assertion : V = @testkit.require_module("node:assert/strict")

///|
let read_file : V = @web.get(
  @testkit.require_module("node:fs/promises"),
  "readFile",
)

///|
let mkdir : V = @web.get(@testkit.require_module("node:fs/promises"), "mkdir")

///|
let write_file : V = @web.get(
  @testkit.require_module("node:fs/promises"),
  "writeFile",
)

///|
let create_require : V = @web.get(
  @testkit.require_module("node:module"),
  "createRequire",
)

///|
let test_value : V = @testkit.require_module("node:test")

///|
/// model guide keeps client settings, copies and historical links in the right section
fn check_model_guide_keeps_client_settings_copies() -> V {
  v(
    @web.promise(() => {
      let require : V = @host.invoke(create_require, [
        @web.opt(file_meta, "url"),
      ])
      let group_417 : V = @host.invoke(require, [
        @host.fallback(
          @web.opt(
            @web.opt(@web.global("process"), "env"),
            "LUNANEXA_PLAYWRIGHT",
          ),
          () => v("playwright"),
        ),
      ])
      let chromium : V = @web.opt(group_417, "chromium")
      let browser : V = await_value(
        @web.call(chromium, "launch", [
          obj([
            ("headless", v(true)),
            (
              "executablePath",
              @host.fallback(
                @web.opt(
                  @web.opt(@web.global("process"), "env"),
                  "LUNANEXA_CHROME",
                ),
                () => @web.undef(),
              ),
            ),
          ]),
        ]),
      )
      let origin : V = @web.call(
        @host.fallback(
          @web.opt(
            @web.opt(@web.global("process"), "env"),
            "COURSEBOOK_PREVIEW_ORIGIN",
          ),
          () => v("http://127.0.0.1:4396"),
        ),
        "replace",
        [@web.create("RegExp", [v("\\/$"), v("")]), v("")],
      )
      let base : V = v("https://suanli.kechuangfuwu.com:8443/user/v1")
      defer @async.protect_from_cancel(() => {
        await_value(@web.call(browser, "close", [])) |> ignore
      })

      let page : V = await_value(
        @web.call(browser, "newPage", [
          obj([("viewport", obj([("width", v(1440)), ("height", v(900))]))]),
        ]),
      )
      let errors : V = @host.sequence([])
      let requests : V = @host.sequence([])
      @web.call(page, "on", [
        v("pageerror"),
        v((error : V) => @web.call(errors, "push", [@web.opt(error, "message")])),
      ])
      |> ignore
      @web.call(page, "on", [
        v("request"),
        v((request : V) => {
          @web.call(requests, "push", [@web.call(request, "url", [])])
        }),
      ])
      |> ignore
      await_value(
        @web.call(page, "addInitScript", [
          obj([("content", v(@testkit.read("browser-setup.js")))]),
        ]),
      )
      |> ignore
      let area_links : V = @web.call(page, "locator", [
        v("[data-product-nav] a"),
      ])
      let current_area : V = @web.call(page, "locator", [
        v("[data-product-nav] [aria-current]"),
      ])
      let fields : V = @web.call(page, "locator", [
        v(".client-settings .copy-field"),
      ])
      let check_copy : V = v((field : V, value : V) => {
        v(
          @web.promise(() => {
            @web.call(assertion, "equal", [
              await_value(
                @web.call(
                  @web.call(field, "locator", [v("code")]),
                  "textContent",
                  [],
                ),
              ),
              value,
            ])
            |> ignore
            await_value(
              @web.call(@web.call(field, "getByRole", [v("button")]), "click", []),
            )
            |> ignore
            @web.call(assertion, "equal", [metric(page, "copied"), value])
            |> ignore
            @web.undef()
          }),
        )
      })
      let capture : V = v((name : V) => {
        v(
          @web.promise(() => {
            let prefix : V = @web.opt(
              @web.opt(@web.global("process"), "env"),
              "COURSEBOOK_UX_SCREENSHOTS",
            )
            if truthy(prefix) {
              await_value(
                @web.call(page, "screenshot", [
                  obj([
                    (
                      "path",
                      @host.combine(
                        @host.combine(@host.combine(prefix, v("-")), name),
                        v(".png"),
                      ),
                    ),
                  ]),
                ]),
              )
              |> ignore
            }
            @web.undef()
          }),
        )
      })
      await_value(@web.call(page, "goto", [@host.combine(origin, v("/"))]))
      |> ignore
      await_value(
        @web.call(@web.call(page, "locator", [v("#connection")]), "waitFor", []),
      )
      |> ignore
      @web.call(assertion, "equal", [
        @web.call(
          @web.opt(
            @web.create("URL", [@web.call(page, "url", [])]),
            "searchParams",
          ),
          "get",
          [v("page")],
        ),
        v("client-api"),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        await_value(
          @web.call(
            @web.call(page, "locator", [v(".models-link")]),
            "getAttribute",
            [v("href")],
          ),
        ),
        @web.call(base, "replace", [v("v1"), v("?view=models")]),
      ])
      |> ignore
      @web.call(assertion, "deepEqual", [
        await_value(@web.call(area_links, "allTextContents", [])),
        @host.sequence([v("使用指南"), v("运维手册"), v("课程")]),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        await_value(@web.call(current_area, "textContent", [])),
        v("使用指南"),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        await_value(@web.call(fields, "count", [])),
        v(1),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        await_value(
          @web.call(
            @web.call(page, "locator", [v(".guide-details[open]")]),
            "count",
            [],
          ),
        ),
        v(0),
      ])
      |> ignore
      await_value(@host.invoke(capture, [v("desktop")])) |> ignore
      let startup_count : V = @web.opt(requests, "length")
      await_value(
        @host.invoke(check_copy, [@web.call(fields, "first", []), base]),
      )
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "locator", [v(".client-nav a[href$=\"#workbuddy\"]")]),
          "press",
          [v("Enter")],
        ),
      )
      |> ignore
      @web.call(assertion, "equal", [
        await_value(
          @web.call(
            @web.call(page, "locator", [v(".client-nav a:focus")]),
            "textContent",
            [],
          ),
        ),
        v("WorkBuddy"),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        @web.opt(@web.create("URL", [@web.call(page, "url", [])]), "hash"),
        v("#workbuddy"),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        await_value(
          @web.call(@web.call(page, "locator", [v("#connection")]), "count", []),
        ),
        v(0),
      ])
      |> ignore
      for
        element_2886 in @host.entries(
          @web.call(
            @host.sequence([
              @host.combine(base, v("/chat/completions")),
              v("507904"),
              v("16384"),
            ]),
            "entries",
            [],
          ),
        ) {
        let group_2886 : V = element_2886
        let index : V = @web.opt(group_2886, "0")
        let value : V = @web.opt(group_2886, "1")
        await_value(
          @host.invoke(check_copy, [@web.call(fields, "nth", [index]), value]),
        )
        |> ignore
      }
      @web.call(assertion, "equal", [
        @web.opt(requests, "length"),
        startup_count,
        v("Switching clients and copying must stay local"),
      ])
      |> ignore
      for
        width in @host.entries(
          @host.sequence([v(1024), v(900), v(390), v(320)]),
        ) {
        await_value(
          @web.call(page, "setViewportSize", [
            obj([("width", width), ("height", v(844))]),
          ]),
        )
        |> ignore
        @web.call(assertion, "ok", [
          metric(page, "widthFits"),
          @host.combine(v("Overflow at "), width),
        ])
        |> ignore
        if truthy(v(same(width, v(390)))) {
          await_value(@host.invoke(capture, [v("mobile")])) |> ignore
        }
      }
      await_value(
        @web.call(
          @web.call(page, "locator", [v("[data-toggle-nav]")]),
          "click",
          [],
        ),
      )
      |> ignore
      @web.call(assertion, "ok", [
        await_value(
          @web.call(
            @web.call(page, "locator", [v("[data-sidebar]")]),
            "isVisible",
            [],
          ),
        ),
      ])
      |> ignore
      await_value(@web.call(@web.opt(page, "keyboard"), "press", [v("Escape")]))
      |> ignore
      @web.call(assertion, "ok", [
        await_value(
          @web.call(
            @web.call(page, "locator", [v("[data-toggle-nav]:focus")]),
            "isVisible",
            [],
          ),
        ),
      ])
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "locator", [v("[data-toggle-nav]")]),
          "click",
          [],
        ),
      )
      |> ignore
      await_value(@web.call(@web.opt(page, "mouse"), "click", [v(312), v(336)]))
      |> ignore
      @web.call(assertion, "ok", [
        await_value(
          @web.call(
            @web.call(page, "locator", [v("[data-sidebar]")]),
            "isHidden",
            [],
          ),
        ),
      ])
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "locator", [v("[data-locale-select]")]),
          "selectOption",
          [v("en")],
        ),
      )
      |> ignore
      @web.call(assertion, "deepEqual", [
        await_value(@web.call(area_links, "allTextContents", [])),
        @host.sequence([v("User guide"), v("Operations"), v("Courses")]),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        await_value(
          @web.call(
            @web.call(page, "locator", [v(".client-nav [aria-current]")]),
            "textContent",
            [],
          ),
        ),
        v("WorkBuddy"),
      ])
      |> ignore
      await_value(@host.invoke(capture, [v("mobile-en")])) |> ignore
      await_value(
        @web.call(page, "goto", [
          @host.combine(origin, v("/?page=client-api#trae")),
        ]),
      )
      |> ignore
      await_value(
        @web.call(@web.call(page, "locator", [v("#trae")]), "waitFor", []),
      )
      |> ignore
      await_value(
        @host.invoke(check_copy, [
          @web.call(fields, "first", []),
          @host.combine(base, v("/chat/completions")),
        ]),
      )
      |> ignore
      await_value(@web.call(page, "goBack", [])) |> ignore
      await_value(
        @web.call(@web.call(page, "locator", [v("#workbuddy")]), "waitFor", []),
      )
      |> ignore
      await_value(
        @web.call(page, "goto", [
          @host.combine(origin, v("/?page=client-api#clients")),
        ]),
      )
      |> ignore
      await_value(
        @web.call(@web.call(page, "locator", [v("#workbuddy")]), "waitFor", []),
      )
      |> ignore
      await_value(
        @web.call(page, "goto", [
          @host.combine(origin, v("/?page=client-api#examples")),
        ]),
      )
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "locator", [v("#examples[open] select")]),
          "selectOption",
          [v("qwen4-35b-a3b")],
        ),
      )
      |> ignore
      let snippets : V = @web.call(page, "locator", [v("#examples .code-block")])
      await_value(
        @host.invoke(check_copy, [
          @web.call(snippets, "first", []),
          v("qwen4-35b-a3b"),
        ]),
      )
      |> ignore
      for
        snippet in @host.entries(
          @host.sequence([
            @web.call(snippets, "nth", [v(2)]),
            @web.call(snippets, "nth", [v(3)]),
          ]),
        ) {
        let request : V = await_value(
          @web.call(@web.call(snippet, "locator", [v("code")]), "textContent", []),
        )
        @web.call(assertion, "match", [
          request,
          @web.create("RegExp", [v("\"model\":\"qwen4-35b-a3b\""), v("")]),
        ])
        |> ignore
        @web.call(assertion, "doesNotMatch", [
          request,
          @web.create("RegExp", [v("glm-5\\.3\\.flash"), v("")]),
        ])
        |> ignore
        await_value(@host.invoke(check_copy, [snippet, request])) |> ignore
      }
      await_value(
        @web.call(page, "goto", [
          @host.combine(origin, v("/?page=client-api#troubleshooting")),
        ]),
      )
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "locator", [v("#troubleshooting[open]")]),
          "waitFor",
          [],
        ),
      )
      |> ignore
      await_value(
        @web.call(page, "setViewportSize", [
          obj([("width", v(1280)), ("height", v(900))]),
        ]),
      )
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "locator", [v("[data-toggle-advanced]")]),
          "click",
          [],
        ),
      )
      |> ignore
      let ids : V = @host.sequence([])
      for
        element_5252 in @host.entries(
          @web.call(
            @host.sequence([
              v("client-api"),
              v("operator-console"),
              v("ai-course-map"),
            ]),
            "entries",
            [],
          ),
        ) {
        let group_5252 : V = element_5252
        let index : V = @web.opt(group_5252, "0")
        let id : V = @web.opt(group_5252, "1")
        await_value(
          @web.call(@web.call(area_links, "nth", [index]), "click", []),
        )
        |> ignore
        @web.call(assertion, "equal", [
          @web.call(
            @web.opt(
              @web.create("URL", [@web.call(page, "url", [])]),
              "searchParams",
            ),
            "get",
            [v("page")],
          ),
          id,
        ])
        |> ignore
        @web.call(assertion, "equal", [
          await_value(@web.call(current_area, "textContent", [])),
          await_value(
            @web.call(@web.call(area_links, "nth", [index]), "textContent", []),
          ),
        ])
        |> ignore
        @web.invoke(ids, "push", metric(page, "ids").cast())
      }
      let book : V = @web.call(@web.global("JSON"), "parse", [
        await_value(
          @host.invoke(read_file, [
            @web.create("URL", [
              v("coursebook.json"),
              @web.opt(file_meta, "url"),
            ]),
            v("utf8"),
          ]),
        ),
      ])
      @web.call(assertion, "deepEqual", [
        @web.call(ids, "sort", []),
        @web.call(
          @web.call(@web.opt(book, "pages"), "map", [
            v((page : V) => @web.opt(page, "id")),
          ]),
          "sort",
          [],
        ),
      ])
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "locator", [v("[data-open-search]")]),
          "click",
          [],
        ),
      )
      |> ignore
      let search : V = @web.call(
        @web.call(page, "getByRole", [v("dialog")]),
        "getByRole",
        [v("searchbox")],
      )
      await_value(@web.call(search, "fill", [v("DeepSeek Harness")])) |> ignore
      await_value(@web.call(search, "press", [v("Enter")])) |> ignore
      @web.call(assertion, "equal", [
        @web.opt(@web.create("URL", [@web.call(page, "url", [])]), "hash"),
        v("#deepseek-harness"),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        await_value(@web.call(current_area, "textContent", [])),
        v("User guide"),
      ])
      |> ignore
      @web.call(assertion, "deepEqual", [errors, @host.sequence([])]) |> ignore
      @web.undef()
    }),
  )
}

///|
/// guide search opens the first result with Enter and tolerates malformed legacy anchors
fn check_guide_search_opens_the_first_result() -> V {
  v(
    @web.promise(() => {
      let require : V = @host.invoke(create_require, [
        @web.opt(file_meta, "url"),
      ])
      let group_6505 : V = @host.invoke(require, [
        @host.fallback(
          @web.opt(
            @web.opt(@web.global("process"), "env"),
            "LUNANEXA_PLAYWRIGHT",
          ),
          () => v("playwright"),
        ),
      ])
      let chromium : V = @web.opt(group_6505, "chromium")
      let browser : V = await_value(
        @web.call(chromium, "launch", [
          obj([
            ("headless", v(true)),
            (
              "executablePath",
              @host.fallback(
                @web.opt(
                  @web.opt(@web.global("process"), "env"),
                  "LUNANEXA_CHROME",
                ),
                () => @web.undef(),
              ),
            ),
          ]),
        ]),
      )
      let origin : V = @web.call(
        @host.fallback(
          @web.opt(
            @web.opt(@web.global("process"), "env"),
            "COURSEBOOK_PREVIEW_ORIGIN",
          ),
          () => v("http://127.0.0.1:4396"),
        ),
        "replace",
        [@web.create("RegExp", [v("\\/$"), v("")]), v("")],
      )
      defer @async.protect_from_cancel(() => {
        await_value(@web.call(browser, "close", [])) |> ignore
      })

      let page : V = await_value(
        @web.call(browser, "newPage", [
          obj([
            ("viewport", obj([("width", v(390)), ("height", v(844))])),
            ("locale", v("zh-CN")),
          ]),
        ]),
      )
      let errors : V = @host.sequence([])
      @web.call(page, "on", [
        v("pageerror"),
        v((error : V) => @web.call(errors, "push", [@web.opt(error, "message")])),
      ])
      |> ignore
      await_value(
        @web.call(page, "goto", [
          v(string(origin) + "/?page=ai-board-models#%zz"),
        ]),
      )
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "locator", [v("[data-article]")]),
          "waitFor",
          [],
        ),
      )
      |> ignore
      for width in @host.entries(@host.sequence([v(390), v(1440)])) {
        await_value(
          @web.call(page, "setViewportSize", [
            obj([("width", width), ("height", v(844))]),
          ]),
        )
        |> ignore
        let fits = metric(page, "markFits")
        @web.call(assertion, "ok", [
          fits,
          v("Brand mark overflows at " + string(width) + "px"),
        ])
        |> ignore
      }
      await_value(
        @web.call(page, "setViewportSize", [
          obj([("width", v(390)), ("height", v(844))]),
        ]),
      )
      |> ignore
      @web.call(assertion, "equal", [
        @web.call(
          @web.opt(
            @web.create("URL", [@web.call(page, "url", [])]),
            "searchParams",
          ),
          "get",
          [v("page")],
        ),
        v("ai-start"),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        @web.opt(@web.create("URL", [@web.call(page, "url", [])]), "hash"),
        v(""),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        await_value(
          @web.call(
            @web.call(page, "locator", [v("[data-error]")]),
            "isVisible",
            [],
          ),
        ),
        v(false),
      ])
      |> ignore
      let open_search : V = @web.call(page, "locator", [v("[data-open-search]")])
      let search : V = @web.call(page, "getByRole", [v("searchbox")])
      let dialog : V = @web.call(page, "getByRole", [v("dialog")])
      await_value(@web.call(open_search, "click", [])) |> ignore
      await_value(@web.call(search, "fill", [v("ComfyUI")])) |> ignore
      let result : V = @web.call(
        @web.call(dialog, "getByRole", [
          v("link"),
          obj([("name", @web.create("RegExp", [v("ComfyUI"), v("")]))]),
        ]),
        "first",
        [],
      )
      let expected : V = await_value(
        @web.call(result, "getAttribute", [v("href")]),
      )
      @web.call(assertion, "equal", [
        @web.call(
          @web.opt(
            @web.create("URL", [expected, @web.call(page, "url", [])]),
            "searchParams",
          ),
          "get",
          [v("page")],
        ),
        v("comfyui-quickstart"),
      ])
      |> ignore
      await_value(@web.call(search, "press", [v("Enter")])) |> ignore
      @web.call(assertion, "equal", [
        @web.call(page, "url", []),
        @web.opt(
          @web.create("URL", [expected, @web.call(page, "url", [])]),
          "href",
        ),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        await_value(@web.call(dialog, "isVisible", [])),
        v(false),
      ])
      |> ignore
      @web.call(assertion, "equal", [metric(page, "focus"), v(true)]) |> ignore
      await_value(@web.call(open_search, "click", [])) |> ignore
      await_value(
        @web.call(search, "fill", [v("unmatched-0210661-search-fixture")]),
      )
      |> ignore
      await_value(@web.call(search, "press", [v("Enter")])) |> ignore
      @web.call(assertion, "equal", [
        await_value(@web.call(dialog, "isVisible", [])),
        v(true),
      ])
      |> ignore
      await_value(@web.call(search, "press", [v("Escape")])) |> ignore
      @web.call(assertion, "equal", [
        await_value(@web.call(dialog, "isVisible", [])),
        v(false),
      ])
      |> ignore
      @web.call(assertion, "deepEqual", [errors, @host.sequence([])]) |> ignore
      @web.undef()
    }),
  )
}

///|
/// bilingual first-day and WebIDE guides render clickable portal handoffs
fn check_bilingual_first_day_and_webide_guides() -> V {
  v(
    @web.promise(() => {
      let require : V = @host.invoke(create_require, [
        @web.opt(file_meta, "url"),
      ])
      let group_9246 : V = @host.invoke(require, [
        @host.fallback(
          @web.opt(
            @web.opt(@web.global("process"), "env"),
            "LUNANEXA_PLAYWRIGHT",
          ),
          () => v("playwright"),
        ),
      ])
      let chromium : V = @web.opt(group_9246, "chromium")
      let browser : V = await_value(
        @web.call(chromium, "launch", [
          obj([
            ("headless", v(true)),
            (
              "executablePath",
              @host.fallback(
                @web.opt(
                  @web.opt(@web.global("process"), "env"),
                  "LUNANEXA_CHROME",
                ),
                () => @web.undef(),
              ),
            ),
          ]),
        ]),
      )
      let origin : V = @web.call(
        @host.fallback(
          @web.opt(
            @web.opt(@web.global("process"), "env"),
            "COURSEBOOK_PREVIEW_ORIGIN",
          ),
          () => v("http://127.0.0.1:4396"),
        ),
        "replace",
        [@web.create("RegExp", [v("\\/$"), v("")]), v("")],
      )
      let portal : V = v("https://suanli.kechuangfuwu.com:8443/user/")
      let locales : V = @host.sequence([
        obj([
          ("locale", v("zh-CN")),
          (
            "titles",
            @host.sequence([
              v("企业门户第一天"),
              v("使用管理控制台"),
              v("公开错误与状态参考"),
            ]),
          ),
          (
            "handoffs",
            @host.sequence([
              v("打开用户端"),
              v("查找错误码"),
              v("使用租用机器"),
              v("使用托管 ComfyUI"),
            ]),
          ),
          (
            "conditions",
            @host.sequence([
              v("审核并开通访问"),
              v("启用 WebIDE"),
              v("应用权限已就绪"),
              v("查看开通条件"),
              v("刷新应用访问状态"),
            ]),
          ),
        ]),
        obj([
          ("locale", v("en")),
          (
            "titles",
            @host.sequence([
              v("Your first day in the enterprise portal"),
              v("Use the management console"),
              v("Public error and state reference"),
            ]),
          ),
          (
            "handoffs",
            @host.sequence([
              v("Open the customer portal"),
              v("Find an error code"),
              v("Use a leased machine"),
              v("Use hosted ComfyUI"),
            ]),
          ),
          (
            "conditions",
            @host.sequence([
              v("Approve and open access"),
              v("Enable WebIDE"),
              v("Ready for applications"),
              v("View access requirements"),
              v("Refresh application access"),
            ]),
          ),
        ]),
      ])
      defer @async.protect_from_cancel(() => {
        await_value(@web.call(browser, "close", [])) |> ignore
      })

      let page : V = await_value(
        @web.call(browser, "newPage", [
          obj([("viewport", obj([("width", v(390)), ("height", v(844))]))]),
        ]),
      )
      let article : V = @web.call(page, "locator", [v("[data-article]")])
      let title : V = @web.call(article, "locator", [v("[data-page-title]")])
      let card : V = v((label : V) => {
        @web.call(
          @web.call(article, "locator", [v("a.content-card")]),
          "filter",
          [
            obj([
              (
                "has",
                @web.call(page, "getByText", [label, obj([("exact", v(true))])]),
              ),
            ]),
          ],
        )
      })
      for element_10620 in @host.entries(locales) {
        let group_10620 : V = element_10620
        let locale : V = @web.opt(group_10620, "locale")
        let titles : V = @web.opt(group_10620, "titles")
        let handoffs : V = @web.opt(group_10620, "handoffs")
        let conditions : V = @web.opt(group_10620, "conditions")
        await_value(
          @web.call(page, "goto", [
            v(string(origin) + "/?page=enterprise-portal-day-one"),
          ]),
        )
        |> ignore
        await_value(@web.call(article, "waitFor", [])) |> ignore
        await_value(
          @web.call(
            @web.call(page, "locator", [v("[data-locale-select]")]),
            "selectOption",
            [locale],
          ),
        )
        |> ignore
        @web.call(assertion, "equal", [
          await_value(@web.call(title, "innerText", [])),
          @host.lookup(titles, v(0)),
        ])
        |> ignore
        @web.call(assertion, "equal", [
          await_value(
            @web.call(
              @host.invoke(card, [@host.lookup(handoffs, v(0))]),
              "getAttribute",
              [v("href")],
            ),
          ),
          portal,
        ])
        |> ignore
        for
          element_10992 in @host.entries(
            @web.call(
              @host.sequence([
                v("error-reference"),
                v("exclusive-machine-basics"),
                v("comfyui-quickstart"),
              ]),
              "entries",
              [],
            ),
          ) {
          let group_10992 : V = element_10992
          let index : V = @web.opt(group_10992, "0")
          let id : V = @web.opt(group_10992, "1")
          let href : V = await_value(
            @web.call(
              @host.invoke(card, [
                @host.lookup(handoffs, @host.combine(index, v(1))),
              ]),
              "getAttribute",
              [v("href")],
            ),
          )
          @web.call(assertion, "equal", [
            @web.opt(
              @web.create("URL", [href, @web.call(page, "url", [])]),
              "href",
            ),
            v(string(origin) + "/?page=" + string(id)),
          ])
          |> ignore
        }
        await_value(
          @web.call(
            @host.invoke(card, [@host.lookup(handoffs, v(1))]),
            "click",
            [],
          ),
        )
        |> ignore
        await_value(
          @web.call(page, "waitForURL", [
            v(string(origin) + "/?page=error-reference"),
          ]),
        )
        |> ignore
        @web.call(assertion, "equal", [
          await_value(@web.call(title, "innerText", [])),
          @host.lookup(titles, v(2)),
        ])
        |> ignore
        await_value(
          @web.call(page, "goto", [
            v(string(origin) + "/?page=operator-console"),
          ]),
        )
        |> ignore
        await_value(@web.call(article, "waitFor", [])) |> ignore
        @web.call(assertion, "equal", [
          await_value(@web.call(title, "innerText", [])),
          @host.lookup(titles, v(1)),
        ])
        |> ignore
        @web.call(assertion, "equal", [
          await_value(
            @web.call(
              @host.invoke(card, [@host.lookup(handoffs, v(0))]),
              "getAttribute",
              [v("href")],
            ),
          ),
          portal,
        ])
        |> ignore
        for width in @host.entries(@host.sequence([v(390), v(1440)])) {
          await_value(
            @web.call(page, "setViewportSize", [
              obj([("width", width), ("height", v(844))]),
            ]),
          )
          |> ignore
          for condition in @host.entries(conditions) {
            @web.call(assertion, "ok", [
              await_value(
                @web.call(
                  @web.call(
                    @web.call(
                      @web.call(article, "locator", [v("[data-page-body]")]),
                      "getByText",
                      [condition, obj([("exact", v(false))])],
                    ),
                    "first",
                    [],
                  ),
                  "isVisible",
                  [],
                ),
              ),
              v(
                string(locale) +
                " " +
                string(width) +
                "px: " +
                string(condition),
              ),
            ])
            |> ignore
          }
        }
        await_value(
          @web.call(page, "setViewportSize", [
            obj([("width", v(390)), ("height", v(844))]),
          ]),
        )
        |> ignore
      }
      @web.undef()
    }),
  )
}

///|
/// docs keep startup and classroom assets on the release that served the tab
fn check_docs_keep_startup_and_classroom_assets() -> V {
  v(
    @web.promise(() => {
      let require : V = @host.invoke(create_require, [
        @web.opt(file_meta, "url"),
      ])
      let group_12304 : V = @host.invoke(require, [
        @host.fallback(
          @web.opt(
            @web.opt(@web.global("process"), "env"),
            "LUNANEXA_PLAYWRIGHT",
          ),
          () => v("playwright"),
        ),
      ])
      let chromium : V = @web.opt(group_12304, "chromium")
      let origin : V = v("https://guide.example.test")
      let docs : V = v("/docs/")
      let releases : V = @host.sequence([
        @web.call(v("a"), "repeat", [v(64)]),
        @web.call(v("b"), "repeat", [v(64)]),
      ])
      let prefix : V = v((release : V) => {
        v(string(docs) + "releases/" + string(release) + "/")
      })
      let boot : V = @host.sequence([
        v("coursebook.json"),
        v("coursebook-evidence.json"),
        v("coursebook.zh-CN.json"),
      ])
      let scripts : V = @host.sequence([
        v("app.js"),
        v("lecture.js"),
        v("lecture-studio.js"),
        v("whiteboard-studio.js"),
        v("speaker-script.js"),
      ])
      let styles : V = @host.sequence([
        v("styles.css"),
        v("lecture.css"),
        v("lecture-studio.css"),
        v("speaker-script.css"),
      ])
      let screenshot : V = v("images/console-overview.zh-CN.jpg")
      let files : V = @web.create("Map", [
        await_value(
          @web.call(@web.global("Promise"), "all", [
            @web.call(
              @host.sequence(
                @host.spread([
                  v(
                    @web.call(@web.global("Array"), "from", [
                      @web.call(scripts, "map", [
                        v((name : V) => {
                          @host.sequence([name, v("application/javascript")])
                        }),
                      ]),
                    ]),
                  ),
                  v(
                    @web.call(@web.global("Array"), "from", [
                      @web.call(styles, "map", [
                        v((name : V) => @host.sequence([name, v("text/css")])),
                      ]),
                    ]),
                  ),
                  v(
                    @web.call(@web.global("Array"), "from", [
                      @web.call(
                        @host.sequence(
                          @host.spread([
                            v(@web.call(@web.global("Array"), "from", [boot])),
                            @host.sequence([v("ai-lecture.json")]),
                          ]).cast(),
                        ),
                        "map",
                        [
                          v((name : V) => {
                            @host.sequence([name, v("application/json")])
                          }),
                        ],
                      ),
                    ]),
                  ),
                  @host.sequence([
                    @host.sequence([v("ai-speaker-script.html"), v("text/html")]),
                  ]),
                  @host.sequence([
                    @host.sequence([
                      v("ai-speaker-script.md"),
                      v("text/markdown"),
                    ]),
                  ]),
                  @host.sequence([@host.sequence([screenshot, v("image/jpeg")])]),
                ]).cast(),
              ),
              "map",
              [
                v((arg_0 : V) => {
                  v(
                    @web.promise(() => {
                      let group_13281 : V = arg_0
                      let name : V = @web.opt(group_13281, "0")
                      let content_type : V = @web.opt(group_13281, "1")
                      @host.sequence([
                        name,
                        obj([
                          ("contentType", content_type),
                          (
                            "body",
                            await_value(
                              @host.invoke(read_file, [
                                @web.create("URL", [
                                  v("./" + string(name)),
                                  @web.opt(file_meta, "url"),
                                ]),
                              ]),
                            ),
                          ),
                        ]),
                      ])
                    }),
                  )
                }),
              ],
            ),
          ]),
        ),
      ])
      let index : V = await_value(
        @host.invoke(read_file, [
          @web.create("URL", [v("./index.html"), @web.opt(file_meta, "url")]),
          v("utf8"),
        ]),
      )
      let mut active : V = @host.lookup(releases, v(0))
      let browser : V = await_value(
        @web.call(chromium, "launch", [
          obj([
            ("headless", v(true)),
            (
              "executablePath",
              @host.fallback(
                @web.opt(
                  @web.opt(@web.global("process"), "env"),
                  "LUNANEXA_CHROME",
                ),
                () => @web.undef(),
              ),
            ),
          ]),
        ]),
      )
      defer @async.protect_from_cancel(() => {
        await_value(@web.call(browser, "close", [])) |> ignore
      })

      let context : V = await_value(@web.call(browser, "newContext", []))
      await_value(
        @web.call(context, "route", [
          v("**/*"),
          v((route : V) => {
            let group_13747 : V = @web.create("URL", [
              @web.call(@web.call(route, "request", []), "url", []),
            ])
            let pathname : V = @web.opt(group_13747, "pathname")
            if truthy(v(same(pathname, docs))) {
              let body : V = @web.call(
                @web.call(index, "replace", [
                  v("data-coursebook-ask=\"disabled\""),
                  v("data-coursebook-ask=\"enabled\""),
                ]),
                "replace",
                [
                  @web.create("RegExp", [
                    v("\"\\.\\/([^\"?]+)\\?v=[^\"]+\""),
                    v("g"),
                  ]),
                  v((attribute : V, name : V) => {
                    if truthy(@web.call(files, "has", [name])) {
                      v(
                        "\"" +
                        string(@host.invoke(prefix, [active])) +
                        string(name) +
                        "\"",
                      )
                    } else {
                      attribute
                    }
                  }),
                ],
              )
              return @web.call(route, "fulfill", [
                obj([("contentType", v("text/html")), ("body", body)]),
              ])
            }
            if truthy(v(same(pathname, v(string(docs) + "api/coursebook/ask")))) {
              return @web.call(route, "fulfill", [
                obj([
                  (
                    "json",
                    obj([
                      ("ok", v(true)),
                      ("answer", v("Use coursebook search.")),
                      ("confidence", v("supported")),
                      ("citations", @host.sequence([])),
                    ]),
                  ),
                ]),
              ])
            }
            let release : V = @web.call(releases, "find", [
              v((id : V) => {
                @web.call(pathname, "startsWith", [@host.invoke(prefix, [id])])
              }),
            ])
            let name : V = @host.then_value(release, () => {
              @web.call(pathname, "slice", [
                @web.opt(@host.invoke(prefix, [release]), "length"),
              ])
            })
            if truthy(v(!truthy(@web.call(files, "has", [name])))) {
              return @web.call(route, "fulfill", [obj([("status", v(404))])])
            }
            let asset : V = @web.call(files, "get", [name])
            if truthy(v(same(name, v("ai-speaker-script.html")))) {
              let body : V = @web.call(
                @web.call(@web.opt(asset, "body"), "toString", [v("utf8")]),
                "replaceAll",
                [v("href=\"./?"), v("href=\"../../?")],
              )
              return @web.call(route, "fulfill", [
                @host.merge([obj([]), asset, obj([("body", body)])]),
              ])
            }
            return @web.call(route, "fulfill", [asset])
          }),
        ]),
      )
      |> ignore
      let open_guide : V = v((query : V, release : V) => {
        v(
          @web.promise(() => {
            let page : V = await_value(@web.call(context, "newPage", []))
            let paths : V = @host.sequence([])
            @web.call(page, "on", [
              v("request"),
              v((request : V) => {
                @web.call(paths, "push", [
                  @web.opt(
                    @web.create("URL", [@web.call(request, "url", [])]),
                    "pathname",
                  ),
                ])
                |> ignore
                @web.undef()
              }),
            ])
            |> ignore
            await_value(
              @web.call(page, "goto", [
                v(string(origin) + string(docs) + string(query)),
              ]),
            )
            |> ignore
            await_value(
              @web.call(
                @web.call(page, "locator", [v("[data-article]")]),
                "waitFor",
                [],
              ),
            )
            |> ignore
            let boot_requests : V = @web.call(paths, "filter", [
              v((path : V) => {
                @web.call(boot, "includes", [
                  @web.call(@web.call(path, "split", [v("/")]), "at", [
                    v(-number(v(1))),
                  ]),
                ])
              }),
            ])
            @web.call(assertion, "deepEqual", [
              @web.call(boot_requests, "sort", []),
              @web.call(
                @web.call(boot, "map", [
                  v((name : V) => {
                    @host.combine(@host.invoke(prefix, [release]), name)
                  }),
                ]),
                "sort",
                [],
              ),
            ])
            |> ignore
            @web.call(assertion, "ok", [
              v(
                !truthy(
                  @web.call(paths, "some", [
                    v((path : V) => {
                      @web.call(path, "endsWith", [v("/ai-lecture.json")])
                    }),
                  ]),
                ),
              ),
            ])
            |> ignore
            return obj([("page", page), ("paths", paths)])
          }),
        )
      })
      let old : V = await_value(
        @host.invoke(open_guide, [
          v("?page=ai-start"),
          @host.lookup(releases, v(0)),
        ]),
      )
      @web.call(assertion, "equal", [
        @web.opt(
          @web.create("URL", [
            await_value(
              @web.call(
                @web.call(@web.opt(old, "page"), "locator", [
                  v("[data-course-manuscript]"),
                ]),
                "getAttribute",
                [v("href")],
              ),
            ),
            @web.call(@web.opt(old, "page"), "url", []),
          ]),
          "pathname",
        ),
        @host.combine(
          @host.invoke(prefix, [@host.lookup(releases, v(0))]),
          v("ai-speaker-script.html"),
        ),
      ])
      |> ignore
      ({
        active = @host.lookup(releases, v(1))
        active
      })
      |> ignore
      let current : V = await_value(
        @host.invoke(open_guide, [
          v("?page=operator-console&view=advanced"),
          @host.lookup(releases, v(1)),
        ]),
      )
      @web.call(assertion, "equal", [
        @web.opt(
          @web.create("URL", [
            await_value(
              @web.call(
                @web.call(@web.opt(current, "page"), "locator", [
                  v(".coursebook-image img"),
                ]),
                "getAttribute",
                [v("src")],
              ),
            ),
            @web.call(@web.opt(current, "page"), "url", []),
          ]),
          "pathname",
        ),
        @host.combine(
          @host.invoke(prefix, [@host.lookup(releases, v(1))]),
          screenshot,
        ),
      ])
      |> ignore
      @web.call(assertion, "ok", [
        v(
          !truthy(
            @web.call(@web.opt(current, "paths"), "includes", [
              @host.combine(docs, v("api/coursebook/ask")),
            ]),
          ),
        ),
      ])
      |> ignore
      await_value(
        @web.call(
          @web.call(@web.opt(current, "page"), "locator", [v("[data-open-pet]")]),
          "click",
          [],
        ),
      )
      |> ignore
      await_value(
        @web.call(
          @web.call(@web.opt(current, "page"), "locator", [
            v("[data-pet-input]"),
          ]),
          "fill",
          [v("How do I open a guide?")],
        ),
      )
      |> ignore
      let ask : V = @web.call(@web.opt(current, "page"), "waitForRequest", [
        v((request : V) => v(same(@web.call(request, "method", []), v("POST")))),
      ])
      await_value(
        @web.call(
          @web.call(@web.opt(current, "page"), "locator", [
            v("[data-pet-submit]"),
          ]),
          "click",
          [],
        ),
      )
      |> ignore
      @web.call(assertion, "equal", [
        @web.opt(
          @web.create("URL", [@web.call(await_value(ask), "url", [])]),
          "pathname",
        ),
        @host.combine(docs, v("api/coursebook/ask")),
      ])
      |> ignore
      await_value(
        @web.call(
          @web.call(
            @web.call(@web.opt(current, "page"), "locator", [
              v("[data-pet-thread] [data-role=\"assistant\"]"),
            ]),
            "filter",
            [obj([("hasText", v("Use coursebook search."))])],
          ),
          "waitFor",
          [],
        ),
      )
      |> ignore
      await_value(
        @web.call(
          @web.call(@web.opt(old, "page"), "locator", [v("[data-open-lecture]")]),
          "click",
          [],
        ),
      )
      |> ignore
      let presentation : V = @web.call(@web.opt(old, "page"), "locator", [
        v(".lecture-shell[data-slide-id]"),
      ])
      await_value(@web.call(presentation, "waitFor", [])) |> ignore
      @web.call(assertion, "equal", [
        @web.opt(
          @web.create("URL", [@web.call(@web.opt(old, "page"), "url", [])]),
          "pathname",
        ),
        docs,
      ])
      |> ignore
      @web.call(assertion, "deepEqual", [
        @web.call(@web.opt(old, "paths"), "filter", [
          v((path : V) => @web.call(path, "endsWith", [v("/ai-lecture.json")])),
        ]),
        @host.sequence([
          @host.combine(
            @host.invoke(prefix, [@host.lookup(releases, v(0))]),
            v("ai-lecture.json"),
          ),
        ]),
      ])
      |> ignore
      let manuscript_href : V = await_value(
        @web.call(
          @web.call(presentation, "locator", [v(".speaker-script-links a")]),
          "getAttribute",
          [v("href")],
        ),
      )
      let manuscript : V = @web.create("URL", [
        manuscript_href,
        @web.call(@web.opt(old, "page"), "url", []),
      ])
      @web.call(assertion, "equal", [
        @web.opt(manuscript, "pathname"),
        @host.combine(
          @host.invoke(prefix, [@host.lookup(releases, v(0))]),
          v("ai-speaker-script.html"),
        ),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        @web.opt(manuscript, "hash"),
        @host.combine(
          v("#"),
          await_value(
            @web.call(presentation, "getAttribute", [v("data-slide-id")]),
          ),
        ),
      ])
      |> ignore
      let manuscript_page : V = await_value(@web.call(context, "newPage", []))
      await_value(
        @web.call(manuscript_page, "goto", [@web.opt(manuscript, "href")]),
      )
      |> ignore
      let download : V = @web.call(manuscript_page, "waitForEvent", [
        v("download"),
      ])
      await_value(
        @web.call(
          @web.call(manuscript_page, "getByRole", [
            v("link"),
            obj([("name", v("下载 Markdown")), ("exact", v(true))]),
          ]),
          "click",
          [],
        ),
      )
      |> ignore
      @web.call(assertion, "equal", [
        @web.opt(
          @web.create("URL", [@web.call(await_value(download), "url", [])]),
          "pathname",
        ),
        @host.combine(
          @host.invoke(prefix, [@host.lookup(releases, v(0))]),
          v("ai-speaker-script.md"),
        ),
      ])
      |> ignore
      let back : V = @web.call(manuscript_page, "locator", [
        v("a[href*=\"?page=ai-course-map\"]"),
      ])
      await_value(@web.call(back, "click", [])) |> ignore
      await_value(
        @web.call(manuscript_page, "waitForURL", [
          v(string(origin) + string(docs) + "?page=ai-course-map"),
        ]),
      )
      |> ignore
      await_value(
        @web.call(
          @web.call(manuscript_page, "locator", [v("[data-article]")]),
          "waitFor",
          [],
        ),
      )
      |> ignore
      @web.undef()
    }),
  )
}

///|
/// static docs hide service controls and keep search and the diagnostics return link usable
fn check_static_docs_hide_service_controls_and() -> V {
  v(
    @web.promise(() => {
      let require : V = @host.invoke(create_require, [
        @web.opt(file_meta, "url"),
      ])
      let group_18131 : V = @host.invoke(require, [
        @host.fallback(
          @web.opt(
            @web.opt(@web.global("process"), "env"),
            "LUNANEXA_PLAYWRIGHT",
          ),
          () => v("playwright"),
        ),
      ])
      let chromium : V = @web.opt(group_18131, "chromium")
      let browser : V = await_value(
        @web.call(chromium, "launch", [
          obj([
            ("headless", v(true)),
            (
              "executablePath",
              @host.fallback(
                @web.opt(
                  @web.opt(@web.global("process"), "env"),
                  "LUNANEXA_CHROME",
                ),
                () => @web.undef(),
              ),
            ),
          ]),
        ]),
      )
      let origin : V = @web.call(
        @host.fallback(
          @web.opt(
            @web.opt(@web.global("process"), "env"),
            "COURSEBOOK_PREVIEW_ORIGIN",
          ),
          () => v("http://127.0.0.1:4396"),
        ),
        "replace",
        [@web.create("RegExp", [v("\\/$"), v("")]), v("")],
      )
      defer @async.protect_from_cancel(() => {
        await_value(@web.call(browser, "close", [])) |> ignore
      })

      let page : V = await_value(
        @web.call(browser, "newPage", [
          obj([("viewport", obj([("width", v(390)), ("height", v(844))]))]),
        ]),
      )
      let api_paths : V = @host.sequence([])
      @web.call(page, "on", [
        v("request"),
        v((request : V) => {
          let group_18591 : V = @web.create("URL", [
            @web.call(request, "url", []),
          ])
          let pathname : V = @web.opt(group_18591, "pathname")
          if truthy(@web.call(pathname, "includes", [v("/api/coursebook/")])) {
            @web.call(api_paths, "push", [pathname]) |> ignore
          }
          @web.undef()
        }),
      ])
      |> ignore
      await_value(
        @web.call(page, "goto", [
          v(string(origin) + "/?page=enterprise-portal-day-one"),
        ]),
      )
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "locator", [v("[data-article]")]),
          "waitFor",
          [],
        ),
      )
      |> ignore
      @web.call(assertion, "equal", [
        await_value(
          @web.call(
            @web.call(page, "locator", [v("[data-open-pet]")]),
            "isVisible",
            [],
          ),
        ),
        v(false),
      ])
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "locator", [v("[data-open-search]")]),
          "click",
          [],
        ),
      )
      |> ignore
      await_value(
        @web.call(@web.call(page, "getByRole", [v("searchbox")]), "waitFor", []),
      )
      |> ignore
      await_value(
        @web.call(@web.call(page, "getByRole", [v("searchbox")]), "press", [
          v("Escape"),
        ]),
      )
      |> ignore
      await_value(@web.call(page, "goto", [v(string(origin) + "/admin.html")]))
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "getByText", [
            v("此入口未启用指南诊断。"),
            obj([("exact", v(true))]),
          ]),
          "waitFor",
          [],
        ),
      )
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "locator", [v("[data-locale]")]),
          "selectOption",
          [v("en")],
        ),
      )
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "getByText", [
            v("Diagnostics are unavailable on this site."),
            obj([("exact", v(true))]),
          ]),
          "waitFor",
          [],
        ),
      )
      |> ignore
      for
        name in @host.entries(
          @host.sequence([
            v("refresh"),
            v("loading"),
            v("error"),
            v("dashboard"),
          ]),
        ) {
        @web.call(assertion, "equal", [
          await_value(
            @web.call(
              @web.call(page, "locator", [v("[data-" + string(name) + "]")]),
              "isVisible",
              [],
            ),
          ),
          v(false),
          name,
        ])
        |> ignore
      }
      await_value(
        @web.call(
          @web.call(page, "getByRole", [
            v("link"),
            obj([("name", v("Back to guide")), ("exact", v(true))]),
          ]),
          "click",
          [],
        ),
      )
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "locator", [v("[data-article]")]),
          "waitFor",
          [],
        ),
      )
      |> ignore
      @web.call(assertion, "equal", [
        @web.opt(@web.create("URL", [@web.call(page, "url", [])]), "pathname"),
        @web.opt(@web.create("URL", [v(string(origin) + "/")]), "pathname"),
      ])
      |> ignore
      @web.call(assertion, "deepEqual", [api_paths, @host.sequence([])])
      |> ignore
      @web.undef()
    }),
  )
}

///|
/// ordinary guide and course directory recover from optional classroom asset failures
fn check_ordinary_guide_and_course_directory_recover() -> V {
  v(
    @web.promise(() => {
      let require : V = @host.invoke(create_require, [
        @web.opt(file_meta, "url"),
      ])
      let group_20032 : V = @host.invoke(require, [
        @host.fallback(
          @web.opt(
            @web.opt(@web.global("process"), "env"),
            "LUNANEXA_PLAYWRIGHT",
          ),
          () => v("playwright"),
        ),
      ])
      let chromium : V = @web.opt(group_20032, "chromium")
      let browser : V = await_value(
        @web.call(chromium, "launch", [
          obj([
            ("headless", v(true)),
            (
              "executablePath",
              @host.fallback(
                @web.opt(
                  @web.opt(@web.global("process"), "env"),
                  "LUNANEXA_CHROME",
                ),
                () => @web.undef(),
              ),
            ),
          ]),
        ]),
      )
      let origin : V = @web.call(
        @host.fallback(
          @web.opt(
            @web.opt(@web.global("process"), "env"),
            "COURSEBOOK_PREVIEW_ORIGIN",
          ),
          () => v("http://127.0.0.1:4396"),
        ),
        "replace",
        [@web.create("RegExp", [v("\\/$"), v("")]), v("")],
      )
      defer @async.protect_from_cancel(() => {
        await_value(@web.call(browser, "close", [])) |> ignore
      })

      let missing_script : V = await_value(
        @web.call(browser, "newPage", [
          obj([("viewport", obj([("width", v(390)), ("height", v(844))]))]),
        ]),
      )
      let errors : V = @host.sequence([])
      @web.call(missing_script, "on", [
        v("pageerror"),
        v((error : V) => @web.call(errors, "push", [@web.opt(error, "message")])),
      ])
      |> ignore
      await_value(
        @web.call(missing_script, "route", [
          v((url : V) => {
            @web.call(@web.opt(url, "pathname"), "endsWith", [v("/lecture.js")])
          }),
          v((route : V) => @web.call(route, "abort", [])),
        ]),
      )
      |> ignore
      await_value(
        @web.call(missing_script, "goto", [
          v(string(origin) + "/?page=ai-course-map"),
        ]),
      )
      |> ignore
      let concept : V = @web.call(
        @web.call(missing_script, "locator", [v("[data-page-body]")]),
        "getByRole",
        [v("link"), obj([("name", v("输入文字，生成文字"))])],
      )
      await_value(@web.call(concept, "waitFor", [])) |> ignore
      await_value(@web.call(concept, "click", [])) |> ignore
      @web.call(assertion, "equal", [
        @web.call(
          @web.opt(
            @web.create("URL", [@web.call(missing_script, "url", [])]),
            "searchParams",
          ),
          "get",
          [v("page")],
        ),
        v("ai-start"),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        @web.opt(
          @web.create("URL", [@web.call(missing_script, "url", [])]),
          "hash",
        ),
        v("#concept-text-in-text-out"),
      ])
      |> ignore
      @web.call(assertion, "ok", [
        await_value(
          @web.call(
            @web.call(missing_script, "locator", [
              v("#concept-text-in-text-out"),
            ]),
            "isVisible",
            [],
          ),
        ),
      ])
      |> ignore
      await_value(
        @web.call(
          @web.call(missing_script, "locator", [v("[data-open-lecture]")]),
          "click",
          [],
        ),
      )
      |> ignore
      @web.call(assertion, "match", [
        await_value(
          @web.call(
            @web.call(missing_script, "locator", [v("[data-toast]")]),
            "innerText",
            [],
          ),
        ),
        @web.create("RegExp", [v("刷新后重试"), v("")]),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        await_value(
          @web.call(
            @web.call(missing_script, "locator", [v("[data-error]")]),
            "isVisible",
            [],
          ),
        ),
        v(false),
      ])
      |> ignore
      await_value(@web.call(missing_script, "goBack", [])) |> ignore
      await_value(@web.call(concept, "waitFor", [])) |> ignore
      await_value(
        @web.call(
          @web.call(missing_script, "locator", [v("[data-open-search]")]),
          "click",
          [],
        ),
      )
      |> ignore
      let search : V = @web.call(missing_script, "getByRole", [v("searchbox")])
      await_value(@web.call(search, "fill", [v("ComfyUI")])) |> ignore
      await_value(@web.call(search, "press", [v("Enter")])) |> ignore
      @web.call(assertion, "equal", [
        @web.call(
          @web.opt(
            @web.create("URL", [@web.call(missing_script, "url", [])]),
            "searchParams",
          ),
          "get",
          [v("page")],
        ),
        v("comfyui-quickstart"),
      ])
      |> ignore
      let missing_deck : V = await_value(@web.call(browser, "newPage", []))
      @web.call(missing_deck, "on", [
        v("pageerror"),
        v((error : V) => @web.call(errors, "push", [@web.opt(error, "message")])),
      ])
      |> ignore
      let mut requests : V = v(0)
      await_value(
        @web.call(missing_deck, "route", [
          v((url : V) => {
            @web.call(@web.opt(url, "pathname"), "endsWith", [
              v("/ai-lecture.json"),
            ])
          }),
          v((route : V) => {
            ({
              requests = @host.combine(requests, v(1))
              requests
            })
            |> ignore
            if truthy(v(same(requests, v(1)))) {
              return @web.call(route, "fulfill", [obj([("status", v(503))])])
            }
            if truthy(v(same(requests, v(2)))) {
              return @web.call(route, "fulfill", [
                obj([
                  (
                    "json",
                    obj([
                      ("contract_version", v("lunanexa.ai-lecture.v1")),
                      ("lessons", @host.sequence([])),
                    ]),
                  ),
                ]),
              ])
            }
            return @web.call(route, "continue", [])
          }),
        ]),
      )
      |> ignore
      await_value(
        @web.call(missing_deck, "goto", [
          v(
            string(origin) +
            "/?page=ai-start&view=lecture&slide=text-in-text-out",
          ),
        ]),
      )
      |> ignore
      let toast : V = @web.call(missing_deck, "locator", [v("[data-toast]")])
      await_value(@web.call(toast, "waitFor", [])) |> ignore
      @web.call(assertion, "match", [
        await_value(@web.call(toast, "innerText", [])),
        @web.create("RegExp", [v("投屏加载失败"), v("")]),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        @web.call(
          @web.opt(
            @web.create("URL", [@web.call(missing_deck, "url", [])]),
            "searchParams",
          ),
          "has",
          [v("view")],
        ),
        v(false),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        @web.call(
          @web.opt(
            @web.create("URL", [@web.call(missing_deck, "url", [])]),
            "searchParams",
          ),
          "has",
          [v("slide")],
        ),
        v(false),
      ])
      |> ignore
      @web.call(assertion, "ok", [
        await_value(
          @web.call(
            @web.call(missing_deck, "locator", [v("[data-article]")]),
            "isVisible",
            [],
          ),
        ),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        await_value(
          @web.call(
            @web.call(missing_deck, "locator", [v("[data-error]")]),
            "isVisible",
            [],
          ),
        ),
        v(false),
      ])
      |> ignore
      let open_lecture : V = @web.call(missing_deck, "locator", [
        v("[data-open-lecture]"),
      ])
      await_value(@web.call(toast, "waitFor", [obj([("state", v("hidden"))])]))
      |> ignore
      await_value(@web.call(open_lecture, "click", [])) |> ignore
      await_value(@web.call(toast, "waitFor", [])) |> ignore
      @web.call(assertion, "match", [
        await_value(@web.call(toast, "innerText", [])),
        @web.create("RegExp", [v("投屏加载失败"), v("")]),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        await_value(
          @web.call(
            @web.call(missing_deck, "locator", [v(".lecture-shell")]),
            "count",
            [],
          ),
        ),
        v(0),
      ])
      |> ignore
      await_value(@web.call(open_lecture, "click", [])) |> ignore
      let classroom : V = @web.call(missing_deck, "locator", [
        v(".lecture-shell"),
      ])
      await_value(@web.call(classroom, "waitFor", [])) |> ignore
      @web.call(assertion, "equal", [
        await_value(@web.call(classroom, "getAttribute", [v("data-slide-id")])),
        v("text-in-text-out"),
      ])
      |> ignore
      @web.call(assertion, "equal", [requests, v(3)]) |> ignore
      await_value(@web.call(missing_deck, "goBack", [])) |> ignore
      await_value(
        @web.call(classroom, "waitFor", [obj([("state", v("detached"))])]),
      )
      |> ignore
      @web.call(assertion, "ok", [
        await_value(
          @web.call(
            @web.call(missing_deck, "locator", [v("[data-article]")]),
            "isVisible",
            [],
          ),
        ),
      ])
      |> ignore
      await_value(@web.call(missing_deck, "goForward", [])) |> ignore
      await_value(@web.call(classroom, "waitFor", [])) |> ignore
      @web.call(assertion, "equal", [requests, v(3)]) |> ignore
      @web.call(assertion, "deepEqual", [errors, @host.sequence([])]) |> ignore
      @web.undef()
    }),
  )
}

///|
/// speaker manuscripts follow the complete class and drive its real diagrams
fn check_speaker_manuscripts_follow_the_complete_class() -> V {
  v(
    @web.promise(() => {
      let require : V = @host.invoke(create_require, [
        @web.opt(file_meta, "url"),
      ])
      let group_23950 : V = @host.invoke(require, [
        @host.fallback(
          @web.opt(
            @web.opt(@web.global("process"), "env"),
            "LUNANEXA_PLAYWRIGHT",
          ),
          () => v("playwright"),
        ),
      ])
      let chromium : V = @web.opt(group_23950, "chromium")
      let browser : V = await_value(
        @web.call(chromium, "launch", [
          obj([
            ("headless", v(true)),
            (
              "executablePath",
              @host.fallback(
                @web.opt(
                  @web.opt(@web.global("process"), "env"),
                  "LUNANEXA_CHROME",
                ),
                () => @web.undef(),
              ),
            ),
          ]),
        ]),
      )
      let origin : V = @host.fallback(
        @web.opt(
          @web.opt(@web.global("process"), "env"),
          "COURSEBOOK_PREVIEW_ORIGIN",
        ),
        () => v("http://127.0.0.1:4396"),
      )
      let custom = @web.field(
        @web.get(@web.global("process"), "env"),
        "LUNANEXA_BROWSER_OUTPUT",
      )
      let output : V = if custom == "" {
        @web.create("URL", [
          v("../output/ai-course-speaker-20261116/"),
          @web.opt(file_meta, "url"),
        ])
      } else {
        @web.call(@testkit.require_module("node:url"), "pathToFileURL", [
          v(custom + "/"),
        ])
      }
      await_value(@host.invoke(mkdir, [output, obj([("recursive", v(true))])]))
      |> ignore
      let data : V = @web.call(@web.global("JSON"), "parse", [
        await_value(
          @host.invoke(read_file, [
            @web.create("URL", [
              v("./ai-lecture.json"),
              @web.opt(file_meta, "url"),
            ]),
            v("utf8"),
          ]),
        ),
      ])
      let scripts : V = @web.call(
        @web.call(@web.global("Object"), "values", [
          @web.opt(data, "speaking_pages"),
        ]),
        "sort",
        [
          v((a : V, b : V) => {
            v(number(@web.opt(a, "number")) - number(@web.opt(b, "number")))
          }),
        ],
      )
      let errors : V = @host.sequence([])
      let walk : V = @host.sequence([])
      defer @async.protect_from_cancel(() => {
        await_value(@web.call(browser, "close", [])) |> ignore
      })

      let context : V = await_value(
        @web.call(browser, "newContext", [
          obj([
            ("viewport", obj([("width", v(1440)), ("height", v(1000))])),
            ("locale", v("zh-CN")),
          ]),
        ]),
      )
      let page : V = await_value(@web.call(context, "newPage", []))
      @web.call(page, "on", [
        v("pageerror"),
        v((error : V) => @web.call(errors, "push", [@web.opt(error, "message")])),
      ])
      |> ignore
      await_value(
        @web.call(page, "setViewportSize", [
          obj([("width", v(390)), ("height", v(844))]),
        ]),
      )
      |> ignore
      await_value(
        @web.call(page, "goto", [v(string(origin) + "/?page=ai-course-map")]),
      )
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "locator", [v("[data-course-manuscript]")]),
          "waitFor",
          [],
        ),
      )
      |> ignore
      @web.call(assertion, "ok", [
        await_value(
          @web.call(
            @web.call(page, "getByRole", [
              v("link"),
              obj([("name", v("逐页讲稿")), ("exact", v(true))]),
            ]),
            "isVisible",
            [],
          ),
        ),
      ])
      |> ignore
      @web.call(assertion, "ok", [metric(page, "widthFits")]) |> ignore
      await_value(
        @web.call(page, "screenshot", [
          obj([
            (
              "path",
              @web.opt(
                @web.create("URL", [v("preview-book-entry-mobile.png"), output]),
                "pathname",
              ),
            ),
          ]),
        ]),
      )
      |> ignore
      await_value(
        @web.call(page, "setViewportSize", [
          obj([("width", v(1440)), ("height", v(1000))]),
        ]),
      )
      |> ignore
      await_value(
        @web.call(page, "goto", [
          v(
            string(origin) +
            "/?view=lecture&slide=" +
            string(@web.opt(@host.lookup(scripts, v(0)), "id")) +
            "&page=" +
            string(@web.opt(@host.lookup(scripts, v(0)), "page_id")),
          ),
        ]),
      )
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "locator", [v(".lecture-shell")]),
          "waitFor",
          [],
        ),
      )
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "getByRole", [
            v("button"),
            obj([("name", v("讲稿")), ("exact", v(true))]),
          ]),
          "click",
          [],
        ),
      )
      |> ignore
      for script in @host.entries(scripts) {
        let shell : V = @web.call(page, "locator", [v(".lecture-shell")])
        @web.call(assertion, "equal", [
          await_value(@web.call(shell, "getAttribute", [v("data-slide-id")])),
          @web.opt(script, "id"),
        ])
        |> ignore
        let manuscript : V = @web.call(shell, "locator", [
          v(".speaker-verbatim"),
        ])
        @web.call(assertion, "ok", [
          @web.call(
            await_value(@web.call(manuscript, "innerText", [])),
            "includes",
            [@web.opt(script, "opening")],
          ),
          @web.opt(script, "id"),
        ])
        |> ignore
        @web.call(assertion, "ok", [
          @web.call(
            await_value(@web.call(manuscript, "innerText", [])),
            "includes",
            [@web.opt(script, "closing")],
          ),
          @web.opt(script, "id"),
        ])
        |> ignore
        @web.call(assertion, "equal", [
          await_value(
            @web.call(
              @web.call(manuscript, "locator", [v(".speaker-demo")]),
              "count",
              [],
            ),
          ),
          @web.opt(@web.opt(script, "steps"), "length"),
        ])
        |> ignore
        @web.call(assertion, "equal", [
          await_value(
            @web.call(
              @web.call(shell, "locator", [v(".speaker-preparation")]),
              "getAttribute",
              [v("open")],
            ),
          ),
          @values.absent,
        ])
        |> ignore
        let bounds = metric(page, "manuscript")
        @web.call(assertion, "ok", [
          v(
            number(@web.opt(bounds, "scroll")) <=
            number(@host.combine(@web.opt(bounds, "width"), v(1))),
          ),
          v(string(@web.opt(script, "id")) + " text overflow"),
        ])
        |> ignore
        for item in @host.entries(@web.opt(script, "steps")) {
          await_value(
            @web.call(
              @web.call(
                @web.call(manuscript, "locator", [v(".speaker-demo")]),
                "nth",
                [v(number(@web.opt(item, "step")) - number(v(1)))],
              ),
              "dispatchEvent",
              [v("click")],
            ),
          )
          |> ignore
          @web.call(assertion, "equal", [
            await_value(
              @web.call(
                @web.call(shell, "locator", [v(".teaching-figure")]),
                "getAttribute",
                [v("data-step")],
              ),
            ),
            @host.invoke(@web.global("String"), [@web.opt(item, "step")]),
            @web.opt(script, "id"),
          ])
          |> ignore
          @web.call(assertion, "equal", [
            await_value(
              @web.call(
                @web.call(manuscript, "locator", [v(".note-current")]),
                "getAttribute",
                [v("data-note-step")],
              ),
            ),
            @host.invoke(@web.global("String"), [@web.opt(item, "step")]),
          ])
          |> ignore
        }
        if truthy(v(same(@web.opt(script, "id"), v("expert-routing")))) {
          let select : V = @web.call(shell, "locator", [
            v(".board-control select"),
          ])
          await_value(@web.call(select, "selectOption", [v("B")])) |> ignore
          await_value(
            @web.call(
              @web.call(
                @web.call(manuscript, "locator", [v(".speaker-demo")]),
                "nth",
                [v(1)],
              ),
              "click",
              [],
            ),
          )
          |> ignore
          @web.call(assertion, "equal", [
            await_value(@web.call(select, "inputValue", [])),
            v("A"),
          ])
          |> ignore
        }
        if truthy(v(same(@web.opt(script, "id"), v("attention-context")))) {
          await_value(
            @web.call(page, "screenshot", [
              obj([
                (
                  "path",
                  @web.opt(
                    @web.create("URL", [v("preview-speaker-panel.png"), output]),
                    "pathname",
                  ),
                ),
              ]),
            ]),
          )
          |> ignore
        }
        @web.call(walk, "push", [
          obj([
            ("id", @web.opt(script, "id")),
            ("page", @web.opt(script, "number")),
            ("steps", @web.opt(@web.opt(script, "steps"), "length")),
            ("opening", v(true)),
            ("closing", v(true)),
          ]),
        ])
        |> ignore
        if truthy(v(number(@web.opt(script, "number")) < number(v(48)))) {
          await_value(
            @web.call(
              @web.call(shell, "getByRole", [
                v("button"),
                obj([("name", v("下一页 →")), ("exact", v(true))]),
              ]),
              "click",
              [],
            ),
          )
          |> ignore
        }
      }
      await_value(
        @web.call(
          @web.call(page, "getByRole", [
            v("button"),
            obj([("name", v("English")), ("exact", v(true))]),
          ]),
          "click",
          [],
        ),
      )
      |> ignore
      @web.call(assertion, "equal", [
        await_value(
          @web.call(
            @web.call(page, "locator", [v(".speaker-verbatim")]),
            "count",
            [],
          ),
        ),
        v(0),
      ])
      |> ignore
      @web.call(assertion, "ok", [
        await_value(
          @web.call(
            @web.call(page, "getByRole", [
              v("link"),
              obj([("name", v("Complete Chinese script")), ("exact", v(true))]),
            ]),
            "isVisible",
            [],
          ),
        ),
      ])
      |> ignore
      @web.call(assertion, "notEqual", [
        await_value(
          @web.call(
            @web.call(page, "locator", [v(".speaker-preparation")]),
            "getAttribute",
            [v("open")],
          ),
        ),
        @values.absent,
      ])
      |> ignore
      await_value(
        @web.call(page, "goto", [v(string(origin) + "/ai-speaker-script.html")]),
      )
      |> ignore
      @web.call(assertion, "equal", [
        await_value(
          @web.call(@web.call(page, "locator", [v("nav li")]), "count", []),
        ),
        v(48),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        await_value(
          @web.call(@web.call(page, "locator", [v(".script-page")]), "count", []),
        ),
        v(48),
      ])
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "locator", [v("nav a[href=\"#target-and-loss\"]")]),
          "click",
          [],
        ),
      )
      |> ignore
      @web.call(assertion, "equal", [
        @web.opt(@web.create("URL", [@web.call(page, "url", [])]), "hash"),
        v("#target-and-loss"),
      ])
      |> ignore
      await_value(
        @web.call(page, "screenshot", [
          obj([
            (
              "path",
              @web.opt(
                @web.create("URL", [v("preview-print-manuscript.png"), output]),
                "pathname",
              ),
            ),
          ]),
        ]),
      )
      |> ignore
      await_value(
        @web.call(page, "evaluate", [v(@testkit.read("browser-setup.js"))]),
      )
      |> ignore
      await_value(
        @web.call(
          @web.call(page, "getByRole", [
            v("button"),
            obj([("name", v("打印讲稿")), ("exact", v(true))]),
          ]),
          "click",
          [],
        ),
      )
      |> ignore
      @web.call(assertion, "equal", [metric(page, "printed"), v(true)])
      |> ignore
      let download : V = await_value(
        @web.call(@web.global("Promise"), "all", [
          @host.sequence([
            @web.call(page, "waitForEvent", [v("download")]),
            @web.call(
              @web.call(page, "getByRole", [
                v("link"),
                obj([("name", v("下载 Markdown")), ("exact", v(true))]),
              ]),
              "click",
              [],
            ),
          ]),
        ]),
      )
      @web.call(assertion, "equal", [
        @web.call(@host.lookup(download, v(0)), "suggestedFilename", []),
        v("ai-speaker-script.md"),
      ])
      |> ignore
      let source : V = await_value(
        @host.invoke(read_file, [
          @web.create("URL", [
            v("./ai-speaker-script.md"),
            @web.opt(file_meta, "url"),
          ]),
          v("utf8"),
        ]),
      )
      @web.call(assertion, "equal", [
        await_value(
          @host.invoke(read_file, [
            await_value(@web.call(@host.lookup(download, v(0)), "path", [])),
            v("utf8"),
          ]),
        ),
        source,
      ])
      |> ignore
      await_value(
        @web.call(page, "setViewportSize", [
          obj([("width", v(390)), ("height", v(844))]),
        ]),
      )
      |> ignore
      await_value(
        @web.call(page, "goto", [
          v(string(origin) + "/ai-speaker-script.html#target-and-loss"),
        ]),
      )
      |> ignore
      @web.call(assertion, "ok", [metric(page, "widthFits")]) |> ignore
      await_value(
        @web.call(page, "screenshot", [
          obj([
            (
              "path",
              @web.opt(
                @web.create("URL", [v("preview-manuscript-mobile.png"), output]),
                "pathname",
              ),
            ),
          ]),
        ]),
      )
      |> ignore
      await_value(
        @web.call(page, "emulateMedia", [obj([("media", v("print"))])]),
      )
      |> ignore
      @web.call(assertion, "equal", [
        await_value(
          @web.call(@web.call(page, "locator", [v("nav")]), "isVisible", []),
        ),
        v(false),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        await_value(
          @web.call(
            @web.call(page, "locator", [v(".script-toolbar")]),
            "isVisible",
            [],
          ),
        ),
        v(false),
      ])
      |> ignore
      @web.call(assertion, "ok", [
        await_value(
          @web.call(
            @web.call(page, "locator", [v("#target-and-loss")]),
            "isVisible",
            [],
          ),
        ),
      ])
      |> ignore
      @web.call(assertion, "deepEqual", [errors, @host.sequence([])]) |> ignore
      await_value(
        @host.invoke(write_file, [
          @web.create("URL", [v("browser-walk.json"), output]),
          @host.combine(
            @web.call(@web.global("JSON"), "stringify", [
              obj([
                ("origin", origin),
                ("pages", walk),
                (
                  "steps",
                  @web.call(walk, "reduce", [
                    v((n : V, p : V) => @host.combine(n, @web.opt(p, "steps"))),
                    v(0),
                  ]),
                ),
                ("errors", errors),
                ("printControls", v(true)),
                ("downloadBytesMatch", v(true)),
                ("mobileOverflow", v(false)),
              ]),
              @values.absent,
              v(2),
            ]),
            v("\n"),
          ),
        ]),
      )
      |> ignore
      @web.undef()
    }),
  )
}

///|
fn main {
  @host.invoke(test_value, [
    v(
      "model guide keeps client settings, copies and historical links in the right section",
    ),
    obj([
      (
        "skip",
        v(
          !same(
            @web.opt(
              @web.opt(@web.global("process"), "env"),
              "LUNANEXA_BROWSER_TEST",
            ),
            v("1"),
          ),
        ),
      ),
      ("timeout", v(30000)),
    ]),
    v(check_model_guide_keeps_client_settings_copies),
  ])
  |> ignore
  @host.invoke(test_value, [
    v(
      "guide search opens the first result with Enter and tolerates malformed legacy anchors",
    ),
    obj([
      (
        "skip",
        v(
          !same(
            @web.opt(
              @web.opt(@web.global("process"), "env"),
              "LUNANEXA_BROWSER_TEST",
            ),
            v("1"),
          ),
        ),
      ),
      ("timeout", v(30000)),
    ]),
    v(check_guide_search_opens_the_first_result),
  ])
  |> ignore
  @host.invoke(test_value, [
    v("bilingual first-day and WebIDE guides render clickable portal handoffs"),
    obj([
      (
        "skip",
        v(
          !same(
            @web.opt(
              @web.opt(@web.global("process"), "env"),
              "LUNANEXA_BROWSER_TEST",
            ),
            v("1"),
          ),
        ),
      ),
      ("timeout", v(30000)),
    ]),
    v(check_bilingual_first_day_and_webide_guides),
  ])
  |> ignore
  @host.invoke(test_value, [
    v(
      "docs keep startup and classroom assets on the release that served the tab",
    ),
    obj([
      (
        "skip",
        v(
          !same(
            @web.opt(
              @web.opt(@web.global("process"), "env"),
              "LUNANEXA_BROWSER_TEST",
            ),
            v("1"),
          ),
        ),
      ),
      ("timeout", v(30000)),
    ]),
    v(check_docs_keep_startup_and_classroom_assets),
  ])
  |> ignore
  @host.invoke(test_value, [
    v(
      "static docs hide service controls and keep search and the diagnostics return link usable",
    ),
    obj([
      (
        "skip",
        v(
          !same(
            @web.opt(
              @web.opt(@web.global("process"), "env"),
              "LUNANEXA_BROWSER_TEST",
            ),
            v("1"),
          ),
        ),
      ),
      ("timeout", v(30000)),
    ]),
    v(check_static_docs_hide_service_controls_and),
  ])
  |> ignore
  @host.invoke(test_value, [
    v(
      "ordinary guide and course directory recover from optional classroom asset failures",
    ),
    obj([
      (
        "skip",
        v(
          !same(
            @web.opt(
              @web.opt(@web.global("process"), "env"),
              "LUNANEXA_BROWSER_TEST",
            ),
            v("1"),
          ),
        ),
      ),
      ("timeout", v(30000)),
    ]),
    v(check_ordinary_guide_and_course_directory_recover),
  ])
  |> ignore
  @host.invoke(test_value, [
    v(
      "speaker manuscripts follow the complete class and drive its real diagrams",
    ),
    obj([
      (
        "skip",
        v(
          !same(
            @web.opt(
              @web.opt(@web.global("process"), "env"),
              "LUNANEXA_BROWSER_TEST",
            ),
            v("1"),
          ),
        ),
      ),
      ("timeout", v(180000)),
    ]),
    v(check_speaker_manuscripts_follow_the_complete_class),
  ])
  |> ignore
}
