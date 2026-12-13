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
let assertion : V = @testkit.require_module("node:assert/strict")

///|
let read_file : V = @web.get(
  @testkit.require_module("node:fs/promises"),
  "readFile",
)

///|
let create_require : V = @web.get(
  @testkit.require_module("node:module"),
  "createRequire",
)

///|
let test_value : V = @testkit.require_module("node:test")

///|
let vm : V = @testkit.require_module("node:vm")

///|
let require : V = @host.invoke(create_require, [@web.opt(file_meta, "url")])

///|
let group_241 : V = @host.invoke(require, [v("./lecture.js")])

///|
let flatten : V = @web.opt(group_241, "flatten")

///|
let pick : V = @web.opt(group_241, "pick")

///|
let point_along : V = @web.opt(group_241, "pointAlong")

///|
let index_items : V = @web.opt(group_241, "indexItems")

///|
let group_316 : V = @host.invoke(require, [v("./lecture-studio.js")])

///|
let probabilities : V = @web.opt(group_316, "probabilities")

///|
let choose : V = @web.opt(group_316, "choose")

///|
let training_step : V = @web.opt(group_316, "trainingStep")

///|
let sort_example : V = @web.opt(group_316, "sortExample")

///|
let scheduling : V = @web.opt(group_316, "scheduling")

///|
let weekend_choice : V = @web.opt(group_316, "weekendChoice")

///|
let weighted_mix : V = @web.opt(group_316, "weightedMix")

///|
let data : V = @web.call(@web.global("JSON"), "parse", [
  @web.call(@testkit.require_module("node:fs"), "readFileSync", [
    @web.create("URL", [v("./ai-lecture.json"), @web.opt(file_meta, "url")]),
    v("utf8"),
  ]),
])

///|
let book : V = @web.call(@web.global("JSON"), "parse", [
  @web.call(@testkit.require_module("node:fs"), "readFileSync", [
    @web.create("URL", [v("./coursebook.json"), @web.opt(file_meta, "url")]),
    v("utf8"),
  ]),
])

///|
let board : V = @host.invoke(require, [v("./whiteboard-studio.js")])

///|
/// a failed presentation load retries without caching bad data or opening an obsolete route
fn check_a_failed_presentation_load_retries_without() -> V {
  v(
    @web.promise(() => {
      let source : V = await_value(
        @host.invoke(read_file, [
          @web.create("URL", [v("./lecture.js"), @web.opt(file_meta, "url")]),
          v("utf8"),
        ]),
      )
      let origin : V = v("https://guide.example.test")
      let assets : V = v(
        string(origin) +
        "/docs/releases/" +
        string(@web.call(v("a"), "repeat", [v(64)])) +
        "/",
      )
      for
        element_1002 in @host.entries(
          @host.sequence([
            @host.sequence([v("./"), v("no-store")]),
            @host.sequence([assets, v("default")]),
          ]),
        ) {
        let group_1002 : V = element_1002
        let base : V = @web.opt(group_1002, "0")
        let cache : V = @web.opt(group_1002, "1")
        let location : V = obj([
          ("origin", origin),
          ("href", v(string(origin) + "/docs/?page=ai-start&view=lecture")),
        ])
        let mut requests : V = v(0)
        let context : V = @web.call(vm, "createContext", [
          obj([
            ("URL", @web.global("URL")),
            ("location", location),
            (
              "document",
              obj([
                (
                  "currentScript",
                  obj([
                    (
                      "src",
                      @web.opt(
                        @web.create("URL", [
                          v(string(base) + "lecture.js"),
                          @web.opt(location, "href"),
                        ]),
                        "href",
                      ),
                    ),
                  ]),
                ),
                ("addEventListener", v(() => @web.undef())),
              ]),
            ),
            ("window", obj([("addEventListener", v(() => @web.undef()))])),
            (
              "fetch",
              v((url : V, options : V) => {
                v(
                  @web.promise(() => {
                    @web.call(assertion, "equal", [
                      url,
                      v(string(base) + "ai-lecture.json"),
                    ])
                    |> ignore
                    @web.call(assertion, "equal", [
                      @web.opt(options, "cache"),
                      cache,
                    ])
                    |> ignore
                    ({
                      requests = @host.combine(requests, v(1))
                      requests
                    })
                    |> ignore
                    if truthy(v(same(requests, v(1)))) {
                      return obj([("ok", v(false))])
                    }
                    if truthy(v(same(requests, v(2)))) {
                      return obj([
                        ("ok", v(true)),
                        (
                          "json",
                          v(() => {
                            v(
                              @web.promise(() => {
                                obj([
                                  (
                                    "contract_version",
                                    @web.opt(data, "contract_version"),
                                  ),
                                  ("lessons", @host.sequence([])),
                                ])
                              }),
                            )
                          }),
                        ),
                      ])
                    }
                    @host.put(
                      location,
                      "href",
                      v(string(origin) + "/docs/?page=client-api"),
                    )
                    |> ignore
                    return obj([
                      ("ok", v(true)),
                      ("json", v(() => v(@web.promise(() => data)))),
                    ])
                  }),
                )
              }),
            ),
          ]),
        ])
        @web.call(vm, "runInContext", [source, context]) |> ignore
        let controller : V = @web.call(
          @web.opt(@web.opt(context, "window"), "LunaLecture"),
          "createController",
          [obj([])],
        )
        await_value(
          @web.call(assertion, "rejects", [
            @web.call(controller, "open", [v("ai-start")]),
            @web.create("RegExp", [v("Unable to load class"), v("")]),
          ]),
        )
        |> ignore
        await_value(
          @web.call(assertion, "rejects", [
            @web.call(controller, "open", [v("ai-start")]),
          ]),
        )
        |> ignore
        await_value(@web.call(controller, "open", [v("ai-start")])) |> ignore
        @web.call(assertion, "equal", [@web.opt(controller, "active"), v(false)])
        |> ignore
        @web.call(assertion, "equal", [requests, v(3)]) |> ignore
      }
      @web.undef()
    }),
  )
}

