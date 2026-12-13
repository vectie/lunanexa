///|
using @values {type V, v, truthy, number, string, obj}

///|
using @host {same}

///|
let neuron : V = v((arg_0 : V) => {
  let x : V = @host.default_value(arg_0, () => v(2))
  let sum : V = @host.combine(v(number(x) * number(v(0.5))), v(0.2))
  return obj([
    ("sum", sum),
    ("output", @web.call(@web.global("Math"), "max", [v(0), sum])),
  ])
})

///|
let probability_loss : V = v((p : V) => {
  v(-number(@web.call(@web.global("Math"), "log", [p])))
})

///|
let advantages : V = v((rewards : V) => {
  let baseline : V = v(
    number(
      @web.call(rewards, "reduce", [
        v((a : V, b : V) => @host.combine(a, b)),
        v(0),
      ]),
    ) /
    number(@web.opt(rewards, "length")),
  )
  return obj([
    ("baseline", baseline),
    (
      "values",
      @web.call(rewards, "map", [v((r : V) => v(number(r) - number(baseline)))]),
    ),
  ])
})

///|
let allocation : V = v((n : V) => {
  let d : V = v(number(v(16)) / number(n))
  return obj([
    ("n", n),
    ("d", d),
    (
      "loss",
      @host.combine(
        @web.call(@web.global("Math"), "pow", [n, v(-number(v(0.5)))]),
        @web.call(@web.global("Math"), "pow", [d, v(-number(v(0.5)))]),
      ),
    ),
  ])
})

///|
let route : V = v((scores : V) => {
  let selected : V = @web.call(
    @web.call(
      @web.call(scores, "map", [v((s : V, i : V) => obj([("s", s), ("i", i)]))]),
      "sort",
      [
        v((a : V, b : V) => {
          v(number(@web.opt(b, "s")) - number(@web.opt(a, "s")))
        }),
      ],
    ),
    "slice",
    [v(0), v(2)],
  )
  let sum : V = @web.call(selected, "reduce", [
    v((a : V, b : V) => @host.combine(a, @web.opt(b, "s"))),
    v(0),
  ])
  let weights : V = @web.call(scores, "map", [
    v((s : V, i : V) => {
      if truthy(
          @web.call(selected, "some", [
            v((v_value : V) => v(same(@web.opt(v_value, "i"), i))),
          ]),
        ) {
        v(number(s) / number(sum))
      } else {
        v(0)
      }
    }),
  ])
  return obj([
    (
      "selected",
      @web.call(selected, "map", [v((v_value : V) => @web.opt(v_value, "i"))]),
    ),
    ("weights", weights),
    (
      "output",
      @web.call(weights, "reduce", [
        v((s : V, w : V, i : V) => {
          @host.combine(
            s,
            v(
              number(w) *
              number(@host.lookup(@host.sequence([v(2), v(9), v(4), v(7)]), i)),
            ),
          )
        }),
        v(0),
      ]),
    ),
  ])
})

///|
let quantize : V = v((values : V, step : V) => {
  @web.call(values, "map", [
    v((value : V) => {
      let raw : V = @web.call(@web.global("Math"), "round", [
        v(number(value) / number(step)),
      ])
      let code : V = @web.call(@web.global("Math"), "max", [
        v(-number(v(8))),
        @web.call(@web.global("Math"), "min", [v(7), raw]),
      ])
      let restored : V = v(number(code) * number(step))
      return obj([
        ("value", value),
        ("raw", raw),
        ("code", code),
        ("restored", restored),
        (
          "error",
          @web.call(@web.global("Math"), "abs", [
            v(number(restored) - number(value)),
          ]),
        ),
        ("clipped", v(!same(raw, code))),
      ])
    }),
  ])
})

