///|
using @values {type V, v, truthy, number, string, obj}

///|
using @host {same}

///|
let script_source : V = if truthy(
    v(same(v(@host.type_name(@web.global("document"))), v("undefined"))),
  ) {
  @values.absent
} else {
  @web.opt(@web.opt(@web.global("document"), "currentScript"), "src")
}

///|
let script_url : V = if truthy(script_source) {
  @web.create("URL", [script_source])
} else {
  @values.absent
}

///|
let release_assets : V = if truthy(
    @host.then_value(
      @host.then_value(script_url, () => {
        v(
          same(
            @web.opt(script_url, "origin"),
            @web.opt(@web.global("location"), "origin"),
          ),
        )
      }),
      () => {
        @web.call(
          @web.create("RegExp", [
            v("\\/releases\\/[a-f0-9]{64}\\/lecture\\.js$"),
            v(""),
          ]),
          "test",
          [@web.opt(script_url, "pathname")],
        )
      },
    ),
  ) {
  @web.create("URL", [v("./"), script_url])
} else {
  @values.absent
}

///|
let asset_url : V = v((path : V) => {
  if truthy(release_assets) {
    @web.opt(@web.create("URL", [path, release_assets]), "href")
  } else {
    path
  }
})

///|
let pick : V = v((value : V, locale : V) => {
  if truthy(v(same(v(@host.type_name(value)), v("string")))) {
    value
  } else {
    @host.invoke(@web.global("String"), [
      @host.coalesce(
        @host.lookup(
          value,
          if truthy(v(same(locale, v("en")))) {
            v("en")
          } else {
            v("zh")
          },
        ),
        () => v(""),
      ),
    ])
  }
})

///|
priv struct Measurements {
  mut marker : V
  mut canvas : V
}

///|
let measurement : Measurements = { marker: v(0), canvas: @web.undef(), }

///|
fn text_width(value : V, size : V, arg_2 : V) -> V {
  let weight : V = @host.default_value(arg_2, () => v(400))
  ({
    measurement.canvas = @host.fallback(measurement.canvas, () => {
      @web.call(
        @web.call(@web.global("document"), "createElement", [v("canvas")]),
        "getContext",
        [v("2d")],
      )
    })
    measurement.canvas
  })
  |> ignore
  if truthy(v(!truthy(measurement.canvas))) {
    return v(
      number(
        v(
          number(
            @web.opt(@web.call(@web.global("Array"), "from", [value]), "length"),
          ) *
          number(size),
        ),
      ) *
      number(v(0.7)),
    )
  }
  @host.put(
    measurement.canvas,
    "font",
    v(
      string(weight) +
      " " +
      string(size) +
      "px system-ui, -apple-system, \"PingFang SC\", sans-serif",
    ),
  )
  |> ignore
  return @web.opt(
    @web.call(measurement.canvas, "measureText", [value]),
    "width",
  )
}

///|
fn wrap_text(value : V, width : V, size : V) -> V {
  return @web.call(
    @web.call(
      @web.call(@host.invoke(@web.global("String"), [value]), "split", [v("\n")]),
      "flatMap",
      [
        v((paragraph : V) => {
          let parts : V = if truthy(
              @web.call(@web.create("RegExp", [v("\\s"), v("")]), "test", [
                paragraph,
              ]),
            ) {
            @web.call(paragraph, "split", [
              @web.create("RegExp", [v("\\s+"), v("")]),
            ])
          } else {
            @web.call(@web.global("Array"), "from", [paragraph])
          }
          let joiner : V = if truthy(
              @web.call(@web.create("RegExp", [v("\\s"), v("")]), "test", [
                paragraph,
              ]),
            ) {
            v(" ")
          } else {
            v("")
          }
          let lines : V = @host.sequence([])
          let mut line : V = v("")
          for part in @host.entries(parts) {
            let candidate : V = if truthy(line) {
              @host.combine(@host.combine(line, joiner), part)
            } else {
              part
            }
            if truthy(
                @host.then_value(line, () => {
                  v(
                    number(text_width(candidate, size, @web.undef())) >
                    number(width),
                  )
                }),
              ) {
              @web.call(lines, "push", [line]) |> ignore
              ({
                line = part
                line
              })
              |> ignore
            } else {
              ({
                line = candidate
                line
              })
              |> ignore
            }
          }
          @web.call(lines, "push", [line]) |> ignore
          return lines
        }),
      ],
    ),
    "join",
    [v("\n")],
  )
}

///|
let el : V = v((tag : V, class_name : V, content : V) => {
  let node : V = @web.call(@web.global("document"), "createElement", [tag])
  if truthy(class_name) {
    @host.put(node, "className", class_name) |> ignore
  }
  if truthy(v(!same(content, @web.undef()))) {
    @host.put(node, "textContent", content) |> ignore
  }
  return node
})

///|
let svg : V = v((tag : V, arg_1 : V, content : V) => {
  let attributes : V = @host.default_value(arg_1, () => obj([]))
  let node : V = @web.call(@web.global("document"), "createElementNS", [
    v("http://www.w3.org/2000/svg"),
    tag,
  ])
  for
    element_1942 in @host.entries(
      @web.call(@web.global("Object"), "entries", [attributes]),
    ) {
    let group_1942 : V = element_1942
    let key : V = @web.opt(group_1942, "0")
    let value : V = @web.opt(group_1942, "1")
    @web.call(node, "setAttribute", [
      key,
      @host.invoke(@web.global("String"), [value]),
    ])
    |> ignore
  }
  if truthy(v(!same(content, @web.undef()))) {
    @host.put(node, "textContent", content) |> ignore
  }
  return node
})

///|
let svg_text : V = v((
  parent : V,
  x : V,
  y : V,
  value : V,
  arg_4 : V,
  arg_5 : V,
  arg_6 : V,
) => {
  let size : V = @host.default_value(arg_4, () => v(24))
  let anchor : V = @host.default_value(arg_5, () => v("middle"))
  let class_name : V = @host.default_value(arg_6, () => v(""))
  let node : V = @host.invoke(svg, [
    v("text"),
    obj([
      ("x", x),
      ("y", y),
      ("font-size", size),
      ("text-anchor", anchor),
      ("class", class_name),
    ]),
  ])
  @web.call(
    @web.call(@host.invoke(@web.global("String"), [value]), "split", [v("\n")]),
    "forEach",
    [
      v((line : V, index : V) => {
        if truthy(@host.fallback(line, () => index)) {
          @web.call(node, "append", [
            @host.invoke(svg, [
              v("tspan"),
              obj([
                ("x", x),
                ("dy", if truthy(index) { v("1.4em") } else { v(0) }),
              ]),
              @host.fallback(line, () => v(" ")),
            ]),
          ])
          |> ignore
        }
        @web.undef()
      }),
    ],
  )
  |> ignore
  @web.call(parent, "append", [node]) |> ignore
  return node
})

///|
fn stage(parent : V, number_value : V, arg_2 : V) -> V {
  let class_name : V = @host.default_value(arg_2, () => v(""))
  let node : V = @host.invoke(svg, [
    v("g"),
    obj([("data-stage", number_value), ("class", class_name)]),
  ])
  @web.call(parent, "append", [node]) |> ignore
  return node
}

///|
fn box(
  parent : V,
  x : V,
  y : V,
  w : V,
  h : V,
  title : V,
  arg_6 : V,
  arg_7 : V,
) -> V {
  let detail : V = @host.default_value(arg_6, () => v(""))
  let tone : V = @host.default_value(arg_7, () => v("green"))
  @web.call(parent, "append", [
    @host.invoke(svg, [
      v("rect"),
      obj([
        ("x", x),
        ("y", y),
        ("width", w),
        ("height", h),
        ("rx", v(14)),
        ("class", v("lv-box lv-" + string(tone))),
      ]),
    ]),
  ])
  |> ignore
  let title_size : V = @web.call(@web.global("Math"), "min", [
    v(27),
    v(
      number(v(number(v(27)) * number(v(number(w) - number(v(30)))))) /
      number(
        @web.call(@web.global("Math"), "max", [
          v(1),
          text_width(title, v(27), v(650)),
        ]),
      ),
    ),
  ])
  @host.invoke(svg_text, [
    parent,
    @host.combine(x, v(number(w) / number(v(2)))),
    @host.combine(
      y,
      if truthy(detail) {
        v(42)
      } else {
        @host.combine(v(number(h) / number(v(2))), v(8))
      },
    ),
    title,
    title_size,
    v("middle"),
    v("lv-title"),
  ])
  |> ignore
  if truthy(detail) {
    @host.invoke(svg_text, [
      parent,
      @host.combine(x, v(number(w) / number(v(2)))),
      @host.combine(y, v(82)),
      wrap_text(detail, v(number(w) - number(v(28))), v(23)),
      v(23),
      v("middle"),
      v("lv-detail"),
    ])
    |> ignore
  }
  @web.undef()
}

///|
fn arrow(parent : V, x1 : V, y1 : V, x2 : V, y2 : V, arg_5 : V) -> V {
  let label : V = @host.default_value(arg_5, () => v(""))
  let d : V = v(
    "M " + string(x1) + " " + string(y1) + " L " + string(x2) + " " + string(y2),
  )
  @web.call(parent, "append", [
    @host.invoke(svg, [
      v("path"),
      obj([
        ("d", d),
        ("class", v("lv-edge")),
        (
          "marker-end",
          v(
            "url(#" +
            string(
              @web.call(
                @web.call(parent, "closest", [v("svg")]),
                "getAttribute",
                [v("data-marker-id")],
              ),
            ) +
            ")",
          ),
        ),
      ]),
    ]),
  ])
  |> ignore
  @web.call(parent, "append", [
    @host.invoke(svg, [
      v("path"),
      obj([("d", d), ("pathLength", v(100)), ("class", v("lv-signal"))]),
    ]),
  ])
  |> ignore
  if truthy(label) {
    @host.invoke(svg_text, [
      parent,
      v(number(@host.combine(x1, x2)) / number(v(2))),
      v(number(v(number(@host.combine(y1, y2)) / number(v(2)))) - number(v(14))),
      label,
      v(18),
    ])
    |> ignore
  }
  @web.undef()
}

