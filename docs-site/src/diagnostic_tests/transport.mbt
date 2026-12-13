///|
let origin = "http://127.0.0.1:18443"

///|
async fn collect(fetcher : V) -> V {
  let request = obj([
    ("fetcher", fetcher),
    ("origin", v(origin)),
    ("operatorToken", v("operator-test-value")),
  ])
  let result : @js.Promise[V] = call("collectControllerDiagnostics", [request]).cast()
  result.wait()
}

///|
fn resolve(value : V) -> V {
  @web.call(@web.global("Promise"), "resolve", [value])
}

///|
fn transport_cases() -> Unit {
  scenario_async(
    "controller adapter uses only fixed read-only endpoints and never returns raw transport failures",
    () => {
      @js.Promise::from_async(() => {
        let calls : Array[(String, V)] = []
        fn fetcher(url : String, options : V) -> V {
          calls.push((url, options))
          let json = if url.has_suffix("/health") {
            "{\"status\":\"ok\"}"
          } else {
            "[]"
          }
          resolve(
            obj([
              ("ok", v(true)),
              ("status", v(200)),
              ("text", v(() => resolve(v(json)))),
            ]),
          )
        }
        let result = collect(v(fetcher))
        for key in ["health", "aggregate"] {
          expect(get(result, key + ".ok"), true)
        }
        expect(calls.length(), 2)
        expect(calls[0].0, origin + "/health")
        expect(calls[1].0, origin + "/v1/guide-diagnostics/aggregate")
        for (_, options) in calls {
          expect(get(options, "method"), "GET")
          expect(get(options, "redirect"), "error")
        }
        expect(get(calls[0].1, "headers.Authorization").is_undefined(), true)
        expect(
          get(calls[1].1, "headers.Authorization"),
          "Bearer operator-test-value",
        )
        expect(call("safeControllerUrl", [v(origin)]), true)
        expect(
          call("safeControllerUrl", [v("http://example.com:18443")]),
          false,
        )
        expect(
          call("safeControllerUrl", [v("https://control.internal"), v(true)]),
          true,
        )
        expect(
          call("safeControllerUrl", [
            v("https://user:pass@control.internal"),
            v(true),
          ]),
          false,
        )
      })
    },
  )
  scenario_async(
    "controller adapter cancels an oversized upstream before buffering the body",
    () => {
      @js.Promise::from_async(() => {
        let mut cancelled = 0
        let mut reads = 0
        fn fetcher() -> V {
          let source = obj([
            (
              "pull",
              v((controller : V) => {
                reads += 1
                @web.invoke(controller, "enqueue", [
                  @web.global("Uint8Array").new([300000]),
                ])
              }),
            ),
            ("cancel", v(() => cancelled += 1)),
          ])
          resolve(
            obj([
              ("ok", v(true)),
              ("status", v(200)),
              ("body", @web.global("ReadableStream").new([source])),
            ]),
          )
        }
        let result = collect(v(fetcher))
        for key in ["health", "aggregate"] {
          expect(get(result, key + ".error_code"), "ResponseTooLarge")
        }
        expect(cancelled, 2)
        expect(reads <= 4, true)
      })
    },
  )
  scenario_async(
    "stream responses reject malformed UTF-8 and preserve a valid JSON response",
    () => {
      @js.Promise::from_async(() => {
        fn fetcher(url : String) -> V {
          let body : V = if url.has_suffix("/health") {
            v("{\"value\":\"健康\"}")
          } else {
            @web.global("Uint8Array").new([([255] : FixedArray[Int32])])
          }
          resolve(@web.global("Response").new([body]))
        }
        let result = collect(v(fetcher))
        expect(get(result, "health.value.value"), "健康")
        expect(get(result, "aggregate.error_code"), "MalformedResponse")
      })
    },
  )
}