///|
/// board worked examples preserve their mathematics and reveal clipping
fn check_board_worked_examples_preserve_their_mathematics() -> V {
  @web.call(assertion, "deepEqual", [
    @web.call(board, "neuron", [v(2)]),
    obj([("sum", v(1.2)), ("output", v(1.2))]),
  ])
  |> ignore
  @web.call(assertion, "equal", [
    @web.opt(@web.call(board, "neuron", [v(-number(v(2)))]), "output"),
    v(0),
  ])
  |> ignore
  @web.call(assertion, "ok", [
    v(
      number(
        @web.call(@web.global("Math"), "abs", [
          v(
            number(@web.call(board, "probabilityLoss", [v(0.2)])) -
            number(v(1.609437912)),
          ),
        ]),
      ) <
      number(v(1.0e-8)),
    ),
  ])
  |> ignore
  @web.call(assertion, "ok", [
    v(
      number(@web.call(board, "probabilityLoss", [v(0.6)])) <
      number(@web.call(board, "probabilityLoss", [v(0.2)])),
    ),
  ])
  |> ignore
  @web.call(assertion, "deepEqual", [
    @web.call(board, "advantages", [@host.sequence([v(1), v(0)])]),
    obj([
      ("baseline", v(0.5)),
      ("values", @host.sequence([v(0.5), v(-number(v(0.5)))])),
    ]),
  ])
  |> ignore
  @web.call(assertion, "equal", [
    @web.opt(@web.call(board, "allocation", [v(4)]), "loss"),
    v(1),
  ])
  |> ignore
  @web.call(assertion, "ok", [
    v(
      number(@web.opt(@web.call(board, "allocation", [v(16)]), "loss")) >
      number(@web.opt(@web.call(board, "allocation", [v(4)]), "loss")),
    ),
  ])
  |> ignore
  @web.call(assertion, "equal", [
    @web.opt(@web.call(board, "allocation", [v(8)]), "d"),
    v(2),
  ])
  |> ignore
  let a : V = @web.call(board, "route", [
    @host.sequence([v(0.5), v(0.2), v(0.25), v(0.05)]),
  ])
  let b : V = @web.call(board, "route", [
    @host.sequence([v(0.05), v(0.45), v(0.1), v(0.4)]),
  ])
  @web.call(assertion, "deepEqual", [
    @web.opt(a, "selected"),
    @host.sequence([v(0), v(2)]),
  ])
  |> ignore
  @web.call(assertion, "deepEqual", [
    @web.opt(b, "selected"),
    @host.sequence([v(1), v(3)]),
  ])
  |> ignore
  @web.call(assertion, "ok", [
    v(
      number(
        @web.call(@web.global("Math"), "abs", [
          v(
            number(@web.opt(a, "output")) -
            number(v(number(v(8)) / number(v(3)))),
          ),
        ]),
      ) <
      number(v(1.0e-9)),
    ),
  ])
  |> ignore
  @web.call(assertion, "ok", [
    v(
      number(
        @web.call(@web.global("Math"), "abs", [
          v(
            number(
              @web.call(@web.opt(a, "weights"), "reduce", [
                v((x : V, y : V) => @host.combine(x, y)),
              ]),
            ) -
            number(v(1)),
          ),
        ]),
      ) <
      number(v(1.0e-9)),
    ),
  ])
  |> ignore
  @web.call(assertion, "deepEqual", [
    @web.call(
      @web.call(board, "quantize", [
        @host.sequence([v(1.23), v(-number(v(0.78))), v(0.41)]),
        v(0.25),
      ]),
      "map",
      [v((v_value : V) => @web.opt(v_value, "code"))],
    ),
    @host.sequence([v(5), v(-number(v(3))), v(2)]),
  ])
  |> ignore
  let clipped : V = @host.lookup(
    @web.call(board, "quantize", [@host.sequence([v(1.23)]), v(0.125)]),
    v(0),
  )
  @web.call(assertion, "equal", [@web.opt(clipped, "code"), v(7)]) |> ignore
  @web.call(assertion, "equal", [@web.opt(clipped, "clipped"), v(true)])
  |> ignore
  @web.call(assertion, "equal", [@web.opt(clipped, "restored"), v(0.875)])
  |> ignore
  @web.undef()
}

///|
/// all source points are primary content in normal chapters and the main presentation
fn check_all_source_points_are_primary_content() -> V {
  v(
    @web.promise(() => {
      let coverage : V = @web.call(@web.global("JSON"), "parse", [
        await_value(
          @host.invoke(read_file, [
            @web.create("URL", [
              v("../docs/ai-whiteboard-coverage.json"),
              @web.opt(file_meta, "url"),
            ]),
            v("utf8"),
          ]),
        ),
      ])
      let zh : V = @web.call(@web.global("JSON"), "parse", [
        await_value(
          @host.invoke(read_file, [
            @web.create("URL", [
              v("./coursebook.zh-CN.json"),
              @web.opt(file_meta, "url"),
            ]),
            v("utf8"),
          ]),
        ),
      ])
      let groups : V = @web.opt(
        @host.lookup(
          @web.opt(
            @web.call(@web.opt(book, "pages"), "find", [
              v((p : V) => v(same(@web.opt(p, "id"), v("ai-course-map")))),
            ]),
            "blocks",
          ),
          v(0),
        ),
        "groups",
      )
      let items : V = @host.invoke(index_items, [groups])
      let frames : V = @web.call(@host.invoke(flatten, [data]), "filter", [
        v((f : V) => @web.opt(f, "visual")),
      ])
      @web.call(assertion, "equal", [@web.opt(items, "length"), v(60)])
      |> ignore
      @web.call(assertion, "equal", [
        @web.opt(coverage, "mapped_points"),
        v(186),
      ])
      |> ignore
      @web.call(assertion, "equal", [@web.opt(coverage, "sections"), v(47)])
      |> ignore
      @web.call(assertion, "equal", [
        @web.opt(coverage, "integration"),
        v("primary-curriculum"),
      ])
      |> ignore
      @web.call(assertion, "deepEqual", [
        @web.call(@web.opt(coverage, "images"), "map", [
          v((i : V) => @web.opt(i, "download_rank")),
        ]),
        @host.sequence([v(7), v(6), v(5), v(4), v(3), v(2), v(1)]),
      ])
      |> ignore
      @web.call(assertion, "ok", [
        v(
          !truthy(
            @web.call(@web.opt(book, "pages"), "some", [
              v((page : V) => {
                @web.call(@web.opt(page, "id"), "startsWith", [v("ai-board-")])
              }),
            ]),
          ),
        ),
      ])
      |> ignore
      @web.call(assertion, "ok", [
        v(
          !truthy(
            @web.call(@web.opt(book, "navigation"), "some", [
              v((group : V) => {
                v(same(@web.opt(group, "id"), v("ai-board-notes")))
              }),
            ]),
          ),
        ),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        @web.opt(@web.opt(data, "curriculum"), "primary_minutes"),
        v(78),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        @web.opt(@web.opt(data, "curriculum"), "support_minutes"),
        v(27),
      ])
      |> ignore
      for point in @host.entries(@web.opt(coverage, "points")) {
        let page : V = @web.call(@web.opt(book, "pages"), "find", [
          v((p : V) => v(same(@web.opt(p, "id"), @web.opt(point, "page_id")))),
        ])
        let localized : V = @host.lookup(
          @web.opt(zh, "pages"),
          @web.opt(point, "page_id"),
        )
        for projection in @host.entries(@host.sequence([page, localized])) {
          @web.call(assertion, "ok", [
            @web.call(@web.opt(projection, "blocks"), "some", [
              v((block : V) => {
                @host.then_value(
                  v(same(@web.opt(block, "kind"), v("heading"))),
                  () => {
                    v(same(@web.opt(block, "id"), @web.opt(point, "anchor")))
                  },
                )
              }),
            ]),
            @web.opt(point, "id"),
          ])
          |> ignore
        }
        @web.call(assertion, "ok", [
          @web.call(items, "some", [
            v((item : V) => {
              @host.then_value(
                v(same(@web.opt(item, "id"), @web.opt(point, "section_id"))),
                () => {
                  v(
                    same(
                      @web.opt(item, "slide_id"),
                      @web.opt(point, "slide_id"),
                    ),
                  )
                },
              )
            }),
          ]),
        ])
        |> ignore
        let frame : V = @web.call(frames, "find", [
          v((frame : V) => {
            v(same(@web.opt(frame, "id"), @web.opt(point, "slide_id")))
          }),
        ])
        @web.call(assertion, "ok", [
          @host.optional_method(
            @web.opt(frame, "source_sections"),
            "includes",
            [@web.opt(point, "section_id")],
          ),
          @web.opt(point, "id"),
        ])
        |> ignore
        @web.call(assertion, "ok", [
          v(
            number(
              @web.opt(
                @web.opt(@web.opt(frame, "primary_notes"), "zh"),
                "length",
              ),
            ) >
            number(v(0)),
          ),
        ])
        |> ignore
      }
      for lesson in @host.entries(@web.opt(data, "lessons")) {
        for
          section in @host.entries(
            @web.call(@web.opt(lesson, "sections"), "filter", [
              v((s : V) => @web.opt(s, "primary")),
            ]),
          ) {
          let frame : V = @web.call(@web.opt(lesson, "slides"), "find", [
            v((f : V) => {
              v(same(@web.opt(f, "id"), @web.opt(section, "slide_id")))
            }),
          ])
          for paragraph in @host.entries(@web.opt(section, "paragraphs")) {
            @web.call(assertion, "ok", [
              @web.call(
                @web.opt(@web.opt(frame, "primary_notes"), "zh"),
                "includes",
                [@host.lookup(paragraph, v(0))],
              ),
              @web.opt(section, "id"),
            ])
            |> ignore
            @web.call(assertion, "ok", [
              @web.call(
                @web.opt(@web.opt(frame, "primary_notes"), "en"),
                "includes",
                [@host.lookup(paragraph, v(1))],
              ),
              @web.opt(section, "id"),
            ])
            |> ignore
          }
        }
      }
      for
        term in @host.entries(
          @host.sequence([
            v("MoE"),
            v("量化"),
            v("Advantage"),
            v("FP16"),
            v("NPC"),
            v("Mid-training"),
            v("NVLink"),
          ]),
        ) {
        @web.call(assertion, "ok", [
          v(
            number(
              @web.opt(@host.invoke(index_items, [groups, term]), "length"),
            ) >
            number(v(0)),
          ),
          term,
        ])
        |> ignore
      }
      for reading in @host.entries(@web.opt(coverage, "uncertain_readings")) {
        @web.call(assertion, "ok", [
          @web.call(items, "some", [
            v((item : V) => {
              v(same(@web.opt(item, "id"), @web.opt(reading, "concept_id")))
            }),
          ]),
          @web.opt(reading, "id"),
        ])
        |> ignore
      }
      @web.call(assertion, "equal", [
        @web.opt(
          @web.create("Set", [
            @web.call(items, "map", [v((i : V) => @web.opt(i, "id"))]),
          ]),
          "size",
        ),
        @web.opt(items, "length"),
      ])
      |> ignore
      @web.undef()
    }),
  )
}