///|
fn render(root : V, visual : V, locale : V, h : V) -> V {
  if truthy(v(!same(@web.opt(visual, "type"), v("board")))) {
    return v(false)
  }
  let group_1130 : V = h
  let svg : V = @web.opt(group_1130, "svg")
  let svg_text : V = @web.opt(group_1130, "svgText")
  let stage : V = @web.opt(group_1130, "stage")
  let arrow : V = @web.opt(group_1130, "arrow")
  let pick : V = @web.opt(group_1130, "pick")
  let en : V = v(same(locale, v("en")))
  let say : V = v((zh : V, english : V) => if truthy(en) { english } else { zh })
  let c : V = obj([
    ("ink", v("#172945")),
    ("muted", v("#64748b")),
    ("line", v("#cbd5e1")),
    ("purple", v("#7965c7")),
    ("teal", v("#26947e")),
    ("blue", v("#338ea7")),
    ("red", v("#c86b67")),
  ])
  let text : V = v((p : V, x : V, y : V, s : V, arg_4 : V, arg_5 : V, arg_6 : V) => {
    let size : V = @host.default_value(arg_4, () => v(24))
    let fill : V = @host.default_value(arg_5, () => @web.opt(c, "ink"))
    let anchor : V = @host.default_value(arg_6, () => v("start"))
    let node : V = @host.invoke(svg_text, [p, x, y, s, size, anchor])
    @web.call(node, "setAttribute", [v("fill"), fill]) |> ignore
    return node
  })
  let rect : V = v((
    p : V,
    x : V,
    y : V,
    w : V,
    height : V,
    arg_5 : V,
    arg_6 : V,
  ) => {
    let fill : V = @host.default_value(arg_5, () => v("#fff"))
    let stroke : V = @host.default_value(arg_6, () => @web.opt(c, "line"))
    let node : V = @host.invoke(svg, [
      v("rect"),
      obj([
        ("x", x),
        ("y", y),
        ("width", w),
        ("height", height),
        ("rx", v(8)),
        ("fill", fill),
        ("stroke", stroke),
      ]),
    ])
    @web.call(p, "append", [node]) |> ignore
    return node
  })
  let line : V = v((p : V, x1 : V, y1 : V, x2 : V, y2 : V, arg_5 : V, arg_6 : V) => {
    let color : V = @host.default_value(arg_5, () => @web.opt(c, "line"))
    let width : V = @host.default_value(arg_6, () => v(2))
    let node : V = @host.invoke(svg, [
      v("line"),
      obj([
        ("x1", x1),
        ("y1", y1),
        ("x2", x2),
        ("y2", y2),
        ("stroke", color),
        ("stroke-width", width),
      ]),
    ])
    @web.call(p, "append", [node]) |> ignore
    return node
  })
  let card : V = v((
    p : V,
    x : V,
    y : V,
    w : V,
    title : V,
    detail : V,
    arg_6 : V,
  ) => {
    let color : V = @host.default_value(arg_6, () => @web.opt(c, "blue"))
    @host.invoke(rect, [p, x, y, w, v(112), v("#fff"), color]) |> ignore
    @host.invoke(text, [
      p,
      @host.combine(x, v(18)),
      @host.combine(y, v(38)),
      title,
      v(25),
      color,
    ])
    |> ignore
    @host.invoke(text, [
      p,
      @host.combine(x, v(18)),
      @host.combine(y, v(80)),
      detail,
      v(23),
    ])
    |> ignore
    @web.undef()
  })
  let mut current : V = v(1)
  let mut progress : V = v(1)
  let mut input : V = v(2)
  let mut n : V = v(4)
  let mut token : V = v("A")
  let mut step : V = v(0.25)
  let layers : V = @host.sequence([
    @host.invoke(stage, [root, v(1)]),
    @host.invoke(stage, [root, v(2)]),
    @host.invoke(stage, [root, v(3)]),
    @host.invoke(stage, [root, v(4)]),
  ])
  let clear : V = v(() => {
    @web.call(layers, "forEach", [
      v((g : V) => @web.call(g, "replaceChildren", [])),
    ])
  })
  let fmt : V = v((v_value : V, arg_1 : V) => {
    let d : V = @host.default_value(arg_1, () => v(3))
    @web.call(
      @host.invoke(@web.global("Number"), [@web.call(v_value, "toFixed", [d])]),
      "toString",
      [],
    )
  })
  fn draw() -> V {
    @host.invoke(clear, []) |> ignore
    let group_2229 : V = layers
    let a : V = @web.opt(group_2229, "0")
    let b : V = @web.opt(group_2229, "1")
    let d : V = @web.opt(group_2229, "2")
    let e : V = @web.opt(group_2229, "3")
    let key : V = @web.opt(visual, "diagram")
    if truthy(v(same(key, v("neuron")))) {
      @host.invoke(card, [
        a,
        v(30),
        v(50),
        v(235),
        @host.invoke(say, [v("输入 x₁"), v("Input x₁")]),
        v(string(input) + " × 0.5"),
        @web.opt(c, "purple"),
      ])
      |> ignore
      @host.invoke(card, [
        a,
        v(30),
        v(235),
        v(235),
        @host.invoke(say, [v("输入 x₂"), v("Input x₂")]),
        v("1 × 0.2"),
        @web.opt(c, "purple"),
      ])
      |> ignore
      @host.invoke(arrow, [b, v(275), v(108), v(420), v(190)]) |> ignore
      @host.invoke(arrow, [b, v(275), v(290), v(420), v(230)]) |> ignore
      let v_value : V = @host.invoke(neuron, [input])
      let p : V = if truthy(v(same(current, v(2)))) { progress } else { v(1) }
      @host.invoke(card, [
        b,
        v(435),
        v(150),
        v(265),
        @host.invoke(say, [v("加权和 + 偏置"), v("Sum + bias")]),
        v(
          string(
            @host.invoke(fmt, [v(number(@web.opt(v_value, "sum")) * number(p))]),
          ) +
          " + 0",
        ),
        @web.opt(c, "blue"),
      ])
      |> ignore
      @host.invoke(arrow, [d, v(710), v(205), v(790), v(205)]) |> ignore
      @host.invoke(card, [
        d,
        v(800),
        v(150),
        v(265),
        v("ReLU"),
        v(
          "max(0, " +
          string(@host.invoke(fmt, [@web.opt(v_value, "sum")])) +
          ")",
        ),
        @web.opt(c, "teal"),
      ])
      |> ignore
      @host.invoke(text, [
        d,
        v(820),
        v(330),
        v(
          string(@host.invoke(say, [v("输出"), v("Output")])) +
          " = " +
          string(@host.invoke(fmt, [@web.opt(v_value, "output")])),
        ),
        v(30),
        @web.opt(c, "teal"),
      ])
      |> ignore
    } else if truthy(v(same(key, v("probability")))) {
      @host.invoke(text, [
        a,
        v(35),
        v(48),
        @host.invoke(say, [
          v("前文：离离 → 真实后续：原"),
          v("Prefix: 离离 → observed next: 原"),
        ]),
        v(28),
      ])
      |> ignore
      let p : V = if truthy(v(same(current, v(3)))) { progress } else { v(0) }
      let values : V = @host.sequence([
        v(number(v(0.6)) - number(v(number(v(0.4)) * number(p)))),
        v(0.1),
        @host.combine(v(0.2), v(number(v(0.4)) * number(p))),
        v(0.1),
      ])
      @web.call(
        @host.sequence([v("草"), v("上"), v("原"), v("木")]),
        "forEach",
        [
          v((s : V, i : V) => {
            let y : V = @host.combine(v(95), v(number(i) * number(v(65))))
            @host.invoke(text, [b, v(50), @host.combine(y, v(28)), s, v(28)])
            |> ignore
            @host.invoke(rect, [
              b,
              v(120),
              y,
              v(number(v(580)) * number(@host.lookup(values, i))),
              v(35),
              if truthy(v(same(i, v(2)))) {
                @web.opt(c, "teal")
              } else {
                @web.opt(c, "purple")
              },
              v("none"),
            ])
            |> ignore
            @host.invoke(text, [
              b,
              v(735),
              @host.combine(y, v(27)),
              v(
                string(
                  @host.invoke(fmt, [
                    v(number(@host.lookup(values, i)) * number(v(100))),
                    v(0),
                  ]),
                ) +
                "%",
              ),
              v(24),
            ])
            |> ignore
            @host.invoke(text, [
              b,
              v(885),
              @host.combine(y, v(27)),
              v(
                "target = " +
                string(if truthy(v(same(i, v(2)))) { v(1) } else { v(0) }),
              ),
              v(23),
              if truthy(v(same(i, v(2)))) {
                @web.opt(c, "teal")
              } else {
                @web.opt(c, "muted")
              },
            ])
            |> ignore
            @web.undef()
          }),
        ],
      )
      |> ignore
      @host.invoke(text, [
        d,
        v(55),
        v(395),
        v(
          "−ln(" +
          string(@host.invoke(fmt, [@host.lookup(values, v(2))])) +
          ") = " +
          string(
            @web.call(
              @host.invoke(probability_loss, [@host.lookup(values, v(2))]),
              "toFixed",
              [v(3)],
            ),
          ),
        ),
        v(30),
        @web.opt(c, "teal"),
      ])
      |> ignore
      @host.invoke(text, [
        d,
        v(570),
        v(395),
        @host.invoke(say, [
          v("目标概率 ↑，损失 ↓"),
          v("Target probability ↑, loss ↓"),
        ]),
        v(24),
      ])
      |> ignore
    } else if truthy(v(same(key, v("reward")))) {
      @host.invoke(text, [
        a,
        v(35),
        v(42),
        @host.invoke(say, [
          v("要求：保留“周四交初稿”"),
          v("Requirement: retain “draft due Thursday”"),
        ]),
        v(27),
      ])
      |> ignore
      @host.invoke(card, [
        a,
        v(35),
        v(85),
        v(485),
        @host.invoke(say, [
          v("回答 A：周四交初稿"),
          v("A: Draft due Thursday"),
        ]),
        @host.invoke(say, [v("包含日期"), v("Date included")]),
        @web.opt(c, "teal"),
      ])
      |> ignore
      @host.invoke(card, [
        a,
        v(575),
        v(85),
        v(485),
        @host.invoke(say, [v("回答 B：交初稿"), v("B: Submit a draft")]),
        @host.invoke(say, [v("遗漏日期"), v("Date omitted")]),
        @web.opt(c, "red"),
      ])
      |> ignore
      @host.invoke(text, [
        b,
        v(65),
        v(250),
        v("reward = 1"),
        v(29),
        @web.opt(c, "teal"),
      ])
      |> ignore
      @host.invoke(text, [
        b,
        v(605),
        v(250),
        v("reward = 0"),
        v(29),
        @web.opt(c, "red"),
      ])
      |> ignore
      let v_value : V = @host.invoke(advantages, [@host.sequence([v(1), v(0)])])
      let p : V = if truthy(v(same(current, v(3)))) { progress } else { v(1) }
      @host.invoke(text, [
        d,
        v(65),
        v(305),
        v(
          "1 − " +
          string(
            @host.invoke(fmt, [
              v(number(@web.opt(v_value, "baseline")) * number(p)),
            ]),
          ) +
          " = +" +
          string(
            @host.invoke(fmt, [
              v(
                number(v(1)) -
                number(v(number(@web.opt(v_value, "baseline")) * number(p))),
              ),
            ]),
          ),
        ),
        v(28),
        @web.opt(c, "teal"),
      ])
      |> ignore
      @host.invoke(text, [
        d,
        v(605),
        v(305),
        v(
          "0 − " +
          string(
            @host.invoke(fmt, [
              v(number(@web.opt(v_value, "baseline")) * number(p)),
            ]),
          ) +
          " = −" +
          string(
            @host.invoke(fmt, [
              v(number(@web.opt(v_value, "baseline")) * number(p)),
            ]),
          ),
        ),
        v(28),
        @web.opt(c, "red"),
      ])
      |> ignore
      @host.invoke(text, [
        e,
        v(65),
        v(377),
        @host.invoke(say, [
          v("正优势：鼓励该行为"),
          v("Positive advantage: favor behavior"),
        ]),
        v(23),
        @web.opt(c, "teal"),
      ])
      |> ignore
      @host.invoke(text, [
        e,
        v(605),
        v(377),
        @host.invoke(say, [
          v("负优势：反向学习信号"),
          v("Negative: opposite learning signal"),
        ]),
        v(23),
        @web.opt(c, "red"),
      ])
      |> ignore
    } else if truthy(v(same(key, v("scaling")))) {
      @host.invoke(text, [
        a,
        v(35),
        v(45),
        @host.invoke(say, [
          v("同一个示意预算：N × D = 16"),
          v("Same illustrative budget: N × D = 16"),
        ]),
        v(28),
      ])
      |> ignore
      let v_value : V = @host.invoke(allocation, [n])
      @host.invoke(card, [
        b,
        v(35),
        v(85),
        v(280),
        v("N = " + string(n)),
        @host.invoke(say, [v("相对模型规模"), v("Relative model size")]),
        @web.opt(c, "purple"),
      ])
      |> ignore
      @host.invoke(card, [
        b,
        v(35),
        v(235),
        v(280),
        v("D = " + string(@host.invoke(fmt, [@web.opt(v_value, "d")]))),
        @host.invoke(say, [v("相对数据量"), v("Relative data size")]),
        @web.opt(c, "blue"),
      ])
      |> ignore
      @host.invoke(line, [d, v(420), v(330), v(1040), v(330)]) |> ignore
      @host.invoke(line, [d, v(420), v(330), v(420), v(85)]) |> ignore
      @host.invoke(text, [
        d,
        v(430),
        v(78),
        @host.invoke(say, [
          v("玩具损失（越低越好）"),
          v("Toy loss (lower is better)"),
        ]),
        v(23),
      ])
      |> ignore
      let ns : V = @host.sequence([v(1), v(2), v(4), v(8), v(16)])
      let x : V = v((i : V) => {
        @host.combine(v(465), v(number(i) * number(v(135))))
      })
      let y : V = v((value : V) => {
        v(
          number(v(330)) -
          number(v(number(v(number(value) - number(v(0.9)))) * number(v(400)))),
        )
      })
      @web.call(ns, "forEach", [
        v((value : V, i : V) => {
          let l : V = @web.opt(@host.invoke(allocation, [value]), "loss")
          if truthy(i) {
            @host.invoke(line, [
              d,
              @host.invoke(x, [v(number(i) - number(v(1)))]),
              @host.invoke(y, [
                @web.opt(
                  @host.invoke(allocation, [
                    @host.lookup(ns, v(number(i) - number(v(1)))),
                  ]),
                  "loss",
                ),
              ]),
              @host.invoke(x, [i]),
              @host.invoke(y, [l]),
              @web.opt(c, "line"),
              v(3),
            ])
            |> ignore
          }
          @host.invoke(rect, [
            d,
            v(number(@host.invoke(x, [i])) - number(v(6))),
            v(number(@host.invoke(y, [l])) - number(v(6))),
            v(12),
            v(12),
            if truthy(v(same(value, n))) {
              @web.opt(c, "teal")
            } else {
              @web.opt(c, "purple")
            },
            v("none"),
          ])
          |> ignore
          @host.invoke(text, [
            d,
            @host.invoke(x, [i]),
            v(365),
            @host.invoke(@web.global("String"), [value]),
            v(22),
            @web.opt(c, "ink"),
            v("middle"),
          ])
          |> ignore
          @web.undef()
        }),
      ])
      |> ignore
      @host.invoke(text, [
        d,
        v(600),
        v(405),
        v(
          "N = " +
          string(n) +
          "  ·  loss = " +
          string(@web.call(@web.opt(v_value, "loss"), "toFixed", [v(3)])),
        ),
        v(25),
        @web.opt(c, "teal"),
      ])
      |> ignore
    } else if truthy(v(same(key, v("interconnect")))) {
      @web.call(@host.sequence([v(0), v(1), v(2), v(3)]), "forEach", [
        v((i : V) => {
          @host.invoke(card, [
            a,
            @host.combine(v(20), v(number(i) * number(v(275)))),
            v(55),
            v(245),
            v("GPU " + string(@host.combine(i, v(1)))),
            v(
              string(@host.invoke(say, [v("权重分片"), v("Weight shard")])) +
              " " +
              string(@host.combine(i, v(1))),
            ),
            @web.opt(c, "purple"),
          ])
          |> ignore
          @host.invoke(text, [
            a,
            @host.combine(v(35), v(number(i) * number(v(275)))),
            v(195),
            v("4 GB"),
            v(24),
            @web.opt(c, "muted"),
          ])
          |> ignore
          if truthy(v(number(i) < number(v(3)))) {
            @host.invoke(line, [
              b,
              @host.combine(v(135), v(number(i) * number(v(275)))),
              v(232),
              @host.combine(v(410), v(number(i) * number(v(275)))),
              v(232),
              @web.opt(c, "blue"),
              v(4),
            ])
            |> ignore
          }
          @host.invoke(line, [
            b,
            @host.combine(v(135), v(number(i) * number(v(275)))),
            v(170),
            @host.combine(v(135), v(number(i) * number(v(275)))),
            v(232),
            @web.opt(c, "blue"),
            v(3),
          ])
          |> ignore
          @web.undef()
        }),
      ])
      |> ignore
      @host.invoke(text, [
        b,
        v(35),
        v(295),
        @host.invoke(say, [
          v("互联传递中间状态；显存仍分属各张卡"),
          v("Links move states; memory remains distributed"),
        ]),
        v(25),
      ])
      |> ignore
      @host.invoke(arrow, [d, v(960), v(235), v(960), v(340)]) |> ignore
      @host.invoke(text, [
        d,
        v(805),
        v(385),
        @host.invoke(say, [v("模型输出"), v("Model output")]),
        v(28),
        @web.opt(c, "teal"),
      ])
      |> ignore
    } else if truthy(v(same(key, v("moe")))) {
      let scores : V = if truthy(v(same(token, v("A")))) {
        @host.sequence([v(0.5), v(0.2), v(0.25), v(0.05)])
      } else {
        @host.sequence([v(0.05), v(0.45), v(0.1), v(0.4)])
      }
      let r : V = @host.invoke(route, [scores])
      let p : V = if truthy(v(same(current, v(3)))) { progress } else { v(1) }
      @host.invoke(text, [
        a,
        v(30),
        v(42),
        v("Token " + string(token)),
        v(29),
        @web.opt(c, "purple"),
      ])
      |> ignore
      @host.invoke(text, [
        a,
        v(340),
        v(42),
        @host.invoke(say, [
          v("同一个模型内的四个专家"),
          v("Four experts within one model"),
        ]),
        v(25),
      ])
      |> ignore
      @web.call(@host.sequence([v(0), v(1), v(2), v(3)]), "forEach", [
        v((i : V) => {
          let selected : V = @web.call(@web.opt(r, "selected"), "includes", [i])
          let x : V = @host.combine(v(25), v(number(i) * number(v(275))))
          @host.invoke(card, [
            a,
            x,
            v(150),
            v(240),
            v(
              string(@host.invoke(say, [v("专家"), v("Expert")])) +
              " " +
              string(@host.combine(i, v(1))),
            ),
            @host.invoke(say, [
              v("参数保留在模型中"),
              v("Parameters retained"),
            ]),
            @web.opt(c, "purple"),
          ])
          |> ignore
          @host.invoke(text, [
            b,
            @host.combine(x, v(12)),
            v(115),
            v("score " + string(@host.lookup(scores, i))),
            v(24),
          ])
          |> ignore
          if truthy(selected) {
            @host.invoke(rect, [
              d,
              x,
              v(145),
              v(240),
              v(123),
              v("none"),
              @web.opt(c, "teal"),
            ])
            |> ignore
            @host.invoke(text, [
              d,
              @host.combine(x, v(10)),
              v(310),
              v(
                string(
                  @host.invoke(fmt, [
                    v(
                      number(@host.lookup(@web.opt(r, "weights"), i)) *
                      number(p),
                    ),
                  ]),
                ) +
                " × " +
                string(
                  @host.lookup(@host.sequence([v(2), v(9), v(4), v(7)]), i),
                ),
              ),
              v(27),
              @web.opt(c, "teal"),
            ])
            |> ignore
          }
          @web.undef()
        }),
      ])
      |> ignore
      @host.invoke(text, [
        d,
        v(40),
        v(388),
        v(
          string(@host.invoke(say, [v("加权结果"), v("Weighted output")])) +
          " = " +
          string(
            @host.invoke(fmt, [v(number(@web.opt(r, "output")) * number(p))]),
          ),
        ),
        v(29),
        @web.opt(c, "teal"),
      ])
      |> ignore
      @host.invoke(text, [
        e,
        v(700),
        v(388),
        @host.invoke(say, [
          v("下一片段 → 重新路由"),
          v("Next token → route again"),
        ]),
        v(23),
        @web.opt(c, "blue"),
      ])
      |> ignore
    } else if truthy(v(same(key, v("quantization")))) {
      let values : V = @host.invoke(quantize, [
        @host.sequence([v(1.23), v(-number(v(0.78))), v(0.41)]),
        step,
      ])
      let columns : V = @host.sequence([v(40), v(290), v(565), v(855)])
      @web.call(
        @host.sequence([
          @host.invoke(say, [v("原值"), v("Original")]),
          @host.invoke(say, [v("除步长、取整"), v("Divide, round")]),
          @host.invoke(say, [v("4 位码 −8…7"), v("4-bit code −8…7")]),
          @host.invoke(say, [v("重建 / 误差"), v("Restored / error")]),
        ]),
        "forEach",
        [
          v((s : V, i : V) => {
            @host.invoke(text, [
              if truthy(v(same(i, v(0)))) {
                a
              } else if truthy(v(same(i, v(3)))) {
                d
              } else {
                b
              },
              @host.lookup(columns, i),
              v(60),
              s,
              v(23),
            ])
          }),
        ],
      )
      |> ignore
      @web.call(values, "forEach", [
        v((v_value : V, i : V) => {
          let y : V = @host.combine(v(135), v(number(i) * number(v(85))))
          @host.invoke(text, [
            a,
            @host.lookup(columns, v(0)),
            y,
            @host.invoke(@web.global("String"), [@web.opt(v_value, "value")]),
            v(31),
          ])
          |> ignore
          @host.invoke(text, [
            b,
            @host.lookup(columns, v(1)),
            y,
            v(
              string(
                @host.invoke(fmt, [
                  v(number(@web.opt(v_value, "value")) / number(step)),
                ]),
              ) +
              " → " +
              string(@web.opt(v_value, "raw")),
            ),
            v(25),
          ])
          |> ignore
          @host.invoke(text, [
            b,
            @host.lookup(columns, v(2)),
            y,
            v(
              string(@web.opt(v_value, "code")) +
              string(
                if truthy(@web.opt(v_value, "clipped")) {
                  @host.invoke(say, [v("（截断）"), v(" (clip)")])
                } else {
                  v("")
                },
              ),
            ),
            v(25),
            if truthy(@web.opt(v_value, "clipped")) {
              @web.opt(c, "red")
            } else {
              @web.opt(c, "purple")
            },
          ])
          |> ignore
          let p : V = if truthy(v(same(current, v(3)))) {
            progress
          } else {
            v(1)
          }
          let restored : V = @host.combine(
            @web.opt(v_value, "value"),
            v(
              number(
                v(
                  number(@web.opt(v_value, "restored")) -
                  number(@web.opt(v_value, "value")),
                ),
              ) *
              number(p),
            ),
          )
          @host.invoke(text, [
            d,
            @host.lookup(columns, v(3)),
            y,
            v(
              string(@host.invoke(fmt, [restored])) +
              " / " +
              string(
                @host.invoke(fmt, [
                  @web.call(@web.global("Math"), "abs", [
                    v(number(restored) - number(@web.opt(v_value, "value"))),
                  ]),
                ]),
              ),
            ),
            v(25),
            @web.opt(c, "teal"),
          ])
          |> ignore
          @web.undef()
        }),
      ])
      |> ignore
      @host.invoke(text, [
        a,
        v(40),
        v(405),
        v(
          string(@host.invoke(say, [v("步长"), v("Step")])) +
          " = " +
          string(step),
        ),
        v(25),
        @web.opt(c, "blue"),
      ])
      |> ignore
      @host.invoke(text, [
        d,
        v(420),
        v(405),
        @host.invoke(say, [
          v("重建 = 整数码 × 步长"),
          v("Restored = code × step"),
        ]),
        v(25),
      ])
      |> ignore
    } else if truthy(v(same(key, v("evaluation")))) {
      let rows : V = @host.sequence([
        @host.sequence([
          @host.invoke(say, [v("抽取日期"), v("Extract date")]),
          @host.invoke(say, [
            v("与原文日期相同"),
            v("Matches source date"),
          ]),
          v("✓"),
        ]),
        @host.sequence([
          @host.invoke(say, [v("修复排序"), v("Fix sorting")]),
          @host.invoke(say, [
            v("通过数字排序用例"),
            v("Passes numeric sort cases"),
          ]),
          v("×"),
        ]),
        @host.sequence([
          @host.invoke(say, [v("检索制度"), v("Retrieve policy")]),
          @host.invoke(say, [
            v("引用对应段落"),
            v("Cites matching passage"),
          ]),
          v("✓"),
        ]),
      ])
      @web.call(rows, "forEach", [
        v((row : V, i : V) => {
          let y : V = @host.combine(v(45), v(number(i) * number(v(103))))
          @host.invoke(text, [
            a,
            v(30),
            @host.combine(y, v(35)),
            @host.lookup(row, v(0)),
            v(26),
          ])
          |> ignore
          @host.invoke(text, [
            a,
            v(255),
            @host.combine(y, v(35)),
            @host.lookup(row, v(1)),
            v(23),
          ])
          |> ignore
          @host.invoke(arrow, [
            b,
            v(640),
            @host.combine(y, v(26)),
            v(785),
            @host.combine(y, v(26)),
          ])
          |> ignore
          @host.invoke(text, [
            b,
            v(800),
            @host.combine(y, v(35)),
            @host.invoke(say, [v("运行"), v("Run")]),
            v(24),
          ])
          |> ignore
          @host.invoke(text, [
            d,
            v(1000),
            @host.combine(y, v(35)),
            @host.lookup(row, v(2)),
            v(36),
            if truthy(v(same(i, v(1)))) {
              @web.opt(c, "red")
            } else {
              @web.opt(c, "teal")
            },
          ])
          |> ignore
          @web.undef()
        }),
      ])
      |> ignore
      @host.invoke(text, [
        d,
        v(45),
        v(395),
        @host.invoke(say, [
          v("合成样例：2 / 3 完成；保留失败项、时间与用量"),
          v("Synthetic: 2 / 3 complete; keep failures, time and usage"),
        ]),
        v(25),
        @web.opt(c, "teal"),
      ])
      |> ignore
    } else if truthy(v(same(key, v("pairing")))) {
      @host.invoke(text, [
        a,
        v(40),
        v(45),
        @host.invoke(say, [
          v("固定任务与评分条件，逐个改变因素"),
          v("Keep task and scoring fixed; vary one factor"),
        ]),
        v(26),
      ])
      |> ignore
      let cells : V = @host.sequence([
        @host.sequence([v(40), v(105), v("A + X"), v(1)]),
        @host.sequence([v(590), v(105), v("A + Y"), v(2)]),
        @host.sequence([v(40), v(270), v("B + X"), v(3)]),
      ])
      @web.call(cells, "forEach", [
        v((arg_0 : V) => {
          let group_7973 : V = arg_0
          let x : V = @web.opt(group_7973, "0")
          let y : V = @web.opt(group_7973, "1")
          let label : V = @web.opt(group_7973, "2")
          let stage_number : V = @web.opt(group_7973, "3")
          let parent : V = @host.lookup(
            layers,
            v(number(stage_number) - number(v(1))),
          )
          @host.invoke(card, [
            parent,
            x,
            y,
            v(450),
            label,
            @host.invoke(say, [v("框架 + 模型"), v("Harness + model")]),
            if truthy(v(same(stage_number, v(1)))) {
              @web.opt(c, "purple")
            } else {
              @web.opt(c, "blue")
            },
          ])
          |> ignore
          @web.undef()
        }),
      ])
      |> ignore
      @host.invoke(arrow, [b, v(500), v(160), v(580), v(160)]) |> ignore
      @host.invoke(text, [
        b,
        v(600),
        v(250),
        @host.invoke(say, [
          v("只换模型 X → Y"),
          v("Change only model X → Y"),
        ]),
        v(23),
        @web.opt(c, "blue"),
      ])
      |> ignore
      @host.invoke(text, [
        d,
        v(590),
        v(340),
        @host.invoke(say, [
          v("只换框架 A → B"),
          v("Change only harness A → B"),
        ]),
        v(25),
        @web.opt(c, "blue"),
      ])
      |> ignore
    }
    @web.undef()
  }
  fn explain(value : V) -> V {
    if truthy(
        @host.then_value(v(same(@web.opt(visual, "diagram"), v("neuron"))), () => {
          v(number(value) >= number(v(2)))
        }),
      ) {
      let v_value : V = @host.invoke(neuron, [input])
      return @host.invoke(say, [
        v(
          string(input) +
          "×0.5 + 1×0.2 = " +
          string(@host.invoke(fmt, [@web.opt(v_value, "sum")])) +
          "；ReLU 取 max(0, " +
          string(@host.invoke(fmt, [@web.opt(v_value, "sum")])) +
          ") = " +
          string(@host.invoke(fmt, [@web.opt(v_value, "output")])) +
          "。",
        ),
        v(
          string(input) +
          "×0.5 + 1×0.2 = " +
          string(@host.invoke(fmt, [@web.opt(v_value, "sum")])) +
          "; ReLU gives max(0, " +
          string(@host.invoke(fmt, [@web.opt(v_value, "sum")])) +
          ") = " +
          string(@host.invoke(fmt, [@web.opt(v_value, "output")])) +
          ".",
        ),
      ])
    }
    if truthy(
        @host.then_value(v(same(@web.opt(visual, "diagram"), v("scaling"))), () => {
          v(same(value, v(3)))
        }),
      ) {
      let v_value : V = @host.invoke(allocation, [n])
      return @host.invoke(say, [
        v(
          "当前 N=" +
          string(n) +
          "、D=" +
          string(@host.invoke(fmt, [@web.opt(v_value, "d")])) +
          "，预算 N×D=16，玩具损失=" +
          string(@web.call(@web.opt(v_value, "loss"), "toFixed", [v(3)])) +
          "。比较不同分配；这不是实际模型测量。",
        ),
        v(
          "N=" +
          string(n) +
          ", D=" +
          string(@host.invoke(fmt, [@web.opt(v_value, "d")])) +
          ", N×D=16, toy loss=" +
          string(@web.call(@web.opt(v_value, "loss"), "toFixed", [v(3)])) +
          ". Compare allocations; these are not model measurements.",
        ),
      ])
    }
    if truthy(
        @host.then_value(v(same(@web.opt(visual, "diagram"), v("moe"))), () => {
          v(number(value) >= number(v(3)))
        }),
      ) {
      let r : V = @host.invoke(route, [
        if truthy(v(same(token, v("A")))) {
          @host.sequence([v(0.5), v(0.2), v(0.25), v(0.05)])
        } else {
          @host.sequence([v(0.05), v(0.45), v(0.1), v(0.4)])
        },
      ])
      return @host.invoke(say, [
        v(
          "Token " +
          string(token) +
          " 选择专家 " +
          string(
            @web.call(
              @web.call(@web.opt(r, "selected"), "map", [
                v((i : V) => @host.combine(i, v(1))),
              ]),
              "join",
              [v("、")],
            ),
          ) +
          "；归一化权重组合后得到 " +
          string(@host.invoke(fmt, [@web.opt(r, "output")])) +
          "。切换 Token，比较路线与结果。",
        ),
        v(
          "Token " +
          string(token) +
          " selects experts " +
          string(
            @web.call(
              @web.call(@web.opt(r, "selected"), "map", [
                v((i : V) => @host.combine(i, v(1))),
              ]),
              "join",
              [v(", ")],
            ),
          ) +
          "; normalized mixing gives " +
          string(@host.invoke(fmt, [@web.opt(r, "output")])) +
          ". Switch tokens to compare routes.",
        ),
      ])
    }
    if truthy(
        @host.then_value(
          v(same(@web.opt(visual, "diagram"), v("quantization"))),
          () => v(same(value, v(3))),
        ),
      ) {
      let v_value : V = @host.invoke(quantize, [
        @host.sequence([v(1.23), v(-number(v(0.78))), v(0.41)]),
        step,
      ])
      return @host.invoke(say, [
        v(
          "步长 " +
          string(step) +
          "：重建 [" +
          string(
            @web.call(
              @web.call(v_value, "map", [
                v((x : V) => @host.invoke(fmt, [@web.opt(x, "restored")])),
              ]),
              "join",
              [v(", ")],
            ),
          ) +
          "]，绝对误差 [" +
          string(
            @web.call(
              @web.call(v_value, "map", [
                v((x : V) => @host.invoke(fmt, [@web.opt(x, "error")])),
              ]),
              "join",
              [v(", ")],
            ),
          ) +
          "]。" +
          string(
            if truthy(
                @web.call(v_value, "some", [
                  v((x : V) => @web.opt(x, "clipped")),
                ]),
              ) {
              v("注意超过 4 位范围的数发生截断。")
            } else {
              v("本次没有超出 4 位编码范围。")
            },
          ),
        ),
        v(
          "Step " +
          string(step) +
          ": restored [" +
          string(
            @web.call(
              @web.call(v_value, "map", [
                v((x : V) => @host.invoke(fmt, [@web.opt(x, "restored")])),
              ]),
              "join",
              [v(", ")],
            ),
          ) +
          "], absolute errors [" +
          string(
            @web.call(
              @web.call(v_value, "map", [
                v((x : V) => @host.invoke(fmt, [@web.opt(x, "error")])),
              ]),
              "join",
              [v(", ")],
            ),
          ) +
          "]. " +
          string(
            if truthy(
                @web.call(v_value, "some", [
                  v((x : V) => @web.opt(x, "clipped")),
                ]),
              ) {
              v("Out-of-range values clip.")
            } else {
              v("No codes clip in this case.")
            },
          ),
        ),
      ])
    }
    return @host.invoke(pick, [
      @host.lookup(@web.opt(visual, "beats"), v(number(value) - number(v(1)))),
      locale,
    ])
  }
  @host.put(
    root,
    "studio",
    obj([
      ("kind", v("board-" + string(@web.opt(visual, "diagram")))),
      (
        "stage",
        v((value : V) => {
          ({
            current = value
            current
          })
          |> ignore
          ({
            progress = v(1)
            progress
          })
          |> ignore
          draw() |> ignore
          @web.undef()
        }),
      ),
      (
        "progress",
        v((value : V, p : V) => {
          ({
            current = value
            current
          })
          |> ignore
          ({
            progress = p
            progress
          })
          |> ignore
          draw() |> ignore
          @web.undef()
        }),
      ),
      ("explain", v(explain)),
      (
        "set",
        v((key : V, value : V) => {
          if truthy(v(same(key, v("input")))) {
            ({
              input = @host.invoke(@web.global("Number"), [value])
              input
            })
            |> ignore
          }
          if truthy(v(same(key, v("n")))) {
            ({
              n = @host.invoke(@web.global("Number"), [value])
              n
            })
            |> ignore
          }
          if truthy(v(same(key, v("token")))) {
            ({
              token = value
              token
            })
            |> ignore
          }
          if truthy(v(same(key, v("step")))) {
            ({
              step = @host.invoke(@web.global("Number"), [value])
              step
            })
            |> ignore
          }
          draw() |> ignore
          @web.undef()
        }),
      ),
      (
        "reset",
        v(() => {
          ({
            input = v(2)
            input
          })
          |> ignore
          ({
            n = v(4)
            n
          })
          |> ignore
          ({
            token = v("A")
            token
          })
          |> ignore
          ({
            step = v(0.25)
            step
          })
          |> ignore
          draw() |> ignore
          @web.undef()
        }),
      ),
    ]),
  )
  |> ignore
  draw() |> ignore
  return v(true)
}