///|
fn draw(visual : V, locale : V) -> V {
  let marker_id : V = v(
    "lecture-arrow-" +
    string(
      {
        measurement.marker = @host.combine(measurement.marker, v(1))
        measurement.marker
      },
    ),
  )
  let root : V = @host.invoke(svg, [
    v("svg"),
    obj([
      ("viewBox", v("0 0 1100 420")),
      ("role", v("img")),
      (
        "aria-label",
        @host.invoke(pick, [
          @host.fallback(@web.opt(visual, "alt"), () => {
            @web.opt(visual, "caption")
          }),
          locale,
        ]),
      ),
      ("data-marker-id", marker_id),
      ("class", v("lecture-svg lv-type-" + string(@web.opt(visual, "type")))),
    ]),
  ])
  let defs : V = @host.invoke(svg, [v("defs")])
  let marker : V = @host.invoke(svg, [
    v("marker"),
    obj([
      ("id", marker_id),
      ("viewBox", v("0 0 10 10")),
      ("refX", v(9)),
      ("refY", v(5)),
      ("markerWidth", v(7)),
      ("markerHeight", v(7)),
      ("orient", v("auto-start-reverse")),
    ]),
  ])
  @web.call(marker, "append", [
    @host.invoke(svg, [
      v("path"),
      obj([("d", v("M 0 0 L 10 5 L 0 10 z")), ("fill", v("#507c69"))]),
    ]),
  ])
  |> ignore
  @web.call(defs, "append", [marker]) |> ignore
  @web.call(root, "append", [defs]) |> ignore
  let txt : V = v((value : V) => @host.invoke(pick, [value, locale]))
  if truthy(
      @host.optional_method(
        @web.opt(@web.global("window"), "LunaWhiteboard"),
        "render",
        [
          root,
          visual,
          locale,
          obj([
            ("svg", svg),
            ("svgText", svg_text),
            ("stage", v(stage)),
            ("arrow", v(arrow)),
            ("pick", pick),
          ]),
        ],
      ),
    ) {
    return root
  }
  if truthy(
      @host.optional_method(
        @web.opt(@web.global("window"), "LunaStudio"),
        "render",
        [
          root,
          visual,
          locale,
          obj([
            ("svg", svg),
            ("svgText", svg_text),
            ("stage", v(stage)),
            ("arrow", v(arrow)),
            ("pick", pick),
          ]),
        ],
      ),
    ) {
    return root
  }
  if truthy(v(same(@web.opt(visual, "type"), v("flow")))) {
    let items : V = @web.opt(visual, "items")
    let gap : V = v(42)
    let width : V = @web.call(@web.global("Math"), "min", [
      v(290),
      v(
        number(
          v(
            number(v(1020)) -
            number(
              v(
                number(gap) *
                number(v(number(@web.opt(items, "length")) - number(v(1)))),
              ),
            ),
          ),
        ) /
        number(@web.opt(items, "length")),
      ),
    ])
    let left : V = v(
      number(
        v(
          number(
            v(
              number(v(1100)) -
              number(v(number(width) * number(@web.opt(items, "length")))),
            ),
          ) -
          number(
            v(
              number(gap) *
              number(v(number(@web.opt(items, "length")) - number(v(1)))),
            ),
          ),
        ),
      ) /
      number(v(2)),
    )
    @web.call(items, "forEach", [
      v((item : V, i : V) => {
        let g : V = stage(root, @host.combine(i, v(1)), @web.undef())
        let x : V = @host.combine(
          left,
          v(number(i) * number(@host.combine(width, gap))),
        )
        box(
          g,
          x,
          v(120),
          width,
          v(156),
          @host.invoke(txt, [@web.opt(item, "title")]),
          @host.invoke(txt, [@web.opt(item, "detail")]),
          @host.fallback(@web.opt(item, "tone"), () => v("green")),
        )
        |> ignore
        if truthy(i) {
          arrow(
            g,
            @host.combine(v(number(x) - number(gap)), v(7)),
            v(198),
            v(number(x) - number(v(8))),
            v(198),
            @web.undef(),
          )
          |> ignore
        }
        @web.undef()
      }),
    ])
    |> ignore
  } else if truthy(v(same(@web.opt(visual, "type"), v("compare")))) {
    let cols : V = @web.opt(visual, "columns")
    let width : V = v(
      number(
        v(
          number(v(1040)) -
          number(
            v(
              number(v(number(@web.opt(cols, "length")) - number(v(1)))) *
              number(v(26)),
            ),
          ),
        ),
      ) /
      number(@web.opt(cols, "length")),
    )
    @web.call(cols, "forEach", [
      v((col : V, i : V) => {
        let g : V = stage(root, @host.combine(i, v(1)), @web.undef())
        let x : V = @host.combine(
          v(30),
          v(number(i) * number(@host.combine(width, v(26)))),
        )
        let colors : V = @host.sequence([
          v("#7965c7"),
          v("#338ea7"),
          v("#26947e"),
        ])
        @web.call(g, "append", [
          @host.invoke(svg, [
            v("rect"),
            obj([
              ("x", x),
              ("y", v(35)),
              ("width", width),
              ("height", v(5)),
              ("fill", @host.lookup(colors, v(number(i) % number(v(3))))),
            ]),
          ]),
        ])
        |> ignore
        @host.invoke(svg_text, [
          g,
          x,
          v(83),
          @web.call(
            @host.invoke(@web.global("String"), [@host.combine(i, v(1))]),
            "padStart",
            [v(2), v("0")],
          ),
          v(18),
          v("start"),
          v("lv-comparison-index"),
        ])
        |> ignore
        @host.invoke(svg_text, [
          g,
          @host.combine(x, v(35)),
          v(83),
          @host.invoke(txt, [@web.opt(col, "title")]),
          @web.call(@web.global("Math"), "min", [
            v(27),
            v(
              number(
                v(number(v(27)) * number(v(number(width) - number(v(42))))),
              ) /
              number(
                @web.call(@web.global("Math"), "max", [
                  v(1),
                  text_width(
                    @host.invoke(txt, [@web.opt(col, "title")]),
                    v(27),
                    v(650),
                  ),
                ]),
              ),
            ),
          ]),
          v("start"),
          v("lv-title"),
        ])
        |> ignore
        @web.call(
          @host.fallback(@web.opt(col, "lines"), () => @host.sequence([])),
          "forEach",
          [
            v((line : V, j : V) => {
              @host.invoke(svg_text, [
                g,
                @host.combine(x, v(5)),
                @host.combine(v(157), v(number(j) * number(v(78)))),
                wrap_text(
                  @host.invoke(txt, [line]),
                  v(number(width) - number(v(12))),
                  if truthy(@web.opt(col, "mono")) {
                    v(22)
                  } else {
                    v(25)
                  },
                ),
                if truthy(@web.opt(col, "mono")) {
                  v(22)
                } else {
                  v(25)
                },
                v("start"),
                if truthy(@web.opt(col, "mono")) {
                  v("lv-mono")
                } else {
                  v("")
                },
              ])
              |> ignore
              @web.undef()
            }),
          ],
        )
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
  } else if truthy(v(same(@web.opt(visual, "type"), v("tokens")))) {
    let g1 : V = stage(root, v(1), @web.undef())
    @host.invoke(svg_text, [
      g1,
      v(550),
      v(62),
      @host.invoke(txt, [@web.opt(visual, "sentence")]),
      v(32),
    ])
    |> ignore
    let pieces : V = @web.opt(visual, "pieces")
    let width : V = @web.call(@web.global("Math"), "min", [
      v(168),
      v(number(v(990)) / number(@web.opt(pieces, "length"))),
    ])
    let left : V = v(
      number(
        v(
          number(v(1100)) -
          number(v(number(@web.opt(pieces, "length")) * number(width))),
        ),
      ) /
      number(v(2)),
    )
    @web.call(pieces, "forEach", [
      v((part : V, i : V) => {
        let g : V = stage(root, @host.combine(i, v(2)), v("lv-token"))
        let x : V = @host.combine(left, v(number(i) * number(width)))
        box(
          g,
          @host.combine(x, v(5)),
          v(132),
          v(number(width) - number(v(10))),
          v(98),
          @host.invoke(txt, [part]),
          @web.undef(),
          @web.undef(),
        )
        |> ignore
        @host.invoke(svg_text, [
          g,
          @host.combine(x, v(number(width) / number(v(2)))),
          v(278),
          @host.invoke(@web.global("String"), [
            @host.coalesce(@host.lookup(@web.opt(visual, "ids"), i), () => {
              v("ID " + string(@host.combine(i, v(1))))
            }),
          ]),
          v(22),
          v("middle"),
          v("lv-mono"),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    let last : V = stage(
      root,
      @host.combine(@web.opt(pieces, "length"), v(2)),
      @web.undef(),
    )
    @host.invoke(svg_text, [
      last,
      v(550),
      v(365),
      @host.invoke(txt, [@web.opt(visual, "result")]),
      v(26),
    ])
    |> ignore
  } else if truthy(v(same(@web.opt(visual, "type"), v("prediction")))) {
    let g1 : V = stage(root, v(1), @web.undef())
    box(
      g1,
      v(32),
      v(120),
      v(390),
      v(150),
      @host.invoke(txt, [@web.opt(visual, "context")]),
      @host.invoke(txt, [@web.opt(visual, "contextDetail")]),
      @web.undef(),
    )
    |> ignore
    @web.call(@web.opt(visual, "candidates"), "forEach", [
      v((item : V, i : V) => {
        let g : V = stage(root, v(2), @web.undef())
        let y : V = @host.combine(v(80), v(number(i) * number(v(86))))
        @host.invoke(svg_text, [
          g,
          v(460),
          @host.combine(y, v(29)),
          @host.invoke(txt, [@web.opt(item, "label")]),
          v(25),
          v("start"),
        ])
        |> ignore
        @web.call(g, "append", [
          @host.invoke(svg, [
            v("rect"),
            obj([
              ("x", v(610)),
              ("y", y),
              ("width", v(number(v(350)) * number(@web.opt(item, "value")))),
              ("height", v(42)),
              ("rx", v(6)),
              ("class", v("lv-bar")),
            ]),
          ]),
        ])
        |> ignore
        @host.invoke(svg_text, [
          g,
          v(1010),
          @host.combine(y, v(30)),
          v(
            string(
              @web.call(@web.global("Math"), "round", [
                v(number(@web.opt(item, "value")) * number(v(100))),
              ]),
            ) +
            "%",
          ),
          v(25),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    let g3 : V = stage(root, v(3), @web.undef())
    box(
      g3,
      v(320),
      v(318),
      v(460),
      v(72),
      @host.invoke(txt, [@web.opt(visual, "result")]),
      v(""),
      v("gold"),
    )
    |> ignore
  } else if truthy(v(same(@web.opt(visual, "type"), v("graph")))) {
    for
      edge in @host.entries(
        @host.fallback(@web.opt(visual, "edges"), () => @host.sequence([])),
      ) {
      let g : V = stage(
        root,
        @host.fallback(@web.opt(edge, "step"), () => v(1)),
        @web.undef(),
      )
      let a : V = @web.call(@web.opt(visual, "nodes"), "find", [
        v((n : V) => v(same(@web.opt(n, "id"), @web.opt(edge, "from")))),
      ])
      let b : V = @web.call(@web.opt(visual, "nodes"), "find", [
        v((n : V) => v(same(@web.opt(n, "id"), @web.opt(edge, "to")))),
      ])
      if truthy(@host.fallback(v(!truthy(a)), () => v(!truthy(b)))) {
        continue
      }
      let horizontal : V = v(
        number(
          @web.call(@web.global("Math"), "abs", [
            v(number(@web.opt(b, "x")) - number(@web.opt(a, "x"))),
          ]),
        ) >
        number(
          @web.call(@web.global("Math"), "abs", [
            v(number(@web.opt(b, "y")) - number(@web.opt(a, "y"))),
          ]),
        ),
      )
      let x1 : V = @host.combine(
        @host.combine(
          @web.opt(a, "x"),
          v(number(@web.opt(a, "w")) / number(v(2))),
        ),
        if truthy(horizontal) {
          v(
            number(
              v(
                number(
                  @web.call(@web.global("Math"), "sign", [
                    v(number(@web.opt(b, "x")) - number(@web.opt(a, "x"))),
                  ]),
                ) *
                number(@web.opt(a, "w")),
              ),
            ) /
            number(v(2)),
          )
        } else {
          v(0)
        },
      )
      let y1 : V = @host.combine(
        @host.combine(
          @web.opt(a, "y"),
          v(number(@web.opt(a, "h")) / number(v(2))),
        ),
        if truthy(horizontal) {
          v(0)
        } else {
          v(
            number(
              v(
                number(
                  @web.call(@web.global("Math"), "sign", [
                    v(number(@web.opt(b, "y")) - number(@web.opt(a, "y"))),
                  ]),
                ) *
                number(@web.opt(a, "h")),
              ),
            ) /
            number(v(2)),
          )
        },
      )
      let x2 : V = v(
        number(
          @host.combine(
            @web.opt(b, "x"),
            v(number(@web.opt(b, "w")) / number(v(2))),
          ),
        ) -
        number(
          if truthy(horizontal) {
            v(
              number(
                v(
                  number(
                    @web.call(@web.global("Math"), "sign", [
                      v(number(@web.opt(b, "x")) - number(@web.opt(a, "x"))),
                    ]),
                  ) *
                  number(@web.opt(b, "w")),
                ),
              ) /
              number(v(2)),
            )
          } else {
            v(0)
          },
        ),
      )
      let y2 : V = v(
        number(
          @host.combine(
            @web.opt(b, "y"),
            v(number(@web.opt(b, "h")) / number(v(2))),
          ),
        ) -
        number(
          if truthy(horizontal) {
            v(0)
          } else {
            v(
              number(
                v(
                  number(
                    @web.call(@web.global("Math"), "sign", [
                      v(number(@web.opt(b, "y")) - number(@web.opt(a, "y"))),
                    ]),
                  ) *
                  number(@web.opt(b, "h")),
                ),
              ) /
              number(v(2)),
            )
          },
        ),
      )
      arrow(g, x1, y1, x2, y2, @host.invoke(txt, [@web.opt(edge, "label")]))
      |> ignore
    }
    for node in @host.entries(@web.opt(visual, "nodes")) {
      let g : V = stage(
        root,
        @host.fallback(@web.opt(node, "step"), () => v(1)),
        @web.undef(),
      )
      box(
        g,
        @web.opt(node, "x"),
        @web.opt(node, "y"),
        @web.opt(node, "w"),
        @web.opt(node, "h"),
        @host.invoke(txt, [@web.opt(node, "title")]),
        @host.invoke(txt, [@web.opt(node, "detail")]),
        @host.fallback(@web.opt(node, "tone"), () => v("green")),
      )
      |> ignore
    }
  } else if truthy(v(same(@web.opt(visual, "type"), v("timeline")))) {
    let x : V = v(70)
    let unit : V = v(320)
    let g1 : V = stage(root, v(1), @web.undef())
    arrow(g1, x, v(270), v(1030), v(270), @web.undef()) |> ignore
    @host.invoke(svg_text, [g1, x, v(315), v("0"), v(24)]) |> ignore
    @host.invoke(svg_text, [g1, v(1030), v(315), v("t"), v(24)]) |> ignore
    let g2 : V = stage(root, v(2), @web.undef())
    @web.call(g2, "append", [
      @host.invoke(svg, [
        v("rect"),
        obj([
          ("x", x),
          ("y", v(120)),
          ("width", v(number(v(0.8)) * number(unit))),
          ("height", v(80)),
          ("rx", v(10)),
          ("class", v("lv-wait lv-bar")),
        ]),
      ]),
    ])
    |> ignore
    @host.invoke(svg_text, [
      g2,
      @host.combine(x, v(number(v(0.4)) * number(unit))),
      v(164),
      @host.invoke(txt, [@web.opt(visual, "wait")]),
      v(24),
    ])
    |> ignore
    @host.invoke(svg_text, [
      g2,
      @host.combine(x, v(number(v(0.8)) * number(unit))),
      v(245),
      v("0.8 s"),
      v(24),
    ])
    |> ignore
    let g3 : V = stage(root, v(3), @web.undef())
    @web.call(g3, "append", [
      @host.invoke(svg, [
        v("rect"),
        obj([
          ("x", @host.combine(x, v(number(v(0.8)) * number(unit)))),
          ("y", v(120)),
          ("width", v(number(v(2)) * number(unit))),
          ("height", v(80)),
          ("rx", v(10)),
          ("class", v("lv-bar")),
        ]),
      ]),
    ])
    |> ignore
    @host.invoke(svg_text, [
      g3,
      @host.combine(x, v(number(v(1.8)) * number(unit))),
      v(164),
      @host.invoke(txt, [@web.opt(visual, "decode")]),
      v(24),
    ])
    |> ignore
    @host.invoke(svg_text, [
      g3,
      @host.combine(x, v(number(v(2.8)) * number(unit))),
      v(245),
      v("2.8 s"),
      v(24),
    ])
    |> ignore
    for i = v(0); truthy(v(number(i) < number(v(21)))); i = v(number(i) + 1.0) {
      let dot : V = stage(root, v(3), @web.undef())
      @web.call(dot, "append", [
        @host.invoke(svg, [
          v("circle"),
          obj([
            (
              "cx",
              @host.combine(
                @host.combine(x, v(number(v(0.8)) * number(unit))),
                v(number(i) * number(v(32))),
              ),
            ),
            ("cy", v(218)),
            ("r", v(4)),
            ("class", v("lv-dot")),
          ]),
        ]),
      ])
      |> ignore
    }
    let g4 : V = stage(root, v(4), @web.undef())
    @host.invoke(svg_text, [
      g4,
      v(550),
      v(378),
      @host.invoke(txt, [@web.opt(visual, "result")]),
      v(27),
    ])
    |> ignore
  } else if truthy(v(same(@web.opt(visual, "type"), v("lanes")))) {
    let max : V = @host.fallback(@web.opt(visual, "max"), () => {
      @web.call(
        @web.global("Math"),
        "max",
        @host.spread([
          v(
            @web.call(@web.global("Array"), "from", [
              @web.call(@web.opt(visual, "rows"), "map", [
                v((r : V) => @web.opt(r, "value")),
              ]),
            ]),
          ),
        ]).cast(),
      )
    })
    @web.call(@web.opt(visual, "rows"), "forEach", [
      v((row : V, i : V) => {
        let g : V = stage(root, @host.combine(i, v(1)), @web.undef())
        let y : V = @host.combine(v(60), v(number(i) * number(v(130))))
        @host.invoke(svg_text, [
          g,
          v(30),
          @host.combine(y, v(38)),
          @host.invoke(txt, [@web.opt(row, "label")]),
          v(24),
          v("start"),
        ])
        |> ignore
        let x : V = v(260)
        let mut offset : V = v(0)
        let parts : V = @host.fallback(@web.opt(row, "parts"), () => {
          @host.sequence([
            obj([
              ("value", @web.opt(row, "value")),
              (
                "label",
                @host.combine(
                  @host.combine(@web.opt(row, "value"), v(" ")),
                  @host.fallback(@web.opt(visual, "unit"), () => v("")),
                ),
              ),
            ]),
          ])
        })
        @web.call(parts, "forEach", [
          v((part : V, j : V) => {
            let width : V = v(
              number(v(number(@web.opt(part, "value")) / number(max))) *
              number(v(750)),
            )
            @web.call(g, "append", [
              @host.invoke(svg, [
                v("rect"),
                obj([
                  ("x", @host.combine(x, offset)),
                  ("y", y),
                  (
                    "width",
                    @web.call(@web.global("Math"), "max", [
                      v(number(width) - number(v(5))),
                      v(3),
                    ]),
                  ),
                  ("height", v(70)),
                  ("rx", v(8)),
                  (
                    "class",
                    v(
                      "lv-bar " +
                      string(
                        if truthy(v(number(j) % number(v(2)))) {
                          v("lv-wait")
                        } else {
                          v("")
                        },
                      ),
                    ),
                  ),
                ]),
              ]),
            ])
            |> ignore
            @host.invoke(svg_text, [
              g,
              @host.combine(
                @host.combine(x, offset),
                v(number(width) / number(v(2))),
              ),
              @host.combine(y, v(43)),
              @host.invoke(txt, [@web.opt(part, "label")]),
              v(22),
            ])
            |> ignore
            ({
              offset = @host.combine(offset, width)
              offset
            })
            |> ignore
            @web.undef()
          }),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
  } else if truthy(v(same(@web.opt(visual, "type"), v("batch")))) {
    @host.invoke(svg_text, [
      root,
      v(80),
      v(38),
      @host.invoke(txt, [@web.opt(visual, "incoming")]),
      v(24),
      v("start"),
    ])
    |> ignore
    @host.invoke(svg_text, [
      root,
      v(550),
      v(38),
      @host.invoke(txt, [@web.opt(visual, "engine")]),
      v(24),
    ])
    |> ignore
    @host.invoke(svg_text, [
      root,
      v(930),
      v(38),
      @host.invoke(txt, [@web.opt(visual, "output")]),
      v(24),
    ])
    |> ignore
    for i = v(0); truthy(v(number(i) < number(v(6)))); i = v(number(i) + 1.0) {
      let g : V = stage(root, v(1), @web.undef())
      box(
        g,
        v(50),
        @host.combine(v(68), v(number(i) * number(v(51)))),
        v(205),
        v(40),
        v("R" + string(@host.combine(i, v(1)))),
        v(""),
        v("gray"),
      )
      |> ignore
    }
    let g2 : V = stage(root, v(2), @web.undef())
    box(
      g2,
      v(390),
      v(112),
      v(320),
      v(186),
      @host.invoke(txt, [@web.opt(visual, "batch")]),
      @host.invoke(txt, [@web.opt(visual, "batchDetail")]),
      @web.undef(),
    )
    |> ignore
    arrow(g2, v(270), v(205), v(378), v(205), @web.undef()) |> ignore
    let g3 : V = stage(root, v(3), @web.undef())
    arrow(g3, v(724), v(205), v(820), v(205), @web.undef()) |> ignore
    box(
      g3,
      v(835),
      v(112),
      v(220),
      v(186),
      @host.invoke(txt, [@web.opt(visual, "result")]),
      @host.invoke(txt, [@web.opt(visual, "resultDetail")]),
      v("gold"),
    )
    |> ignore
  } else if truthy(v(same(@web.opt(visual, "type"), v("diffusion")))) {
    let labels : V = @web.opt(visual, "labels")
    for i = v(0); truthy(v(number(i) < number(v(4)))); i = v(number(i) + 1.0) {
      let g : V = stage(root, @host.combine(i, v(1)), @web.undef())
      let x : V = @host.combine(v(20), v(number(i) * number(v(275))))
      @web.call(g, "append", [
        @host.invoke(svg, [
          v("rect"),
          obj([
            ("x", x),
            ("y", v(56)),
            ("width", v(240)),
            ("height", v(240)),
            ("rx", v(12)),
            ("fill", v("#edf2eb")),
          ]),
        ]),
      ])
      |> ignore
      let picture : V = @host.invoke(svg, [
        v("g"),
        obj([("opacity", v(number(i) / number(v(3))))]),
      ])
      @web.call(picture, "append", [
        @host.invoke(svg, [
          v("circle"),
          obj([
            ("cx", @host.combine(x, v(180))),
            ("cy", v(108)),
            ("r", v(28)),
            ("fill", v("#e6ac54")),
          ]),
        ]),
        @host.invoke(svg, [
          v("path"),
          obj([
            (
              "d",
              v(
                "M" +
                string(@host.combine(x, v(10))) +
                " 286 L" +
                string(@host.combine(x, v(85))) +
                " 148 L" +
                string(@host.combine(x, v(150))) +
                " 235 L" +
                string(@host.combine(x, v(193))) +
                " 184 L" +
                string(@host.combine(x, v(230))) +
                " 286 Z",
              ),
            ),
            ("fill", v("#548970")),
          ]),
        ]),
      ])
      |> ignore
      @web.call(g, "append", [picture]) |> ignore
      let noise : V = @host.invoke(svg, [
        v("g"),
        obj([("class", if truthy(i) { v("lv-denoise") } else { v("") })]),
      ])
      @web.call(g, "append", [noise]) |> ignore
      for k = v(0)
          truthy(v(number(k) < number(v(150))))
          k = v(number(k) + 1.0) {
        let hash : V = v(
          number(@host.combine(v(number(k) * number(v(7919))), v(104729))) %
          number(v(997)),
        )
        @web.call(noise, "append", [
          @host.invoke(svg, [
            v("rect"),
            obj([
              (
                "x",
                @host.combine(
                  x,
                  v(number(v(number(hash) % number(v(23)))) * number(v(10))),
                ),
              ),
              (
                "y",
                @host.combine(
                  v(58),
                  v(
                    number(
                      v(number(v(number(hash) * number(v(31)))) % number(v(23))),
                    ) *
                    number(v(10)),
                  ),
                ),
              ),
              ("width", v(10)),
              ("height", v(10)),
              (
                "opacity",
                v(
                  number(v(number(v(number(v(3)) - number(i))) / number(v(3)))) *
                  number(v(0.8)),
                ),
              ),
              (
                "fill",
                if truthy(v(number(k) % number(v(2)))) {
                  v("#526a64")
                } else {
                  v("#cad7cb")
                },
              ),
            ]),
          ]),
        ])
        |> ignore
      }
      @host.invoke(svg_text, [
        g,
        @host.combine(x, v(120)),
        v(342),
        @host.invoke(txt, [@host.lookup(labels, i)]),
        v(24),
      ])
      |> ignore
      if truthy(i) {
        arrow(
          g,
          v(number(x) - number(v(24))),
          v(175),
          v(number(x) - number(v(5))),
          v(175),
          @web.undef(),
        )
        |> ignore
      }
    }
  } else if truthy(v(same(@web.opt(visual, "type"), v("protein")))) {
    let g1 : V = stage(root, v(1), @web.undef())
    box(
      g1,
      v(20),
      v(140),
      v(320),
      v(125),
      v("M A K L V F …"),
      @host.invoke(txt, [@web.opt(visual, "sequence")]),
      @web.undef(),
    )
    |> ignore
    let g2 : V = stage(root, v(2), @web.undef())
    arrow(g2, v(358), v(205), v(490), v(205), v("AlphaFold")) |> ignore
    let g3 : V = stage(root, v(3), @web.undef())
    @web.call(g3, "append", [
      @host.invoke(svg, [
        v("path"),
        obj([
          (
            "d",
            v(
              "M565 260 C510 60 750 20 810 150 C855 250 600 350 690 120 C760 -20 985 140 880 285 C800 400 650 255 1000 230",
            ),
          ),
          ("class", v("lv-ribbon")),
          ("pathLength", v(100)),
        ]),
      ]),
    ])
    |> ignore
    @host.invoke(svg_text, [
      g3,
      v(790),
      v(365),
      @host.invoke(txt, [@web.opt(visual, "structure")]),
      v(26),
    ])
    |> ignore
  } else if truthy(v(same(@web.opt(visual, "type"), v("weights")))) {
    let values : V = @host.sequence([
      @host.sequence([
        v("0.12"),
        v("0.40"),
        v("−0.70"),
        v("0.25"),
        v("0.10"),
        v("−0.32"),
      ]),
      @host.sequence([
        v("0.15"),
        v("0.36"),
        v("−0.67"),
        v("0.29"),
        v("0.08"),
        v("−0.30"),
      ]),
    ])
    @web.call(@host.sequence([v(0), v(1)]), "forEach", [
      v((version : V) => {
        let g : V = stage(
          root,
          if truthy(version) {
            v(3)
          } else {
            v(1)
          },
          @web.undef(),
        )
        let left : V = if truthy(version) { v(675) } else { v(40) }
        @host.invoke(svg_text, [
          g,
          @host.combine(left, v(180)),
          v(55),
          @host.invoke(txt, [
            if truthy(version) {
              @web.opt(visual, "after")
            } else {
              @web.opt(visual, "before")
            },
          ]),
          v(28),
        ])
        |> ignore
        @web.call(@host.lookup(values, version), "forEach", [
          v((value : V, i : V) => {
            let x : V = @host.combine(
              left,
              v(number(v(number(i) % number(v(3)))) * number(v(125))),
            )
            let y : V = @host.combine(
              v(95),
              v(
                number(
                  @web.call(@web.global("Math"), "floor", [
                    v(number(i) / number(v(3))),
                  ]),
                ) *
                number(v(110)),
              ),
            )
            @web.call(g, "append", [
              @host.invoke(svg, [
                v("rect"),
                obj([
                  ("x", x),
                  ("y", y),
                  ("width", v(110)),
                  ("height", v(90)),
                  ("rx", v(10)),
                  (
                    "class",
                    if truthy(version) {
                      v("lv-box lv-gold")
                    } else {
                      v("lv-box")
                    },
                  ),
                ]),
              ]),
            ])
            |> ignore
            @host.invoke(svg_text, [
              g,
              @host.combine(x, v(55)),
              @host.combine(y, v(54)),
              value,
              v(27),
              v("middle"),
              v("lv-mono"),
            ])
            |> ignore
            @web.undef()
          }),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    let feedback : V = stage(root, v(2), @web.undef())
    arrow(feedback, v(425), v(185), v(650), v(185), @web.undef()) |> ignore
    @host.invoke(svg_text, [
      feedback,
      v(540),
      v(125),
      @host.invoke(txt, [@web.opt(visual, "feedback")]),
      v(25),
    ])
    |> ignore
    @host.invoke(svg_text, [
      feedback,
      v(540),
      v(335),
      @host.invoke(txt, [@web.opt(visual, "result")]),
      v(24),
    ])
    |> ignore
  } else if truthy(v(same(@web.opt(visual, "type"), v("code")))) {
    @web.call(@web.opt(visual, "panels"), "forEach", [
      v((panel : V, i : V) => {
        let g : V = stage(root, @host.combine(i, v(1)), @web.undef())
        let x : V = @host.combine(v(25), v(number(i) * number(v(550))))
        @web.call(g, "append", [
          @host.invoke(svg, [
            v("rect"),
            obj([
              ("x", x),
              ("y", v(30)),
              ("width", v(520)),
              ("height", v(345)),
              ("rx", v(14)),
              ("class", v("lv-code-bg")),
            ]),
          ]),
        ])
        |> ignore
        @host.invoke(svg_text, [
          g,
          @host.combine(x, v(24)),
          v(77),
          @host.invoke(txt, [@web.opt(panel, "title")]),
          v(26),
          v("start"),
          v("lv-code-title"),
        ])
        |> ignore
        @web.call(
          @host.fallback(@web.opt(panel, "lines"), () => @host.sequence([])),
          "forEach",
          [
            v((line : V, j : V) => {
              @host.invoke(svg_text, [
                g,
                @host.combine(x, v(24)),
                @host.combine(v(137), v(number(j) * number(v(49)))),
                @host.invoke(txt, [line]),
                v(22),
                v("start"),
                v("lv-code-text lv-mono"),
              ])
            }),
          ],
        )
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
  }
  return root
}

///|
fn point_along(points : V, fraction : V) -> V {
  let lengths : V = @web.call(@web.call(points, "slice", [v(1)]), "map", [
    v((p : V, i : V) => {
      @web.call(@web.global("Math"), "hypot", [
        v(
          number(@host.lookup(p, v(0))) -
          number(@host.lookup(@host.lookup(points, i), v(0))),
        ),
        v(
          number(@host.lookup(p, v(1))) -
          number(@host.lookup(@host.lookup(points, i), v(1))),
        ),
      ])
    }),
  ])
  let mut remaining : V = v(
    number(
      @web.call(lengths, "reduce", [
        v((a : V, b : V) => @host.combine(a, b)),
        v(0),
      ]),
    ) *
    number(
      @web.call(@web.global("Math"), "max", [
        v(0),
        @web.call(@web.global("Math"), "min", [v(1), fraction]),
      ]),
    ),
  )
  for i = v(0)
      truthy(v(number(i) < number(@web.opt(lengths, "length"))))
      i = v(number(i) + 1.0) {
    if truthy(v(number(remaining) <= number(@host.lookup(lengths, i)))) {
      let t : V = if truthy(@host.lookup(lengths, i)) {
        v(number(remaining) / number(@host.lookup(lengths, i)))
      } else {
        v(0)
      }
      return @host.sequence([
        @host.combine(
          @host.lookup(@host.lookup(points, i), v(0)),
          v(
            number(
              v(
                number(
                  @host.lookup(
                    @host.lookup(points, @host.combine(i, v(1))),
                    v(0),
                  ),
                ) -
                number(@host.lookup(@host.lookup(points, i), v(0))),
              ),
            ) *
            number(t),
          ),
        ),
        @host.combine(
          @host.lookup(@host.lookup(points, i), v(1)),
          v(
            number(
              v(
                number(
                  @host.lookup(
                    @host.lookup(points, @host.combine(i, v(1))),
                    v(1),
                  ),
                ) -
                number(@host.lookup(@host.lookup(points, i), v(1))),
              ),
            ) *
            number(t),
          ),
        ),
      ])
    }
    ({
      remaining = v(number(remaining) - number(@host.lookup(lengths, i)))
      remaining
    })
    |> ignore
  }
  return @host.fallback(@web.call(points, "at", [v(-number(v(1)))]), () => {
    @host.sequence([v(0), v(0)])
  })
}

///|
fn mechanism_motion(diagram : V, visual : V, locale : V) -> V {
  let labels : V = obj([
    ("context", v("上下文")),
    ("tokens", v("Token")),
    ("compute", v("计算")),
    ("input", v("输入")),
    ("summary", v("摘要")),
    ("prefix", v("前文")),
    ("values", v("数值")),
    ("update", v("更新")),
    ("examples", v("例子")),
    ("source", v("原文")),
    ("instruction", v("任务说明")),
    ("history", v("相关对话")),
    ("evidence", v("依据")),
    ("query", v("检索问题")),
    ("passage", v("相关片段")),
    ("arguments", v("调用参数")),
    ("call", v("调用")),
    ("rain", v("下雨")),
    ("goal", v("目标")),
    ("observation", v("观察")),
    ("code", v("代码")),
    ("tools", v("工具")),
    ("weights", v("参数")),
    ("proposal", v("改进方案")),
    ("assignment", v("任务分配")),
    ("subtask", v("子任务")),
    ("findings", v("调研结果")),
    ("data", v("数据")),
    ("request", v("请求")),
    ("output", v("输出")),
    ("noise", v("噪声")),
    ("decode", v("解码")),
    ("sequence", v("序列")),
    ("prediction", v("预测")),
    ("candidates", v("候选")),
    ("investigate", v("研究")),
    ("observations", v("新观察")),
    ("audio", v("音频")),
    ("transcript", v("转录")),
    ("fields", v("字段")),
    ("tasks", v("待办")),
    ("class", v("类别")),
    ("value", v("数值")),
    ("actions", v("动作")),
    ("applications", v("应用")),
    ("task", v("任务")),
    ("result", v("结果")),
    ("route", v("路线")),
    ("estimate", v("估计")),
    ("cat", v("猫")),
    ("state + text", v("状态与文字")),
    ("1 token", v("1 个 Token")),
    ("next tool", v("下一工具")),
    ("runtime data", v("运行数据")),
    ("place service", v("放置服务")),
    ("shared work", v("协同计算")),
    ("request B", v("请求 B")),
    ("run result", v("运行结果")),
    ("model access", v("模型访问")),
    ("your service", v("自建服务")),
  ])
  @web.call(@web.global("Object"), "assign", [
    labels,
    obj([
      ("ID → vector", v("编号 → 数值")),
      ("proportions", v("组合比例")),
      ("response", v("回答")),
      ("data → weights", v("数据 → 参数")),
      ("one task", v("本次任务")),
      ("Li · Thu", v("小李 · 周四")),
      ("5th", v("次月 5 日")),
      ("need data", v("需要天气")),
      ("audio → text", v("声音 → 文字")),
      ("next action", v("下一动作")),
      ("improve again", v("继续改进")),
      ("instance", v("服务实例")),
      ("send", v("发送")),
      ("same requests", v("相同请求")),
      ("power / network", v("电力 / 网络")),
      ("node", v("节点")),
      ("model service", v("模型服务")),
      ("files", v("文件")),
      ("edit", v("修改")),
      ("revise / run", v("修改 / 运行")),
      ("script", v("文稿")),
      ("time", v("时间")),
      ("timeline", v("时间线")),
      ("model", v("模型")),
      ("software", v("软件")),
      ("service", v("服务")),
    ]),
  ])
  |> ignore
  let mut raf : V = @values.absent
  let mut step : V = v(0)
  let mut progress : V = v(1)
  let mut duration : V = v(1200)
  let mut start : V = v(0)
  let mut restore : V = @host.sequence([])
  let mut effects : V = @host.sequence([])
  let mut ignore_compute : V = v(false)
  let layer : V = @host.invoke(svg, [
    v("g"),
    obj([("aria-hidden", v("true")), ("class", v("mechanism-carrier"))]),
  ])
  @web.call(diagram, "append", [layer]) |> ignore
  let bubble : V = @host.invoke(svg, [
    v("rect"),
    obj([
      ("rx", v(5)),
      ("fill", v("#fff8df")),
      ("stroke", v("#b98a31")),
      ("stroke-width", v(1.5)),
      ("height", v(31)),
    ]),
  ])
  let label : V = @host.invoke(svg, [
    v("text"),
    obj([
      ("text-anchor", v("middle")),
      ("font-size", v(17)),
      ("fill", v("#72531d")),
    ]),
  ])
  @web.call(layer, "append", [bubble, label]) |> ignore
  @host.put(@web.opt(layer, "style"), "display", v("none")) |> ignore
  let scope : V = v((n : V) => {
    @host.sequence(
      @host.spread([
        v(
          @web.call(@web.global("Array"), "from", [
            @web.call(diagram, "querySelectorAll", [
              v("[data-stage=\"" + string(n) + "\"]"),
            ]),
          ]),
        ),
      ]).cast(),
    )
  })
  fn paint(p : V) -> V {
    let spec : V = @host.lookup(
      @web.opt(visual, "motion"),
      v(number(step) - number(v(1))),
    )
    if truthy(v(!truthy(spec))) {
      return @web.undef()
    }
    @host.put(
      @web.opt(diagram, "dataset"),
      "motionProgress",
      @web.call(p, "toFixed", [v(3)]),
    )
    |> ignore
    if truthy(v(same(@web.opt(spec, "kind"), v("flow")))) {
      let words : V = if truthy(v(same(locale, v("en")))) {
        @web.opt(spec, "label")
      } else {
        @host.fallback(@host.lookup(labels, @web.opt(spec, "label")), () => {
          @web.opt(spec, "label")
        })
      }
      let group_15393 : V = point_along(@web.opt(spec, "points"), p)
      let x : V = @web.opt(group_15393, "0")
      let y : V = @web.opt(group_15393, "1")
      let w : V = @web.call(@web.global("Math"), "min", [
        v(192),
        @web.call(@web.global("Math"), "max", [
          v(66),
          @host.combine(
            text_width(@host.fallback(words, () => v("")), v(17), @web.undef()),
            v(22),
          ),
        ]),
      ])
      @host.put(
        @web.opt(layer, "style"),
        "display",
        if truthy(v(number(p) >= number(v(1)))) {
          v("none")
        } else {
          v("")
        },
      )
      |> ignore
      let cx : V = @web.call(@web.global("Math"), "max", [
        @host.combine(v(number(w) / number(v(2))), v(2)),
        @web.call(@web.global("Math"), "min", [
          v(number(v(1098)) - number(v(number(w) / number(v(2))))),
          x,
        ]),
      ])
      let cy : V = @web.call(@web.global("Math"), "max", [
        v(34),
        @web.call(@web.global("Math"), "min", [v(415), y]),
      ])
      @web.call(bubble, "setAttribute", [
        v("x"),
        v(number(cx) - number(v(number(w) / number(v(2))))),
      ])
      |> ignore
      @web.call(bubble, "setAttribute", [v("y"), v(number(cy) - number(v(32)))])
      |> ignore
      @web.call(bubble, "setAttribute", [v("width"), w]) |> ignore
      @web.call(label, "setAttribute", [v("x"), cx]) |> ignore
      @web.call(label, "setAttribute", [v("y"), v(number(cy) - number(v(11)))])
      |> ignore
      @host.put(label, "textContent", @host.fallback(words, () => v("")))
      |> ignore
    }
    for effect_value in @host.entries(effects) {
      @host.invoke(effect_value, [p]) |> ignore
    }
    if truthy(
        @host.then_value(v(same(@web.opt(spec, "kind"), v("compute"))), () => {
          v(!truthy(ignore_compute))
        }),
      ) {
      @host.optional_method(@web.opt(diagram, "studio"), "progress", [step, p])
      |> ignore
    }
    @web.undef()
  }
  let cancel : V = v(() => {
    if truthy(v(!same(raf, @values.absent))) {
      @host.invoke(@web.global("cancelAnimationFrame"), [raf]) |> ignore
    }
    ({
      raf = @values.absent
      raf
    })
    |> ignore
    @web.undef()
  })
  fn frame(now : V) -> V {
    ({
      progress = @web.call(@web.global("Math"), "min", [
        v(1),
        v(number(v(number(now) - number(start))) / number(duration)),
      ])
      progress
    })
    |> ignore
    paint(progress) |> ignore
    if truthy(v(number(progress) < number(v(1)))) {
      ({
        raf = @host.invoke(@web.global("requestAnimationFrame"), [v(frame)])
        raf
      })
      |> ignore
    } else {
      ({
        raf = @values.absent
        raf
      })
      |> ignore
      @web.call(diagram, "dispatchEvent", [
        @web.create("Event", [v("motionend")]),
      ])
      |> ignore
    }
    @web.undef()
  }
  fn prepare(n : V, reason : V) -> V {
    @host.invoke(cancel, []) |> ignore
    @web.call(restore, "forEach", [
      v((fn_value : V) => @host.invoke(fn_value, [])),
    ])
    |> ignore
    ({
      restore = @host.sequence([])
      restore
    })
    |> ignore
    ({
      effects = @host.sequence([])
      effects
    })
    |> ignore
    @host.put(@web.opt(layer, "style"), "display", v("none")) |> ignore
    ({
      step = n
      step
    })
    |> ignore
    ({
      progress = v(0)
      progress
    })
    |> ignore
    let spec : V = @host.lookup(
      @web.opt(visual, "motion"),
      v(number(n) - number(v(1))),
    )
    ({
      duration = @host.fallback(@web.opt(spec, "duration"), () => v(1200))
      duration
    })
    |> ignore
    ({
      ignore_compute = @host.then_value(v(same(reason, v("experiment"))), () => {
        v(same(@web.opt(@web.opt(diagram, "studio"), "kind"), v("batching")))
      })
      ignore_compute
    })
    |> ignore
    if truthy(v(!truthy(spec))) {
      return @web.undef()
    }
    let groups : V = @host.invoke(scope, [n])
    if truthy(v(same(@web.opt(spec, "kind"), v("write")))) {
      for group in @host.entries(groups) {
        for
          t in @host.entries(@web.call(group, "querySelectorAll", [v("text")])) {
          if truthy(
              v(
                !truthy(
                  @web.call(
                    @web.create("RegExp", [
                      @host.fallback(@web.opt(spec, "match"), () => v(".")),
                    ]),
                    "test",
                    [@web.opt(t, "textContent")],
                  ),
                ),
              ),
            ) {
            continue
          }
          let spans : V = if truthy(
              @web.opt(@web.call(t, "querySelectorAll", [v("tspan")]), "length"),
            ) {
            @host.sequence(
              @host.spread([
                v(
                  @web.call(@web.global("Array"), "from", [
                    @web.call(t, "querySelectorAll", [v("tspan")]),
                  ]),
                ),
              ]).cast(),
            )
          } else {
            @host.sequence([t])
          }
          let strings : V = @web.call(spans, "map", [
            v((s : V) => @web.opt(s, "textContent")),
          ])
          @web.call(restore, "push", [
            v(() => {
              @web.call(spans, "forEach", [
                v((s : V, i : V) => {
                  @host.put(s, "textContent", @host.lookup(strings, i))
                  |> ignore
                  @web.undef()
                }),
              ])
            }),
          ])
          |> ignore
          @web.call(effects, "push", [
            v((p : V) => {
              let mut budget : V = @web.call(@web.global("Math"), "ceil", [
                v(
                  number(
                    @web.opt(@web.call(strings, "join", [v("")]), "length"),
                  ) *
                  number(p),
                ),
              ])
              @web.call(spans, "forEach", [
                v((s : V, i : V) => {
                  @host.put(
                    s,
                    "textContent",
                    @web.call(@host.lookup(strings, i), "slice", [
                      v(0),
                      @web.call(@web.global("Math"), "max", [v(0), budget]),
                    ]),
                  )
                  |> ignore
                  ({
                    budget = v(
                      number(budget) -
                      number(@web.opt(@host.lookup(strings, i), "length")),
                    )
                    budget
                  })
                  |> ignore
                  @web.undef()
                }),
              ])
              |> ignore
              @web.undef()
            }),
          ])
          |> ignore
        }
      }
    }
    if truthy(v(same(@web.opt(spec, "kind"), v("grow")))) {
      for group in @host.entries(groups) {
        for
          bar in @host.entries(
            @web.call(group, "querySelectorAll", [v(".lv-bar,.st-quantity")]),
          ) {
          let width : V = @host.invoke(@web.global("Number"), [
            @web.call(bar, "getAttribute", [v("width")]),
          ])
          @web.call(restore, "push", [
            v(() => @web.call(bar, "setAttribute", [v("width"), width])),
          ])
          |> ignore
          @web.call(effects, "push", [
            v((p : V) => {
              @web.call(bar, "setAttribute", [
                v("width"),
                v(number(width) * number(p)),
              ])
            }),
          ])
          |> ignore
        }
      }
    }
    if truthy(v(same(@web.opt(spec, "kind"), v("draw")))) {
      for group in @host.entries(groups) {
        for
          path in @host.entries(
            @web.call(group, "querySelectorAll", [
              v(".st-protein,.lv-ribbon,[data-draw]"),
            ]),
          ) {
          let old : V = @web.call(path, "getAttribute", [v("stroke-dasharray")])
          let offset : V = @web.call(path, "getAttribute", [
            v("stroke-dashoffset"),
          ])
          @web.call(path, "setAttribute", [v("pathLength"), v(100)]) |> ignore
          @web.call(path, "setAttribute", [v("stroke-dasharray"), v(100)])
          |> ignore
          @web.call(restore, "push", [
            v(() => {
              if truthy(v(same(old, @values.absent))) {
                @web.call(path, "removeAttribute", [v("stroke-dasharray")])
                |> ignore
              } else {
                @web.call(path, "setAttribute", [v("stroke-dasharray"), old])
                |> ignore
              }
              if truthy(v(same(offset, @values.absent))) {
                @web.call(path, "removeAttribute", [v("stroke-dashoffset")])
                |> ignore
              } else {
                @web.call(path, "setAttribute", [v("stroke-dashoffset"), offset])
                |> ignore
              }
              @web.undef()
            }),
          ])
          |> ignore
          @web.call(effects, "push", [
            v((p : V) => {
              @web.call(path, "setAttribute", [
                v("stroke-dashoffset"),
                v(number(v(100)) * number(v(number(v(1)) - number(p)))),
              ])
            }),
          ])
          |> ignore
        }
      }
    }
    if truthy(
        @host.then_value(v(same(reason, v("experiment"))), () => {
          v(same(@web.opt(@web.opt(diagram, "studio"), "kind"), v("batching")))
        }),
      ) {
      ({
        progress = v(1)
        progress
      })
      |> ignore
    }
    if truthy(
        @web.opt(
          @web.call(@web.global("window"), "matchMedia", [
            v("(prefers-reduced-motion: reduce)"),
          ]),
          "matches",
        ),
      ) {
      ({
        progress = v(1)
        progress
      })
      |> ignore
    }
    paint(progress) |> ignore
    @web.undef()
  }
  let begin : V = v((n : V, reason : V) => {
    prepare(n, reason) |> ignore
    if truthy(v(number(progress) < number(v(1)))) {
      ({
        start = @web.call(@web.global("performance"), "now", [])
        start
      })
      |> ignore
      ({
        raf = @host.invoke(@web.global("requestAnimationFrame"), [v(frame)])
        raf
      })
      |> ignore
    }
    @web.undef()
  })
  return @host.accessor(
    @host.accessor(
      obj([
        ("start", begin),
        ("pause", cancel),
        (
          "resume",
          v((n : V) => {
            if truthy(
                @host.fallback(v(!same(step, n)), () => {
                  v(number(progress) >= number(v(1)))
                }),
              ) {
              @host.invoke(begin, [n]) |> ignore
            } else {
              ({
                start = v(
                  number(@web.call(@web.global("performance"), "now", [])) -
                  number(v(number(progress) * number(duration))),
                )
                start
              })
              |> ignore
              ({
                raf = @host.invoke(@web.global("requestAnimationFrame"), [
                  v(frame),
                ])
                raf
              })
              |> ignore
            }
            @web.undef()
          }),
        ),
        (
          "discard",
          v(() => {
            @host.invoke(cancel, []) |> ignore
            ({
              progress = v(1)
              progress
            })
            |> ignore
            @web.call(restore, "forEach", [
              v((fn_value : V) => @host.invoke(fn_value, [])),
            ])
            |> ignore
            ({
              restore = @host.sequence([])
              restore
            })
            |> ignore
            @host.put(@web.opt(layer, "style"), "display", v("none")) |> ignore
            @web.undef()
          }),
        ),
        (
          "finish",
          v(() => {
            @host.invoke(cancel, []) |> ignore
            paint(v(1)) |> ignore
            ({
              progress = v(1)
              progress
            })
            |> ignore
            @web.call(restore, "forEach", [
              v((fn_value : V) => @host.invoke(fn_value, [])),
            ])
            |> ignore
            ({
              restore = @host.sequence([])
              restore
            })
            |> ignore
            @host.put(@web.opt(layer, "style"), "display", v("none")) |> ignore
            @web.undef()
          }),
        ),
        (
          "remaining",
          v(() => {
            return v(
              number(duration) * number(v(number(v(1)) - number(progress))),
            )
          }),
        ),
      ]),
      "running",
      v(() => { return v(!same(raf, @values.absent)) }),
    ),
    "complete",
    v(() => { return v(number(progress) >= number(v(1))) }),
  )
}

///|
fn figure(visual : V, arg_1 : V, arg_2 : V) -> V {
  let mut play = @web.undef()
  let mut next = @web.undef()
  let mut experiment = @web.undef()
  let locale : V = @host.default_value(arg_1, () => v("zh-CN"))
  let group_18751 : V = @host.default_value(arg_2, () => obj([]))
  let controls : V = @host.default_value(@web.opt(group_18751, "controls"), () => {
    v(true)
  })
  let root : V = @host.invoke(el, [v("figure"), v("teaching-figure")])
  let viewport : V = @host.invoke(el, [v("div"), v("teaching-viewport")])
  let diagram : V = draw(visual, locale)
  @web.call(viewport, "append", [diagram]) |> ignore
  @web.call(root, "append", [viewport]) |> ignore
  if truthy(@web.opt(visual, "scene")) {
    @host.put(root, "id", v("concept-" + string(@web.opt(visual, "scene"))))
    |> ignore
  }
  let total : V = @web.call(@web.global("Math"), "max", [
    v(1),
    @host.fallback(@web.opt(@web.opt(visual, "steps"), "length"), () => v(3)),
  ])
  let mut current : V = if truthy(controls) { v(1) } else { total }
  let mut playing : V = v(false)
  let motion : V = mechanism_motion(diagram, visual, locale)
  if truthy(@web.opt(visual, "motion")) {
    @web.call(@web.opt(root, "classList"), "add", [v("has-mechanism-motion")])
    |> ignore
  }
  let explanation : V = @host.invoke(el, [v("p"), v("figure-explanation")])
  @web.call(explanation, "setAttribute", [v("aria-live"), v("polite")])
  |> ignore
  let toolbar : V = @host.invoke(el, [v("div"), v("figure-controls")])
  let caption : V = @host.invoke(el, [v("span"), v("figure-step-caption")])
  @web.call(caption, "setAttribute", [v("aria-live"), v("polite")]) |> ignore
  let button : V = v((zh : V, en : V, action : V) => {
    let b : V = @host.invoke(el, [
      v("button"),
      v(""),
      if truthy(v(same(locale, v("en")))) {
        en
      } else {
        zh
      },
    ])
    @host.put(b, "type", v("button")) |> ignore
    @web.call(b, "addEventListener", [v("click"), action]) |> ignore
    @web.call(toolbar, "append", [b]) |> ignore
    return b
  })
  let pause : V = v(() => {
    ({
      playing = v(false)
      playing
    })
    |> ignore
    @web.call(motion, "pause", []) |> ignore
    @web.call(@web.opt(root, "classList"), "add", [v("animation-paused")])
    |> ignore
    if truthy(play) {
      @host.put(
        play,
        "textContent",
        if truthy(v(same(locale, v("en")))) {
          v("Play this step")
        } else {
          v("播放这一步")
        },
      )
      |> ignore
    }
    @web.undef()
  })
  fn update() -> V {
    @web.call(
      @web.call(root, "querySelectorAll", [v("[data-stage]")]),
      "forEach",
      [
        v((node : V) => {
          let step : V = @host.invoke(@web.global("Number"), [
            @web.call(node, "getAttribute", [v("data-stage")]),
          ])
          @web.call(@web.opt(node, "classList"), "toggle", [
            v("stage-hidden"),
            v(number(step) > number(current)),
          ])
          |> ignore
          @web.call(@web.opt(node, "classList"), "toggle", [
            v("stage-active"),
            v(same(step, current)),
          ])
          |> ignore
          @web.undef()
        }),
      ],
    )
    |> ignore
    @host.put(
      caption,
      "textContent",
      v(
        string(current) +
        "/" +
        string(total) +
        " · " +
        string(
          @host.invoke(pick, [
            @host.fallback(
              @host.lookup(
                @web.opt(visual, "steps"),
                v(number(current) - number(v(1))),
              ),
              () => @web.opt(visual, "caption"),
            ),
            locale,
          ]),
        ),
      ),
    )
    |> ignore
    @host.put(
      @web.opt(root, "dataset"),
      "step",
      @host.invoke(@web.global("String"), [current]),
    )
    |> ignore
    if truthy(next) {
      @host.put(next, "disabled", v(number(current) >= number(total))) |> ignore
    }
    @host.optional_method(@web.opt(diagram, "studio"), "stage", [current])
    |> ignore
    @host.put(
      explanation,
      "textContent",
      @host.fallback(
        @host.optional_method(@web.opt(diagram, "studio"), "explain", [current]),
        () => {
          @host.invoke(pick, [
            @host.fallback(
              @host.lookup(
                @web.opt(visual, "beats"),
                v(number(current) - number(v(1))),
              ),
              () => v(""),
            ),
            locale,
          ])
        },
      ),
    )
    |> ignore
    @web.call(root, "dispatchEvent", [
      @web.create("CustomEvent", [
        v("lecturestep"),
        obj([("detail", obj([("step", current)]))]),
      ]),
    ])
    |> ignore
    @web.undef()
  }
  let playback_label : V = v(() => {
    if truthy(play) {
      @host.put(
        play,
        "textContent",
        if truthy(@web.opt(motion, "running")) {
          if truthy(v(same(locale, v("en")))) {
            v("Pause")
          } else {
            v("暂停")
          }
        } else if truthy(v(same(locale, v("en")))) {
          v("Play this step")
        } else {
          v("播放这一步")
        },
      )
      |> ignore
    }
    @web.undef()
  })
  fn advance() -> V {
    @web.call(motion, "finish", []) |> ignore
    if truthy(v(number(current) < number(total))) {
      ({
        let prior = current
        ({
          current = @host.combine(current, v(1))
          current
        })
        |> ignore
        prior
      })
      |> ignore
    }
    @web.call(@web.opt(root, "classList"), "remove", [v("animation-paused")])
    |> ignore
    update() |> ignore
    @web.call(motion, "start", [current]) |> ignore
    @host.invoke(playback_label, []) |> ignore
    @web.undef()
  }
  let reset : V = if truthy(controls) {
    @host.invoke(button, [
      v("重来"),
      v("Restart"),
      v(() => {
        @host.invoke(pause, []) |> ignore
        @web.call(motion, "finish", []) |> ignore
        ({
          current = v(1)
          current
        })
        |> ignore
        @host.optional_method(experiment, "reset", []) |> ignore
        @web.call(@web.opt(root, "classList"), "remove", [v("animation-paused")])
        |> ignore
        update() |> ignore
        @web.undef()
      }),
    ])
  } else {
    @values.absent
  }
  play = if truthy(controls) {
    @host.invoke(button, [
      v("播放这一步"),
      v("Play this step"),
      v(() => {
        if truthy(@host.fallback(playing, () => @web.opt(motion, "running"))) {
          @host.invoke(pause, []) |> ignore
          return @web.undef()
        }
        ({
          playing = v(true)
          playing
        })
        |> ignore
        @web.call(@web.opt(root, "classList"), "remove", [v("animation-paused")])
        |> ignore
        @host.put(
          play,
          "textContent",
          if truthy(v(same(locale, v("en")))) {
            v("Pause")
          } else {
            v("暂停")
          },
        )
        |> ignore
        update() |> ignore
        @web.call(motion, "resume", [current]) |> ignore
        ({
          playing = @web.opt(motion, "running")
          playing
        })
        |> ignore
        @host.invoke(playback_label, []) |> ignore
        @web.undef()
      }),
    ])
  } else {
    @values.absent
  }
  next = if truthy(controls) {
    @host.invoke(button, [
      v("下一步"),
      v("Next step"),
      v(() => {
        @host.invoke(pause, []) |> ignore
        advance() |> ignore
        @web.undef()
      }),
    ])
  } else {
    @values.absent
  }
  @web.call(diagram, "addEventListener", [
    v("motionend"),
    v(() => {
      ({
        playing = v(false)
        playing
      })
      |> ignore
      @host.invoke(playback_label, []) |> ignore
      @web.undef()
    }),
  ])
  |> ignore
  let experiment_factory : V = if truthy(
      @host.optional_method(
        @web.opt(@web.opt(diagram, "studio"), "kind"),
        "startsWith",
        [v("board-")],
      ),
    ) {
    @web.opt(@web.global("window"), "LunaWhiteboard")
  } else {
    @web.opt(@web.global("window"), "LunaStudio")
  }
  experiment = if truthy(controls) {
    @host.optional_method(experiment_factory, "controls", [
      diagram,
      locale,
      v((step : V) => {
        ({
          current = @web.call(@web.global("Math"), "max", [
            current,
            @web.call(@web.global("Math"), "min", [total, step]),
          ])
          current
        })
        |> ignore
        @web.call(@web.opt(root, "classList"), "remove", [v("animation-paused")])
        |> ignore
        update() |> ignore
        @web.call(motion, "start", [current, v("experiment")]) |> ignore
        @host.invoke(playback_label, []) |> ignore
        @web.undef()
      }),
      v(() => {
        @host.invoke(pause, []) |> ignore
        if truthy(
            v(
              same(@web.opt(@web.opt(diagram, "studio"), "kind"), v("batching")),
            ),
          ) {
          @web.call(motion, "discard", []) |> ignore
        } else {
          @web.call(motion, "finish", []) |> ignore
        }
        @web.undef()
      }),
    ])
  } else {
    @values.absent
  }
  if truthy(@web.opt(visual, "beats")) {
    @web.call(root, "append", [explanation]) |> ignore
  }
  if truthy(controls) {
    @web.call(toolbar, "append", [caption]) |> ignore
    @web.call(root, "append", [toolbar]) |> ignore
  }
  if truthy(experiment) {
    @web.call(toolbar, "append", [experiment]) |> ignore
  }
  if truthy(@web.opt(visual, "caption")) {
    @web.call(root, "append", [
      @host.invoke(el, [
        v("figcaption"),
        v(""),
        @host.invoke(pick, [@web.opt(visual, "caption"), locale]),
      ]),
    ])
    |> ignore
  }
  @host.put(root, "stop", pause) |> ignore
  @host.put(
    root,
    "advance",
    v(() => {
      @host.invoke(pause, []) |> ignore
      advance() |> ignore
      @web.undef()
    }),
  )
  |> ignore
  @host.put(root, "reset", v(() => @host.optional_method(reset, "click", [])))
  |> ignore
  @host.put(
    root,
    "goToStep",
    v((step : V, arg_1 : V) => {
      let group_22404 : V = @host.default_value(arg_1, () => obj([]))
      let reset_experiment : V = @host.default_value(
        @web.opt(group_22404, "resetExperiment"),
        () => v(false),
      )
      @host.invoke(pause, []) |> ignore
      @web.call(motion, "finish", []) |> ignore
      if truthy(reset_experiment) {
        @host.optional_method(experiment, "reset", []) |> ignore
      }
      ({
        current = @web.call(@web.global("Math"), "max", [
          v(1),
          @web.call(@web.global("Math"), "min", [
            total,
            @host.fallback(@host.invoke(@web.global("Number"), [step]), () => {
              v(1)
            }),
          ]),
        ])
        current
      })
      |> ignore
      @web.call(@web.opt(root, "classList"), "remove", [v("animation-paused")])
      |> ignore
      update() |> ignore
      @web.call(motion, "start", [current]) |> ignore
      @host.invoke(playback_label, []) |> ignore
      @web.undef()
    }),
  )
  |> ignore
  update() |> ignore
  return root
}

///|
fn flatten(data : V) -> V {
  let frames : V = @host.sequence([])
  for lesson in @host.entries(@web.opt(data, "lessons")) {
    for slide in @host.entries(@web.opt(lesson, "slides")) {
      @web.call(frames, "push", [
        @host.merge([
          obj([]),
          slide,
          obj([
            ("page_id", @web.opt(lesson, "page_id")),
            ("chapter", @web.opt(lesson, "title")),
          ]),
        ]),
      ])
      |> ignore
    }
    if truthy(
        v(same(@web.opt(lesson, "page_id"), @web.opt(data, "break_after"))),
      ) {
      @web.call(frames, "push", [
        obj([
          ("id", v("class-break")),
          ("page_id", @web.opt(lesson, "page_id")),
          ("minutes", @web.opt(data, "break_minutes")),
          (
            "title",
            obj([("zh", v("休息 10 分钟")), ("en", v("10-minute break"))]),
          ),
          (
            "lead",
            obj([
              (
                "zh",
                v(
                  "下半场：训练反馈、算力与选型，再看实际工作。",
                ),
              ),
              (
                "en",
                v(
                  "Next: training and feedback, infrastructure, selection and actual work.",
                ),
              ),
            ]),
          ),
          (
            "notes",
            obj([
              (
                "zh",
                @host.sequence([
                  v(
                    "在 50 分钟处休息。回来从语料与参数计数接上，再解释训练信号，不重新做开场。",
                  ),
                ]),
              ),
              (
                "en",
                @host.sequence([
                  v(
                    "Break at minute 50. Resume with corpora and parameter counts, then training signals.",
                  ),
                ]),
              ),
            ]),
          ),
          ("kind", v("break")),
        ]),
      ])
      |> ignore
    }
  }
  @web.call(frames, "push", [
    obj([
      ("id", v("class-questions")),
      (
        "page_id",
        @web.opt(
          @web.call(@web.opt(data, "lessons"), "at", [v(-number(v(1)))]),
          "page_id",
        ),
      ),
      ("minutes", @web.opt(data, "questions_minutes")),
      (
        "title",
        obj([
          ("zh", v("问题与讨论")),
          ("en", v("Questions and discussion")),
        ]),
      ),
      (
        "lead",
        obj([
          (
            "zh",
            v(
              "模型怎样生成？工具怎样接入？计算在哪里发生？",
            ),
          ),
          (
            "en",
            v(
              "How does generation work? How are tools connected? Where does computation happen?",
            ),
          ),
        ]),
      ),
      (
        "notes",
        obj([
          (
            "zh",
            @host.sequence([
              v(
                "留出最后 5 分钟。沿着模型、harness、基础设施定位问题，再回到相关图。",
              ),
            ]),
          ),
          (
            "en",
            @host.sequence([
              v(
                "Reserve the final five minutes. Locate questions in the model, harness or infrastructure, then return to the relevant figure.",
              ),
            ]),
          ),
        ]),
      ),
      ("kind", v("questions")),
    ]),
  ])
  |> ignore
  return @web.call(frames, "map", [
    v((frame : V, index : V) => {
      @host.merge([
        obj([]),
        frame,
        obj([
          ("number", @host.combine(index, v(1))),
          (
            "speaking",
            @host.lookup(
              @web.opt(data, "speaking_pages"),
              @web.opt(frame, "id"),
            ),
          ),
        ]),
      ])
    }),
  ])
}

///|
fn index_items(groups : V, arg_1 : V) -> V {
  let query : V = @host.default_value(arg_1, () => v(""))
  let terms : V = @web.call(
    @web.call(
      @web.call(
        @web.call(
          @web.call(@host.invoke(@web.global("String"), [query]), "normalize", [
            v("NFKC"),
          ]),
          "toLocaleLowerCase",
          [],
        ),
        "trim",
        [],
      ),
      "split",
      [@web.create("RegExp", [v("\\s+"), v("")])],
    ),
    "filter",
    [@web.global("Boolean")],
  )
  return @web.call(groups, "flatMap", [
    v((group : V) => {
      @web.call(
        @host.fallback(@web.opt(group, "items"), () => @host.sequence([])),
        "filter",
        [
          v((item : V) => {
            let haystack : V = @web.call(
              @web.call(
                @web.call(@web.global("JSON"), "stringify", [
                  @host.sequence([
                    @web.opt(group, "title"),
                    @web.opt(item, "title"),
                    @web.opt(item, "takeaway"),
                    @web.opt(item, "concepts"),
                  ]),
                ]),
                "normalize",
                [v("NFKC")],
              ),
              "toLocaleLowerCase",
              [],
            )
            return @web.call(terms, "every", [
              v((term : V) => @web.call(haystack, "includes", [term])),
            ])
          }),
        ],
      )
    }),
  ])
}

///|
fn course_index(groups : V, locale : V, arg_2 : V) -> V {
  let group_24420 : V = @host.default_value(arg_2, () => obj([]))
  let on_read : V = @web.opt(group_24420, "onRead")
  let on_present : V = @web.opt(group_24420, "onPresent")
  let en : V = v(same(locale, v("en")))
  let root : V = @host.invoke(el, [v("section"), v("course-index")])
  let search : V = @host.invoke(el, [v("div"), v("course-index-search")])
  let label : V = @host.invoke(el, [
    v("label"),
    v(""),
    if truthy(en) {
      v("Find a concept")
    } else {
      v("查找概念")
    },
  ])
  let input : V = @host.invoke(el, [v("input")])
  @host.put(input, "type", v("search")) |> ignore
  @host.put(
    input,
    "placeholder",
    if truthy(en) {
      v("Token, RAG, cache, latency…")
    } else {
      v("Token、RAG、缓存、延迟…")
    },
  )
  |> ignore
  @web.call(input, "setAttribute", [
    v("aria-label"),
    if truthy(en) {
      v("Find a concept")
    } else {
      v("查找概念")
    },
  ])
  |> ignore
  @web.call(label, "append", [input]) |> ignore
  let count : V = @host.invoke(el, [v("span"), v("course-index-count")])
  @web.call(count, "setAttribute", [v("role"), v("status")]) |> ignore
  @web.call(search, "append", [label, count]) |> ignore
  @web.call(root, "append", [search]) |> ignore
  let body : V = @host.invoke(el, [v("div"), v("course-index-groups")])
  @web.call(root, "append", [body]) |> ignore
  let link : V = v((label : V, href : V, handler : V, item : V) => {
    let a : V = @host.invoke(el, [v("a"), v(""), label])
    @host.put(a, "href", href) |> ignore
    if truthy(handler) {
      @web.call(a, "addEventListener", [
        v("click"),
        v((event : V) => {
          if truthy(
              @host.fallback(
                @host.fallback(
                  @host.fallback(
                    @host.fallback(v(!same(@web.opt(event, "button"), v(0))), () => {
                      @web.opt(event, "metaKey")
                    }),
                    () => @web.opt(event, "ctrlKey"),
                  ),
                  () => @web.opt(event, "shiftKey"),
                ),
                () => @web.opt(event, "altKey"),
              ),
            ) {
            return @web.undef()
          }
          @web.call(event, "preventDefault", []) |> ignore
          @host.invoke(handler, [item]) |> ignore
          @web.undef()
        }),
      ])
      |> ignore
    }
    return a
  })
  fn update() -> V {
    let matches : V = @web.create("Set", [
      @web.call(index_items(groups, @web.opt(input, "value")), "map", [
        v((item : V) => @web.opt(item, "id")),
      ]),
    ])
    @web.call(body, "replaceChildren", []) |> ignore
    @host.put(
      count,
      "textContent",
      if truthy(en) {
        v(string(@web.opt(matches, "size")) + " concepts")
      } else {
        v(string(@web.opt(matches, "size")) + " 个概念")
      },
    )
    |> ignore
    for group in @host.entries(groups) {
      let items : V = @web.call(@web.opt(group, "items"), "filter", [
        v((item : V) => @web.call(matches, "has", [@web.opt(item, "id")])),
      ])
      if truthy(v(!truthy(@web.opt(items, "length")))) {
        continue
      }
      let section : V = @host.invoke(el, [v("section"), v("course-index-group")])
      let heading : V = @host.invoke(el, [
        v("h2"),
        v(""),
        @host.invoke(pick, [@web.opt(group, "title"), locale]),
      ])
      @host.put(heading, "id", v("course-" + string(@web.opt(group, "id"))))
      |> ignore
      @web.call(section, "append", [heading]) |> ignore
      let list : V = @host.invoke(el, [v("ul")])
      for item in @host.entries(items) {
        let reading : V = v(same(@web.opt(item, "presentation"), v(false)))
        let row : V = @host.invoke(el, [
          v("li"),
          v(
            "course-index-row" +
            string(if truthy(reading) { v(" is-reading") } else { v("") }),
          ),
        ])
        let description : V = @host.invoke(el, [
          v("div"),
          v("course-index-description"),
        ])
        @web.call(description, "append", [
          @host.invoke(el, [
            v("strong"),
            v(""),
            @host.invoke(pick, [@web.opt(item, "title"), locale]),
          ]),
          @host.invoke(el, [
            v("p"),
            v(""),
            @host.invoke(pick, [@web.opt(item, "takeaway"), locale]),
          ]),
        ])
        |> ignore
        let actions : V = @host.invoke(el, [v("div"), v("course-index-actions")])
        let read : V = v(
          "?page=" +
          string(
            @host.invoke(@web.global("encodeURIComponent"), [
              @web.opt(item, "page_id"),
            ]),
          ) +
          "#" +
          string(
            @host.invoke(@web.global("encodeURIComponent"), [
              @host.fallback(@web.opt(item, "anchor"), () => {
                v("concept-" + string(@web.opt(item, "id")))
              }),
            ]),
          ),
        )
        let present : V = v(
          "?page=" +
          string(
            @host.invoke(@web.global("encodeURIComponent"), [
              @web.opt(item, "page_id"),
            ]),
          ) +
          "&view=lecture&slide=" +
          string(
            @host.invoke(@web.global("encodeURIComponent"), [
              @host.fallback(@web.opt(item, "slide_id"), () => {
                @web.opt(item, "id")
              }),
            ]),
          ),
        )
        let read_link : V = @host.invoke(link, [
          if truthy(en) {
            v("Read")
          } else {
            v("阅读")
          },
          read,
          on_read,
          item,
        ])
        @web.call(read_link, "setAttribute", [
          v("aria-label"),
          v(
            string(if truthy(en) { v("Read") } else { v("阅读") }) +
            "：" +
            string(@host.invoke(pick, [@web.opt(item, "title"), locale])),
          ),
        ])
        |> ignore
        @web.call(actions, "append", [read_link]) |> ignore
        if truthy(v(!truthy(reading))) {
          let present_link : V = @host.invoke(link, [
            if truthy(en) {
              v("Present")
            } else {
              v("投屏")
            },
            present,
            on_present,
            item,
          ])
          @web.call(present_link, "setAttribute", [
            v("aria-label"),
            v(
              string(if truthy(en) { v("Present") } else { v("投屏") }) +
              "：" +
              string(@host.invoke(pick, [@web.opt(item, "title"), locale])),
            ),
          ])
          |> ignore
          @web.call(actions, "append", [present_link]) |> ignore
          @web.call(row, "append", [
            @host.invoke(el, [
              v("span"),
              v("course-index-time"),
              v(
                string(@web.opt(item, "start")) +
                "–" +
                string(
                  @host.combine(
                    @web.opt(item, "start"),
                    @web.opt(item, "minutes"),
                  ),
                ) +
                " min",
              ),
            ]),
          ])
          |> ignore
        }
        @web.call(row, "append", [description, actions]) |> ignore
        @web.call(list, "append", [row]) |> ignore
      }
      @web.call(section, "append", [list]) |> ignore
      @web.call(body, "append", [section]) |> ignore
    }
    if truthy(v(!truthy(@web.opt(matches, "size")))) {
      @web.call(body, "append", [
        @host.invoke(el, [
          v("p"),
          v("course-index-empty"),
          if truthy(en) {
            v("No matching concept. Try another term.")
          } else {
            v("没有匹配的概念，请换一个关键词。")
          },
        ]),
      ])
      |> ignore
    }
    @web.undef()
  }
  @web.call(input, "addEventListener", [
    v("input"),
    v(() => {
      update() |> ignore
      @web.call(root, "dispatchEvent", [
        @web.create("CustomEvent", [v("courseindexchange")]),
      ])
      |> ignore
      @web.undef()
    }),
  ])
  |> ignore
  update() |> ignore
  return root
}

///|
fn create_controller(arg_0 : V) -> V {
  let group_27126 : V = arg_0
  let get_locale : V = @web.opt(group_27126, "getLocale")
  let get_page : V = @web.opt(group_27126, "getPage")
  let get_index_groups : V = @web.opt(group_27126, "getIndexGroups")
  let render_page : V = @web.opt(group_27126, "renderPage")
  let change_locale : V = @web.opt(group_27126, "changeLocale")
  let mut data : V = @web.undef()
  let mut frames : V = @host.sequence([])
  let mut index : V = v(0)
  let mut root : V = @web.undef()
  let mut current_figure : V = @web.undef()
  let mut notes_open : V = v(false)
  let mut focus_before : V = @web.undef()
  let language : V = v(() => {
    if truthy(v(same(@host.invoke(get_locale, []), v("en")))) {
      v("en")
    } else {
      v("zh-CN")
    }
  })
  fn stop() -> V {
    @host.optional_method(current_figure, "stop", []) |> ignore
    @web.undef()
  }
  fn close(arg_0 : V) -> V {
    let group_27417 : V = @host.default_value(arg_0, () => obj([]))
    let update_url : V = @host.default_value(
      @web.opt(group_27417, "updateUrl"),
      () => v(true),
    )
    let page_id : V = @web.opt(group_27417, "pageId")
    if truthy(v(!truthy(root))) {
      return @web.undef()
    }
    stop() |> ignore
    @web.call(root, "remove", []) |> ignore
    ({
      root = @values.absent
      root
    })
    |> ignore
    @web.call(
      @web.opt(@web.opt(@web.global("document"), "body"), "classList"),
      "remove",
      [v("lecture-open")],
    )
    |> ignore
    let page : V = @host.fallback(
      @host.fallback(page_id, () => {
        @web.opt(@host.lookup(frames, index), "page_id")
      }),
      () => @host.invoke(get_page, []),
    )
    if truthy(update_url) {
      let url : V = @web.create("URL", [
        @web.opt(@web.global("location"), "href"),
      ])
      @web.call(@web.opt(url, "searchParams"), "delete", [v("view")]) |> ignore
      @web.call(@web.opt(url, "searchParams"), "delete", [v("slide")]) |> ignore
      @web.call(@web.opt(url, "searchParams"), "set", [v("page"), page])
      |> ignore
      @web.call(@web.global("history"), "pushState", [obj([]), v(""), url])
      |> ignore
    }
    @host.invoke(render_page, [page]) |> ignore
    @host.optional_method(focus_before, "focus", []) |> ignore
    @web.undef()
  }
  fn show_index(show : (V, V) -> V) -> V {
    stop() |> ignore
    let focus_before_index : V = @web.opt(
      @web.global("document"),
      "activeElement",
    )
    let locale : V = @host.invoke(language, [])
    let en : V = v(same(locale, v("en")))
    let dialog : V = @host.invoke(el, [v("dialog"), v("lecture-index-dialog")])
    @web.call(dialog, "setAttribute", [
      v("aria-label"),
      if truthy(en) {
        v("Course directory")
      } else {
        v("课程目录")
      },
    ])
    |> ignore
    let header : V = @host.invoke(el, [v("header"), v("lecture-index-header")])
    let title : V = @host.invoke(el, [
      v("h2"),
      v(""),
      if truthy(en) {
        v("Course directory")
      } else {
        v("课程目录")
      },
    ])
    let dismiss : V = @host.invoke(el, [
      v("button"),
      v(""),
      if truthy(en) {
        v("Back to class")
      } else {
        v("返回课堂")
      },
    ])
    @host.put(dismiss, "type", v("button")) |> ignore
    @web.call(dismiss, "addEventListener", [
      v("click"),
      v(() => @web.call(dialog, "close", [])),
    ])
    |> ignore
    @web.call(header, "append", [title, dismiss]) |> ignore
    @web.call(dialog, "append", [header]) |> ignore
    @web.call(dialog, "append", [
      course_index(
        @host.fallback(@host.optional_invoke(get_index_groups, []), () => {
          @web.opt(data, "outline")
        }),
        locale,
        obj([
          (
            "onPresent",
            v((item : V) => {
              @web.call(dialog, "close", []) |> ignore
              show(
                @web.call(frames, "findIndex", [
                  v((frame : V) => {
                    v(
                      same(
                        @web.opt(frame, "id"),
                        @host.fallback(@web.opt(item, "slide_id"), () => {
                          @web.opt(item, "id")
                        }),
                      ),
                    )
                  }),
                ]),
                @web.undef(),
              )
              |> ignore
              @web.undef()
            }),
          ),
          (
            "onRead",
            v((item : V) => {
              @web.call(dialog, "close", []) |> ignore
              let url : V = @web.create("URL", [
                @web.opt(@web.global("location"), "href"),
              ])
              @web.call(@web.opt(url, "searchParams"), "delete", [v("view")])
              |> ignore
              @web.call(@web.opt(url, "searchParams"), "delete", [v("slide")])
              |> ignore
              @web.call(@web.opt(url, "searchParams"), "set", [
                v("page"),
                @web.opt(item, "page_id"),
              ])
              |> ignore
              @host.put(
                url,
                "hash",
                @host.fallback(@web.opt(item, "anchor"), () => {
                  v("concept-" + string(@web.opt(item, "id")))
                }),
              )
              |> ignore
              @web.call(@web.global("history"), "pushState", [
                obj([]),
                v(""),
                url,
              ])
              |> ignore
              close(
                obj([
                  ("updateUrl", v(false)),
                  ("pageId", @web.opt(item, "page_id")),
                ]),
              )
              |> ignore
              @web.undef()
            }),
          ),
        ]),
      ),
    ])
    |> ignore
    @web.call(dialog, "addEventListener", [
      v("close"),
      v(() => {
        @web.call(dialog, "remove", []) |> ignore
        if truthy(@host.optional_method(root, "contains", [focus_before_index])) {
          @web.call(focus_before_index, "focus", []) |> ignore
        }
        @web.undef()
      }),
    ])
    |> ignore
    @web.call(root, "append", [dialog]) |> ignore
    @web.call(dialog, "showModal", []) |> ignore
    @web.call(@web.call(dialog, "querySelector", [v("input")]), "focus", [])
    |> ignore
    @web.undef()
  }
  fn show(next_index : V, arg_1 : V) -> V {
    let update_url : V = @host.default_value(arg_1, () => v(true))
    stop() |> ignore
    ({
      index = @web.call(@web.global("Math"), "max", [
        v(0),
        @web.call(@web.global("Math"), "min", [
          v(number(@web.opt(frames, "length")) - number(v(1))),
          next_index,
        ]),
      ])
      index
    })
    |> ignore
    let frame : V = @host.lookup(frames, index)
    let locale : V = @host.invoke(language, [])
    let en : V = v(same(locale, v("en")))
    @web.call(root, "replaceChildren", []) |> ignore
    @host.put(
      @web.global("document"),
      "title",
      v(
        string(@host.invoke(pick, [@web.opt(frame, "title"), locale])) +
        " · " +
        string(if truthy(en) { v("AI class") } else { v("AI 课堂") }),
      ),
    )
    |> ignore
    let top : V = @host.invoke(el, [v("header"), v("lecture-top")])
    let chapter : V = @host.invoke(el, [v("select"), v("lecture-chapters")])
    @web.call(chapter, "setAttribute", [
      v("aria-label"),
      if truthy(en) {
        v("Lesson")
      } else {
        v("课程章节")
      },
    ])
    |> ignore
    @web.call(@web.opt(data, "lessons"), "forEach", [
      v((lesson : V) => {
        let option : V = @host.invoke(el, [
          v("option"),
          v(""),
          @host.invoke(pick, [@web.opt(lesson, "title"), locale]),
        ])
        @host.put(option, "value", @web.opt(lesson, "page_id")) |> ignore
        @host.put(
          option,
          "selected",
          v(same(@web.opt(frame, "page_id"), @web.opt(lesson, "page_id"))),
        )
        |> ignore
        @web.call(chapter, "append", [option]) |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    @web.call(chapter, "addEventListener", [
      v("change"),
      v(() => {
        show(
          @web.call(frames, "findIndex", [
            v((f : V) => {
              v(same(@web.opt(f, "page_id"), @web.opt(chapter, "value")))
            }),
          ]),
          @web.undef(),
        )
      }),
    ])
    |> ignore
    @web.call(top, "append", [chapter]) |> ignore
    let controls : V = @host.invoke(el, [v("div"), v("lecture-top-actions")])
    let b : V = v((zh : V, english : V, fn_value : V) => {
      let button : V = @host.invoke(el, [
        v("button"),
        v(""),
        if truthy(en) {
          english
        } else {
          zh
        },
      ])
      @host.put(button, "type", v("button")) |> ignore
      @web.call(button, "addEventListener", [v("click"), fn_value]) |> ignore
      @web.call(controls, "append", [button]) |> ignore
      return button
    })
    @host.invoke(b, [v("目录"), v("Contents"), v(() => show_index(show))])
    |> ignore
    @host.invoke(b, [
      if truthy(en) {
        v("中文")
      } else {
        v("English")
      },
      v("中文"),
      v(() => {
        @host.invoke(change_locale, [
          if truthy(en) {
            v("zh-CN")
          } else {
            v("en")
          },
        ])
        |> ignore
        show(index, v(false)) |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    let notes : V = @host.invoke(el, [v("aside"), v("lecture-notes")])
    let mut notes_button = @web.undef()
    notes_button = @host.invoke(b, [
      v("讲稿"),
      v("Speaker notes"),
      v(() => {
        ({
          notes_open = v(!truthy(notes_open))
          notes_open
        })
        |> ignore
        @host.put(notes, "hidden", v(!truthy(notes_open))) |> ignore
        @web.call(notes_button, "setAttribute", [
          v("aria-expanded"),
          @host.invoke(@web.global("String"), [notes_open]),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    @web.call(notes_button, "setAttribute", [
      v("aria-expanded"),
      @host.invoke(@web.global("String"), [notes_open]),
    ])
    |> ignore
    @host.invoke(b, [
      v("退出投屏"),
      v("Exit presentation"),
      v(() => close(@web.undef())),
    ])
    |> ignore
    @web.call(top, "append", [controls]) |> ignore
    @web.call(root, "append", [top]) |> ignore
    let canvas : V = @host.invoke(el, [v("section"), v("lecture-canvas")])
    @web.call(canvas, "setAttribute", [
      v("aria-label"),
      if truthy(en) {
        v("Current slide")
      } else {
        v("当前投屏页")
      },
    ])
    |> ignore
    @host.put(@web.opt(canvas, "dataset"), "scene", @web.opt(frame, "id"))
    |> ignore
    let heading : V = @host.invoke(el, [
      v("h1"),
      v(""),
      @host.invoke(pick, [@web.opt(frame, "title"), locale]),
    ])
    @host.put(heading, "tabIndex", v(-number(v(1)))) |> ignore
    @web.call(canvas, "append", [
      heading,
      @host.invoke(el, [
        v("p"),
        v("lecture-lead"),
        @host.invoke(pick, [@web.opt(frame, "lead"), locale]),
      ]),
    ])
    |> ignore
    if truthy(@web.opt(frame, "visual")) {
      ({
        current_figure = figure(@web.opt(frame, "visual"), locale, @web.undef())
        current_figure
      })
      |> ignore
      @web.call(canvas, "append", [current_figure]) |> ignore
    } else {
      ({
        current_figure = @values.absent
        current_figure
      })
      |> ignore
      @web.call(@web.opt(canvas, "classList"), "add", [v("lecture-pause")])
      |> ignore
      let time : V = @host.invoke(el, [
        v("div"),
        v("lecture-break-time"),
        if truthy(v(same(@web.opt(frame, "kind"), v("break")))) {
          v("10 min")
        } else {
          v("5 min")
        },
      ])
      @web.call(canvas, "append", [time]) |> ignore
    }
    if truthy(@web.opt(frame, "key")) {
      @web.call(canvas, "append", [
        @host.invoke(el, [
          v("p"),
          v("lecture-key"),
          @host.invoke(pick, [@web.opt(frame, "key"), locale]),
        ]),
      ])
      |> ignore
    }
    @web.call(root, "append", [canvas]) |> ignore
    let footer : V = @host.invoke(el, [v("footer"), v("lecture-footer")])
    let previous : V = @host.invoke(el, [
      v("button"),
      v(""),
      if truthy(en) {
        v("← Previous")
      } else {
        v("← 上一页")
      },
    ])
    @host.put(previous, "disabled", v(same(index, v(0)))) |> ignore
    @web.call(previous, "addEventListener", [
      v("click"),
      v(() => show(v(number(index) - number(v(1))), @web.undef())),
    ])
    |> ignore
    let elapsed : V = @web.call(
      @web.call(frames, "slice", [v(0), index]),
      "reduce",
      [v((sum : V, f : V) => @host.combine(sum, @web.opt(f, "minutes"))), v(0)],
    )
    @web.call(footer, "append", [
      previous,
      @host.invoke(el, [
        v("span"),
        v("lecture-position"),
        v(
          string(@host.combine(index, v(1))) +
          " / " +
          string(@web.opt(frames, "length")) +
          " · " +
          string(elapsed) +
          "–" +
          string(@host.combine(elapsed, @web.opt(frame, "minutes"))) +
          " min",
        ),
      ]),
    ])
    |> ignore
    let next : V = @host.invoke(el, [
      v("button"),
      v(""),
      if truthy(en) {
        v("Next →")
      } else {
        v("下一页 →")
      },
    ])
    @host.put(
      next,
      "disabled",
      v(same(index, v(number(@web.opt(frames, "length")) - number(v(1))))),
    )
    |> ignore
    @web.call(next, "addEventListener", [
      v("click"),
      v(() => show(@host.combine(index, v(1)), @web.undef())),
    ])
    |> ignore
    @web.call(footer, "append", [next]) |> ignore
    @web.call(root, "append", [footer]) |> ignore

    @host.put(notes, "hidden", v(!truthy(notes_open))) |> ignore
    @web.call(notes, "setAttribute", [
      v("aria-label"),
      if truthy(en) {
        v("Speaker notes")
      } else {
        v("讲稿")
      },
    ])
    |> ignore
    @web.call(notes, "append", [
      @host.invoke(el, [
        v("strong"),
        v(""),
        v(
          string(
            if truthy(en) {
              v("Speaking time")
            } else {
              v("讲授时间")
            },
          ) +
          " · " +
          string(@web.opt(frame, "minutes")) +
          " min",
        ),
      ]),
    ])
    |> ignore
    let script_links : V = @host.invoke(el, [v("p"), v("speaker-script-links")])
    let script_link : V = @host.invoke(el, [
      v("a"),
      v(""),
      if truthy(en) {
        v("Complete Chinese script")
      } else {
        v("整套逐页讲稿")
      },
    ])
    @host.put(
      script_link,
      "href",
      @host.invoke(asset_url, [
        v(
          "./ai-speaker-script.html#" +
          string(
            @host.invoke(@web.global("encodeURIComponent"), [
              @web.opt(frame, "id"),
            ]),
          ),
        ),
      ]),
    )
    |> ignore
    @host.put(script_link, "target", v("_blank")) |> ignore
    @host.put(script_link, "rel", v("noopener")) |> ignore
    @web.call(script_links, "append", [script_link]) |> ignore
    @web.call(notes, "append", [script_links]) |> ignore
    if truthy(
        @host.then_value(v(!truthy(en)), () => @web.opt(frame, "speaking")),
      ) {
      let script : V = @web.opt(frame, "speaking")
      let verbatim : V = @host.invoke(el, [v("section"), v("speaker-verbatim")])
      @web.call(verbatim, "setAttribute", [
        v("aria-label"),
        v("逐字讲解稿"),
      ])
      |> ignore
      @web.call(verbatim, "append", [
        @host.invoke(el, [
          v("h2"),
          v(""),
          v(
            "第 " +
            string(@web.opt(frame, "number")) +
            " / " +
            string(@web.opt(frames, "length")) +
            " 页 · " +
            string(elapsed) +
            "–" +
            string(@host.combine(elapsed, @web.opt(frame, "minutes"))) +
            " 分钟",
          ),
        ]),
        @host.invoke(el, [
          v("p"),
          v("speaker-spoken"),
          @web.opt(script, "opening"),
        ]),
      ])
      |> ignore
      if truthy(@web.opt(@web.opt(script, "steps"), "length")) {
        @web.call(verbatim, "append", [
          @host.invoke(el, [
            v("p"),
            v("speaker-direction"),
            v(
              "演示按钮会恢复该示例的初始数值。灰色操作提示不朗读。",
            ),
          ]),
        ])
        |> ignore
      }
      for item in @host.entries(@web.opt(script, "steps")) {
        let section : V = @host.invoke(el, [
          v("section"),
          v(
            "speaker-segment" +
            string(
              if truthy(v(same(@web.opt(item, "step"), v(1)))) {
                v(" note-current")
              } else {
                v("")
              },
            ),
          ),
        ])
        @host.put(
          @web.opt(section, "dataset"),
          "noteStep",
          @host.invoke(@web.global("String"), [@web.opt(item, "step")]),
        )
        |> ignore
        @web.call(section, "append", [
          @host.invoke(el, [
            v("h3"),
            v(""),
            v(
              string(@web.opt(item, "step")) +
              " · " +
              string(@web.opt(item, "label")),
            ),
          ]),
        ])
        |> ignore
        let action : V = @host.invoke(el, [
          v("p"),
          v("speaker-direction"),
          @web.opt(item, "action"),
        ])
        let show_step : V = @host.invoke(el, [
          v("button"),
          v("speaker-demo"),
          v("演示这一步"),
        ])
        @host.put(show_step, "type", v("button")) |> ignore
        @web.call(show_step, "setAttribute", [
          v("aria-label"),
          v(
            "演示第 " +
            string(@web.opt(item, "step")) +
            " 步：" +
            string(@web.opt(item, "label")),
          ),
        ])
        |> ignore
        @web.call(show_step, "addEventListener", [
          v("click"),
          v(() => {
            @host.optional_method(current_figure, "goToStep", [
              @web.opt(item, "step"),
              obj([("resetExperiment", v(true))]),
            ])
          }),
        ])
        |> ignore
        @web.call(section, "append", [
          action,
          show_step,
          @host.invoke(el, [v("p"), v("speaker-spoken"), @web.opt(item, "text")]),
        ])
        |> ignore
        @web.call(verbatim, "append", [section]) |> ignore
      }
      for
        item in @host.entries(
          @host.fallback(@web.opt(script, "guidance"), () => @host.sequence([])),
        ) {
        @web.call(verbatim, "append", [
          @host.invoke(el, [
            v("p"),
            v("speaker-direction"),
            @web.opt(item, "action"),
          ]),
          @host.invoke(el, [v("p"), v("speaker-spoken"), @web.opt(item, "text")]),
        ])
        |> ignore
      }
      @web.call(verbatim, "append", [
        @host.invoke(el, [v("h3"), v(""), v("收束与衔接")]),
        @host.invoke(el, [
          v("p"),
          v("speaker-spoken"),
          @web.opt(script, "closing"),
        ]),
      ])
      |> ignore
      @web.call(notes, "append", [verbatim]) |> ignore
    }
    let preparation : V = @host.invoke(el, [
      v("details"),
      v("speaker-preparation"),
    ])
    let preparation_title : V = @host.invoke(el, [
      v("summary"),
      v(""),
      if truthy(en) {
        v("Teaching outline and reference")
      } else {
        v("备课参考：原理、节奏与学生追问")
      },
    ])
    @web.call(preparation, "append", [preparation_title]) |> ignore
    @host.put(
      preparation,
      "open",
      @host.fallback(en, () => v(!truthy(@web.opt(frame, "speaking")))),
    )
    |> ignore
    let reference : V = @host.invoke(el, [v("div"), v("speaker-reference")])
    if truthy(@web.opt(frame, "teaching")) {
      let teaching : V = @web.opt(frame, "teaching")
      @web.call(reference, "append", [
        @host.invoke(el, [
          v("p"),
          v("speaker-opening"),
          @host.invoke(pick, [@web.opt(teaching, "opening"), locale]),
        ]),
      ])
      |> ignore
      if truthy(@web.opt(teaching, "pacing")) {
        @web.call(reference, "append", [
          @host.invoke(el, [
            v("p"),
            v("speaker-pacing"),
            if truthy(en) {
              v(
                "Plan: explain " +
                string(@web.opt(@web.opt(teaching, "pacing"), "speech_seconds")) +
                "s · demonstrate " +
                string(@web.opt(@web.opt(teaching, "pacing"), "demo_seconds")) +
                "s · observe/question " +
                string(
                  @host.combine(
                    @web.opt(@web.opt(teaching, "pacing"), "processing_seconds"),
                    @web.opt(@web.opt(teaching, "pacing"), "question_seconds"),
                  ),
                ) +
                "s · transition/margin " +
                string(
                  @host.combine(
                    @web.opt(@web.opt(teaching, "pacing"), "transition_seconds"),
                    @web.opt(@web.opt(teaching, "pacing"), "margin_seconds"),
                  ),
                ) +
                "s",
              )
            } else {
              v(
                "安排：讲述 " +
                string(@web.opt(@web.opt(teaching, "pacing"), "speech_seconds")) +
                " 秒 · 演示 " +
                string(@web.opt(@web.opt(teaching, "pacing"), "demo_seconds")) +
                " 秒 · 观察/追问 " +
                string(
                  @host.combine(
                    @web.opt(@web.opt(teaching, "pacing"), "processing_seconds"),
                    @web.opt(@web.opt(teaching, "pacing"), "question_seconds"),
                  ),
                ) +
                " 秒 · 转场/余量 " +
                string(
                  @host.combine(
                    @web.opt(@web.opt(teaching, "pacing"), "transition_seconds"),
                    @web.opt(@web.opt(teaching, "pacing"), "margin_seconds"),
                  ),
                ) +
                " 秒",
              )
            },
          ]),
        ])
        |> ignore
      }
      @web.call(reference, "append", [
        @host.invoke(el, [
          v("p"),
          v("speaker-action"),
          @host.invoke(pick, [@web.opt(teaching, "demonstration"), locale]),
        ]),
        @host.invoke(el, [
          v("p"),
          v("speaker-pause"),
          @host.invoke(pick, [@web.opt(teaching, "pause"), locale]),
        ]),
      ])
      |> ignore
    }
    let paragraphs : V = @host.fallback(
      @host.lookup(
        @web.opt(frame, "notes"),
        if truthy(en) {
          v("en")
        } else {
          v("zh")
        },
      ),
      () => @host.sequence([]),
    )
    @web.call(paragraphs, "forEach", [
      v((paragraph : V, i : V) => {
        let p : V = @host.invoke(el, [
          v("p"),
          if truthy(v(same(i, v(0)))) {
            v("note-current")
          } else {
            v("")
          },
          paragraph,
        ])
        if truthy(
            v(
              number(i) <
              number(
                @host.fallback(
                  @web.opt(
                    @web.opt(@web.opt(frame, "visual"), "steps"),
                    "length",
                  ),
                  () => v(0),
                ),
              ),
            ),
          ) {
          @host.put(@web.opt(p, "dataset"), "noteStep", @host.combine(i, v(1)))
          |> ignore
        } else {
          @web.call(@web.opt(p, "classList"), "add", [v("note-transition")])
          |> ignore
        }
        @web.call(reference, "append", [p]) |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    if truthy(@web.opt(frame, "background_notes")) {
      let more : V = @host.invoke(el, [v("details"), v("note-background")])
      let summary : V = @host.invoke(el, [
        v("summary"),
        v(""),
        if truthy(en) {
          v("Further explanation")
        } else {
          v("补充说明")
        },
      ])
      @web.call(more, "append", [summary]) |> ignore
      for
        p in @host.entries(
          @host.lookup(
            @web.opt(frame, "background_notes"),
            if truthy(en) {
              v("en")
            } else {
              v("zh")
            },
          ),
        ) {
        @web.call(more, "append", [@host.invoke(el, [v("p"), v(""), p])])
        |> ignore
      }
      @web.call(reference, "append", [more]) |> ignore
    }
    if truthy(@web.opt(frame, "primary_notes")) {
      let section : V = @host.invoke(el, [v("section"), v("note-primary")])
      @web.call(section, "append", [
        @host.invoke(el, [
          v("h2"),
          v(""),
          if truthy(en) {
            v("Teaching detail")
          } else {
            v("讲解细节")
          },
        ]),
      ])
      |> ignore
      for
        p in @host.entries(
          @host.lookup(
            @web.opt(frame, "primary_notes"),
            if truthy(en) {
              v("en")
            } else {
              v("zh")
            },
          ),
        ) {
        @web.call(section, "append", [@host.invoke(el, [v("p"), v(""), p])])
        |> ignore
      }
      @web.call(reference, "append", [section]) |> ignore
    }
    if truthy(@web.opt(frame, "teaching")) {
      let more : V = @host.invoke(el, [v("details"), v("note-questions")])
      let summary : V = @host.invoke(el, [
        v("summary"),
        v(""),
        if truthy(en) {
          v("Student questions: why, how, connection")
        } else {
          v("学生追问：为什么、怎么算、怎样衔接")
        },
      ])
      @web.call(more, "append", [summary]) |> ignore
      for
        item in @host.entries(
          @web.opt(@web.opt(frame, "teaching"), "questions"),
        ) {
        @web.call(more, "append", [
          @host.invoke(el, [
            v("h3"),
            v(""),
            @host.invoke(pick, [@web.opt(item, "question"), locale]),
          ]),
          @host.invoke(el, [
            v("p"),
            v(""),
            @host.invoke(pick, [@web.opt(item, "answer"), locale]),
          ]),
        ])
        |> ignore
      }
      @web.call(reference, "append", [more]) |> ignore
      if truthy(
          v(
            number(
              @web.opt(
                @web.opt(@web.opt(frame, "teaching"), "recovery"),
                "seconds",
              ),
            ) >
            number(v(0)),
          ),
        ) {
        let cut : V = @host.invoke(el, [v("details"), v("note-recovery")])
        @web.call(cut, "append", [
          @host.invoke(el, [
            v("summary"),
            v(""),
            if truthy(en) {
              v(
                "If behind: save " +
                string(
                  @web.opt(
                    @web.opt(@web.opt(frame, "teaching"), "recovery"),
                    "seconds",
                  ),
                ) +
                "s",
              )
            } else {
              v(
                "若落后：可缩短 " +
                string(
                  @web.opt(
                    @web.opt(@web.opt(frame, "teaching"), "recovery"),
                    "seconds",
                  ),
                ) +
                " 秒",
              )
            },
          ]),
          @host.invoke(el, [
            v("p"),
            v(""),
            @host.invoke(pick, [
              @web.opt(
                @web.opt(@web.opt(frame, "teaching"), "recovery"),
                "instruction",
              ),
              locale,
            ]),
          ]),
        ])
        |> ignore
        @web.call(reference, "append", [cut]) |> ignore
      }
    }
    @web.call(preparation, "append", [reference]) |> ignore
    @web.call(notes, "append", [preparation]) |> ignore
    @host.optional_method(current_figure, "addEventListener", [
      v("lecturestep"),
      v((event : V) => {
        @web.call(
          @web.call(notes, "querySelectorAll", [v("[data-note-step]")]),
          "forEach",
          [
            v((p : V) => {
              @web.call(@web.opt(p, "classList"), "toggle", [
                v("note-current"),
                v(
                  same(
                    @host.invoke(@web.global("Number"), [
                      @web.opt(@web.opt(p, "dataset"), "noteStep"),
                    ]),
                    @web.opt(@web.opt(event, "detail"), "step"),
                  ),
                ),
              ])
            }),
          ],
        )
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    @web.call(root, "append", [notes]) |> ignore
    @host.put(@web.opt(root, "dataset"), "slideId", @web.opt(frame, "id"))
    |> ignore
    @web.call(root, "setAttribute", [
      v("aria-label"),
      if truthy(en) {
        v("AI class")
      } else {
        v("AI 课堂")
      },
    ])
    |> ignore
    if truthy(update_url) {
      let url : V = @web.create("URL", [
        @web.opt(@web.global("location"), "href"),
      ])
      @web.call(@web.opt(url, "searchParams"), "set", [v("view"), v("lecture")])
      |> ignore
      @web.call(@web.opt(url, "searchParams"), "set", [
        v("page"),
        @web.opt(frame, "page_id"),
      ])
      |> ignore
      @web.call(@web.opt(url, "searchParams"), "set", [
        v("slide"),
        @web.opt(frame, "id"),
      ])
      |> ignore
      @web.call(@web.global("history"), "pushState", [obj([]), v(""), url])
      |> ignore
    }
    @web.call(heading, "focus", [obj([("preventScroll", v(true))])]) |> ignore
    @web.undef()
  }
  fn open(page_id : V, slide_id : V, arg_2 : V) -> V {
    v(
      @web.promise(() => {
        let update_url : V = @host.default_value(arg_2, () => v(true))
        let source_url : V = @web.opt(@web.global("location"), "href")
        if truthy(v(!truthy(data))) {
          let response : V = @web.wait(() => {
            @host.invoke(@web.global("fetch"), [
              @host.invoke(asset_url, [v("./ai-lecture.json")]),
              obj([
                (
                  "cache",
                  if truthy(release_assets) {
                    v("default")
                  } else {
                    v("no-store")
                  },
                ),
              ]),
            ])
          })
          if truthy(v(!truthy(@web.opt(response, "ok")))) {
            fail(string(v("Unable to load class")))
          }
          let candidate : V = @web.wait(() => @web.call(response, "json", []))
          if truthy(
              v(
                !same(
                  @web.opt(candidate, "contract_version"),
                  v("lunanexa.ai-lecture.v1"),
                ),
              ),
            ) {
            fail(string(v("Unsupported class data")))
          }
          let candidate_frames : V = flatten(candidate)
          if truthy(
              v(
                !truthy(
                  @web.call(candidate_frames, "some", [
                    v((frame : V) => @web.opt(frame, "visual")),
                  ]),
                ),
              ),
            ) {
            fail(string(v("No class slides")))
          }
          ({
            data = candidate
            data
          })
          |> ignore
          ({
            frames = candidate_frames
            frames
          })
          |> ignore
        }
        if truthy(
            v(!same(@web.opt(@web.global("location"), "href"), source_url)),
          ) {
          return @web.undef()
        }
        if truthy(v(!truthy(root))) {
          @web.call(
            @web.call(@web.global("document"), "querySelectorAll", [
              v(".teaching-figure"),
            ]),
            "forEach",
            [v((figure : V) => @host.optional_method(v(figure), "stop", []))],
          )
          |> ignore
          ({
            focus_before = @web.opt(@web.global("document"), "activeElement")
            focus_before
          })
          |> ignore
          ({
            root = @host.invoke(el, [v("section"), v("lecture-shell")])
            root
          })
          |> ignore
          @web.call(root, "setAttribute", [v("role"), v("region")]) |> ignore
          @web.call(root, "setAttribute", [
            v("aria-label"),
            if truthy(v(same(@host.invoke(language, []), v("en")))) {
              v("AI class")
            } else {
              v("AI 课堂")
            },
          ])
          |> ignore
          @web.call(@web.opt(@web.global("document"), "body"), "append", [root])
          |> ignore
          @web.call(
            @web.opt(@web.opt(@web.global("document"), "body"), "classList"),
            "add",
            [v("lecture-open")],
          )
          |> ignore
        }
        let found : V = if truthy(slide_id) {
          @web.call(frames, "findIndex", [
            v((f : V) => v(same(@web.opt(f, "id"), slide_id))),
          ])
        } else {
          @web.call(frames, "findIndex", [
            v((f : V) => v(same(@web.opt(f, "page_id"), page_id))),
          ])
        }
        try
          @web.checked(() => {
            show(
              if truthy(v(number(found) < number(v(0)))) {
                v(0)
              } else {
                found
              },
              update_url,
            )
          })
          |> ignore
        catch {
          failure => {
            let error : V = @web.create("Error", [v(failure.to_string())])
            ({
              data = @web.undef()
              data
            })
            |> ignore
            ({
              frames = @host.sequence([])
              frames
            })
            |> ignore
            fail(string(error))
          }
        }
        @web.undef()
      }),
    )
  }
  @web.call(@web.global("window"), "addEventListener", [
    v("keydown"),
    v((event : V) => {
      if truthy(
          @host.fallback(
            @host.fallback(
              @host.fallback(
                @host.fallback(v(!truthy(root)), () => {
                  @web.opt(event, "ctrlKey")
                }),
                () => @web.opt(event, "metaKey"),
              ),
              () => @web.opt(event, "altKey"),
            ),
            () => {
              @web.call(
                @host.sequence([v("INPUT"), v("TEXTAREA"), v("SELECT")]),
                "includes",
                [@web.opt(@web.opt(event, "target"), "tagName")],
              )
            },
          ),
        ) {
        return @web.undef()
      }
      if truthy(@web.call(root, "querySelector", [v("dialog[open]")])) {
        return @web.undef()
      }
      if truthy(v(same(@web.opt(event, "key"), v("Escape")))) {
        close(@web.undef()) |> ignore
      } else if truthy(
          @web.call(
            @host.sequence([v("ArrowRight"), v("PageDown")]),
            "includes",
            [@web.opt(event, "key")],
          ),
        ) {
        show(@host.combine(index, v(1)), @web.undef()) |> ignore
      } else if truthy(
          @web.call(@host.sequence([v("ArrowLeft"), v("PageUp")]), "includes", [
            @web.opt(event, "key"),
          ]),
        ) {
        show(v(number(index) - number(v(1))), @web.undef()) |> ignore
      } else if truthy(
          @host.then_value(v(same(@web.opt(event, "code"), v("Space"))), () => {
            v(
              !same(@web.opt(@web.opt(event, "target"), "tagName"), v("BUTTON")),
            )
          }),
        ) {
        @host.optional_method(current_figure, "advance", []) |> ignore
      } else {
        return @web.undef()
      }
      @web.call(event, "preventDefault", []) |> ignore
      @web.call(event, "stopImmediatePropagation", []) |> ignore
      @web.undef()
    }),
    v(true),
  ])
  |> ignore
  @web.call(@web.global("document"), "addEventListener", [
    v("visibilitychange"),
    v(() => {
      if truthy(@web.opt(@web.global("document"), "hidden")) {
        stop() |> ignore
      }
      @web.undef()
    }),
  ])
  |> ignore
  return @host.accessor(
    obj([("open", v(open)), ("close", v(close))]),
    "active",
    v(() => { return @host.invoke(@web.global("Boolean"), [root]) }),
  )
}

///|
#export_name("install")
pub fn install() -> V {
  let document = @web.global("document")
  if @web.exists(document) {
    @web.on(document, "visibilitychange", _ => {
      if @web.flag(document, "hidden") {
        for figure_node in @web.list(".teaching-figure") {
          @host.optional_method(figure_node, "stop", []) |> ignore
        }
      }
    })
  }
  obj([
    ("pick", pick),
    ("flatten", v(flatten)),
    ("pointAlong", v(point_along)),
    ("figure", v(figure)),
    ("courseIndex", v(course_index)),
    ("indexItems", v(index_items)),
    ("createController", v(create_controller)),
  ])
}