///|
/// the complete class has one 120-minute route with the break at minute 50
fn check_the_complete_class_has_one_120() -> V {
  let frames : V = @host.invoke(flatten, [data])
  @web.call(assertion, "equal", [
    @web.opt(@web.opt(data, "lessons"), "length"),
    v(24),
  ])
  |> ignore
  @web.call(assertion, "equal", [@web.opt(frames, "length"), v(48)]) |> ignore
  @web.call(assertion, "equal", [
    @web.opt(
      @web.create("Set", [
        @web.call(frames, "map", [v((f : V) => @web.opt(f, "id"))]),
      ]),
      "size",
    ),
    @web.opt(frames, "length"),
  ])
  |> ignore
  @web.call(assertion, "equal", [
    @web.call(frames, "reduce", [
      v((sum : V, f : V) => @host.combine(sum, @web.opt(f, "minutes"))),
      v(0),
    ]),
    v(120),
  ])
  |> ignore
  let break_index : V = @web.call(frames, "findIndex", [
    v((f : V) => v(same(@web.opt(f, "kind"), v("break")))),
  ])
  @web.call(assertion, "equal", [
    @web.call(@web.call(frames, "slice", [v(0), break_index]), "reduce", [
      v((sum : V, f : V) => @host.combine(sum, @web.opt(f, "minutes"))),
      v(0),
    ]),
    v(50),
  ])
  |> ignore
  @web.call(assertion, "equal", [
    @web.opt(@web.call(frames, "at", [v(-number(v(1)))]), "kind"),
    v("questions"),
  ])
  |> ignore
  @web.call(assertion, "equal", [
    @web.opt(@web.call(frames, "at", [v(-number(v(1)))]), "minutes"),
    v(5),
  ])
  |> ignore
  for frame in @host.entries(frames) {
    @web.call(assertion, "ok", [
      v(number(@web.opt(frame, "minutes")) > number(v(0))),
    ])
    |> ignore
    @web.call(assertion, "ok", [
      @web.call(@web.opt(book, "pages"), "some", [
        v((p : V) => v(same(@web.opt(p, "id"), @web.opt(frame, "page_id")))),
      ]),
    ])
    |> ignore
    for locale in @host.entries(@host.sequence([v("en"), v("zh-CN")])) {
      @web.call(assertion, "ok", [
        @host.invoke(pick, [@web.opt(frame, "title"), locale]),
      ])
      |> ignore
      @web.call(assertion, "ok", [
        @host.invoke(pick, [@web.opt(frame, "lead"), locale]),
      ])
      |> ignore
      @web.call(assertion, "ok", [
        v(
          number(
            @web.opt(
              @host.lookup(
                @web.opt(frame, "notes"),
                if truthy(v(same(locale, v("en")))) {
                  v("en")
                } else {
                  v("zh")
                },
              ),
              "length",
            ),
          ) >
          number(v(0)),
        ),
      ])
      |> ignore
    }
  }
  @web.undef()
}

///|
/// each content slide has an explained visual and finite, named animation stages
fn check_each_content_slide_has_an_explained() -> V {
  let allowed : V = @web.create("Set", [
    @host.sequence([
      v("flow"),
      v("compare"),
      v("tokens"),
      v("prediction"),
      v("graph"),
      v("timeline"),
      v("lanes"),
      v("batch"),
      v("diffusion"),
      v("protein"),
      v("code"),
      v("weights"),
      v("board"),
    ]),
  ])
  for
    frame in @host.entries(
      @web.call(@host.invoke(flatten, [data]), "filter", [
        v((f : V) => @web.opt(f, "visual")),
      ]),
    ) {
    let visual : V = @web.opt(frame, "visual")
    @web.call(assertion, "ok", [
      @web.call(allowed, "has", [@web.opt(visual, "type")]),
      @web.opt(frame, "id"),
    ])
    |> ignore
    @web.call(assertion, "ok", [
      @host.then_value(
        v(number(@web.opt(@web.opt(visual, "steps"), "length")) >= number(v(2))),
        () => {
          v(
            number(@web.opt(@web.opt(visual, "steps"), "length")) <=
            number(v(8)),
          )
        },
      ),
      @web.opt(frame, "id"),
    ])
    |> ignore
    @web.call(assertion, "ok", [
      @host.invoke(pick, [@web.opt(visual, "caption"), v("zh-CN")]),
    ])
    |> ignore
    @web.call(assertion, "ok", [
      @host.invoke(pick, [@web.opt(visual, "caption"), v("en")]),
    ])
    |> ignore
    for step in @host.entries(@web.opt(visual, "steps")) {
      @web.call(assertion, "ok", [@host.invoke(pick, [step, v("en")])])
      |> ignore
      @web.call(assertion, "ok", [@host.invoke(pick, [step, v("zh-CN")])])
      |> ignore
    }
    if truthy(v(same(@web.opt(visual, "type"), v("graph")))) {
      let ids : V = @web.create("Set", [
        @web.call(@web.opt(visual, "nodes"), "map", [
          v((n : V) => @web.opt(n, "id")),
        ]),
      ])
      @web.call(assertion, "equal", [
        @web.opt(ids, "size"),
        @web.opt(@web.opt(visual, "nodes"), "length"),
      ])
      |> ignore
      for edge in @host.entries(@web.opt(visual, "edges")) {
        @web.call(assertion, "ok", [
          @web.call(ids, "has", [@web.opt(edge, "from")]),
          @web.opt(frame, "id"),
        ])
        |> ignore
        @web.call(assertion, "ok", [
          @web.call(ids, "has", [@web.opt(edge, "to")]),
          @web.opt(frame, "id"),
        ])
        |> ignore
      }
      for node in @host.entries(@web.opt(visual, "nodes")) {
        @web.call(assertion, "ok", [
          @host.then_value(
            @host.then_value(
              @host.then_value(v(number(@web.opt(node, "x")) >= number(v(0))), () => {
                v(number(@web.opt(node, "y")) >= number(v(0)))
              }),
              () => {
                v(
                  number(
                    @host.combine(@web.opt(node, "x"), @web.opt(node, "w")),
                  ) <=
                  number(v(1100)),
                )
              },
            ),
            () => {
              v(
                number(@host.combine(@web.opt(node, "y"), @web.opt(node, "h"))) <=
                number(v(420)),
              )
            },
          ),
          @web.opt(frame, "id"),
        ])
        |> ignore
        @web.call(assertion, "ok", [
          v(
            number(@web.opt(node, "step")) <=
            number(@web.opt(@web.opt(visual, "steps"), "length")),
          ),
          @web.opt(frame, "id"),
        ])
        |> ignore
      }
    }
    @web.call(assertion, "doesNotMatch", [
      @web.call(@web.global("JSON"), "stringify", [
        @host.sequence([
          @web.opt(frame, "title"),
          @web.opt(frame, "lead"),
          @web.opt(frame, "key"),
          @web.opt(frame, "visual"),
        ]),
      ]),
      @web.create("RegExp", [
        v("hardening|生产就绪|风险清单|免责声明|验收|权限"),
        v("i"),
      ]),
      @web.opt(frame, "id"),
    ])
    |> ignore
  }
  @web.undef()
}

