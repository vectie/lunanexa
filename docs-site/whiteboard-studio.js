// Generated from docs-site/src/whiteboard by moon run docs-site/build.mbtx
(() => {
function $_mb_0(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
var $_mb_1 = () => globalThis;
var $_mb_2 = (obj, key) => obj[key];
var $_mb_3 = (obj, key, value) => { obj[key] = value };
var $_mb_4 = (self, args) => self(...args);
var $_mb_5 = (self, key, args) => self[key](...args);
var $_mb_6 = () => new Object();
var $_mb_7 = () => null;
var $_mb_8 = (n) => Object.is(n, null);
var $_mb_9 = (n) => Object.is(n, undefined);
var $_mb_10 = (n) => Object.is(typeof n, "number");
var $_mb_11 = (n) => Object.is(typeof n, "string");
function $_mb_12(param0) {
  this.val = param0;
}
var $_mb_13 = $_mb_1();
var $_mb_14 = $_mb_15((arg_0) => {
  const x = $_mb_16(arg_0, () => $_mb_17(2));
  const sum = $_mb_18($_mb_19($_mb_20(x) * $_mb_20($_mb_19(0.5))), $_mb_19(0.2));
  return $_mb_21(new $_mb_0([{ _0: "sum", _1: sum }, { _0: "output", _1: $_mb_22($_mb_23("Math"), "max", [$_mb_17(0), sum]) }], 2));
});
var $_mb_24 = $_mb_15((p) => $_mb_19(-$_mb_20($_mb_22($_mb_23("Math"), "log", [p]))));
var $_mb_25 = $_mb_15((scores) => {
  const selected = $_mb_22($_mb_22($_mb_22(scores, "map", [$_mb_15((s, i) => $_mb_21(new $_mb_0([{ _0: "s", _1: s }, { _0: "i", _1: i }], 2)))]), "sort", [$_mb_15((a, b) => $_mb_19($_mb_20($_mb_26(b, "s")) - $_mb_20($_mb_26(a, "s"))))]), "slice", [$_mb_17(0), $_mb_17(2)]);
  const sum = $_mb_22(selected, "reduce", [$_mb_15((a, b) => $_mb_18(a, $_mb_26(b, "s"))), $_mb_17(0)]);
  const weights = $_mb_22(scores, "map", [$_mb_15((s, i) => $_mb_27($_mb_22(selected, "some", [$_mb_15((v_value) => $_mb_28($_mb_29($_mb_26(v_value, "i"), i)))])) ? $_mb_19($_mb_20(s) / $_mb_20(sum)) : $_mb_17(0))]);
  return $_mb_21(new $_mb_0([{ _0: "selected", _1: $_mb_22(selected, "map", [$_mb_15((v_value) => $_mb_26(v_value, "i"))]) }, { _0: "weights", _1: weights }, { _0: "output", _1: $_mb_22(weights, "reduce", [$_mb_15((s, w, i) => $_mb_18(s, $_mb_19($_mb_20(w) * $_mb_20($_mb_30($_mb_31([$_mb_17(2), $_mb_17(9), $_mb_17(4), $_mb_17(7)]), i))))), $_mb_17(0)]) }], 3));
});
var $_mb_32 = $_mb_15((n) => {
  const d = $_mb_19($_mb_20($_mb_17(16)) / $_mb_20(n));
  return $_mb_21(new $_mb_0([{ _0: "n", _1: n }, { _0: "d", _1: d }, { _0: "loss", _1: $_mb_18($_mb_22($_mb_23("Math"), "pow", [n, $_mb_19(-$_mb_20($_mb_19(0.5)))]), $_mb_22($_mb_23("Math"), "pow", [d, $_mb_19(-$_mb_20($_mb_19(0.5)))])) }], 3));
});
var $_mb_33 = $_mb_15((values, step) => $_mb_22(values, "map", [$_mb_15((value) => {
  const raw = $_mb_22($_mb_23("Math"), "round", [$_mb_19($_mb_20(value) / $_mb_20(step))]);
  const code = $_mb_22($_mb_23("Math"), "max", [$_mb_19(-$_mb_20($_mb_17(8))), $_mb_22($_mb_23("Math"), "min", [$_mb_17(7), raw])]);
  const restored = $_mb_19($_mb_20(code) * $_mb_20(step));
  return $_mb_21(new $_mb_0([{ _0: "value", _1: value }, { _0: "raw", _1: raw }, { _0: "code", _1: code }, { _0: "restored", _1: restored }, { _0: "error", _1: $_mb_22($_mb_23("Math"), "abs", [$_mb_19($_mb_20(restored) - $_mb_20(value))]) }, { _0: "clipped", _1: $_mb_28(!$_mb_29(raw, code)) }], 6));
})]));
const _p = $_mb_34();
var $_mb_35 = _p;
var $_mb_36 = $_mb_15((rewards) => {
  const baseline = $_mb_19($_mb_20($_mb_22(rewards, "reduce", [$_mb_15((a, b) => $_mb_18(a, b)), $_mb_17(0)])) / $_mb_20($_mb_26(rewards, "length")));
  return $_mb_21(new $_mb_0([{ _0: "baseline", _1: baseline }, { _0: "values", _1: $_mb_22(rewards, "map", [$_mb_15((r) => $_mb_19($_mb_20(r) - $_mb_20(baseline)))]) }], 2));
});
function $_mb_37(self, key) {
  return $_mb_2(self, key);
}
function $_mb_38(self, key, value) {
  $_mb_3(self, key, value);
}
function $_mb_39(self, args) {
  return $_mb_4(self, args);
}
function $_mb_40(self, args) {
  return $_mb_4(self, args);
}
function $_mb_41(self, args) {
  return $_mb_4(self, args);
}
function $_mb_42(self, args) {
  return $_mb_4(self, args);
}
function $_mb_43(self, key, args) {
  return $_mb_5(self, key, args);
}
function $_mb_44(self, key, args) {
  return $_mb_5(self, key, args);
}
function $_mb_45(self, key, value) {
  $_mb_3(self, key, value);
}
function $_mb_34() {
  return $_mb_7();
}
function $_mb_46(target, key) {
  return $_mb_37(target, key);
}
function $_mb_47(v) {
  return !$_mb_8(v) && !$_mb_9(v);
}
function $_mb_22(target, name, args) {
  return $_mb_43(target, name, args);
}
function $_mb_23(name) {
  return $_mb_46($_mb_13, name);
}
function $_mb_48() {
  return $_mb_23("undefined");
}
function $_mb_26(target, key) {
  return $_mb_47(target) ? $_mb_46(target, key) : $_mb_48();
}
function $_mb_15(item) {
  return item;
}
function $_mb_17(item) {
  return item;
}
function $_mb_19(item) {
  return item;
}
function $_mb_28(item) {
  return item;
}
function $_mb_21(fields) {
  const result = $_mb_6();
  const _bind = fields.len;
  const _bind$2 = fields.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const _foreach_element = _bind$2[_];
      const _key = _foreach_element._0;
      const _value = _foreach_element._1;
      $_mb_45(result, _key, _value);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return result;
}
function $_mb_27(item) {
  return $_mb_42($_mb_23("Boolean"), [item]);
}
function $_mb_49(item) {
  return $_mb_40($_mb_23("String"), [item]);
}
function $_mb_20(item) {
  return $_mb_41($_mb_23("Number"), [item]);
}
function $_mb_29(left, right) {
  if ($_mb_10(left) && $_mb_10(right)) {
    return $_mb_20(left) === $_mb_20(right);
  }
  return $_mb_44($_mb_23("Object"), "is", [left, right]);
}
function $_mb_18(left, right) {
  return $_mb_11(left) || $_mb_11(right) ? $_mb_15(`${$_mb_49(left)}${$_mb_49(right)}`) : $_mb_19($_mb_20(left) + $_mb_20(right));
}
function $_mb_31(items) {
  return $_mb_15(items);
}
function $_mb_30(source, key) {
  return $_mb_47(source) ? $_mb_37(source, $_mb_49(key)) : $_mb_48();
}
function $_mb_50(target, key, value) {
  $_mb_38(target, key, value);
  return value;
}
function $_mb_51(item, next) {
  return $_mb_27(item) ? next() : item;
}
function $_mb_16(item, other) {
  return $_mb_9(item) ? other() : item;
}
function $_mb_52(callable, args) {
  return $_mb_39(callable, args);
}
function $_mb_53(target, key, args) {
  return $_mb_47($_mb_26(target, key)) ? $_mb_22(target, key, args) : $_mb_48();
}
function $_mb_54(_env) {
  const step = _env._16;
  const say = _env._15;
  const token = _env._14;
  const current = _env._13;
  const layers = _env._12;
  const input = _env._11;
  const visual = _env._10;
  const text = _env._9;
  const line = _env._8;
  const rect = _env._7;
  const fmt = _env._6;
  const clear = _env._5;
  const n = _env._4;
  const arrow = _env._3;
  const card = _env._2;
  const c = _env._1;
  const progress = _env._0;
  $_mb_52(clear, []);
  const a = $_mb_26(layers, "0");
  const b = $_mb_26(layers, "1");
  const d = $_mb_26(layers, "2");
  const e = $_mb_26(layers, "3");
  const key = $_mb_26(visual, "diagram");
  if ($_mb_27($_mb_28($_mb_29(key, $_mb_15("neuron"))))) {
    $_mb_52(card, [a, $_mb_17(30), $_mb_17(50), $_mb_17(235), $_mb_52(say, [$_mb_15("输入 x₁"), $_mb_15("Input x₁")]), $_mb_15(`${$_mb_49(input.val)} × 0.5`), $_mb_26(c, "purple")]);
    $_mb_52(card, [a, $_mb_17(30), $_mb_17(235), $_mb_17(235), $_mb_52(say, [$_mb_15("输入 x₂"), $_mb_15("Input x₂")]), $_mb_15("1 × 0.2"), $_mb_26(c, "purple")]);
    $_mb_52(arrow, [b, $_mb_17(275), $_mb_17(108), $_mb_17(420), $_mb_17(190)]);
    $_mb_52(arrow, [b, $_mb_17(275), $_mb_17(290), $_mb_17(420), $_mb_17(230)]);
    const v_value = $_mb_52($_mb_14, [input.val]);
    const p = $_mb_27($_mb_28($_mb_29(current.val, $_mb_17(2)))) ? progress.val : $_mb_17(1);
    $_mb_52(card, [b, $_mb_17(435), $_mb_17(150), $_mb_17(265), $_mb_52(say, [$_mb_15("加权和 + 偏置"), $_mb_15("Sum + bias")]), $_mb_15(`${$_mb_49($_mb_52(fmt, [$_mb_19($_mb_20($_mb_26(v_value, "sum")) * $_mb_20(p))]))} + 0`), $_mb_26(c, "blue")]);
    $_mb_52(arrow, [d, $_mb_17(710), $_mb_17(205), $_mb_17(790), $_mb_17(205)]);
    $_mb_52(card, [d, $_mb_17(800), $_mb_17(150), $_mb_17(265), $_mb_15("ReLU"), $_mb_15(`max(0, ${$_mb_49($_mb_52(fmt, [$_mb_26(v_value, "sum")]))})`), $_mb_26(c, "teal")]);
    $_mb_52(text, [d, $_mb_17(820), $_mb_17(330), $_mb_15(`${$_mb_49($_mb_52(say, [$_mb_15("输出"), $_mb_15("Output")]))} = ${$_mb_49($_mb_52(fmt, [$_mb_26(v_value, "output")]))}`), $_mb_17(30), $_mb_26(c, "teal")]);
  } else {
    if ($_mb_27($_mb_28($_mb_29(key, $_mb_15("probability"))))) {
      $_mb_52(text, [a, $_mb_17(35), $_mb_17(48), $_mb_52(say, [$_mb_15("前文：离离 → 真实后续：原"), $_mb_15("Prefix: 离离 → observed next: 原")]), $_mb_17(28)]);
      const p = $_mb_27($_mb_28($_mb_29(current.val, $_mb_17(3)))) ? progress.val : $_mb_17(0);
      const values = $_mb_31([$_mb_19($_mb_20($_mb_19(0.6)) - $_mb_20($_mb_19($_mb_20($_mb_19(0.4)) * $_mb_20(p)))), $_mb_19(0.1), $_mb_18($_mb_19(0.2), $_mb_19($_mb_20($_mb_19(0.4)) * $_mb_20(p))), $_mb_19(0.1)]);
      $_mb_22($_mb_31([$_mb_15("草"), $_mb_15("上"), $_mb_15("原"), $_mb_15("木")]), "forEach", [$_mb_15((s, i) => {
        const y = $_mb_18($_mb_17(95), $_mb_19($_mb_20(i) * $_mb_20($_mb_17(65))));
        $_mb_52(text, [b, $_mb_17(50), $_mb_18(y, $_mb_17(28)), s, $_mb_17(28)]);
        $_mb_52(rect, [b, $_mb_17(120), y, $_mb_19($_mb_20($_mb_17(580)) * $_mb_20($_mb_30(values, i))), $_mb_17(35), $_mb_27($_mb_28($_mb_29(i, $_mb_17(2)))) ? $_mb_26(c, "teal") : $_mb_26(c, "purple"), $_mb_15("none")]);
        $_mb_52(text, [b, $_mb_17(735), $_mb_18(y, $_mb_17(27)), $_mb_15(`${$_mb_49($_mb_52(fmt, [$_mb_19($_mb_20($_mb_30(values, i)) * $_mb_20($_mb_17(100))), $_mb_17(0)]))}%`), $_mb_17(24)]);
        $_mb_52(text, [b, $_mb_17(885), $_mb_18(y, $_mb_17(27)), $_mb_15(`target = ${$_mb_49($_mb_27($_mb_28($_mb_29(i, $_mb_17(2)))) ? $_mb_17(1) : $_mb_17(0))}`), $_mb_17(23), $_mb_27($_mb_28($_mb_29(i, $_mb_17(2)))) ? $_mb_26(c, "teal") : $_mb_26(c, "muted")]);
        return $_mb_48();
      })]);
      $_mb_52(text, [d, $_mb_17(55), $_mb_17(395), $_mb_15(`−ln(${$_mb_49($_mb_52(fmt, [$_mb_30(values, $_mb_17(2))]))}) = ${$_mb_49($_mb_22($_mb_52($_mb_24, [$_mb_30(values, $_mb_17(2))]), "toFixed", [$_mb_17(3)]))}`), $_mb_17(30), $_mb_26(c, "teal")]);
      $_mb_52(text, [d, $_mb_17(570), $_mb_17(395), $_mb_52(say, [$_mb_15("目标概率 ↑，损失 ↓"), $_mb_15("Target probability ↑, loss ↓")]), $_mb_17(24)]);
    } else {
      if ($_mb_27($_mb_28($_mb_29(key, $_mb_15("reward"))))) {
        $_mb_52(text, [a, $_mb_17(35), $_mb_17(42), $_mb_52(say, [$_mb_15("要求：保留“周四交初稿”"), $_mb_15("Requirement: retain “draft due Thursday”")]), $_mb_17(27)]);
        $_mb_52(card, [a, $_mb_17(35), $_mb_17(85), $_mb_17(485), $_mb_52(say, [$_mb_15("回答 A：周四交初稿"), $_mb_15("A: Draft due Thursday")]), $_mb_52(say, [$_mb_15("包含日期"), $_mb_15("Date included")]), $_mb_26(c, "teal")]);
        $_mb_52(card, [a, $_mb_17(575), $_mb_17(85), $_mb_17(485), $_mb_52(say, [$_mb_15("回答 B：交初稿"), $_mb_15("B: Submit a draft")]), $_mb_52(say, [$_mb_15("遗漏日期"), $_mb_15("Date omitted")]), $_mb_26(c, "red")]);
        $_mb_52(text, [b, $_mb_17(65), $_mb_17(250), $_mb_15("reward = 1"), $_mb_17(29), $_mb_26(c, "teal")]);
        $_mb_52(text, [b, $_mb_17(605), $_mb_17(250), $_mb_15("reward = 0"), $_mb_17(29), $_mb_26(c, "red")]);
        const v_value = $_mb_52($_mb_36, [$_mb_31([$_mb_17(1), $_mb_17(0)])]);
        const p = $_mb_27($_mb_28($_mb_29(current.val, $_mb_17(3)))) ? progress.val : $_mb_17(1);
        $_mb_52(text, [d, $_mb_17(65), $_mb_17(305), $_mb_15(`1 − ${$_mb_49($_mb_52(fmt, [$_mb_19($_mb_20($_mb_26(v_value, "baseline")) * $_mb_20(p))]))} = +${$_mb_49($_mb_52(fmt, [$_mb_19($_mb_20($_mb_17(1)) - $_mb_20($_mb_19($_mb_20($_mb_26(v_value, "baseline")) * $_mb_20(p))))]))}`), $_mb_17(28), $_mb_26(c, "teal")]);
        $_mb_52(text, [d, $_mb_17(605), $_mb_17(305), $_mb_15(`0 − ${$_mb_49($_mb_52(fmt, [$_mb_19($_mb_20($_mb_26(v_value, "baseline")) * $_mb_20(p))]))} = −${$_mb_49($_mb_52(fmt, [$_mb_19($_mb_20($_mb_26(v_value, "baseline")) * $_mb_20(p))]))}`), $_mb_17(28), $_mb_26(c, "red")]);
        $_mb_52(text, [e, $_mb_17(65), $_mb_17(377), $_mb_52(say, [$_mb_15("正优势：鼓励该行为"), $_mb_15("Positive advantage: favor behavior")]), $_mb_17(23), $_mb_26(c, "teal")]);
        $_mb_52(text, [e, $_mb_17(605), $_mb_17(377), $_mb_52(say, [$_mb_15("负优势：反向学习信号"), $_mb_15("Negative: opposite learning signal")]), $_mb_17(23), $_mb_26(c, "red")]);
      } else {
        if ($_mb_27($_mb_28($_mb_29(key, $_mb_15("scaling"))))) {
          $_mb_52(text, [a, $_mb_17(35), $_mb_17(45), $_mb_52(say, [$_mb_15("同一个示意预算：N × D = 16"), $_mb_15("Same illustrative budget: N × D = 16")]), $_mb_17(28)]);
          const v_value = $_mb_52($_mb_32, [n.val]);
          $_mb_52(card, [b, $_mb_17(35), $_mb_17(85), $_mb_17(280), $_mb_15(`N = ${$_mb_49(n.val)}`), $_mb_52(say, [$_mb_15("相对模型规模"), $_mb_15("Relative model size")]), $_mb_26(c, "purple")]);
          $_mb_52(card, [b, $_mb_17(35), $_mb_17(235), $_mb_17(280), $_mb_15(`D = ${$_mb_49($_mb_52(fmt, [$_mb_26(v_value, "d")]))}`), $_mb_52(say, [$_mb_15("相对数据量"), $_mb_15("Relative data size")]), $_mb_26(c, "blue")]);
          $_mb_52(line, [d, $_mb_17(420), $_mb_17(330), $_mb_17(1040), $_mb_17(330)]);
          $_mb_52(line, [d, $_mb_17(420), $_mb_17(330), $_mb_17(420), $_mb_17(85)]);
          $_mb_52(text, [d, $_mb_17(430), $_mb_17(78), $_mb_52(say, [$_mb_15("玩具损失（越低越好）"), $_mb_15("Toy loss (lower is better)")]), $_mb_17(23)]);
          const ns = $_mb_31([$_mb_17(1), $_mb_17(2), $_mb_17(4), $_mb_17(8), $_mb_17(16)]);
          const x = $_mb_15((i) => $_mb_18($_mb_17(465), $_mb_19($_mb_20(i) * $_mb_20($_mb_17(135)))));
          const y = $_mb_15((value) => $_mb_19($_mb_20($_mb_17(330)) - $_mb_20($_mb_19($_mb_20($_mb_19($_mb_20(value) - $_mb_20($_mb_19(0.9)))) * $_mb_20($_mb_17(400))))));
          $_mb_22(ns, "forEach", [$_mb_15((value, i) => {
            const l = $_mb_26($_mb_52($_mb_32, [value]), "loss");
            if ($_mb_27(i)) {
              $_mb_52(line, [d, $_mb_52(x, [$_mb_19($_mb_20(i) - $_mb_20($_mb_17(1)))]), $_mb_52(y, [$_mb_26($_mb_52($_mb_32, [$_mb_30(ns, $_mb_19($_mb_20(i) - $_mb_20($_mb_17(1))))]), "loss")]), $_mb_52(x, [i]), $_mb_52(y, [l]), $_mb_26(c, "line"), $_mb_17(3)]);
            }
            $_mb_52(rect, [d, $_mb_19($_mb_20($_mb_52(x, [i])) - $_mb_20($_mb_17(6))), $_mb_19($_mb_20($_mb_52(y, [l])) - $_mb_20($_mb_17(6))), $_mb_17(12), $_mb_17(12), $_mb_27($_mb_28($_mb_29(value, n.val))) ? $_mb_26(c, "teal") : $_mb_26(c, "purple"), $_mb_15("none")]);
            $_mb_52(text, [d, $_mb_52(x, [i]), $_mb_17(365), $_mb_52($_mb_23("String"), [value]), $_mb_17(22), $_mb_26(c, "ink"), $_mb_15("middle")]);
            return $_mb_48();
          })]);
          $_mb_52(text, [d, $_mb_17(600), $_mb_17(405), $_mb_15(`N = ${$_mb_49(n.val)}  ·  loss = ${$_mb_49($_mb_22($_mb_26(v_value, "loss"), "toFixed", [$_mb_17(3)]))}`), $_mb_17(25), $_mb_26(c, "teal")]);
        } else {
          if ($_mb_27($_mb_28($_mb_29(key, $_mb_15("interconnect"))))) {
            $_mb_22($_mb_31([$_mb_17(0), $_mb_17(1), $_mb_17(2), $_mb_17(3)]), "forEach", [$_mb_15((i) => {
              $_mb_52(card, [a, $_mb_18($_mb_17(20), $_mb_19($_mb_20(i) * $_mb_20($_mb_17(275)))), $_mb_17(55), $_mb_17(245), $_mb_15(`GPU ${$_mb_49($_mb_18(i, $_mb_17(1)))}`), $_mb_15(`${$_mb_49($_mb_52(say, [$_mb_15("权重分片"), $_mb_15("Weight shard")]))} ${$_mb_49($_mb_18(i, $_mb_17(1)))}`), $_mb_26(c, "purple")]);
              $_mb_52(text, [a, $_mb_18($_mb_17(35), $_mb_19($_mb_20(i) * $_mb_20($_mb_17(275)))), $_mb_17(195), $_mb_15("4 GB"), $_mb_17(24), $_mb_26(c, "muted")]);
              if ($_mb_27($_mb_28($_mb_20(i) < $_mb_20($_mb_17(3))))) {
                $_mb_52(line, [b, $_mb_18($_mb_17(135), $_mb_19($_mb_20(i) * $_mb_20($_mb_17(275)))), $_mb_17(232), $_mb_18($_mb_17(410), $_mb_19($_mb_20(i) * $_mb_20($_mb_17(275)))), $_mb_17(232), $_mb_26(c, "blue"), $_mb_17(4)]);
              }
              $_mb_52(line, [b, $_mb_18($_mb_17(135), $_mb_19($_mb_20(i) * $_mb_20($_mb_17(275)))), $_mb_17(170), $_mb_18($_mb_17(135), $_mb_19($_mb_20(i) * $_mb_20($_mb_17(275)))), $_mb_17(232), $_mb_26(c, "blue"), $_mb_17(3)]);
              return $_mb_48();
            })]);
            $_mb_52(text, [b, $_mb_17(35), $_mb_17(295), $_mb_52(say, [$_mb_15("互联传递中间状态；显存仍分属各张卡"), $_mb_15("Links move states; memory remains distributed")]), $_mb_17(25)]);
            $_mb_52(arrow, [d, $_mb_17(960), $_mb_17(235), $_mb_17(960), $_mb_17(340)]);
            $_mb_52(text, [d, $_mb_17(805), $_mb_17(385), $_mb_52(say, [$_mb_15("模型输出"), $_mb_15("Model output")]), $_mb_17(28), $_mb_26(c, "teal")]);
          } else {
            if ($_mb_27($_mb_28($_mb_29(key, $_mb_15("moe"))))) {
              const scores = $_mb_27($_mb_28($_mb_29(token.val, $_mb_15("A")))) ? $_mb_31([$_mb_19(0.5), $_mb_19(0.2), $_mb_19(0.25), $_mb_19(0.05)]) : $_mb_31([$_mb_19(0.05), $_mb_19(0.45), $_mb_19(0.1), $_mb_19(0.4)]);
              const r = $_mb_52($_mb_25, [scores]);
              const p = $_mb_27($_mb_28($_mb_29(current.val, $_mb_17(3)))) ? progress.val : $_mb_17(1);
              $_mb_52(text, [a, $_mb_17(30), $_mb_17(42), $_mb_15(`Token ${$_mb_49(token.val)}`), $_mb_17(29), $_mb_26(c, "purple")]);
              $_mb_52(text, [a, $_mb_17(340), $_mb_17(42), $_mb_52(say, [$_mb_15("同一个模型内的四个专家"), $_mb_15("Four experts within one model")]), $_mb_17(25)]);
              $_mb_22($_mb_31([$_mb_17(0), $_mb_17(1), $_mb_17(2), $_mb_17(3)]), "forEach", [$_mb_15((i) => {
                const selected = $_mb_22($_mb_26(r, "selected"), "includes", [i]);
                const x = $_mb_18($_mb_17(25), $_mb_19($_mb_20(i) * $_mb_20($_mb_17(275))));
                $_mb_52(card, [a, x, $_mb_17(150), $_mb_17(240), $_mb_15(`${$_mb_49($_mb_52(say, [$_mb_15("专家"), $_mb_15("Expert")]))} ${$_mb_49($_mb_18(i, $_mb_17(1)))}`), $_mb_52(say, [$_mb_15("参数保留在模型中"), $_mb_15("Parameters retained")]), $_mb_26(c, "purple")]);
                $_mb_52(text, [b, $_mb_18(x, $_mb_17(12)), $_mb_17(115), $_mb_15(`score ${$_mb_49($_mb_30(scores, i))}`), $_mb_17(24)]);
                if ($_mb_27(selected)) {
                  $_mb_52(rect, [d, x, $_mb_17(145), $_mb_17(240), $_mb_17(123), $_mb_15("none"), $_mb_26(c, "teal")]);
                  $_mb_52(text, [d, $_mb_18(x, $_mb_17(10)), $_mb_17(310), $_mb_15(`${$_mb_49($_mb_52(fmt, [$_mb_19($_mb_20($_mb_30($_mb_26(r, "weights"), i)) * $_mb_20(p))]))} × ${$_mb_49($_mb_30($_mb_31([$_mb_17(2), $_mb_17(9), $_mb_17(4), $_mb_17(7)]), i))}`), $_mb_17(27), $_mb_26(c, "teal")]);
                }
                return $_mb_48();
              })]);
              $_mb_52(text, [d, $_mb_17(40), $_mb_17(388), $_mb_15(`${$_mb_49($_mb_52(say, [$_mb_15("加权结果"), $_mb_15("Weighted output")]))} = ${$_mb_49($_mb_52(fmt, [$_mb_19($_mb_20($_mb_26(r, "output")) * $_mb_20(p))]))}`), $_mb_17(29), $_mb_26(c, "teal")]);
              $_mb_52(text, [e, $_mb_17(700), $_mb_17(388), $_mb_52(say, [$_mb_15("下一片段 → 重新路由"), $_mb_15("Next token → route again")]), $_mb_17(23), $_mb_26(c, "blue")]);
            } else {
              if ($_mb_27($_mb_28($_mb_29(key, $_mb_15("quantization"))))) {
                const values = $_mb_52($_mb_33, [$_mb_31([$_mb_19(1.23), $_mb_19(-$_mb_20($_mb_19(0.78))), $_mb_19(0.41)]), step.val]);
                const columns = $_mb_31([$_mb_17(40), $_mb_17(290), $_mb_17(565), $_mb_17(855)]);
                $_mb_22($_mb_31([$_mb_52(say, [$_mb_15("原值"), $_mb_15("Original")]), $_mb_52(say, [$_mb_15("除步长、取整"), $_mb_15("Divide, round")]), $_mb_52(say, [$_mb_15("4 位码 −8…7"), $_mb_15("4-bit code −8…7")]), $_mb_52(say, [$_mb_15("重建 / 误差"), $_mb_15("Restored / error")])]), "forEach", [$_mb_15((s, i) => $_mb_52(text, [$_mb_27($_mb_28($_mb_29(i, $_mb_17(0)))) ? a : $_mb_27($_mb_28($_mb_29(i, $_mb_17(3)))) ? d : b, $_mb_30(columns, i), $_mb_17(60), s, $_mb_17(23)]))]);
                $_mb_22(values, "forEach", [$_mb_15((v_value, i) => {
                  const y = $_mb_18($_mb_17(135), $_mb_19($_mb_20(i) * $_mb_20($_mb_17(85))));
                  $_mb_52(text, [a, $_mb_30(columns, $_mb_17(0)), y, $_mb_52($_mb_23("String"), [$_mb_26(v_value, "value")]), $_mb_17(31)]);
                  $_mb_52(text, [b, $_mb_30(columns, $_mb_17(1)), y, $_mb_15(`${$_mb_49($_mb_52(fmt, [$_mb_19($_mb_20($_mb_26(v_value, "value")) / $_mb_20(step.val))]))} → ${$_mb_49($_mb_26(v_value, "raw"))}`), $_mb_17(25)]);
                  $_mb_52(text, [b, $_mb_30(columns, $_mb_17(2)), y, $_mb_15(`${$_mb_49($_mb_26(v_value, "code"))}${$_mb_49($_mb_27($_mb_26(v_value, "clipped")) ? $_mb_52(say, [$_mb_15("（截断）"), $_mb_15(" (clip)")]) : $_mb_15(""))}`), $_mb_17(25), $_mb_27($_mb_26(v_value, "clipped")) ? $_mb_26(c, "red") : $_mb_26(c, "purple")]);
                  const p = $_mb_27($_mb_28($_mb_29(current.val, $_mb_17(3)))) ? progress.val : $_mb_17(1);
                  const restored = $_mb_18($_mb_26(v_value, "value"), $_mb_19($_mb_20($_mb_19($_mb_20($_mb_26(v_value, "restored")) - $_mb_20($_mb_26(v_value, "value")))) * $_mb_20(p)));
                  $_mb_52(text, [d, $_mb_30(columns, $_mb_17(3)), y, $_mb_15(`${$_mb_49($_mb_52(fmt, [restored]))} / ${$_mb_49($_mb_52(fmt, [$_mb_22($_mb_23("Math"), "abs", [$_mb_19($_mb_20(restored) - $_mb_20($_mb_26(v_value, "value")))])]))}`), $_mb_17(25), $_mb_26(c, "teal")]);
                  return $_mb_48();
                })]);
                $_mb_52(text, [a, $_mb_17(40), $_mb_17(405), $_mb_15(`${$_mb_49($_mb_52(say, [$_mb_15("步长"), $_mb_15("Step")]))} = ${$_mb_49(step.val)}`), $_mb_17(25), $_mb_26(c, "blue")]);
                $_mb_52(text, [d, $_mb_17(420), $_mb_17(405), $_mb_52(say, [$_mb_15("重建 = 整数码 × 步长"), $_mb_15("Restored = code × step")]), $_mb_17(25)]);
              } else {
                if ($_mb_27($_mb_28($_mb_29(key, $_mb_15("evaluation"))))) {
                  const rows = $_mb_31([$_mb_31([$_mb_52(say, [$_mb_15("抽取日期"), $_mb_15("Extract date")]), $_mb_52(say, [$_mb_15("与原文日期相同"), $_mb_15("Matches source date")]), $_mb_15("✓")]), $_mb_31([$_mb_52(say, [$_mb_15("修复排序"), $_mb_15("Fix sorting")]), $_mb_52(say, [$_mb_15("通过数字排序用例"), $_mb_15("Passes numeric sort cases")]), $_mb_15("×")]), $_mb_31([$_mb_52(say, [$_mb_15("检索制度"), $_mb_15("Retrieve policy")]), $_mb_52(say, [$_mb_15("引用对应段落"), $_mb_15("Cites matching passage")]), $_mb_15("✓")])]);
                  $_mb_22(rows, "forEach", [$_mb_15((row, i) => {
                    const y = $_mb_18($_mb_17(45), $_mb_19($_mb_20(i) * $_mb_20($_mb_17(103))));
                    $_mb_52(text, [a, $_mb_17(30), $_mb_18(y, $_mb_17(35)), $_mb_30(row, $_mb_17(0)), $_mb_17(26)]);
                    $_mb_52(text, [a, $_mb_17(255), $_mb_18(y, $_mb_17(35)), $_mb_30(row, $_mb_17(1)), $_mb_17(23)]);
                    $_mb_52(arrow, [b, $_mb_17(640), $_mb_18(y, $_mb_17(26)), $_mb_17(785), $_mb_18(y, $_mb_17(26))]);
                    $_mb_52(text, [b, $_mb_17(800), $_mb_18(y, $_mb_17(35)), $_mb_52(say, [$_mb_15("运行"), $_mb_15("Run")]), $_mb_17(24)]);
                    $_mb_52(text, [d, $_mb_17(1000), $_mb_18(y, $_mb_17(35)), $_mb_30(row, $_mb_17(2)), $_mb_17(36), $_mb_27($_mb_28($_mb_29(i, $_mb_17(1)))) ? $_mb_26(c, "red") : $_mb_26(c, "teal")]);
                    return $_mb_48();
                  })]);
                  $_mb_52(text, [d, $_mb_17(45), $_mb_17(395), $_mb_52(say, [$_mb_15("合成样例：2 / 3 完成；保留失败项、时间与用量"), $_mb_15("Synthetic: 2 / 3 complete; keep failures, time and usage")]), $_mb_17(25), $_mb_26(c, "teal")]);
                } else {
                  if ($_mb_27($_mb_28($_mb_29(key, $_mb_15("pairing"))))) {
                    $_mb_52(text, [a, $_mb_17(40), $_mb_17(45), $_mb_52(say, [$_mb_15("固定任务与评分条件，逐个改变因素"), $_mb_15("Keep task and scoring fixed; vary one factor")]), $_mb_17(26)]);
                    const cells = $_mb_31([$_mb_31([$_mb_17(40), $_mb_17(105), $_mb_15("A + X"), $_mb_17(1)]), $_mb_31([$_mb_17(590), $_mb_17(105), $_mb_15("A + Y"), $_mb_17(2)]), $_mb_31([$_mb_17(40), $_mb_17(270), $_mb_15("B + X"), $_mb_17(3)])]);
                    $_mb_22(cells, "forEach", [$_mb_15((arg_0) => {
                      const x = $_mb_26(arg_0, "0");
                      const y = $_mb_26(arg_0, "1");
                      const label = $_mb_26(arg_0, "2");
                      const stage_number = $_mb_26(arg_0, "3");
                      const parent = $_mb_30(layers, $_mb_19($_mb_20(stage_number) - $_mb_20($_mb_17(1))));
                      $_mb_52(card, [parent, x, y, $_mb_17(450), label, $_mb_52(say, [$_mb_15("框架 + 模型"), $_mb_15("Harness + model")]), $_mb_27($_mb_28($_mb_29(stage_number, $_mb_17(1)))) ? $_mb_26(c, "purple") : $_mb_26(c, "blue")]);
                      return $_mb_48();
                    })]);
                    $_mb_52(arrow, [b, $_mb_17(500), $_mb_17(160), $_mb_17(580), $_mb_17(160)]);
                    $_mb_52(text, [b, $_mb_17(600), $_mb_17(250), $_mb_52(say, [$_mb_15("只换模型 X → Y"), $_mb_15("Change only model X → Y")]), $_mb_17(23), $_mb_26(c, "blue")]);
                    $_mb_52(text, [d, $_mb_17(590), $_mb_17(340), $_mb_52(say, [$_mb_15("只换框架 A → B"), $_mb_15("Change only harness A → B")]), $_mb_17(25), $_mb_26(c, "blue")]);
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  return $_mb_48();
}
function $_mb_55(root, visual, locale, h) {
  if ($_mb_27($_mb_28(!$_mb_29($_mb_26(visual, "type"), $_mb_15("board"))))) {
    return $_mb_28(false);
  }
  const svg = $_mb_26(h, "svg");
  const svg_text = $_mb_26(h, "svgText");
  const stage = $_mb_26(h, "stage");
  const arrow = $_mb_26(h, "arrow");
  const pick = $_mb_26(h, "pick");
  const en = $_mb_28($_mb_29(locale, $_mb_15("en")));
  const say = $_mb_15((zh, english) => $_mb_27(en) ? english : zh);
  const c = $_mb_21(new $_mb_0([{ _0: "ink", _1: $_mb_15("#172945") }, { _0: "muted", _1: $_mb_15("#64748b") }, { _0: "line", _1: $_mb_15("#cbd5e1") }, { _0: "purple", _1: $_mb_15("#7965c7") }, { _0: "teal", _1: $_mb_15("#26947e") }, { _0: "blue", _1: $_mb_15("#338ea7") }, { _0: "red", _1: $_mb_15("#c86b67") }], 7));
  const text = $_mb_15((p, x, y, s, arg_4, arg_5, arg_6) => {
    const size = $_mb_16(arg_4, () => $_mb_17(24));
    const fill = $_mb_16(arg_5, () => $_mb_26(c, "ink"));
    const anchor = $_mb_16(arg_6, () => $_mb_15("start"));
    const node = $_mb_52(svg_text, [p, x, y, s, size, anchor]);
    $_mb_22(node, "setAttribute", [$_mb_15("fill"), fill]);
    return node;
  });
  const rect = $_mb_15((p, x, y, w, height, arg_5, arg_6) => {
    const fill = $_mb_16(arg_5, () => $_mb_15("#fff"));
    const stroke = $_mb_16(arg_6, () => $_mb_26(c, "line"));
    const node = $_mb_52(svg, [$_mb_15("rect"), $_mb_21(new $_mb_0([{ _0: "x", _1: x }, { _0: "y", _1: y }, { _0: "width", _1: w }, { _0: "height", _1: height }, { _0: "rx", _1: $_mb_17(8) }, { _0: "fill", _1: fill }, { _0: "stroke", _1: stroke }], 7))]);
    $_mb_22(p, "append", [node]);
    return node;
  });
  const line = $_mb_15((p, x1, y1, x2, y2, arg_5, arg_6) => {
    const color = $_mb_16(arg_5, () => $_mb_26(c, "line"));
    const width = $_mb_16(arg_6, () => $_mb_17(2));
    const node = $_mb_52(svg, [$_mb_15("line"), $_mb_21(new $_mb_0([{ _0: "x1", _1: x1 }, { _0: "y1", _1: y1 }, { _0: "x2", _1: x2 }, { _0: "y2", _1: y2 }, { _0: "stroke", _1: color }, { _0: "stroke-width", _1: width }], 6))]);
    $_mb_22(p, "append", [node]);
    return node;
  });
  const card = $_mb_15((p, x, y, w, title, detail, arg_6) => {
    const color = $_mb_16(arg_6, () => $_mb_26(c, "blue"));
    $_mb_52(rect, [p, x, y, w, $_mb_17(112), $_mb_15("#fff"), color]);
    $_mb_52(text, [p, $_mb_18(x, $_mb_17(18)), $_mb_18(y, $_mb_17(38)), title, $_mb_17(25), color]);
    $_mb_52(text, [p, $_mb_18(x, $_mb_17(18)), $_mb_18(y, $_mb_17(80)), detail, $_mb_17(23)]);
    return $_mb_48();
  });
  const current = new $_mb_12($_mb_17(1));
  const progress = new $_mb_12($_mb_17(1));
  const input = new $_mb_12($_mb_17(2));
  const n = new $_mb_12($_mb_17(4));
  const token = new $_mb_12($_mb_15("A"));
  const step = new $_mb_12($_mb_19(0.25));
  const layers = $_mb_31([$_mb_52(stage, [root, $_mb_17(1)]), $_mb_52(stage, [root, $_mb_17(2)]), $_mb_52(stage, [root, $_mb_17(3)]), $_mb_52(stage, [root, $_mb_17(4)])]);
  const clear = $_mb_15(() => $_mb_22(layers, "forEach", [$_mb_15((g) => $_mb_22(g, "replaceChildren", []))]));
  const fmt = $_mb_15((v_value, arg_1) => {
    const d = $_mb_16(arg_1, () => $_mb_17(3));
    return $_mb_22($_mb_52($_mb_23("Number"), [$_mb_22(v_value, "toFixed", [d])]), "toString", []);
  });
  const _env = { _0: progress, _1: c, _2: card, _3: arrow, _4: n, _5: clear, _6: fmt, _7: rect, _8: line, _9: text, _10: visual, _11: input, _12: layers, _13: current, _14: token, _15: say, _16: step };
  const explain = (value) => {
    if ($_mb_27($_mb_51($_mb_28($_mb_29($_mb_26(visual, "diagram"), $_mb_15("neuron"))), () => $_mb_28($_mb_20(value) >= $_mb_20($_mb_17(2)))))) {
      const v_value = $_mb_52($_mb_14, [input.val]);
      return $_mb_52(say, [$_mb_15(`${$_mb_49(input.val)}×0.5 + 1×0.2 = ${$_mb_49($_mb_52(fmt, [$_mb_26(v_value, "sum")]))}；ReLU 取 max(0, ${$_mb_49($_mb_52(fmt, [$_mb_26(v_value, "sum")]))}) = ${$_mb_49($_mb_52(fmt, [$_mb_26(v_value, "output")]))}。`), $_mb_15(`${$_mb_49(input.val)}×0.5 + 1×0.2 = ${$_mb_49($_mb_52(fmt, [$_mb_26(v_value, "sum")]))}; ReLU gives max(0, ${$_mb_49($_mb_52(fmt, [$_mb_26(v_value, "sum")]))}) = ${$_mb_49($_mb_52(fmt, [$_mb_26(v_value, "output")]))}.`)]);
    }
    if ($_mb_27($_mb_51($_mb_28($_mb_29($_mb_26(visual, "diagram"), $_mb_15("scaling"))), () => $_mb_28($_mb_29(value, $_mb_17(3)))))) {
      const v_value = $_mb_52($_mb_32, [n.val]);
      return $_mb_52(say, [$_mb_15(`当前 N=${$_mb_49(n.val)}、D=${$_mb_49($_mb_52(fmt, [$_mb_26(v_value, "d")]))}，预算 N×D=16，玩具损失=${$_mb_49($_mb_22($_mb_26(v_value, "loss"), "toFixed", [$_mb_17(3)]))}。比较不同分配；这不是实际模型测量。`), $_mb_15(`N=${$_mb_49(n.val)}, D=${$_mb_49($_mb_52(fmt, [$_mb_26(v_value, "d")]))}, N×D=16, toy loss=${$_mb_49($_mb_22($_mb_26(v_value, "loss"), "toFixed", [$_mb_17(3)]))}. Compare allocations; these are not model measurements.`)]);
    }
    if ($_mb_27($_mb_51($_mb_28($_mb_29($_mb_26(visual, "diagram"), $_mb_15("moe"))), () => $_mb_28($_mb_20(value) >= $_mb_20($_mb_17(3)))))) {
      const r = $_mb_52($_mb_25, [$_mb_27($_mb_28($_mb_29(token.val, $_mb_15("A")))) ? $_mb_31([$_mb_19(0.5), $_mb_19(0.2), $_mb_19(0.25), $_mb_19(0.05)]) : $_mb_31([$_mb_19(0.05), $_mb_19(0.45), $_mb_19(0.1), $_mb_19(0.4)])]);
      return $_mb_52(say, [$_mb_15(`Token ${$_mb_49(token.val)} 选择专家 ${$_mb_49($_mb_22($_mb_22($_mb_26(r, "selected"), "map", [$_mb_15((i) => $_mb_18(i, $_mb_17(1)))]), "join", [$_mb_15("、")]))}；归一化权重组合后得到 ${$_mb_49($_mb_52(fmt, [$_mb_26(r, "output")]))}。切换 Token，比较路线与结果。`), $_mb_15(`Token ${$_mb_49(token.val)} selects experts ${$_mb_49($_mb_22($_mb_22($_mb_26(r, "selected"), "map", [$_mb_15((i) => $_mb_18(i, $_mb_17(1)))]), "join", [$_mb_15(", ")]))}; normalized mixing gives ${$_mb_49($_mb_52(fmt, [$_mb_26(r, "output")]))}. Switch tokens to compare routes.`)]);
    }
    if ($_mb_27($_mb_51($_mb_28($_mb_29($_mb_26(visual, "diagram"), $_mb_15("quantization"))), () => $_mb_28($_mb_29(value, $_mb_17(3)))))) {
      const v_value = $_mb_52($_mb_33, [$_mb_31([$_mb_19(1.23), $_mb_19(-$_mb_20($_mb_19(0.78))), $_mb_19(0.41)]), step.val]);
      return $_mb_52(say, [$_mb_15(`步长 ${$_mb_49(step.val)}：重建 [${$_mb_49($_mb_22($_mb_22(v_value, "map", [$_mb_15((x) => $_mb_52(fmt, [$_mb_26(x, "restored")]))]), "join", [$_mb_15(", ")]))}]，绝对误差 [${$_mb_49($_mb_22($_mb_22(v_value, "map", [$_mb_15((x) => $_mb_52(fmt, [$_mb_26(x, "error")]))]), "join", [$_mb_15(", ")]))}]。${$_mb_49($_mb_27($_mb_22(v_value, "some", [$_mb_15((x) => $_mb_26(x, "clipped"))])) ? $_mb_15("注意超过 4 位范围的数发生截断。") : $_mb_15("本次没有超出 4 位编码范围。"))}`), $_mb_15(`Step ${$_mb_49(step.val)}: restored [${$_mb_49($_mb_22($_mb_22(v_value, "map", [$_mb_15((x) => $_mb_52(fmt, [$_mb_26(x, "restored")]))]), "join", [$_mb_15(", ")]))}], absolute errors [${$_mb_49($_mb_22($_mb_22(v_value, "map", [$_mb_15((x) => $_mb_52(fmt, [$_mb_26(x, "error")]))]), "join", [$_mb_15(", ")]))}]. ${$_mb_49($_mb_27($_mb_22(v_value, "some", [$_mb_15((x) => $_mb_26(x, "clipped"))])) ? $_mb_15("Out-of-range values clip.") : $_mb_15("No codes clip in this case."))}`)]);
    }
    return $_mb_52(pick, [$_mb_30($_mb_26(visual, "beats"), $_mb_19($_mb_20(value) - $_mb_20($_mb_17(1)))), locale]);
  };
  $_mb_50(root, "studio", $_mb_21(new $_mb_0([{ _0: "kind", _1: $_mb_15(`board-${$_mb_49($_mb_26(visual, "diagram"))}`) }, { _0: "stage", _1: $_mb_15((value) => {
    current.val = value;
    current.val;
    progress.val = $_mb_17(1);
    progress.val;
    $_mb_54(_env);
    return $_mb_48();
  }) }, { _0: "progress", _1: $_mb_15((value, p) => {
    current.val = value;
    current.val;
    progress.val = p;
    progress.val;
    $_mb_54(_env);
    return $_mb_48();
  }) }, { _0: "explain", _1: $_mb_15(explain) }, { _0: "set", _1: $_mb_15((key, value) => {
    if ($_mb_27($_mb_28($_mb_29(key, $_mb_15("input"))))) {
      input.val = $_mb_52($_mb_23("Number"), [value]);
      input.val;
    }
    if ($_mb_27($_mb_28($_mb_29(key, $_mb_15("n"))))) {
      n.val = $_mb_52($_mb_23("Number"), [value]);
      n.val;
    }
    if ($_mb_27($_mb_28($_mb_29(key, $_mb_15("token"))))) {
      token.val = value;
      token.val;
    }
    if ($_mb_27($_mb_28($_mb_29(key, $_mb_15("step"))))) {
      step.val = $_mb_52($_mb_23("Number"), [value]);
      step.val;
    }
    $_mb_54(_env);
    return $_mb_48();
  }) }, { _0: "reset", _1: $_mb_15(() => {
    input.val = $_mb_17(2);
    input.val;
    n.val = $_mb_17(4);
    n.val;
    token.val = $_mb_15("A");
    token.val;
    step.val = $_mb_19(0.25);
    step.val;
    $_mb_54(_env);
    return $_mb_48();
  }) }], 6)));
  $_mb_54(_env);
  return $_mb_28(true);
}
function $_mb_56(diagram, locale, on_change, on_before_change) {
  if ($_mb_27($_mb_28(!$_mb_27($_mb_53($_mb_26($_mb_26(diagram, "studio"), "kind"), "startsWith", [$_mb_15("board-")]))))) {
    return $_mb_35;
  }
  const key = $_mb_22($_mb_26($_mb_26(diagram, "studio"), "kind"), "slice", [$_mb_17(6)]);
  const en = $_mb_28($_mb_29(locale, $_mb_15("en")));
  const configs = $_mb_21(new $_mb_0([{ _0: "neuron", _1: $_mb_31([$_mb_15("input"), $_mb_27(en) ? $_mb_15("First input") : $_mb_15("第一个输入"), $_mb_31([$_mb_19(-$_mb_20($_mb_17(2))), $_mb_19(-$_mb_20($_mb_17(1))), $_mb_17(0), $_mb_17(1), $_mb_17(2)]), $_mb_17(2), $_mb_17(3)]) }, { _0: "scaling", _1: $_mb_31([$_mb_15("n"), $_mb_27(en) ? $_mb_15("Model size N") : $_mb_15("模型规模 N"), $_mb_31([$_mb_17(1), $_mb_17(2), $_mb_17(4), $_mb_17(8), $_mb_17(16)]), $_mb_17(4), $_mb_17(3)]) }, { _0: "moe", _1: $_mb_31([$_mb_15("token"), $_mb_15("Token"), $_mb_31([$_mb_15("A"), $_mb_15("B")]), $_mb_15("A"), $_mb_17(4)]) }, { _0: "quantization", _1: $_mb_31([$_mb_15("step"), $_mb_27(en) ? $_mb_15("Step") : $_mb_15("步长"), $_mb_31([$_mb_19(0.125), $_mb_19(0.25), $_mb_19(0.5)]), $_mb_19(0.25), $_mb_17(3)]) }], 4));
  const config = $_mb_30(configs, key);
  if ($_mb_27($_mb_28(!$_mb_27(config)))) {
    return $_mb_35;
  }
  const name = $_mb_26(config, "0");
  const title = $_mb_26(config, "1");
  const values = $_mb_26(config, "2");
  const initial = $_mb_26(config, "3");
  const stage = $_mb_26(config, "4");
  const label = $_mb_22($_mb_23("document"), "createElement", [$_mb_15("label")]);
  const select = $_mb_22($_mb_23("document"), "createElement", [$_mb_15("select")]);
  $_mb_50(label, "className", $_mb_15("board-control"));
  $_mb_22(label, "append", [$_mb_22($_mb_23("document"), "createTextNode", [$_mb_18(title, $_mb_15(" "))])]);
  $_mb_22(select, "setAttribute", [$_mb_15("aria-label"), title]);
  $_mb_22(values, "forEach", [$_mb_15((value) => {
    const option = $_mb_22($_mb_23("document"), "createElement", [$_mb_15("option")]);
    $_mb_50(option, "value", $_mb_52($_mb_23("String"), [value]));
    $_mb_50(option, "textContent", $_mb_52($_mb_23("String"), [value]));
    $_mb_22(select, "append", [option]);
    return $_mb_48();
  })]);
  $_mb_50(select, "value", $_mb_52($_mb_23("String"), [initial]));
  $_mb_22(label, "append", [select]);
  $_mb_22(select, "addEventListener", [$_mb_15("change"), $_mb_15(() => {
    $_mb_52(on_before_change, []);
    $_mb_22($_mb_26(diagram, "studio"), "set", [name, $_mb_26(select, "value")]);
    $_mb_52(on_change, [stage]);
    return $_mb_48();
  })]);
  $_mb_50(label, "reset", $_mb_15(() => {
    $_mb_50(select, "value", $_mb_52($_mb_23("String"), [initial]));
    $_mb_22($_mb_26(diagram, "studio"), "reset", []);
    return $_mb_48();
  }));
  return label;
}
function $_mb_57() {
  return $_mb_21(new $_mb_0([{ _0: "render", _1: $_mb_15($_mb_55) }, { _0: "controls", _1: $_mb_15($_mb_56) }, { _0: "neuron", _1: $_mb_14 }, { _0: "probabilityLoss", _1: $_mb_24 }, { _0: "advantages", _1: $_mb_36 }, { _0: "allocation", _1: $_mb_32 }, { _0: "route", _1: $_mb_25 }, { _0: "quantize", _1: $_mb_33 }], 8));
}
const api = $_mb_57();
if (typeof window !== "undefined") window.LunaWhiteboard = api;
if (typeof module !== "undefined") module.exports = api;
})();
