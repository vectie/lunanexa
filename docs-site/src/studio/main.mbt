///|
using @values {type V, v, truthy, number, string, obj}

///|
using @host {same}

///|
let palette : V = obj([
  ("ink", v("#172945")),
  ("muted", v("#64748b")),
  ("line", v("#cbd5e1")),
  ("paper", v("#fff")),
  ("model", v("#7965c7")),
  ("data", v("#dda846")),
  ("compute", v("#338ea7")),
  ("output", v("#26947e")),
  ("red", v("#c86b67")),
  ("dark", v("#18263f")),
])

///|
let probabilities : V = v((arg_0 : V) => {
  let temperature : V = @host.default_value(arg_0, () => v(1))
  let values : V = @web.call(@host.sequence([v(0.6), v(0.3), v(0.1)]), "map", [
    v((p : V) => {
      @web.call(@web.global("Math"), "pow", [
        p,
        v(number(v(1)) / number(temperature)),
      ])
    }),
  ])
  let sum : V = @web.call(values, "reduce", [
    v((a : V, b : V) => @host.combine(a, b)),
    v(0),
  ])
  return @web.call(values, "map", [v((p : V) => v(number(p) / number(sum)))])
})

///|
let choose : V = v((values : V, random : V) => {
  let mut total : V = v(0)
  for i = v(0)
      truthy(v(number(i) < number(@web.opt(values, "length"))))
      i = v(number(i) + 1.0) {
    ({
      total = @host.combine(total, @host.lookup(values, i))
      total
    })
    |> ignore
    if truthy(v(number(random) < number(total))) {
      return i
    }
  }
  return v(number(@web.opt(values, "length")) - number(v(1)))
})

///|
let training_step : V = v((weight : V, arg_1 : V) => {
  let rate : V = @host.default_value(arg_1, () => v(0.05))
  let xs : V = @host.sequence([v(1), v(2), v(3)])
  let loss : V = v(
    number(
      @web.call(xs, "reduce", [
        v((sum : V, x : V) => {
          @host.combine(
            sum,
            @web.call(@web.global("Math"), "pow", [
              v(
                number(v(number(weight) * number(x))) -
                number(v(number(v(2)) * number(x))),
              ),
              v(2),
            ]),
          )
        }),
        v(0),
      ]),
    ) /
    number(v(3)),
  )
  let gradient : V = v(
    number(
      @web.call(xs, "reduce", [
        v((sum : V, x : V) => {
          @host.combine(
            sum,
            v(
              number(
                v(
                  number(v(2)) *
                  number(
                    v(
                      number(v(number(weight) * number(x))) -
                      number(v(number(v(2)) * number(x))),
                    ),
                  ),
                ),
              ) *
              number(x),
            ),
          )
        }),
        v(0),
      ]),
    ) /
    number(v(3)),
  )
  return obj([
    ("weight", weight),
    ("loss", loss),
    ("next", v(number(weight) - number(v(number(rate) * number(gradient))))),
  ])
})

///|
let sort_example : V = v(() => {
  obj([
    ("input", @host.sequence([v(20), v(100), v(3)])),
    ("ordinary", @web.call(@host.sequence([v(20), v(100), v(3)]), "sort", [])),
    (
      "numeric",
      @web.call(@host.sequence([v(20), v(100), v(3)]), "sort", [
        v((a : V, b : V) => v(number(a) - number(b))),
      ]),
    ),
  ])
})

///|
fn scheduling(mode : V) -> V {
  let waiting : V = @web.call(@host.sequence([v(2), v(4), v(1), v(3)]), "map", [
    v((length : V, i : V) => {
      obj([
        ("id", @host.lookup(v("ABCD"), i)),
        ("length", length),
        ("count", v(0)),
      ])
    }),
  ])
  let slots : V = @host.sequence([@values.absent, @values.absent])
  let rounds : V = @host.sequence([])
  while truthy(
          @host.fallback(@web.opt(waiting, "length"), () => {
            @web.call(slots, "some", [@web.global("Boolean")])
          }),
        ) {
    if truthy(
        @host.fallback(v(same(mode, v("continuous"))), () => {
          @web.call(slots, "every", [
            v((s : V) => {
              @host.fallback(v(!truthy(s)), () => {
                v(same(@web.opt(s, "count"), @web.opt(s, "length")))
              })
            }),
          ])
        }),
      ) {
      for i = v(0); truthy(v(number(i) < number(v(2)))); i = v(number(i) + 1.0) {
        if truthy(
            @host.fallback(v(!truthy(@host.lookup(slots, i))), () => {
              v(
                same(
                  @web.opt(@host.lookup(slots, i), "count"),
                  @web.opt(@host.lookup(slots, i), "length"),
                ),
              )
            }),
          ) {
          @host.put(
            slots,
            string(i),
            @host.fallback(@web.call(waiting, "shift", []), () => @values.absent),
          )
          |> ignore
        }
      }
    }
    let cells : V = @web.call(slots, "map", [
      v((s : V) => {
        if truthy(
            @host.then_value(s, () => {
              v(number(@web.opt(s, "count")) < number(@web.opt(s, "length")))
            }),
          ) {
          obj([
            ("id", @web.opt(s, "id")),
            (
              "token",
              @host.put(s, "count", @host.combine(@web.opt(s, "count"), v(1))),
            ),
            ("length", @web.opt(s, "length")),
          ])
        } else {
          @values.absent
        }
      }),
    ])
    if truthy(v(!truthy(@web.call(cells, "some", [@web.global("Boolean")])))) {
      break
    }
    @web.call(rounds, "push", [cells]) |> ignore
    if truthy(v(same(mode, v("continuous")))) {
      for i = v(0); truthy(v(number(i) < number(v(2)))); i = v(number(i) + 1.0) {
        if truthy(
            v(
              same(
                @web.opt(@host.lookup(slots, i), "count"),
                @web.opt(@host.lookup(slots, i), "length"),
              ),
            ),
          ) {
          @host.put(slots, string(i), @values.absent) |> ignore
        }
      }
    }
  }
  return rounds
}

///|
let weekend_choice : V = v((rain : V) => {
  if truthy(rain) {
    obj([
      ("place", v("museum")),
      ("tool", v("museum_hours")),
      ("result", v("09:00–17:00")),
    ])
  } else {
    obj([("place", v("park")), ("tool", v("park_route")), ("result", v("2 km"))])
  }
})

///|
let weighted_mix : V = v((weights : V, values : V) => {
  @web.call(@host.lookup(values, v(0)), "map", [
    v((__value : V, j : V) => {
      @web.call(values, "reduce", [
        v((sum : V, v_value : V, i : V) => {
          @host.combine(
            sum,
            v(
              number(@host.lookup(weights, i)) *
              number(@host.lookup(v_value, j)),
            ),
          )
        }),
        v(0),
      ])
    }),
  ])
})