///|
fn controls(diagram : V, locale : V, on_change : V, on_before_change : V) -> V {
  if truthy(
      v(
        !truthy(
          @host.optional_method(
            @web.opt(@web.opt(diagram, "studio"), "kind"),
            "startsWith",
            [v("board-")],
          ),
        ),
      ),
    ) {
    return @values.absent
  }
  let key : V = @web.call(
    @web.opt(@web.opt(diagram, "studio"), "kind"),
    "slice",
    [v(6)],
  )
  let en : V = v(same(locale, v("en")))
  let configs : V = obj([
    (
      "neuron",
      @host.sequence([
        v("input"),
        if truthy(en) {
          v("First input")
        } else {
          v("第一个输入")
        },
        @host.sequence([v(-number(v(2))), v(-number(v(1))), v(0), v(1), v(2)]),
        v(2),
        v(3),
      ]),
    ),
    (
      "scaling",
      @host.sequence([
        v("n"),
        if truthy(en) {
          v("Model size N")
        } else {
          v("模型规模 N")
        },
        @host.sequence([v(1), v(2), v(4), v(8), v(16)]),
        v(4),
        v(3),
      ]),
    ),
    (
      "moe",
      @host.sequence([
        v("token"),
        v("Token"),
        @host.sequence([v("A"), v("B")]),
        v("A"),
        v(4),
      ]),
    ),
    (
      "quantization",
      @host.sequence([
        v("step"),
        if truthy(en) {
          v("Step")
        } else {
          v("步长")
        },
        @host.sequence([v(0.125), v(0.25), v(0.5)]),
        v(0.25),
        v(3),
      ]),
    ),
  ])
  let config : V = @host.lookup(configs, key)
  if truthy(v(!truthy(config))) {
    return @values.absent
  }
  let group_10647 : V = config
  let name : V = @web.opt(group_10647, "0")
  let title : V = @web.opt(group_10647, "1")
  let values : V = @web.opt(group_10647, "2")
  let initial : V = @web.opt(group_10647, "3")
  let stage : V = @web.opt(group_10647, "4")
  let label : V = @web.call(@web.global("document"), "createElement", [
    v("label"),
  ])
  let select : V = @web.call(@web.global("document"), "createElement", [
    v("select"),
  ])
  @host.put(label, "className", v("board-control")) |> ignore
  @web.call(label, "append", [
    @web.call(@web.global("document"), "createTextNode", [
      @host.combine(title, v(" ")),
    ]),
  ])
  |> ignore
  @web.call(select, "setAttribute", [v("aria-label"), title]) |> ignore
  @web.call(values, "forEach", [
    v((value : V) => {
      let option : V = @web.call(@web.global("document"), "createElement", [
        v("option"),
      ])
      @host.put(option, "value", @host.invoke(@web.global("String"), [value]))
      |> ignore
      @host.put(
        option,
        "textContent",
        @host.invoke(@web.global("String"), [value]),
      )
      |> ignore
      @web.call(select, "append", [option]) |> ignore
      @web.undef()
    }),
  ])
  |> ignore
  @host.put(select, "value", @host.invoke(@web.global("String"), [initial]))
  |> ignore
  @web.call(label, "append", [select]) |> ignore
  @web.call(select, "addEventListener", [
    v("change"),
    v(() => {
      @host.invoke(on_before_change, []) |> ignore
      @web.call(@web.opt(diagram, "studio"), "set", [
        name,
        @web.opt(select, "value"),
      ])
      |> ignore
      @host.invoke(on_change, [stage]) |> ignore
      @web.undef()
    }),
  ])
  |> ignore
  @host.put(
    label,
    "reset",
    v(() => {
      @host.put(select, "value", @host.invoke(@web.global("String"), [initial]))
      |> ignore
      @web.call(@web.opt(diagram, "studio"), "reset", []) |> ignore
      @web.undef()
    }),
  )
  |> ignore
  return label
}

///|
#export_name("install")
pub fn install() -> V {
  obj([
    ("render", v(render)),
    ("controls", v(controls)),
    ("neuron", neuron),
    ("probabilityLoss", probability_loss),
    ("advantages", advantages),
    ("allocation", allocation),
    ("route", route),
    ("quantize", quantize),
  ])
}