///|
/// teaching arithmetic and runnable code examples agree with their outputs
fn check_teaching_arithmetic_and_runnable_code_examples() -> V {
  @web.call(assertion, "deepEqual", [
    @web.call(@host.sequence([v(20), v(100), v(3)]), "sort", []),
    @host.sequence([v(100), v(20), v(3)]),
  ])
  |> ignore
  @web.call(assertion, "deepEqual", [
    @web.call(@host.sequence([v(20), v(100), v(3)]), "sort", [
      v((a : V, b : V) => v(number(a) - number(b))),
    ]),
    @host.sequence([v(3), v(20), v(100)]),
  ])
  |> ignore
  @web.call(assertion, "equal", [
    v(
      number(
        v(number(v(number(v(8000000000.0)) * number(v(16)))) / number(v(8))),
      ) /
      number(v(1000000000.0)),
    ),
    v(16),
  ])
  |> ignore
  @web.call(assertion, "equal", [
    v(
      number(
        v(number(v(number(v(8000000000.0)) * number(v(4)))) / number(v(8))),
      ) /
      number(v(1000000000.0)),
    ),
    v(4),
  ])
  |> ignore
  @web.call(assertion, "equal", [
    v(number(v(number(v(101)) - number(v(1)))) * number(v(0.02))),
    v(2),
  ])
  |> ignore
  @web.call(assertion, "equal", [
    v(number(v(number(v(20)) * number(v(100)))) / number(v(10))),
    v(200),
  ])
  |> ignore
  let parallel : V = @web.opt(
    @web.call(@host.invoke(flatten, [data]), "find", [
      v((f : V) => v(same(@web.opt(f, "id"), v("parallel-time")))),
    ]),
    "visual",
  )
  for row in @host.entries(@web.opt(parallel, "rows")) {
    @web.call(assertion, "equal", [
      @web.call(@web.opt(row, "parts"), "reduce", [
        v((sum : V, p : V) => @host.combine(sum, @web.opt(p, "value"))),
        v(0),
      ]),
      @web.opt(row, "value"),
    ])
    |> ignore
  }
  @web.undef()
}

///|
/// classroom experiments compute changed results rather than swapping static labels
fn check_classroom_experiments_compute_changed_results_rather() -> V {
  let original : V = @host.invoke(probabilities, [v(1)])
  @web.call(original, "forEach", [
    v((p : V, i : V) => {
      @web.call(assertion, "ok", [
        v(
          number(
            @web.call(@web.global("Math"), "abs", [
              v(
                number(p) -
                number(
                  @host.lookup(@host.sequence([v(0.6), v(0.3), v(0.1)]), i),
                ),
              ),
            ]),
          ) <
          number(v(1.0e-12)),
        ),
      ])
    }),
  ])
  |> ignore
  @web.call(assertion, "ok", [
    v(
      number(@host.lookup(@host.invoke(probabilities, [v(0.5)]), v(0))) >
      number(@host.lookup(original, v(0))),
    ),
  ])
  |> ignore
  @web.call(assertion, "ok", [
    v(
      number(@host.lookup(@host.invoke(probabilities, [v(2)]), v(0))) <
      number(@host.lookup(original, v(0))),
    ),
  ])
  |> ignore
  for temperature in @host.entries(@host.sequence([v(0.5), v(1), v(2)])) {
    @web.call(assertion, "ok", [
      v(
        number(
          @web.call(@web.global("Math"), "abs", [
            v(
              number(
                @web.call(
                  @host.invoke(probabilities, [temperature]),
                  "reduce",
                  [v((a : V, b : V) => @host.combine(a, b)), v(0)],
                ),
              ) -
              number(v(1)),
            ),
          ]),
        ) <
        number(v(1.0e-12)),
      ),
    ])
    |> ignore
  }
  @web.call(assertion, "equal", [@host.invoke(choose, [original, v(0.2)]), v(0)])
  |> ignore
  @web.call(assertion, "equal", [@host.invoke(choose, [original, v(0.8)]), v(1)])
  |> ignore
  @web.call(assertion, "equal", [
    @host.invoke(choose, [original, v(0.99)]),
    v(2),
  ])
  |> ignore
  let first : V = @host.invoke(training_step, [v(0.5)])
  @web.call(assertion, "equal", [@web.opt(first, "loss"), v(10.5)]) |> ignore
  @web.call(assertion, "ok", [
    v(
      number(
        @web.call(@web.global("Math"), "abs", [
          v(number(@web.opt(first, "next")) - number(v(1.2))),
        ]),
      ) <
      number(v(1.0e-12)),
    ),
  ])
  |> ignore
  @web.call(assertion, "ok", [
    v(
      number(
        @web.opt(@host.invoke(training_step, [@web.opt(first, "next")]), "loss"),
      ) <
      number(@web.opt(first, "loss")),
    ),
  ])
  |> ignore
  let mut w : V = v(0.5)
  for i = v(0); truthy(v(number(i) < number(v(20)))); i = v(number(i) + 1.0) {
    ({
      w = @web.opt(@host.invoke(training_step, [w]), "next")
      w
    })
    |> ignore
  }
  @web.call(assertion, "ok", [
    v(
      number(
        @web.call(@web.global("Math"), "abs", [v(number(w) - number(v(2)))]),
      ) <
      number(v(0.0001)),
    ),
  ])
  |> ignore
  @web.call(assertion, "deepEqual", [
    @host.invoke(sort_example, []),
    obj([
      ("input", @host.sequence([v(20), v(100), v(3)])),
      ("ordinary", @host.sequence([v(100), v(20), v(3)])),
      ("numeric", @host.sequence([v(3), v(20), v(100)])),
    ]),
  ])
  |> ignore
  @web.undef()
}