///|
fn render(root : V, visual : V, locale : V, h : V) -> V {
  let group_2278 : V = h
  let svg : V = @web.opt(group_2278, "svg")
  let svg_text : V = @web.opt(group_2278, "svgText")
  let stage : V = @web.opt(group_2278, "stage")
  let arrow : V = @web.opt(group_2278, "arrow")
  let en : V = v(same(locale, v("en")))
  let c : V = palette
  let scene : V = @web.opt(visual, "scene")
  let say : V = v((zh : V, english : V) => if truthy(en) { english } else { zh })
  let diagram_labels : V = obj([
    ("INPUT → OUTPUT", v("输入 → 输出")),
    ("MODEL INPUT", v("送给模型的输入")),
    ("CONTEXT / HARNESS", v("上下文 / 外围程序")),
    ("RESULT", v("返回结果")),
    ("TOOL CALL", v("工具调用请求")),
    ("TOOL RESULT", v("工具返回结果")),
    ("NEXT TOOL", v("下一项工具")),
    ("TOOL", v("工具")),
    ("HARNESS", v("外围程序（Harness）")),
    ("PRETRAIN", v("预训练")),
    ("POST-TRAIN", v("后训练")),
    ("INFERENCE", v("推理")),
    ("MODEL v1", v("模型版本 1")),
    ("MODEL v2", v("模型版本 2")),
    ("MODEL", v("模型")),
    ("ENGINES / TOOLS", v("引擎 / 开发工具")),
    ("DOMAIN WORK", v("具体工作")),
    ("APPLICATION", v("应用")),
    ("WEIGHTS + GPU", v("参数 + GPU")),
    ("Engine + weights", v("引擎 + 参数")),
    ("Model API", v("模型 API")),
  ])
  let rect : V = v((
    p : V,
    x : V,
    y : V,
    w : V,
    ht : V,
    arg_5 : V,
    arg_6 : V,
    arg_7 : V,
    arg_8 : V,
  ) => {
    let fill : V = @host.default_value(arg_5, () => v("#fff"))
    let stroke : V = @host.default_value(arg_6, () => v("none"))
    let radius : V = @host.default_value(arg_7, () => v(7))
    let extra : V = @host.default_value(arg_8, () => obj([]))
    let r : V = @host.invoke(svg, [
      v("rect"),
      @host.merge([
        obj([
          ("x", x),
          ("y", y),
          ("width", w),
          ("height", ht),
          ("rx", radius),
          ("fill", fill),
          ("stroke", stroke),
        ]),
        extra,
        obj([]),
      ]),
    ])
    @web.call(p, "append", [r]) |> ignore
    return r
  })
  let path : V = v((p : V, d : V, arg_2 : V, arg_3 : V, arg_4 : V, arg_5 : V) => {
    let stroke : V = @host.default_value(arg_2, () => @web.opt(c, "line"))
    let width : V = @host.default_value(arg_3, () => v(2))
    let fill : V = @host.default_value(arg_4, () => v("none"))
    let extra : V = @host.default_value(arg_5, () => obj([]))
    let n : V = @host.invoke(svg, [
      v("path"),
      @host.merge([
        obj([
          ("d", d),
          ("stroke", stroke),
          ("stroke-width", width),
          ("fill", fill),
        ]),
        extra,
        obj([]),
      ]),
    ])
    @web.call(p, "append", [n]) |> ignore
    return n
  })
  let text : V = v((
    p : V,
    x : V,
    y : V,
    content : V,
    arg_4 : V,
    arg_5 : V,
    arg_6 : V,
    arg_7 : V,
  ) => {
    let size : V = @host.default_value(arg_4, () => v(23))
    let fill : V = @host.default_value(arg_5, () => @web.opt(c, "ink"))
    let anchor : V = @host.default_value(arg_6, () => v("start"))
    let weight : V = @host.default_value(arg_7, () => v(400))
    let t : V = @host.invoke(svg_text, [
      p,
      x,
      y,
      if truthy(en) {
        content
      } else {
        @host.fallback(@host.lookup(diagram_labels, content), () => content)
      },
      size,
      anchor,
    ])
    @web.call(t, "setAttribute", [v("fill"), fill]) |> ignore
    @web.call(t, "setAttribute", [v("font-weight"), weight]) |> ignore
    return t
  })
  let circle : V = v((p : V, x : V, y : V, r : V, fill : V, arg_5 : V) => {
    let stroke : V = @host.default_value(arg_5, () => v("none"))
    let n : V = @host.invoke(svg, [
      v("circle"),
      obj([("cx", x), ("cy", y), ("r", r), ("fill", fill), ("stroke", stroke)]),
    ])
    @web.call(p, "append", [n]) |> ignore
    return n
  })
  let head : V = v((p : V, x : V, y : V, num_value : V, content : V, arg_5 : V) => {
    let color : V = @host.default_value(arg_5, () => @web.opt(c, "model"))
    @host.invoke(text, [
      p,
      x,
      y,
      @web.call(@host.invoke(@web.global("String"), [num_value]), "padStart", [
        v(2),
        v("0"),
      ]),
      v(16),
      color,
      v("start"),
      v(700),
    ])
    |> ignore
    @host.invoke(text, [
      p,
      @host.combine(x, v(35)),
      y,
      content,
      v(24),
      @web.opt(c, "ink"),
      v("start"),
      v(650),
    ])
    |> ignore
    @web.undef()
  })
  fn chip(p : V, x : V, y : V, arg_3 : V, arg_4 : V) -> V {
    let w : V = @host.default_value(arg_3, () => v(210))
    let ht : V = @host.default_value(arg_4, () => v(160))
    @host.invoke(rect, [p, x, y, w, ht, v("#234961"), v("#4f7b8e"), v(9)])
    |> ignore
    for i = v(0); truthy(v(number(i) < number(v(12)))); i = v(number(i) + 1.0) {
      @host.invoke(rect, [
        p,
        @host.combine(
          @host.combine(x, v(15)),
          v(
            number(v(number(i) * number(v(number(w) - number(v(30)))))) /
            number(v(12)),
          ),
        ),
        v(number(y) - number(v(8))),
        v(5),
        v(10),
        v("#88a4b4"),
        v("none"),
        v(1),
      ])
      |> ignore
      @host.invoke(rect, [
        p,
        @host.combine(
          @host.combine(x, v(15)),
          v(
            number(v(number(i) * number(v(number(w) - number(v(30)))))) /
            number(v(12)),
          ),
        ),
        v(number(@host.combine(y, ht)) - number(v(2))),
        v(5),
        v(10),
        v("#88a4b4"),
        v("none"),
        v(1),
      ])
      |> ignore
    }
    let die : V = @web.call(@web.global("Math"), "min", [
      v(number(w) * number(v(0.43))),
      v(number(ht) * number(v(0.6))),
    ])
    let dx : V = @host.combine(
      x,
      v(number(v(number(w) - number(die))) / number(v(2))),
    )
    let dy : V = @host.combine(
      y,
      v(number(v(number(ht) - number(die))) / number(v(2))),
    )
    @host.invoke(rect, [
      p,
      v(number(dx) - number(v(6))),
      v(number(dy) - number(v(6))),
      @host.combine(die, v(12)),
      @host.combine(die, v(12)),
      v("#101f35"),
      v("#8cd0d4"),
      v(4),
    ])
    |> ignore
    for r = v(0); truthy(v(number(r) < number(v(6)))); r = v(number(r) + 1.0) {
      for k = v(0); truthy(v(number(k) < number(v(6)))); k = v(number(k) + 1.0) {
        @host.invoke(rect, [
          p,
          @host.combine(
            @host.combine(
              dx,
              v(number(v(number(k) * number(die))) / number(v(6))),
            ),
            v(1),
          ),
          @host.combine(
            @host.combine(
              dy,
              v(number(v(number(r) * number(die))) / number(v(6))),
            ),
            v(1),
          ),
          v(number(v(number(die) / number(v(6)))) - number(v(3))),
          v(number(v(number(die) / number(v(6)))) - number(v(3))),
          if truthy(v(number(@host.combine(k, r)) % number(v(3)))) {
            v("#559aa9")
          } else {
            v("#a4ded1")
          },
          v("none"),
          v(1),
        ])
        |> ignore
      }
    }
    for i = v(0); truthy(v(number(i) < number(v(4)))); i = v(number(i) + 1.0) {
      let mx : V = if truthy(v(number(i) < number(v(2)))) {
        @host.combine(x, v(12))
      } else {
        v(number(@host.combine(x, w)) - number(v(39)))
      }
      let my : V = @host.combine(
        @host.combine(y, v(22)),
        v(
          number(v(number(i) % number(v(2)))) *
          number(v(number(ht) - number(v(70)))),
        ),
      )
      @host.invoke(rect, [
        p,
        mx,
        my,
        v(27),
        v(43),
        v("#7290a3"),
        v("#a4bbc6"),
        v(3),
      ])
      |> ignore
    }
    @web.undef()
  }
  fn model(p : V, x : V, y : V, arg_3 : V, arg_4 : V, arg_5 : V) -> V {
    let w : V = @host.default_value(arg_3, () => v(205))
    let ht : V = @host.default_value(arg_4, () => v(135))
    let name : V = @host.default_value(arg_5, () => {
      @host.invoke(say, [v("语言模型"), v("LLM")])
    })
    for i = v(5); truthy(v(number(i) >= number(v(0)))); i = v(number(i) - 1.0) {
      let off : V = v(number(i) * number(v(9)))
      @host.invoke(path, [
        p,
        v(
          "M" +
          string(@host.combine(x, off)) +
          " " +
          string(v(number(y) - number(off))) +
          " h" +
          string(w) +
          " l18 15 v" +
          string(ht) +
          " h-" +
          string(w) +
          " l-18 -15 Z",
        ),
        if truthy(i) {
          v("#a497d0")
        } else {
          v("#7260b0")
        },
        v(1),
        if truthy(i) {
          v("#e9e5f5")
        } else {
          v("#d9d1ef")
        },
      ])
      |> ignore
    }
    @host.invoke(rect, [
      p,
      @host.combine(x, v(15)),
      @host.combine(y, v(15)),
      v(number(w) - number(v(12))),
      v(number(ht) - number(v(14))),
      v("#493d77"),
      v("none"),
      v(3),
    ])
    |> ignore
    for i = v(0); truthy(v(number(i) < number(v(7)))); i = v(number(i) + 1.0) {
      for j = v(0); truthy(v(number(j) < number(v(3)))); j = v(number(j) + 1.0) {
        @host.invoke(rect, [
          p,
          @host.combine(
            @host.combine(x, v(28)),
            v(
              number(v(number(i) * number(v(number(w) - number(v(40)))))) /
              number(v(7)),
            ),
          ),
          @host.combine(@host.combine(y, v(31)), v(number(j) * number(v(21)))),
          v(12),
          v(12),
          if truthy(v(number(@host.combine(i, j)) % number(v(3)))) {
            v("#8477b6")
          } else {
            v("#b8acd9")
          },
          v("none"),
          v(1),
        ])
        |> ignore
      }
    }
    @host.invoke(text, [
      p,
      @host.combine(@host.combine(x, v(number(w) / number(v(2)))), v(10)),
      v(number(@host.combine(y, ht)) - number(v(10))),
      name,
      v(21),
      v("#fff"),
      v("middle"),
      v(650),
    ])
    |> ignore
    @web.undef()
  }
  fn rack(p : V, x : V, y : V, arg_3 : V, arg_4 : V, arg_5 : V) -> V {
    let w : V = @host.default_value(arg_3, () => v(150))
    let ht : V = @host.default_value(arg_4, () => v(235))
    let label : V = @host.default_value(arg_5, () => v("GPU NODE"))
    @host.invoke(path, [
      p,
      v(
        "M" +
        string(x) +
        " " +
        string(y) +
        " l15 -12 h" +
        string(w) +
        " v" +
        string(ht) +
        " l-15 12 Z",
      ),
      v("#4b5e76"),
      v(1),
      v("#26374d"),
    ])
    |> ignore
    @host.invoke(rect, [p, x, y, w, ht, v("#17253b"), v("#6e829a"), v(5)])
    |> ignore
    for i = v(0)
        truthy(
         v(
           number(i) <
           number(
             @web.call(@web.global("Math"), "min", [
               v(6),
               @web.call(@web.global("Math"), "max", [
                 v(2),
                 @web.call(@web.global("Math"), "floor", [
                   v(number(v(number(ht) - number(v(15)))) / number(v(34))),
                 ]),
               ]),
             ]),
           ),
         ),
       )
        i = v(number(i) + 1.0) {
      @host.invoke(rect, [
        p,
        @host.combine(x, v(10)),
        @host.combine(@host.combine(y, v(14)), v(number(i) * number(v(34)))),
        v(number(w) - number(v(20))),
        v(27),
        v("#3c5069"),
        v("#708399"),
        v(3),
      ])
      |> ignore
      for k = v(0); truthy(v(number(k) < number(v(4)))); k = v(number(k) + 1.0) {
        @host.invoke(rect, [
          p,
          @host.combine(@host.combine(x, v(19)), v(number(k) * number(v(19)))),
          @host.combine(@host.combine(y, v(22)), v(number(i) * number(v(34)))),
          v(12),
          v(11),
          if truthy(v(number(k) % number(v(2)))) {
            v("#728999")
          } else {
            v("#746799")
          },
          v("none"),
          v(1),
        ])
        |> ignore
      }
      @host.invoke(circle, [
        p,
        v(number(@host.combine(x, w)) - number(v(22))),
        @host.combine(@host.combine(y, v(27)), v(number(i) * number(v(34)))),
        v(3),
        v("#8dd1b4"),
      ])
      |> ignore
    }
    @host.invoke(text, [
      p,
      @host.combine(x, v(number(w) / number(v(2)))),
      @host.combine(@host.combine(y, ht), v(27)),
      label,
      v(16),
      @web.opt(c, "muted"),
      v("middle"),
      v(600),
    ])
    |> ignore
    @web.undef()
  }
  fn browser(p : V, x : V, y : V, w : V, ht : V, title : V, arg_6 : V) -> V {
    let dark : V = @host.default_value(arg_6, () => v(false))
    @host.invoke(rect, [
      p,
      x,
      y,
      w,
      ht,
      if truthy(dark) {
        @web.opt(c, "dark")
      } else {
        v("#fff")
      },
      v("#c5d1dd"),
      v(9),
    ])
    |> ignore
    @host.invoke(rect, [
      p,
      x,
      y,
      w,
      v(34),
      if truthy(dark) {
        v("#2a3b56")
      } else {
        v("#edf1f6")
      },
      v("none"),
      v(9),
    ])
    |> ignore
    @host.invoke(rect, [
      p,
      x,
      @host.combine(y, v(23)),
      w,
      v(11),
      if truthy(dark) {
        v("#2a3b56")
      } else {
        v("#edf1f6")
      },
      v("none"),
      v(0),
    ])
    |> ignore
    @web.call(
      @host.sequence([v("#d78680"), v("#dfbd74"), v("#83b7a0")]),
      "forEach",
      [
        v((col : V, i : V) => {
          @host.invoke(circle, [
            p,
            @host.combine(@host.combine(x, v(16)), v(number(i) * number(v(14)))),
            @host.combine(y, v(16)),
            v(4),
            col,
          ])
        }),
      ],
    )
    |> ignore
    @host.invoke(text, [
      p,
      @host.combine(x, v(66)),
      @host.combine(y, v(23)),
      title,
      v(15),
      if truthy(dark) {
        v("#d6e2f1")
      } else {
        @web.opt(c, "muted")
      },
    ])
    |> ignore
    @web.undef()
  }
  fn doc(
    p : V,
    x : V,
    y : V,
    w : V,
    ht : V,
    title : V,
    arg_6 : V,
    arg_7 : V,
  ) -> V {
    let lines : V = @host.default_value(arg_6, () => @host.sequence([]))
    let highlight : V = @host.default_value(arg_7, () => v(-number(v(1))))
    @host.invoke(path, [
      p,
      v(
        "M" +
        string(x) +
        " " +
        string(y) +
        " h" +
        string(v(number(w) - number(v(22)))) +
        " l22 22 v" +
        string(v(number(ht) - number(v(22)))) +
        " h-" +
        string(w) +
        " Z",
      ),
      v("#c7d2df"),
      v(1.3),
      v("#fff"),
    ])
    |> ignore
    @host.invoke(path, [
      p,
      v(
        "M" +
        string(v(number(@host.combine(x, w)) - number(v(22)))) +
        " " +
        string(y) +
        " v22 h22",
      ),
      v("#c7d2df"),
      v(1.3),
      v("#edf2f8"),
    ])
    |> ignore
    @host.invoke(text, [
      p,
      @host.combine(x, v(18)),
      @host.combine(y, v(36)),
      title,
      v(19),
      @web.opt(c, "ink"),
      v("start"),
      v(650),
    ])
    |> ignore
    @web.call(lines, "forEach", [
      v((line : V, i : V) => {
        if truthy(v(same(i, highlight))) {
          @host.invoke(rect, [
            p,
            @host.combine(x, v(10)),
            @host.combine(@host.combine(y, v(52)), v(number(i) * number(v(32)))),
            v(number(w) - number(v(20))),
            v(29),
            v("#fff1cc"),
            v("none"),
            v(3),
          ])
          |> ignore
        }
        @host.invoke(text, [
          p,
          @host.combine(x, v(18)),
          @host.combine(@host.combine(y, v(74)), v(number(i) * number(v(32)))),
          line,
          v(17),
          if truthy(v(same(i, highlight))) {
            v("#8a6115")
          } else {
            @web.opt(c, "muted")
          },
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    @web.undef()
  }
  fn waveform(p : V, x : V, y : V, width : V, height : V, arg_5 : V) -> V {
    let color : V = @host.default_value(arg_5, () => @web.opt(c, "compute"))
    for i = v(0); truthy(v(number(i) < number(v(66)))); i = v(number(i) + 1.0) {
      let amp : V = v(
        number(
          @host.combine(
            v(
              number(
                @web.call(@web.global("Math"), "pow", [
                  @web.call(@web.global("Math"), "sin", [
                    v(number(i) * number(v(1.7))),
                  ]),
                  v(2),
                ]),
              ) *
              number(v(0.65)),
            ),
            v(
              number(
                @web.call(@web.global("Math"), "pow", [
                  @web.call(@web.global("Math"), "cos", [
                    v(number(i) * number(v(0.31))),
                  ]),
                  v(2),
                ]),
              ) *
              number(v(0.35)),
            ),
          ),
        ) *
        number(height),
      )
      @host.invoke(rect, [
        p,
        @host.combine(
          x,
          v(number(v(number(i) * number(width))) / number(v(66))),
        ),
        v(number(y) - number(v(number(amp) / number(v(2))))),
        v(3),
        amp,
        color,
        v("none"),
        v(1),
      ])
      |> ignore
    }
    @web.undef()
  }
  fn cafe(p : V, x : V, y : V, w : V, ht : V) -> V {
    let view : V = @host.invoke(svg, [
      v("svg"),
      obj([
        ("x", x),
        ("y", y),
        ("width", w),
        ("height", ht),
        ("viewBox", v("0 0 240 210")),
      ]),
    ])
    @web.call(p, "append", [view]) |> ignore
    @host.invoke(rect, [view, v(0), v(0), v(240), v(210), v("#d7e8ed")])
    |> ignore
    @host.invoke(circle, [view, v(188), v(37), v(21), v("#efd099")]) |> ignore
    @host.invoke(path, [
      view,
      v("M0 175 L240 169 V210 H0 Z"),
      v("none"),
      v(0),
      v("#c7d8cb"),
    ])
    |> ignore
    @host.invoke(rect, [
      view,
      v(43),
      v(57),
      v(151),
      v(127),
      v("#e9d6b7"),
      v("none"),
      v(1),
    ])
    |> ignore
    @host.invoke(path, [
      view,
      v("M34 60 L118 24 L203 60 Z"),
      v("#8c7767"),
      v(1),
      v("#9a7160"),
    ])
    |> ignore
    @host.invoke(rect, [
      view,
      v(60),
      v(94),
      v(53),
      v(65),
      v("#537b80"),
      v("#b0997f"),
      v(3),
    ])
    |> ignore
    @host.invoke(rect, [
      view,
      v(131),
      v(94),
      v(45),
      v(90),
      v("#486e71"),
      v("#ae9479"),
      v(3),
    ])
    |> ignore
    @host.invoke(path, [
      view,
      v("M86 95 V158 M61 125 H112 M152 95 V182"),
      v("#d7d9bc"),
      v(2),
    ])
    |> ignore
    @host.invoke(rect, [
      view,
      v(40),
      v(74),
      v(157),
      v(24),
      v("#578778"),
      v("none"),
      v(1),
    ])
    |> ignore
    for i = v(0); truthy(v(number(i) < number(v(8)))); i = v(number(i) + 1.0) {
      @host.invoke(rect, [
        view,
        @host.combine(v(44), v(number(i) * number(v(19)))),
        v(74),
        v(9),
        v(24),
        v("#d2d9bf"),
        v("none"),
        v(0),
      ])
      |> ignore
    }
    @host.invoke(text, [
      view,
      v(116),
      v(69),
      v("CAFÉ"),
      v(12),
      v("#4c6054"),
      v("middle"),
      v(650),
    ])
    |> ignore
    @host.invoke(rect, [
      view,
      v(41),
      v(184),
      v(156),
      v(10),
      v("#bdb497"),
      v("none"),
      v(1),
    ])
    |> ignore
    @host.invoke(rect, [
      view,
      v(17),
      v(146),
      v(10),
      v(43),
      v("#8b7562"),
      v("none"),
      v(1),
    ])
    |> ignore
    @host.invoke(circle, [view, v(23), v(126), v(26), v("#82a98d")]) |> ignore
    @host.invoke(circle, [view, v(11), v(140), v(20), v("#779d80")]) |> ignore
    @host.invoke(circle, [view, v(37), v(141), v(20), v("#93b39a")]) |> ignore
    @host.invoke(rect, [
      view,
      v(206),
      v(164),
      v(13),
      v(23),
      v("#ad8267"),
      v("none"),
      v(2),
    ])
    |> ignore
    @host.invoke(path, [
      view,
      v(
        "M211 165 Q188 141 205 135 Q221 142 211 165 M212 165 Q227 140 232 146 Q235 161 212 165",
      ),
      v("none"),
      v(0),
      v("#709c83"),
    ])
    |> ignore
    return view
  }
  fn table(p : V, x : V, y : V, width : V, rows : V) -> V {
    @host.invoke(rect, [
      p,
      x,
      y,
      width,
      @host.combine(v(36), v(number(@web.opt(rows, "length")) * number(v(42)))),
      v("#fff"),
      @web.opt(c, "line"),
      v(5),
    ])
    |> ignore
    @host.invoke(rect, [p, x, y, width, v(36), v("#e9eef6"), v("none"), v(4)])
    |> ignore
    let widths : V = @host.sequence([v(0.45), v(0.27), v(0.28)])
    let heads : V = @host.invoke(say, [
      @host.sequence([v("事项"), v("负责人"), v("日期")]),
      @host.sequence([v("Task"), v("Owner"), v("Date")]),
    ])
    let mut dx : V = x
    @web.call(heads, "forEach", [
      v((label : V, i : V) => {
        @host.invoke(text, [
          p,
          @host.combine(dx, v(12)),
          @host.combine(y, v(25)),
          label,
          v(16),
          @web.opt(c, "muted"),
          v("start"),
          v(650),
        ])
        |> ignore
        ({
          dx = @host.combine(
            dx,
            v(number(width) * number(@host.lookup(widths, i))),
          )
          dx
        })
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    @web.call(rows, "forEach", [
      v((row : V, i : V) => {
        @host.invoke(path, [
          p,
          v(
            "M" +
            string(x) +
            " " +
            string(
              @host.combine(
                @host.combine(y, v(36)),
                v(number(i) * number(v(42))),
              ),
            ) +
            " h" +
            string(width),
          ),
          v("#e3e9f0"),
          v(1),
        ])
        |> ignore
        let mut dx : V = x
        @web.call(row, "forEach", [
          v((cell : V, j : V) => {
            @host.invoke(text, [
              p,
              @host.combine(dx, v(12)),
              @host.combine(
                @host.combine(y, v(65)),
                v(number(i) * number(v(42))),
              ),
              cell,
              v(18),
              if truthy(v(same(j, v(1)))) {
                @web.opt(c, "model")
              } else {
                @web.opt(c, "ink")
              },
            ])
            |> ignore
            ({
              dx = @host.combine(
                dx,
                v(number(width) * number(@host.lookup(widths, j))),
              )
              dx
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
    @web.undef()
  }
  let card_label : V = v((p : V, x : V, y : V, heading : V, detail : V) => {
    @host.invoke(text, [
      p,
      x,
      y,
      heading,
      v(24),
      @web.opt(c, "ink"),
      v("middle"),
      v(650),
    ])
    |> ignore
    if truthy(detail) {
      @host.invoke(text, [
        p,
        x,
        @host.combine(y, v(31)),
        detail,
        v(18),
        @web.opt(c, "muted"),
        v("middle"),
      ])
      |> ignore
    }
    @web.undef()
  })
  @web.call(@web.opt(root, "classList"), "add", [v("studio-svg")]) |> ignore
  if truthy(
      v(
        @web.call(@host.sequence([v("pre-post-test-time")]), "includes", [scene]),
      ),
    ) {
    @web.call(
      @host.sequence([
        @host.sequence([
          v("PRETRAIN"),
          @host.invoke(say, [
            v("前文 → 真实下一 Token"),
            v("PREFIX → ACTUAL NEXT TOKEN"),
          ]),
          v("MODEL v1"),
          @host.invoke(say, [
            v("比较目标概率 → 更新参数"),
            v("Target probability → update"),
          ]),
        ]),
        @host.sequence([
          v("POST-TRAIN"),
          @host.invoke(say, [
            v("任务 → 好回答的示范"),
            v("TASK → DEMONSTRATION"),
          ]),
          v("MODEL v2"),
          @host.invoke(say, [
            v("从已有参数继续调整"),
            v("Continue from learned parameters"),
          ]),
        ]),
        @host.sequence([
          v("INFERENCE"),
          @host.invoke(say, [
            v("这一次的任务与上下文"),
            v("This task and its context"),
          ]),
          @host.invoke(say, [
            v("生成 / 搜索 / 比较"),
            v("Generate / search / compare"),
          ]),
          @host.invoke(say, [
            v("本次使用的计算"),
            v("Computation for this task"),
          ]),
        ]),
      ]),
      "forEach",
      [
        v((row : V, i : V) => {
          let g : V = @host.invoke(stage, [root, @host.combine(i, v(1))])
          let x : V = @host.combine(v(20), v(number(i) * number(v(365))))
          @host.invoke(head, [
            g,
            x,
            v(28),
            @host.combine(i, v(1)),
            @host.lookup(row, v(0)),
          ])
          |> ignore
          doc(
            g,
            @host.combine(x, v(10)),
            v(66),
            v(310),
            v(125),
            @host.lookup(row, v(1)),
            if truthy(v(same(i, v(0)))) {
              @host.sequence([
                v("The sky is → blue"),
                @host.invoke(say, [
                  v("目标 blue 的概率：20% → 60%"),
                  v("Target blue probability: 20% → 60%"),
                ]),
              ])
            } else if truthy(v(same(i, v(1)))) {
              @host.sequence([
                @host.invoke(say, [
                  v("提取待办 → 事项表"),
                  v("Extract tasks → a task table"),
                ]),
                @host.invoke(say, [
                  v("比较两个回答 → 偏好反馈"),
                  v("Compare answers → preferences"),
                ]),
              ])
            } else {
              @host.sequence([
                @host.invoke(say, [
                  v("问题 + 资料 → 本次回答"),
                  v("Question + material → response"),
                ]),
              ])
            },
            @web.undef(),
          )
          |> ignore
          @host.invoke(arrow, [
            g,
            @host.combine(x, v(160)),
            v(203),
            @host.combine(x, v(160)),
            v(244),
          ])
          |> ignore
          @host.invoke(rect, [
            g,
            @host.combine(x, v(10)),
            v(260),
            v(310),
            v(75),
            if truthy(v(number(i) < number(v(2)))) {
              v("#e5ddf3")
            } else {
              v("#d9eced")
            },
            v("none"),
            v(4),
          ])
          |> ignore
          @host.invoke(text, [
            g,
            @host.combine(x, v(165)),
            v(307),
            @host.lookup(row, v(2)),
            v(25),
            if truthy(v(number(i) < number(v(2)))) {
              @web.opt(c, "model")
            } else {
              @web.opt(c, "compute")
            },
            v("middle"),
            v(650),
          ])
          |> ignore
          @host.invoke(text, [
            g,
            @host.combine(x, v(165)),
            v(389),
            @host.lookup(row, v(3)),
            v(19),
            @web.opt(c, "muted"),
            v("middle"),
          ])
          |> ignore
          @web.undef()
        }),
      ],
    )
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("prompt-before-after")]), "includes", [
          scene,
        ]),
      ),
    ) {
    @web.call(
      @host.sequence([
        @host.sequence([
          @host.invoke(say, [
            v("整理这份记录。"),
            v("Organize these notes."),
          ]),
          @host.invoke(say, [
            v("可以是摘要、改写或待办清单。"),
            v("Could mean a summary, rewrite or task list."),
          ]),
        ]),
        @host.sequence([
          @host.invoke(say, [
            v("提取事项、负责人、日期。"),
            v("Extract task, owner and date."),
          ]),
          @host.invoke(say, [
            v("用表格；没提及的信息留空。"),
            v("Use a table; keep missing fields absent."),
          ]),
        ]),
      ]),
      "forEach",
      [
        v((row : V, i : V) => {
          let g : V = @host.invoke(stage, [root, @host.combine(i, v(1))])
          let x : V = @host.combine(v(25), v(number(i) * number(v(555))))
          browser(
            g,
            x,
            v(38),
            v(500),
            v(315),
            @host.invoke(say, [
              if truthy(i) {
                v("明确的任务说明")
              } else {
                v("宽泛的任务说明")
              },
              if truthy(i) {
                v("SPECIFIC TASK")
              } else {
                v("BROAD TASK")
              },
            ]),
            @web.undef(),
          )
          |> ignore
          @host.invoke(text, [
            g,
            @host.combine(x, v(23)),
            v(122),
            @host.lookup(row, v(0)),
            v(27),
            @web.opt(c, "ink"),
            v("start"),
            v(650),
          ])
          |> ignore
          @host.invoke(text, [
            g,
            @host.combine(x, v(23)),
            v(173),
            @host.lookup(row, v(1)),
            v(21),
            @web.opt(c, "muted"),
          ])
          |> ignore
          if truthy(i) {
            table(
              g,
              @host.combine(x, v(23)),
              v(211),
              v(452),
              @host.sequence([
                @host.sequence([
                  @host.invoke(say, [v("初稿"), v("Draft")]),
                  @host.invoke(say, [v("小李"), v("Li")]),
                  @host.invoke(say, [v("周四"), v("Thu")]),
                ]),
              ]),
            )
            |> ignore
          } else {
            @web.call(
              @host.sequence([
                @host.invoke(say, [v("摘要"), v("Summary")]),
                @host.invoke(say, [v("改写"), v("Rewrite")]),
                @host.invoke(say, [v("待办"), v("Tasks")]),
              ]),
              "forEach",
              [
                v((v_value : V, k : V) => {
                  @host.invoke(rect, [
                    g,
                    @host.combine(
                      @host.combine(x, v(25)),
                      v(number(k) * number(v(155))),
                    ),
                    v(238),
                    v(135),
                    v(60),
                    v("#edf1f7"),
                    v("none"),
                    v(3),
                  ])
                  |> ignore
                  @host.invoke(text, [
                    g,
                    @host.combine(
                      @host.combine(x, v(92)),
                      v(number(k) * number(v(155))),
                    ),
                    v(277),
                    v_value,
                    v(23),
                    @web.opt(c, "muted"),
                    v("middle"),
                  ])
                  |> ignore
                  @web.undef()
                }),
              ],
            )
            |> ignore
          }
          @host.invoke(text, [
            g,
            @host.combine(x, v(250)),
            v(404),
            @host.invoke(say, [
              if truthy(i) {
                v("输出结构成为生成条件。")
              } else {
                v("任务中仍有许多未确定的选择。")
              },
              if truthy(i) {
                v("Output structure becomes a condition.")
              } else {
                v("The task leaves many choices open.")
              },
            ]),
            v(23),
            if truthy(i) {
              @web.opt(c, "output")
            } else {
              @web.opt(c, "muted")
            },
            v("middle"),
          ])
          |> ignore
          @web.undef()
        }),
      ],
    )
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("different-ai-tasks")]), "includes", [scene]),
      ),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(head, [
      a,
      v(20),
      v(28),
      v(1),
      @host.invoke(say, [v("分类"), v("Classification")]),
    ])
    |> ignore
    @host.invoke(rect, [
      a,
      v(35),
      v(72),
      v(285),
      v(180),
      v("#f1e9da"),
      v("none"),
      v(5),
    ])
    |> ignore
    @host.invoke(path, [
      a,
      v(
        "M104 136 L106 93 L144 117 Q175 103 204 120 L238 91 L234 142 Q259 217 170 231 Q78 217 104 136",
      ),
      v("#a0805a"),
      v(2),
      v("#d5b78d"),
    ])
    |> ignore
    @host.invoke(circle, [a, v(144), v(164), v(6), @web.opt(c, "ink")])
    |> ignore
    @host.invoke(circle, [a, v(203), v(164), v(6), @web.opt(c, "ink")])
    |> ignore
    @host.invoke(path, [
      a,
      v("M165 188 L180 188 L173 197 Z"),
      @web.opt(c, "ink"),
      v(1),
      @web.opt(c, "ink"),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(40),
      v(304),
      @host.invoke(say, [
        v("图像 → 类别：猫"),
        v("Image → category: cat"),
      ]),
      v(25),
      @web.opt(c, "ink"),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(40),
      v(370),
      @host.invoke(say, [v("输出一个类别。"), v("Output a category.")]),
      v(22),
      @web.opt(c, "muted"),
    ])
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    @host.invoke(head, [
      b,
      v(390),
      v(28),
      v(2),
      @host.invoke(say, [v("数值预测"), v("Value prediction")]),
    ])
    |> ignore
    @host.invoke(path, [b, v("M420 72 V252 H690"), @web.opt(c, "line"), v(2)])
    |> ignore
    @host.invoke(path, [
      b,
      v("M430 221 L480 196 L530 207 L580 155 L630 132"),
      @web.opt(c, "compute"),
      v(4),
    ])
    |> ignore
    @host.invoke(path, [
      b,
      v("M630 132 L680 106"),
      @web.opt(c, "model"),
      v(4),
      v("none"),
      obj([("stroke-dasharray", v("7 5"))]),
    ])
    |> ignore
    @host.invoke(circle, [b, v(680), v(106), v(7), @web.opt(c, "model")])
    |> ignore
    @host.invoke(text, [
      b,
      v(420),
      v(63),
      @host.invoke(say, [v("需求量"), v("Demand")]),
      v(17),
      @web.opt(c, "muted"),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(660),
      v(280),
      @host.invoke(say, [v("时间"), v("Time")]),
      v(17),
      @web.opt(c, "muted"),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(410),
      v(319),
      @host.invoke(say, [
        v("历史需求 → 下周估计"),
        v("History → demand estimate"),
      ]),
      v(24),
      @web.opt(c, "ink"),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(410),
      v(370),
      @host.invoke(say, [
        v("输出数值或分布。"),
        v("Output a value or distribution."),
      ]),
      v(22),
      @web.opt(c, "muted"),
    ])
    |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    @host.invoke(head, [
      d,
      v(760),
      v(28),
      v(3),
      @host.invoke(say, [v("规划与行动"), v("Planning and action")]),
    ])
    |> ignore
    for i = v(0); truthy(v(number(i) < number(v(5)))); i = v(number(i) + 1.0) {
      for j = v(0); truthy(v(number(j) < number(v(4)))); j = v(number(j) + 1.0) {
        @host.invoke(rect, [
          d,
          @host.combine(v(785), v(number(i) * number(v(55)))),
          @host.combine(v(78), v(number(j) * number(v(43)))),
          v(51),
          v(39),
          if truthy(
              @host.then_value(v(same(i, v(2))), () => {
                v(number(j) < number(v(3)))
              }),
            ) {
            v("#62768b")
          } else {
            v("#edf1f6")
          },
          v("#d5dfeb"),
          v(2),
        ])
        |> ignore
      }
    }
    @host.invoke(path, [
      d,
      v("M812 98 V229 H1032 V98"),
      @web.opt(c, "output"),
      v(5),
    ])
    |> ignore
    @host.invoke(circle, [d, v(812), v(98), v(9), @web.opt(c, "data")])
    |> ignore
    @host.invoke(circle, [d, v(1032), v(98), v(9), @web.opt(c, "output")])
    |> ignore
    @host.invoke(text, [
      d,
      v(812),
      v(65),
      @host.invoke(say, [v("起点"), v("Start")]),
      v(17),
      @web.opt(c, "data"),
      v("middle"),
    ])
    |> ignore
    @host.invoke(text, [
      d,
      v(1032),
      v(65),
      @host.invoke(say, [v("终点"), v("Goal")]),
      v(17),
      @web.opt(c, "output"),
      v("middle"),
    ])
    |> ignore
    @host.invoke(text, [
      d,
      v(778),
      v(304),
      @host.invoke(say, [
        v("位置与障碍 → 路线"),
        v("Position + obstacles → route"),
      ]),
      v(23),
      @web.opt(c, "ink"),
    ])
    |> ignore
    @host.invoke(text, [
      d,
      v(778),
      v(370),
      @host.invoke(say, [
        v("输出动作顺序。"),
        v("Output an action sequence."),
      ]),
      v(22),
      @web.opt(c, "muted"),
    ])
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("cluster-engine-path")]), "includes", [
          scene,
        ]),
      ),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(text, [
      a,
      v(20),
      v(30),
      @host.invoke(say, [
        v("Kubernetes：安排运行位置"),
        v("Kubernetes: service placement"),
      ]),
      v(23),
      @web.opt(c, "compute"),
      v("start"),
      v(650),
    ])
    |> ignore
    doc(
      a,
      v(20),
      v(70),
      v(175),
      v(170),
      @host.invoke(say, [v("服务资源要求"), v("SERVICE REQUEST")]),
      @host.sequence([
        @host.invoke(say, [v("1 块 GPU"), v("One GPU")]),
        @host.invoke(say, [v("需要设备与显存"), v("Device + memory")]),
      ]),
      @web.undef(),
    )
    |> ignore
    @web.call(@host.sequence([v(0), v(1)]), "forEach", [
      v((i : V) => {
        @host.invoke(rect, [
          a,
          v(245),
          @host.combine(v(78), v(number(i) * number(v(153)))),
          v(185),
          v(125),
          v("#e8eef6"),
          v("#9eb0c4"),
          v(5),
        ])
        |> ignore
        @host.invoke(text, [
          a,
          v(337),
          @host.combine(v(115), v(number(i) * number(v(153)))),
          @host.invoke(say, [
            v("节点 " + string(@host.combine(i, v(1)))),
            v("NODE " + string(@host.combine(i, v(1)))),
          ]),
          v(21),
          @web.opt(c, "compute"),
          v("middle"),
          v(650),
        ])
        |> ignore
        @host.invoke(text, [
          a,
          v(337),
          @host.combine(v(162), v(number(i) * number(v(153)))),
          @host.invoke(say, [
            if truthy(i) {
              v("已有工作")
            } else {
              v("可用设备")
            },
            if truthy(i) {
              v("Occupied")
            } else {
              v("Available")
            },
          ]),
          v(19),
          @web.opt(c, "muted"),
          v("middle"),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    @host.invoke(arrow, [b, v(200), v(150), v(237), v(140)]) |> ignore
    @host.invoke(rect, [
      b,
      v(258),
      v(130),
      v(159),
      v(56),
      v("#d7eade"),
      v("#8dbda4"),
      v(4),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(337),
      v(165),
      @host.invoke(say, [v("模型服务实例"), v("SERVICE INSTANCE")]),
      v(18),
      @web.opt(c, "output"),
      v("middle"),
      v(650),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(215),
      v(406),
      @host.invoke(say, [
        v("放置一份服务，不是每个 Token 都重新放置。"),
        v("Place a service, not each individual token."),
      ]),
      v(19),
      @web.opt(c, "ink"),
      v("middle"),
    ])
    |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    @host.invoke(path, [d, v("M462 38 V401"), @web.opt(c, "line"), v(1)])
    |> ignore
    @host.invoke(text, [
      d,
      v(498),
      v(30),
      @host.invoke(say, [
        v("节点内：推理引擎"),
        v("ON THE NODE: INFERENCE ENGINE"),
      ]),
      v(23),
      @web.opt(c, "model"),
      v("start"),
      v(650),
    ])
    |> ignore
    browser(d, v(498), v(63), v(570), v(110), v("WEIGHTS + GPU"), v(true))
    |> ignore
    @host.invoke(text, [
      d,
      v(520),
      v(135),
      @host.invoke(say, [
        v("加载参数，执行模型计算。"),
        v("Load weights; execute model computation."),
      ]),
      v(25),
      v("#c8d8ec"),
    ])
    |> ignore
    let out : V = @host.invoke(stage, [root, v(4)])
    let initial : V = @host.invoke(text, [
      out,
      v(500),
      v(215),
      @host.invoke(say, [
        v("先处理输入 Prefill：A B C → D"),
        v("Prefill input: A B C → D"),
      ]),
      v(23),
      @web.opt(c, "compute"),
    ])
    let next : V = @host.invoke(text, [
      out,
      v(500),
      v(308),
      @host.invoke(say, [
        v("再生成：读 A/B/C 缓存 + D → E"),
        v("Decode: read A/B/C cache + D → E"),
      ]),
      v(22),
      @web.opt(c, "output"),
    ])
    let cache : V = @host.sequence([])
    for r = v(0); truthy(v(number(r) < number(v(2)))); r = v(number(r) + 1.0) {
      @host.invoke(text, [
        out,
        v(500),
        @host.combine(v(255), v(number(r) * number(v(92)))),
        @host.invoke(say, [v("记录"), v("Cache")]),
        v(17),
        @web.opt(c, "muted"),
      ])
      |> ignore
      for i = v(0); truthy(v(number(i) < number(v(4)))); i = v(number(i) + 1.0) {
        let box : V = @host.invoke(rect, [
          out,
          @host.combine(v(560), v(number(i) * number(v(99)))),
          @host.combine(v(230), v(number(r) * number(v(92)))),
          v(85),
          v(38),
          if truthy(v(same(i, v(3)))) {
            v("#b5dcc7")
          } else {
            v("#d9d1ed")
          },
          v("none"),
          v(3),
        ])
        let t : V = @host.invoke(text, [
          out,
          @host.combine(v(602), v(number(i) * number(v(99)))),
          @host.combine(v(256), v(number(r) * number(v(92)))),
          @host.lookup(v("ABCD"), i),
          v(20),
          @web.opt(c, "ink"),
          v("middle"),
        ])
        @web.call(cache, "push", [
          obj([("box", box), ("t", t), ("r", r), ("i", i)]),
        ])
        |> ignore
      }
    }
    @host.invoke(text, [
      out,
      v(795),
      v(397),
      @host.invoke(say, [
        v("读旧记录，算新位置；省重复计算，不丢前文。"),
        v("Read old states, compute the new position; keep the context."),
      ]),
      v(20),
      @web.opt(c, "output"),
      v("middle"),
    ])
    |> ignore
    @host.put(
      root,
      "studio",
      obj([
        (
          "progress",
          v((step : V, p : V) => {
            if truthy(v(!same(step, v(4)))) {
              return @web.undef()
            }
            @web.call(initial, "setAttribute", [
              v("opacity"),
              if truthy(v(number(p) < number(v(0.12)))) {
                v(0.15)
              } else {
                v(1)
              },
            ])
            |> ignore
            @web.call(next, "setAttribute", [
              v("opacity"),
              if truthy(v(number(p) < number(v(0.5)))) {
                v(0.15)
              } else {
                v(1)
              },
            ])
            |> ignore
            @web.call(cache, "forEach", [
              v((arg_0 : V) => {
                let group_14561 : V = arg_0
                let box : V = @web.opt(group_14561, "box")
                let t : V = @web.opt(group_14561, "t")
                let r : V = @web.opt(group_14561, "r")
                let i : V = @web.opt(group_14561, "i")
                let active : V = if truthy(v(same(r, v(0)))) {
                  @host.then_value(v(number(i) < number(v(3))), () => {
                    v(number(p) > number(v(0.12)))
                  })
                } else {
                  @host.fallback(
                    @host.then_value(v(number(i) < number(v(3))), () => {
                      v(number(p) > number(v(0.5)))
                    }),
                    () => {
                      @host.then_value(v(same(i, v(3))), () => {
                        v(number(p) > number(v(0.8)))
                      })
                    },
                  )
                }
                @web.call(box, "setAttribute", [
                  v("opacity"),
                  if truthy(active) {
                    v(1)
                  } else {
                    v(0.05)
                  },
                ])
                |> ignore
                @web.call(t, "setAttribute", [
                  v("opacity"),
                  if truthy(active) {
                    v(1)
                  } else {
                    v(0.05)
                  },
                ])
                |> ignore
                @web.undef()
              }),
            ])
            |> ignore
            @web.undef()
          }),
        ),
      ]),
    )
    |> ignore
    @web.call(@web.opt(root, "studio"), "progress", [v(4), v(1)]) |> ignore
    return v(true)
  }
  if truthy(
      v(@web.call(@host.sequence([v("agent-loop")]), "includes", [scene])),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    doc(
      a,
      v(20),
      v(64),
      v(245),
      v(258),
      @host.invoke(say, [v("周六半日安排"), v("SATURDAY PLAN")]),
      @host.sequence([
        @host.invoke(say, [v("地点：杭州"), v("City: Hangzhou")]),
        @host.invoke(say, [v("先查天气"), v("Check the weather")]),
        @host.invoke(say, [v("再决定去哪里"), v("Choose where to go")]),
      ]),
      @web.undef(),
    )
    |> ignore
    let harness : V = @host.invoke(stage, [root, v(2)])
    @host.invoke(rect, [
      harness,
      v(310),
      v(17),
      v(760),
      v(363),
      v("#f3f0f9"),
      v("#c5b8df"),
      v(5),
    ])
    |> ignore
    @host.invoke(text, [
      harness,
      v(330),
      v(49),
      v("HARNESS"),
      v(16),
      @web.opt(c, "model"),
      v("start"),
      v(700),
    ])
    |> ignore
    @host.invoke(text, [
      harness,
      v(1045),
      v(49),
      @host.invoke(say, [
        v("准备上下文 · 执行工具 · 保留结果"),
        v("Context · tools · results"),
      ]),
      v(17),
      @web.opt(c, "muted"),
      v("end"),
    ])
    |> ignore
    browser(
      harness,
      v(340),
      v(75),
      v(320),
      v(110),
      @host.invoke(say, [
        v("天气返回 → 放入输入"),
        v("Weather result → input"),
      ]),
      v(true),
    )
    |> ignore
    let weather : V = @host.invoke(text, [
      harness,
      v(360),
      v(148),
      @host.invoke(say, [v("工具返回：下雨"), v("Tool result: rain")]),
      v(25),
      v("#f3d28e"),
    ])
    @host.invoke(arrow, [harness, v(275), v(185), v(323), v(132)]) |> ignore
    let b : V = @host.invoke(stage, [root, v(3)])
    model(b, v(768), v(100), v(175), v(113), @web.undef()) |> ignore
    let decision : V = @host.invoke(text, [
      b,
      v(860),
      v(264),
      @host.invoke(say, [
        v("选择室内活动"),
        v("Choose an indoor activity"),
      ]),
      v(23),
      @web.opt(c, "model"),
      v("middle"),
      v(650),
    ])
    @host.invoke(arrow, [b, v(678), v(132), v(746), v(160)]) |> ignore
    let d : V = @host.invoke(stage, [root, v(4)])
    browser(d, v(340), v(225), v(320), v(124), v("NEXT TOOL"), v(true))
    |> ignore
    let call : V = @host.invoke(text, [
      d,
      v(359),
      v(292),
      @host.invoke(say, [v("查询场馆开放时间"), v("museum_hours()")]),
      v(24),
      v("#b9e1d3"),
    ])
    let result : V = @host.invoke(text, [
      d,
      v(359),
      v(326),
      v("→ 09:00–17:00"),
      v(21),
      v("#afc5d9"),
    ])
    @host.invoke(path, [d, v("M857 284 V336 H678"), @web.opt(c, "output"), v(2)])
    |> ignore
    @host.invoke(arrow, [d, v(735), v(336), v(678), v(336)]) |> ignore
    let foot : V = @host.invoke(text, [
      d,
      v(695),
      v(410),
      @host.invoke(say, [
        v("结果重新进入上下文，再继续安排。"),
        v("Return the result to context; continue planning."),
      ]),
      v(23),
      @web.opt(c, "output"),
      v("middle"),
    ])
    @host.put(
      root,
      "studio",
      obj([
        ("kind", v("weather")),
        (
          "set",
          v((rain : V) => {
            let choice : V = @host.invoke(weekend_choice, [rain])
            @host.put(
              weather,
              "textContent",
              @host.invoke(say, [
                v(
                  "工具返回：" +
                  string(if truthy(rain) { v("下雨") } else { v("晴天") }),
                ),
                v(
                  "Tool result: " +
                  string(if truthy(rain) { v("rain") } else { v("clear") }),
                ),
              ]),
            )
            |> ignore
            @host.put(
              decision,
              "textContent",
              @host.invoke(say, [
                if truthy(rain) {
                  v("选择室内活动")
                } else {
                  v("选择公园散步")
                },
                if truthy(rain) {
                  v("Choose an indoor activity")
                } else {
                  v("Choose a park walk")
                },
              ]),
            )
            |> ignore
            @host.put(
              call,
              "textContent",
              @host.invoke(say, [
                if truthy(rain) {
                  v("查询场馆开放时间")
                } else {
                  v("查询公园步行路线")
                },
                @host.combine(@web.opt(choice, "tool"), v("()")),
              ]),
            )
            |> ignore
            @host.put(
              result,
              "textContent",
              @host.combine(v("→ "), @web.opt(choice, "result")),
            )
            |> ignore
            @web.call(foot, "setAttribute", [
              v("data-choice"),
              @web.opt(choice, "place"),
            ])
            |> ignore
            @web.undef()
          }),
        ),
        (
          "reset",
          v(() => {
            @web.call(@web.get(root, "studio"), "set", [v(true)]) |> ignore
            @web.undef()
          }),
        ),
      ]),
    )
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("workflow-vs-agent")]), "includes", [scene]),
      ),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(head, [
      a,
      v(25),
      v(30),
      v(1),
      @host.invoke(say, [
        v("会议处理：程序排好顺序"),
        v("Meeting: a fixed sequence"),
      ]),
    ])
    |> ignore
    @web.call(
      @host.sequence([
        @host.invoke(say, [v("音频"), v("Audio")]),
        @host.invoke(say, [v("转录"), v("Transcript")]),
        @host.invoke(say, [v("摘要"), v("Summary")]),
      ]),
      "forEach",
      [
        v((label : V, i : V) => {
          browser(
            a,
            @host.combine(v(30), v(number(i) * number(v(172)))),
            v(112),
            v(147),
            v(130),
            label,
            @web.undef(),
          )
          |> ignore
          @host.invoke(text, [
            a,
            @host.combine(v(103), v(number(i) * number(v(172)))),
            v(193),
            @host.lookup(
              @host.sequence([v("wave →"), v("Aa →"), v("• • •")]),
              i,
            ),
            v(28),
            @web.opt(c, "compute"),
            v("middle"),
          ])
          |> ignore
          if truthy(v(number(i) < number(v(2)))) {
            @host.invoke(arrow, [
              a,
              @host.combine(v(181), v(number(i) * number(v(172)))),
              v(177),
              @host.combine(v(195), v(number(i) * number(v(172)))),
              v(177),
            ])
            |> ignore
          }
          @web.undef()
        }),
      ],
    )
    |> ignore
    @host.invoke(text, [
      a,
      v(266),
      v(320),
      @host.invoke(say, [
        v("程序预先排好路径，也可以写分支。"),
        v("Code predefines paths, including branches."),
      ]),
      v(22),
      @web.opt(c, "ink"),
      v("middle"),
    ])
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    @host.invoke(path, [b, v("M550 15 V395"), @web.opt(c, "line"), v(1)])
    |> ignore
    @host.invoke(head, [
      b,
      v(585),
      v(30),
      v(2),
      @host.invoke(say, [
        v("研究任务：读结果再选路"),
        v("Research: choose after reading"),
      ]),
    ])
    |> ignore
    @host.invoke(rect, [
      b,
      v(740),
      v(80),
      v(200),
      v(60),
      v("#eee7f8"),
      v("#c5b5de"),
      v(4),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(840),
      v(119),
      @host.invoke(say, [v("还缺什么？"), v("What is missing?")]),
      v(24),
      @web.opt(c, "model"),
      v("middle"),
    ])
    |> ignore
    @web.call(
      @host.sequence([
        @host.sequence([
          v(625),
          @host.invoke(say, [v("缺来源"), v("Need a source")]),
          @host.invoke(say, [v("搜索资料"), v("Search")]),
        ]),
        @host.sequence([
          v(860),
          @host.invoke(say, [v("缺数值"), v("Need a value")]),
          @host.invoke(say, [v("运行计算"), v("Compute")]),
        ]),
      ]),
      "forEach",
      [
        v((arg_0 : V, i : V) => {
          let group_17294 : V = arg_0
          let x : V = @web.opt(group_17294, "0")
          let label : V = @web.opt(group_17294, "1")
          let tool : V = @web.opt(group_17294, "2")
          @host.invoke(arrow, [
            b,
            v(840),
            v(150),
            @host.combine(x, v(90)),
            v(226),
          ])
          |> ignore
          @host.invoke(text, [
            b,
            if truthy(i) {
              v(1010)
            } else {
              v(665)
            },
            v(188),
            label,
            v(19),
            @web.opt(c, "muted"),
            v("middle"),
          ])
          |> ignore
          browser(b, x, v(240), v(180), v(83), v("TOOL"), @web.undef())
          |> ignore
          @host.invoke(text, [
            b,
            @host.combine(x, v(90)),
            v(301),
            tool,
            v(22),
            @web.opt(c, "compute"),
            v("middle"),
          ])
          |> ignore
          @web.undef()
        }),
      ],
    )
    |> ignore
    @host.invoke(text, [
      b,
      v(835),
      v(377),
      @host.invoke(say, [
        v("模型提出下一步，程序负责执行。"),
        v("Model proposes; software executes."),
      ]),
      v(22),
      @web.opt(c, "ink"),
      v("middle"),
    ])
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("three-improvement-loops")]), "includes", [
          scene,
        ]),
      ),
    ) {
    let columns : V = @host.sequence([
      obj([
        (
          "title",
          @host.invoke(say, [v("改这次结果"), v("Revise this result")]),
        ),
        ("file", v("sort-prices.js")),
        ("old", v("prices.sort()")),
        ("next", v("sort((a,b)=>a-b)")),
        (
          "detail",
          @host.invoke(say, [
            v("同一个模型，代码候选变了。"),
            v("Same model, different code."),
          ]),
        ),
      ]),
      obj([
        (
          "title",
          @host.invoke(say, [
            v("改助手的工作方式"),
            v("Improve the assistant"),
          ]),
        ),
        ("file", v("harness")),
        ("old", v("read_file()")),
        ("next", v("read_file() + run()")),
        (
          "detail",
          @host.invoke(say, [
            v("以后每次都能读到运行结果。"),
            v("Later calls can see run results."),
          ]),
        ),
      ]),
      obj([
        (
          "title",
          @host.invoke(say, [v("改模型参数"), v("Train the model")]),
        ),
        ("file", v("weights")),
        ("old", v("w = 0.50")),
        ("next", v("w = 1.20")),
        (
          "detail",
          @host.invoke(say, [
            v("训练算法更新参数。"),
            v("Training updates parameters."),
          ]),
        ),
      ]),
    ])
    @web.call(columns, "forEach", [
      v((col : V, i : V) => {
        let g : V = @host.invoke(stage, [root, @host.combine(i, v(1))])
        let x : V = @host.combine(v(18), v(number(i) * number(v(368))))
        @host.invoke(head, [
          g,
          x,
          v(30),
          @host.combine(i, v(1)),
          @web.opt(col, "title"),
        ])
        |> ignore
        browser(g, x, v(72), v(330), v(261), @web.opt(col, "file"), v(true))
        |> ignore
        @host.invoke(text, [
          g,
          @host.combine(x, v(18)),
          v(150),
          @web.opt(col, "old"),
          if truthy(v(same(i, v(0)))) {
            v(23)
          } else {
            v(25)
          },
          v("#d9bc85"),
        ])
        |> ignore
        @host.invoke(arrow, [
          g,
          @host.combine(x, v(165)),
          v(174),
          @host.combine(x, v(165)),
          v(225),
        ])
        |> ignore
        @host.invoke(rect, [
          g,
          @host.combine(x, v(13)),
          v(244),
          v(303),
          v(55),
          v("#28524d"),
          v("none"),
          v(4),
        ])
        |> ignore
        @host.invoke(text, [
          g,
          @host.combine(x, v(24)),
          v(279),
          @web.opt(col, "next"),
          if truthy(v(same(i, v(0)))) {
            v(23)
          } else {
            v(25)
          },
          v("#b7e2cd"),
        ])
        |> ignore
        @host.invoke(text, [
          g,
          @host.combine(x, v(165)),
          v(385),
          @web.opt(col, "detail"),
          v(20),
          @web.opt(c, "muted"),
          v("middle"),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    return v(true)
  }
  if truthy(
      v(@web.call(@host.sequence([v("rsi-feedback")]), "includes", [scene])),
    ) {
    let rows : V = @host.sequence([
      obj([
        ("v", v("v1")),
        ("x", v(30)),
        (
          "top",
          @host.invoke(say, [
            v("研究助手提出改法"),
            v("Assistant proposes a change"),
          ]),
        ),
        (
          "body",
          @host.invoke(say, [
            v("给搜索工具增加批量查询"),
            v("Add batch search to its tools"),
          ]),
        ),
      ]),
      obj([
        ("v", v("v2")),
        ("x", v(395)),
        (
          "top",
          @host.invoke(say, [
            v("改进后的助手"),
            v("The improved assistant"),
          ]),
        ),
        (
          "body",
          @host.invoke(say, [
            v("并行收集资料，提出下一次改法"),
            v("Collect sources for the next change"),
          ]),
        ),
      ]),
      obj([
        ("v", v("v3")),
        ("x", v(760)),
        (
          "top",
          @host.invoke(say, [
            v("继续改进方法"),
            v("Improve the method again"),
          ]),
        ),
        (
          "body",
          @host.invoke(say, [
            v("新方法再次用于改进过程"),
            v("Use the new method to improve again"),
          ]),
        ),
      ]),
    ])
    @web.call(rows, "forEach", [
      v((row : V, i : V) => {
        let g : V = @host.invoke(stage, [root, @host.combine(i, v(1))])
        browser(
          g,
          @web.opt(row, "x"),
          v(70),
          v(310),
          v(220),
          @host.invoke(say, [
            v("助手版本 " + string(@web.opt(row, "v"))),
            v("ASSISTANT VERSION " + string(@web.opt(row, "v"))),
          ]),
          v(true),
        )
        |> ignore
        @host.invoke(text, [
          g,
          @host.combine(@web.opt(row, "x"), v(155)),
          v(156),
          @web.opt(row, "v"),
          v(52),
          v("#c8b9eb"),
          v("middle"),
          v(700),
        ])
        |> ignore
        @host.invoke(text, [
          g,
          @host.combine(@web.opt(row, "x"), v(155)),
          v(218),
          @web.opt(row, "top"),
          v(20),
          v("#d9e4ef"),
          v("middle"),
        ])
        |> ignore
        @host.invoke(text, [
          g,
          @host.combine(@web.opt(row, "x"), v(155)),
          v(331),
          @web.opt(row, "body"),
          v(19),
          @web.opt(c, "muted"),
          v("middle"),
        ])
        |> ignore
        if truthy(i) {
          @host.invoke(arrow, [
            g,
            v(number(@web.opt(row, "x")) - number(v(45))),
            v(180),
            v(number(@web.opt(row, "x")) - number(v(8))),
            v(180),
          ])
          |> ignore
        }
        @web.undef()
      }),
    ])
    |> ignore
    let d : V = @host.invoke(stage, [root, v(4)])
    @host.invoke(path, [
      d,
      v("M1060 345 V390 H185 V345"),
      @web.opt(c, "output"),
      v(3),
    ])
    |> ignore
    @host.invoke(text, [
      d,
      v(625),
      v(383),
      @host.invoke(say, [
        v("反馈改变了“怎样做下一轮改进”。"),
        v("Feedback changes how the next improvement is produced."),
      ]),
      v(23),
      @web.opt(c, "output"),
      v("middle"),
    ])
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("coding-agent-workflow")]), "includes", [
          scene,
        ]),
      ),
    ) {
    let xs : V = @host.sequence([v(155), v(550), v(960)])
    let names : V = @host.invoke(say, [
      @host.sequence([
        v("项目与要求"),
        v("模型调用"),
        v("编辑器 / 终端"),
      ]),
      @host.sequence([
        v("Project / request"),
        v("Model call"),
        v("Editor / terminal"),
      ]),
    ])
    @web.call(xs, "forEach", [
      v((x : V, i : V) => {
        @host.invoke(text, [
          root,
          x,
          v(28),
          @host.lookup(names, i),
          v(23),
          @host.lookup(
            @host.sequence([
              @web.opt(c, "data"),
              @web.opt(c, "model"),
              @web.opt(c, "compute"),
            ]),
            i,
          ),
          v("middle"),
          v(650),
        ])
        |> ignore
        @host.invoke(path, [
          root,
          v("M" + string(x) + " 48 V402"),
          @web.opt(c, "line"),
          v(1),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    let messages : V = @host.sequence([
      obj([
        ("step", v(1)),
        ("y", v(87)),
        ("a", v(0)),
        ("b", v(1)),
        (
          "line",
          @host.invoke(say, [
            v("需求 + sort-prices.js"),
            v("Request + sort-prices.js"),
          ]),
        ),
      ]),
      obj([
        ("step", v(2)),
        ("y", v(146)),
        ("a", v(1)),
        ("b", v(2)),
        ("line", v("edit → prices.sort()")),
      ]),
      obj([
        ("step", v(3)),
        ("y", v(205)),
        ("a", v(2)),
        ("b", v(1)),
        ("line", v("run → [100,20,3]")),
      ]),
      obj([
        ("step", v(4)),
        ("y", v(264)),
        ("a", v(1)),
        ("b", v(2)),
        ("line", v("edit → sort((a,b)=>a-b)")),
      ]),
      obj([
        ("step", v(4)),
        ("y", v(323)),
        ("a", v(2)),
        ("b", v(1)),
        ("line", v("run → [3,20,100]")),
      ]),
    ])
    @web.call(messages, "forEach", [
      v((m : V) => {
        let g : V = @host.invoke(stage, [root, @web.opt(m, "step")])
        let left : V = @web.call(@web.global("Math"), "min", [
          @host.lookup(xs, @web.opt(m, "a")),
          @host.lookup(xs, @web.opt(m, "b")),
        ])
        let right : V = @web.call(@web.global("Math"), "max", [
          @host.lookup(xs, @web.opt(m, "a")),
          @host.lookup(xs, @web.opt(m, "b")),
        ])
        let start : V = @host.combine(
          @host.lookup(xs, @web.opt(m, "a")),
          if truthy(v(number(@web.opt(m, "a")) < number(@web.opt(m, "b")))) {
            v(10)
          } else {
            v(-number(v(10)))
          },
        )
        let end : V = @host.combine(
          @host.lookup(xs, @web.opt(m, "b")),
          if truthy(v(number(@web.opt(m, "a")) < number(@web.opt(m, "b")))) {
            v(-number(v(10)))
          } else {
            v(10)
          },
        )
        @host.invoke(text, [
          g,
          v(number(@host.combine(left, right)) / number(v(2))),
          v(number(@web.opt(m, "y")) - number(v(13))),
          @web.opt(m, "line"),
          v(21),
          if truthy(v(same(@web.opt(m, "a"), v(2)))) {
            @web.opt(c, "output")
          } else {
            @web.opt(c, "ink")
          },
          v("middle"),
        ])
        |> ignore
        @host.invoke(arrow, [g, start, @web.opt(m, "y"), end, @web.opt(m, "y")])
        |> ignore
        @host.invoke(path, [
          g,
          v(
            "M" +
            string(start) +
            " " +
            string(@web.opt(m, "y")) +
            " H" +
            string(end),
          ),
          if truthy(v(same(@web.opt(m, "a"), v(2)))) {
            @web.opt(c, "output")
          } else {
            @web.opt(c, "model")
          },
          v(5),
          v("none"),
          obj([("class", v("lv-signal")), ("pathLength", v(100))]),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    let d : V = @host.invoke(stage, [root, v(4)])
    @host.invoke(rect, [
      d,
      v(325),
      v(358),
      v(460),
      v(43),
      v("#e4f2eb"),
      v("none"),
      v(4),
    ])
    |> ignore
    @host.invoke(text, [
      d,
      v(555),
      v(387),
      @host.invoke(say, [
        v("返回结果，进入下一次模型调用。"),
        v("Return results into the next model call."),
      ]),
      v(22),
      @web.opt(c, "output"),
      v("middle"),
    ])
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("multi-agent-handoffs")]), "includes", [
          scene,
        ]),
      ),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    doc(
      a,
      v(15),
      v(95),
      v(225),
      v(235),
      @host.invoke(say, [v("对比三款产品"), v("COMPARE 3 PRODUCTS")]),
      @host.sequence([
        @host.invoke(say, [v("相同问题"), v("Same questions")]),
        @host.invoke(say, [
          v("容量、价格、续航"),
          v("Capacity, price, battery"),
        ]),
      ]),
      @web.undef(),
    )
    |> ignore
    @host.invoke(text, [
      a,
      v(125),
      v(377),
      @host.invoke(say, [
        v("协调者分配任务"),
        v("Coordinator assigns work"),
      ]),
      v(20),
      @web.opt(c, "model"),
      v("middle"),
    ])
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    let entries : V = @host.sequence([
      @host.sequence([v("A"), v("128 GB"), v("¥2,000"), v("10 h")]),
      @host.sequence([v("B"), v("256 GB"), v("¥2,500"), v("8 h")]),
      @host.sequence([v("C"), v("256 GB"), v("¥2,200"), v("9 h")]),
    ])
    @web.call(entries, "forEach", [
      v((row : V, i : V) => {
        let y : V = @host.combine(v(14), v(number(i) * number(v(136))))
        browser(
          b,
          v(330),
          y,
          v(380),
          v(114),
          @host.invoke(say, [
            v(
              "工作者 " +
              string(@host.lookup(row, v(0))) +
              " · 独立上下文",
            ),
            v("WORKER " + string(@host.lookup(row, v(0))) + " · OWN CONTEXT"),
          ]),
          @web.undef(),
        )
        |> ignore
        @host.invoke(text, [
          b,
          v(347),
          @host.combine(y, v(66)),
          @host.invoke(say, [
            v("只看产品 " + string(@host.lookup(row, v(0))) + " 的资料"),
            v("Only product " + string(@host.lookup(row, v(0))) + " sources"),
          ]),
          v(19),
          @web.opt(c, "muted"),
        ])
        |> ignore
        @host.invoke(text, [
          b,
          v(347),
          @host.combine(y, v(99)),
          @web.call(@web.call(row, "slice", [v(1)]), "join", [v(" · ")]),
          v(23),
          @web.opt(c, "compute"),
        ])
        |> ignore
        @host.invoke(arrow, [b, v(253), v(210), v(313), @host.combine(y, v(59))])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    browser(
      d,
      v(800),
      v(72),
      v(282),
      v(280),
      @host.invoke(say, [v("比较表"), v("COMPARISON")]),
      @web.undef(),
    )
    |> ignore
    @web.call(entries, "forEach", [
      v((row : V, i : V) => {
        @host.invoke(text, [
          d,
          v(820),
          @host.combine(v(145), v(number(i) * number(v(61)))),
          @host.lookup(row, v(0)),
          v(25),
          @web.opt(c, "model"),
          v("start"),
          v(700),
        ])
        |> ignore
        @host.invoke(text, [
          d,
          v(855),
          @host.combine(v(145), v(number(i) * number(v(61)))),
          @host.combine(
            @host.combine(@host.lookup(row, v(1)), v(" · ")),
            @host.lookup(row, v(3)),
          ),
          v(19),
        ])
        |> ignore
        @host.invoke(text, [
          d,
          v(855),
          @host.combine(v(169), v(number(i) * number(v(61)))),
          @host.lookup(row, v(2)),
          v(18),
          @web.opt(c, "muted"),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    @web.call(@host.sequence([v(0), v(1), v(2)]), "forEach", [
      v((i : V) => {
        @host.invoke(arrow, [
          d,
          v(725),
          @host.combine(v(73), v(number(i) * number(v(136)))),
          v(787),
          v(210),
        ])
      }),
    ])
    |> ignore
    @host.invoke(text, [
      d,
      v(940),
      v(393),
      @host.invoke(say, [
        v("交换摘要，再整合。"),
        v("Exchange summaries, then combine."),
      ]),
      v(20),
      @web.opt(c, "output"),
      v("middle"),
    ])
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(
          @host.sequence([v("aggregate-throughput-batching")]),
          "includes",
          [scene],
        ),
      ),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(text, [
      a,
      v(20),
      v(27),
      @host.invoke(say, [
        v(
          "相同输入：A 2、B 4、C 1、D 3 个输出 Token；同时到达；2 个槽位。",
        ),
        v("Same work: A 2, B 4, C 1, D 3 output tokens; all ready; two slots."),
      ]),
      v(23),
      @web.opt(c, "ink"),
      v("start"),
      v(600),
    ])
    |> ignore
    let chart : V = @host.invoke(stage, [root, v(2)])
    let cells : V = @host.sequence([])
    let cursors : V = @host.sequence([])
    let counters : V = @host.sequence([])
    let schedules : V = @host.sequence([
      scheduling(v("fixed")),
      scheduling(v("continuous")),
    ])
    let colors : V = obj([
      ("A", v("#d2c4ec")),
      ("B", v("#badce7")),
      ("C", v("#f2d799")),
      ("D", v("#add8c4")),
    ])
    @web.call(schedules, "forEach", [
      v((rounds : V, lane : V) => {
        let y : V = @host.combine(v(75), v(number(lane) * number(v(160))))
        @host.invoke(text, [
          chart,
          v(20),
          @host.combine(y, v(30)),
          @host.invoke(say, [
            if truthy(lane) {
              v("连续批处理")
            } else {
              v("固定批次")
            },
            if truthy(lane) {
              v("Continuous")
            } else {
              v("Fixed batches")
            },
          ]),
          v(24),
          @web.opt(c, "ink"),
          v("start"),
          v(650),
        ])
        |> ignore
        @host.invoke(text, [
          chart,
          v(20),
          @host.combine(y, v(63)),
          @host.invoke(say, [
            if truthy(lane) {
              v("空位立即补入")
            } else {
              v("等整批结束")
            },
            if truthy(lane) {
              v("Refill free slots")
            } else {
              v("Wait for the whole batch")
            },
          ]),
          v(18),
          @web.opt(c, "muted"),
        ])
        |> ignore
        for i = v(0)
            truthy(v(number(i) < number(v(7))))
            i = v(number(i) + 1.0) {
          @host.invoke(text, [
            chart,
            @host.combine(v(245), v(number(i) * number(v(88)))),
            v(number(y) - number(v(9))),
            @host.invoke(@web.global("String"), [@host.combine(i, v(1))]),
            v(17),
            @web.opt(c, "muted"),
            v("middle"),
          ])
          |> ignore
          for slot = v(0)
              truthy(v(number(slot) < number(v(2))))
              slot = v(number(slot) + 1.0) {
            let cell : V = @host.lookup(@host.lookup(rounds, i), slot)
            let x : V = @host.combine(v(209), v(number(i) * number(v(88))))
            let cy : V = @host.combine(y, v(number(slot) * number(v(48))))
            let g : V = @host.invoke(svg, [v("g")])
            @web.call(chart, "append", [g]) |> ignore
            @host.invoke(rect, [
              g,
              x,
              cy,
              v(77),
              v(39),
              if truthy(cell) {
                @host.lookup(colors, @web.opt(cell, "id"))
              } else {
                v("#eef1f5")
              },
              if truthy(cell) {
                v("none")
              } else {
                v("#d7dfe8")
              },
              v(3),
            ])
            |> ignore
            @host.invoke(text, [
              g,
              @host.combine(x, v(38)),
              @host.combine(cy, v(26)),
              if truthy(cell) {
                v(
                  string(@web.opt(cell, "id")) + string(@web.opt(cell, "token")),
                )
              } else {
                v("—")
              },
              v(23),
              if truthy(cell) {
                @web.opt(c, "ink")
              } else {
                v("#b6c2d0")
              },
              v("middle"),
              v(600),
            ])
            |> ignore
            @web.call(cells, "push", [
              obj([("g", g), ("tick", @host.combine(i, v(1)))]),
            ])
            |> ignore
          }
        }
        @web.call(cursors, "push", [
          @host.invoke(rect, [
            chart,
            v(204),
            v(number(y) - number(v(4))),
            v(87),
            v(91),
            v("none"),
            @web.opt(c, "model"),
            v(3),
            obj([("stroke-width", v(3)), ("opacity", v(0))]),
          ]),
        ])
        |> ignore
        @web.call(counters, "push", [
          @host.invoke(text, [
            chart,
            v(898),
            @host.combine(y, v(38)),
            v("0 / 10"),
            v(32),
            @web.opt(c, "output"),
            v("start"),
            v(650),
          ]),
        ])
        |> ignore
        @host.invoke(text, [
          chart,
          v(898),
          @host.combine(y, v(72)),
          @host.invoke(say, [v("累计 Token"), v("tokens so far")]),
          v(18),
          @web.opt(c, "muted"),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    @host.invoke(text, [
      d,
      v(20),
      v(414),
      @host.invoke(say, [
        v("同样 10 个 Token：固定批次 7 轮；连续批处理 6 轮。"),
        v(
          "Same ten tokens: fixed batches take seven rounds; continuous takes six.",
        ),
      ]),
      v(24),
      @web.opt(c, "output"),
      v("start"),
      v(600),
    ])
    |> ignore
    let mut tick : V = v(0)
    let paint : V = v(() => {
      @web.call(cells, "forEach", [
        v((arg_0 : V) => {
          let group_23262 : V = arg_0
          let g : V = @web.opt(group_23262, "g")
          let t : V = @web.opt(group_23262, "tick")
          @web.call(g, "setAttribute", [
            v("opacity"),
            if truthy(v(number(t) <= number(tick))) {
              v(1)
            } else {
              v(0.13)
            },
          ])
        }),
      ])
      |> ignore
      @web.call(schedules, "forEach", [
        v((rounds : V, i : V) => {
          @web.call(@host.lookup(cursors, i), "setAttribute", [
            v("x"),
            @host.combine(
              v(204),
              v(
                number(
                  v(
                    number(
                      @web.call(@web.global("Math"), "max", [
                        v(1),
                        @web.call(@web.global("Math"), "min", [
                          tick,
                          @web.opt(rounds, "length"),
                        ]),
                      ]),
                    ) -
                    number(v(1)),
                  ),
                ) *
                number(v(88)),
              ),
            ),
          ])
          |> ignore
          @web.call(@host.lookup(cursors, i), "setAttribute", [
            v("opacity"),
            if truthy(tick) {
              v(1)
            } else {
              v(0)
            },
          ])
          |> ignore
          let count : V = @web.opt(
            @web.call(
              @web.call(@web.call(rounds, "slice", [v(0), tick]), "flat", []),
              "filter",
              [@web.global("Boolean")],
            ),
            "length",
          )
          @host.put(
            @host.lookup(counters, i),
            "textContent",
            v(string(count) + " / 10"),
          )
          |> ignore
          @web.undef()
        }),
      ])
      |> ignore
      @host.optional_method(@web.opt(root, "studio"), "onRound", [tick])
      |> ignore
      @web.undef()
    })
    @host.put(
      root,
      "studio",
      obj([
        ("kind", v("batching")),
        (
          "next",
          v(() => {
            ({
              tick = @web.call(@web.global("Math"), "min", [
                v(7),
                @host.combine(tick, v(1)),
              ])
              tick
            })
            |> ignore
            @host.invoke(paint, []) |> ignore
            return tick
          }),
        ),
        (
          "stage",
          v((current : V) => {
            if truthy(v(same(current, v(3)))) {
              ({
                tick = v(7)
                tick
              })
              |> ignore
            }
            @host.invoke(paint, []) |> ignore
            @web.undef()
          }),
        ),
        (
          "progress",
          v((step : V, p : V) => {
            if truthy(v(same(step, v(2)))) {
              ({
                tick = @web.call(@web.global("Math"), "floor", [
                  v(number(v(7)) * number(p)),
                ])
                tick
              })
              |> ignore
              @host.invoke(paint, []) |> ignore
            }
            @web.undef()
          }),
        ),
        (
          "reset",
          v(() => {
            ({
              tick = v(0)
              tick
            })
            |> ignore
            @host.invoke(paint, []) |> ignore
            @web.undef()
          }),
        ),
      ]),
    )
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("scientific-search-loop")]), "includes", [
          scene,
        ]),
      ),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(text, [
      a,
      v(20),
      v(28),
      @host.invoke(say, [
        v("候选材料：成分比例 × 预测性质"),
        v("Candidate materials: composition × predicted property"),
      ]),
      v(24),
      @web.opt(c, "ink"),
      v("start"),
      v(650),
    ])
    |> ignore
    @host.invoke(path, [a, v("M70 65 V330 H475"), @web.opt(c, "line"), v(2)])
    |> ignore
    @host.invoke(text, [
      a,
      v(260),
      v(376),
      @host.invoke(say, [v("成分比例"), v("Composition fraction")]),
      v(22),
      @web.opt(c, "muted"),
      v("middle"),
    ])
    |> ignore
    @host.invoke(text, [a, v(64), v(357), v("0"), v(17), @web.opt(c, "muted")])
    |> ignore
    @host.invoke(text, [a, v(463), v(357), v("1"), v(17), @web.opt(c, "muted")])
    |> ignore
    let points : V = @host.sequence([
      @host.sequence([v(0.08), v(0.25)]),
      @host.sequence([v(0.15), v(0.37)]),
      @host.sequence([v(0.25), v(0.32)]),
      @host.sequence([v(0.35), v(0.62)]),
      @host.sequence([v(0.47), v(0.54)]),
      @host.sequence([v(0.56), v(0.79)]),
      @host.sequence([v(0.65), v(0.71)]),
      @host.sequence([v(0.74), v(0.61)]),
      @host.sequence([v(0.85), v(0.36)]),
      @host.sequence([v(0.94), v(0.23)]),
    ])
    @web.call(points, "forEach", [
      v((arg_0 : V, i : V) => {
        let group_24334 : V = arg_0
        let x : V = @web.opt(group_24334, "0")
        let y : V = @web.opt(group_24334, "1")
        @host.invoke(circle, [
          a,
          @host.combine(v(80), v(number(x) * number(v(370)))),
          v(number(v(320)) - number(v(number(y) * number(v(260))))),
          v(7),
          @web.opt(c, "compute"),
        ])
        |> ignore
        @host.invoke(text, [
          a,
          @host.combine(v(80), v(number(x) * number(v(370)))),
          v(number(v(301)) - number(v(number(y) * number(v(260))))),
          @web.call(@web.global("String"), "fromCharCode", [
            @host.combine(v(65), i),
          ]),
          v(16),
          @web.opt(c, "muted"),
          v("middle"),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    @web.call(@host.sequence([v(5), v(6)]), "forEach", [
      v((i : V) => {
        @host.invoke(circle, [
          b,
          @host.combine(
            v(80),
            v(
              number(@host.lookup(@host.lookup(points, i), v(0))) *
              number(v(370)),
            ),
          ),
          v(
            number(v(320)) -
            number(
              v(
                number(@host.lookup(@host.lookup(points, i), v(1))) *
                number(v(260)),
              ),
            ),
          ),
          v(17),
          v("none"),
          @web.opt(c, "data"),
        ])
      }),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(265),
      v(407),
      @host.invoke(say, [v("先研究 F、G"), v("Investigate F and G first")]),
      v(22),
      v("#aa7f2a"),
      v("middle"),
    ])
    |> ignore
    @host.invoke(arrow, [b, v(490), v(190), v(587), v(190)]) |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    browser(
      d,
      v(610),
      v(80),
      v(455),
      v(226),
      @host.invoke(say, [
        v("计算 / 实验记录"),
        v("COMPUTATION / EXPERIMENT"),
      ]),
      @web.undef(),
    )
    |> ignore
    @web.call(
      @host.sequence([
        @host.invoke(say, [v("候选"), v("Candidate")]),
        @host.invoke(say, [v("预测"), v("Predicted")]),
        @host.invoke(say, [v("观察"), v("Observed")]),
      ]),
      "forEach",
      [
        v((label : V, i : V) => {
          @host.invoke(text, [
            d,
            @host.lookup(@host.sequence([v(631), v(785), v(945)]), i),
            v(155),
            label,
            v(20),
            @host.lookup(
              @host.sequence([
                @web.opt(c, "muted"),
                @web.opt(c, "compute"),
                @web.opt(c, "output"),
              ]),
              i,
            ),
          ])
        }),
      ],
    )
    |> ignore
    @web.call(
      @host.sequence([
        @host.sequence([v("F"), v("0.79"), v("0.58")]),
        @host.sequence([v("G"), v("0.71"), v("0.76")]),
      ]),
      "forEach",
      [
        v((row : V, j : V) => {
          @web.call(row, "forEach", [
            v((cell : V, i : V) => {
              @host.invoke(text, [
                d,
                @host.lookup(@host.sequence([v(631), v(785), v(945)]), i),
                @host.combine(v(210), v(number(j) * number(v(52)))),
                cell,
                v(24),
                if truthy(v(same(i, v(2)))) {
                  @web.opt(c, "output")
                } else {
                  @web.opt(c, "ink")
                },
              ])
            }),
          ])
        }),
      ],
    )
    |> ignore
    @web.call(@host.sequence([v(0), v(0.5), v(1)]), "forEach", [
      v((v_value : V) => {
        @host.invoke(text, [
          a,
          v(58),
          v(number(v(326)) - number(v(number(v_value) * number(v(260))))),
          @host.invoke(@web.global("String"), [v_value]),
          v(16),
          @web.opt(c, "muted"),
          v("end"),
        ])
      }),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(92),
      v(62),
      @host.invoke(say, [v("预测"), v("Predicted")]),
      v(17),
      @web.opt(c, "compute"),
    ])
    |> ignore
    let out : V = @host.invoke(stage, [root, v(4)])
    @web.call(@host.sequence([v(0.58), v(0.76)]), "forEach", [
      v((observed : V, j : V) => {
        let i : V = @host.combine(j, v(5))
        let x : V = @host.combine(
          v(80),
          v(
            number(@host.lookup(@host.lookup(points, i), v(0))) * number(v(370)),
          ),
        )
        @host.invoke(path, [
          out,
          v(
            "M" +
            string(x) +
            " " +
            string(
              v(
                number(v(320)) -
                number(
                  v(
                    number(@host.lookup(@host.lookup(points, i), v(1))) *
                    number(v(260)),
                  ),
                ),
              ),
            ) +
            " V" +
            string(
              v(number(v(320)) - number(v(number(observed) * number(v(260))))),
            ),
          ),
          @web.opt(c, "output"),
          v(2),
        ])
        |> ignore
        @host.invoke(circle, [
          out,
          x,
          v(number(v(320)) - number(v(number(observed) * number(v(260))))),
          v(8),
          @web.opt(c, "output"),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    @host.invoke(text, [
      out,
      v(310),
      v(62),
      @host.invoke(say, [v("观察"), v("Observed")]),
      v(17),
      @web.opt(c, "output"),
    ])
    |> ignore
    @host.invoke(path, [
      out,
      v("M830 322 V360 H510"),
      @web.opt(c, "output"),
      v(3),
    ])
    |> ignore
    @host.invoke(text, [
      out,
      v(800),
      v(405),
      @host.invoke(say, [
        v("新观察，改变下一轮选点。"),
        v("New observations guide the next selection."),
      ]),
      v(22),
      @web.opt(c, "output"),
      v("middle"),
    ])
    |> ignore
    return v(true)
  }
  if truthy(
      v(@web.call(@host.sequence([v("text-in-text-out")]), "includes", [scene])),
    ) {
    let examples : V = @host.sequence([
      obj([
        ("title", @host.invoke(say, [v("翻译"), v("Translate")])),
        ("input", v("会议改到周三。")),
        ("output", v("The meeting is moved\nto Wednesday.")),
      ]),
      obj([
        ("title", @host.invoke(say, [v("总结"), v("Summarize")])),
        (
          "input",
          @host.invoke(say, [
            v("小李周四交稿，\n小王周五补图。"),
            v("Li: draft Thursday.\nWang: figures Friday."),
          ]),
        ),
        (
          "output",
          @host.invoke(say, [
            v("初稿：小李 · 周四\n补图：小王 · 周五"),
            v("Draft: Li · Thursday\nFigures: Wang · Friday"),
          ]),
        ),
      ]),
      obj([
        ("title", @host.invoke(say, [v("编程"), v("Code")])),
        (
          "input",
          @host.invoke(say, [
            v("价格从小到大\n[20, 100, 3]"),
            v("Sort prices\n[20, 100, 3]"),
          ]),
        ),
        (
          "output",
          @host.invoke(say, [
            v("生成程序 → 运行\n[3, 20, 100]"),
            v("Generate code → run\n[3, 20, 100]"),
          ]),
        ),
      ]),
    ])
    @web.call(examples, "forEach", [
      v((example : V, i : V) => {
        let g : V = @host.invoke(stage, [root, @host.combine(i, v(1))])
        let x : V = @host.combine(v(20), v(number(i) * number(v(365))))
        @host.invoke(head, [
          g,
          @host.combine(x, v(4)),
          v(28),
          @host.combine(i, v(1)),
          @web.opt(example, "title"),
        ])
        |> ignore
        browser(
          g,
          x,
          v(58),
          v(340),
          v(300),
          v("INPUT → OUTPUT"),
          @web.undef(),
        )
        |> ignore
        @host.invoke(rect, [
          g,
          @host.combine(x, v(18)),
          v(112),
          v(304),
          v(92),
          v("#fff4d9"),
          v("none"),
          v(5),
        ])
        |> ignore
        @host.invoke(text, [
          g,
          @host.combine(x, v(33)),
          v(143),
          @web.opt(example, "input"),
          v(23),
        ])
        |> ignore
        @host.invoke(arrow, [
          g,
          @host.combine(x, v(170)),
          v(210),
          @host.combine(x, v(170)),
          v(239),
        ])
        |> ignore
        @host.invoke(rect, [
          g,
          @host.combine(x, v(18)),
          v(248),
          v(304),
          v(88),
          v("#e8f4ef"),
          v("none"),
          v(5),
        ])
        |> ignore
        @host.invoke(text, [
          g,
          @host.combine(x, v(33)),
          v(280),
          @web.opt(example, "output"),
          v(21),
          @web.opt(c, "output"),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("complete-request-map")]), "includes", [
          scene,
        ]),
      ),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    doc(
      a,
      v(15),
      v(30),
      v(215),
      v(175),
      @host.invoke(say, [v("任务"), v("TASK")]),
      @host.sequence([
        @host.invoke(say, [
          v("总结、编程、创作"),
          v("Summarize, code, create"),
        ]),
      ]),
      @web.undef(),
    )
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    browser(
      b,
      v(325),
      v(32),
      v(330),
      v(175),
      v("CONTEXT / HARNESS"),
      @web.undef(),
    )
    |> ignore
    @host.invoke(text, [
      b,
      v(345),
      v(107),
      @host.invoke(say, [
        v("资料 + 工具 + 循环"),
        v("Material + tools + loop"),
      ]),
      v(22),
    ])
    |> ignore
    @host.invoke(path, [
      b,
      v("M345 135 H604 M345 159 H575"),
      @web.opt(c, "line"),
      v(4),
    ])
    |> ignore
    @host.invoke(arrow, [b, v(245), v(115), v(309), v(115)]) |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    model(d, v(820), v(55), v(195), v(120), @web.undef()) |> ignore
    @host.invoke(arrow, [d, v(670), v(115), v(799), v(115)]) |> ignore
    let hw : V = @host.invoke(stage, [root, v(4)])
    chip(hw, v(815), v(262), v(210), v(135)) |> ignore
    @host.invoke(path, [
      hw,
      v("M929 207 V245"),
      @web.opt(c, "compute"),
      v(2),
      v("none"),
      obj([("stroke-dasharray", v("5 5"))]),
    ])
    |> ignore
    @host.invoke(text, [
      hw,
      v(775),
      v(285),
      @host.invoke(say, [v("引擎与硬件"), v("Engine / hardware")]),
      v(18),
      @web.opt(c, "compute"),
      v("end"),
    ])
    |> ignore
    @host.invoke(text, [
      hw,
      v(775),
      v(320),
      @host.invoke(say, [
        v("执行上方的计算"),
        v("Execute the model above"),
      ]),
      v(18),
      @web.opt(c, "muted"),
      v("end"),
    ])
    |> ignore
    let out : V = @host.invoke(stage, [root, v(5)])
    browser(out, v(28), v(265), v(570), v(130), v("RESULT"), @web.undef())
    |> ignore
    @host.invoke(text, [
      out,
      v(50),
      v(340),
      @host.invoke(say, [
        v("初稿｜小李｜周四；补图｜小王｜周五"),
        v("Draft | Li | Thu; figures | Wang | Fri"),
      ]),
      v(25),
      @web.opt(c, "output"),
    ])
    |> ignore
    @host.invoke(arrow, [out, v(799), v(175), v(670), v(175)]) |> ignore
    @host.invoke(text, [
      out,
      v(733),
      v(211),
      @host.invoke(say, [v("返回表格"), v("Return table")]),
      v(18),
      @web.opt(c, "output"),
      v("middle"),
    ])
    |> ignore
    @host.invoke(arrow, [out, v(490), v(218), v(490), v(250)]) |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(
          @host.sequence([
            v("model-application-compute"),
            v("request-through-factory"),
            v("platform-location"),
          ]),
          "includes",
          [scene],
        ),
      ),
    ) {
    let early : V = v(
      @web.call(@host.sequence([v("model-application-compute")]), "includes", [
        scene,
      ]),
    )
    let a : V = @host.invoke(stage, [root, v(1)])
    browser(
      a,
      v(35),
      v(105),
      v(270),
      v(195),
      @host.invoke(say, [v("应用工作区"), v("APPLICATION")]),
      @web.undef(),
    )
    |> ignore
    @host.invoke(rect, [a, v(55), v(158), v(230), v(43), v("#fff1d2")])
    |> ignore
    @host.invoke(text, [
      a,
      v(67),
      v(185),
      @host.invoke(say, [v("任务与资料"), v("Task and material")]),
      v(21),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(59),
      v(235),
      @host.invoke(say, [
        if truthy(early) {
          v("收集要求 · 显示结果")
        } else {
          v("编辑器 · 文档 · 工具")
        },
        if truthy(early) {
          v("Gather input · display output")
        } else {
          v("Editor · documents · tools")
        },
      ]),
      v(19),
      @web.opt(c, "muted"),
    ])
    |> ignore
    @host.invoke(path, [a, v("M58 252 h190 M58 269 h145"), v("#cbd5e1"), v(4)])
    |> ignore
    @host.invoke(card_label, [
      a,
      v(170),
      v(354),
      @host.invoke(say, [
        if truthy(early) {
          v("你操作的应用")
        } else {
          v("应用 / Harness")
        },
        if truthy(early) {
          v("The app you use")
        } else {
          v("Application / harness")
        },
      ]),
    ])
    |> ignore
    if truthy(
        v(
          @web.call(@host.sequence([v("platform-location")]), "includes", [
            scene,
          ]),
        ),
      ) {
      let b : V = @host.invoke(stage, [root, v(2)])
      @host.invoke(rect, [
        b,
        v(400),
        v(115),
        v(300),
        v(190),
        v("#e3f2eb"),
        v("#62aa8e"),
        v(6),
      ])
      |> ignore
      @host.invoke(text, [
        b,
        v(550),
        v(168),
        v("LunaNexa"),
        v(36),
        @web.opt(c, "output"),
        v("middle"),
        v(750),
      ])
      |> ignore
      @host.invoke(text, [
        b,
        v(550),
        v(218),
        @host.invoke(say, [
          v("模型访问 · 服务路由"),
          v("Model access · routing"),
        ]),
        v(21),
        @web.opt(c, "ink"),
        v("middle"),
      ])
      |> ignore
      @host.invoke(text, [
        b,
        v(550),
        v(250),
        @host.invoke(say, [v("计算资源管理"), v("Compute resources")]),
        v(21),
        @web.opt(c, "ink"),
        v("middle"),
      ])
      |> ignore
      @host.invoke(arrow, [b, v(320), v(200), v(382), v(200)]) |> ignore
      let d : V = @host.invoke(stage, [root, v(3)])
      rack(d, v(830), v(84), v(135), v(220), v("GPU / KUBERNETES")) |> ignore
      @host.invoke(arrow, [d, v(718), v(200), v(807), v(200)]) |> ignore
      return v(true)
    }
    let b : V = @host.invoke(stage, [root, v(2)])
    model(b, v(430), v(124), v(205), v(140), @web.undef()) |> ignore
    @host.invoke(card_label, [
      b,
      v(550),
      v(354),
      @host.invoke(say, [v("模型"), v("Model")]),
      @host.invoke(say, [
        if truthy(early) {
          v("收到文字，生成后续")
        } else {
          v("参数 + 本次上下文")
        },
        if truthy(early) {
          v("Receive text, generate continuation")
        } else {
          v("Parameters + context")
        },
      ]),
    ])
    |> ignore
    @host.invoke(arrow, [b, v(322), v(200), v(415), v(200)]) |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    rack(
      d,
      v(845),
      v(78),
      v(145),
      v(238),
      @host.invoke(say, [
        if truthy(early) {
          v("运行模型的机器")
        } else {
          v("推理引擎 / GPU")
        },
        if truthy(early) {
          v("Machine running the model")
        } else {
          v("ENGINE / GPU")
        },
      ]),
    )
    |> ignore
    @host.invoke(arrow, [d, v(704), v(200), v(823), v(200)]) |> ignore
    @host.invoke(card_label, [
      d,
      v(920),
      v(385),
      @host.invoke(say, [v("执行数字运算"), v("Execute arithmetic")]),
    ])
    |> ignore
    if truthy(
        v(
          @web.call(
            @host.sequence([v("request-through-factory")]),
            "includes",
            [scene],
          ),
        ),
      ) {
      let out : V = @host.invoke(stage, [root, v(4)])
      @host.invoke(path, [
        out,
        v("M920 326 V400 H170 V335"),
        @web.opt(c, "output"),
        v(2),
      ])
      |> ignore
      @host.invoke(arrow, [out, v(170), v(335), v(170), v(310)]) |> ignore
    }
    return v(true)
  }
  if truthy(
      v(@web.call(@host.sequence([v("token-pieces")]), "includes", [scene])),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(text, [
      a,
      v(50),
      v(46),
      @host.invoke(say, [v("原始文字"), v("SOURCE TEXT")]),
      v(16),
      @web.opt(c, "muted"),
      v("start"),
      v(650),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(50),
      v(118),
      v("raincoat"),
      v(62),
      @web.opt(c, "ink"),
      v("start"),
      v(600),
    ])
    |> ignore
    @host.invoke(path, [a, v("M52 142 H358"), @web.opt(c, "line"), v(2)])
    |> ignore
    @web.call(@host.sequence([v("rain"), v("coat")]), "forEach", [
      v((part : V, i : V) => {
        let g : V = @host.invoke(stage, [root, @host.combine(i, v(2))])
        let x : V = @host.combine(v(460), v(number(i) * number(v(285))))
        @host.invoke(rect, [
          g,
          x,
          v(68),
          v(220),
          v(80),
          if truthy(i) {
            v("#ece5f7")
          } else {
            v("#fff0ce")
          },
          v("none"),
          v(6),
        ])
        |> ignore
        @host.invoke(text, [
          g,
          @host.combine(x, v(110)),
          v(120),
          part,
          v(39),
          if truthy(i) {
            @web.opt(c, "model")
          } else {
            v("#996a15")
          },
          v("middle"),
          v(600),
        ])
        |> ignore
        @host.invoke(text, [
          g,
          @host.combine(x, v(110)),
          v(193),
          @host.combine(
            @host.invoke(say, [v("编号 "), v("ID ")]),
            if truthy(i) {
              v("B")
            } else {
              v("A")
            },
          ),
          v(22),
          @web.opt(c, "muted"),
          v("middle"),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    let d : V = @host.invoke(stage, [root, v(4)])
    @web.call(
      @host.sequence([
        @host.sequence([v(-number(v(0.2))), v(0.5), v(0.1), v(-number(v(0.4)))]),
        @host.sequence([v(0.7), v(-number(v(0.1))), v(0.3), v(0.2)]),
      ]),
      "forEach",
      [
        v((values : V, row : V) => {
          let x : V = @host.combine(v(460), v(number(row) * number(v(285))))
          @host.invoke(arrow, [
            d,
            @host.combine(x, v(110)),
            v(210),
            @host.combine(x, v(110)),
            v(257),
          ])
          |> ignore
          @web.call(values, "forEach", [
            v((v_value : V, k : V) => {
              @host.invoke(rect, [
                d,
                @host.combine(x, v(number(k) * number(v(55)))),
                v(279),
                v(49),
                v(62),
                if truthy(v(number(v_value) < number(v(0)))) {
                  v("#e5d2df")
                } else {
                  v("#c8dde8")
                },
                v("none"),
                v(2),
              ])
              |> ignore
              @host.invoke(text, [
                d,
                @host.combine(
                  @host.combine(x, v(number(k) * number(v(55)))),
                  v(24),
                ),
                v(317),
                @web.call(v_value, "toFixed", [v(1)]),
                v(18),
                @web.opt(c, "ink"),
                v("middle"),
              ])
              |> ignore
              @web.undef()
            }),
          ])
          |> ignore
          @web.undef()
        }),
      ],
    )
    |> ignore
    @host.invoke(text, [
      d,
      v(720),
      v(391),
      @host.invoke(say, [
        v("一串数值（向量）参与模型运算。"),
        v("A list of numbers (a vector) enters computation."),
      ]),
      v(23),
      @web.opt(c, "model"),
      v("middle"),
    ])
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("next-token-probabilities")]), "includes", [
          scene,
        ]),
      ),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(text, [
      a,
      v(34),
      v(53),
      @host.invoke(say, [v("当前序列"), v("CURRENT SEQUENCE")]),
      v(16),
      @web.opt(c, "muted"),
      v("start"),
      v(650),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(34),
      v(120),
      v("The sky is"),
      v(44),
      @web.opt(c, "ink"),
      v("start"),
      v(600),
    ])
    |> ignore
    model(a, v(80), v(230), v(200), v(115), @web.undef()) |> ignore
    @host.invoke(arrow, [a, v(190), v(140), v(190), v(197)]) |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    @host.invoke(head, [
      b,
      v(450),
      v(45),
      v(2),
      @host.invoke(say, [
        v("下一 Token 的分布"),
        v("Next-token distribution"),
      ]),
    ])
    |> ignore
    let bars : V = @host.sequence([])
    let labels : V = @host.sequence([])
    @web.call(@host.sequence([v("blue"), v("gray"), v("dark")]), "forEach", [
      v((name : V, i : V) => {
        let y : V = @host.combine(v(85), v(number(i) * number(v(77))))
        @host.invoke(text, [
          b,
          v(450),
          @host.combine(y, v(29)),
          @host.invoke(say, [
            @host.combine(
              name,
              @host.lookup(
                @host.sequence([v("（蓝）"), v("（灰）"), v("（暗）")]),
                i,
              ),
            ),
            name,
          ]),
          v(23),
        ])
        |> ignore
        @host.invoke(rect, [
          b,
          v(585),
          y,
          v(400),
          v(42),
          v("#edf0f7"),
          v("none"),
          v(3),
        ])
        |> ignore
        @web.call(bars, "push", [
          @host.invoke(rect, [
            b,
            v(585),
            y,
            v(
              number(@host.lookup(@host.sequence([v(0.6), v(0.3), v(0.1)]), i)) *
              number(v(400)),
            ),
            v(42),
            @host.lookup(
              @host.sequence([
                @web.opt(c, "compute"),
                @web.opt(c, "model"),
                @web.opt(c, "data"),
              ]),
              i,
            ),
            v("none"),
            v(3),
            obj([("class", v("lv-bar"))]),
          ]),
        ])
        |> ignore
        @web.call(labels, "push", [
          @host.invoke(text, [
            b,
            v(1008),
            @host.combine(y, v(29)),
            @host.lookup(@host.sequence([v("60%"), v("30%"), v("10%")]), i),
            v(24),
          ]),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    @host.invoke(arrow, [b, v(330), v(260), v(429), v(187)]) |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    @host.invoke(rect, [
      d,
      v(455),
      v(331),
      v(580),
      v(65),
      v("#e6f4ed"),
      v("none"),
      v(5),
    ])
    |> ignore
    let selected : V = @host.invoke(text, [
      d,
      v(478),
      v(374),
      @host.invoke(say, [v("本次追加：blue"), v("Append this time: blue")]),
      v(28),
      @web.opt(c, "output"),
      v("start"),
      v(650),
    ])
    let mut values : V = @host.invoke(probabilities, [v(1)])
    let mut sampled : V = @values.absent
    @host.put(
      root,
      "studio",
      obj([
        ("kind", v("sampling")),
        (
          "temperature",
          v((t : V) => {
            ({
              values = @host.invoke(probabilities, [t])
              values
            })
            |> ignore
            ({
              sampled = @values.absent
              sampled
            })
            |> ignore
            @web.call(bars, "forEach", [
              v((bar : V, i : V) => {
                @web.call(bar, "setAttribute", [
                  v("width"),
                  @host.invoke(@web.global("String"), [
                    v(number(@host.lookup(values, i)) * number(v(400))),
                  ]),
                ])
              }),
            ])
            |> ignore
            @web.call(labels, "forEach", [
              v((label : V, i : V) => {
                @host.put(
                  label,
                  "textContent",
                  @host.combine(
                    @web.call(
                      v(number(@host.lookup(values, i)) * number(v(100))),
                      "toFixed",
                      [v(1)],
                    ),
                    v("%"),
                  ),
                )
                |> ignore
                @web.undef()
              }),
            ])
            |> ignore
            @host.put(
              selected,
              "textContent",
              @host.invoke(say, [
                v("待抽样：按当前概率选择"),
                v("Ready: sample from current probabilities"),
              ]),
            )
            |> ignore
            @web.undef()
          }),
        ),
        (
          "sample",
          v(() => {
            let result : V = @host.lookup(
              @host.sequence([v("blue"), v("gray"), v("dark")]),
              @host.invoke(choose, [
                values,
                @web.call(@web.global("Math"), "random", []),
              ]),
            )
            ({
              sampled = result
              sampled
            })
            |> ignore
            @host.put(
              selected,
              "textContent",
              @host.combine(
                @host.invoke(say, [
                  v("本次追加："),
                  v("Append this time: "),
                ]),
                result,
              ),
            )
            |> ignore
            return result
          }),
        ),
        (
          "stage",
          v((step : V) => {
            if truthy(
                @host.then_value(v(same(step, v(3))), () => v(!truthy(sampled))),
              ) {
              @web.call(@web.get(root, "studio"), "sample", []) |> ignore
            }
            @web.undef()
          }),
        ),
        (
          "explain",
          v((step : V) => {
            if truthy(v(same(step, v(2)))) {
              return @host.invoke(say, [
                v(
                  "当前候选被选中的比例：blue " +
                  string(
                    @web.call(
                      v(number(@host.lookup(values, v(0))) * number(v(100))),
                      "toFixed",
                      [v(1)],
                    ),
                  ) +
                  "%、gray " +
                  string(
                    @web.call(
                      v(number(@host.lookup(values, v(1))) * number(v(100))),
                      "toFixed",
                      [v(1)],
                    ),
                  ) +
                  "%、dark " +
                  string(
                    @web.call(
                      v(number(@host.lookup(values, v(2))) * number(v(100))),
                      "toFixed",
                      [v(1)],
                    ),
                  ) +
                  "%；合计 100%（显示值经过四舍五入）。",
                ),
                v(
                  "Current selection probabilities: blue " +
                  string(
                    @web.call(
                      v(number(@host.lookup(values, v(0))) * number(v(100))),
                      "toFixed",
                      [v(1)],
                    ),
                  ) +
                  "%, gray " +
                  string(
                    @web.call(
                      v(number(@host.lookup(values, v(1))) * number(v(100))),
                      "toFixed",
                      [v(1)],
                    ),
                  ) +
                  "%, dark " +
                  string(
                    @web.call(
                      v(number(@host.lookup(values, v(2))) * number(v(100))),
                      "toFixed",
                      [v(1)],
                    ),
                  ) +
                  "%; total 100% before rounding.",
                ),
              ])
            }
            if truthy(@host.then_value(v(same(step, v(3))), () => sampled)) {
              return @host.invoke(say, [
                v(
                  "这次抽到 " +
                  string(sampled) +
                  "。抽样按当前概率进行；再抽一次可能不同。温度越低越集中，越高越分散。",
                ),
                v(
                  "This draw selected " +
                  string(sampled) +
                  ". Sampling uses the current probabilities; another draw can differ. Lower temperature concentrates them, higher temperature flattens them.",
                ),
              ])
            }
            return @values.absent
          }),
        ),
      ]),
    )
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("autoregressive-feedback")]), "includes", [
          scene,
        ]),
      ),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(text, [
      a,
      v(50),
      v(48),
      @host.invoke(say, [v("已经生成的序列"), v("SEQUENCE SO FAR")]),
      v(16),
      @web.opt(c, "muted"),
      v("start"),
      v(650),
    ])
    |> ignore
    @web.call(@host.sequence([v("The"), v("sky"), v("is")]), "forEach", [
      v((word : V, i : V) => {
        @host.invoke(rect, [
          a,
          @host.combine(v(50), v(number(i) * number(v(135)))),
          v(83),
          v(120),
          v(65),
          v("#edf1f6"),
        ])
        |> ignore
        @host.invoke(text, [
          a,
          @host.combine(v(110), v(number(i) * number(v(135)))),
          v(126),
          word,
          v(29),
          @web.opt(c, "ink"),
          v("middle"),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    model(b, v(470), v(212), v(190), v(120), @web.undef()) |> ignore
    @host.invoke(arrow, [b, v(245), v(165), v(453), v(255)]) |> ignore
    @host.invoke(text, [
      b,
      v(550),
      v(380),
      @host.invoke(say, [v("计算下一步"), v("Compute the next step")]),
      v(21),
      @web.opt(c, "model"),
      v("middle"),
    ])
    |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    @host.invoke(rect, [d, v(850), v(230), v(160), v(70), v("#e6f3ed")])
    |> ignore
    @host.invoke(text, [
      d,
      v(930),
      v(277),
      v("blue"),
      v(37),
      @web.opt(c, "output"),
      v("middle"),
      v(650),
    ])
    |> ignore
    @host.invoke(arrow, [d, v(735), v(267), v(828), v(267)]) |> ignore
    let e : V = @host.invoke(stage, [root, v(4)])
    @host.invoke(rect, [e, v(455), v(83), v(150), v(65), v("#dceee8")])
    |> ignore
    @host.invoke(text, [
      e,
      v(530),
      v(126),
      v("blue"),
      v(29),
      @web.opt(c, "output"),
      v("middle"),
    ])
    |> ignore
    @host.invoke(path, [
      e,
      v("M930 217 V45 H530 V72"),
      @web.opt(c, "output"),
      v(3),
    ])
    |> ignore
    @host.invoke(path, [
      e,
      v("M930 217 V45 H530 V72"),
      @web.opt(c, "output"),
      v(5),
      v("none"),
      obj([("pathLength", v(100)), ("class", v("lv-signal"))]),
    ])
    |> ignore
    @host.invoke(text, [
      e,
      v(785),
      v(28),
      @host.invoke(say, [
        v("追加，再算下一步"),
        v("Append, then compute again"),
      ]),
      v(21),
      @web.opt(c, "output"),
      v("middle"),
    ])
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("attention-context")]), "includes", [scene]),
      ),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(text, [
      a,
      v(20),
      v(28),
      @host.invoke(say, [
        v("前文：我买了自行车。周末下雨，想骑它。"),
        v("Context: I bought a bicycle. It may rain; I want to ride it."),
      ]),
      v(23),
      @web.opt(c, "ink"),
      v("start"),
      v(600),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(20),
      v(64),
      @host.invoke(say, [
        v(
          "模型把位置的信息写成数值列表；下面只取两组示意。",
        ),
        v(
          "Positions have numerical representations; two toy value lists are shown.",
        ),
      ]),
      v(20),
      @web.opt(c, "muted"),
    ])
    |> ignore
    @web.call(
      @host.sequence([
        @host.sequence([
          @host.invoke(say, [v("自行车的信息"), v("Bicycle value")]),
          v("[1, 0]"),
        ]),
        @host.sequence([
          @host.invoke(say, [v("天气的信息"), v("Weather value")]),
          v("[0, 1]"),
        ]),
      ]),
      "forEach",
      [
        v((row : V, i : V) => {
          doc(
            a,
            v(25),
            @host.combine(v(100), v(number(i) * number(v(150)))),
            v(280),
            v(123),
            @host.lookup(row, v(0)),
            @host.sequence([@host.lookup(row, v(1))]),
            @web.undef(),
          )
          |> ignore
          @web.undef()
        }),
      ],
    )
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    let weights : V = @host.sequence([v(0.8), v(0.2)])
    let weight_labels : V = @host.sequence([])
    let bars : V = @host.sequence([])
    @web.call(weights, "forEach", [
      v((w : V, i : V) => {
        @host.invoke(arrow, [
          b,
          v(318),
          @host.combine(v(165), v(number(i) * number(v(150)))),
          v(478),
          @host.combine(v(165), v(number(i) * number(v(150)))),
        ])
        |> ignore
        @web.call(weight_labels, "push", [
          @host.invoke(text, [
            b,
            v(405),
            @host.combine(v(131), v(number(i) * number(v(150)))),
            v(string(v(number(w) * number(v(100)))) + "%"),
            v(32),
            @web.opt(c, "model"),
            v("middle"),
            v(700),
          ]),
        ])
        |> ignore
        @host.invoke(rect, [
          b,
          v(350),
          @host.combine(v(197), v(number(i) * number(v(150)))),
          v(115),
          v(13),
          v("#ede7f5"),
          v("none"),
          v(2),
        ])
        |> ignore
        @web.call(bars, "push", [
          @host.invoke(rect, [
            b,
            v(350),
            @host.combine(v(197), v(number(i) * number(v(150)))),
            v(number(v(115)) * number(w)),
            v(13),
            @web.opt(c, "model"),
            v("none"),
            v(2),
          ]),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    browser(
      d,
      v(505),
      v(100),
      v(570),
      v(270),
      @host.invoke(say, [
        v("先分别乘，再逐项相加"),
        v("MULTIPLY EACH, THEN ADD ENTRIES"),
      ]),
      @web.undef(),
    )
    |> ignore
    let products : V = @host.sequence([
      @host.invoke(text, [d, v(525), v(176), v(""), v(25), @web.opt(c, "model")]),
      @host.invoke(text, [
        d,
        v(525),
        v(228),
        v(""),
        v(25),
        @web.opt(c, "compute"),
      ]),
    ])
    @host.invoke(path, [d, v("M525 249 H1053"), @web.opt(c, "line"), v(1)])
    |> ignore
    let result : V = @host.invoke(text, [
      d,
      v(525),
      v(291),
      v(""),
      v(31),
      @web.opt(c, "output"),
      v("start"),
      v(650),
    ])
    @host.invoke(text, [
      d,
      v(525),
      v(337),
      @host.invoke(say, [
        v("加权后的信息 → 继续计算下一 Token"),
        v("Combined values → next-token computation"),
      ]),
      v(21),
      @web.opt(c, "muted"),
    ])
    |> ignore
    let paint : V = v((p : V) => {
      let v_value : V = @host.invoke(weighted_mix, [
        weights,
        @host.sequence([
          @host.sequence([v(1), v(0)]),
          @host.sequence([v(0), v(1)]),
        ]),
      ])
      @host.put(
        @host.lookup(products, v(0)),
        "textContent",
        v(
          string(@web.call(@host.lookup(weights, v(0)), "toFixed", [v(1)])) +
          " × [1, 0] = [" +
          string(@web.call(@host.lookup(weights, v(0)), "toFixed", [v(1)])) +
          ", 0]",
        ),
      )
      |> ignore
      @host.put(
        @host.lookup(products, v(1)),
        "textContent",
        v(
          string(@web.call(@host.lookup(weights, v(1)), "toFixed", [v(1)])) +
          " × [0, 1] = [0, " +
          string(@web.call(@host.lookup(weights, v(1)), "toFixed", [v(1)])) +
          "]",
        ),
      )
      |> ignore
      @web.call(@host.lookup(products, v(0)), "setAttribute", [
        v("opacity"),
        if truthy(v(number(p) < number(v(0.12)))) {
          v(0.15)
        } else {
          v(1)
        },
      ])
      |> ignore
      @web.call(@host.lookup(products, v(1)), "setAttribute", [
        v("opacity"),
        if truthy(v(number(p) < number(v(0.4)))) {
          v(0.15)
        } else {
          v(1)
        },
      ])
      |> ignore
      @host.put(
        result,
        "textContent",
        v(
          "[" +
          string(@web.call(@host.lookup(v_value, v(0)), "toFixed", [v(2)])) +
          ", " +
          string(@web.call(@host.lookup(v_value, v(1)), "toFixed", [v(2)])) +
          "]",
        ),
      )
      |> ignore
      @web.call(result, "setAttribute", [
        v("opacity"),
        if truthy(v(number(p) < number(v(0.75)))) {
          v(0.15)
        } else {
          v(1)
        },
      ])
      |> ignore
      @web.call(weight_labels, "forEach", [
        v((t : V, i : V) => {
          @host.put(
            t,
            "textContent",
            v(
              string(
                @web.call(@web.global("Math"), "round", [
                  v(number(@host.lookup(weights, i)) * number(v(100))),
                ]),
              ) +
              "%",
            ),
          )
          |> ignore
          @web.call(@host.lookup(bars, i), "setAttribute", [
            v("width"),
            v(number(v(115)) * number(@host.lookup(weights, i))),
          ])
          |> ignore
          @web.undef()
        }),
      ])
      |> ignore
      @web.undef()
    })
    @host.put(
      root,
      "studio",
      obj([
        ("kind", v("attention")),
        (
          "toggle",
          v(() => {
            @web.call(weights, "reverse", []) |> ignore
            @host.invoke(paint, [v(1)]) |> ignore
            @web.undef()
          }),
        ),
        (
          "progress",
          v((step : V, p : V) => {
            if truthy(v(same(step, v(3)))) {
              @host.invoke(paint, [p]) |> ignore
            }
            @web.undef()
          }),
        ),
        (
          "reset",
          v(() => {
            @host.put(weights, string(v(0)), v(0.8)) |> ignore
            @host.put(weights, string(v(1)), v(0.2)) |> ignore
            @host.invoke(paint, [v(1)]) |> ignore
            @web.undef()
          }),
        ),
      ]),
    )
    |> ignore
    @host.invoke(paint, [v(1)]) |> ignore
    return v(true)
  }
  if truthy(
      v(@web.call(@host.sequence([v("training-update")]), "includes", [scene])),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    let left : V = v(72)
    let top : V = v(60)
    let width : V = v(530)
    let height : V = v(285)
    @host.invoke(path, [
      a,
      v(
        "M" +
        string(left) +
        " " +
        string(top) +
        " V" +
        string(@host.combine(top, height)) +
        " H" +
        string(@host.combine(left, width)),
      ),
      @web.opt(c, "line"),
      v(2),
    ])
    |> ignore
    @web.call(@host.sequence([v(1), v(2), v(3)]), "forEach", [
      v((x : V) => {
        @host.invoke(text, [
          a,
          @host.combine(left, v(number(x) * number(v(145)))),
          @host.combine(@host.combine(top, height), v(31)),
          @host.invoke(@web.global("String"), [x]),
          v(18),
          @web.opt(c, "muted"),
          v("middle"),
        ])
        |> ignore
        @host.invoke(circle, [
          a,
          @host.combine(left, v(number(x) * number(v(145)))),
          v(
            number(@host.combine(top, height)) -
            number(v(number(v(number(v(2)) * number(x))) * number(v(40)))),
          ),
          v(7),
          @web.opt(c, "data"),
        ])
        |> ignore
        @host.invoke(text, [
          a,
          @host.combine(
            @host.combine(left, v(number(x) * number(v(145)))),
            v(12),
          ),
          v(
            number(
              v(
                number(@host.combine(top, height)) -
                number(v(number(v(number(v(2)) * number(x))) * number(v(40)))),
              ),
            ) -
            number(v(12)),
          ),
          v(string(v(number(x) * number(v(2))))),
          v(20),
          @web.opt(c, "data"),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    @web.call(@host.sequence([v(0), v(2), v(4), v(6)]), "forEach", [
      v((y : V) => {
        @host.invoke(text, [
          a,
          v(58),
          @host.combine(
            v(
              number(@host.combine(top, height)) -
              number(v(number(y) * number(v(40)))),
            ),
            v(5),
          ),
          @host.invoke(@web.global("String"), [y]),
          v(17),
          @web.opt(c, "muted"),
          v("end"),
        ])
      }),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(72),
      v(29),
      @host.invoke(say, [
        v("总价 y（元）；黄点 = 已知目标"),
        v("Total y; gold points = known targets"),
      ]),
      v(21),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(450),
      v(409),
      @host.invoke(say, [v("件数 x"), v("Quantity x")]),
      v(22),
      @web.opt(c, "muted"),
    ])
    |> ignore
    let fitted : V = @host.invoke(path, [
      a,
      v(""),
      @web.opt(c, "model"),
      v(5),
      v("none"),
      obj([("class", v("st-fit-line")), ("pathLength", v(100))]),
    ])
    let b : V = @host.invoke(stage, [root, v(2)])
    let residuals : V = @web.call(@host.sequence([v(1), v(2), v(3)]), "map", [
      v((x : V) => {
        @host.invoke(path, [
          b,
          v(
            "M" +
            string(@host.combine(left, v(number(x) * number(v(145))))) +
            " " +
            string(
              v(
                number(@host.combine(top, height)) -
                number(v(number(v(number(v(0.5)) * number(x))) * number(v(40)))),
              ),
            ) +
            " V" +
            string(
              v(
                number(@host.combine(top, height)) -
                number(v(number(v(number(v(2)) * number(x))) * number(v(40)))),
              ),
            ),
          ),
          @web.opt(c, "red"),
          v(2),
          v("none"),
          obj([("stroke-dasharray", v("5 5")), ("data-draw", v("true"))]),
        ])
      }),
    ])
    @host.invoke(text, [
      b,
      v(675),
      v(213),
      @host.invoke(say, [
        v("红线 = 预测与目标的差距"),
        v("Red lines = prediction errors"),
      ]),
      v(22),
      @web.opt(c, "red"),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(675),
      v(249),
      @host.invoke(say, [
        v("误差平方后取平均"),
        v("Average the squared errors"),
      ]),
      v(22),
      @web.opt(c, "ink"),
    ])
    |> ignore
    let error_formula : V = @host.invoke(text, [
      b,
      v(675),
      v(284),
      v("(1.5² + 3² + 4.5²) ÷ 3"),
      v(22),
      @web.opt(c, "muted"),
    ])
    let loss : V = @host.invoke(text, [
      b,
      v(675),
      v(324),
      @host.combine(
        @host.invoke(say, [v("平均平方误差 = "), v("MSE = ")]),
        v("10.50"),
      ),
      v(26),
      @web.opt(c, "ink"),
    ])
    let weight : V = @host.invoke(text, [
      a,
      v(675),
      v(79),
      @host.combine(
        @host.invoke(say, [v("单价 w = "), v("Unit price w = ")]),
        v("0.50"),
      ),
      v(35),
      @web.opt(c, "model"),
      v("start"),
      v(700),
    ])
    @host.invoke(text, [
      a,
      v(675),
      v(123),
      @host.invoke(say, [
        v("总价 = 件数 × 单价"),
        v("Total = quantity × unit price"),
      ]),
      v(24),
      @web.opt(c, "muted"),
    ])
    |> ignore
    let predictions : V = @host.invoke(text, [
      a,
      v(675),
      v(165),
      v(""),
      v(22),
      @web.opt(c, "model"),
    ])
    let mut w : V = v(0.5)
    let update_group : V = @host.invoke(stage, [root, v(3)])
    let update_text : V = @host.invoke(text, [
      update_group,
      v(675),
      v(382),
      v(""),
      v(24),
      @web.opt(c, "model"),
    ])
    let mut from_value : V = v(0.5)
    let mut updates : V = v(0)
    let paint : V = v((current : V) => {
      @host.put(
        weight,
        "textContent",
        @host.combine(
          @host.invoke(say, [v("单价 w = "), v("Unit price w = ")]),
          @web.call(current, "toFixed", [v(2)]),
        ),
      )
      |> ignore
      @host.put(
        loss,
        "textContent",
        @host.combine(
          @host.invoke(say, [v("平均平方误差 = "), v("MSE = ")]),
          @web.call(
            @web.opt(@host.invoke(training_step, [current]), "loss"),
            "toFixed",
            [v(2)],
          ),
        ),
      )
      |> ignore
      @host.put(
        error_formula,
        "textContent",
        @host.combine(
          @host.combine(
            v("("),
            @web.call(
              @web.call(@host.sequence([v(1), v(2), v(3)]), "map", [
                v((x : V) => {
                  @host.combine(
                    @web.call(
                      v(
                        number(v(number(v(2)) * number(x))) -
                        number(v(number(current) * number(x))),
                      ),
                      "toFixed",
                      [v(2)],
                    ),
                    v("²"),
                  )
                }),
              ]),
              "join",
              [v(" + ")],
            ),
          ),
          v(") ÷ 3"),
        ),
      )
      |> ignore
      @host.put(
        predictions,
        "textContent",
        @host.combine(
          @host.invoke(say, [v("预测："), v("Predictions: ")]),
          @web.call(
            @web.call(@host.sequence([v(1), v(2), v(3)]), "map", [
              v((x : V) => {
                @web.call(v(number(current) * number(x)), "toFixed", [v(2)])
              }),
            ]),
            "join",
            [v(" / ")],
          ),
        ),
      )
      |> ignore
      @host.put(
        update_text,
        "textContent",
        v(
          string(@web.call(from_value, "toFixed", [v(2)])) +
          " + " +
          string(
            @web.call(v(number(current) - number(from_value)), "toFixed", [v(2)]),
          ) +
          " = " +
          string(@web.call(current, "toFixed", [v(2)])),
        ),
      )
      |> ignore
      @web.call(fitted, "setAttribute", [
        v("d"),
        v(
          "M" +
          string(left) +
          " " +
          string(@host.combine(top, height)) +
          " L" +
          string(@host.combine(left, v(435))) +
          " " +
          string(
            v(
              number(@host.combine(top, height)) -
              number(
                v(number(v(number(current) * number(v(3)))) * number(v(40))),
              ),
            ),
          ),
        ),
      ])
      |> ignore
      @web.call(residuals, "forEach", [
        v((r : V, i : V) => {
          @web.call(r, "setAttribute", [
            v("d"),
            v(
              "M" +
              string(
                @host.combine(
                  left,
                  v(number(@host.combine(i, v(1))) * number(v(145))),
                ),
              ) +
              " " +
              string(
                v(
                  number(@host.combine(top, height)) -
                  number(
                    v(
                      number(
                        v(number(current) * number(@host.combine(i, v(1)))),
                      ) *
                      number(v(40)),
                    ),
                  ),
                ),
              ) +
              " V" +
              string(
                v(
                  number(@host.combine(top, height)) -
                  number(
                    v(
                      number(v(number(v(2)) * number(@host.combine(i, v(1))))) *
                      number(v(40)),
                    ),
                  ),
                ),
              ),
            ),
          ])
        }),
      ])
      |> ignore
      @web.undef()
    })
    @host.put(
      root,
      "studio",
      obj([
        ("kind", v("training")),
        (
          "train",
          v(() => {
            ({
              from_value = w
              from_value
            })
            |> ignore
            ({
              w = @web.opt(@host.invoke(training_step, [w]), "next")
              w
            })
            |> ignore
            ({
              let prior = updates
              ({
                updates = @host.combine(updates, v(1))
                updates
              })
              |> ignore
              prior
            })
            |> ignore
            @host.invoke(paint, [w]) |> ignore
            @web.undef()
          }),
        ),
        (
          "reset",
          v(() => {
            ({
              from_value = v(0.5)
              from_value
            })
            |> ignore
            ({
              w = v(0.5)
              w
            })
            |> ignore
            ({
              updates = v(0)
              updates
            })
            |> ignore
            @host.invoke(paint, [w]) |> ignore
            @web.undef()
          }),
        ),
        (
          "stage",
          v((step : V) => {
            if truthy(
                @host.then_value(v(same(step, v(3))), () => v(same(w, v(0.5)))),
              ) {
              @web.call(@web.get(root, "studio"), "train", []) |> ignore
            }
            @web.undef()
          }),
        ),
        (
          "progress",
          v((step : V, p : V) => {
            if truthy(v(same(step, v(3)))) {
              @host.invoke(paint, [
                @host.combine(
                  from_value,
                  v(number(v(number(w) - number(from_value))) * number(p)),
                ),
              ])
              |> ignore
            }
            @web.undef()
          }),
        ),
        (
          "explain",
          v((step : V) => {
            return if truthy(
                @host.then_value(v(same(step, v(3))), () => {
                  v(number(updates) > number(v(1)))
                }),
              ) {
              @host.invoke(say, [
                v(
                  "继续调整单价：w = " +
                  string(@web.call(w, "toFixed", [v(2)])) +
                  "，平均平方误差约 " +
                  string(
                    @web.call(
                      @web.opt(@host.invoke(training_step, [w]), "loss"),
                      "toFixed",
                      [v(2)],
                    ),
                  ) +
                  "。",
                ),
                v(
                  "Continue adjusting unit price: w = " +
                  string(@web.call(w, "toFixed", [v(2)])) +
                  ", mean squared error ≈ " +
                  string(
                    @web.call(
                      @web.opt(@host.invoke(training_step, [w]), "loss"),
                      "toFixed",
                      [v(2)],
                    ),
                  ) +
                  ".",
                ),
              ])
            } else {
              @values.absent
            }
          }),
        ),
      ]),
    )
    |> ignore
    @web.call(@web.opt(root, "studio"), "reset", []) |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("training-vs-inference")]), "includes", [
          scene,
        ]),
      ),
    ) {
    @web.call(@host.sequence([v(0), v(1)]), "forEach", [
      v((i : V) => {
        let g : V = @host.invoke(stage, [root, @host.combine(i, v(1))])
        let x : V = @host.combine(v(35), v(number(i) * number(v(555))))
        @host.invoke(head, [
          g,
          x,
          v(25),
          @host.combine(i, v(1)),
          @host.invoke(say, [
            if truthy(i) {
              v("推理：用学到的参数")
            } else {
              v("训练：参数会变化")
            },
            if truthy(i) {
              v("Inference: use learned weights")
            } else {
              v("Training: change weights")
            },
          ]),
        ])
        |> ignore
        doc(
          g,
          @host.combine(x, v(5)),
          v(87),
          v(130),
          v(170),
          @host.invoke(say, [v("数据"), v("DATA")]),
          @host.sequence([
            @host.invoke(say, [
              if truthy(i) {
                v("当前问题")
              } else {
                v("许多例子")
              },
              if truthy(i) {
                v("New input")
              } else {
                v("Examples")
              },
            ]),
          ]),
          @web.undef(),
        )
        |> ignore
        model(g, @host.combine(x, v(210)), v(122), v(170), v(120), @web.undef())
        |> ignore
        @host.invoke(arrow, [
          g,
          @host.combine(x, v(145)),
          v(172),
          @host.combine(x, v(196)),
          v(172),
        ])
        |> ignore
        if truthy(v(!truthy(i))) {
          @host.invoke(path, [
            g,
            v(
              "M" +
              string(@host.combine(x, v(390))) +
              " 260 V335 H" +
              string(@host.combine(x, v(280))) +
              " V282",
            ),
            @web.opt(c, "model"),
            v(3),
          ])
          |> ignore
          @host.invoke(text, [
            g,
            @host.combine(x, v(260)),
            v(375),
            @host.invoke(say, [
              v("比较后回传，更新参数"),
              v("Compare, feed back, update"),
            ]),
            v(21),
            @web.opt(c, "model"),
            v("middle"),
          ])
          |> ignore
        } else {
          @host.invoke(arrow, [
            g,
            @host.combine(x, v(414)),
            v(180),
            @host.combine(x, v(470)),
            v(180),
          ])
          |> ignore
          @host.invoke(text, [
            g,
            @host.combine(x, v(465)),
            v(245),
            @host.invoke(say, [v("结果"), v("Output")]),
            v(24),
            @web.opt(c, "output"),
            v("middle"),
          ])
          |> ignore
          @host.invoke(text, [
            g,
            @host.combine(x, v(260)),
            v(375),
            @host.invoke(say, [
              v("输入变，参数保持这一版本"),
              v("New input, same model version"),
            ]),
            v(21),
            @web.opt(c, "output"),
            v("middle"),
          ])
          |> ignore
        }
        @web.undef()
      }),
    ])
    |> ignore
    return v(true)
  }
  if truthy(
      v(@web.call(@host.sequence([v("meeting-workflow")]), "includes", [scene])),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    browser(
      a,
      v(20),
      v(72),
      v(245),
      v(237),
      @host.invoke(say, [v("会议录音"), v("MEETING AUDIO")]),
      @web.undef(),
    )
    |> ignore
    waveform(a, v(40), v(185), v(205), v(80), @web.undef()) |> ignore
    @host.invoke(text, [
      a,
      v(40),
      v(275),
      v("00:00 — 01:24"),
      v(18),
      @web.opt(c, "muted"),
    ])
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    doc(
      b,
      v(340),
      v(72),
      v(280),
      v(237),
      @host.invoke(say, [v("转录文字"), v("TRANSCRIPT")]),
      @host.sequence([
        @host.invoke(say, [
          v("小李周四交初稿。"),
          v("Li: draft Thursday."),
        ]),
        @host.invoke(say, [
          v("小王周五补图。"),
          v("Wang: figures Friday."),
        ]),
        @host.invoke(say, [v("下周一评审。"), v("Review on Monday.")]),
      ]),
      @web.undef(),
    )
    |> ignore
    @host.invoke(arrow, [b, v(280), v(190), v(323), v(190)]) |> ignore
    @host.invoke(text, [
      b,
      v(300),
      v(350),
      @host.invoke(say, [v("语音识别"), v("Speech recognition")]),
      v(20),
      @web.opt(c, "compute"),
      v("middle"),
    ])
    |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    table(
      d,
      v(700),
      v(90),
      v(380),
      @host.sequence([
        @host.sequence([
          @host.invoke(say, [v("初稿"), v("Draft")]),
          @host.invoke(say, [v("小李"), v("Li")]),
          @host.invoke(say, [v("周四"), v("Thu")]),
        ]),
        @host.sequence([
          @host.invoke(say, [v("补图"), v("Figures")]),
          @host.invoke(say, [v("小王"), v("Wang")]),
          @host.invoke(say, [v("周五"), v("Fri")]),
        ]),
        @host.sequence([
          @host.invoke(say, [v("评审"), v("Review")]),
          @host.invoke(say, [v("未提及"), v("Absent")]),
          @host.invoke(say, [v("下周一"), v("Mon")]),
        ]),
      ]),
    )
    |> ignore
    @host.invoke(arrow, [d, v(635), v(190), v(683), v(190)]) |> ignore
    @host.invoke(text, [
      d,
      v(852),
      v(291),
      @host.invoke(say, [
        v("语言模型提取字段"),
        v("Language model extracts fields"),
      ]),
      v(20),
      @web.opt(c, "model"),
      v("middle"),
    ])
    |> ignore
    let out : V = @host.invoke(stage, [root, v(4)])
    @host.invoke(rect, [
      out,
      v(700),
      v(331),
      v(380),
      v(58),
      v("#e0efe8"),
      v("none"),
      v(4),
    ])
    |> ignore
    @host.invoke(text, [
      out,
      v(890),
      v(367),
      @host.invoke(say, [
        v("日历 / 任务系统"),
        v("Calendar / task system"),
      ]),
      v(24),
      @web.opt(c, "output"),
      v("middle"),
      v(600),
    ])
    |> ignore
    @host.invoke(arrow, [out, v(890), v(301), v(890), v(323)]) |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("prompt-worked-output")]), "includes", [
          scene,
        ]),
      ),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    if truthy(
        v(
          @web.call(@host.sequence([v("meeting-workflow")]), "includes", [scene]),
        ),
      ) {
      browser(
        a,
        v(25),
        v(86),
        v(290),
        v(220),
        @host.invoke(say, [v("会议录音"), v("MEETING AUDIO")]),
        @web.undef(),
      )
      |> ignore
      waveform(a, v(45), v(195), v(250), v(88), @web.undef()) |> ignore
      @host.invoke(text, [
        a,
        v(45),
        v(276),
        v("00:00 — 01:24"),
        v(17),
        @web.opt(c, "muted"),
      ])
      |> ignore
    } else {
      doc(
        a,
        v(25),
        v(68),
        v(335),
        v(270),
        @host.invoke(say, [v("原始会议记录"), v("MEETING NOTES")]),
        @host.sequence([
          @host.invoke(say, [
            v("小李周四交初稿。"),
            v("Li: draft Thursday."),
          ]),
          @host.invoke(say, [
            v("小王周五补图。"),
            v("Wang: figures Friday."),
          ]),
          @host.invoke(say, [v("下周一评审。"), v("Review on Monday.")]),
        ]),
        v(0),
      )
      |> ignore
    }
    let b : V = @host.invoke(stage, [root, v(2)])
    @host.invoke(arrow, [b, v(380), v(199), v(565), v(199)]) |> ignore
    @host.invoke(text, [
      b,
      v(470),
      v(158),
      @host.invoke(say, [
        if truthy(
            v(
              @web.call(@host.sequence([v("meeting-workflow")]), "includes", [
                scene,
              ]),
            ),
          ) {
          v("转录与整理")
        } else {
          v("提取字段")
        },
        if truthy(
            v(
              @web.call(@host.sequence([v("meeting-workflow")]), "includes", [
                scene,
              ]),
            ),
          ) {
          v("Transcribe + organize")
        } else {
          v("Extract fields")
        },
      ]),
      v(21),
      @web.opt(c, "model"),
      v("middle"),
    ])
    |> ignore
    table(
      b,
      v(590),
      v(93),
      v(480),
      @host.sequence([
        @host.sequence([
          @host.invoke(say, [v("初稿"), v("Draft")]),
          @host.invoke(say, [v("小李"), v("Li")]),
          @host.invoke(say, [v("周四"), v("Thu")]),
        ]),
        @host.sequence([
          @host.invoke(say, [v("补图"), v("Figures")]),
          @host.invoke(say, [v("小王"), v("Wang")]),
          @host.invoke(say, [v("周五"), v("Fri")]),
        ]),
        @host.sequence([
          @host.invoke(say, [v("评审"), v("Review")]),
          @host.invoke(say, [v("未提及"), v("Unspecified")]),
          @host.invoke(say, [v("下周一"), v("Mon")]),
        ]),
      ]),
    )
    |> ignore
    if truthy(
        v(
          @web.call(@host.sequence([v("meeting-workflow")]), "includes", [scene]),
        ),
      ) {
      let d : V = @host.invoke(stage, [root, v(3)])
      @host.invoke(text, [
        d,
        v(618),
        v(328),
        @host.invoke(say, [v("决定与待办"), v("Decisions and tasks")]),
        v(25),
        @web.opt(c, "output"),
      ])
      |> ignore
      let e : V = @host.invoke(stage, [root, v(4)])
      @host.invoke(rect, [e, v(600), v(352), v(420), v(45), v("#e6f3ed")])
      |> ignore
      @host.invoke(text, [
        e,
        v(620),
        v(382),
        @host.invoke(say, [
          v("日历 / 任务系统"),
          v("Calendar / task system"),
        ]),
        v(21),
        @web.opt(c, "output"),
      ])
      |> ignore
    }
    return v(true)
  }
  if truthy(
      v(@web.call(@host.sequence([v("context-tokens")]), "includes", [scene])),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(head, [
      a,
      v(25),
      v(30),
      v(1),
      @host.invoke(say, [v("输入 Token"), v("Input tokens")]),
    ])
    |> ignore
    doc(
      a,
      v(25),
      v(78),
      v(225),
      v(235),
      @host.invoke(say, [v("应用指令"), v("INSTRUCTIONS")]),
      @host.sequence([
        @host.invoke(say, [v("总结这份材料"), v("Summarize the text")]),
      ]),
      @web.undef(),
    )
    |> ignore
    doc(
      a,
      v(280),
      v(78),
      v(275),
      v(235),
      @host.invoke(say, [v("对话与附带文章"), v("CONVERSATION + TEXT")]),
      @host.sequence([
        @host.invoke(say, [v("之前的消息"), v("Earlier messages")]),
        @host.invoke(say, [
          v("附带的整篇文章"),
          v("The attached article"),
        ]),
        @host.invoke(say, [v("工具找到的段落"), v("Retrieved passages")]),
      ]),
      v(1),
    )
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    @host.invoke(head, [
      b,
      v(765),
      v(30),
      v(2),
      @host.invoke(say, [v("输出 Token"), v("Output tokens")]),
    ])
    |> ignore
    doc(
      b,
      v(765),
      v(78),
      v(300),
      v(235),
      @host.invoke(say, [v("生成的摘要"), v("GENERATED SUMMARY")]),
      @host.sequence([
        @host.invoke(say, [v("模型逐步写出"), v("Generated step by step")]),
        @host.invoke(say, [
          v("摘要、代码或回答"),
          v("Summary, code or reply"),
        ]),
      ]),
      @web.undef(),
    )
    |> ignore
    @host.invoke(arrow, [b, v(579), v(191), v(742), v(191)]) |> ignore
    @host.invoke(text, [
      b,
      v(545),
      v(381),
      @host.invoke(say, [
        v("当前输入 + 后续生成，使用上下文空间"),
        v("Current input and generated continuation use context space"),
      ]),
      v(25),
      @web.opt(c, "ink"),
      v("middle"),
    ])
    |> ignore
    return v(true)
  }
  if truthy(
      v(@web.call(@host.sequence([v("context-packet")]), "includes", [scene])),
    ) {
    let labels : V = @host.sequence([
      @host.sequence([
        @host.invoke(say, [v("任务说明"), v("INSTRUCTIONS")]),
        @host.invoke(say, [
          v("提取决定和待办"),
          v("Extract decisions and tasks"),
        ]),
      ]),
      @host.sequence([
        @host.invoke(say, [v("相关对话"), v("CONVERSATION")]),
        @host.invoke(say, [
          v("使用姓名与明确日期"),
          v("Use names and dates"),
        ]),
      ]),
      @host.sequence([
        @host.invoke(say, [
          v("文件与工具结果"),
          v("FILES + TOOL RESULTS"),
        ]),
        @host.invoke(say, [
          v("会议记录、术语表"),
          v("Transcript and glossary"),
        ]),
      ]),
    ])
    @web.call(labels, "forEach", [
      v((row : V, i : V) => {
        let g : V = @host.invoke(stage, [root, @host.combine(i, v(1))])
        doc(
          g,
          v(25),
          @host.combine(v(15), v(number(i) * number(v(133)))),
          v(400),
          v(115),
          @host.lookup(row, v(0)),
          @host.sequence([@host.lookup(row, v(1))]),
          @web.undef(),
        )
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    let d : V = @host.invoke(stage, [root, v(4)])
    @web.call(@host.sequence([v(0), v(1), v(2)]), "forEach", [
      v((i : V) => {
        @host.invoke(arrow, [
          d,
          v(444),
          @host.combine(v(72), v(number(i) * number(v(133)))),
          v(625),
          v(205),
        ])
      }),
    ])
    |> ignore
    browser(d, v(650), v(70), v(420), v(290), v("MODEL INPUT"), @web.undef())
    |> ignore
    @web.call(
      @host.sequence([v("#f8e7ba"), v("#d5c9ed"), v("#c8e1e7")]),
      "forEach",
      [
        v((color : V, i : V) => {
          @host.invoke(rect, [
            d,
            v(672),
            @host.combine(v(123), v(number(i) * number(v(66)))),
            v(372),
            v(49),
            color,
            v("none"),
            v(4),
          ])
          |> ignore
          @host.invoke(text, [
            d,
            v(690),
            @host.combine(v(155), v(number(i) * number(v(66)))),
            @host.lookup(@host.lookup(labels, i), v(1)),
            v(21),
          ])
          |> ignore
          @web.undef()
        }),
      ],
    )
    |> ignore
    @host.invoke(text, [
      d,
      v(860),
      v(390),
      @host.invoke(say, [
        v("为这一次调用组装"),
        v("Assembled for this call"),
      ]),
      v(25),
      @web.opt(c, "model"),
      v("middle"),
    ])
    |> ignore
    return v(true)
  }
  if truthy(
      v(@web.call(@host.sequence([v("rag-retrieval")]), "includes", [scene])),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    doc(
      a,
      v(27),
      v(72),
      v(250),
      v(275),
      @host.invoke(say, [v("问题"), v("QUESTION")]),
      @host.sequence([
        @host.invoke(say, [
          v("报销最晚什么时候交？"),
          v("Expense deadline?"),
        ]),
        @host.invoke(say, [v("相关对话"), v("Conversation")]),
      ]),
      @web.undef(),
    )
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    @web.call(@host.sequence([v(2), v(1), v(0)]), "forEach", [
      v((i : V) => {
        doc(
          b,
          @host.combine(v(368), v(number(i) * number(v(9)))),
          @host.combine(v(64), v(number(i) * number(v(9)))),
          v(270),
          v(270),
          @host.invoke(say, [
            if truthy(
                v(
                  @web.call(@host.sequence([v("rag-retrieval")]), "includes", [
                    scene,
                  ]),
                ),
              ) {
              v("公司文档")
            } else {
              v("相关资料")
            },
            if truthy(
                v(
                  @web.call(@host.sequence([v("rag-retrieval")]), "includes", [
                    scene,
                  ]),
                ),
              ) {
              v("DOCUMENTS")
            } else {
              v("MATERIAL")
            },
          ]),
          @host.sequence([
            @host.invoke(say, [
              v("报销制度 · 示例"),
              v("Example expense policy"),
            ]),
            @host.invoke(say, [
              v("次月 5 日前提交。"),
              v("Submit by the 5th."),
            ]),
            @host.invoke(say, [
              v("附带票据与说明。"),
              v("Attach receipts."),
            ]),
          ]),
          v(1),
        )
      }),
    ])
    |> ignore
    @host.invoke(arrow, [b, v(291), v(205), v(353), v(205)]) |> ignore
    let d : V = @host.invoke(stage, [
      root,
      if truthy(
          v(
            @web.call(@host.sequence([v("context-tokens")]), "includes", [scene]),
          ),
        ) {
        v(2)
      } else {
        v(3)
      },
    ])
    @host.invoke(rect, [
      d,
      v(762),
      v(82),
      v(300),
      v(220),
      v("#f0ecf9"),
      v("#c2b4e2"),
      v(6),
    ])
    |> ignore
    @host.invoke(text, [
      d,
      v(780),
      v(120),
      @host.invoke(say, [v("本次上下文"), v("CURRENT CONTEXT")]),
      v(20),
      @web.opt(c, "model"),
      v("start"),
      v(650),
    ])
    |> ignore
    @host.invoke(text, [
      d,
      v(780),
      v(164),
      @host.invoke(say, [v("任务说明"), v("Instructions")]),
      v(22),
    ])
    |> ignore
    @host.invoke(text, [
      d,
      v(780),
      v(207),
      @host.invoke(say, [v("问题 + 相关片段"), v("Question + passages")]),
      v(22),
    ])
    |> ignore
    @host.invoke(text, [
      d,
      v(780),
      v(250),
      @host.invoke(say, [v("送入模型"), v("Sent to the model")]),
      v(22),
      @web.opt(c, "model"),
    ])
    |> ignore
    @host.invoke(arrow, [d, v(665), v(205), v(744), v(205)]) |> ignore
    if truthy(
        v(
          !truthy(
            v(
              @web.call(@host.sequence([v("context-tokens")]), "includes", [
                scene,
              ]),
            ),
          ),
        ),
      ) {
      let out : V = @host.invoke(stage, [root, v(4)])
      @host.invoke(rect, [out, v(365), v(365), v(690), v(43), v("#e6f3ed")])
      |> ignore
      @host.invoke(text, [
        out,
        v(382),
        v(394),
        @host.invoke(say, [
          v("根据制度：请在次月 5 日前提交。"),
          v("From the policy: submit by the fifth of next month."),
        ]),
        v(22),
        @web.opt(c, "output"),
      ])
      |> ignore
    }
    return v(true)
  }
  if truthy(
      v(
        @web.call(
          @host.sequence([v("task-revision-loop"), v("coding-example")]),
          "includes",
          [scene],
        ),
      ),
    ) {
    browser(root, v(25), v(30), v(625), v(355), v("sort-prices.js"), v(true))
    |> ignore
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(text, [
      a,
      v(47),
      v(109),
      v("const prices = [20, 100, 3];"),
      v(25),
      v("#e2d6f4"),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(47),
      v(164),
      v("prices.sort();"),
      v(25),
      v("#f2d18b"),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(47),
      v(203),
      @host.invoke(say, [
        v("// 默认按字符串顺序"),
        v("// default: string order"),
      ]),
      v(19),
      v("#9cb0c8"),
    ])
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    @host.invoke(rect, [
      b,
      v(40),
      v(245),
      v(590),
      v(87),
      v("#264b48"),
      v("none"),
      v(4),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(56),
      v(280),
      v("prices.sort((a, b) => a - b);"),
      v(24),
      v("#a6e1c6"),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(56),
      v(312),
      @host.invoke(say, [v("// 数值升序"), v("// ascending numeric order")]),
      v(18),
      v("#9bc2b3"),
    ])
    |> ignore
    let result : V = @host.invoke(sort_example, [])
    @host.invoke(head, [
      a,
      v(715),
      v(60),
      v(1),
      @host.invoke(say, [v("默认输出"), v("Default result")]),
    ])
    |> ignore
    let ordinary : V = @host.invoke(text, [
      a,
      v(715),
      v(125),
      @web.call(@web.global("JSON"), "stringify", [@web.opt(result, "ordinary")]),
      v(31),
      @web.opt(c, "red"),
      v("start"),
      v(650),
    ])
    @host.invoke(head, [
      b,
      v(715),
      v(245),
      v(2),
      @host.invoke(say, [v("数值输出"), v("Numeric result")]),
    ])
    |> ignore
    let numeric : V = @host.invoke(text, [
      b,
      v(715),
      v(310),
      @web.call(@web.global("JSON"), "stringify", [@web.opt(result, "numeric")]),
      v(31),
      @web.opt(c, "output"),
      v("start"),
      v(650),
    ])
    @host.invoke(arrow, [b, v(658), v(278), v(697), v(278)]) |> ignore
    @host.put(
      root,
      "studio",
      obj([
        ("kind", v("code")),
        (
          "run",
          v(() => {
            let r : V = @host.invoke(sort_example, [])
            @host.put(
              ordinary,
              "textContent",
              @web.call(@web.global("JSON"), "stringify", [
                @web.opt(r, "ordinary"),
              ]),
            )
            |> ignore
            @host.put(
              numeric,
              "textContent",
              @web.call(@web.global("JSON"), "stringify", [
                @web.opt(r, "numeric"),
              ]),
            )
            |> ignore
            @web.undef()
          }),
        ),
      ]),
    )
    |> ignore
    return v(true)
  }
  if truthy(
      v(@web.call(@host.sequence([v("tool-roundtrip")]), "includes", [scene])),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(text, [
      a,
      v(25),
      v(29),
      @host.invoke(say, [
        v("应用提供的工具说明"),
        v("APP-SUPPLIED TOOL DESCRIPTION"),
      ]),
      v(19),
      @web.opt(c, "muted"),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(25),
      v(67),
      v("weather(city, day)"),
      v(22),
      @web.opt(c, "model"),
    ])
    |> ignore
    @host.invoke(arrow, [a, v(145), v(78), v(145), v(98)]) |> ignore
    model(a, v(30), v(145), v(200), v(130), @web.undef()) |> ignore
    @host.invoke(card_label, [
      a,
      v(150),
      v(353),
      @host.invoke(say, [v("模型"), v("Model")]),
    ])
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    browser(b, v(350), v(38), v(385), v(160), v("TOOL CALL"), v(true)) |> ignore
    @host.invoke(text, [b, v(368), v(106), v("weather({"), v(24), v("#d7c9f3")])
    |> ignore
    @host.invoke(text, [
      b,
      v(393),
      v(141),
      v("city: \"Hangzhou\", day: \"Sat\""),
      v(20),
      v("#f2d18f"),
    ])
    |> ignore
    @host.invoke(text, [b, v(368), v(175), v("})"), v(24), v("#d7c9f3")])
    |> ignore
    @host.invoke(arrow, [b, v(250), v(200), v(335), v(130)]) |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    @host.invoke(rect, [
      d,
      v(855),
      v(127),
      v(195),
      v(130),
      v("#e9f2f7"),
      v("#8db9c9"),
      v(5),
    ])
    |> ignore
    @host.invoke(circle, [d, v(918), v(178), v(22), v("#bed7e0")]) |> ignore
    @host.invoke(circle, [d, v(943), v(165), v(30), v("#bed7e0")]) |> ignore
    @host.invoke(circle, [d, v(969), v(180), v(21), v("#bed7e0")]) |> ignore
    @host.invoke(path, [
      d,
      v("M915 216 l-7 14 M943 216 l-7 14 M971 216 l-7 14"),
      @web.opt(c, "compute"),
      v(3),
    ])
    |> ignore
    @host.invoke(text, [
      d,
      v(950),
      v(297),
      @host.invoke(say, [v("天气工具"), v("Weather tool")]),
      v(24),
      @web.opt(c, "compute"),
      v("middle"),
    ])
    |> ignore
    @host.invoke(arrow, [d, v(751), v(131), v(839), v(185)]) |> ignore
    let out : V = @host.invoke(stage, [root, v(4)])
    browser(out, v(350), v(252), v(385), v(135), v("TOOL RESULT"), v(true))
    |> ignore
    @host.invoke(text, [
      out,
      v(371),
      v(323),
      v("{ \"condition\": \"rain\" }"),
      v(23),
      v("#a3dbc6"),
    ])
    |> ignore
    @host.invoke(path, [
      out,
      v("M850 270 L755 313"),
      @web.opt(c, "output"),
      v(2),
    ])
    |> ignore
    @host.invoke(arrow, [out, v(333), v(315), v(250), v(256)]) |> ignore
    return v(true)
  }
  if truthy(
      v(@web.call(@host.sequence([v("gpu-compute-data")]), "includes", [scene])),
    ) {
    chip(root, v(360), v(95), v(380), v(245)) |> ignore
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(text, [
      a,
      v(55),
      v(75),
      @host.invoke(say, [v("显存：存放数字"), v("DEVICE MEMORY")]),
      v(22),
      @web.opt(c, "compute"),
      v("start"),
      v(650),
    ])
    |> ignore
    @host.invoke(path, [
      a,
      v("M210 85 H310 V145 H365"),
      @web.opt(c, "compute"),
      v(2),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(55),
      v(120),
      @host.invoke(say, [
        v("模型权重与工作数据"),
        v("Weights and working data"),
      ]),
      v(20),
      @web.opt(c, "muted"),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(55),
      v(170),
      @host.invoke(say, [v("参数：[5, 4]"), v("Weights: [5, 4]")]),
      v(23),
      @web.opt(c, "model"),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(55),
      v(214),
      @host.invoke(say, [v("输入1：[2, 3]"), v("Input 1: [2, 3]")]),
      v(23),
      @web.opt(c, "data"),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(55),
      v(254),
      @host.invoke(say, [v("输入2：[1, 4]"), v("Input 2: [1, 4]")]),
      v(23),
      @web.opt(c, "data"),
    ])
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    @host.invoke(path, [
      b,
      v("M410 155 H485 M410 255 H485 M615 155 H690 M615 255 H690"),
      @web.opt(c, "data"),
      v(5),
      v("none"),
      obj([("class", v("st-data-bus"))]),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(55),
      v(335),
      @host.invoke(say, [
        v("带宽：数据搬运速度"),
        v("Bandwidth: moving data"),
      ]),
      v(23),
      v("#a8781c"),
    ])
    |> ignore
    @host.invoke(path, [
      b,
      v("M280 327 H330 V255 H405"),
      @web.opt(c, "data"),
      v(2),
    ])
    |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    @host.invoke(rect, [
      d,
      v(492),
      v(169),
      v(116),
      v(99),
      v("none"),
      v("#c9f4e4"),
      v(3),
      obj([("stroke-width", v(3))]),
    ])
    |> ignore
    @host.invoke(text, [
      d,
      v(810),
      v(104),
      @host.invoke(say, [v("计算单元"), v("COMPUTE UNITS")]),
      v(22),
      @web.opt(c, "model"),
      v("start"),
      v(650),
    ])
    |> ignore
    @host.invoke(path, [
      d,
      v("M800 114 H770 V219 H620"),
      @web.opt(c, "model"),
      v(2),
    ])
    |> ignore
    @host.invoke(text, [
      d,
      v(810),
      v(149),
      @host.invoke(say, [
        v("大量相似运算同时进行"),
        v("Many similar operations at once"),
      ]),
      v(20),
      @web.opt(c, "muted"),
    ])
    |> ignore
    let row_a : V = @host.invoke(text, [
      d,
      v(810),
      v(233),
      v("2×5 + 3×4 = 22"),
      v(23),
      @web.opt(c, "model"),
    ])
    let row_b : V = @host.invoke(text, [
      d,
      v(810),
      v(285),
      v("1×5 + 4×4 = 21"),
      v(23),
      @web.opt(c, "compute"),
    ])
    @host.invoke(text, [
      d,
      v(810),
      v(335),
      @host.invoke(say, [
        v("两行互不依赖，可以同时算。"),
        v("Independent rows can run together."),
      ]),
      v(17),
      @web.opt(c, "muted"),
    ])
    |> ignore
    @host.invoke(text, [
      d,
      v(550),
      v(402),
      @host.invoke(say, [
        v("CPU：程序控制　GPU / TPU：加速大量计算"),
        v("CPU: program control; GPU / TPU: accelerate many computations"),
      ]),
      v(22),
      @web.opt(c, "ink"),
      v("middle"),
      v(650),
    ])
    |> ignore
    @host.put(
      root,
      "studio",
      obj([
        (
          "progress",
          v((step : V, p : V) => {
            if truthy(v(!same(step, v(3)))) {
              return @web.undef()
            }
            @host.put(
              row_a,
              "textContent",
              @host.combine(
                v("2×5 + 3×4 = "),
                if truthy(v(number(p) > number(v(0.65)))) {
                  @host.invoke(@web.global("String"), [
                    @host.combine(
                      v(number(v(2)) * number(v(5))),
                      v(number(v(3)) * number(v(4))),
                    ),
                  ])
                } else {
                  v("?")
                },
              ),
            )
            |> ignore
            @host.put(
              row_b,
              "textContent",
              @host.combine(
                v("1×5 + 4×4 = "),
                if truthy(v(number(p) > number(v(0.65)))) {
                  @host.invoke(@web.global("String"), [
                    @host.combine(
                      v(number(v(1)) * number(v(5))),
                      v(number(v(4)) * number(v(4))),
                    ),
                  ])
                } else {
                  v("?")
                },
              ),
            )
            |> ignore
            @web.undef()
          }),
        ),
      ]),
    )
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("weight-memory-arithmetic")]), "includes", [
          scene,
        ]),
      ),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(head, [
      a,
      v(30),
      v(36),
      v(1),
      @host.invoke(say, [
        v("FP16：每个数 16 bit = 2 字节"),
        v("FP16: 16 bits = 2 bytes per value"),
      ]),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(30),
      v(112),
      v("16"),
      v(76),
      @web.opt(c, "model"),
      v("start"),
      v(750),
    ])
    |> ignore
    @host.invoke(text, [a, v(135), v(110), v("GB"), v(30), @web.opt(c, "muted")])
    |> ignore
    @host.invoke(rect, [
      a,
      v(30),
      v(145),
      v(650),
      v(65),
      @web.opt(c, "model"),
      v("none"),
      v(4),
      obj([("class", v("st-quantity"))]),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(35),
      v(249),
      @host.invoke(say, [
        v("80 亿个数 × 2 字节 = 160 亿字节"),
        v("8 billion values × 2 bytes = 16 billion bytes"),
      ]),
      v(24),
    ])
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    @host.invoke(head, [b, v(30), v(300), v(2), v("4 bit")]) |> ignore
    @host.invoke(rect, [
      b,
      v(30),
      v(324),
      v(162.5),
      v(50),
      @web.opt(c, "compute"),
      v("none"),
      v(4),
      obj([("class", v("st-quantity"))]),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(220),
      v(362),
      v("4 GB"),
      v(40),
      @web.opt(c, "compute"),
      v("start"),
      v(700),
    ])
    |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    @host.invoke(path, [d, v("M745 30 V384"), @web.opt(c, "line"), v(1)])
    |> ignore
    @host.invoke(text, [
      d,
      v(790),
      v(76),
      @host.invoke(say, [v("运行时还会使用"), v("ALSO AT RUNTIME")]),
      v(22),
      @web.opt(c, "muted"),
      v("start"),
      v(650),
    ])
    |> ignore
    @web.call(
      @host.sequence([
        @host.invoke(say, [v("KV 缓存"), v("KV cache")]),
        @host.invoke(say, [v("临时计算数据"), v("Intermediate data")]),
        @host.invoke(say, [v("运行时工作区"), v("Runtime workspace")]),
      ]),
      "forEach",
      [
        v((label : V, i : V) => {
          @host.invoke(rect, [
            d,
            v(790),
            @host.combine(v(120), v(number(i) * number(v(77)))),
            v(248),
            v(50),
            @host.lookup(
              @host.sequence([v("#e6eef7"), v("#eee8f8"), v("#e6f3ec")]),
              i,
            ),
            v("none"),
            v(4),
          ])
          |> ignore
          @host.invoke(text, [
            d,
            v(810),
            @host.combine(v(153), v(number(i) * number(v(77)))),
            label,
            v(23),
          ])
          |> ignore
          @web.undef()
        }),
      ],
    )
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("factory-input-output")]), "includes", [
          scene,
        ]),
      ),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(text, [
      a,
      v(40),
      v(40),
      @host.invoke(say, [
        if truthy(
            v(
              @web.call(
                @host.sequence([v("cluster-engine-path")]),
                "includes",
                [scene],
              ),
            ),
          ) {
          v("Kubernetes：安排运行位置")
        } else {
          v("电力、散热、网络")
        },
        if truthy(
            v(
              @web.call(
                @host.sequence([v("cluster-engine-path")]),
                "includes",
                [scene],
              ),
            ),
          ) {
          v("Kubernetes: place service instances")
        } else {
          v("Power, cooling, networking")
        },
      ]),
      v(26),
      @web.opt(c, "ink"),
      v("start"),
      v(650),
    ])
    |> ignore
    @host.invoke(path, [a, v("M70 66 H1020"), @web.opt(c, "line"), v(2)])
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    @web.call(@host.sequence([v(0), v(1), v(2), v(3)]), "forEach", [
      v((i : V) => {
        rack(
          b,
          @host.combine(v(70), v(number(i) * number(v(250)))),
          v(120),
          v(140),
          v(215),
          v("NODE " + string(@host.combine(i, v(1)))),
        )
        |> ignore
        @host.invoke(path, [
          b,
          v(
            "M" +
            string(@host.combine(v(140), v(number(i) * number(v(250))))) +
            " 71 V105",
          ),
          @web.opt(c, "compute"),
          v(2),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    @web.call(@host.sequence([v(0), v(1), v(2), v(3)]), "forEach", [
      v((i : V) => {
        @host.invoke(rect, [
          d,
          @host.combine(v(89), v(number(i) * number(v(250)))),
          v(135),
          v(102),
          v(31),
          v("#9584c9"),
          v("none"),
          v(2),
        ])
        |> ignore
        @host.invoke(text, [
          d,
          @host.combine(v(140), v(number(i) * number(v(250)))),
          v(157),
          if truthy(
              v(
                @web.call(
                  @host.sequence([v("factory-input-output")]),
                  "includes",
                  [scene],
                ),
              ),
            ) {
            v("MODEL")
          } else {
            v("ENGINE")
          },
          v(15),
          v("#fff"),
          v("middle"),
          v(650),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    let out : V = @host.invoke(stage, [root, v(4)])
    @host.invoke(path, [
      out,
      v("M140 367 V396 H890 V367"),
      @web.opt(c, "output"),
      v(3),
    ])
    |> ignore
    @host.invoke(text, [
      out,
      v(515),
      v(390),
      @host.invoke(say, [
        v("请求与生成结果，在服务之间流动"),
        v("Requests and generated results flow through services"),
      ]),
      v(23),
      @web.opt(c, "output"),
      v("middle"),
    ])
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("parallel-vs-replicas")]), "includes", [
          scene,
        ]),
      ),
    ) {
    @web.call(@host.sequence([v(0), v(1)]), "forEach", [
      v((i : V) => {
        let g : V = @host.invoke(stage, [root, @host.combine(i, v(1))])
        let x : V = @host.combine(v(35), v(number(i) * number(v(555))))
        @host.invoke(head, [
          g,
          x,
          v(28),
          @host.combine(i, v(1)),
          @host.invoke(say, [
            if truthy(i) {
              v("多副本")
            } else {
              v("模型并行")
            },
            if truthy(i) {
              v("Replicas")
            } else {
              v("Model parallelism")
            },
          ]),
        ])
        |> ignore
        chip(g, @host.combine(x, v(15)), v(155), v(185), v(145)) |> ignore
        chip(g, @host.combine(x, v(300)), v(155), v(185), v(145)) |> ignore
        if truthy(v(!truthy(i))) {
          @host.invoke(rect, [
            g,
            @host.combine(x, v(45)),
            v(113),
            v(125),
            v(35),
            v("#b8a7dc"),
          ])
          |> ignore
          @host.invoke(text, [
            g,
            @host.combine(x, v(108)),
            v(137),
            @host.invoke(say, [v("半份模型"), v("½ MODEL")]),
            v(17),
            @web.opt(c, "model"),
            v("middle"),
            v(650),
          ])
          |> ignore
          @host.invoke(rect, [
            g,
            @host.combine(x, v(330)),
            v(113),
            v(125),
            v(35),
            v("#8f7dbb"),
          ])
          |> ignore
          @host.invoke(text, [
            g,
            @host.combine(x, v(393)),
            v(137),
            @host.invoke(say, [v("半份模型"), v("½ MODEL")]),
            v(17),
            v("#fff"),
            v("middle"),
            v(650),
          ])
          |> ignore
          @host.invoke(arrow, [
            g,
            @host.combine(x, v(213)),
            v(227),
            @host.combine(x, v(285)),
            v(227),
          ])
          |> ignore
          @host.invoke(text, [
            g,
            @host.combine(x, v(250)),
            v(367),
            @host.invoke(say, [
              v("一个模型，设备间交换数据"),
              v("One model, devices exchange data"),
            ]),
            v(22),
            @web.opt(c, "ink"),
            v("middle"),
          ])
          |> ignore
        } else {
          @web.call(@host.sequence([v(0), v(1)]), "forEach", [
            v((k : V) => {
              @host.invoke(text, [
                g,
                @host.combine(
                  @host.combine(x, v(105)),
                  v(number(k) * number(v(285))),
                ),
                v(71),
                @host.invoke(say, [
                  v("请求 " + string(@host.lookup(v("AB"), k))),
                  v("Request " + string(@host.lookup(v("AB"), k))),
                ]),
                v(21),
                @web.opt(c, "compute"),
                v("middle"),
              ])
              |> ignore
              @host.invoke(arrow, [
                g,
                @host.combine(
                  @host.combine(x, v(105)),
                  v(number(k) * number(v(285))),
                ),
                v(80),
                @host.combine(
                  @host.combine(x, v(105)),
                  v(number(k) * number(v(285))),
                ),
                v(101),
              ])
              |> ignore
              @host.invoke(rect, [
                g,
                @host.combine(
                  @host.combine(x, v(35)),
                  v(number(k) * number(v(285))),
                ),
                v(108),
                v(140),
                v(40),
                v("#b7a7d9"),
              ])
              |> ignore
              @host.invoke(text, [
                g,
                @host.combine(
                  @host.combine(x, v(105)),
                  v(number(k) * number(v(285))),
                ),
                v(136),
                @host.invoke(say, [v("完整模型"), v("FULL MODEL")]),
                v(19),
                @web.opt(c, "model"),
                v("middle"),
                v(650),
              ])
              |> ignore
              @web.undef()
            }),
          ])
          |> ignore
          @host.invoke(text, [
            g,
            @host.combine(x, v(250)),
            v(367),
            @host.invoke(say, [
              v("两份实例，各接一个请求"),
              v("Two instances, separate requests"),
            ]),
            v(22),
            @web.opt(c, "ink"),
            v("middle"),
          ])
          |> ignore
        }
        @web.undef()
      }),
    ])
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(
          @host.sequence([v("token-interval-arithmetic")]),
          "includes",
          [scene],
        ),
      ),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(text, [
      a,
      v(28),
      v(28),
      @host.invoke(say, [
        v("先数 3 个 Token：只有 2 个间隔"),
        v("First count three tokens: only two gaps"),
      ]),
      v(24),
      @web.opt(c, "ink"),
      v("start"),
      v(650),
    ])
    |> ignore
    @web.call(@host.sequence([v(0), v(1), v(2)]), "forEach", [
      v((i : V) => {
        @host.invoke(circle, [
          a,
          @host.combine(v(90), v(number(i) * number(v(220)))),
          v(81),
          v(17),
          if truthy(i) {
            @web.opt(c, "compute")
          } else {
            @web.opt(c, "data")
          },
        ])
        |> ignore
        @host.invoke(text, [
          a,
          @host.combine(v(90), v(number(i) * number(v(220)))),
          v(123),
          @host.invoke(@web.global("String"), [@host.combine(i, v(1))]),
          v(20),
          @web.opt(c, "ink"),
          v("middle"),
        ])
        |> ignore
        if truthy(v(number(i) < number(v(2)))) {
          @host.invoke(path, [
            a,
            v(
              "M" +
              string(@host.combine(v(116), v(number(i) * number(v(220))))) +
              " 81 h168",
            ),
            @web.opt(c, "line"),
            v(2),
          ])
          |> ignore
          @host.invoke(text, [
            a,
            @host.combine(v(200), v(number(i) * number(v(220)))),
            v(65),
            v("20 ms"),
            v(21),
            @web.opt(c, "muted"),
            v("middle"),
          ])
          |> ignore
        }
        @web.undef()
      }),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(680),
      v(85),
      v("20 ms = 0.020 s"),
      v(28),
      @web.opt(c, "model"),
    ])
    |> ignore
    for i = v(0); truthy(v(number(i) < number(v(101)))); i = v(number(i) + 1.0) {
      @host.invoke(rect, [
        a,
        @host.combine(v(35), v(number(i) * number(v(9.8)))),
        v(164),
        v(4),
        v(35),
        if truthy(i) {
          v("#7faec0")
        } else {
          @web.opt(c, "data")
        },
        v("none"),
        v(1),
      ])
      |> ignore
      if truthy(v(number(i) < number(v(100)))) {
        @host.invoke(path, [
          a,
          v(
            "M" +
            string(@host.combine(v(40), v(number(i) * number(v(9.8))))) +
            " 209 h4.8",
          ),
          @web.opt(c, "line"),
          v(1),
        ])
        |> ignore
      }
    }
    @host.invoke(text, [
      a,
      v(40),
      v(252),
      @host.invoke(say, [
        v("101 个 Token → 100 个间隔"),
        v("101 tokens → 100 gaps"),
      ]),
      v(31),
      @web.opt(c, "ink"),
      v("start"),
      v(650),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(620),
      v(252),
      v("100 × 0.020 s = 2 s"),
      v(28),
      @web.opt(c, "model"),
    ])
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    @host.invoke(path, [b, v("M40 281 H1060"), @web.opt(c, "line"), v(1)])
    |> ignore
    @host.invoke(text, [
      b,
      v(40),
      v(321),
      @host.invoke(say, [
        v("只算首个之后"),
        v("After the first token only"),
      ]),
      v(22),
      @web.opt(c, "compute"),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(40),
      v(377),
      v("100 ÷ 2 = 50 Token/s"),
      v(34),
      @web.opt(c, "compute"),
      v("start"),
      v(700),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(570),
      v(321),
      @host.invoke(say, [
        v("全程包括首个之前的 0.8 秒"),
        v("Whole request, including 0.8 s initial wait"),
      ]),
      v(21),
      @web.opt(c, "output"),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(570),
      v(377),
      v("101 ÷ 2.8 ≈ 36 Token/s"),
      v(32),
      @web.opt(c, "output"),
      v("start"),
      v(650),
    ])
    |> ignore
    return v(true)
  }
  if truthy(
      v(@web.call(@host.sequence([v("diffusion-steps")]), "includes", [scene])),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(text, [
      a,
      v(20),
      v(27),
      @host.invoke(say, [
        v("文字条件：街边咖啡店，绿色遮阳篷。"),
        v("Text condition: a street-side café with a green awning."),
      ]),
      v(23),
      @web.opt(c, "model"),
      v("start"),
      v(600),
    ])
    |> ignore
    @host.invoke(rect, [
      a,
      v(20),
      v(90),
      v(210),
      v(210),
      v("#dfe7eb"),
      v("#c5d1df"),
      v(4),
    ])
    |> ignore
    for r = v(0); truthy(v(number(r) < number(v(6)))); r = v(number(r) + 1.0) {
      for k = v(0); truthy(v(number(k) < number(v(6)))); k = v(number(k) + 1.0) {
        let v_value : V = if truthy(
            @host.then_value(v(same(r, v(2))), () => v(same(k, v(2)))),
          ) {
          v(153)
        } else {
          v(
            number(
              v(
                number(
                  @host.combine(
                    @host.combine(
                      v(number(r) * number(v(73))),
                      v(number(k) * number(v(137))),
                    ),
                    v(19),
                  ),
                ) *
                number(v(41)),
              ),
            ) %
            number(v(251)),
          )
        }
        @host.invoke(rect, [
          a,
          @host.combine(v(23), v(number(k) * number(v(34)))),
          @host.combine(v(93), v(number(r) * number(v(34)))),
          v(32),
          v(32),
          v(
            "rgb(" +
            string(v_value) +
            "," +
            string(v_value) +
            "," +
            string(v_value) +
            ")",
          ),
          if truthy(@host.then_value(v(same(r, v(2))), () => v(same(k, v(2))))) {
            @web.opt(c, "data")
          } else {
            v("none")
          },
          v(1),
          obj([("stroke-width", v(3))]),
        ])
        |> ignore
      }
    }
    @host.invoke(text, [
      a,
      v(125),
      v(335),
      @host.invoke(say, [v("当前噪声状态"), v("Current noisy state")]),
      v(22),
      @web.opt(c, "ink"),
      v("middle"),
      v(600),
    ])
    |> ignore
    @host.invoke(text, [
      a,
      v(125),
      v(365),
      @host.invoke(say, [
        v("黄框一格：0.60"),
        v("Gold-outlined cell: 0.60"),
      ]),
      v(19),
      @web.opt(c, "muted"),
      v("middle"),
    ])
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    @host.invoke(rect, [
      b,
      v(350),
      v(117),
      v(210),
      v(151),
      v("#e6dff3"),
      v("#b9a8d9"),
      v(5),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(455),
      v(153),
      @host.invoke(say, [v("训练好的模型"), v("Trained model")]),
      v(24),
      @web.opt(c, "model"),
      v("middle"),
      v(650),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(455),
      v(195),
      @host.invoke(say, [v("预测当前更新"), v("Predict an update")]),
      v(22),
      @web.opt(c, "ink"),
      v("middle"),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(455),
      v(238),
      @host.invoke(say, [v("示例：调整 −0.20"), v("Toy update: −0.20")]),
      v(20),
      @web.opt(c, "model"),
      v("middle"),
    ])
    |> ignore
    @host.invoke(text, [
      b,
      v(455),
      v(306),
      @host.invoke(say, [
        v("训练：图像加噪 → 学更新"),
        v("Train: add noise → learn updates"),
      ]),
      v(18),
      @web.opt(c, "muted"),
      v("middle"),
    ])
    |> ignore
    @host.invoke(arrow, [b, v(245), v(190), v(335), v(190)]) |> ignore
    @host.invoke(path, [b, v("M455 44 V100"), @web.opt(c, "model"), v(2)])
    |> ignore
    @host.invoke(text, [
      b,
      v(585),
      v(75),
      @host.invoke(say, [v("当前第几步"), v("Current step")]),
      v(20),
      @web.opt(c, "muted"),
      v("middle"),
    ])
    |> ignore
    @host.invoke(path, [b, v("M585 82 L535 110"), @web.opt(c, "line"), v(2)])
    |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    @host.invoke(rect, [
      d,
      v(650),
      v(106),
      v(170),
      v(170),
      v("#dfe7eb"),
      v("#c5d1df"),
      v(4),
    ])
    |> ignore
    let mut tracked : V = @web.undef()
    for r = v(0); truthy(v(number(r) < number(v(6)))); r = v(number(r) + 1.0) {
      for k = v(0); truthy(v(number(k) < number(v(6)))); k = v(number(k) + 1.0) {
        let square : V = @host.invoke(rect, [
          d,
          @host.combine(v(656), v(number(k) * number(v(27)))),
          @host.combine(v(112), v(number(r) * number(v(27)))),
          v(24),
          v(24),
          @host.lookup(
            @host.sequence([
              v("#b2c9cf"),
              v("#94b4bf"),
              v("#dac7a8"),
              v("#9ebdaa"),
            ]),
            v(
              number(
                @host.combine(
                  v(number(r) * number(v(3))),
                  v(number(k) * number(v(5))),
                ),
              ) %
              number(v(4)),
            ),
          ),
          if truthy(@host.then_value(v(same(r, v(2))), () => v(same(k, v(2))))) {
            @web.opt(c, "data")
          } else {
            v("none")
          },
          v(1),
          obj([("stroke-width", v(3))]),
        ])
        if truthy(@host.then_value(v(same(r, v(2))), () => v(same(k, v(2))))) {
          ({
            tracked = square
            tracked
          })
          |> ignore
        }
      }
    }
    @host.invoke(arrow, [d, v(575), v(190), v(635), v(190)]) |> ignore
    @host.invoke(text, [
      d,
      v(735),
      v(310),
      @host.invoke(say, [
        v("更新后的数值状态"),
        v("Updated numerical state"),
      ]),
      v(21),
      @web.opt(c, "ink"),
      v("middle"),
      v(600),
    ])
    |> ignore
    let cell : V = @host.invoke(text, [
      d,
      v(735),
      v(345),
      v("0.60 − 0.20 = 0.40"),
      v(22),
      @web.opt(c, "output"),
      v("middle"),
    ])
    @host.invoke(path, [
      d,
      v("M735 358 V397 H125 V378"),
      @web.opt(c, "output"),
      v(2),
    ])
    |> ignore
    @host.invoke(text, [
      d,
      v(420),
      v(389),
      @host.invoke(say, [
        v("新状态送回同一个模型，再做一步。"),
        v("Feed the new state into the same model again."),
      ]),
      v(21),
      @web.opt(c, "output"),
      v("middle"),
    ])
    |> ignore
    let out : V = @host.invoke(stage, [root, v(4)])
    @host.invoke(arrow, [out, v(835), v(190), v(895), v(190)]) |> ignore
    @host.invoke(text, [
      out,
      v(865),
      v(140),
      @host.invoke(say, [v("解码"), v("Decode")]),
      v(20),
      @web.opt(c, "compute"),
      v("middle"),
    ])
    |> ignore
    cafe(out, v(910), v(106), v(170), v(170)) |> ignore
    @host.invoke(text, [
      out,
      v(995),
      v(310),
      @host.invoke(say, [
        v("可显示的像素图像"),
        v("Visible pixel image"),
      ]),
      v(20),
      @web.opt(c, "ink"),
      v("middle"),
      v(600),
    ])
    |> ignore
    @host.invoke(text, [
      out,
      v(995),
      v(345),
      @host.invoke(say, [v("多轮后再转换"), v("Convert after iterations")]),
      v(18),
      @web.opt(c, "muted"),
      v("middle"),
    ])
    |> ignore
    @host.put(
      root,
      "studio",
      obj([
        (
          "progress",
          v((step : V, p : V) => {
            if truthy(v(same(step, v(3)))) {
              @host.put(
                cell,
                "textContent",
                v(
                  "0.60 − " +
                  string(
                    @web.call(v(number(p) * number(v(0.2))), "toFixed", [v(2)]),
                  ) +
                  " = " +
                  string(
                    @web.call(
                      v(number(v(0.6)) - number(v(number(p) * number(v(0.2))))),
                      "toFixed",
                      [v(2)],
                    ),
                  ),
                ),
              )
              |> ignore
              let v_value : V = @web.call(@web.global("Math"), "round", [
                v(
                  number(
                    v(number(v(0.6)) - number(v(number(p) * number(v(0.2))))),
                  ) *
                  number(v(255)),
                ),
              ])
              @web.call(tracked, "setAttribute", [
                v("fill"),
                v(
                  "rgb(" +
                  string(v_value) +
                  "," +
                  string(v_value) +
                  "," +
                  string(v_value) +
                  ")",
                ),
              ])
              |> ignore
            }
            @web.undef()
          }),
        ),
      ]),
    )
    |> ignore
    @web.call(@web.opt(root, "studio"), "progress", [v(3), v(1)]) |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("creative-workflow")]), "includes", [scene]),
      ),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    doc(
      a,
      v(20),
      v(65),
      v(220),
      v(270),
      @host.invoke(say, [v("15 秒文稿"), v("15-SECOND SCRIPT")]),
      @host.sequence([
        @host.invoke(say, [v("街边的咖啡店"), v("A street-side café")]),
        @host.invoke(say, [v("镜头慢慢推进"), v("A slow camera move")]),
        @host.invoke(say, [v("一句简短旁白"), v("A short narration")]),
      ]),
      @web.undef(),
    )
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    @web.call(@host.sequence([v(0), v(1), v(2)]), "forEach", [
      v((i : V) => {
        let x : V = @host.combine(v(290), v(number(i) * number(v(200))))
        let picture : V = cafe(b, x, v(68), v(180), v(166))
        @web.call(picture, "setAttribute", [
          v("viewBox"),
          v(
            string(v(number(i) * number(v(9)))) +
            " " +
            string(v(number(i) * number(v(6)))) +
            " " +
            string(v(number(v(240)) - number(v(number(i) * number(v(18)))))) +
            " " +
            string(v(number(v(210)) - number(v(number(i) * number(v(16)))))),
          ),
        ])
        |> ignore
        @host.invoke(text, [
          b,
          @host.combine(x, v(90)),
          v(251),
          v(
            "00:" +
            string(
              @web.call(
                @host.invoke(@web.global("String"), [
                  v(number(i) * number(v(5))),
                ]),
                "padStart",
                [v(2), v("0")],
              ),
            ),
          ),
          v(18),
          @web.opt(c, "muted"),
          v("middle"),
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    waveform(d, v(300), v(314), v(570), v(50), @web.opt(c, "model")) |> ignore
    @host.invoke(text, [
      d,
      v(910),
      v(324),
      @host.invoke(say, [v("旁白"), v("Narration")]),
      v(22),
      @web.opt(c, "model"),
    ])
    |> ignore
    let out : V = @host.invoke(stage, [root, v(4)])
    @host.invoke(rect, [out, v(290), v(365), v(705), v(30), v("#cadce6")])
    |> ignore
    @host.invoke(path, [
      out,
      v("M305 355 V405 M620 355 V405 M985 355 V405"),
      @web.opt(c, "ink"),
      v(2),
    ])
    |> ignore
    @host.invoke(text, [
      out,
      v(1020),
      v(391),
      @host.invoke(say, [v("导出"), v("Export")]),
      v(21),
      @web.opt(c, "output"),
    ])
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("industry-value-map")]), "includes", [scene]),
      ),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(head, [
      a,
      v(20),
      v(30),
      v(1),
      @host.invoke(say, [v("硬件与设施"), v("Hardware / facilities")]),
    ])
    |> ignore
    chip(a, v(45), v(95), v(200), v(145)) |> ignore
    rack(a, v(62), v(282), v(135), v(95), v("COMPUTE")) |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    @host.invoke(head, [
      b,
      v(420),
      v(30),
      v(2),
      @host.invoke(say, [v("模型与服务"), v("Models / services")]),
    ])
    |> ignore
    model(b, v(455), v(90), v(200), v(120), @web.undef()) |> ignore
    @host.invoke(arrow, [b, v(260), v(165), v(428), v(165)]) |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    browser(d, v(420), v(282), v(315), v(103), v("ENGINES / TOOLS"), v(true))
    |> ignore
    @host.invoke(text, [
      d,
      v(440),
      v(351),
      v("engine · API · harness"),
      v(22),
      v("#cbbde5"),
    ])
    |> ignore
    let out : V = @host.invoke(stage, [root, v(4)])
    @host.invoke(head, [
      out,
      v(855),
      v(30),
      v(4),
      @host.invoke(say, [v("应用"), v("Applications")]),
    ])
    |> ignore
    browser(out, v(825), v(128), v(255), v(194), v("DOMAIN WORK"), @web.undef())
    |> ignore
    @host.invoke(text, [
      out,
      v(847),
      v(201),
      @host.invoke(say, [
        v("代码 · 内容 · 科研"),
        v("Code · content · science"),
      ]),
      v(18),
    ])
    |> ignore
    @host.invoke(text, [
      out,
      v(847),
      v(250),
      @host.invoke(say, [v("连接到实际工作"), v("Connect to real work")]),
      v(20),
      @web.opt(c, "output"),
    ])
    |> ignore
    @host.invoke(arrow, [out, v(738), v(169), v(810), v(169)]) |> ignore
    @host.invoke(arrow, [out, v(752), v(330), v(812), v(291)]) |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("api-vs-selfhosting")]), "includes", [scene]),
      ),
    ) {
    @web.call(@host.sequence([v(0), v(1)]), "forEach", [
      v((i : V) => {
        let g : V = @host.invoke(stage, [root, @host.combine(i, v(1))])
        let y : V = @host.combine(v(35), v(number(i) * number(v(200))))
        @host.invoke(head, [
          g,
          v(25),
          @host.combine(y, v(22)),
          @host.combine(i, v(1)),
          @host.invoke(say, [
            if truthy(i) {
              v("自行运行")
            } else {
              v("调用模型 API")
            },
            if truthy(i) {
              v("Operate the model")
            } else {
              v("Call a model API")
            },
          ]),
        ])
        |> ignore
        browser(
          g,
          v(30),
          @host.combine(y, v(48)),
          v(210),
          v(115),
          v("APPLICATION"),
          @web.undef(),
        )
        |> ignore
        @host.invoke(text, [
          g,
          v(46),
          @host.combine(y, v(119)),
          @host.invoke(say, [v("发送请求"), v("Send request")]),
          v(22),
        ])
        |> ignore
        @host.invoke(arrow, [
          g,
          v(256),
          @host.combine(y, v(105)),
          v(403),
          @host.combine(y, v(105)),
        ])
        |> ignore
        if truthy(i) {
          @host.invoke(rect, [
            g,
            v(425),
            @host.combine(y, v(53)),
            v(300),
            v(103),
            v("#e5edf6"),
            v("#9aafc4"),
            v(4),
          ])
          |> ignore
          @host.invoke(text, [
            g,
            v(448),
            @host.combine(y, v(93)),
            v("Engine + weights"),
            v(25),
            @web.opt(c, "compute"),
          ])
          |> ignore
          @host.invoke(text, [
            g,
            v(448),
            @host.combine(y, v(127)),
            @host.invoke(say, [v("自己的服务"), v("Your model service")]),
            v(20),
            @web.opt(c, "muted"),
          ])
          |> ignore
        } else {
          @host.invoke(rect, [
            g,
            v(425),
            @host.combine(y, v(53)),
            v(300),
            v(103),
            v("#ece6f7"),
            v("#bdafdc"),
            v(4),
          ])
          |> ignore
          @host.invoke(text, [
            g,
            v(448),
            @host.combine(y, v(93)),
            v("Model API"),
            v(27),
            @web.opt(c, "model"),
          ])
          |> ignore
          @host.invoke(text, [
            g,
            v(448),
            @host.combine(y, v(127)),
            @host.invoke(say, [
              v("服务方运行模型"),
              v("Provider operates the model"),
            ]),
            v(20),
            @web.opt(c, "muted"),
          ])
          |> ignore
        }
        @host.invoke(arrow, [
          g,
          v(742),
          @host.combine(y, v(105)),
          v(864),
          @host.combine(y, v(105)),
        ])
        |> ignore
        chip(g, v(890), @host.combine(y, v(48)), v(170), v(115)) |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    return v(true)
  }
  if truthy(
      v(
        @web.call(@host.sequence([v("protein-structure")]), "includes", [scene]),
      ),
    ) {
    let a : V = @host.invoke(stage, [root, v(1)])
    @host.invoke(text, [
      a,
      v(25),
      v(50),
      @host.invoke(say, [v("氨基酸序列"), v("AMINO-ACID SEQUENCE")]),
      v(18),
      @web.opt(c, "muted"),
      v("start"),
      v(650),
    ])
    |> ignore
    @web.call(
      @host.sequence([v("M"), v("A"), v("K"), v("L"), v("V"), v("F")]),
      "forEach",
      [
        v((letter : V, i : V) => {
          @host.invoke(rect, [
            a,
            @host.combine(v(25), v(number(i) * number(v(61)))),
            v(94),
            v(49),
            v(62),
            @host.lookup(
              @host.sequence([v("#e5d9f5"), v("#f4e4be"), v("#d7e9e5")]),
              v(number(i) % number(v(3))),
            ),
            v("none"),
            v(5),
          ])
          |> ignore
          @host.invoke(text, [
            a,
            @host.combine(v(49), v(number(i) * number(v(61)))),
            v(136),
            letter,
            v(29),
            @web.opt(c, "ink"),
            v("middle"),
            v(650),
          ])
          |> ignore
          @web.undef()
        }),
      ],
    )
    |> ignore
    let b : V = @host.invoke(stage, [root, v(2)])
    @host.invoke(text, [
      b,
      v(210),
      v(266),
      v("AlphaFold"),
      v(35),
      @web.opt(c, "model"),
      v("middle"),
      v(650),
    ])
    |> ignore
    @host.invoke(arrow, [b, v(400), v(215), v(523), v(215)]) |> ignore
    let d : V = @host.invoke(stage, [root, v(3)])
    let points : V = @host.sequence([])
    for i = v(0); truthy(v(number(i) < number(v(180)))); i = v(number(i) + 1.0) {
      let t : V = v(
        number(
          v(
            number(v(number(i) / number(v(179)))) *
            number(@web.opt(@web.global("Math"), "PI")),
          ),
        ) *
        number(v(5)),
      )
      let x : V = @host.combine(
        @host.combine(
          v(785),
          v(
            number(@web.call(@web.global("Math"), "cos", [t])) *
            number(
              v(
                number(v(132)) -
                number(
                  v(
                    number(v(45)) *
                    number(
                      @web.call(@web.global("Math"), "sin", [
                        v(number(t) * number(v(0.4))),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        v(
          number(
            @web.call(@web.global("Math"), "sin", [
              v(number(t) * number(v(0.5))),
            ]),
          ) *
          number(v(45)),
        ),
      )
      let y : V = @host.combine(
        @host.combine(
          v(202),
          v(number(@web.call(@web.global("Math"), "sin", [t])) * number(v(96))),
        ),
        v(
          number(
            @web.call(@web.global("Math"), "cos", [
              v(number(t) * number(v(0.5))),
            ]),
          ) *
          number(v(38)),
        ),
      )
      @web.call(points, "push", [
        v(
          string(if truthy(i) { v("L") } else { v("M") }) +
          string(@web.call(x, "toFixed", [v(1)])) +
          " " +
          string(@web.call(y, "toFixed", [v(1)])),
        ),
      ])
      |> ignore
    }
    @host.invoke(path, [
      d,
      @web.call(points, "join", [v(" ")]),
      @web.opt(c, "model"),
      v(8),
      v("none"),
      obj([("class", v("st-protein")), ("pathLength", v(100))]),
    ])
    |> ignore
    @host.invoke(text, [
      d,
      v(790),
      v(358),
      @host.invoke(say, [
        v("同一条链，在空间中排列"),
        v("The same chain, arranged in space"),
      ]),
      v(24),
      @web.opt(c, "ink"),
      v("middle"),
      v(600),
    ])
    |> ignore
    @host.invoke(text, [
      d,
      v(790),
      v(396),
      @host.invoke(say, [
        v("曲线示意形状；不是折叠过程动画。"),
        v("A shape illustration, not a folding simulation."),
      ]),
      v(20),
      @web.opt(c, "muted"),
      v("middle"),
    ])
    |> ignore
    return v(true)
  }
  @web.call(@web.opt(root, "classList"), "remove", [v("studio-svg")]) |> ignore
  return v(false)
}

///|
fn controls(diagram : V, locale : V, advance : V, arg_3 : V) -> V {
  let before : V = @host.default_value(arg_3, () => v(() => @web.undef()))
  let study : V = @web.opt(diagram, "studio")
  if truthy(v(!truthy(@web.opt(study, "kind")))) {
    return @values.absent
  }
  let en : V = v(same(locale, v("en")))
  let root : V = @web.call(@web.global("document"), "createElement", [v("span")])
  @host.put(root, "className", v("studio-controls")) |> ignore
  let button : V = v((label : V, run : V) => {
    let b : V = @web.call(@web.global("document"), "createElement", [
      v("button"),
    ])
    @host.put(b, "type", v("button")) |> ignore
    @host.put(b, "textContent", label) |> ignore
    @web.call(b, "addEventListener", [
      v("click"),
      v(() => {
        @host.invoke(before, []) |> ignore
        @host.invoke(run, []) |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    @web.call(root, "append", [b]) |> ignore
    @web.undef()
  })
  if truthy(v(same(@web.opt(study, "kind"), v("sampling")))) {
    let label : V = @web.call(@web.global("document"), "createElement", [
      v("label"),
    ])
    @host.put(
      label,
      "textContent",
      if truthy(en) {
        v("Temperature ")
      } else {
        v("温度 ")
      },
    )
    |> ignore
    let input : V = @web.call(@web.global("document"), "createElement", [
      v("input"),
    ])
    @host.put(input, "type", v("range")) |> ignore
    @host.put(input, "min", v("0.5")) |> ignore
    @host.put(input, "max", v("2")) |> ignore
    @host.put(input, "step", v("0.1")) |> ignore
    @host.put(input, "value", v("1")) |> ignore
    @web.call(input, "setAttribute", [
      v("aria-label"),
      if truthy(en) {
        v("Temperature")
      } else {
        v("温度")
      },
    ])
    |> ignore
    let number : V = @web.call(@web.global("document"), "createElement", [
      v("output"),
    ])
    @host.put(number, "textContent", v("1.0")) |> ignore
    @web.call(input, "addEventListener", [
      v("input"),
      v(() => {
        @host.invoke(before, []) |> ignore
        @host.put(
          number,
          "textContent",
          @web.call(
            @host.invoke(@web.global("Number"), [@web.opt(input, "value")]),
            "toFixed",
            [v(1)],
          ),
        )
        |> ignore
        @web.call(study, "temperature", [
          @host.invoke(@web.global("Number"), [@web.opt(input, "value")]),
        ])
        |> ignore
        @host.invoke(advance, [v(2)]) |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    @web.call(label, "append", [input, number]) |> ignore
    @web.call(root, "append", [label]) |> ignore
    @host.invoke(button, [
      if truthy(en) {
        v("Sample a token")
      } else {
        v("抽样一个 Token")
      },
      v(() => {
        @web.call(study, "sample", []) |> ignore
        @host.invoke(advance, [v(3)]) |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    @host.put(
      root,
      "reset",
      v(() => {
        @host.put(input, "value", v("1")) |> ignore
        @host.put(number, "textContent", v("1.0")) |> ignore
        @web.call(study, "temperature", [v(1)]) |> ignore
        @web.undef()
      }),
    )
    |> ignore
  } else if truthy(v(same(@web.opt(study, "kind"), v("training")))) {
    @host.invoke(button, [
      if truthy(en) {
        v("Train one more step")
      } else {
        v("再训练一步")
      },
      v(() => {
        @web.call(study, "train", []) |> ignore
        @host.invoke(advance, [v(3)]) |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    @host.put(root, "reset", v(() => @web.call(study, "reset", []))) |> ignore
  } else if truthy(v(same(@web.opt(study, "kind"), v("code")))) {
    @host.invoke(button, [
      if truthy(en) {
        v("Run the example")
      } else {
        v("运行这段示例")
      },
      v(() => {
        @web.call(study, "run", []) |> ignore
        @host.invoke(advance, [v(2)]) |> ignore
        @web.undef()
      }),
    ])
    |> ignore
  } else if truthy(v(same(@web.opt(study, "kind"), v("attention")))) {
    @host.invoke(button, [
      if truthy(en) {
        v("Swap the weights")
      } else {
        v("交换权重")
      },
      v(() => {
        @web.call(study, "toggle", []) |> ignore
        @host.invoke(advance, [v(3)]) |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    @host.put(root, "reset", v(() => @web.call(study, "reset", []))) |> ignore
  } else if truthy(v(same(@web.opt(study, "kind"), v("weather")))) {
    let label : V = @web.call(@web.global("document"), "createElement", [
      v("label"),
    ])
    @host.put(
      label,
      "textContent",
      if truthy(en) {
        v("Tool result ")
      } else {
        v("工具结果 ")
      },
    )
    |> ignore
    let select : V = @web.call(@web.global("document"), "createElement", [
      v("select"),
    ])
    @web.call(select, "setAttribute", [
      v("aria-label"),
      if truthy(en) {
        v("Weather result")
      } else {
        v("天气结果")
      },
    ])
    |> ignore
    @web.call(
      @host.sequence([
        @host.sequence([
          v("rain"),
          if truthy(en) {
            v("Rain")
          } else {
            v("下雨")
          },
        ]),
        @host.sequence([
          v("clear"),
          if truthy(en) {
            v("Clear")
          } else {
            v("晴天")
          },
        ]),
      ]),
      "forEach",
      [
        v((arg_0 : V) => {
          let group_58144 : V = arg_0
          let v_value : V = @web.opt(group_58144, "0")
          let t : V = @web.opt(group_58144, "1")
          let o : V = @web.call(@web.global("document"), "createElement", [
            v("option"),
          ])
          @host.put(o, "value", v_value) |> ignore
          @host.put(o, "textContent", t) |> ignore
          @web.call(select, "append", [o]) |> ignore
          @web.undef()
        }),
      ],
    )
    |> ignore
    @web.call(select, "addEventListener", [
      v("change"),
      v(() => {
        @host.invoke(before, []) |> ignore
        @web.call(study, "set", [v(same(@web.opt(select, "value"), v("rain")))])
        |> ignore
        @host.invoke(advance, [v(4)]) |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    @web.call(label, "append", [select]) |> ignore
    @web.call(root, "append", [label]) |> ignore
    @host.put(
      root,
      "reset",
      v(() => {
        @host.put(select, "value", v("rain")) |> ignore
        @web.call(study, "reset", []) |> ignore
        @web.undef()
      }),
    )
    |> ignore
  } else if truthy(v(same(@web.opt(study, "kind"), v("batching")))) {
    let count : V = @web.call(@web.global("document"), "createElement", [
      v("output"),
    ])
    @web.call(count, "setAttribute", [v("aria-live"), v("polite")]) |> ignore
    @host.put(
      study,
      "onRound",
      v((tick : V) => {
        @host.put(
          count,
          "textContent",
          if truthy(en) {
            v("Round " + string(tick) + " / 7")
          } else {
            v("第 " + string(tick) + " / 7 轮")
          },
        )
        |> ignore
        @web.undef()
      }),
    )
    |> ignore
    @web.call(study, "onRound", [v(0)]) |> ignore
    @host.invoke(button, [
      if truthy(en) {
        v("Compute one round")
      } else {
        v("计算一轮")
      },
      v(() => {
        let tick : V = @web.call(study, "next", [])
        @host.invoke(advance, [
          if truthy(v(number(tick) >= number(v(7)))) {
            v(3)
          } else {
            v(2)
          },
        ])
        |> ignore
        @web.undef()
      }),
    ])
    |> ignore
    @web.call(root, "append", [count]) |> ignore
    @host.put(root, "reset", v(() => @web.call(study, "reset", []))) |> ignore
  }
  return root
}

///|
#export_name("install")
pub fn install() -> V {
  obj([
    ("render", v(render)),
    ("controls", v(controls)),
    ("probabilities", probabilities),
    ("choose", choose),
    ("trainingStep", training_step),
    ("sortExample", sort_example),
    ("scheduling", v(scheduling)),
    ("weekendChoice", weekend_choice),
    ("weightedMix", weighted_mix),
  ])
}