///|
/// the original teaching-art module loads before the lecture viewer
fn check_the_original_teaching_art_module_loads() -> V {
  v(
    @web.promise(() => {
      let html : V = await_value(
        @host.invoke(read_file, [
          @web.create("URL", [v("./index.html"), @web.opt(file_meta, "url")]),
          v("utf8"),
        ]),
      )
      @web.call(assertion, "ok", [
        v(
          number(@web.call(html, "indexOf", [v("src=\"./lecture-studio.js")])) <
          number(@web.call(html, "indexOf", [v("src=\"./lecture.js")])),
        ),
      ])
      |> ignore
      @web.call(assertion, "ok", [
        @web.call(html, "includes", [v("href=\"./lecture-studio.css")]),
      ])
      |> ignore
      for
        frame in @host.entries(
          @web.call(@host.invoke(flatten, [data]), "filter", [
            v((f : V) => @web.opt(f, "visual")),
          ]),
        ) {
        @web.call(assertion, "ok", [
          @web.opt(@web.opt(frame, "visual"), "scene"),
        ])
        |> ignore
      }
      @web.undef()
    }),
  )
}

///|
/// scheduling preserves each request and refills only available slots
fn check_scheduling_preserves_each_request_and_refills() -> V {
  let fixed : V = @host.invoke(scheduling, [v("fixed")])
  let continuous : V = @host.invoke(scheduling, [v("continuous")])
  @web.call(assertion, "equal", [@web.opt(fixed, "length"), v(7)]) |> ignore
  @web.call(assertion, "equal", [@web.opt(continuous, "length"), v(6)])
  |> ignore
  @web.call(assertion, "equal", [
    @host.lookup(@host.lookup(fixed, v(2)), v(0)),
    @values.absent,
  ])
  |> ignore
  @web.call(assertion, "deepEqual", [
    @host.lookup(@host.lookup(continuous, v(2)), v(0)),
    obj([("id", v("C")), ("token", v(1)), ("length", v(1))]),
  ])
  |> ignore
  for rounds in @host.entries(@host.sequence([fixed, continuous])) {
    @web.call(assertion, "equal", [
      @web.opt(
        @web.call(@web.call(rounds, "flat", []), "filter", [
          @web.global("Boolean"),
        ]),
        "length",
      ),
      v(10),
    ])
    |> ignore
    for
      element_9900 in @host.entries(
        @host.sequence([
          @host.sequence([v("A"), v(2)]),
          @host.sequence([v("B"), v(4)]),
          @host.sequence([v("C"), v(1)]),
          @host.sequence([v("D"), v(3)]),
        ]),
      ) {
      let group_9900 : V = element_9900
      let id : V = @web.opt(group_9900, "0")
      let length : V = @web.opt(group_9900, "1")
      @web.call(assertion, "deepEqual", [
        @web.call(
          @web.call(@web.call(rounds, "flat", []), "filter", [
            v((v_value : V) => v(same(@web.opt(v_value, "id"), id))),
          ]),
          "map",
          [v((v_value : V) => @web.opt(v_value, "token"))],
        ),
        @web.call(@web.global("Array"), "from", [
          obj([("length", length)]),
          v((__value : V, i : V) => @host.combine(i, v(1))),
        ]),
      ])
      |> ignore
    }
  }
  @web.call(assertion, "equal", [
    @web.opt(@host.invoke(weekend_choice, [v(true)]), "tool"),
    v("museum_hours"),
  ])
  |> ignore
  @web.call(assertion, "equal", [
    @web.opt(@host.invoke(weekend_choice, [v(false)]), "tool"),
    v("park_route"),
  ])
  |> ignore
  @web.undef()
}

///|
/// the existing book exposes its class through the same chapter IDs and diagrams
fn check_the_existing_book_exposes_its_class() -> V {
  @web.call(assertion, "deepEqual", [
    @web.opt(@web.opt(book, "lecture"), "page_ids"),
    @web.call(@web.opt(data, "lessons"), "map", [
      v((l : V) => @web.opt(l, "page_id")),
    ]),
  ])
  |> ignore
  for lesson in @host.entries(@web.opt(data, "lessons")) {
    let page : V = @web.call(@web.opt(book, "pages"), "find", [
      v((p : V) => v(same(@web.opt(p, "id"), @web.opt(lesson, "page_id")))),
    ])
    @web.call(assertion, "deepEqual", [
      @web.call(
        @web.call(@web.opt(page, "blocks"), "filter", [
          v((b : V) => v(same(@web.opt(b, "kind"), v("diagram")))),
        ]),
        "map",
        [v((b : V) => @web.opt(b, "visual"))],
      ),
      @web.call(@web.opt(lesson, "slides"), "map", [
        v((s : V) => @web.opt(s, "visual")),
      ]),
    ])
    |> ignore
    @web.call(assertion, "equal", [
      @web.opt(page, "estimated_minutes"),
      @web.call(@web.opt(lesson, "slides"), "reduce", [
        v((sum : V, s : V) => @host.combine(sum, @web.opt(s, "minutes"))),
        v(0),
      ]),
    ])
    |> ignore
  }
  @web.undef()
}

///|
/// every content screen has a spoken beat and a causal motion for every stage
fn check_every_content_screen_has_a_spoken() -> V {
  for
    frame in @host.entries(
      @web.call(@host.invoke(flatten, [data]), "filter", [
        v((f : V) => @web.opt(f, "visual")),
      ]),
    ) {
    @web.call(assertion, "equal", [
      @web.opt(@web.opt(@web.opt(frame, "visual"), "beats"), "length"),
      @web.opt(@web.opt(@web.opt(frame, "visual"), "steps"), "length"),
      @web.opt(frame, "id"),
    ])
    |> ignore
    @web.call(assertion, "equal", [
      @web.opt(@web.opt(@web.opt(frame, "visual"), "motion"), "length"),
      @web.opt(@web.opt(@web.opt(frame, "visual"), "steps"), "length"),
      @web.opt(frame, "id"),
    ])
    |> ignore
    @web.call(assertion, "ok", [
      @host.invoke(pick, [@web.opt(frame, "transition"), v("en")]),
    ])
    |> ignore
    @web.call(assertion, "ok", [
      @host.invoke(pick, [@web.opt(frame, "transition"), v("zh-CN")]),
    ])
    |> ignore
    for beat in @host.entries(@web.opt(@web.opt(frame, "visual"), "beats")) {
      @web.call(assertion, "ok", [@host.invoke(pick, [beat, v("en")])])
      |> ignore
      @web.call(assertion, "ok", [@host.invoke(pick, [beat, v("zh-CN")])])
      |> ignore
    }
    for motion in @host.entries(@web.opt(@web.opt(frame, "visual"), "motion")) {
      @web.call(assertion, "ok", [
        @web.call(
          @host.sequence([
            v("flow"),
            v("write"),
            v("grow"),
            v("draw"),
            v("compute"),
          ]),
          "includes",
          [@web.opt(motion, "kind")],
        ),
      ])
      |> ignore
      if truthy(v(same(@web.opt(motion, "kind"), v("flow")))) {
        @web.call(assertion, "ok", [
          v(
            number(@web.opt(@web.opt(motion, "points"), "length")) >=
            number(v(2)),
          ),
        ])
        |> ignore
        for element_11371 in @host.entries(@web.opt(motion, "points")) {
          let group_11371 : V = element_11371
          let x : V = @web.opt(group_11371, "0")
          let y : V = @web.opt(group_11371, "1")
          @web.call(assertion, "ok", [
            @host.then_value(
              @host.then_value(
                @host.then_value(v(number(x) >= number(v(0))), () => {
                  v(number(x) <= number(v(1100)))
                }),
                () => v(number(y) >= number(v(0))),
              ),
              () => v(number(y) <= number(v(420))),
            ),
          ])
          |> ignore
        }
      }
    }
  }
  @web.undef()
}

///|
/// information is mixed numerically and motion follows distance along its path
fn check_information_is_mixed_numerically_and_motion() -> V {
  @web.call(assertion, "deepEqual", [
    @host.invoke(weighted_mix, [
      @host.sequence([v(0.8), v(0.2)]),
      @host.sequence([
        @host.sequence([v(1), v(0)]),
        @host.sequence([v(0), v(1)]),
      ]),
    ]),
    @host.sequence([v(0.8), v(0.2)]),
  ])
  |> ignore
  @web.call(assertion, "deepEqual", [
    @host.invoke(weighted_mix, [
      @host.sequence([v(0.2), v(0.8)]),
      @host.sequence([
        @host.sequence([v(1), v(0)]),
        @host.sequence([v(0), v(1)]),
      ]),
    ]),
    @host.sequence([v(0.2), v(0.8)]),
  ])
  |> ignore
  @web.call(assertion, "deepEqual", [
    @host.invoke(point_along, [
      @host.sequence([
        @host.sequence([v(0), v(0)]),
        @host.sequence([v(3), v(0)]),
        @host.sequence([v(3), v(4)]),
      ]),
      v(0),
    ]),
    @host.sequence([v(0), v(0)]),
  ])
  |> ignore
  @web.call(assertion, "deepEqual", [
    @host.invoke(point_along, [
      @host.sequence([
        @host.sequence([v(0), v(0)]),
        @host.sequence([v(3), v(0)]),
        @host.sequence([v(3), v(4)]),
      ]),
      v(number(v(3)) / number(v(7))),
    ]),
    @host.sequence([v(3), v(0)]),
  ])
  |> ignore
  @web.call(assertion, "deepEqual", [
    @host.invoke(point_along, [
      @host.sequence([
        @host.sequence([v(0), v(0)]),
        @host.sequence([v(3), v(0)]),
        @host.sequence([v(3), v(4)]),
      ]),
      v(1),
    ]),
    @host.sequence([v(3), v(4)]),
  ])
  |> ignore
  @web.undef()
}

///|
/// course directory covers every slide once and resolves bilingual concept queries
fn check_course_directory_covers_every_slide_once() -> V {
  let slides : V = @web.call(@host.invoke(flatten, [data]), "filter", [
    v((frame : V) => @web.opt(frame, "visual")),
  ])
  let items : V = @host.invoke(index_items, [@web.opt(data, "outline")])
  @web.call(assertion, "equal", [
    @web.opt(items, "length"),
    @web.opt(slides, "length"),
  ])
  |> ignore
  @web.call(assertion, "equal", [
    @web.opt(
      @web.create("Set", [
        @web.call(items, "map", [v((item : V) => @web.opt(item, "id"))]),
      ]),
      "size",
    ),
    v(46),
  ])
  |> ignore
  for item in @host.entries(items) {
    let frame : V = @web.call(slides, "find", [
      v((frame : V) => v(same(@web.opt(frame, "id"), @web.opt(item, "id")))),
    ])
    @web.call(assertion, "ok", [frame]) |> ignore
    @web.call(assertion, "equal", [
      @web.opt(frame, "page_id"),
      @web.opt(item, "page_id"),
    ])
    |> ignore
    @web.call(assertion, "equal", [
      @web.opt(item, "minutes"),
      @web.opt(frame, "minutes"),
    ])
    |> ignore
    @web.call(assertion, "equal", [
      @web.opt(item, "start"),
      @web.call(
        @web.call(@host.invoke(flatten, [data]), "slice", [
          v(0),
          @web.call(@host.invoke(flatten, [data]), "findIndex", [
            v((f : V) => v(same(@web.opt(f, "id"), @web.opt(item, "id")))),
          ]),
        ]),
        "reduce",
        [
          v((sum : V, f : V) => @host.combine(sum, @web.opt(f, "minutes"))),
          v(0),
        ],
      ),
    ])
    |> ignore
  }
  @web.call(assertion, "ok", [
    @web.call(
      @host.invoke(index_items, [@web.opt(data, "outline"), v("KV cache")]),
      "some",
      [v((item : V) => v(same(@web.opt(item, "id"), v("cluster-engine-path"))))],
    ),
  ])
  |> ignore
  @web.call(assertion, "ok", [
    @web.call(
      @host.invoke(index_items, [@web.opt(data, "outline"), v("缓存")]),
      "some",
      [v((item : V) => v(same(@web.opt(item, "id"), v("cluster-engine-path"))))],
    ),
  ])
  |> ignore
  @web.call(assertion, "ok", [
    @web.call(
      @host.invoke(index_items, [@web.opt(data, "outline"), v("ＲＡＧ")]),
      "some",
      [v((item : V) => v(same(@web.opt(item, "id"), v("rag-retrieval"))))],
    ),
  ])
  |> ignore
  @web.call(assertion, "deepEqual", [
    @host.invoke(index_items, [
      @web.opt(data, "outline"),
      v("no-such-concept-12345"),
    ]),
    @host.sequence([]),
  ])
  |> ignore
  let directory : V = @web.call(@web.opt(book, "pages"), "find", [
    v((page : V) => v(same(@web.opt(page, "id"), v("ai-course-map")))),
  ])
  @web.call(assertion, "ok", [directory]) |> ignore
  @web.call(assertion, "deepEqual", [
    @web.opt(
      @web.call(@web.opt(directory, "blocks"), "find", [
        v((block : V) => v(same(@web.opt(block, "kind"), v("course-index")))),
      ]),
      "groups",
    ),
    @web.opt(data, "concept_outline"),
  ])
  |> ignore
  @web.undef()
}

///|
/// teaching checkpoints preserve the two-hour route and have answered student questions
fn check_teaching_checkpoints_preserve_the_two_hour() -> V {
  @web.call(assertion, "deepEqual", [
    @web.call(@web.opt(data, "outline"), "map", [
      v((group : V) => {
        @host.sequence([@web.opt(group, "start"), @web.opt(group, "end")])
      }),
    ]),
    @host.sequence([
      @host.sequence([v(0), v(16)]),
      @host.sequence([v(16), v(39)]),
      @host.sequence([v(39), v(77)]),
      @host.sequence([v(77), v(104)]),
      @host.sequence([v(104), v(113)]),
      @host.sequence([v(113), v(115)]),
    ]),
  ])
  |> ignore
  for
    frame in @host.entries(
      @web.call(@host.invoke(flatten, [data]), "filter", [
        v((frame : V) => @web.opt(frame, "visual")),
      ]),
    ) {
    let teaching : V = @web.opt(frame, "teaching")
    @web.call(assertion, "deepEqual", [
      @web.call(@web.opt(teaching, "questions"), "map", [
        v((q : V) => @web.opt(q, "kind")),
      ]),
      @host.sequence([v("why"), v("how"), v("link")]),
    ])
    |> ignore
    for q in @host.entries(@web.opt(teaching, "questions")) {
      for lang in @host.entries(@host.sequence([v("en"), v("zh-CN")])) {
        @web.call(assertion, "ok", [
          @host.invoke(pick, [@web.opt(q, "question"), lang]),
        ])
        |> ignore
        @web.call(assertion, "ok", [
          @host.invoke(pick, [@web.opt(q, "answer"), lang]),
        ])
        |> ignore
      }
    }
    let p : V = @web.opt(teaching, "pacing")
    @web.call(assertion, "ok", [
      v(number(@web.opt(p, "margin_seconds")) >= number(v(0))),
      @web.opt(frame, "id"),
    ])
    |> ignore
    @web.call(assertion, "equal", [
      @host.combine(
        @host.combine(
          @host.combine(
            @host.combine(
              @host.combine(
                @web.opt(p, "speech_seconds"),
                @web.opt(p, "demo_seconds"),
              ),
              @web.opt(p, "processing_seconds"),
            ),
            @web.opt(p, "question_seconds"),
          ),
          @web.opt(p, "transition_seconds"),
        ),
        @web.opt(p, "margin_seconds"),
      ),
      v(number(@web.opt(frame, "minutes")) * number(v(60))),
      @web.opt(frame, "id"),
    ])
    |> ignore
  }
  @web.undef()
}

///|
/// every projected page has a complete manuscript aligned with its actual animation
fn check_every_projected_page_has_a_complete() -> V {
  v(
    @web.promise(() => {
      let frames : V = @host.invoke(flatten, [data])
      let audit : V = @web.call(@web.global("JSON"), "parse", [
        await_value(
          @host.invoke(read_file, [
            @web.create("URL", [
              v("../docs/ai-speaking-audit.json"),
              @web.opt(file_meta, "url"),
            ]),
            v("utf8"),
          ]),
        ),
      ])
      @web.call(assertion, "equal", [
        @web.opt(
          @web.call(@web.global("Object"), "keys", [
            @web.opt(data, "speaking_pages"),
          ]),
          "length",
        ),
        v(48),
      ])
      |> ignore
      let mut start : V = v(0)
      let mut steps : V = v(0)
      let mut characters : V = v(0)
      for element_14067 in @host.entries(@web.call(frames, "entries", [])) {
        let group_14067 : V = element_14067
        let index : V = @web.opt(group_14067, "0")
        let frame : V = @web.opt(group_14067, "1")
        let script : V = @web.opt(frame, "speaking")
        @web.call(assertion, "ok", [script, @web.opt(frame, "id")]) |> ignore
        @web.call(assertion, "equal", [
          @web.opt(script, "id"),
          @web.opt(frame, "id"),
        ])
        |> ignore
        @web.call(assertion, "equal", [
          @web.opt(script, "number"),
          @host.combine(index, v(1)),
        ])
        |> ignore
        @web.call(assertion, "equal", [@web.opt(script, "start"), start])
        |> ignore
        @web.call(assertion, "equal", [
          @web.opt(script, "minutes"),
          @web.opt(frame, "minutes"),
        ])
        |> ignore
        @web.call(assertion, "equal", [
          @web.opt(script, "page_id"),
          @web.opt(frame, "page_id"),
        ])
        |> ignore
        @web.call(assertion, "equal", [@web.opt(script, "language"), v("zh-CN")])
        |> ignore
        @web.call(assertion, "ok", [
          v(
            number(@web.opt(@web.opt(script, "opening"), "length")) >
            number(v(5)),
          ),
          @web.opt(frame, "id"),
        ])
        |> ignore
        @web.call(assertion, "ok", [
          v(
            number(@web.opt(@web.opt(script, "closing"), "length")) >
            number(v(5)),
          ),
          @web.opt(frame, "id"),
        ])
        |> ignore
        @web.call(assertion, "deepEqual", [
          @web.call(@web.opt(script, "steps"), "map", [
            v((s : V) => @web.opt(s, "label")),
          ]),
          @web.call(
            @host.fallback(@web.opt(@web.opt(frame, "visual"), "steps"), () => {
              @host.sequence([])
            }),
            "map",
            [v((s : V) => @host.invoke(pick, [s, v("zh-CN")]))],
          ),
          @web.opt(frame, "id"),
        ])
        |> ignore
        for
          element_14612 in @host.entries(
            @web.call(@web.opt(script, "steps"), "entries", []),
          ) {
          let group_14612 : V = element_14612
          let i : V = @web.opt(group_14612, "0")
          let step : V = @web.opt(group_14612, "1")
          @web.call(assertion, "equal", [
            @web.opt(step, "step"),
            @host.combine(i, v(1)),
          ])
          |> ignore
          @web.call(assertion, "ok", [
            v(
              number(@web.opt(@web.opt(step, "action"), "length")) >
              number(v(5)),
            ),
          ])
          |> ignore
          @web.call(assertion, "ok", [
            v(number(@web.opt(@web.opt(step, "text"), "length")) > number(v(5))),
          ])
          |> ignore
          @web.call(assertion, "doesNotMatch", [
            @web.opt(step, "text"),
            @web.create("RegExp", [v("TODO|待补|此处展开|占位"), v("")]),
          ])
          |> ignore
        }
        let count : V = @web.opt(
          @web.call(
            @host.sequence(
              @host.spread([
                @host.sequence([@web.opt(script, "opening")]),
                v(
                  @web.call(@web.global("Array"), "from", [
                    @web.call(@web.opt(script, "steps"), "map", [
                      v((s : V) => @web.opt(s, "text")),
                    ]),
                  ]),
                ),
                @host.sequence([@web.opt(script, "closing")]),
              ]).cast(),
            ),
            "join",
            [v("")],
          ),
          "length",
        )
        @web.call(assertion, "equal", [
          @web.opt(script, "spoken_characters"),
          count,
          @web.opt(frame, "id"),
        ])
        |> ignore
        @web.call(assertion, "equal", [
          @web.opt(script, "estimated_speech_seconds"),
          v(number(v(number(count) / number(v(220)))) * number(v(60))),
        ])
        |> ignore
        if truthy(@web.opt(frame, "visual")) {
          let p : V = @web.opt(@web.opt(frame, "teaching"), "pacing")
          @web.call(assertion, "ok", [
            v(
              number(@web.opt(script, "estimated_speech_seconds")) <=
              number(
                @host.combine(
                  @web.opt(p, "speech_seconds"),
                  @web.opt(p, "transition_seconds"),
                ),
              ),
            ),
            @web.opt(frame, "id"),
          ])
          |> ignore
        } else {
          @web.call(assertion, "equal", [
            @web.opt(@web.opt(script, "steps"), "length"),
            v(0),
          ])
          |> ignore
          @web.call(assertion, "ok", [
            v(
              number(@web.opt(@web.opt(script, "guidance"), "length")) >
              number(v(0)),
            ),
            @web.opt(frame, "id"),
          ])
          |> ignore
        }
        ({
          start = @host.combine(start, @web.opt(frame, "minutes"))
          start
        })
        |> ignore
        ({
          steps = @host.combine(
            steps,
            @web.opt(@web.opt(script, "steps"), "length"),
          )
          steps
        })
        |> ignore
        ({
          characters = @host.combine(characters, count)
          characters
        })
        |> ignore
      }
      @web.call(assertion, "equal", [start, v(120)]) |> ignore
      @web.call(assertion, "equal", [steps, v(149)]) |> ignore
      @web.call(assertion, "equal", [@web.opt(audit, "animation_steps"), steps])
      |> ignore
      @web.call(assertion, "equal", [
        @web.opt(audit, "spoken_characters"),
        characters,
      ])
      |> ignore
      @web.call(assertion, "equal", [
        @web.opt(@web.opt(audit, "pages_detail"), "length"),
        v(48),
      ])
      |> ignore
      @web.call(assertion, "ok", [
        @web.call(@web.opt(audit, "pages_detail"), "every", [
          v((p : V) => v(!truthy(@web.opt(p, "over_budget")))),
        ]),
      ])
      |> ignore
      @web.undef()
    }),
  )
}

///|
/// the printable and editable manuscripts contain every slide and its full spoken text
fn check_the_printable_and_editable_manuscripts_contain() -> V {
  v(
    @web.promise(() => {
      let html : V = await_value(
        @host.invoke(read_file, [
          @web.create("URL", [
            v("./ai-speaker-script.html"),
            @web.opt(file_meta, "url"),
          ]),
          v("utf8"),
        ]),
      )
      let md : V = await_value(
        @host.invoke(read_file, [
          @web.create("URL", [
            v("./ai-speaker-script.md"),
            @web.opt(file_meta, "url"),
          ]),
          v("utf8"),
        ]),
      )
      let local_value : V = await_value(
        @host.invoke(read_file, [
          @web.create("URL", [
            v("../docs/AI_PAGE_SPEAKER_SCRIPT_20261116.md"),
            @web.opt(file_meta, "url"),
          ]),
          v("utf8"),
        ]),
      )
      @web.call(assertion, "equal", [md, local_value]) |> ignore
      @web.call(assertion, "equal", [
        @web.opt(
          @host.fallback(
            @web.call(html, "match", [
              @web.create("RegExp", [v("class=script-page id="), v("g")]),
            ]),
            () => @host.sequence([]),
          ),
          "length",
        ),
        v(48),
      ])
      |> ignore
      @web.call(assertion, "equal", [
        @web.opt(
          @host.fallback(
            @web.call(md, "match", [
              @web.create("RegExp", [v("^## 第 \\d+ 页"), v("gm")]),
            ]),
            () => @host.sequence([]),
          ),
          "length",
        ),
        v(48),
      ])
      |> ignore
      for frame in @host.entries(@host.invoke(flatten, [data])) {
        @web.call(assertion, "ok", [
          @web.call(html, "includes", [
            v("id=\"" + string(@web.opt(frame, "id")) + "\""),
          ]),
        ])
        |> ignore
        @web.call(assertion, "ok", [
          @web.call(html, "includes", [
            v("href=\"#" + string(@web.opt(frame, "id")) + "\""),
          ]),
        ])
        |> ignore
        @web.call(assertion, "ok", [
          @web.call(html, "includes", [
            v("slide=" + string(@web.opt(frame, "id"))),
          ]),
        ])
        |> ignore
        @web.call(assertion, "ok", [
          @web.call(md, "includes", [
            @web.opt(@web.opt(frame, "speaking"), "opening"),
          ]),
        ])
        |> ignore
        @web.call(assertion, "ok", [
          @web.call(md, "includes", [
            @web.opt(@web.opt(frame, "speaking"), "closing"),
          ]),
        ])
        |> ignore
        for
          step in @host.entries(@web.opt(@web.opt(frame, "speaking"), "steps")) {
          @web.call(assertion, "ok", [
            @web.call(md, "includes", [@web.opt(step, "text")]),
          ])
          |> ignore
          @web.call(assertion, "ok", [
            @web.call(md, "includes", [@web.opt(step, "action")]),
          ])
          |> ignore
        }
      }
      @web.call(assertion, "doesNotMatch", [
        html,
        @web.create("RegExp", [v("<script(?![^>]*src=)|<style[ >]"), v("")]),
      ])
      |> ignore
      @web.call(assertion, "match", [
        html,
        @web.create("RegExp", [v("打印讲稿"), v("")]),
      ])
      |> ignore
      @web.call(assertion, "match", [
        html,
        @web.create("RegExp", [v("download"), v("")]),
      ])
      |> ignore
      @web.undef()
    }),
  )
}

///|
fn main {
  @host.invoke(test_value, [
    v(
      "a failed presentation load retries without caching bad data or opening an obsolete route",
    ),
    v(check_a_failed_presentation_load_retries_without),
  ])
  |> ignore
  @host.invoke(test_value, [
    v("board worked examples preserve their mathematics and reveal clipping"),
    v(check_board_worked_examples_preserve_their_mathematics),
  ])
  |> ignore
  @host.invoke(test_value, [
    v(
      "all source points are primary content in normal chapters and the main presentation",
    ),
    v(check_all_source_points_are_primary_content),
  ])
  |> ignore
  @host.invoke(test_value, [
    v("the complete class has one 120-minute route with the break at minute 50"),
    v(check_the_complete_class_has_one_120),
  ])
  |> ignore
  @host.invoke(test_value, [
    v(
      "each content slide has an explained visual and finite, named animation stages",
    ),
    v(check_each_content_slide_has_an_explained),
  ])
  |> ignore
  @host.invoke(test_value, [
    v("teaching arithmetic and runnable code examples agree with their outputs"),
    v(check_teaching_arithmetic_and_runnable_code_examples),
  ])
  |> ignore
  @host.invoke(test_value, [
    v(
      "classroom experiments compute changed results rather than swapping static labels",
    ),
    v(check_classroom_experiments_compute_changed_results_rather),
  ])
  |> ignore
  @host.invoke(test_value, [
    v("the original teaching-art module loads before the lecture viewer"),
    v(check_the_original_teaching_art_module_loads),
  ])
  |> ignore
  @host.invoke(test_value, [
    v("scheduling preserves each request and refills only available slots"),
    v(check_scheduling_preserves_each_request_and_refills),
  ])
  |> ignore
  @host.invoke(test_value, [
    v(
      "the existing book exposes its class through the same chapter IDs and diagrams",
    ),
    v(check_the_existing_book_exposes_its_class),
  ])
  |> ignore
  @host.invoke(test_value, [
    v(
      "every content screen has a spoken beat and a causal motion for every stage",
    ),
    v(check_every_content_screen_has_a_spoken),
  ])
  |> ignore
  @host.invoke(test_value, [
    v(
      "information is mixed numerically and motion follows distance along its path",
    ),
    v(check_information_is_mixed_numerically_and_motion),
  ])
  |> ignore
  @host.invoke(test_value, [
    v(
      "course directory covers every slide once and resolves bilingual concept queries",
    ),
    v(check_course_directory_covers_every_slide_once),
  ])
  |> ignore
  @host.invoke(test_value, [
    v(
      "teaching checkpoints preserve the two-hour route and have answered student questions",
    ),
    v(check_teaching_checkpoints_preserve_the_two_hour),
  ])
  |> ignore
  @host.invoke(test_value, [
    v(
      "every projected page has a complete manuscript aligned with its actual animation",
    ),
    v(check_every_projected_page_has_a_complete),
  ])
  |> ignore
  @host.invoke(test_value, [
    v(
      "the printable and editable manuscripts contain every slide and its full spoken text",
    ),
    v(check_the_printable_and_editable_manuscripts_contain),
  ])
  |> ignore
}
