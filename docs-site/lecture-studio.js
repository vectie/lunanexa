// Generated from docs-site/src/studio by moon run docs-site/build.mbtx
(() => {
function $_mb_0(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
var $_mb_1 = (a, b) => (a % b);
var $_mb_2 = () => globalThis;
var $_mb_3 = (obj, key) => obj[key];
var $_mb_4 = (obj, key, value) => { obj[key] = value };
var $_mb_5 = (self, args) => self(...args);
var $_mb_6 = (self, key, args) => self[key](...args);
var $_mb_7 = () => new Object();
var $_mb_8 = () => null;
var $_mb_9 = (n) => Object.is(n, null);
var $_mb_10 = (n) => Object.is(n, undefined);
var $_mb_11 = (n) => Object.is(typeof n, "number");
var $_mb_12 = (n) => Object.is(typeof n, "string");
function $_mb_13(param0) {
  this.val = param0;
}
var $_mb_14 = $_mb_2();
const _p = $_mb_15();
var $_mb_16 = _p;
var $_mb_17 = $_mb_18(new $_mb_0([{ _0: "ink", _1: $_mb_19("#172945") }, { _0: "muted", _1: $_mb_19("#64748b") }, { _0: "line", _1: $_mb_19("#cbd5e1") }, { _0: "paper", _1: $_mb_19("#fff") }, { _0: "model", _1: $_mb_19("#7965c7") }, { _0: "data", _1: $_mb_19("#dda846") }, { _0: "compute", _1: $_mb_19("#338ea7") }, { _0: "output", _1: $_mb_19("#26947e") }, { _0: "red", _1: $_mb_19("#c86b67") }, { _0: "dark", _1: $_mb_19("#18263f") }], 10));
var $_mb_20 = $_mb_19((weight, arg_1) => {
  const rate = $_mb_21(arg_1, () => $_mb_22(0.05));
  const xs = $_mb_23([$_mb_24(1), $_mb_24(2), $_mb_24(3)]);
  const loss = $_mb_22($_mb_25($_mb_26(xs, "reduce", [$_mb_19((sum, x) => $_mb_27(sum, $_mb_26($_mb_28("Math"), "pow", [$_mb_22($_mb_25($_mb_22($_mb_25(weight) * $_mb_25(x))) - $_mb_25($_mb_22($_mb_25($_mb_24(2)) * $_mb_25(x)))), $_mb_24(2)]))), $_mb_24(0)])) / $_mb_25($_mb_24(3)));
  const gradient = $_mb_22($_mb_25($_mb_26(xs, "reduce", [$_mb_19((sum, x) => $_mb_27(sum, $_mb_22($_mb_25($_mb_22($_mb_25($_mb_24(2)) * $_mb_25($_mb_22($_mb_25($_mb_22($_mb_25(weight) * $_mb_25(x))) - $_mb_25($_mb_22($_mb_25($_mb_24(2)) * $_mb_25(x))))))) * $_mb_25(x)))), $_mb_24(0)])) / $_mb_25($_mb_24(3)));
  return $_mb_18(new $_mb_0([{ _0: "weight", _1: weight }, { _0: "loss", _1: loss }, { _0: "next", _1: $_mb_22($_mb_25(weight) - $_mb_25($_mb_22($_mb_25(rate) * $_mb_25(gradient)))) }], 3));
});
var $_mb_29 = $_mb_19((values, random) => {
  let total = $_mb_24(0);
  let _tmp = $_mb_24(0);
  while (true) {
    const i = _tmp;
    if ($_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_32(values, "length"))))) {
      total = $_mb_27(total, $_mb_33(values, i));
      total;
      if ($_mb_30($_mb_31($_mb_25(random) < $_mb_25(total)))) {
        return i;
      }
      _tmp = $_mb_22($_mb_25(i) + 1);
      continue;
    } else {
      break;
    }
  }
  return $_mb_22($_mb_25($_mb_32(values, "length")) - $_mb_25($_mb_24(1)));
});
var $_mb_34 = $_mb_19((rain) => $_mb_30(rain) ? $_mb_18(new $_mb_0([{ _0: "place", _1: $_mb_19("museum") }, { _0: "tool", _1: $_mb_19("museum_hours") }, { _0: "result", _1: $_mb_19("09:00–17:00") }], 3)) : $_mb_18(new $_mb_0([{ _0: "place", _1: $_mb_19("park") }, { _0: "tool", _1: $_mb_19("park_route") }, { _0: "result", _1: $_mb_19("2 km") }], 3)));
var $_mb_35 = $_mb_19(() => $_mb_18(new $_mb_0([{ _0: "input", _1: $_mb_23([$_mb_24(20), $_mb_24(100), $_mb_24(3)]) }, { _0: "ordinary", _1: $_mb_26($_mb_23([$_mb_24(20), $_mb_24(100), $_mb_24(3)]), "sort", []) }, { _0: "numeric", _1: $_mb_26($_mb_23([$_mb_24(20), $_mb_24(100), $_mb_24(3)]), "sort", [$_mb_19((a, b) => $_mb_22($_mb_25(a) - $_mb_25(b)))]) }], 3)));
var $_mb_36 = $_mb_19((arg_0) => {
  const temperature = $_mb_21(arg_0, () => $_mb_24(1));
  const values = $_mb_26($_mb_23([$_mb_22(0.6), $_mb_22(0.3), $_mb_22(0.1)]), "map", [$_mb_19((p) => $_mb_26($_mb_28("Math"), "pow", [p, $_mb_22($_mb_25($_mb_24(1)) / $_mb_25(temperature))]))]);
  const sum = $_mb_26(values, "reduce", [$_mb_19((a, b) => $_mb_27(a, b)), $_mb_24(0)]);
  return $_mb_26(values, "map", [$_mb_19((p) => $_mb_22($_mb_25(p) / $_mb_25(sum)))]);
});
var $_mb_37 = $_mb_19((weights, values) => $_mb_26($_mb_33(values, $_mb_24(0)), "map", [$_mb_19((__value, j) => $_mb_26(values, "reduce", [$_mb_19((sum, v_value, i) => $_mb_27(sum, $_mb_22($_mb_25($_mb_33(weights, i)) * $_mb_25($_mb_33(v_value, j))))), $_mb_24(0)]))]));
function $_mb_38(self, other) {
  return $_mb_1(self, other);
}
function $_mb_39(self, key) {
  return $_mb_3(self, key);
}
function $_mb_40(self, key, value) {
  $_mb_4(self, key, value);
}
function $_mb_41(self, args) {
  return $_mb_5(self, args);
}
function $_mb_42(self, args) {
  return $_mb_5(self, args);
}
function $_mb_43(self, args) {
  return $_mb_5(self, args);
}
function $_mb_44(self, args) {
  return $_mb_5(self, args);
}
function $_mb_45(self, key, args) {
  return $_mb_6(self, key, args);
}
function $_mb_46(self, key, args) {
  return $_mb_6(self, key, args);
}
function $_mb_47(self, key, value) {
  $_mb_4(self, key, value);
}
function $_mb_15() {
  return $_mb_8();
}
function $_mb_48(target, key) {
  return $_mb_39(target, key);
}
function $_mb_49(v) {
  return !$_mb_9(v) && !$_mb_10(v);
}
function $_mb_26(target, name, args) {
  return $_mb_45(target, name, args);
}
function $_mb_28(name) {
  return $_mb_48($_mb_14, name);
}
function $_mb_50() {
  return $_mb_28("undefined");
}
function $_mb_32(target, key) {
  return $_mb_49(target) ? $_mb_48(target, key) : $_mb_50();
}
function $_mb_19(item) {
  return item;
}
function $_mb_24(item) {
  return item;
}
function $_mb_22(item) {
  return item;
}
function $_mb_31(item) {
  return item;
}
function $_mb_51(item) {
  return item;
}
function $_mb_18(fields) {
  const result = $_mb_7();
  const _bind = fields.len;
  const _bind$2 = fields.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const _foreach_element = _bind$2[_];
      const _key = _foreach_element._0;
      const _value = _foreach_element._1;
      $_mb_47(result, _key, _value);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return result;
}
function $_mb_30(item) {
  return $_mb_44($_mb_28("Boolean"), [item]);
}
function $_mb_52(item) {
  return $_mb_42($_mb_28("String"), [item]);
}
function $_mb_25(item) {
  return $_mb_43($_mb_28("Number"), [item]);
}
function $_mb_53(left, right) {
  if ($_mb_11(left) && $_mb_11(right)) {
    return $_mb_25(left) === $_mb_25(right);
  }
  return $_mb_46($_mb_28("Object"), "is", [left, right]);
}
function $_mb_27(left, right) {
  return $_mb_12(left) || $_mb_12(right) ? $_mb_19(`${$_mb_52(left)}${$_mb_52(right)}`) : $_mb_22($_mb_25(left) + $_mb_25(right));
}
function $_mb_23(items) {
  return $_mb_19(items);
}
function $_mb_54(items) {
  return $_mb_26($_mb_28("Object"), "assign", items);
}
function $_mb_33(source, key) {
  return $_mb_49(source) ? $_mb_39(source, $_mb_52(key)) : $_mb_50();
}
function $_mb_55(target, key, value) {
  $_mb_40(target, key, value);
  return value;
}
function $_mb_56(item, other) {
  return $_mb_30(item) ? item : other();
}
function $_mb_57(item, next) {
  return $_mb_30(item) ? next() : item;
}
function $_mb_21(item, other) {
  return $_mb_10(item) ? other() : item;
}
function $_mb_58(callable, args) {
  return $_mb_41(callable, args);
}
function $_mb_59(target, key, args) {
  return $_mb_49($_mb_32(target, key)) ? $_mb_26(target, key, args) : $_mb_50();
}
function $_mb_60(mode) {
  const waiting = $_mb_26($_mb_23([$_mb_24(2), $_mb_24(4), $_mb_24(1), $_mb_24(3)]), "map", [$_mb_19((length, i) => $_mb_18(new $_mb_0([{ _0: "id", _1: $_mb_33($_mb_19("ABCD"), i) }, { _0: "length", _1: length }, { _0: "count", _1: $_mb_24(0) }], 3)))]);
  const slots = $_mb_23([$_mb_16, $_mb_16]);
  const rounds = $_mb_23([]);
  while (true) {
    if ($_mb_30($_mb_56($_mb_32(waiting, "length"), () => $_mb_26(slots, "some", [$_mb_28("Boolean")])))) {
      if ($_mb_30($_mb_56($_mb_31($_mb_53(mode, $_mb_19("continuous"))), () => $_mb_26(slots, "every", [$_mb_19((s) => $_mb_56($_mb_31(!$_mb_30(s)), () => $_mb_31($_mb_53($_mb_32(s, "count"), $_mb_32(s, "length")))))])))) {
        let _tmp = $_mb_24(0);
        while (true) {
          const i = _tmp;
          if ($_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_24(2))))) {
            if ($_mb_30($_mb_56($_mb_31(!$_mb_30($_mb_33(slots, i))), () => $_mb_31($_mb_53($_mb_32($_mb_33(slots, i), "count"), $_mb_32($_mb_33(slots, i), "length")))))) {
              $_mb_55(slots, $_mb_52(i), $_mb_56($_mb_26(waiting, "shift", []), () => $_mb_16));
            }
            _tmp = $_mb_22($_mb_25(i) + 1);
            continue;
          } else {
            break;
          }
        }
      }
      const cells = $_mb_26(slots, "map", [$_mb_19((s) => $_mb_30($_mb_57(s, () => $_mb_31($_mb_25($_mb_32(s, "count")) < $_mb_25($_mb_32(s, "length"))))) ? $_mb_18(new $_mb_0([{ _0: "id", _1: $_mb_32(s, "id") }, { _0: "token", _1: $_mb_55(s, "count", $_mb_27($_mb_32(s, "count"), $_mb_24(1))) }, { _0: "length", _1: $_mb_32(s, "length") }], 3)) : $_mb_16)]);
      if ($_mb_30($_mb_31(!$_mb_30($_mb_26(cells, "some", [$_mb_28("Boolean")]))))) {
        break;
      }
      $_mb_26(rounds, "push", [cells]);
      if ($_mb_30($_mb_31($_mb_53(mode, $_mb_19("continuous"))))) {
        let _tmp = $_mb_24(0);
        while (true) {
          const i = _tmp;
          if ($_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_24(2))))) {
            if ($_mb_30($_mb_31($_mb_53($_mb_32($_mb_33(slots, i), "count"), $_mb_32($_mb_33(slots, i), "length"))))) {
              $_mb_55(slots, $_mb_52(i), $_mb_16);
            }
            _tmp = $_mb_22($_mb_25(i) + 1);
            continue;
          } else {
            break;
          }
        }
      }
      continue;
    } else {
      break;
    }
  }
  return rounds;
}
function $_mb_61(rect, p, x, y, arg_3, arg_4) {
  const w = $_mb_21(arg_3, () => $_mb_24(210));
  const ht = $_mb_21(arg_4, () => $_mb_24(160));
  $_mb_58(rect, [p, x, y, w, ht, $_mb_19("#234961"), $_mb_19("#4f7b8e"), $_mb_24(9)]);
  let _tmp = $_mb_24(0);
  while (true) {
    const i = _tmp;
    if ($_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_24(12))))) {
      $_mb_58(rect, [p, $_mb_27($_mb_27(x, $_mb_24(15)), $_mb_22($_mb_25($_mb_22($_mb_25(i) * $_mb_25($_mb_22($_mb_25(w) - $_mb_25($_mb_24(30)))))) / $_mb_25($_mb_24(12)))), $_mb_22($_mb_25(y) - $_mb_25($_mb_24(8))), $_mb_24(5), $_mb_24(10), $_mb_19("#88a4b4"), $_mb_19("none"), $_mb_24(1)]);
      $_mb_58(rect, [p, $_mb_27($_mb_27(x, $_mb_24(15)), $_mb_22($_mb_25($_mb_22($_mb_25(i) * $_mb_25($_mb_22($_mb_25(w) - $_mb_25($_mb_24(30)))))) / $_mb_25($_mb_24(12)))), $_mb_22($_mb_25($_mb_27(y, ht)) - $_mb_25($_mb_24(2))), $_mb_24(5), $_mb_24(10), $_mb_19("#88a4b4"), $_mb_19("none"), $_mb_24(1)]);
      _tmp = $_mb_22($_mb_25(i) + 1);
      continue;
    } else {
      break;
    }
  }
  const die = $_mb_26($_mb_28("Math"), "min", [$_mb_22($_mb_25(w) * $_mb_25($_mb_22(0.43))), $_mb_22($_mb_25(ht) * $_mb_25($_mb_22(0.6)))]);
  const dx = $_mb_27(x, $_mb_22($_mb_25($_mb_22($_mb_25(w) - $_mb_25(die))) / $_mb_25($_mb_24(2))));
  const dy = $_mb_27(y, $_mb_22($_mb_25($_mb_22($_mb_25(ht) - $_mb_25(die))) / $_mb_25($_mb_24(2))));
  $_mb_58(rect, [p, $_mb_22($_mb_25(dx) - $_mb_25($_mb_24(6))), $_mb_22($_mb_25(dy) - $_mb_25($_mb_24(6))), $_mb_27(die, $_mb_24(12)), $_mb_27(die, $_mb_24(12)), $_mb_19("#101f35"), $_mb_19("#8cd0d4"), $_mb_24(4)]);
  let _tmp$2 = $_mb_24(0);
  while (true) {
    const r = _tmp$2;
    if ($_mb_30($_mb_31($_mb_25(r) < $_mb_25($_mb_24(6))))) {
      let _tmp$3 = $_mb_24(0);
      while (true) {
        const k = _tmp$3;
        if ($_mb_30($_mb_31($_mb_25(k) < $_mb_25($_mb_24(6))))) {
          $_mb_58(rect, [p, $_mb_27($_mb_27(dx, $_mb_22($_mb_25($_mb_22($_mb_25(k) * $_mb_25(die))) / $_mb_25($_mb_24(6)))), $_mb_24(1)), $_mb_27($_mb_27(dy, $_mb_22($_mb_25($_mb_22($_mb_25(r) * $_mb_25(die))) / $_mb_25($_mb_24(6)))), $_mb_24(1)), $_mb_22($_mb_25($_mb_22($_mb_25(die) / $_mb_25($_mb_24(6)))) - $_mb_25($_mb_24(3))), $_mb_22($_mb_25($_mb_22($_mb_25(die) / $_mb_25($_mb_24(6)))) - $_mb_25($_mb_24(3))), $_mb_30($_mb_22($_mb_38($_mb_25($_mb_27(k, r)), $_mb_25($_mb_24(3))))) ? $_mb_19("#559aa9") : $_mb_19("#a4ded1"), $_mb_19("none"), $_mb_24(1)]);
          _tmp$3 = $_mb_22($_mb_25(k) + 1);
          continue;
        } else {
          break;
        }
      }
      _tmp$2 = $_mb_22($_mb_25(r) + 1);
      continue;
    } else {
      break;
    }
  }
  let _tmp$3 = $_mb_24(0);
  while (true) {
    const i = _tmp$3;
    if ($_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_24(4))))) {
      const mx = $_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_24(2)))) ? $_mb_27(x, $_mb_24(12)) : $_mb_22($_mb_25($_mb_27(x, w)) - $_mb_25($_mb_24(39)));
      const my = $_mb_27($_mb_27(y, $_mb_24(22)), $_mb_22($_mb_25($_mb_22($_mb_38($_mb_25(i), $_mb_25($_mb_24(2))))) * $_mb_25($_mb_22($_mb_25(ht) - $_mb_25($_mb_24(70))))));
      $_mb_58(rect, [p, mx, my, $_mb_24(27), $_mb_24(43), $_mb_19("#7290a3"), $_mb_19("#a4bbc6"), $_mb_24(3)]);
      _tmp$3 = $_mb_22($_mb_25(i) + 1);
      continue;
    } else {
      break;
    }
  }
  return $_mb_50();
}
function $_mb_62(_env, p, x, y, arg_3, arg_4, arg_5) {
  const text = _env._3;
  const say = _env._2;
  const path = _env._1;
  const rect = _env._0;
  const w = $_mb_21(arg_3, () => $_mb_24(205));
  const ht = $_mb_21(arg_4, () => $_mb_24(135));
  const name = $_mb_21(arg_5, () => $_mb_58(say, [$_mb_19("语言模型"), $_mb_19("LLM")]));
  let _tmp = $_mb_24(5);
  while (true) {
    const i = _tmp;
    if ($_mb_30($_mb_31($_mb_25(i) >= $_mb_25($_mb_24(0))))) {
      const off = $_mb_22($_mb_25(i) * $_mb_25($_mb_24(9)));
      $_mb_58(path, [p, $_mb_19(`M${$_mb_52($_mb_27(x, off))} ${$_mb_52($_mb_22($_mb_25(y) - $_mb_25(off)))} h${$_mb_52(w)} l18 15 v${$_mb_52(ht)} h-${$_mb_52(w)} l-18 -15 Z`), $_mb_30(i) ? $_mb_19("#a497d0") : $_mb_19("#7260b0"), $_mb_24(1), $_mb_30(i) ? $_mb_19("#e9e5f5") : $_mb_19("#d9d1ef")]);
      _tmp = $_mb_22($_mb_25(i) - 1);
      continue;
    } else {
      break;
    }
  }
  $_mb_58(rect, [p, $_mb_27(x, $_mb_24(15)), $_mb_27(y, $_mb_24(15)), $_mb_22($_mb_25(w) - $_mb_25($_mb_24(12))), $_mb_22($_mb_25(ht) - $_mb_25($_mb_24(14))), $_mb_19("#493d77"), $_mb_19("none"), $_mb_24(3)]);
  let _tmp$2 = $_mb_24(0);
  while (true) {
    const i = _tmp$2;
    if ($_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_24(7))))) {
      let _tmp$3 = $_mb_24(0);
      while (true) {
        const j = _tmp$3;
        if ($_mb_30($_mb_31($_mb_25(j) < $_mb_25($_mb_24(3))))) {
          $_mb_58(rect, [p, $_mb_27($_mb_27(x, $_mb_24(28)), $_mb_22($_mb_25($_mb_22($_mb_25(i) * $_mb_25($_mb_22($_mb_25(w) - $_mb_25($_mb_24(40)))))) / $_mb_25($_mb_24(7)))), $_mb_27($_mb_27(y, $_mb_24(31)), $_mb_22($_mb_25(j) * $_mb_25($_mb_24(21)))), $_mb_24(12), $_mb_24(12), $_mb_30($_mb_22($_mb_38($_mb_25($_mb_27(i, j)), $_mb_25($_mb_24(3))))) ? $_mb_19("#8477b6") : $_mb_19("#b8acd9"), $_mb_19("none"), $_mb_24(1)]);
          _tmp$3 = $_mb_22($_mb_25(j) + 1);
          continue;
        } else {
          break;
        }
      }
      _tmp$2 = $_mb_22($_mb_25(i) + 1);
      continue;
    } else {
      break;
    }
  }
  $_mb_58(text, [p, $_mb_27($_mb_27(x, $_mb_22($_mb_25(w) / $_mb_25($_mb_24(2)))), $_mb_24(10)), $_mb_22($_mb_25($_mb_27(y, ht)) - $_mb_25($_mb_24(10))), name, $_mb_24(21), $_mb_19("#fff"), $_mb_19("middle"), $_mb_24(650)]);
  return $_mb_50();
}
function $_mb_63(_env, p, x, y, arg_3, arg_4, arg_5) {
  const text = _env._3;
  const path = _env._2;
  const circle = _env._1;
  const rect = _env._0;
  const w = $_mb_21(arg_3, () => $_mb_24(150));
  const ht = $_mb_21(arg_4, () => $_mb_24(235));
  const label = $_mb_21(arg_5, () => $_mb_19("GPU NODE"));
  $_mb_58(path, [p, $_mb_19(`M${$_mb_52(x)} ${$_mb_52(y)} l15 -12 h${$_mb_52(w)} v${$_mb_52(ht)} l-15 12 Z`), $_mb_19("#4b5e76"), $_mb_24(1), $_mb_19("#26374d")]);
  $_mb_58(rect, [p, x, y, w, ht, $_mb_19("#17253b"), $_mb_19("#6e829a"), $_mb_24(5)]);
  let _tmp = $_mb_24(0);
  while (true) {
    const i = _tmp;
    if ($_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_26($_mb_28("Math"), "min", [$_mb_24(6), $_mb_26($_mb_28("Math"), "max", [$_mb_24(2), $_mb_26($_mb_28("Math"), "floor", [$_mb_22($_mb_25($_mb_22($_mb_25(ht) - $_mb_25($_mb_24(15)))) / $_mb_25($_mb_24(34)))])])]))))) {
      $_mb_58(rect, [p, $_mb_27(x, $_mb_24(10)), $_mb_27($_mb_27(y, $_mb_24(14)), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(34)))), $_mb_22($_mb_25(w) - $_mb_25($_mb_24(20))), $_mb_24(27), $_mb_19("#3c5069"), $_mb_19("#708399"), $_mb_24(3)]);
      let _tmp$2 = $_mb_24(0);
      while (true) {
        const k = _tmp$2;
        if ($_mb_30($_mb_31($_mb_25(k) < $_mb_25($_mb_24(4))))) {
          $_mb_58(rect, [p, $_mb_27($_mb_27(x, $_mb_24(19)), $_mb_22($_mb_25(k) * $_mb_25($_mb_24(19)))), $_mb_27($_mb_27(y, $_mb_24(22)), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(34)))), $_mb_24(12), $_mb_24(11), $_mb_30($_mb_22($_mb_38($_mb_25(k), $_mb_25($_mb_24(2))))) ? $_mb_19("#728999") : $_mb_19("#746799"), $_mb_19("none"), $_mb_24(1)]);
          _tmp$2 = $_mb_22($_mb_25(k) + 1);
          continue;
        } else {
          break;
        }
      }
      $_mb_58(circle, [p, $_mb_22($_mb_25($_mb_27(x, w)) - $_mb_25($_mb_24(22))), $_mb_27($_mb_27(y, $_mb_24(27)), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(34)))), $_mb_24(3), $_mb_19("#8dd1b4")]);
      _tmp = $_mb_22($_mb_25(i) + 1);
      continue;
    } else {
      break;
    }
  }
  $_mb_58(text, [p, $_mb_27(x, $_mb_22($_mb_25(w) / $_mb_25($_mb_24(2)))), $_mb_27($_mb_27(y, ht), $_mb_24(27)), label, $_mb_24(16), $_mb_32($_mb_17, "muted"), $_mb_19("middle"), $_mb_24(600)]);
  return $_mb_50();
}
function $_mb_64(_env, p, x, y, w, ht, title, arg_6) {
  const text = _env._2;
  const circle = _env._1;
  const rect = _env._0;
  const dark = $_mb_21(arg_6, () => $_mb_31(false));
  $_mb_58(rect, [p, x, y, w, ht, $_mb_30(dark) ? $_mb_32($_mb_17, "dark") : $_mb_19("#fff"), $_mb_19("#c5d1dd"), $_mb_24(9)]);
  $_mb_58(rect, [p, x, y, w, $_mb_24(34), $_mb_30(dark) ? $_mb_19("#2a3b56") : $_mb_19("#edf1f6"), $_mb_19("none"), $_mb_24(9)]);
  $_mb_58(rect, [p, x, $_mb_27(y, $_mb_24(23)), w, $_mb_24(11), $_mb_30(dark) ? $_mb_19("#2a3b56") : $_mb_19("#edf1f6"), $_mb_19("none"), $_mb_24(0)]);
  $_mb_26($_mb_23([$_mb_19("#d78680"), $_mb_19("#dfbd74"), $_mb_19("#83b7a0")]), "forEach", [$_mb_19((col, i) => $_mb_58(circle, [p, $_mb_27($_mb_27(x, $_mb_24(16)), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(14)))), $_mb_27(y, $_mb_24(16)), $_mb_24(4), col]))]);
  $_mb_58(text, [p, $_mb_27(x, $_mb_24(66)), $_mb_27(y, $_mb_24(23)), title, $_mb_24(15), $_mb_30(dark) ? $_mb_19("#d6e2f1") : $_mb_32($_mb_17, "muted")]);
  return $_mb_50();
}
function $_mb_65(_env, p, x, y, w, ht, title, arg_6, arg_7) {
  const text = _env._2;
  const path = _env._1;
  const rect = _env._0;
  const lines = $_mb_21(arg_6, () => $_mb_23([]));
  const highlight = $_mb_21(arg_7, () => $_mb_22(-$_mb_25($_mb_24(1))));
  $_mb_58(path, [p, $_mb_19(`M${$_mb_52(x)} ${$_mb_52(y)} h${$_mb_52($_mb_22($_mb_25(w) - $_mb_25($_mb_24(22))))} l22 22 v${$_mb_52($_mb_22($_mb_25(ht) - $_mb_25($_mb_24(22))))} h-${$_mb_52(w)} Z`), $_mb_19("#c7d2df"), $_mb_22(1.3), $_mb_19("#fff")]);
  $_mb_58(path, [p, $_mb_19(`M${$_mb_52($_mb_22($_mb_25($_mb_27(x, w)) - $_mb_25($_mb_24(22))))} ${$_mb_52(y)} v22 h22`), $_mb_19("#c7d2df"), $_mb_22(1.3), $_mb_19("#edf2f8")]);
  $_mb_58(text, [p, $_mb_27(x, $_mb_24(18)), $_mb_27(y, $_mb_24(36)), title, $_mb_24(19), $_mb_32($_mb_17, "ink"), $_mb_19("start"), $_mb_24(650)]);
  $_mb_26(lines, "forEach", [$_mb_19((line, i) => {
    if ($_mb_30($_mb_31($_mb_53(i, highlight)))) {
      $_mb_58(rect, [p, $_mb_27(x, $_mb_24(10)), $_mb_27($_mb_27(y, $_mb_24(52)), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(32)))), $_mb_22($_mb_25(w) - $_mb_25($_mb_24(20))), $_mb_24(29), $_mb_19("#fff1cc"), $_mb_19("none"), $_mb_24(3)]);
    }
    $_mb_58(text, [p, $_mb_27(x, $_mb_24(18)), $_mb_27($_mb_27(y, $_mb_24(74)), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(32)))), line, $_mb_24(17), $_mb_30($_mb_31($_mb_53(i, highlight))) ? $_mb_19("#8a6115") : $_mb_32($_mb_17, "muted")]);
    return $_mb_50();
  })]);
  return $_mb_50();
}
function $_mb_66(rect, p, x, y, width, height, arg_5) {
  const color = $_mb_21(arg_5, () => $_mb_32($_mb_17, "compute"));
  let _tmp = $_mb_24(0);
  while (true) {
    const i = _tmp;
    if ($_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_24(66))))) {
      const amp = $_mb_22($_mb_25($_mb_27($_mb_22($_mb_25($_mb_26($_mb_28("Math"), "pow", [$_mb_26($_mb_28("Math"), "sin", [$_mb_22($_mb_25(i) * $_mb_25($_mb_22(1.7)))]), $_mb_24(2)])) * $_mb_25($_mb_22(0.65))), $_mb_22($_mb_25($_mb_26($_mb_28("Math"), "pow", [$_mb_26($_mb_28("Math"), "cos", [$_mb_22($_mb_25(i) * $_mb_25($_mb_22(0.31)))]), $_mb_24(2)])) * $_mb_25($_mb_22(0.35))))) * $_mb_25(height));
      $_mb_58(rect, [p, $_mb_27(x, $_mb_22($_mb_25($_mb_22($_mb_25(i) * $_mb_25(width))) / $_mb_25($_mb_24(66)))), $_mb_22($_mb_25(y) - $_mb_25($_mb_22($_mb_25(amp) / $_mb_25($_mb_24(2))))), $_mb_24(3), amp, color, $_mb_19("none"), $_mb_24(1)]);
      _tmp = $_mb_22($_mb_25(i) + 1);
      continue;
    } else {
      break;
    }
  }
  return $_mb_50();
}
function $_mb_67(_env, p, x, y, w, ht) {
  const text = _env._4;
  const path = _env._3;
  const circle = _env._2;
  const rect = _env._1;
  const svg = _env._0;
  const view = $_mb_58(svg, [$_mb_19("svg"), $_mb_18(new $_mb_0([{ _0: "x", _1: x }, { _0: "y", _1: y }, { _0: "width", _1: w }, { _0: "height", _1: ht }, { _0: "viewBox", _1: $_mb_19("0 0 240 210") }], 5))]);
  $_mb_26(p, "append", [view]);
  $_mb_58(rect, [view, $_mb_24(0), $_mb_24(0), $_mb_24(240), $_mb_24(210), $_mb_19("#d7e8ed")]);
  $_mb_58(circle, [view, $_mb_24(188), $_mb_24(37), $_mb_24(21), $_mb_19("#efd099")]);
  $_mb_58(path, [view, $_mb_19("M0 175 L240 169 V210 H0 Z"), $_mb_19("none"), $_mb_24(0), $_mb_19("#c7d8cb")]);
  $_mb_58(rect, [view, $_mb_24(43), $_mb_24(57), $_mb_24(151), $_mb_24(127), $_mb_19("#e9d6b7"), $_mb_19("none"), $_mb_24(1)]);
  $_mb_58(path, [view, $_mb_19("M34 60 L118 24 L203 60 Z"), $_mb_19("#8c7767"), $_mb_24(1), $_mb_19("#9a7160")]);
  $_mb_58(rect, [view, $_mb_24(60), $_mb_24(94), $_mb_24(53), $_mb_24(65), $_mb_19("#537b80"), $_mb_19("#b0997f"), $_mb_24(3)]);
  $_mb_58(rect, [view, $_mb_24(131), $_mb_24(94), $_mb_24(45), $_mb_24(90), $_mb_19("#486e71"), $_mb_19("#ae9479"), $_mb_24(3)]);
  $_mb_58(path, [view, $_mb_19("M86 95 V158 M61 125 H112 M152 95 V182"), $_mb_19("#d7d9bc"), $_mb_24(2)]);
  $_mb_58(rect, [view, $_mb_24(40), $_mb_24(74), $_mb_24(157), $_mb_24(24), $_mb_19("#578778"), $_mb_19("none"), $_mb_24(1)]);
  let _tmp = $_mb_24(0);
  while (true) {
    const i = _tmp;
    if ($_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_24(8))))) {
      $_mb_58(rect, [view, $_mb_27($_mb_24(44), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(19)))), $_mb_24(74), $_mb_24(9), $_mb_24(24), $_mb_19("#d2d9bf"), $_mb_19("none"), $_mb_24(0)]);
      _tmp = $_mb_22($_mb_25(i) + 1);
      continue;
    } else {
      break;
    }
  }
  $_mb_58(text, [view, $_mb_24(116), $_mb_24(69), $_mb_19("CAFÉ"), $_mb_24(12), $_mb_19("#4c6054"), $_mb_19("middle"), $_mb_24(650)]);
  $_mb_58(rect, [view, $_mb_24(41), $_mb_24(184), $_mb_24(156), $_mb_24(10), $_mb_19("#bdb497"), $_mb_19("none"), $_mb_24(1)]);
  $_mb_58(rect, [view, $_mb_24(17), $_mb_24(146), $_mb_24(10), $_mb_24(43), $_mb_19("#8b7562"), $_mb_19("none"), $_mb_24(1)]);
  $_mb_58(circle, [view, $_mb_24(23), $_mb_24(126), $_mb_24(26), $_mb_19("#82a98d")]);
  $_mb_58(circle, [view, $_mb_24(11), $_mb_24(140), $_mb_24(20), $_mb_19("#779d80")]);
  $_mb_58(circle, [view, $_mb_24(37), $_mb_24(141), $_mb_24(20), $_mb_19("#93b39a")]);
  $_mb_58(rect, [view, $_mb_24(206), $_mb_24(164), $_mb_24(13), $_mb_24(23), $_mb_19("#ad8267"), $_mb_19("none"), $_mb_24(2)]);
  $_mb_58(path, [view, $_mb_19("M211 165 Q188 141 205 135 Q221 142 211 165 M212 165 Q227 140 232 146 Q235 161 212 165"), $_mb_19("none"), $_mb_24(0), $_mb_19("#709c83")]);
  return view;
}
function $_mb_68(_env, p, x, y, width, rows) {
  const text = _env._3;
  const say = _env._2;
  const path = _env._1;
  const rect = _env._0;
  $_mb_58(rect, [p, x, y, width, $_mb_27($_mb_24(36), $_mb_22($_mb_25($_mb_32(rows, "length")) * $_mb_25($_mb_24(42)))), $_mb_19("#fff"), $_mb_32($_mb_17, "line"), $_mb_24(5)]);
  $_mb_58(rect, [p, x, y, width, $_mb_24(36), $_mb_19("#e9eef6"), $_mb_19("none"), $_mb_24(4)]);
  const widths = $_mb_23([$_mb_22(0.45), $_mb_22(0.27), $_mb_22(0.28)]);
  const heads = $_mb_58(say, [$_mb_23([$_mb_19("事项"), $_mb_19("负责人"), $_mb_19("日期")]), $_mb_23([$_mb_19("Task"), $_mb_19("Owner"), $_mb_19("Date")])]);
  const dx = new $_mb_13(x);
  $_mb_26(heads, "forEach", [$_mb_19((label, i) => {
    $_mb_58(text, [p, $_mb_27(dx.val, $_mb_24(12)), $_mb_27(y, $_mb_24(25)), label, $_mb_24(16), $_mb_32($_mb_17, "muted"), $_mb_19("start"), $_mb_24(650)]);
    dx.val = $_mb_27(dx.val, $_mb_22($_mb_25(width) * $_mb_25($_mb_33(widths, i))));
    dx.val;
    return $_mb_50();
  })]);
  $_mb_26(rows, "forEach", [$_mb_19((row, i) => {
    $_mb_58(path, [p, $_mb_19(`M${$_mb_52(x)} ${$_mb_52($_mb_27($_mb_27(y, $_mb_24(36)), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(42)))))} h${$_mb_52(width)}`), $_mb_19("#e3e9f0"), $_mb_24(1)]);
    const dx$2 = new $_mb_13(x);
    $_mb_26(row, "forEach", [$_mb_19((cell, j) => {
      $_mb_58(text, [p, $_mb_27(dx$2.val, $_mb_24(12)), $_mb_27($_mb_27(y, $_mb_24(65)), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(42)))), cell, $_mb_24(18), $_mb_30($_mb_31($_mb_53(j, $_mb_24(1)))) ? $_mb_32($_mb_17, "model") : $_mb_32($_mb_17, "ink")]);
      dx$2.val = $_mb_27(dx$2.val, $_mb_22($_mb_25(width) * $_mb_25($_mb_33(widths, j))));
      dx$2.val;
      return $_mb_50();
    })]);
    return $_mb_50();
  })]);
  return $_mb_50();
}
function $_mb_69(root, visual, locale, h) {
  const svg = $_mb_32(h, "svg");
  const svg_text = $_mb_32(h, "svgText");
  const stage = $_mb_32(h, "stage");
  const arrow = $_mb_32(h, "arrow");
  const en = $_mb_31($_mb_53(locale, $_mb_19("en")));
  const scene = $_mb_32(visual, "scene");
  const say = $_mb_19((zh, english) => $_mb_30(en) ? english : zh);
  const diagram_labels = $_mb_18(new $_mb_0([{ _0: "INPUT → OUTPUT", _1: $_mb_19("输入 → 输出") }, { _0: "MODEL INPUT", _1: $_mb_19("送给模型的输入") }, { _0: "CONTEXT / HARNESS", _1: $_mb_19("上下文 / 外围程序") }, { _0: "RESULT", _1: $_mb_19("返回结果") }, { _0: "TOOL CALL", _1: $_mb_19("工具调用请求") }, { _0: "TOOL RESULT", _1: $_mb_19("工具返回结果") }, { _0: "NEXT TOOL", _1: $_mb_19("下一项工具") }, { _0: "TOOL", _1: $_mb_19("工具") }, { _0: "HARNESS", _1: $_mb_19("外围程序（Harness）") }, { _0: "PRETRAIN", _1: $_mb_19("预训练") }, { _0: "POST-TRAIN", _1: $_mb_19("后训练") }, { _0: "INFERENCE", _1: $_mb_19("推理") }, { _0: "MODEL v1", _1: $_mb_19("模型版本 1") }, { _0: "MODEL v2", _1: $_mb_19("模型版本 2") }, { _0: "MODEL", _1: $_mb_19("模型") }, { _0: "ENGINES / TOOLS", _1: $_mb_19("引擎 / 开发工具") }, { _0: "DOMAIN WORK", _1: $_mb_19("具体工作") }, { _0: "APPLICATION", _1: $_mb_19("应用") }, { _0: "WEIGHTS + GPU", _1: $_mb_19("参数 + GPU") }, { _0: "Engine + weights", _1: $_mb_19("引擎 + 参数") }, { _0: "Model API", _1: $_mb_19("模型 API") }], 21));
  const rect = $_mb_19((p, x, y, w, ht, arg_5, arg_6, arg_7, arg_8) => {
    const fill = $_mb_21(arg_5, () => $_mb_19("#fff"));
    const stroke = $_mb_21(arg_6, () => $_mb_19("none"));
    const radius = $_mb_21(arg_7, () => $_mb_24(7));
    const extra = $_mb_21(arg_8, () => $_mb_18(new $_mb_0([], 0)));
    const r = $_mb_58(svg, [$_mb_19("rect"), $_mb_54([$_mb_18(new $_mb_0([{ _0: "x", _1: x }, { _0: "y", _1: y }, { _0: "width", _1: w }, { _0: "height", _1: ht }, { _0: "rx", _1: radius }, { _0: "fill", _1: fill }, { _0: "stroke", _1: stroke }], 7)), extra, $_mb_18(new $_mb_0([], 0))])]);
    $_mb_26(p, "append", [r]);
    return r;
  });
  const path = $_mb_19((p, d, arg_2, arg_3, arg_4, arg_5) => {
    const stroke = $_mb_21(arg_2, () => $_mb_32($_mb_17, "line"));
    const width = $_mb_21(arg_3, () => $_mb_24(2));
    const fill = $_mb_21(arg_4, () => $_mb_19("none"));
    const extra = $_mb_21(arg_5, () => $_mb_18(new $_mb_0([], 0)));
    const n = $_mb_58(svg, [$_mb_19("path"), $_mb_54([$_mb_18(new $_mb_0([{ _0: "d", _1: d }, { _0: "stroke", _1: stroke }, { _0: "stroke-width", _1: width }, { _0: "fill", _1: fill }], 4)), extra, $_mb_18(new $_mb_0([], 0))])]);
    $_mb_26(p, "append", [n]);
    return n;
  });
  const text = $_mb_19((p, x, y, content, arg_4, arg_5, arg_6, arg_7) => {
    const size = $_mb_21(arg_4, () => $_mb_24(23));
    const fill = $_mb_21(arg_5, () => $_mb_32($_mb_17, "ink"));
    const anchor = $_mb_21(arg_6, () => $_mb_19("start"));
    const weight = $_mb_21(arg_7, () => $_mb_24(400));
    const t = $_mb_58(svg_text, [p, x, y, $_mb_30(en) ? content : $_mb_56($_mb_33(diagram_labels, content), () => content), size, anchor]);
    $_mb_26(t, "setAttribute", [$_mb_19("fill"), fill]);
    $_mb_26(t, "setAttribute", [$_mb_19("font-weight"), weight]);
    return t;
  });
  const circle = $_mb_19((p, x, y, r, fill, arg_5) => {
    const stroke = $_mb_21(arg_5, () => $_mb_19("none"));
    const n = $_mb_58(svg, [$_mb_19("circle"), $_mb_18(new $_mb_0([{ _0: "cx", _1: x }, { _0: "cy", _1: y }, { _0: "r", _1: r }, { _0: "fill", _1: fill }, { _0: "stroke", _1: stroke }], 5))]);
    $_mb_26(p, "append", [n]);
    return n;
  });
  const head = $_mb_19((p, x, y, num_value, content, arg_5) => {
    const color = $_mb_21(arg_5, () => $_mb_32($_mb_17, "model"));
    $_mb_58(text, [p, x, y, $_mb_26($_mb_58($_mb_28("String"), [num_value]), "padStart", [$_mb_24(2), $_mb_19("0")]), $_mb_24(16), color, $_mb_19("start"), $_mb_24(700)]);
    $_mb_58(text, [p, $_mb_27(x, $_mb_24(35)), y, content, $_mb_24(24), $_mb_32($_mb_17, "ink"), $_mb_19("start"), $_mb_24(650)]);
    return $_mb_50();
  });
  const _env = { _0: rect, _1: path, _2: say, _3: text };
  const _env$2 = { _0: rect, _1: circle, _2: path, _3: text };
  const _env$3 = { _0: rect, _1: circle, _2: text };
  const _env$4 = { _0: rect, _1: path, _2: text };
  const _env$5 = { _0: svg, _1: rect, _2: circle, _3: path, _4: text };
  const _env$6 = { _0: rect, _1: path, _2: say, _3: text };
  const card_label = $_mb_19((p, x, y, heading, detail) => {
    $_mb_58(text, [p, x, y, heading, $_mb_24(24), $_mb_32($_mb_17, "ink"), $_mb_19("middle"), $_mb_24(650)]);
    if ($_mb_30(detail)) {
      $_mb_58(text, [p, x, $_mb_27(y, $_mb_24(31)), detail, $_mb_24(18), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
    }
    return $_mb_50();
  });
  $_mb_26($_mb_32(root, "classList"), "add", [$_mb_19("studio-svg")]);
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("pre-post-test-time")]), "includes", [scene])))) {
    $_mb_26($_mb_23([$_mb_23([$_mb_19("PRETRAIN"), $_mb_58(say, [$_mb_19("前文 → 真实下一 Token"), $_mb_19("PREFIX → ACTUAL NEXT TOKEN")]), $_mb_19("MODEL v1"), $_mb_58(say, [$_mb_19("比较目标概率 → 更新参数"), $_mb_19("Target probability → update")])]), $_mb_23([$_mb_19("POST-TRAIN"), $_mb_58(say, [$_mb_19("任务 → 好回答的示范"), $_mb_19("TASK → DEMONSTRATION")]), $_mb_19("MODEL v2"), $_mb_58(say, [$_mb_19("从已有参数继续调整"), $_mb_19("Continue from learned parameters")])]), $_mb_23([$_mb_19("INFERENCE"), $_mb_58(say, [$_mb_19("这一次的任务与上下文"), $_mb_19("This task and its context")]), $_mb_58(say, [$_mb_19("生成 / 搜索 / 比较"), $_mb_19("Generate / search / compare")]), $_mb_58(say, [$_mb_19("本次使用的计算"), $_mb_19("Computation for this task")])])]), "forEach", [$_mb_19((row, i) => {
      const g = $_mb_58(stage, [root, $_mb_27(i, $_mb_24(1))]);
      const x = $_mb_27($_mb_24(20), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(365))));
      $_mb_58(head, [g, x, $_mb_24(28), $_mb_27(i, $_mb_24(1)), $_mb_33(row, $_mb_24(0))]);
      $_mb_65(_env$4, g, $_mb_27(x, $_mb_24(10)), $_mb_24(66), $_mb_24(310), $_mb_24(125), $_mb_33(row, $_mb_24(1)), $_mb_30($_mb_31($_mb_53(i, $_mb_24(0)))) ? $_mb_23([$_mb_19("The sky is → blue"), $_mb_58(say, [$_mb_19("目标 blue 的概率：20% → 60%"), $_mb_19("Target blue probability: 20% → 60%")])]) : $_mb_30($_mb_31($_mb_53(i, $_mb_24(1)))) ? $_mb_23([$_mb_58(say, [$_mb_19("提取待办 → 事项表"), $_mb_19("Extract tasks → a task table")]), $_mb_58(say, [$_mb_19("比较两个回答 → 偏好反馈"), $_mb_19("Compare answers → preferences")])]) : $_mb_23([$_mb_58(say, [$_mb_19("问题 + 资料 → 本次回答"), $_mb_19("Question + material → response")])]), $_mb_50());
      $_mb_58(arrow, [g, $_mb_27(x, $_mb_24(160)), $_mb_24(203), $_mb_27(x, $_mb_24(160)), $_mb_24(244)]);
      $_mb_58(rect, [g, $_mb_27(x, $_mb_24(10)), $_mb_24(260), $_mb_24(310), $_mb_24(75), $_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_24(2)))) ? $_mb_19("#e5ddf3") : $_mb_19("#d9eced"), $_mb_19("none"), $_mb_24(4)]);
      $_mb_58(text, [g, $_mb_27(x, $_mb_24(165)), $_mb_24(307), $_mb_33(row, $_mb_24(2)), $_mb_24(25), $_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_24(2)))) ? $_mb_32($_mb_17, "model") : $_mb_32($_mb_17, "compute"), $_mb_19("middle"), $_mb_24(650)]);
      $_mb_58(text, [g, $_mb_27(x, $_mb_24(165)), $_mb_24(389), $_mb_33(row, $_mb_24(3)), $_mb_24(19), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
      return $_mb_50();
    })]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("prompt-before-after")]), "includes", [scene])))) {
    $_mb_26($_mb_23([$_mb_23([$_mb_58(say, [$_mb_19("整理这份记录。"), $_mb_19("Organize these notes.")]), $_mb_58(say, [$_mb_19("可以是摘要、改写或待办清单。"), $_mb_19("Could mean a summary, rewrite or task list.")])]), $_mb_23([$_mb_58(say, [$_mb_19("提取事项、负责人、日期。"), $_mb_19("Extract task, owner and date.")]), $_mb_58(say, [$_mb_19("用表格；没提及的信息留空。"), $_mb_19("Use a table; keep missing fields absent.")])])]), "forEach", [$_mb_19((row, i) => {
      const g = $_mb_58(stage, [root, $_mb_27(i, $_mb_24(1))]);
      const x = $_mb_27($_mb_24(25), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(555))));
      $_mb_64(_env$3, g, x, $_mb_24(38), $_mb_24(500), $_mb_24(315), $_mb_58(say, [$_mb_30(i) ? $_mb_19("明确的任务说明") : $_mb_19("宽泛的任务说明"), $_mb_30(i) ? $_mb_19("SPECIFIC TASK") : $_mb_19("BROAD TASK")]), $_mb_50());
      $_mb_58(text, [g, $_mb_27(x, $_mb_24(23)), $_mb_24(122), $_mb_33(row, $_mb_24(0)), $_mb_24(27), $_mb_32($_mb_17, "ink"), $_mb_19("start"), $_mb_24(650)]);
      $_mb_58(text, [g, $_mb_27(x, $_mb_24(23)), $_mb_24(173), $_mb_33(row, $_mb_24(1)), $_mb_24(21), $_mb_32($_mb_17, "muted")]);
      if ($_mb_30(i)) {
        $_mb_68(_env$6, g, $_mb_27(x, $_mb_24(23)), $_mb_24(211), $_mb_24(452), $_mb_23([$_mb_23([$_mb_58(say, [$_mb_19("初稿"), $_mb_19("Draft")]), $_mb_58(say, [$_mb_19("小李"), $_mb_19("Li")]), $_mb_58(say, [$_mb_19("周四"), $_mb_19("Thu")])])]));
      } else {
        $_mb_26($_mb_23([$_mb_58(say, [$_mb_19("摘要"), $_mb_19("Summary")]), $_mb_58(say, [$_mb_19("改写"), $_mb_19("Rewrite")]), $_mb_58(say, [$_mb_19("待办"), $_mb_19("Tasks")])]), "forEach", [$_mb_19((v_value, k) => {
          $_mb_58(rect, [g, $_mb_27($_mb_27(x, $_mb_24(25)), $_mb_22($_mb_25(k) * $_mb_25($_mb_24(155)))), $_mb_24(238), $_mb_24(135), $_mb_24(60), $_mb_19("#edf1f7"), $_mb_19("none"), $_mb_24(3)]);
          $_mb_58(text, [g, $_mb_27($_mb_27(x, $_mb_24(92)), $_mb_22($_mb_25(k) * $_mb_25($_mb_24(155)))), $_mb_24(277), v_value, $_mb_24(23), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
          return $_mb_50();
        })]);
      }
      $_mb_58(text, [g, $_mb_27(x, $_mb_24(250)), $_mb_24(404), $_mb_58(say, [$_mb_30(i) ? $_mb_19("输出结构成为生成条件。") : $_mb_19("任务中仍有许多未确定的选择。"), $_mb_30(i) ? $_mb_19("Output structure becomes a condition.") : $_mb_19("The task leaves many choices open.")]), $_mb_24(23), $_mb_30(i) ? $_mb_32($_mb_17, "output") : $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
      return $_mb_50();
    })]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("different-ai-tasks")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(head, [a, $_mb_24(20), $_mb_24(28), $_mb_24(1), $_mb_58(say, [$_mb_19("分类"), $_mb_19("Classification")])]);
    $_mb_58(rect, [a, $_mb_24(35), $_mb_24(72), $_mb_24(285), $_mb_24(180), $_mb_19("#f1e9da"), $_mb_19("none"), $_mb_24(5)]);
    $_mb_58(path, [a, $_mb_19("M104 136 L106 93 L144 117 Q175 103 204 120 L238 91 L234 142 Q259 217 170 231 Q78 217 104 136"), $_mb_19("#a0805a"), $_mb_24(2), $_mb_19("#d5b78d")]);
    $_mb_58(circle, [a, $_mb_24(144), $_mb_24(164), $_mb_24(6), $_mb_32($_mb_17, "ink")]);
    $_mb_58(circle, [a, $_mb_24(203), $_mb_24(164), $_mb_24(6), $_mb_32($_mb_17, "ink")]);
    $_mb_58(path, [a, $_mb_19("M165 188 L180 188 L173 197 Z"), $_mb_32($_mb_17, "ink"), $_mb_24(1), $_mb_32($_mb_17, "ink")]);
    $_mb_58(text, [a, $_mb_24(40), $_mb_24(304), $_mb_58(say, [$_mb_19("图像 → 类别：猫"), $_mb_19("Image → category: cat")]), $_mb_24(25), $_mb_32($_mb_17, "ink")]);
    $_mb_58(text, [a, $_mb_24(40), $_mb_24(370), $_mb_58(say, [$_mb_19("输出一个类别。"), $_mb_19("Output a category.")]), $_mb_24(22), $_mb_32($_mb_17, "muted")]);
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_58(head, [b, $_mb_24(390), $_mb_24(28), $_mb_24(2), $_mb_58(say, [$_mb_19("数值预测"), $_mb_19("Value prediction")])]);
    $_mb_58(path, [b, $_mb_19("M420 72 V252 H690"), $_mb_32($_mb_17, "line"), $_mb_24(2)]);
    $_mb_58(path, [b, $_mb_19("M430 221 L480 196 L530 207 L580 155 L630 132"), $_mb_32($_mb_17, "compute"), $_mb_24(4)]);
    $_mb_58(path, [b, $_mb_19("M630 132 L680 106"), $_mb_32($_mb_17, "model"), $_mb_24(4), $_mb_19("none"), $_mb_18(new $_mb_0([{ _0: "stroke-dasharray", _1: $_mb_19("7 5") }], 1))]);
    $_mb_58(circle, [b, $_mb_24(680), $_mb_24(106), $_mb_24(7), $_mb_32($_mb_17, "model")]);
    $_mb_58(text, [b, $_mb_24(420), $_mb_24(63), $_mb_58(say, [$_mb_19("需求量"), $_mb_19("Demand")]), $_mb_24(17), $_mb_32($_mb_17, "muted")]);
    $_mb_58(text, [b, $_mb_24(660), $_mb_24(280), $_mb_58(say, [$_mb_19("时间"), $_mb_19("Time")]), $_mb_24(17), $_mb_32($_mb_17, "muted")]);
    $_mb_58(text, [b, $_mb_24(410), $_mb_24(319), $_mb_58(say, [$_mb_19("历史需求 → 下周估计"), $_mb_19("History → demand estimate")]), $_mb_24(24), $_mb_32($_mb_17, "ink")]);
    $_mb_58(text, [b, $_mb_24(410), $_mb_24(370), $_mb_58(say, [$_mb_19("输出数值或分布。"), $_mb_19("Output a value or distribution.")]), $_mb_24(22), $_mb_32($_mb_17, "muted")]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_58(head, [d, $_mb_24(760), $_mb_24(28), $_mb_24(3), $_mb_58(say, [$_mb_19("规划与行动"), $_mb_19("Planning and action")])]);
    let _tmp = $_mb_24(0);
    while (true) {
      const i = _tmp;
      if ($_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_24(5))))) {
        let _tmp$2 = $_mb_24(0);
        while (true) {
          const j = _tmp$2;
          if ($_mb_30($_mb_31($_mb_25(j) < $_mb_25($_mb_24(4))))) {
            $_mb_58(rect, [d, $_mb_27($_mb_24(785), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(55)))), $_mb_27($_mb_24(78), $_mb_22($_mb_25(j) * $_mb_25($_mb_24(43)))), $_mb_24(51), $_mb_24(39), $_mb_30($_mb_57($_mb_31($_mb_53(i, $_mb_24(2))), () => $_mb_31($_mb_25(j) < $_mb_25($_mb_24(3))))) ? $_mb_19("#62768b") : $_mb_19("#edf1f6"), $_mb_19("#d5dfeb"), $_mb_24(2)]);
            _tmp$2 = $_mb_22($_mb_25(j) + 1);
            continue;
          } else {
            break;
          }
        }
        _tmp = $_mb_22($_mb_25(i) + 1);
        continue;
      } else {
        break;
      }
    }
    $_mb_58(path, [d, $_mb_19("M812 98 V229 H1032 V98"), $_mb_32($_mb_17, "output"), $_mb_24(5)]);
    $_mb_58(circle, [d, $_mb_24(812), $_mb_24(98), $_mb_24(9), $_mb_32($_mb_17, "data")]);
    $_mb_58(circle, [d, $_mb_24(1032), $_mb_24(98), $_mb_24(9), $_mb_32($_mb_17, "output")]);
    $_mb_58(text, [d, $_mb_24(812), $_mb_24(65), $_mb_58(say, [$_mb_19("起点"), $_mb_19("Start")]), $_mb_24(17), $_mb_32($_mb_17, "data"), $_mb_19("middle")]);
    $_mb_58(text, [d, $_mb_24(1032), $_mb_24(65), $_mb_58(say, [$_mb_19("终点"), $_mb_19("Goal")]), $_mb_24(17), $_mb_32($_mb_17, "output"), $_mb_19("middle")]);
    $_mb_58(text, [d, $_mb_24(778), $_mb_24(304), $_mb_58(say, [$_mb_19("位置与障碍 → 路线"), $_mb_19("Position + obstacles → route")]), $_mb_24(23), $_mb_32($_mb_17, "ink")]);
    $_mb_58(text, [d, $_mb_24(778), $_mb_24(370), $_mb_58(say, [$_mb_19("输出动作顺序。"), $_mb_19("Output an action sequence.")]), $_mb_24(22), $_mb_32($_mb_17, "muted")]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("cluster-engine-path")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(text, [a, $_mb_24(20), $_mb_24(30), $_mb_58(say, [$_mb_19("Kubernetes：安排运行位置"), $_mb_19("Kubernetes: service placement")]), $_mb_24(23), $_mb_32($_mb_17, "compute"), $_mb_19("start"), $_mb_24(650)]);
    $_mb_65(_env$4, a, $_mb_24(20), $_mb_24(70), $_mb_24(175), $_mb_24(170), $_mb_58(say, [$_mb_19("服务资源要求"), $_mb_19("SERVICE REQUEST")]), $_mb_23([$_mb_58(say, [$_mb_19("1 块 GPU"), $_mb_19("One GPU")]), $_mb_58(say, [$_mb_19("需要设备与显存"), $_mb_19("Device + memory")])]), $_mb_50());
    $_mb_26($_mb_23([$_mb_24(0), $_mb_24(1)]), "forEach", [$_mb_19((i) => {
      $_mb_58(rect, [a, $_mb_24(245), $_mb_27($_mb_24(78), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(153)))), $_mb_24(185), $_mb_24(125), $_mb_19("#e8eef6"), $_mb_19("#9eb0c4"), $_mb_24(5)]);
      $_mb_58(text, [a, $_mb_24(337), $_mb_27($_mb_24(115), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(153)))), $_mb_58(say, [$_mb_19(`节点 ${$_mb_52($_mb_27(i, $_mb_24(1)))}`), $_mb_19(`NODE ${$_mb_52($_mb_27(i, $_mb_24(1)))}`)]), $_mb_24(21), $_mb_32($_mb_17, "compute"), $_mb_19("middle"), $_mb_24(650)]);
      $_mb_58(text, [a, $_mb_24(337), $_mb_27($_mb_24(162), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(153)))), $_mb_58(say, [$_mb_30(i) ? $_mb_19("已有工作") : $_mb_19("可用设备"), $_mb_30(i) ? $_mb_19("Occupied") : $_mb_19("Available")]), $_mb_24(19), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
      return $_mb_50();
    })]);
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_58(arrow, [b, $_mb_24(200), $_mb_24(150), $_mb_24(237), $_mb_24(140)]);
    $_mb_58(rect, [b, $_mb_24(258), $_mb_24(130), $_mb_24(159), $_mb_24(56), $_mb_19("#d7eade"), $_mb_19("#8dbda4"), $_mb_24(4)]);
    $_mb_58(text, [b, $_mb_24(337), $_mb_24(165), $_mb_58(say, [$_mb_19("模型服务实例"), $_mb_19("SERVICE INSTANCE")]), $_mb_24(18), $_mb_32($_mb_17, "output"), $_mb_19("middle"), $_mb_24(650)]);
    $_mb_58(text, [b, $_mb_24(215), $_mb_24(406), $_mb_58(say, [$_mb_19("放置一份服务，不是每个 Token 都重新放置。"), $_mb_19("Place a service, not each individual token.")]), $_mb_24(19), $_mb_32($_mb_17, "ink"), $_mb_19("middle")]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_58(path, [d, $_mb_19("M462 38 V401"), $_mb_32($_mb_17, "line"), $_mb_24(1)]);
    $_mb_58(text, [d, $_mb_24(498), $_mb_24(30), $_mb_58(say, [$_mb_19("节点内：推理引擎"), $_mb_19("ON THE NODE: INFERENCE ENGINE")]), $_mb_24(23), $_mb_32($_mb_17, "model"), $_mb_19("start"), $_mb_24(650)]);
    $_mb_64(_env$3, d, $_mb_24(498), $_mb_24(63), $_mb_24(570), $_mb_24(110), $_mb_19("WEIGHTS + GPU"), $_mb_31(true));
    $_mb_58(text, [d, $_mb_24(520), $_mb_24(135), $_mb_58(say, [$_mb_19("加载参数，执行模型计算。"), $_mb_19("Load weights; execute model computation.")]), $_mb_24(25), $_mb_19("#c8d8ec")]);
    const out = $_mb_58(stage, [root, $_mb_24(4)]);
    const initial = $_mb_58(text, [out, $_mb_24(500), $_mb_24(215), $_mb_58(say, [$_mb_19("先处理输入 Prefill：A B C → D"), $_mb_19("Prefill input: A B C → D")]), $_mb_24(23), $_mb_32($_mb_17, "compute")]);
    const next = $_mb_58(text, [out, $_mb_24(500), $_mb_24(308), $_mb_58(say, [$_mb_19("再生成：读 A/B/C 缓存 + D → E"), $_mb_19("Decode: read A/B/C cache + D → E")]), $_mb_24(22), $_mb_32($_mb_17, "output")]);
    const cache = $_mb_23([]);
    let _tmp = $_mb_24(0);
    while (true) {
      const r = _tmp;
      if ($_mb_30($_mb_31($_mb_25(r) < $_mb_25($_mb_24(2))))) {
        $_mb_58(text, [out, $_mb_24(500), $_mb_27($_mb_24(255), $_mb_22($_mb_25(r) * $_mb_25($_mb_24(92)))), $_mb_58(say, [$_mb_19("记录"), $_mb_19("Cache")]), $_mb_24(17), $_mb_32($_mb_17, "muted")]);
        let _tmp$2 = $_mb_24(0);
        while (true) {
          const i = _tmp$2;
          if ($_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_24(4))))) {
            const box = $_mb_58(rect, [out, $_mb_27($_mb_24(560), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(99)))), $_mb_27($_mb_24(230), $_mb_22($_mb_25(r) * $_mb_25($_mb_24(92)))), $_mb_24(85), $_mb_24(38), $_mb_30($_mb_31($_mb_53(i, $_mb_24(3)))) ? $_mb_19("#b5dcc7") : $_mb_19("#d9d1ed"), $_mb_19("none"), $_mb_24(3)]);
            const t = $_mb_58(text, [out, $_mb_27($_mb_24(602), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(99)))), $_mb_27($_mb_24(256), $_mb_22($_mb_25(r) * $_mb_25($_mb_24(92)))), $_mb_33($_mb_19("ABCD"), i), $_mb_24(20), $_mb_32($_mb_17, "ink"), $_mb_19("middle")]);
            $_mb_26(cache, "push", [$_mb_18(new $_mb_0([{ _0: "box", _1: box }, { _0: "t", _1: t }, { _0: "r", _1: r }, { _0: "i", _1: i }], 4))]);
            _tmp$2 = $_mb_22($_mb_25(i) + 1);
            continue;
          } else {
            break;
          }
        }
        _tmp = $_mb_22($_mb_25(r) + 1);
        continue;
      } else {
        break;
      }
    }
    $_mb_58(text, [out, $_mb_24(795), $_mb_24(397), $_mb_58(say, [$_mb_19("读旧记录，算新位置；省重复计算，不丢前文。"), $_mb_19("Read old states, compute the new position; keep the context.")]), $_mb_24(20), $_mb_32($_mb_17, "output"), $_mb_19("middle")]);
    $_mb_55(root, "studio", $_mb_18(new $_mb_0([{ _0: "progress", _1: $_mb_19((step, p) => {
      if ($_mb_30($_mb_31(!$_mb_53(step, $_mb_24(4))))) {
        return $_mb_50();
      }
      $_mb_26(initial, "setAttribute", [$_mb_19("opacity"), $_mb_30($_mb_31($_mb_25(p) < $_mb_25($_mb_22(0.12)))) ? $_mb_22(0.15) : $_mb_24(1)]);
      $_mb_26(next, "setAttribute", [$_mb_19("opacity"), $_mb_30($_mb_31($_mb_25(p) < $_mb_25($_mb_22(0.5)))) ? $_mb_22(0.15) : $_mb_24(1)]);
      $_mb_26(cache, "forEach", [$_mb_19((arg_0) => {
        const box = $_mb_32(arg_0, "box");
        const t = $_mb_32(arg_0, "t");
        const r = $_mb_32(arg_0, "r");
        const i = $_mb_32(arg_0, "i");
        const active = $_mb_30($_mb_31($_mb_53(r, $_mb_24(0)))) ? $_mb_57($_mb_31($_mb_25(i) < $_mb_25($_mb_24(3))), () => $_mb_31($_mb_25(p) > $_mb_25($_mb_22(0.12)))) : $_mb_56($_mb_57($_mb_31($_mb_25(i) < $_mb_25($_mb_24(3))), () => $_mb_31($_mb_25(p) > $_mb_25($_mb_22(0.5)))), () => $_mb_57($_mb_31($_mb_53(i, $_mb_24(3))), () => $_mb_31($_mb_25(p) > $_mb_25($_mb_22(0.8)))));
        $_mb_26(box, "setAttribute", [$_mb_19("opacity"), $_mb_30(active) ? $_mb_24(1) : $_mb_22(0.05)]);
        $_mb_26(t, "setAttribute", [$_mb_19("opacity"), $_mb_30(active) ? $_mb_24(1) : $_mb_22(0.05)]);
        return $_mb_50();
      })]);
      return $_mb_50();
    }) }], 1)));
    $_mb_26($_mb_32(root, "studio"), "progress", [$_mb_24(4), $_mb_24(1)]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("agent-loop")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_65(_env$4, a, $_mb_24(20), $_mb_24(64), $_mb_24(245), $_mb_24(258), $_mb_58(say, [$_mb_19("周六半日安排"), $_mb_19("SATURDAY PLAN")]), $_mb_23([$_mb_58(say, [$_mb_19("地点：杭州"), $_mb_19("City: Hangzhou")]), $_mb_58(say, [$_mb_19("先查天气"), $_mb_19("Check the weather")]), $_mb_58(say, [$_mb_19("再决定去哪里"), $_mb_19("Choose where to go")])]), $_mb_50());
    const harness = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_58(rect, [harness, $_mb_24(310), $_mb_24(17), $_mb_24(760), $_mb_24(363), $_mb_19("#f3f0f9"), $_mb_19("#c5b8df"), $_mb_24(5)]);
    $_mb_58(text, [harness, $_mb_24(330), $_mb_24(49), $_mb_19("HARNESS"), $_mb_24(16), $_mb_32($_mb_17, "model"), $_mb_19("start"), $_mb_24(700)]);
    $_mb_58(text, [harness, $_mb_24(1045), $_mb_24(49), $_mb_58(say, [$_mb_19("准备上下文 · 执行工具 · 保留结果"), $_mb_19("Context · tools · results")]), $_mb_24(17), $_mb_32($_mb_17, "muted"), $_mb_19("end")]);
    $_mb_64(_env$3, harness, $_mb_24(340), $_mb_24(75), $_mb_24(320), $_mb_24(110), $_mb_58(say, [$_mb_19("天气返回 → 放入输入"), $_mb_19("Weather result → input")]), $_mb_31(true));
    const weather = $_mb_58(text, [harness, $_mb_24(360), $_mb_24(148), $_mb_58(say, [$_mb_19("工具返回：下雨"), $_mb_19("Tool result: rain")]), $_mb_24(25), $_mb_19("#f3d28e")]);
    $_mb_58(arrow, [harness, $_mb_24(275), $_mb_24(185), $_mb_24(323), $_mb_24(132)]);
    const b = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_62(_env, b, $_mb_24(768), $_mb_24(100), $_mb_24(175), $_mb_24(113), $_mb_50());
    const decision = $_mb_58(text, [b, $_mb_24(860), $_mb_24(264), $_mb_58(say, [$_mb_19("选择室内活动"), $_mb_19("Choose an indoor activity")]), $_mb_24(23), $_mb_32($_mb_17, "model"), $_mb_19("middle"), $_mb_24(650)]);
    $_mb_58(arrow, [b, $_mb_24(678), $_mb_24(132), $_mb_24(746), $_mb_24(160)]);
    const d = $_mb_58(stage, [root, $_mb_24(4)]);
    $_mb_64(_env$3, d, $_mb_24(340), $_mb_24(225), $_mb_24(320), $_mb_24(124), $_mb_19("NEXT TOOL"), $_mb_31(true));
    const call = $_mb_58(text, [d, $_mb_24(359), $_mb_24(292), $_mb_58(say, [$_mb_19("查询场馆开放时间"), $_mb_19("museum_hours()")]), $_mb_24(24), $_mb_19("#b9e1d3")]);
    const result = $_mb_58(text, [d, $_mb_24(359), $_mb_24(326), $_mb_19("→ 09:00–17:00"), $_mb_24(21), $_mb_19("#afc5d9")]);
    $_mb_58(path, [d, $_mb_19("M857 284 V336 H678"), $_mb_32($_mb_17, "output"), $_mb_24(2)]);
    $_mb_58(arrow, [d, $_mb_24(735), $_mb_24(336), $_mb_24(678), $_mb_24(336)]);
    const foot = $_mb_58(text, [d, $_mb_24(695), $_mb_24(410), $_mb_58(say, [$_mb_19("结果重新进入上下文，再继续安排。"), $_mb_19("Return the result to context; continue planning.")]), $_mb_24(23), $_mb_32($_mb_17, "output"), $_mb_19("middle")]);
    $_mb_55(root, "studio", $_mb_18(new $_mb_0([{ _0: "kind", _1: $_mb_19("weather") }, { _0: "set", _1: $_mb_19((rain) => {
      const choice = $_mb_58($_mb_34, [rain]);
      $_mb_55(weather, "textContent", $_mb_58(say, [$_mb_19(`工具返回：${$_mb_52($_mb_30(rain) ? $_mb_19("下雨") : $_mb_19("晴天"))}`), $_mb_19(`Tool result: ${$_mb_52($_mb_30(rain) ? $_mb_19("rain") : $_mb_19("clear"))}`)]));
      $_mb_55(decision, "textContent", $_mb_58(say, [$_mb_30(rain) ? $_mb_19("选择室内活动") : $_mb_19("选择公园散步"), $_mb_30(rain) ? $_mb_19("Choose an indoor activity") : $_mb_19("Choose a park walk")]));
      $_mb_55(call, "textContent", $_mb_58(say, [$_mb_30(rain) ? $_mb_19("查询场馆开放时间") : $_mb_19("查询公园步行路线"), $_mb_27($_mb_32(choice, "tool"), $_mb_19("()"))]));
      $_mb_55(result, "textContent", $_mb_27($_mb_19("→ "), $_mb_32(choice, "result")));
      $_mb_26(foot, "setAttribute", [$_mb_19("data-choice"), $_mb_32(choice, "place")]);
      return $_mb_50();
    }) }, { _0: "reset", _1: $_mb_19(() => {
      $_mb_26($_mb_48(root, "studio"), "set", [$_mb_31(true)]);
      return $_mb_50();
    }) }], 3)));
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("workflow-vs-agent")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(head, [a, $_mb_24(25), $_mb_24(30), $_mb_24(1), $_mb_58(say, [$_mb_19("会议处理：程序排好顺序"), $_mb_19("Meeting: a fixed sequence")])]);
    $_mb_26($_mb_23([$_mb_58(say, [$_mb_19("音频"), $_mb_19("Audio")]), $_mb_58(say, [$_mb_19("转录"), $_mb_19("Transcript")]), $_mb_58(say, [$_mb_19("摘要"), $_mb_19("Summary")])]), "forEach", [$_mb_19((label, i) => {
      $_mb_64(_env$3, a, $_mb_27($_mb_24(30), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(172)))), $_mb_24(112), $_mb_24(147), $_mb_24(130), label, $_mb_50());
      $_mb_58(text, [a, $_mb_27($_mb_24(103), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(172)))), $_mb_24(193), $_mb_33($_mb_23([$_mb_19("wave →"), $_mb_19("Aa →"), $_mb_19("• • •")]), i), $_mb_24(28), $_mb_32($_mb_17, "compute"), $_mb_19("middle")]);
      if ($_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_24(2))))) {
        $_mb_58(arrow, [a, $_mb_27($_mb_24(181), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(172)))), $_mb_24(177), $_mb_27($_mb_24(195), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(172)))), $_mb_24(177)]);
      }
      return $_mb_50();
    })]);
    $_mb_58(text, [a, $_mb_24(266), $_mb_24(320), $_mb_58(say, [$_mb_19("程序预先排好路径，也可以写分支。"), $_mb_19("Code predefines paths, including branches.")]), $_mb_24(22), $_mb_32($_mb_17, "ink"), $_mb_19("middle")]);
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_58(path, [b, $_mb_19("M550 15 V395"), $_mb_32($_mb_17, "line"), $_mb_24(1)]);
    $_mb_58(head, [b, $_mb_24(585), $_mb_24(30), $_mb_24(2), $_mb_58(say, [$_mb_19("研究任务：读结果再选路"), $_mb_19("Research: choose after reading")])]);
    $_mb_58(rect, [b, $_mb_24(740), $_mb_24(80), $_mb_24(200), $_mb_24(60), $_mb_19("#eee7f8"), $_mb_19("#c5b5de"), $_mb_24(4)]);
    $_mb_58(text, [b, $_mb_24(840), $_mb_24(119), $_mb_58(say, [$_mb_19("还缺什么？"), $_mb_19("What is missing?")]), $_mb_24(24), $_mb_32($_mb_17, "model"), $_mb_19("middle")]);
    $_mb_26($_mb_23([$_mb_23([$_mb_24(625), $_mb_58(say, [$_mb_19("缺来源"), $_mb_19("Need a source")]), $_mb_58(say, [$_mb_19("搜索资料"), $_mb_19("Search")])]), $_mb_23([$_mb_24(860), $_mb_58(say, [$_mb_19("缺数值"), $_mb_19("Need a value")]), $_mb_58(say, [$_mb_19("运行计算"), $_mb_19("Compute")])])]), "forEach", [$_mb_19((arg_0, i) => {
      const x = $_mb_32(arg_0, "0");
      const label = $_mb_32(arg_0, "1");
      const tool = $_mb_32(arg_0, "2");
      $_mb_58(arrow, [b, $_mb_24(840), $_mb_24(150), $_mb_27(x, $_mb_24(90)), $_mb_24(226)]);
      $_mb_58(text, [b, $_mb_30(i) ? $_mb_24(1010) : $_mb_24(665), $_mb_24(188), label, $_mb_24(19), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
      $_mb_64(_env$3, b, x, $_mb_24(240), $_mb_24(180), $_mb_24(83), $_mb_19("TOOL"), $_mb_50());
      $_mb_58(text, [b, $_mb_27(x, $_mb_24(90)), $_mb_24(301), tool, $_mb_24(22), $_mb_32($_mb_17, "compute"), $_mb_19("middle")]);
      return $_mb_50();
    })]);
    $_mb_58(text, [b, $_mb_24(835), $_mb_24(377), $_mb_58(say, [$_mb_19("模型提出下一步，程序负责执行。"), $_mb_19("Model proposes; software executes.")]), $_mb_24(22), $_mb_32($_mb_17, "ink"), $_mb_19("middle")]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("three-improvement-loops")]), "includes", [scene])))) {
    const columns = $_mb_23([$_mb_18(new $_mb_0([{ _0: "title", _1: $_mb_58(say, [$_mb_19("改这次结果"), $_mb_19("Revise this result")]) }, { _0: "file", _1: $_mb_19("sort-prices.js") }, { _0: "old", _1: $_mb_19("prices.sort()") }, { _0: "next", _1: $_mb_19("sort((a,b)=>a-b)") }, { _0: "detail", _1: $_mb_58(say, [$_mb_19("同一个模型，代码候选变了。"), $_mb_19("Same model, different code.")]) }], 5)), $_mb_18(new $_mb_0([{ _0: "title", _1: $_mb_58(say, [$_mb_19("改助手的工作方式"), $_mb_19("Improve the assistant")]) }, { _0: "file", _1: $_mb_19("harness") }, { _0: "old", _1: $_mb_19("read_file()") }, { _0: "next", _1: $_mb_19("read_file() + run()") }, { _0: "detail", _1: $_mb_58(say, [$_mb_19("以后每次都能读到运行结果。"), $_mb_19("Later calls can see run results.")]) }], 5)), $_mb_18(new $_mb_0([{ _0: "title", _1: $_mb_58(say, [$_mb_19("改模型参数"), $_mb_19("Train the model")]) }, { _0: "file", _1: $_mb_19("weights") }, { _0: "old", _1: $_mb_19("w = 0.50") }, { _0: "next", _1: $_mb_19("w = 1.20") }, { _0: "detail", _1: $_mb_58(say, [$_mb_19("训练算法更新参数。"), $_mb_19("Training updates parameters.")]) }], 5))]);
    $_mb_26(columns, "forEach", [$_mb_19((col, i) => {
      const g = $_mb_58(stage, [root, $_mb_27(i, $_mb_24(1))]);
      const x = $_mb_27($_mb_24(18), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(368))));
      $_mb_58(head, [g, x, $_mb_24(30), $_mb_27(i, $_mb_24(1)), $_mb_32(col, "title")]);
      $_mb_64(_env$3, g, x, $_mb_24(72), $_mb_24(330), $_mb_24(261), $_mb_32(col, "file"), $_mb_31(true));
      $_mb_58(text, [g, $_mb_27(x, $_mb_24(18)), $_mb_24(150), $_mb_32(col, "old"), $_mb_30($_mb_31($_mb_53(i, $_mb_24(0)))) ? $_mb_24(23) : $_mb_24(25), $_mb_19("#d9bc85")]);
      $_mb_58(arrow, [g, $_mb_27(x, $_mb_24(165)), $_mb_24(174), $_mb_27(x, $_mb_24(165)), $_mb_24(225)]);
      $_mb_58(rect, [g, $_mb_27(x, $_mb_24(13)), $_mb_24(244), $_mb_24(303), $_mb_24(55), $_mb_19("#28524d"), $_mb_19("none"), $_mb_24(4)]);
      $_mb_58(text, [g, $_mb_27(x, $_mb_24(24)), $_mb_24(279), $_mb_32(col, "next"), $_mb_30($_mb_31($_mb_53(i, $_mb_24(0)))) ? $_mb_24(23) : $_mb_24(25), $_mb_19("#b7e2cd")]);
      $_mb_58(text, [g, $_mb_27(x, $_mb_24(165)), $_mb_24(385), $_mb_32(col, "detail"), $_mb_24(20), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
      return $_mb_50();
    })]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("rsi-feedback")]), "includes", [scene])))) {
    const rows = $_mb_23([$_mb_18(new $_mb_0([{ _0: "v", _1: $_mb_19("v1") }, { _0: "x", _1: $_mb_24(30) }, { _0: "top", _1: $_mb_58(say, [$_mb_19("研究助手提出改法"), $_mb_19("Assistant proposes a change")]) }, { _0: "body", _1: $_mb_58(say, [$_mb_19("给搜索工具增加批量查询"), $_mb_19("Add batch search to its tools")]) }], 4)), $_mb_18(new $_mb_0([{ _0: "v", _1: $_mb_19("v2") }, { _0: "x", _1: $_mb_24(395) }, { _0: "top", _1: $_mb_58(say, [$_mb_19("改进后的助手"), $_mb_19("The improved assistant")]) }, { _0: "body", _1: $_mb_58(say, [$_mb_19("并行收集资料，提出下一次改法"), $_mb_19("Collect sources for the next change")]) }], 4)), $_mb_18(new $_mb_0([{ _0: "v", _1: $_mb_19("v3") }, { _0: "x", _1: $_mb_24(760) }, { _0: "top", _1: $_mb_58(say, [$_mb_19("继续改进方法"), $_mb_19("Improve the method again")]) }, { _0: "body", _1: $_mb_58(say, [$_mb_19("新方法再次用于改进过程"), $_mb_19("Use the new method to improve again")]) }], 4))]);
    $_mb_26(rows, "forEach", [$_mb_19((row, i) => {
      const g = $_mb_58(stage, [root, $_mb_27(i, $_mb_24(1))]);
      $_mb_64(_env$3, g, $_mb_32(row, "x"), $_mb_24(70), $_mb_24(310), $_mb_24(220), $_mb_58(say, [$_mb_19(`助手版本 ${$_mb_52($_mb_32(row, "v"))}`), $_mb_19(`ASSISTANT VERSION ${$_mb_52($_mb_32(row, "v"))}`)]), $_mb_31(true));
      $_mb_58(text, [g, $_mb_27($_mb_32(row, "x"), $_mb_24(155)), $_mb_24(156), $_mb_32(row, "v"), $_mb_24(52), $_mb_19("#c8b9eb"), $_mb_19("middle"), $_mb_24(700)]);
      $_mb_58(text, [g, $_mb_27($_mb_32(row, "x"), $_mb_24(155)), $_mb_24(218), $_mb_32(row, "top"), $_mb_24(20), $_mb_19("#d9e4ef"), $_mb_19("middle")]);
      $_mb_58(text, [g, $_mb_27($_mb_32(row, "x"), $_mb_24(155)), $_mb_24(331), $_mb_32(row, "body"), $_mb_24(19), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
      if ($_mb_30(i)) {
        $_mb_58(arrow, [g, $_mb_22($_mb_25($_mb_32(row, "x")) - $_mb_25($_mb_24(45))), $_mb_24(180), $_mb_22($_mb_25($_mb_32(row, "x")) - $_mb_25($_mb_24(8))), $_mb_24(180)]);
      }
      return $_mb_50();
    })]);
    const d = $_mb_58(stage, [root, $_mb_24(4)]);
    $_mb_58(path, [d, $_mb_19("M1060 345 V390 H185 V345"), $_mb_32($_mb_17, "output"), $_mb_24(3)]);
    $_mb_58(text, [d, $_mb_24(625), $_mb_24(383), $_mb_58(say, [$_mb_19("反馈改变了“怎样做下一轮改进”。"), $_mb_19("Feedback changes how the next improvement is produced.")]), $_mb_24(23), $_mb_32($_mb_17, "output"), $_mb_19("middle")]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("coding-agent-workflow")]), "includes", [scene])))) {
    const xs = $_mb_23([$_mb_24(155), $_mb_24(550), $_mb_24(960)]);
    const names = $_mb_58(say, [$_mb_23([$_mb_19("项目与要求"), $_mb_19("模型调用"), $_mb_19("编辑器 / 终端")]), $_mb_23([$_mb_19("Project / request"), $_mb_19("Model call"), $_mb_19("Editor / terminal")])]);
    $_mb_26(xs, "forEach", [$_mb_19((x, i) => {
      $_mb_58(text, [root, x, $_mb_24(28), $_mb_33(names, i), $_mb_24(23), $_mb_33($_mb_23([$_mb_32($_mb_17, "data"), $_mb_32($_mb_17, "model"), $_mb_32($_mb_17, "compute")]), i), $_mb_19("middle"), $_mb_24(650)]);
      $_mb_58(path, [root, $_mb_19(`M${$_mb_52(x)} 48 V402`), $_mb_32($_mb_17, "line"), $_mb_24(1)]);
      return $_mb_50();
    })]);
    const messages = $_mb_23([$_mb_18(new $_mb_0([{ _0: "step", _1: $_mb_24(1) }, { _0: "y", _1: $_mb_24(87) }, { _0: "a", _1: $_mb_24(0) }, { _0: "b", _1: $_mb_24(1) }, { _0: "line", _1: $_mb_58(say, [$_mb_19("需求 + sort-prices.js"), $_mb_19("Request + sort-prices.js")]) }], 5)), $_mb_18(new $_mb_0([{ _0: "step", _1: $_mb_24(2) }, { _0: "y", _1: $_mb_24(146) }, { _0: "a", _1: $_mb_24(1) }, { _0: "b", _1: $_mb_24(2) }, { _0: "line", _1: $_mb_19("edit → prices.sort()") }], 5)), $_mb_18(new $_mb_0([{ _0: "step", _1: $_mb_24(3) }, { _0: "y", _1: $_mb_24(205) }, { _0: "a", _1: $_mb_24(2) }, { _0: "b", _1: $_mb_24(1) }, { _0: "line", _1: $_mb_19("run → [100,20,3]") }], 5)), $_mb_18(new $_mb_0([{ _0: "step", _1: $_mb_24(4) }, { _0: "y", _1: $_mb_24(264) }, { _0: "a", _1: $_mb_24(1) }, { _0: "b", _1: $_mb_24(2) }, { _0: "line", _1: $_mb_19("edit → sort((a,b)=>a-b)") }], 5)), $_mb_18(new $_mb_0([{ _0: "step", _1: $_mb_24(4) }, { _0: "y", _1: $_mb_24(323) }, { _0: "a", _1: $_mb_24(2) }, { _0: "b", _1: $_mb_24(1) }, { _0: "line", _1: $_mb_19("run → [3,20,100]") }], 5))]);
    $_mb_26(messages, "forEach", [$_mb_19((m) => {
      const g = $_mb_58(stage, [root, $_mb_32(m, "step")]);
      const left = $_mb_26($_mb_28("Math"), "min", [$_mb_33(xs, $_mb_32(m, "a")), $_mb_33(xs, $_mb_32(m, "b"))]);
      const right = $_mb_26($_mb_28("Math"), "max", [$_mb_33(xs, $_mb_32(m, "a")), $_mb_33(xs, $_mb_32(m, "b"))]);
      const start = $_mb_27($_mb_33(xs, $_mb_32(m, "a")), $_mb_30($_mb_31($_mb_25($_mb_32(m, "a")) < $_mb_25($_mb_32(m, "b")))) ? $_mb_24(10) : $_mb_22(-$_mb_25($_mb_24(10))));
      const end = $_mb_27($_mb_33(xs, $_mb_32(m, "b")), $_mb_30($_mb_31($_mb_25($_mb_32(m, "a")) < $_mb_25($_mb_32(m, "b")))) ? $_mb_22(-$_mb_25($_mb_24(10))) : $_mb_24(10));
      $_mb_58(text, [g, $_mb_22($_mb_25($_mb_27(left, right)) / $_mb_25($_mb_24(2))), $_mb_22($_mb_25($_mb_32(m, "y")) - $_mb_25($_mb_24(13))), $_mb_32(m, "line"), $_mb_24(21), $_mb_30($_mb_31($_mb_53($_mb_32(m, "a"), $_mb_24(2)))) ? $_mb_32($_mb_17, "output") : $_mb_32($_mb_17, "ink"), $_mb_19("middle")]);
      $_mb_58(arrow, [g, start, $_mb_32(m, "y"), end, $_mb_32(m, "y")]);
      $_mb_58(path, [g, $_mb_19(`M${$_mb_52(start)} ${$_mb_52($_mb_32(m, "y"))} H${$_mb_52(end)}`), $_mb_30($_mb_31($_mb_53($_mb_32(m, "a"), $_mb_24(2)))) ? $_mb_32($_mb_17, "output") : $_mb_32($_mb_17, "model"), $_mb_24(5), $_mb_19("none"), $_mb_18(new $_mb_0([{ _0: "class", _1: $_mb_19("lv-signal") }, { _0: "pathLength", _1: $_mb_24(100) }], 2))]);
      return $_mb_50();
    })]);
    const d = $_mb_58(stage, [root, $_mb_24(4)]);
    $_mb_58(rect, [d, $_mb_24(325), $_mb_24(358), $_mb_24(460), $_mb_24(43), $_mb_19("#e4f2eb"), $_mb_19("none"), $_mb_24(4)]);
    $_mb_58(text, [d, $_mb_24(555), $_mb_24(387), $_mb_58(say, [$_mb_19("返回结果，进入下一次模型调用。"), $_mb_19("Return results into the next model call.")]), $_mb_24(22), $_mb_32($_mb_17, "output"), $_mb_19("middle")]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("multi-agent-handoffs")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_65(_env$4, a, $_mb_24(15), $_mb_24(95), $_mb_24(225), $_mb_24(235), $_mb_58(say, [$_mb_19("对比三款产品"), $_mb_19("COMPARE 3 PRODUCTS")]), $_mb_23([$_mb_58(say, [$_mb_19("相同问题"), $_mb_19("Same questions")]), $_mb_58(say, [$_mb_19("容量、价格、续航"), $_mb_19("Capacity, price, battery")])]), $_mb_50());
    $_mb_58(text, [a, $_mb_24(125), $_mb_24(377), $_mb_58(say, [$_mb_19("协调者分配任务"), $_mb_19("Coordinator assigns work")]), $_mb_24(20), $_mb_32($_mb_17, "model"), $_mb_19("middle")]);
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    const entries = $_mb_23([$_mb_23([$_mb_19("A"), $_mb_19("128 GB"), $_mb_19("¥2,000"), $_mb_19("10 h")]), $_mb_23([$_mb_19("B"), $_mb_19("256 GB"), $_mb_19("¥2,500"), $_mb_19("8 h")]), $_mb_23([$_mb_19("C"), $_mb_19("256 GB"), $_mb_19("¥2,200"), $_mb_19("9 h")])]);
    $_mb_26(entries, "forEach", [$_mb_19((row, i) => {
      const y = $_mb_27($_mb_24(14), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(136))));
      $_mb_64(_env$3, b, $_mb_24(330), y, $_mb_24(380), $_mb_24(114), $_mb_58(say, [$_mb_19(`工作者 ${$_mb_52($_mb_33(row, $_mb_24(0)))} · 独立上下文`), $_mb_19(`WORKER ${$_mb_52($_mb_33(row, $_mb_24(0)))} · OWN CONTEXT`)]), $_mb_50());
      $_mb_58(text, [b, $_mb_24(347), $_mb_27(y, $_mb_24(66)), $_mb_58(say, [$_mb_19(`只看产品 ${$_mb_52($_mb_33(row, $_mb_24(0)))} 的资料`), $_mb_19(`Only product ${$_mb_52($_mb_33(row, $_mb_24(0)))} sources`)]), $_mb_24(19), $_mb_32($_mb_17, "muted")]);
      $_mb_58(text, [b, $_mb_24(347), $_mb_27(y, $_mb_24(99)), $_mb_26($_mb_26(row, "slice", [$_mb_24(1)]), "join", [$_mb_19(" · ")]), $_mb_24(23), $_mb_32($_mb_17, "compute")]);
      $_mb_58(arrow, [b, $_mb_24(253), $_mb_24(210), $_mb_24(313), $_mb_27(y, $_mb_24(59))]);
      return $_mb_50();
    })]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_64(_env$3, d, $_mb_24(800), $_mb_24(72), $_mb_24(282), $_mb_24(280), $_mb_58(say, [$_mb_19("比较表"), $_mb_19("COMPARISON")]), $_mb_50());
    $_mb_26(entries, "forEach", [$_mb_19((row, i) => {
      $_mb_58(text, [d, $_mb_24(820), $_mb_27($_mb_24(145), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(61)))), $_mb_33(row, $_mb_24(0)), $_mb_24(25), $_mb_32($_mb_17, "model"), $_mb_19("start"), $_mb_24(700)]);
      $_mb_58(text, [d, $_mb_24(855), $_mb_27($_mb_24(145), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(61)))), $_mb_27($_mb_27($_mb_33(row, $_mb_24(1)), $_mb_19(" · ")), $_mb_33(row, $_mb_24(3))), $_mb_24(19)]);
      $_mb_58(text, [d, $_mb_24(855), $_mb_27($_mb_24(169), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(61)))), $_mb_33(row, $_mb_24(2)), $_mb_24(18), $_mb_32($_mb_17, "muted")]);
      return $_mb_50();
    })]);
    $_mb_26($_mb_23([$_mb_24(0), $_mb_24(1), $_mb_24(2)]), "forEach", [$_mb_19((i) => $_mb_58(arrow, [d, $_mb_24(725), $_mb_27($_mb_24(73), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(136)))), $_mb_24(787), $_mb_24(210)]))]);
    $_mb_58(text, [d, $_mb_24(940), $_mb_24(393), $_mb_58(say, [$_mb_19("交换摘要，再整合。"), $_mb_19("Exchange summaries, then combine.")]), $_mb_24(20), $_mb_32($_mb_17, "output"), $_mb_19("middle")]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("aggregate-throughput-batching")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(text, [a, $_mb_24(20), $_mb_24(27), $_mb_58(say, [$_mb_19("相同输入：A 2、B 4、C 1、D 3 个输出 Token；同时到达；2 个槽位。"), $_mb_19("Same work: A 2, B 4, C 1, D 3 output tokens; all ready; two slots.")]), $_mb_24(23), $_mb_32($_mb_17, "ink"), $_mb_19("start"), $_mb_24(600)]);
    const chart = $_mb_58(stage, [root, $_mb_24(2)]);
    const cells = $_mb_23([]);
    const cursors = $_mb_23([]);
    const counters = $_mb_23([]);
    const schedules = $_mb_23([$_mb_60($_mb_19("fixed")), $_mb_60($_mb_19("continuous"))]);
    const colors = $_mb_18(new $_mb_0([{ _0: "A", _1: $_mb_19("#d2c4ec") }, { _0: "B", _1: $_mb_19("#badce7") }, { _0: "C", _1: $_mb_19("#f2d799") }, { _0: "D", _1: $_mb_19("#add8c4") }], 4));
    $_mb_26(schedules, "forEach", [$_mb_19((rounds, lane) => {
      const y = $_mb_27($_mb_24(75), $_mb_22($_mb_25(lane) * $_mb_25($_mb_24(160))));
      $_mb_58(text, [chart, $_mb_24(20), $_mb_27(y, $_mb_24(30)), $_mb_58(say, [$_mb_30(lane) ? $_mb_19("连续批处理") : $_mb_19("固定批次"), $_mb_30(lane) ? $_mb_19("Continuous") : $_mb_19("Fixed batches")]), $_mb_24(24), $_mb_32($_mb_17, "ink"), $_mb_19("start"), $_mb_24(650)]);
      $_mb_58(text, [chart, $_mb_24(20), $_mb_27(y, $_mb_24(63)), $_mb_58(say, [$_mb_30(lane) ? $_mb_19("空位立即补入") : $_mb_19("等整批结束"), $_mb_30(lane) ? $_mb_19("Refill free slots") : $_mb_19("Wait for the whole batch")]), $_mb_24(18), $_mb_32($_mb_17, "muted")]);
      let _tmp = $_mb_24(0);
      while (true) {
        const i = _tmp;
        if ($_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_24(7))))) {
          $_mb_58(text, [chart, $_mb_27($_mb_24(245), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(88)))), $_mb_22($_mb_25(y) - $_mb_25($_mb_24(9))), $_mb_58($_mb_28("String"), [$_mb_27(i, $_mb_24(1))]), $_mb_24(17), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
          let _tmp$2 = $_mb_24(0);
          while (true) {
            const slot = _tmp$2;
            if ($_mb_30($_mb_31($_mb_25(slot) < $_mb_25($_mb_24(2))))) {
              const cell = $_mb_33($_mb_33(rounds, i), slot);
              const x = $_mb_27($_mb_24(209), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(88))));
              const cy = $_mb_27(y, $_mb_22($_mb_25(slot) * $_mb_25($_mb_24(48))));
              const g = $_mb_58(svg, [$_mb_19("g")]);
              $_mb_26(chart, "append", [g]);
              $_mb_58(rect, [g, x, cy, $_mb_24(77), $_mb_24(39), $_mb_30(cell) ? $_mb_33(colors, $_mb_32(cell, "id")) : $_mb_19("#eef1f5"), $_mb_30(cell) ? $_mb_19("none") : $_mb_19("#d7dfe8"), $_mb_24(3)]);
              $_mb_58(text, [g, $_mb_27(x, $_mb_24(38)), $_mb_27(cy, $_mb_24(26)), $_mb_30(cell) ? $_mb_19(`${$_mb_52($_mb_32(cell, "id"))}${$_mb_52($_mb_32(cell, "token"))}`) : $_mb_19("—"), $_mb_24(23), $_mb_30(cell) ? $_mb_32($_mb_17, "ink") : $_mb_19("#b6c2d0"), $_mb_19("middle"), $_mb_24(600)]);
              $_mb_26(cells, "push", [$_mb_18(new $_mb_0([{ _0: "g", _1: g }, { _0: "tick", _1: $_mb_27(i, $_mb_24(1)) }], 2))]);
              _tmp$2 = $_mb_22($_mb_25(slot) + 1);
              continue;
            } else {
              break;
            }
          }
          _tmp = $_mb_22($_mb_25(i) + 1);
          continue;
        } else {
          break;
        }
      }
      $_mb_26(cursors, "push", [$_mb_58(rect, [chart, $_mb_24(204), $_mb_22($_mb_25(y) - $_mb_25($_mb_24(4))), $_mb_24(87), $_mb_24(91), $_mb_19("none"), $_mb_32($_mb_17, "model"), $_mb_24(3), $_mb_18(new $_mb_0([{ _0: "stroke-width", _1: $_mb_24(3) }, { _0: "opacity", _1: $_mb_24(0) }], 2))])]);
      $_mb_26(counters, "push", [$_mb_58(text, [chart, $_mb_24(898), $_mb_27(y, $_mb_24(38)), $_mb_19("0 / 10"), $_mb_24(32), $_mb_32($_mb_17, "output"), $_mb_19("start"), $_mb_24(650)])]);
      $_mb_58(text, [chart, $_mb_24(898), $_mb_27(y, $_mb_24(72)), $_mb_58(say, [$_mb_19("累计 Token"), $_mb_19("tokens so far")]), $_mb_24(18), $_mb_32($_mb_17, "muted")]);
      return $_mb_50();
    })]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_58(text, [d, $_mb_24(20), $_mb_24(414), $_mb_58(say, [$_mb_19("同样 10 个 Token：固定批次 7 轮；连续批处理 6 轮。"), $_mb_19("Same ten tokens: fixed batches take seven rounds; continuous takes six.")]), $_mb_24(24), $_mb_32($_mb_17, "output"), $_mb_19("start"), $_mb_24(600)]);
    const tick = new $_mb_13($_mb_24(0));
    const paint = $_mb_19(() => {
      $_mb_26(cells, "forEach", [$_mb_19((arg_0) => {
        const g = $_mb_32(arg_0, "g");
        const t = $_mb_32(arg_0, "tick");
        return $_mb_26(g, "setAttribute", [$_mb_19("opacity"), $_mb_30($_mb_31($_mb_25(t) <= $_mb_25(tick.val))) ? $_mb_24(1) : $_mb_22(0.13)]);
      })]);
      $_mb_26(schedules, "forEach", [$_mb_19((rounds, i) => {
        $_mb_26($_mb_33(cursors, i), "setAttribute", [$_mb_19("x"), $_mb_27($_mb_24(204), $_mb_22($_mb_25($_mb_22($_mb_25($_mb_26($_mb_28("Math"), "max", [$_mb_24(1), $_mb_26($_mb_28("Math"), "min", [tick.val, $_mb_32(rounds, "length")])])) - $_mb_25($_mb_24(1)))) * $_mb_25($_mb_24(88))))]);
        $_mb_26($_mb_33(cursors, i), "setAttribute", [$_mb_19("opacity"), $_mb_30(tick.val) ? $_mb_24(1) : $_mb_24(0)]);
        const count = $_mb_32($_mb_26($_mb_26($_mb_26(rounds, "slice", [$_mb_24(0), tick.val]), "flat", []), "filter", [$_mb_28("Boolean")]), "length");
        $_mb_55($_mb_33(counters, i), "textContent", $_mb_19(`${$_mb_52(count)} / 10`));
        return $_mb_50();
      })]);
      $_mb_59($_mb_32(root, "studio"), "onRound", [tick.val]);
      return $_mb_50();
    });
    $_mb_55(root, "studio", $_mb_18(new $_mb_0([{ _0: "kind", _1: $_mb_19("batching") }, { _0: "next", _1: $_mb_19(() => {
      tick.val = $_mb_26($_mb_28("Math"), "min", [$_mb_24(7), $_mb_27(tick.val, $_mb_24(1))]);
      tick.val;
      $_mb_58(paint, []);
      return tick.val;
    }) }, { _0: "stage", _1: $_mb_19((current) => {
      if ($_mb_30($_mb_31($_mb_53(current, $_mb_24(3))))) {
        tick.val = $_mb_24(7);
        tick.val;
      }
      $_mb_58(paint, []);
      return $_mb_50();
    }) }, { _0: "progress", _1: $_mb_19((step, p) => {
      if ($_mb_30($_mb_31($_mb_53(step, $_mb_24(2))))) {
        tick.val = $_mb_26($_mb_28("Math"), "floor", [$_mb_22($_mb_25($_mb_24(7)) * $_mb_25(p))]);
        tick.val;
        $_mb_58(paint, []);
      }
      return $_mb_50();
    }) }, { _0: "reset", _1: $_mb_19(() => {
      tick.val = $_mb_24(0);
      tick.val;
      $_mb_58(paint, []);
      return $_mb_50();
    }) }], 5)));
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("scientific-search-loop")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(text, [a, $_mb_24(20), $_mb_24(28), $_mb_58(say, [$_mb_19("候选材料：成分比例 × 预测性质"), $_mb_19("Candidate materials: composition × predicted property")]), $_mb_24(24), $_mb_32($_mb_17, "ink"), $_mb_19("start"), $_mb_24(650)]);
    $_mb_58(path, [a, $_mb_19("M70 65 V330 H475"), $_mb_32($_mb_17, "line"), $_mb_24(2)]);
    $_mb_58(text, [a, $_mb_24(260), $_mb_24(376), $_mb_58(say, [$_mb_19("成分比例"), $_mb_19("Composition fraction")]), $_mb_24(22), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
    $_mb_58(text, [a, $_mb_24(64), $_mb_24(357), $_mb_19("0"), $_mb_24(17), $_mb_32($_mb_17, "muted")]);
    $_mb_58(text, [a, $_mb_24(463), $_mb_24(357), $_mb_19("1"), $_mb_24(17), $_mb_32($_mb_17, "muted")]);
    const points = $_mb_23([$_mb_23([$_mb_22(0.08), $_mb_22(0.25)]), $_mb_23([$_mb_22(0.15), $_mb_22(0.37)]), $_mb_23([$_mb_22(0.25), $_mb_22(0.32)]), $_mb_23([$_mb_22(0.35), $_mb_22(0.62)]), $_mb_23([$_mb_22(0.47), $_mb_22(0.54)]), $_mb_23([$_mb_22(0.56), $_mb_22(0.79)]), $_mb_23([$_mb_22(0.65), $_mb_22(0.71)]), $_mb_23([$_mb_22(0.74), $_mb_22(0.61)]), $_mb_23([$_mb_22(0.85), $_mb_22(0.36)]), $_mb_23([$_mb_22(0.94), $_mb_22(0.23)])]);
    $_mb_26(points, "forEach", [$_mb_19((arg_0, i) => {
      const x = $_mb_32(arg_0, "0");
      const y = $_mb_32(arg_0, "1");
      $_mb_58(circle, [a, $_mb_27($_mb_24(80), $_mb_22($_mb_25(x) * $_mb_25($_mb_24(370)))), $_mb_22($_mb_25($_mb_24(320)) - $_mb_25($_mb_22($_mb_25(y) * $_mb_25($_mb_24(260))))), $_mb_24(7), $_mb_32($_mb_17, "compute")]);
      $_mb_58(text, [a, $_mb_27($_mb_24(80), $_mb_22($_mb_25(x) * $_mb_25($_mb_24(370)))), $_mb_22($_mb_25($_mb_24(301)) - $_mb_25($_mb_22($_mb_25(y) * $_mb_25($_mb_24(260))))), $_mb_26($_mb_28("String"), "fromCharCode", [$_mb_27($_mb_24(65), i)]), $_mb_24(16), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
      return $_mb_50();
    })]);
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_26($_mb_23([$_mb_24(5), $_mb_24(6)]), "forEach", [$_mb_19((i) => $_mb_58(circle, [b, $_mb_27($_mb_24(80), $_mb_22($_mb_25($_mb_33($_mb_33(points, i), $_mb_24(0))) * $_mb_25($_mb_24(370)))), $_mb_22($_mb_25($_mb_24(320)) - $_mb_25($_mb_22($_mb_25($_mb_33($_mb_33(points, i), $_mb_24(1))) * $_mb_25($_mb_24(260))))), $_mb_24(17), $_mb_19("none"), $_mb_32($_mb_17, "data")]))]);
    $_mb_58(text, [b, $_mb_24(265), $_mb_24(407), $_mb_58(say, [$_mb_19("先研究 F、G"), $_mb_19("Investigate F and G first")]), $_mb_24(22), $_mb_19("#aa7f2a"), $_mb_19("middle")]);
    $_mb_58(arrow, [b, $_mb_24(490), $_mb_24(190), $_mb_24(587), $_mb_24(190)]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_64(_env$3, d, $_mb_24(610), $_mb_24(80), $_mb_24(455), $_mb_24(226), $_mb_58(say, [$_mb_19("计算 / 实验记录"), $_mb_19("COMPUTATION / EXPERIMENT")]), $_mb_50());
    $_mb_26($_mb_23([$_mb_58(say, [$_mb_19("候选"), $_mb_19("Candidate")]), $_mb_58(say, [$_mb_19("预测"), $_mb_19("Predicted")]), $_mb_58(say, [$_mb_19("观察"), $_mb_19("Observed")])]), "forEach", [$_mb_19((label, i) => $_mb_58(text, [d, $_mb_33($_mb_23([$_mb_24(631), $_mb_24(785), $_mb_24(945)]), i), $_mb_24(155), label, $_mb_24(20), $_mb_33($_mb_23([$_mb_32($_mb_17, "muted"), $_mb_32($_mb_17, "compute"), $_mb_32($_mb_17, "output")]), i)]))]);
    $_mb_26($_mb_23([$_mb_23([$_mb_19("F"), $_mb_19("0.79"), $_mb_19("0.58")]), $_mb_23([$_mb_19("G"), $_mb_19("0.71"), $_mb_19("0.76")])]), "forEach", [$_mb_19((row, j) => $_mb_26(row, "forEach", [$_mb_19((cell, i) => $_mb_58(text, [d, $_mb_33($_mb_23([$_mb_24(631), $_mb_24(785), $_mb_24(945)]), i), $_mb_27($_mb_24(210), $_mb_22($_mb_25(j) * $_mb_25($_mb_24(52)))), cell, $_mb_24(24), $_mb_30($_mb_31($_mb_53(i, $_mb_24(2)))) ? $_mb_32($_mb_17, "output") : $_mb_32($_mb_17, "ink")]))]))]);
    $_mb_26($_mb_23([$_mb_24(0), $_mb_22(0.5), $_mb_24(1)]), "forEach", [$_mb_19((v_value) => $_mb_58(text, [a, $_mb_24(58), $_mb_22($_mb_25($_mb_24(326)) - $_mb_25($_mb_22($_mb_25(v_value) * $_mb_25($_mb_24(260))))), $_mb_58($_mb_28("String"), [v_value]), $_mb_24(16), $_mb_32($_mb_17, "muted"), $_mb_19("end")]))]);
    $_mb_58(text, [a, $_mb_24(92), $_mb_24(62), $_mb_58(say, [$_mb_19("预测"), $_mb_19("Predicted")]), $_mb_24(17), $_mb_32($_mb_17, "compute")]);
    const out = $_mb_58(stage, [root, $_mb_24(4)]);
    $_mb_26($_mb_23([$_mb_22(0.58), $_mb_22(0.76)]), "forEach", [$_mb_19((observed, j) => {
      const i = $_mb_27(j, $_mb_24(5));
      const x = $_mb_27($_mb_24(80), $_mb_22($_mb_25($_mb_33($_mb_33(points, i), $_mb_24(0))) * $_mb_25($_mb_24(370))));
      $_mb_58(path, [out, $_mb_19(`M${$_mb_52(x)} ${$_mb_52($_mb_22($_mb_25($_mb_24(320)) - $_mb_25($_mb_22($_mb_25($_mb_33($_mb_33(points, i), $_mb_24(1))) * $_mb_25($_mb_24(260))))))} V${$_mb_52($_mb_22($_mb_25($_mb_24(320)) - $_mb_25($_mb_22($_mb_25(observed) * $_mb_25($_mb_24(260))))))}`), $_mb_32($_mb_17, "output"), $_mb_24(2)]);
      $_mb_58(circle, [out, x, $_mb_22($_mb_25($_mb_24(320)) - $_mb_25($_mb_22($_mb_25(observed) * $_mb_25($_mb_24(260))))), $_mb_24(8), $_mb_32($_mb_17, "output")]);
      return $_mb_50();
    })]);
    $_mb_58(text, [out, $_mb_24(310), $_mb_24(62), $_mb_58(say, [$_mb_19("观察"), $_mb_19("Observed")]), $_mb_24(17), $_mb_32($_mb_17, "output")]);
    $_mb_58(path, [out, $_mb_19("M830 322 V360 H510"), $_mb_32($_mb_17, "output"), $_mb_24(3)]);
    $_mb_58(text, [out, $_mb_24(800), $_mb_24(405), $_mb_58(say, [$_mb_19("新观察，改变下一轮选点。"), $_mb_19("New observations guide the next selection.")]), $_mb_24(22), $_mb_32($_mb_17, "output"), $_mb_19("middle")]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("text-in-text-out")]), "includes", [scene])))) {
    const examples = $_mb_23([$_mb_18(new $_mb_0([{ _0: "title", _1: $_mb_58(say, [$_mb_19("翻译"), $_mb_19("Translate")]) }, { _0: "input", _1: $_mb_19("会议改到周三。") }, { _0: "output", _1: $_mb_19("The meeting is moved\nto Wednesday.") }], 3)), $_mb_18(new $_mb_0([{ _0: "title", _1: $_mb_58(say, [$_mb_19("总结"), $_mb_19("Summarize")]) }, { _0: "input", _1: $_mb_58(say, [$_mb_19("小李周四交稿，\n小王周五补图。"), $_mb_19("Li: draft Thursday.\nWang: figures Friday.")]) }, { _0: "output", _1: $_mb_58(say, [$_mb_19("初稿：小李 · 周四\n补图：小王 · 周五"), $_mb_19("Draft: Li · Thursday\nFigures: Wang · Friday")]) }], 3)), $_mb_18(new $_mb_0([{ _0: "title", _1: $_mb_58(say, [$_mb_19("编程"), $_mb_19("Code")]) }, { _0: "input", _1: $_mb_58(say, [$_mb_19("价格从小到大\n[20, 100, 3]"), $_mb_19("Sort prices\n[20, 100, 3]")]) }, { _0: "output", _1: $_mb_58(say, [$_mb_19("生成程序 → 运行\n[3, 20, 100]"), $_mb_19("Generate code → run\n[3, 20, 100]")]) }], 3))]);
    $_mb_26(examples, "forEach", [$_mb_19((example, i) => {
      const g = $_mb_58(stage, [root, $_mb_27(i, $_mb_24(1))]);
      const x = $_mb_27($_mb_24(20), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(365))));
      $_mb_58(head, [g, $_mb_27(x, $_mb_24(4)), $_mb_24(28), $_mb_27(i, $_mb_24(1)), $_mb_32(example, "title")]);
      $_mb_64(_env$3, g, x, $_mb_24(58), $_mb_24(340), $_mb_24(300), $_mb_19("INPUT → OUTPUT"), $_mb_50());
      $_mb_58(rect, [g, $_mb_27(x, $_mb_24(18)), $_mb_24(112), $_mb_24(304), $_mb_24(92), $_mb_19("#fff4d9"), $_mb_19("none"), $_mb_24(5)]);
      $_mb_58(text, [g, $_mb_27(x, $_mb_24(33)), $_mb_24(143), $_mb_32(example, "input"), $_mb_24(23)]);
      $_mb_58(arrow, [g, $_mb_27(x, $_mb_24(170)), $_mb_24(210), $_mb_27(x, $_mb_24(170)), $_mb_24(239)]);
      $_mb_58(rect, [g, $_mb_27(x, $_mb_24(18)), $_mb_24(248), $_mb_24(304), $_mb_24(88), $_mb_19("#e8f4ef"), $_mb_19("none"), $_mb_24(5)]);
      $_mb_58(text, [g, $_mb_27(x, $_mb_24(33)), $_mb_24(280), $_mb_32(example, "output"), $_mb_24(21), $_mb_32($_mb_17, "output")]);
      return $_mb_50();
    })]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("complete-request-map")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_65(_env$4, a, $_mb_24(15), $_mb_24(30), $_mb_24(215), $_mb_24(175), $_mb_58(say, [$_mb_19("任务"), $_mb_19("TASK")]), $_mb_23([$_mb_58(say, [$_mb_19("总结、编程、创作"), $_mb_19("Summarize, code, create")])]), $_mb_50());
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_64(_env$3, b, $_mb_24(325), $_mb_24(32), $_mb_24(330), $_mb_24(175), $_mb_19("CONTEXT / HARNESS"), $_mb_50());
    $_mb_58(text, [b, $_mb_24(345), $_mb_24(107), $_mb_58(say, [$_mb_19("资料 + 工具 + 循环"), $_mb_19("Material + tools + loop")]), $_mb_24(22)]);
    $_mb_58(path, [b, $_mb_19("M345 135 H604 M345 159 H575"), $_mb_32($_mb_17, "line"), $_mb_24(4)]);
    $_mb_58(arrow, [b, $_mb_24(245), $_mb_24(115), $_mb_24(309), $_mb_24(115)]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_62(_env, d, $_mb_24(820), $_mb_24(55), $_mb_24(195), $_mb_24(120), $_mb_50());
    $_mb_58(arrow, [d, $_mb_24(670), $_mb_24(115), $_mb_24(799), $_mb_24(115)]);
    const hw = $_mb_58(stage, [root, $_mb_24(4)]);
    $_mb_61(rect, hw, $_mb_24(815), $_mb_24(262), $_mb_24(210), $_mb_24(135));
    $_mb_58(path, [hw, $_mb_19("M929 207 V245"), $_mb_32($_mb_17, "compute"), $_mb_24(2), $_mb_19("none"), $_mb_18(new $_mb_0([{ _0: "stroke-dasharray", _1: $_mb_19("5 5") }], 1))]);
    $_mb_58(text, [hw, $_mb_24(775), $_mb_24(285), $_mb_58(say, [$_mb_19("引擎与硬件"), $_mb_19("Engine / hardware")]), $_mb_24(18), $_mb_32($_mb_17, "compute"), $_mb_19("end")]);
    $_mb_58(text, [hw, $_mb_24(775), $_mb_24(320), $_mb_58(say, [$_mb_19("执行上方的计算"), $_mb_19("Execute the model above")]), $_mb_24(18), $_mb_32($_mb_17, "muted"), $_mb_19("end")]);
    const out = $_mb_58(stage, [root, $_mb_24(5)]);
    $_mb_64(_env$3, out, $_mb_24(28), $_mb_24(265), $_mb_24(570), $_mb_24(130), $_mb_19("RESULT"), $_mb_50());
    $_mb_58(text, [out, $_mb_24(50), $_mb_24(340), $_mb_58(say, [$_mb_19("初稿｜小李｜周四；补图｜小王｜周五"), $_mb_19("Draft | Li | Thu; figures | Wang | Fri")]), $_mb_24(25), $_mb_32($_mb_17, "output")]);
    $_mb_58(arrow, [out, $_mb_24(799), $_mb_24(175), $_mb_24(670), $_mb_24(175)]);
    $_mb_58(text, [out, $_mb_24(733), $_mb_24(211), $_mb_58(say, [$_mb_19("返回表格"), $_mb_19("Return table")]), $_mb_24(18), $_mb_32($_mb_17, "output"), $_mb_19("middle")]);
    $_mb_58(arrow, [out, $_mb_24(490), $_mb_24(218), $_mb_24(490), $_mb_24(250)]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("model-application-compute"), $_mb_19("request-through-factory"), $_mb_19("platform-location")]), "includes", [scene])))) {
    const early = $_mb_51($_mb_26($_mb_23([$_mb_19("model-application-compute")]), "includes", [scene]));
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_64(_env$3, a, $_mb_24(35), $_mb_24(105), $_mb_24(270), $_mb_24(195), $_mb_58(say, [$_mb_19("应用工作区"), $_mb_19("APPLICATION")]), $_mb_50());
    $_mb_58(rect, [a, $_mb_24(55), $_mb_24(158), $_mb_24(230), $_mb_24(43), $_mb_19("#fff1d2")]);
    $_mb_58(text, [a, $_mb_24(67), $_mb_24(185), $_mb_58(say, [$_mb_19("任务与资料"), $_mb_19("Task and material")]), $_mb_24(21)]);
    $_mb_58(text, [a, $_mb_24(59), $_mb_24(235), $_mb_58(say, [$_mb_30(early) ? $_mb_19("收集要求 · 显示结果") : $_mb_19("编辑器 · 文档 · 工具"), $_mb_30(early) ? $_mb_19("Gather input · display output") : $_mb_19("Editor · documents · tools")]), $_mb_24(19), $_mb_32($_mb_17, "muted")]);
    $_mb_58(path, [a, $_mb_19("M58 252 h190 M58 269 h145"), $_mb_19("#cbd5e1"), $_mb_24(4)]);
    $_mb_58(card_label, [a, $_mb_24(170), $_mb_24(354), $_mb_58(say, [$_mb_30(early) ? $_mb_19("你操作的应用") : $_mb_19("应用 / Harness"), $_mb_30(early) ? $_mb_19("The app you use") : $_mb_19("Application / harness")])]);
    if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("platform-location")]), "includes", [scene])))) {
      const b = $_mb_58(stage, [root, $_mb_24(2)]);
      $_mb_58(rect, [b, $_mb_24(400), $_mb_24(115), $_mb_24(300), $_mb_24(190), $_mb_19("#e3f2eb"), $_mb_19("#62aa8e"), $_mb_24(6)]);
      $_mb_58(text, [b, $_mb_24(550), $_mb_24(168), $_mb_19("LunaNexa"), $_mb_24(36), $_mb_32($_mb_17, "output"), $_mb_19("middle"), $_mb_24(750)]);
      $_mb_58(text, [b, $_mb_24(550), $_mb_24(218), $_mb_58(say, [$_mb_19("模型访问 · 服务路由"), $_mb_19("Model access · routing")]), $_mb_24(21), $_mb_32($_mb_17, "ink"), $_mb_19("middle")]);
      $_mb_58(text, [b, $_mb_24(550), $_mb_24(250), $_mb_58(say, [$_mb_19("计算资源管理"), $_mb_19("Compute resources")]), $_mb_24(21), $_mb_32($_mb_17, "ink"), $_mb_19("middle")]);
      $_mb_58(arrow, [b, $_mb_24(320), $_mb_24(200), $_mb_24(382), $_mb_24(200)]);
      const d = $_mb_58(stage, [root, $_mb_24(3)]);
      $_mb_63(_env$2, d, $_mb_24(830), $_mb_24(84), $_mb_24(135), $_mb_24(220), $_mb_19("GPU / KUBERNETES"));
      $_mb_58(arrow, [d, $_mb_24(718), $_mb_24(200), $_mb_24(807), $_mb_24(200)]);
      return $_mb_31(true);
    }
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_62(_env, b, $_mb_24(430), $_mb_24(124), $_mb_24(205), $_mb_24(140), $_mb_50());
    $_mb_58(card_label, [b, $_mb_24(550), $_mb_24(354), $_mb_58(say, [$_mb_19("模型"), $_mb_19("Model")]), $_mb_58(say, [$_mb_30(early) ? $_mb_19("收到文字，生成后续") : $_mb_19("参数 + 本次上下文"), $_mb_30(early) ? $_mb_19("Receive text, generate continuation") : $_mb_19("Parameters + context")])]);
    $_mb_58(arrow, [b, $_mb_24(322), $_mb_24(200), $_mb_24(415), $_mb_24(200)]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_63(_env$2, d, $_mb_24(845), $_mb_24(78), $_mb_24(145), $_mb_24(238), $_mb_58(say, [$_mb_30(early) ? $_mb_19("运行模型的机器") : $_mb_19("推理引擎 / GPU"), $_mb_30(early) ? $_mb_19("Machine running the model") : $_mb_19("ENGINE / GPU")]));
    $_mb_58(arrow, [d, $_mb_24(704), $_mb_24(200), $_mb_24(823), $_mb_24(200)]);
    $_mb_58(card_label, [d, $_mb_24(920), $_mb_24(385), $_mb_58(say, [$_mb_19("执行数字运算"), $_mb_19("Execute arithmetic")])]);
    if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("request-through-factory")]), "includes", [scene])))) {
      const out = $_mb_58(stage, [root, $_mb_24(4)]);
      $_mb_58(path, [out, $_mb_19("M920 326 V400 H170 V335"), $_mb_32($_mb_17, "output"), $_mb_24(2)]);
      $_mb_58(arrow, [out, $_mb_24(170), $_mb_24(335), $_mb_24(170), $_mb_24(310)]);
    }
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("token-pieces")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(text, [a, $_mb_24(50), $_mb_24(46), $_mb_58(say, [$_mb_19("原始文字"), $_mb_19("SOURCE TEXT")]), $_mb_24(16), $_mb_32($_mb_17, "muted"), $_mb_19("start"), $_mb_24(650)]);
    $_mb_58(text, [a, $_mb_24(50), $_mb_24(118), $_mb_19("raincoat"), $_mb_24(62), $_mb_32($_mb_17, "ink"), $_mb_19("start"), $_mb_24(600)]);
    $_mb_58(path, [a, $_mb_19("M52 142 H358"), $_mb_32($_mb_17, "line"), $_mb_24(2)]);
    $_mb_26($_mb_23([$_mb_19("rain"), $_mb_19("coat")]), "forEach", [$_mb_19((part, i) => {
      const g = $_mb_58(stage, [root, $_mb_27(i, $_mb_24(2))]);
      const x = $_mb_27($_mb_24(460), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(285))));
      $_mb_58(rect, [g, x, $_mb_24(68), $_mb_24(220), $_mb_24(80), $_mb_30(i) ? $_mb_19("#ece5f7") : $_mb_19("#fff0ce"), $_mb_19("none"), $_mb_24(6)]);
      $_mb_58(text, [g, $_mb_27(x, $_mb_24(110)), $_mb_24(120), part, $_mb_24(39), $_mb_30(i) ? $_mb_32($_mb_17, "model") : $_mb_19("#996a15"), $_mb_19("middle"), $_mb_24(600)]);
      $_mb_58(text, [g, $_mb_27(x, $_mb_24(110)), $_mb_24(193), $_mb_27($_mb_58(say, [$_mb_19("编号 "), $_mb_19("ID ")]), $_mb_30(i) ? $_mb_19("B") : $_mb_19("A")), $_mb_24(22), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
      return $_mb_50();
    })]);
    const d = $_mb_58(stage, [root, $_mb_24(4)]);
    $_mb_26($_mb_23([$_mb_23([$_mb_22(-$_mb_25($_mb_22(0.2))), $_mb_22(0.5), $_mb_22(0.1), $_mb_22(-$_mb_25($_mb_22(0.4)))]), $_mb_23([$_mb_22(0.7), $_mb_22(-$_mb_25($_mb_22(0.1))), $_mb_22(0.3), $_mb_22(0.2)])]), "forEach", [$_mb_19((values, row) => {
      const x = $_mb_27($_mb_24(460), $_mb_22($_mb_25(row) * $_mb_25($_mb_24(285))));
      $_mb_58(arrow, [d, $_mb_27(x, $_mb_24(110)), $_mb_24(210), $_mb_27(x, $_mb_24(110)), $_mb_24(257)]);
      $_mb_26(values, "forEach", [$_mb_19((v_value, k) => {
        $_mb_58(rect, [d, $_mb_27(x, $_mb_22($_mb_25(k) * $_mb_25($_mb_24(55)))), $_mb_24(279), $_mb_24(49), $_mb_24(62), $_mb_30($_mb_31($_mb_25(v_value) < $_mb_25($_mb_24(0)))) ? $_mb_19("#e5d2df") : $_mb_19("#c8dde8"), $_mb_19("none"), $_mb_24(2)]);
        $_mb_58(text, [d, $_mb_27($_mb_27(x, $_mb_22($_mb_25(k) * $_mb_25($_mb_24(55)))), $_mb_24(24)), $_mb_24(317), $_mb_26(v_value, "toFixed", [$_mb_24(1)]), $_mb_24(18), $_mb_32($_mb_17, "ink"), $_mb_19("middle")]);
        return $_mb_50();
      })]);
      return $_mb_50();
    })]);
    $_mb_58(text, [d, $_mb_24(720), $_mb_24(391), $_mb_58(say, [$_mb_19("一串数值（向量）参与模型运算。"), $_mb_19("A list of numbers (a vector) enters computation.")]), $_mb_24(23), $_mb_32($_mb_17, "model"), $_mb_19("middle")]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("next-token-probabilities")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(text, [a, $_mb_24(34), $_mb_24(53), $_mb_58(say, [$_mb_19("当前序列"), $_mb_19("CURRENT SEQUENCE")]), $_mb_24(16), $_mb_32($_mb_17, "muted"), $_mb_19("start"), $_mb_24(650)]);
    $_mb_58(text, [a, $_mb_24(34), $_mb_24(120), $_mb_19("The sky is"), $_mb_24(44), $_mb_32($_mb_17, "ink"), $_mb_19("start"), $_mb_24(600)]);
    $_mb_62(_env, a, $_mb_24(80), $_mb_24(230), $_mb_24(200), $_mb_24(115), $_mb_50());
    $_mb_58(arrow, [a, $_mb_24(190), $_mb_24(140), $_mb_24(190), $_mb_24(197)]);
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_58(head, [b, $_mb_24(450), $_mb_24(45), $_mb_24(2), $_mb_58(say, [$_mb_19("下一 Token 的分布"), $_mb_19("Next-token distribution")])]);
    const bars = $_mb_23([]);
    const labels = $_mb_23([]);
    $_mb_26($_mb_23([$_mb_19("blue"), $_mb_19("gray"), $_mb_19("dark")]), "forEach", [$_mb_19((name, i) => {
      const y = $_mb_27($_mb_24(85), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(77))));
      $_mb_58(text, [b, $_mb_24(450), $_mb_27(y, $_mb_24(29)), $_mb_58(say, [$_mb_27(name, $_mb_33($_mb_23([$_mb_19("（蓝）"), $_mb_19("（灰）"), $_mb_19("（暗）")]), i)), name]), $_mb_24(23)]);
      $_mb_58(rect, [b, $_mb_24(585), y, $_mb_24(400), $_mb_24(42), $_mb_19("#edf0f7"), $_mb_19("none"), $_mb_24(3)]);
      $_mb_26(bars, "push", [$_mb_58(rect, [b, $_mb_24(585), y, $_mb_22($_mb_25($_mb_33($_mb_23([$_mb_22(0.6), $_mb_22(0.3), $_mb_22(0.1)]), i)) * $_mb_25($_mb_24(400))), $_mb_24(42), $_mb_33($_mb_23([$_mb_32($_mb_17, "compute"), $_mb_32($_mb_17, "model"), $_mb_32($_mb_17, "data")]), i), $_mb_19("none"), $_mb_24(3), $_mb_18(new $_mb_0([{ _0: "class", _1: $_mb_19("lv-bar") }], 1))])]);
      $_mb_26(labels, "push", [$_mb_58(text, [b, $_mb_24(1008), $_mb_27(y, $_mb_24(29)), $_mb_33($_mb_23([$_mb_19("60%"), $_mb_19("30%"), $_mb_19("10%")]), i), $_mb_24(24)])]);
      return $_mb_50();
    })]);
    $_mb_58(arrow, [b, $_mb_24(330), $_mb_24(260), $_mb_24(429), $_mb_24(187)]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_58(rect, [d, $_mb_24(455), $_mb_24(331), $_mb_24(580), $_mb_24(65), $_mb_19("#e6f4ed"), $_mb_19("none"), $_mb_24(5)]);
    const selected = $_mb_58(text, [d, $_mb_24(478), $_mb_24(374), $_mb_58(say, [$_mb_19("本次追加：blue"), $_mb_19("Append this time: blue")]), $_mb_24(28), $_mb_32($_mb_17, "output"), $_mb_19("start"), $_mb_24(650)]);
    const values = new $_mb_13($_mb_58($_mb_36, [$_mb_24(1)]));
    const sampled = new $_mb_13($_mb_16);
    $_mb_55(root, "studio", $_mb_18(new $_mb_0([{ _0: "kind", _1: $_mb_19("sampling") }, { _0: "temperature", _1: $_mb_19((t) => {
      values.val = $_mb_58($_mb_36, [t]);
      values.val;
      sampled.val = $_mb_16;
      sampled.val;
      $_mb_26(bars, "forEach", [$_mb_19((bar, i) => $_mb_26(bar, "setAttribute", [$_mb_19("width"), $_mb_58($_mb_28("String"), [$_mb_22($_mb_25($_mb_33(values.val, i)) * $_mb_25($_mb_24(400)))])]))]);
      $_mb_26(labels, "forEach", [$_mb_19((label, i) => {
        $_mb_55(label, "textContent", $_mb_27($_mb_26($_mb_22($_mb_25($_mb_33(values.val, i)) * $_mb_25($_mb_24(100))), "toFixed", [$_mb_24(1)]), $_mb_19("%")));
        return $_mb_50();
      })]);
      $_mb_55(selected, "textContent", $_mb_58(say, [$_mb_19("待抽样：按当前概率选择"), $_mb_19("Ready: sample from current probabilities")]));
      return $_mb_50();
    }) }, { _0: "sample", _1: $_mb_19(() => {
      const result = $_mb_33($_mb_23([$_mb_19("blue"), $_mb_19("gray"), $_mb_19("dark")]), $_mb_58($_mb_29, [values.val, $_mb_26($_mb_28("Math"), "random", [])]));
      sampled.val = result;
      sampled.val;
      $_mb_55(selected, "textContent", $_mb_27($_mb_58(say, [$_mb_19("本次追加："), $_mb_19("Append this time: ")]), result));
      return result;
    }) }, { _0: "stage", _1: $_mb_19((step) => {
      if ($_mb_30($_mb_57($_mb_31($_mb_53(step, $_mb_24(3))), () => $_mb_31(!$_mb_30(sampled.val))))) {
        $_mb_26($_mb_48(root, "studio"), "sample", []);
      }
      return $_mb_50();
    }) }, { _0: "explain", _1: $_mb_19((step) => {
      if ($_mb_30($_mb_31($_mb_53(step, $_mb_24(2))))) {
        return $_mb_58(say, [$_mb_19(`当前候选被选中的比例：blue ${$_mb_52($_mb_26($_mb_22($_mb_25($_mb_33(values.val, $_mb_24(0))) * $_mb_25($_mb_24(100))), "toFixed", [$_mb_24(1)]))}%、gray ${$_mb_52($_mb_26($_mb_22($_mb_25($_mb_33(values.val, $_mb_24(1))) * $_mb_25($_mb_24(100))), "toFixed", [$_mb_24(1)]))}%、dark ${$_mb_52($_mb_26($_mb_22($_mb_25($_mb_33(values.val, $_mb_24(2))) * $_mb_25($_mb_24(100))), "toFixed", [$_mb_24(1)]))}%；合计 100%（显示值经过四舍五入）。`), $_mb_19(`Current selection probabilities: blue ${$_mb_52($_mb_26($_mb_22($_mb_25($_mb_33(values.val, $_mb_24(0))) * $_mb_25($_mb_24(100))), "toFixed", [$_mb_24(1)]))}%, gray ${$_mb_52($_mb_26($_mb_22($_mb_25($_mb_33(values.val, $_mb_24(1))) * $_mb_25($_mb_24(100))), "toFixed", [$_mb_24(1)]))}%, dark ${$_mb_52($_mb_26($_mb_22($_mb_25($_mb_33(values.val, $_mb_24(2))) * $_mb_25($_mb_24(100))), "toFixed", [$_mb_24(1)]))}%; total 100% before rounding.`)]);
      }
      if ($_mb_30($_mb_57($_mb_31($_mb_53(step, $_mb_24(3))), () => sampled.val))) {
        return $_mb_58(say, [$_mb_19(`这次抽到 ${$_mb_52(sampled.val)}。抽样按当前概率进行；再抽一次可能不同。温度越低越集中，越高越分散。`), $_mb_19(`This draw selected ${$_mb_52(sampled.val)}. Sampling uses the current probabilities; another draw can differ. Lower temperature concentrates them, higher temperature flattens them.`)]);
      }
      return $_mb_16;
    }) }], 5)));
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("autoregressive-feedback")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(text, [a, $_mb_24(50), $_mb_24(48), $_mb_58(say, [$_mb_19("已经生成的序列"), $_mb_19("SEQUENCE SO FAR")]), $_mb_24(16), $_mb_32($_mb_17, "muted"), $_mb_19("start"), $_mb_24(650)]);
    $_mb_26($_mb_23([$_mb_19("The"), $_mb_19("sky"), $_mb_19("is")]), "forEach", [$_mb_19((word, i) => {
      $_mb_58(rect, [a, $_mb_27($_mb_24(50), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(135)))), $_mb_24(83), $_mb_24(120), $_mb_24(65), $_mb_19("#edf1f6")]);
      $_mb_58(text, [a, $_mb_27($_mb_24(110), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(135)))), $_mb_24(126), word, $_mb_24(29), $_mb_32($_mb_17, "ink"), $_mb_19("middle")]);
      return $_mb_50();
    })]);
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_62(_env, b, $_mb_24(470), $_mb_24(212), $_mb_24(190), $_mb_24(120), $_mb_50());
    $_mb_58(arrow, [b, $_mb_24(245), $_mb_24(165), $_mb_24(453), $_mb_24(255)]);
    $_mb_58(text, [b, $_mb_24(550), $_mb_24(380), $_mb_58(say, [$_mb_19("计算下一步"), $_mb_19("Compute the next step")]), $_mb_24(21), $_mb_32($_mb_17, "model"), $_mb_19("middle")]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_58(rect, [d, $_mb_24(850), $_mb_24(230), $_mb_24(160), $_mb_24(70), $_mb_19("#e6f3ed")]);
    $_mb_58(text, [d, $_mb_24(930), $_mb_24(277), $_mb_19("blue"), $_mb_24(37), $_mb_32($_mb_17, "output"), $_mb_19("middle"), $_mb_24(650)]);
    $_mb_58(arrow, [d, $_mb_24(735), $_mb_24(267), $_mb_24(828), $_mb_24(267)]);
    const e = $_mb_58(stage, [root, $_mb_24(4)]);
    $_mb_58(rect, [e, $_mb_24(455), $_mb_24(83), $_mb_24(150), $_mb_24(65), $_mb_19("#dceee8")]);
    $_mb_58(text, [e, $_mb_24(530), $_mb_24(126), $_mb_19("blue"), $_mb_24(29), $_mb_32($_mb_17, "output"), $_mb_19("middle")]);
    $_mb_58(path, [e, $_mb_19("M930 217 V45 H530 V72"), $_mb_32($_mb_17, "output"), $_mb_24(3)]);
    $_mb_58(path, [e, $_mb_19("M930 217 V45 H530 V72"), $_mb_32($_mb_17, "output"), $_mb_24(5), $_mb_19("none"), $_mb_18(new $_mb_0([{ _0: "pathLength", _1: $_mb_24(100) }, { _0: "class", _1: $_mb_19("lv-signal") }], 2))]);
    $_mb_58(text, [e, $_mb_24(785), $_mb_24(28), $_mb_58(say, [$_mb_19("追加，再算下一步"), $_mb_19("Append, then compute again")]), $_mb_24(21), $_mb_32($_mb_17, "output"), $_mb_19("middle")]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("attention-context")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(text, [a, $_mb_24(20), $_mb_24(28), $_mb_58(say, [$_mb_19("前文：我买了自行车。周末下雨，想骑它。"), $_mb_19("Context: I bought a bicycle. It may rain; I want to ride it.")]), $_mb_24(23), $_mb_32($_mb_17, "ink"), $_mb_19("start"), $_mb_24(600)]);
    $_mb_58(text, [a, $_mb_24(20), $_mb_24(64), $_mb_58(say, [$_mb_19("模型把位置的信息写成数值列表；下面只取两组示意。"), $_mb_19("Positions have numerical representations; two toy value lists are shown.")]), $_mb_24(20), $_mb_32($_mb_17, "muted")]);
    $_mb_26($_mb_23([$_mb_23([$_mb_58(say, [$_mb_19("自行车的信息"), $_mb_19("Bicycle value")]), $_mb_19("[1, 0]")]), $_mb_23([$_mb_58(say, [$_mb_19("天气的信息"), $_mb_19("Weather value")]), $_mb_19("[0, 1]")])]), "forEach", [$_mb_19((row, i) => {
      $_mb_65(_env$4, a, $_mb_24(25), $_mb_27($_mb_24(100), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(150)))), $_mb_24(280), $_mb_24(123), $_mb_33(row, $_mb_24(0)), $_mb_23([$_mb_33(row, $_mb_24(1))]), $_mb_50());
      return $_mb_50();
    })]);
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    const weights = $_mb_23([$_mb_22(0.8), $_mb_22(0.2)]);
    const weight_labels = $_mb_23([]);
    const bars = $_mb_23([]);
    $_mb_26(weights, "forEach", [$_mb_19((w, i) => {
      $_mb_58(arrow, [b, $_mb_24(318), $_mb_27($_mb_24(165), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(150)))), $_mb_24(478), $_mb_27($_mb_24(165), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(150))))]);
      $_mb_26(weight_labels, "push", [$_mb_58(text, [b, $_mb_24(405), $_mb_27($_mb_24(131), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(150)))), $_mb_19(`${$_mb_52($_mb_22($_mb_25(w) * $_mb_25($_mb_24(100))))}%`), $_mb_24(32), $_mb_32($_mb_17, "model"), $_mb_19("middle"), $_mb_24(700)])]);
      $_mb_58(rect, [b, $_mb_24(350), $_mb_27($_mb_24(197), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(150)))), $_mb_24(115), $_mb_24(13), $_mb_19("#ede7f5"), $_mb_19("none"), $_mb_24(2)]);
      $_mb_26(bars, "push", [$_mb_58(rect, [b, $_mb_24(350), $_mb_27($_mb_24(197), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(150)))), $_mb_22($_mb_25($_mb_24(115)) * $_mb_25(w)), $_mb_24(13), $_mb_32($_mb_17, "model"), $_mb_19("none"), $_mb_24(2)])]);
      return $_mb_50();
    })]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_64(_env$3, d, $_mb_24(505), $_mb_24(100), $_mb_24(570), $_mb_24(270), $_mb_58(say, [$_mb_19("先分别乘，再逐项相加"), $_mb_19("MULTIPLY EACH, THEN ADD ENTRIES")]), $_mb_50());
    const products = $_mb_23([$_mb_58(text, [d, $_mb_24(525), $_mb_24(176), $_mb_19(""), $_mb_24(25), $_mb_32($_mb_17, "model")]), $_mb_58(text, [d, $_mb_24(525), $_mb_24(228), $_mb_19(""), $_mb_24(25), $_mb_32($_mb_17, "compute")])]);
    $_mb_58(path, [d, $_mb_19("M525 249 H1053"), $_mb_32($_mb_17, "line"), $_mb_24(1)]);
    const result = $_mb_58(text, [d, $_mb_24(525), $_mb_24(291), $_mb_19(""), $_mb_24(31), $_mb_32($_mb_17, "output"), $_mb_19("start"), $_mb_24(650)]);
    $_mb_58(text, [d, $_mb_24(525), $_mb_24(337), $_mb_58(say, [$_mb_19("加权后的信息 → 继续计算下一 Token"), $_mb_19("Combined values → next-token computation")]), $_mb_24(21), $_mb_32($_mb_17, "muted")]);
    const paint = $_mb_19((p) => {
      const v_value = $_mb_58($_mb_37, [weights, $_mb_23([$_mb_23([$_mb_24(1), $_mb_24(0)]), $_mb_23([$_mb_24(0), $_mb_24(1)])])]);
      $_mb_55($_mb_33(products, $_mb_24(0)), "textContent", $_mb_19(`${$_mb_52($_mb_26($_mb_33(weights, $_mb_24(0)), "toFixed", [$_mb_24(1)]))} × [1, 0] = [${$_mb_52($_mb_26($_mb_33(weights, $_mb_24(0)), "toFixed", [$_mb_24(1)]))}, 0]`));
      $_mb_55($_mb_33(products, $_mb_24(1)), "textContent", $_mb_19(`${$_mb_52($_mb_26($_mb_33(weights, $_mb_24(1)), "toFixed", [$_mb_24(1)]))} × [0, 1] = [0, ${$_mb_52($_mb_26($_mb_33(weights, $_mb_24(1)), "toFixed", [$_mb_24(1)]))}]`));
      $_mb_26($_mb_33(products, $_mb_24(0)), "setAttribute", [$_mb_19("opacity"), $_mb_30($_mb_31($_mb_25(p) < $_mb_25($_mb_22(0.12)))) ? $_mb_22(0.15) : $_mb_24(1)]);
      $_mb_26($_mb_33(products, $_mb_24(1)), "setAttribute", [$_mb_19("opacity"), $_mb_30($_mb_31($_mb_25(p) < $_mb_25($_mb_22(0.4)))) ? $_mb_22(0.15) : $_mb_24(1)]);
      $_mb_55(result, "textContent", $_mb_19(`[${$_mb_52($_mb_26($_mb_33(v_value, $_mb_24(0)), "toFixed", [$_mb_24(2)]))}, ${$_mb_52($_mb_26($_mb_33(v_value, $_mb_24(1)), "toFixed", [$_mb_24(2)]))}]`));
      $_mb_26(result, "setAttribute", [$_mb_19("opacity"), $_mb_30($_mb_31($_mb_25(p) < $_mb_25($_mb_22(0.75)))) ? $_mb_22(0.15) : $_mb_24(1)]);
      $_mb_26(weight_labels, "forEach", [$_mb_19((t, i) => {
        $_mb_55(t, "textContent", $_mb_19(`${$_mb_52($_mb_26($_mb_28("Math"), "round", [$_mb_22($_mb_25($_mb_33(weights, i)) * $_mb_25($_mb_24(100)))]))}%`));
        $_mb_26($_mb_33(bars, i), "setAttribute", [$_mb_19("width"), $_mb_22($_mb_25($_mb_24(115)) * $_mb_25($_mb_33(weights, i)))]);
        return $_mb_50();
      })]);
      return $_mb_50();
    });
    $_mb_55(root, "studio", $_mb_18(new $_mb_0([{ _0: "kind", _1: $_mb_19("attention") }, { _0: "toggle", _1: $_mb_19(() => {
      $_mb_26(weights, "reverse", []);
      $_mb_58(paint, [$_mb_24(1)]);
      return $_mb_50();
    }) }, { _0: "progress", _1: $_mb_19((step, p) => {
      if ($_mb_30($_mb_31($_mb_53(step, $_mb_24(3))))) {
        $_mb_58(paint, [p]);
      }
      return $_mb_50();
    }) }, { _0: "reset", _1: $_mb_19(() => {
      $_mb_55(weights, $_mb_52($_mb_24(0)), $_mb_22(0.8));
      $_mb_55(weights, $_mb_52($_mb_24(1)), $_mb_22(0.2));
      $_mb_58(paint, [$_mb_24(1)]);
      return $_mb_50();
    }) }], 4)));
    $_mb_58(paint, [$_mb_24(1)]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("training-update")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    const left = $_mb_24(72);
    const top = $_mb_24(60);
    const width = $_mb_24(530);
    const height = $_mb_24(285);
    $_mb_58(path, [a, $_mb_19(`M${$_mb_52(left)} ${$_mb_52(top)} V${$_mb_52($_mb_27(top, height))} H${$_mb_52($_mb_27(left, width))}`), $_mb_32($_mb_17, "line"), $_mb_24(2)]);
    $_mb_26($_mb_23([$_mb_24(1), $_mb_24(2), $_mb_24(3)]), "forEach", [$_mb_19((x) => {
      $_mb_58(text, [a, $_mb_27(left, $_mb_22($_mb_25(x) * $_mb_25($_mb_24(145)))), $_mb_27($_mb_27(top, height), $_mb_24(31)), $_mb_58($_mb_28("String"), [x]), $_mb_24(18), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
      $_mb_58(circle, [a, $_mb_27(left, $_mb_22($_mb_25(x) * $_mb_25($_mb_24(145)))), $_mb_22($_mb_25($_mb_27(top, height)) - $_mb_25($_mb_22($_mb_25($_mb_22($_mb_25($_mb_24(2)) * $_mb_25(x))) * $_mb_25($_mb_24(40))))), $_mb_24(7), $_mb_32($_mb_17, "data")]);
      $_mb_58(text, [a, $_mb_27($_mb_27(left, $_mb_22($_mb_25(x) * $_mb_25($_mb_24(145)))), $_mb_24(12)), $_mb_22($_mb_25($_mb_22($_mb_25($_mb_27(top, height)) - $_mb_25($_mb_22($_mb_25($_mb_22($_mb_25($_mb_24(2)) * $_mb_25(x))) * $_mb_25($_mb_24(40)))))) - $_mb_25($_mb_24(12))), $_mb_19($_mb_52($_mb_22($_mb_25(x) * $_mb_25($_mb_24(2))))), $_mb_24(20), $_mb_32($_mb_17, "data")]);
      return $_mb_50();
    })]);
    $_mb_26($_mb_23([$_mb_24(0), $_mb_24(2), $_mb_24(4), $_mb_24(6)]), "forEach", [$_mb_19((y) => $_mb_58(text, [a, $_mb_24(58), $_mb_27($_mb_22($_mb_25($_mb_27(top, height)) - $_mb_25($_mb_22($_mb_25(y) * $_mb_25($_mb_24(40))))), $_mb_24(5)), $_mb_58($_mb_28("String"), [y]), $_mb_24(17), $_mb_32($_mb_17, "muted"), $_mb_19("end")]))]);
    $_mb_58(text, [a, $_mb_24(72), $_mb_24(29), $_mb_58(say, [$_mb_19("总价 y（元）；黄点 = 已知目标"), $_mb_19("Total y; gold points = known targets")]), $_mb_24(21)]);
    $_mb_58(text, [a, $_mb_24(450), $_mb_24(409), $_mb_58(say, [$_mb_19("件数 x"), $_mb_19("Quantity x")]), $_mb_24(22), $_mb_32($_mb_17, "muted")]);
    const fitted = $_mb_58(path, [a, $_mb_19(""), $_mb_32($_mb_17, "model"), $_mb_24(5), $_mb_19("none"), $_mb_18(new $_mb_0([{ _0: "class", _1: $_mb_19("st-fit-line") }, { _0: "pathLength", _1: $_mb_24(100) }], 2))]);
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    const residuals = $_mb_26($_mb_23([$_mb_24(1), $_mb_24(2), $_mb_24(3)]), "map", [$_mb_19((x) => $_mb_58(path, [b, $_mb_19(`M${$_mb_52($_mb_27(left, $_mb_22($_mb_25(x) * $_mb_25($_mb_24(145)))))} ${$_mb_52($_mb_22($_mb_25($_mb_27(top, height)) - $_mb_25($_mb_22($_mb_25($_mb_22($_mb_25($_mb_22(0.5)) * $_mb_25(x))) * $_mb_25($_mb_24(40))))))} V${$_mb_52($_mb_22($_mb_25($_mb_27(top, height)) - $_mb_25($_mb_22($_mb_25($_mb_22($_mb_25($_mb_24(2)) * $_mb_25(x))) * $_mb_25($_mb_24(40))))))}`), $_mb_32($_mb_17, "red"), $_mb_24(2), $_mb_19("none"), $_mb_18(new $_mb_0([{ _0: "stroke-dasharray", _1: $_mb_19("5 5") }, { _0: "data-draw", _1: $_mb_19("true") }], 2))]))]);
    $_mb_58(text, [b, $_mb_24(675), $_mb_24(213), $_mb_58(say, [$_mb_19("红线 = 预测与目标的差距"), $_mb_19("Red lines = prediction errors")]), $_mb_24(22), $_mb_32($_mb_17, "red")]);
    $_mb_58(text, [b, $_mb_24(675), $_mb_24(249), $_mb_58(say, [$_mb_19("误差平方后取平均"), $_mb_19("Average the squared errors")]), $_mb_24(22), $_mb_32($_mb_17, "ink")]);
    const error_formula = $_mb_58(text, [b, $_mb_24(675), $_mb_24(284), $_mb_19("(1.5² + 3² + 4.5²) ÷ 3"), $_mb_24(22), $_mb_32($_mb_17, "muted")]);
    const loss = $_mb_58(text, [b, $_mb_24(675), $_mb_24(324), $_mb_27($_mb_58(say, [$_mb_19("平均平方误差 = "), $_mb_19("MSE = ")]), $_mb_19("10.50")), $_mb_24(26), $_mb_32($_mb_17, "ink")]);
    const weight = $_mb_58(text, [a, $_mb_24(675), $_mb_24(79), $_mb_27($_mb_58(say, [$_mb_19("单价 w = "), $_mb_19("Unit price w = ")]), $_mb_19("0.50")), $_mb_24(35), $_mb_32($_mb_17, "model"), $_mb_19("start"), $_mb_24(700)]);
    $_mb_58(text, [a, $_mb_24(675), $_mb_24(123), $_mb_58(say, [$_mb_19("总价 = 件数 × 单价"), $_mb_19("Total = quantity × unit price")]), $_mb_24(24), $_mb_32($_mb_17, "muted")]);
    const predictions = $_mb_58(text, [a, $_mb_24(675), $_mb_24(165), $_mb_19(""), $_mb_24(22), $_mb_32($_mb_17, "model")]);
    const w = new $_mb_13($_mb_22(0.5));
    const update_group = $_mb_58(stage, [root, $_mb_24(3)]);
    const update_text = $_mb_58(text, [update_group, $_mb_24(675), $_mb_24(382), $_mb_19(""), $_mb_24(24), $_mb_32($_mb_17, "model")]);
    const from_value = new $_mb_13($_mb_22(0.5));
    const updates = new $_mb_13($_mb_24(0));
    const paint = $_mb_19((current) => {
      $_mb_55(weight, "textContent", $_mb_27($_mb_58(say, [$_mb_19("单价 w = "), $_mb_19("Unit price w = ")]), $_mb_26(current, "toFixed", [$_mb_24(2)])));
      $_mb_55(loss, "textContent", $_mb_27($_mb_58(say, [$_mb_19("平均平方误差 = "), $_mb_19("MSE = ")]), $_mb_26($_mb_32($_mb_58($_mb_20, [current]), "loss"), "toFixed", [$_mb_24(2)])));
      $_mb_55(error_formula, "textContent", $_mb_27($_mb_27($_mb_19("("), $_mb_26($_mb_26($_mb_23([$_mb_24(1), $_mb_24(2), $_mb_24(3)]), "map", [$_mb_19((x) => $_mb_27($_mb_26($_mb_22($_mb_25($_mb_22($_mb_25($_mb_24(2)) * $_mb_25(x))) - $_mb_25($_mb_22($_mb_25(current) * $_mb_25(x)))), "toFixed", [$_mb_24(2)]), $_mb_19("²")))]), "join", [$_mb_19(" + ")])), $_mb_19(") ÷ 3")));
      $_mb_55(predictions, "textContent", $_mb_27($_mb_58(say, [$_mb_19("预测："), $_mb_19("Predictions: ")]), $_mb_26($_mb_26($_mb_23([$_mb_24(1), $_mb_24(2), $_mb_24(3)]), "map", [$_mb_19((x) => $_mb_26($_mb_22($_mb_25(current) * $_mb_25(x)), "toFixed", [$_mb_24(2)]))]), "join", [$_mb_19(" / ")])));
      $_mb_55(update_text, "textContent", $_mb_19(`${$_mb_52($_mb_26(from_value.val, "toFixed", [$_mb_24(2)]))} + ${$_mb_52($_mb_26($_mb_22($_mb_25(current) - $_mb_25(from_value.val)), "toFixed", [$_mb_24(2)]))} = ${$_mb_52($_mb_26(current, "toFixed", [$_mb_24(2)]))}`));
      $_mb_26(fitted, "setAttribute", [$_mb_19("d"), $_mb_19(`M${$_mb_52(left)} ${$_mb_52($_mb_27(top, height))} L${$_mb_52($_mb_27(left, $_mb_24(435)))} ${$_mb_52($_mb_22($_mb_25($_mb_27(top, height)) - $_mb_25($_mb_22($_mb_25($_mb_22($_mb_25(current) * $_mb_25($_mb_24(3)))) * $_mb_25($_mb_24(40))))))}`)]);
      $_mb_26(residuals, "forEach", [$_mb_19((r, i) => $_mb_26(r, "setAttribute", [$_mb_19("d"), $_mb_19(`M${$_mb_52($_mb_27(left, $_mb_22($_mb_25($_mb_27(i, $_mb_24(1))) * $_mb_25($_mb_24(145)))))} ${$_mb_52($_mb_22($_mb_25($_mb_27(top, height)) - $_mb_25($_mb_22($_mb_25($_mb_22($_mb_25(current) * $_mb_25($_mb_27(i, $_mb_24(1))))) * $_mb_25($_mb_24(40))))))} V${$_mb_52($_mb_22($_mb_25($_mb_27(top, height)) - $_mb_25($_mb_22($_mb_25($_mb_22($_mb_25($_mb_24(2)) * $_mb_25($_mb_27(i, $_mb_24(1))))) * $_mb_25($_mb_24(40))))))}`)]))]);
      return $_mb_50();
    });
    $_mb_55(root, "studio", $_mb_18(new $_mb_0([{ _0: "kind", _1: $_mb_19("training") }, { _0: "train", _1: $_mb_19(() => {
      from_value.val = w.val;
      from_value.val;
      w.val = $_mb_32($_mb_58($_mb_20, [w.val]), "next");
      w.val;
      updates.val = $_mb_27(updates.val, $_mb_24(1));
      updates.val;
      $_mb_58(paint, [w.val]);
      return $_mb_50();
    }) }, { _0: "reset", _1: $_mb_19(() => {
      from_value.val = $_mb_22(0.5);
      from_value.val;
      w.val = $_mb_22(0.5);
      w.val;
      updates.val = $_mb_24(0);
      updates.val;
      $_mb_58(paint, [w.val]);
      return $_mb_50();
    }) }, { _0: "stage", _1: $_mb_19((step) => {
      if ($_mb_30($_mb_57($_mb_31($_mb_53(step, $_mb_24(3))), () => $_mb_31($_mb_53(w.val, $_mb_22(0.5)))))) {
        $_mb_26($_mb_48(root, "studio"), "train", []);
      }
      return $_mb_50();
    }) }, { _0: "progress", _1: $_mb_19((step, p) => {
      if ($_mb_30($_mb_31($_mb_53(step, $_mb_24(3))))) {
        $_mb_58(paint, [$_mb_27(from_value.val, $_mb_22($_mb_25($_mb_22($_mb_25(w.val) - $_mb_25(from_value.val))) * $_mb_25(p)))]);
      }
      return $_mb_50();
    }) }, { _0: "explain", _1: $_mb_19((step) => $_mb_30($_mb_57($_mb_31($_mb_53(step, $_mb_24(3))), () => $_mb_31($_mb_25(updates.val) > $_mb_25($_mb_24(1))))) ? $_mb_58(say, [$_mb_19(`继续调整单价：w = ${$_mb_52($_mb_26(w.val, "toFixed", [$_mb_24(2)]))}，平均平方误差约 ${$_mb_52($_mb_26($_mb_32($_mb_58($_mb_20, [w.val]), "loss"), "toFixed", [$_mb_24(2)]))}。`), $_mb_19(`Continue adjusting unit price: w = ${$_mb_52($_mb_26(w.val, "toFixed", [$_mb_24(2)]))}, mean squared error ≈ ${$_mb_52($_mb_26($_mb_32($_mb_58($_mb_20, [w.val]), "loss"), "toFixed", [$_mb_24(2)]))}.`)]) : $_mb_16) }], 6)));
    $_mb_26($_mb_32(root, "studio"), "reset", []);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("training-vs-inference")]), "includes", [scene])))) {
    $_mb_26($_mb_23([$_mb_24(0), $_mb_24(1)]), "forEach", [$_mb_19((i) => {
      const g = $_mb_58(stage, [root, $_mb_27(i, $_mb_24(1))]);
      const x = $_mb_27($_mb_24(35), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(555))));
      $_mb_58(head, [g, x, $_mb_24(25), $_mb_27(i, $_mb_24(1)), $_mb_58(say, [$_mb_30(i) ? $_mb_19("推理：用学到的参数") : $_mb_19("训练：参数会变化"), $_mb_30(i) ? $_mb_19("Inference: use learned weights") : $_mb_19("Training: change weights")])]);
      $_mb_65(_env$4, g, $_mb_27(x, $_mb_24(5)), $_mb_24(87), $_mb_24(130), $_mb_24(170), $_mb_58(say, [$_mb_19("数据"), $_mb_19("DATA")]), $_mb_23([$_mb_58(say, [$_mb_30(i) ? $_mb_19("当前问题") : $_mb_19("许多例子"), $_mb_30(i) ? $_mb_19("New input") : $_mb_19("Examples")])]), $_mb_50());
      $_mb_62(_env, g, $_mb_27(x, $_mb_24(210)), $_mb_24(122), $_mb_24(170), $_mb_24(120), $_mb_50());
      $_mb_58(arrow, [g, $_mb_27(x, $_mb_24(145)), $_mb_24(172), $_mb_27(x, $_mb_24(196)), $_mb_24(172)]);
      if ($_mb_30($_mb_31(!$_mb_30(i)))) {
        $_mb_58(path, [g, $_mb_19(`M${$_mb_52($_mb_27(x, $_mb_24(390)))} 260 V335 H${$_mb_52($_mb_27(x, $_mb_24(280)))} V282`), $_mb_32($_mb_17, "model"), $_mb_24(3)]);
        $_mb_58(text, [g, $_mb_27(x, $_mb_24(260)), $_mb_24(375), $_mb_58(say, [$_mb_19("比较后回传，更新参数"), $_mb_19("Compare, feed back, update")]), $_mb_24(21), $_mb_32($_mb_17, "model"), $_mb_19("middle")]);
      } else {
        $_mb_58(arrow, [g, $_mb_27(x, $_mb_24(414)), $_mb_24(180), $_mb_27(x, $_mb_24(470)), $_mb_24(180)]);
        $_mb_58(text, [g, $_mb_27(x, $_mb_24(465)), $_mb_24(245), $_mb_58(say, [$_mb_19("结果"), $_mb_19("Output")]), $_mb_24(24), $_mb_32($_mb_17, "output"), $_mb_19("middle")]);
        $_mb_58(text, [g, $_mb_27(x, $_mb_24(260)), $_mb_24(375), $_mb_58(say, [$_mb_19("输入变，参数保持这一版本"), $_mb_19("New input, same model version")]), $_mb_24(21), $_mb_32($_mb_17, "output"), $_mb_19("middle")]);
      }
      return $_mb_50();
    })]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("meeting-workflow")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_64(_env$3, a, $_mb_24(20), $_mb_24(72), $_mb_24(245), $_mb_24(237), $_mb_58(say, [$_mb_19("会议录音"), $_mb_19("MEETING AUDIO")]), $_mb_50());
    $_mb_66(rect, a, $_mb_24(40), $_mb_24(185), $_mb_24(205), $_mb_24(80), $_mb_50());
    $_mb_58(text, [a, $_mb_24(40), $_mb_24(275), $_mb_19("00:00 — 01:24"), $_mb_24(18), $_mb_32($_mb_17, "muted")]);
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_65(_env$4, b, $_mb_24(340), $_mb_24(72), $_mb_24(280), $_mb_24(237), $_mb_58(say, [$_mb_19("转录文字"), $_mb_19("TRANSCRIPT")]), $_mb_23([$_mb_58(say, [$_mb_19("小李周四交初稿。"), $_mb_19("Li: draft Thursday.")]), $_mb_58(say, [$_mb_19("小王周五补图。"), $_mb_19("Wang: figures Friday.")]), $_mb_58(say, [$_mb_19("下周一评审。"), $_mb_19("Review on Monday.")])]), $_mb_50());
    $_mb_58(arrow, [b, $_mb_24(280), $_mb_24(190), $_mb_24(323), $_mb_24(190)]);
    $_mb_58(text, [b, $_mb_24(300), $_mb_24(350), $_mb_58(say, [$_mb_19("语音识别"), $_mb_19("Speech recognition")]), $_mb_24(20), $_mb_32($_mb_17, "compute"), $_mb_19("middle")]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_68(_env$6, d, $_mb_24(700), $_mb_24(90), $_mb_24(380), $_mb_23([$_mb_23([$_mb_58(say, [$_mb_19("初稿"), $_mb_19("Draft")]), $_mb_58(say, [$_mb_19("小李"), $_mb_19("Li")]), $_mb_58(say, [$_mb_19("周四"), $_mb_19("Thu")])]), $_mb_23([$_mb_58(say, [$_mb_19("补图"), $_mb_19("Figures")]), $_mb_58(say, [$_mb_19("小王"), $_mb_19("Wang")]), $_mb_58(say, [$_mb_19("周五"), $_mb_19("Fri")])]), $_mb_23([$_mb_58(say, [$_mb_19("评审"), $_mb_19("Review")]), $_mb_58(say, [$_mb_19("未提及"), $_mb_19("Absent")]), $_mb_58(say, [$_mb_19("下周一"), $_mb_19("Mon")])])]));
    $_mb_58(arrow, [d, $_mb_24(635), $_mb_24(190), $_mb_24(683), $_mb_24(190)]);
    $_mb_58(text, [d, $_mb_24(852), $_mb_24(291), $_mb_58(say, [$_mb_19("语言模型提取字段"), $_mb_19("Language model extracts fields")]), $_mb_24(20), $_mb_32($_mb_17, "model"), $_mb_19("middle")]);
    const out = $_mb_58(stage, [root, $_mb_24(4)]);
    $_mb_58(rect, [out, $_mb_24(700), $_mb_24(331), $_mb_24(380), $_mb_24(58), $_mb_19("#e0efe8"), $_mb_19("none"), $_mb_24(4)]);
    $_mb_58(text, [out, $_mb_24(890), $_mb_24(367), $_mb_58(say, [$_mb_19("日历 / 任务系统"), $_mb_19("Calendar / task system")]), $_mb_24(24), $_mb_32($_mb_17, "output"), $_mb_19("middle"), $_mb_24(600)]);
    $_mb_58(arrow, [out, $_mb_24(890), $_mb_24(301), $_mb_24(890), $_mb_24(323)]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("prompt-worked-output")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("meeting-workflow")]), "includes", [scene])))) {
      $_mb_64(_env$3, a, $_mb_24(25), $_mb_24(86), $_mb_24(290), $_mb_24(220), $_mb_58(say, [$_mb_19("会议录音"), $_mb_19("MEETING AUDIO")]), $_mb_50());
      $_mb_66(rect, a, $_mb_24(45), $_mb_24(195), $_mb_24(250), $_mb_24(88), $_mb_50());
      $_mb_58(text, [a, $_mb_24(45), $_mb_24(276), $_mb_19("00:00 — 01:24"), $_mb_24(17), $_mb_32($_mb_17, "muted")]);
    } else {
      $_mb_65(_env$4, a, $_mb_24(25), $_mb_24(68), $_mb_24(335), $_mb_24(270), $_mb_58(say, [$_mb_19("原始会议记录"), $_mb_19("MEETING NOTES")]), $_mb_23([$_mb_58(say, [$_mb_19("小李周四交初稿。"), $_mb_19("Li: draft Thursday.")]), $_mb_58(say, [$_mb_19("小王周五补图。"), $_mb_19("Wang: figures Friday.")]), $_mb_58(say, [$_mb_19("下周一评审。"), $_mb_19("Review on Monday.")])]), $_mb_24(0));
    }
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_58(arrow, [b, $_mb_24(380), $_mb_24(199), $_mb_24(565), $_mb_24(199)]);
    $_mb_58(text, [b, $_mb_24(470), $_mb_24(158), $_mb_58(say, [$_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("meeting-workflow")]), "includes", [scene]))) ? $_mb_19("转录与整理") : $_mb_19("提取字段"), $_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("meeting-workflow")]), "includes", [scene]))) ? $_mb_19("Transcribe + organize") : $_mb_19("Extract fields")]), $_mb_24(21), $_mb_32($_mb_17, "model"), $_mb_19("middle")]);
    $_mb_68(_env$6, b, $_mb_24(590), $_mb_24(93), $_mb_24(480), $_mb_23([$_mb_23([$_mb_58(say, [$_mb_19("初稿"), $_mb_19("Draft")]), $_mb_58(say, [$_mb_19("小李"), $_mb_19("Li")]), $_mb_58(say, [$_mb_19("周四"), $_mb_19("Thu")])]), $_mb_23([$_mb_58(say, [$_mb_19("补图"), $_mb_19("Figures")]), $_mb_58(say, [$_mb_19("小王"), $_mb_19("Wang")]), $_mb_58(say, [$_mb_19("周五"), $_mb_19("Fri")])]), $_mb_23([$_mb_58(say, [$_mb_19("评审"), $_mb_19("Review")]), $_mb_58(say, [$_mb_19("未提及"), $_mb_19("Unspecified")]), $_mb_58(say, [$_mb_19("下周一"), $_mb_19("Mon")])])]));
    if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("meeting-workflow")]), "includes", [scene])))) {
      const d = $_mb_58(stage, [root, $_mb_24(3)]);
      $_mb_58(text, [d, $_mb_24(618), $_mb_24(328), $_mb_58(say, [$_mb_19("决定与待办"), $_mb_19("Decisions and tasks")]), $_mb_24(25), $_mb_32($_mb_17, "output")]);
      const e = $_mb_58(stage, [root, $_mb_24(4)]);
      $_mb_58(rect, [e, $_mb_24(600), $_mb_24(352), $_mb_24(420), $_mb_24(45), $_mb_19("#e6f3ed")]);
      $_mb_58(text, [e, $_mb_24(620), $_mb_24(382), $_mb_58(say, [$_mb_19("日历 / 任务系统"), $_mb_19("Calendar / task system")]), $_mb_24(21), $_mb_32($_mb_17, "output")]);
    }
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("context-tokens")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(head, [a, $_mb_24(25), $_mb_24(30), $_mb_24(1), $_mb_58(say, [$_mb_19("输入 Token"), $_mb_19("Input tokens")])]);
    $_mb_65(_env$4, a, $_mb_24(25), $_mb_24(78), $_mb_24(225), $_mb_24(235), $_mb_58(say, [$_mb_19("应用指令"), $_mb_19("INSTRUCTIONS")]), $_mb_23([$_mb_58(say, [$_mb_19("总结这份材料"), $_mb_19("Summarize the text")])]), $_mb_50());
    $_mb_65(_env$4, a, $_mb_24(280), $_mb_24(78), $_mb_24(275), $_mb_24(235), $_mb_58(say, [$_mb_19("对话与附带文章"), $_mb_19("CONVERSATION + TEXT")]), $_mb_23([$_mb_58(say, [$_mb_19("之前的消息"), $_mb_19("Earlier messages")]), $_mb_58(say, [$_mb_19("附带的整篇文章"), $_mb_19("The attached article")]), $_mb_58(say, [$_mb_19("工具找到的段落"), $_mb_19("Retrieved passages")])]), $_mb_24(1));
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_58(head, [b, $_mb_24(765), $_mb_24(30), $_mb_24(2), $_mb_58(say, [$_mb_19("输出 Token"), $_mb_19("Output tokens")])]);
    $_mb_65(_env$4, b, $_mb_24(765), $_mb_24(78), $_mb_24(300), $_mb_24(235), $_mb_58(say, [$_mb_19("生成的摘要"), $_mb_19("GENERATED SUMMARY")]), $_mb_23([$_mb_58(say, [$_mb_19("模型逐步写出"), $_mb_19("Generated step by step")]), $_mb_58(say, [$_mb_19("摘要、代码或回答"), $_mb_19("Summary, code or reply")])]), $_mb_50());
    $_mb_58(arrow, [b, $_mb_24(579), $_mb_24(191), $_mb_24(742), $_mb_24(191)]);
    $_mb_58(text, [b, $_mb_24(545), $_mb_24(381), $_mb_58(say, [$_mb_19("当前输入 + 后续生成，使用上下文空间"), $_mb_19("Current input and generated continuation use context space")]), $_mb_24(25), $_mb_32($_mb_17, "ink"), $_mb_19("middle")]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("context-packet")]), "includes", [scene])))) {
    const labels = $_mb_23([$_mb_23([$_mb_58(say, [$_mb_19("任务说明"), $_mb_19("INSTRUCTIONS")]), $_mb_58(say, [$_mb_19("提取决定和待办"), $_mb_19("Extract decisions and tasks")])]), $_mb_23([$_mb_58(say, [$_mb_19("相关对话"), $_mb_19("CONVERSATION")]), $_mb_58(say, [$_mb_19("使用姓名与明确日期"), $_mb_19("Use names and dates")])]), $_mb_23([$_mb_58(say, [$_mb_19("文件与工具结果"), $_mb_19("FILES + TOOL RESULTS")]), $_mb_58(say, [$_mb_19("会议记录、术语表"), $_mb_19("Transcript and glossary")])])]);
    $_mb_26(labels, "forEach", [$_mb_19((row, i) => {
      const g = $_mb_58(stage, [root, $_mb_27(i, $_mb_24(1))]);
      $_mb_65(_env$4, g, $_mb_24(25), $_mb_27($_mb_24(15), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(133)))), $_mb_24(400), $_mb_24(115), $_mb_33(row, $_mb_24(0)), $_mb_23([$_mb_33(row, $_mb_24(1))]), $_mb_50());
      return $_mb_50();
    })]);
    const d = $_mb_58(stage, [root, $_mb_24(4)]);
    $_mb_26($_mb_23([$_mb_24(0), $_mb_24(1), $_mb_24(2)]), "forEach", [$_mb_19((i) => $_mb_58(arrow, [d, $_mb_24(444), $_mb_27($_mb_24(72), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(133)))), $_mb_24(625), $_mb_24(205)]))]);
    $_mb_64(_env$3, d, $_mb_24(650), $_mb_24(70), $_mb_24(420), $_mb_24(290), $_mb_19("MODEL INPUT"), $_mb_50());
    $_mb_26($_mb_23([$_mb_19("#f8e7ba"), $_mb_19("#d5c9ed"), $_mb_19("#c8e1e7")]), "forEach", [$_mb_19((color, i) => {
      $_mb_58(rect, [d, $_mb_24(672), $_mb_27($_mb_24(123), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(66)))), $_mb_24(372), $_mb_24(49), color, $_mb_19("none"), $_mb_24(4)]);
      $_mb_58(text, [d, $_mb_24(690), $_mb_27($_mb_24(155), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(66)))), $_mb_33($_mb_33(labels, i), $_mb_24(1)), $_mb_24(21)]);
      return $_mb_50();
    })]);
    $_mb_58(text, [d, $_mb_24(860), $_mb_24(390), $_mb_58(say, [$_mb_19("为这一次调用组装"), $_mb_19("Assembled for this call")]), $_mb_24(25), $_mb_32($_mb_17, "model"), $_mb_19("middle")]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("rag-retrieval")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_65(_env$4, a, $_mb_24(27), $_mb_24(72), $_mb_24(250), $_mb_24(275), $_mb_58(say, [$_mb_19("问题"), $_mb_19("QUESTION")]), $_mb_23([$_mb_58(say, [$_mb_19("报销最晚什么时候交？"), $_mb_19("Expense deadline?")]), $_mb_58(say, [$_mb_19("相关对话"), $_mb_19("Conversation")])]), $_mb_50());
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_26($_mb_23([$_mb_24(2), $_mb_24(1), $_mb_24(0)]), "forEach", [$_mb_19((i) => $_mb_65(_env$4, b, $_mb_27($_mb_24(368), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(9)))), $_mb_27($_mb_24(64), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(9)))), $_mb_24(270), $_mb_24(270), $_mb_58(say, [$_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("rag-retrieval")]), "includes", [scene]))) ? $_mb_19("公司文档") : $_mb_19("相关资料"), $_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("rag-retrieval")]), "includes", [scene]))) ? $_mb_19("DOCUMENTS") : $_mb_19("MATERIAL")]), $_mb_23([$_mb_58(say, [$_mb_19("报销制度 · 示例"), $_mb_19("Example expense policy")]), $_mb_58(say, [$_mb_19("次月 5 日前提交。"), $_mb_19("Submit by the 5th.")]), $_mb_58(say, [$_mb_19("附带票据与说明。"), $_mb_19("Attach receipts.")])]), $_mb_24(1)))]);
    $_mb_58(arrow, [b, $_mb_24(291), $_mb_24(205), $_mb_24(353), $_mb_24(205)]);
    const d = $_mb_58(stage, [root, $_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("context-tokens")]), "includes", [scene]))) ? $_mb_24(2) : $_mb_24(3)]);
    $_mb_58(rect, [d, $_mb_24(762), $_mb_24(82), $_mb_24(300), $_mb_24(220), $_mb_19("#f0ecf9"), $_mb_19("#c2b4e2"), $_mb_24(6)]);
    $_mb_58(text, [d, $_mb_24(780), $_mb_24(120), $_mb_58(say, [$_mb_19("本次上下文"), $_mb_19("CURRENT CONTEXT")]), $_mb_24(20), $_mb_32($_mb_17, "model"), $_mb_19("start"), $_mb_24(650)]);
    $_mb_58(text, [d, $_mb_24(780), $_mb_24(164), $_mb_58(say, [$_mb_19("任务说明"), $_mb_19("Instructions")]), $_mb_24(22)]);
    $_mb_58(text, [d, $_mb_24(780), $_mb_24(207), $_mb_58(say, [$_mb_19("问题 + 相关片段"), $_mb_19("Question + passages")]), $_mb_24(22)]);
    $_mb_58(text, [d, $_mb_24(780), $_mb_24(250), $_mb_58(say, [$_mb_19("送入模型"), $_mb_19("Sent to the model")]), $_mb_24(22), $_mb_32($_mb_17, "model")]);
    $_mb_58(arrow, [d, $_mb_24(665), $_mb_24(205), $_mb_24(744), $_mb_24(205)]);
    if ($_mb_30($_mb_31(!$_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("context-tokens")]), "includes", [scene])))))) {
      const out = $_mb_58(stage, [root, $_mb_24(4)]);
      $_mb_58(rect, [out, $_mb_24(365), $_mb_24(365), $_mb_24(690), $_mb_24(43), $_mb_19("#e6f3ed")]);
      $_mb_58(text, [out, $_mb_24(382), $_mb_24(394), $_mb_58(say, [$_mb_19("根据制度：请在次月 5 日前提交。"), $_mb_19("From the policy: submit by the fifth of next month.")]), $_mb_24(22), $_mb_32($_mb_17, "output")]);
    }
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("task-revision-loop"), $_mb_19("coding-example")]), "includes", [scene])))) {
    $_mb_64(_env$3, root, $_mb_24(25), $_mb_24(30), $_mb_24(625), $_mb_24(355), $_mb_19("sort-prices.js"), $_mb_31(true));
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(text, [a, $_mb_24(47), $_mb_24(109), $_mb_19("const prices = [20, 100, 3];"), $_mb_24(25), $_mb_19("#e2d6f4")]);
    $_mb_58(text, [a, $_mb_24(47), $_mb_24(164), $_mb_19("prices.sort();"), $_mb_24(25), $_mb_19("#f2d18b")]);
    $_mb_58(text, [a, $_mb_24(47), $_mb_24(203), $_mb_58(say, [$_mb_19("// 默认按字符串顺序"), $_mb_19("// default: string order")]), $_mb_24(19), $_mb_19("#9cb0c8")]);
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_58(rect, [b, $_mb_24(40), $_mb_24(245), $_mb_24(590), $_mb_24(87), $_mb_19("#264b48"), $_mb_19("none"), $_mb_24(4)]);
    $_mb_58(text, [b, $_mb_24(56), $_mb_24(280), $_mb_19("prices.sort((a, b) => a - b);"), $_mb_24(24), $_mb_19("#a6e1c6")]);
    $_mb_58(text, [b, $_mb_24(56), $_mb_24(312), $_mb_58(say, [$_mb_19("// 数值升序"), $_mb_19("// ascending numeric order")]), $_mb_24(18), $_mb_19("#9bc2b3")]);
    const result = $_mb_58($_mb_35, []);
    $_mb_58(head, [a, $_mb_24(715), $_mb_24(60), $_mb_24(1), $_mb_58(say, [$_mb_19("默认输出"), $_mb_19("Default result")])]);
    const ordinary = $_mb_58(text, [a, $_mb_24(715), $_mb_24(125), $_mb_26($_mb_28("JSON"), "stringify", [$_mb_32(result, "ordinary")]), $_mb_24(31), $_mb_32($_mb_17, "red"), $_mb_19("start"), $_mb_24(650)]);
    $_mb_58(head, [b, $_mb_24(715), $_mb_24(245), $_mb_24(2), $_mb_58(say, [$_mb_19("数值输出"), $_mb_19("Numeric result")])]);
    const numeric = $_mb_58(text, [b, $_mb_24(715), $_mb_24(310), $_mb_26($_mb_28("JSON"), "stringify", [$_mb_32(result, "numeric")]), $_mb_24(31), $_mb_32($_mb_17, "output"), $_mb_19("start"), $_mb_24(650)]);
    $_mb_58(arrow, [b, $_mb_24(658), $_mb_24(278), $_mb_24(697), $_mb_24(278)]);
    $_mb_55(root, "studio", $_mb_18(new $_mb_0([{ _0: "kind", _1: $_mb_19("code") }, { _0: "run", _1: $_mb_19(() => {
      const r = $_mb_58($_mb_35, []);
      $_mb_55(ordinary, "textContent", $_mb_26($_mb_28("JSON"), "stringify", [$_mb_32(r, "ordinary")]));
      $_mb_55(numeric, "textContent", $_mb_26($_mb_28("JSON"), "stringify", [$_mb_32(r, "numeric")]));
      return $_mb_50();
    }) }], 2)));
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("tool-roundtrip")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(text, [a, $_mb_24(25), $_mb_24(29), $_mb_58(say, [$_mb_19("应用提供的工具说明"), $_mb_19("APP-SUPPLIED TOOL DESCRIPTION")]), $_mb_24(19), $_mb_32($_mb_17, "muted")]);
    $_mb_58(text, [a, $_mb_24(25), $_mb_24(67), $_mb_19("weather(city, day)"), $_mb_24(22), $_mb_32($_mb_17, "model")]);
    $_mb_58(arrow, [a, $_mb_24(145), $_mb_24(78), $_mb_24(145), $_mb_24(98)]);
    $_mb_62(_env, a, $_mb_24(30), $_mb_24(145), $_mb_24(200), $_mb_24(130), $_mb_50());
    $_mb_58(card_label, [a, $_mb_24(150), $_mb_24(353), $_mb_58(say, [$_mb_19("模型"), $_mb_19("Model")])]);
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_64(_env$3, b, $_mb_24(350), $_mb_24(38), $_mb_24(385), $_mb_24(160), $_mb_19("TOOL CALL"), $_mb_31(true));
    $_mb_58(text, [b, $_mb_24(368), $_mb_24(106), $_mb_19("weather({"), $_mb_24(24), $_mb_19("#d7c9f3")]);
    $_mb_58(text, [b, $_mb_24(393), $_mb_24(141), $_mb_19("city: \"Hangzhou\", day: \"Sat\""), $_mb_24(20), $_mb_19("#f2d18f")]);
    $_mb_58(text, [b, $_mb_24(368), $_mb_24(175), $_mb_19("})"), $_mb_24(24), $_mb_19("#d7c9f3")]);
    $_mb_58(arrow, [b, $_mb_24(250), $_mb_24(200), $_mb_24(335), $_mb_24(130)]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_58(rect, [d, $_mb_24(855), $_mb_24(127), $_mb_24(195), $_mb_24(130), $_mb_19("#e9f2f7"), $_mb_19("#8db9c9"), $_mb_24(5)]);
    $_mb_58(circle, [d, $_mb_24(918), $_mb_24(178), $_mb_24(22), $_mb_19("#bed7e0")]);
    $_mb_58(circle, [d, $_mb_24(943), $_mb_24(165), $_mb_24(30), $_mb_19("#bed7e0")]);
    $_mb_58(circle, [d, $_mb_24(969), $_mb_24(180), $_mb_24(21), $_mb_19("#bed7e0")]);
    $_mb_58(path, [d, $_mb_19("M915 216 l-7 14 M943 216 l-7 14 M971 216 l-7 14"), $_mb_32($_mb_17, "compute"), $_mb_24(3)]);
    $_mb_58(text, [d, $_mb_24(950), $_mb_24(297), $_mb_58(say, [$_mb_19("天气工具"), $_mb_19("Weather tool")]), $_mb_24(24), $_mb_32($_mb_17, "compute"), $_mb_19("middle")]);
    $_mb_58(arrow, [d, $_mb_24(751), $_mb_24(131), $_mb_24(839), $_mb_24(185)]);
    const out = $_mb_58(stage, [root, $_mb_24(4)]);
    $_mb_64(_env$3, out, $_mb_24(350), $_mb_24(252), $_mb_24(385), $_mb_24(135), $_mb_19("TOOL RESULT"), $_mb_31(true));
    $_mb_58(text, [out, $_mb_24(371), $_mb_24(323), $_mb_19("{ \"condition\": \"rain\" }"), $_mb_24(23), $_mb_19("#a3dbc6")]);
    $_mb_58(path, [out, $_mb_19("M850 270 L755 313"), $_mb_32($_mb_17, "output"), $_mb_24(2)]);
    $_mb_58(arrow, [out, $_mb_24(333), $_mb_24(315), $_mb_24(250), $_mb_24(256)]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("gpu-compute-data")]), "includes", [scene])))) {
    $_mb_61(rect, root, $_mb_24(360), $_mb_24(95), $_mb_24(380), $_mb_24(245));
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(text, [a, $_mb_24(55), $_mb_24(75), $_mb_58(say, [$_mb_19("显存：存放数字"), $_mb_19("DEVICE MEMORY")]), $_mb_24(22), $_mb_32($_mb_17, "compute"), $_mb_19("start"), $_mb_24(650)]);
    $_mb_58(path, [a, $_mb_19("M210 85 H310 V145 H365"), $_mb_32($_mb_17, "compute"), $_mb_24(2)]);
    $_mb_58(text, [a, $_mb_24(55), $_mb_24(120), $_mb_58(say, [$_mb_19("模型权重与工作数据"), $_mb_19("Weights and working data")]), $_mb_24(20), $_mb_32($_mb_17, "muted")]);
    $_mb_58(text, [a, $_mb_24(55), $_mb_24(170), $_mb_58(say, [$_mb_19("参数：[5, 4]"), $_mb_19("Weights: [5, 4]")]), $_mb_24(23), $_mb_32($_mb_17, "model")]);
    $_mb_58(text, [a, $_mb_24(55), $_mb_24(214), $_mb_58(say, [$_mb_19("输入1：[2, 3]"), $_mb_19("Input 1: [2, 3]")]), $_mb_24(23), $_mb_32($_mb_17, "data")]);
    $_mb_58(text, [a, $_mb_24(55), $_mb_24(254), $_mb_58(say, [$_mb_19("输入2：[1, 4]"), $_mb_19("Input 2: [1, 4]")]), $_mb_24(23), $_mb_32($_mb_17, "data")]);
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_58(path, [b, $_mb_19("M410 155 H485 M410 255 H485 M615 155 H690 M615 255 H690"), $_mb_32($_mb_17, "data"), $_mb_24(5), $_mb_19("none"), $_mb_18(new $_mb_0([{ _0: "class", _1: $_mb_19("st-data-bus") }], 1))]);
    $_mb_58(text, [b, $_mb_24(55), $_mb_24(335), $_mb_58(say, [$_mb_19("带宽：数据搬运速度"), $_mb_19("Bandwidth: moving data")]), $_mb_24(23), $_mb_19("#a8781c")]);
    $_mb_58(path, [b, $_mb_19("M280 327 H330 V255 H405"), $_mb_32($_mb_17, "data"), $_mb_24(2)]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_58(rect, [d, $_mb_24(492), $_mb_24(169), $_mb_24(116), $_mb_24(99), $_mb_19("none"), $_mb_19("#c9f4e4"), $_mb_24(3), $_mb_18(new $_mb_0([{ _0: "stroke-width", _1: $_mb_24(3) }], 1))]);
    $_mb_58(text, [d, $_mb_24(810), $_mb_24(104), $_mb_58(say, [$_mb_19("计算单元"), $_mb_19("COMPUTE UNITS")]), $_mb_24(22), $_mb_32($_mb_17, "model"), $_mb_19("start"), $_mb_24(650)]);
    $_mb_58(path, [d, $_mb_19("M800 114 H770 V219 H620"), $_mb_32($_mb_17, "model"), $_mb_24(2)]);
    $_mb_58(text, [d, $_mb_24(810), $_mb_24(149), $_mb_58(say, [$_mb_19("大量相似运算同时进行"), $_mb_19("Many similar operations at once")]), $_mb_24(20), $_mb_32($_mb_17, "muted")]);
    const row_a = $_mb_58(text, [d, $_mb_24(810), $_mb_24(233), $_mb_19("2×5 + 3×4 = 22"), $_mb_24(23), $_mb_32($_mb_17, "model")]);
    const row_b = $_mb_58(text, [d, $_mb_24(810), $_mb_24(285), $_mb_19("1×5 + 4×4 = 21"), $_mb_24(23), $_mb_32($_mb_17, "compute")]);
    $_mb_58(text, [d, $_mb_24(810), $_mb_24(335), $_mb_58(say, [$_mb_19("两行互不依赖，可以同时算。"), $_mb_19("Independent rows can run together.")]), $_mb_24(17), $_mb_32($_mb_17, "muted")]);
    $_mb_58(text, [d, $_mb_24(550), $_mb_24(402), $_mb_58(say, [$_mb_19("CPU：程序控制　GPU / TPU：加速大量计算"), $_mb_19("CPU: program control; GPU / TPU: accelerate many computations")]), $_mb_24(22), $_mb_32($_mb_17, "ink"), $_mb_19("middle"), $_mb_24(650)]);
    $_mb_55(root, "studio", $_mb_18(new $_mb_0([{ _0: "progress", _1: $_mb_19((step, p) => {
      if ($_mb_30($_mb_31(!$_mb_53(step, $_mb_24(3))))) {
        return $_mb_50();
      }
      $_mb_55(row_a, "textContent", $_mb_27($_mb_19("2×5 + 3×4 = "), $_mb_30($_mb_31($_mb_25(p) > $_mb_25($_mb_22(0.65)))) ? $_mb_58($_mb_28("String"), [$_mb_27($_mb_22($_mb_25($_mb_24(2)) * $_mb_25($_mb_24(5))), $_mb_22($_mb_25($_mb_24(3)) * $_mb_25($_mb_24(4))))]) : $_mb_19("?")));
      $_mb_55(row_b, "textContent", $_mb_27($_mb_19("1×5 + 4×4 = "), $_mb_30($_mb_31($_mb_25(p) > $_mb_25($_mb_22(0.65)))) ? $_mb_58($_mb_28("String"), [$_mb_27($_mb_22($_mb_25($_mb_24(1)) * $_mb_25($_mb_24(5))), $_mb_22($_mb_25($_mb_24(4)) * $_mb_25($_mb_24(4))))]) : $_mb_19("?")));
      return $_mb_50();
    }) }], 1)));
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("weight-memory-arithmetic")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(head, [a, $_mb_24(30), $_mb_24(36), $_mb_24(1), $_mb_58(say, [$_mb_19("FP16：每个数 16 bit = 2 字节"), $_mb_19("FP16: 16 bits = 2 bytes per value")])]);
    $_mb_58(text, [a, $_mb_24(30), $_mb_24(112), $_mb_19("16"), $_mb_24(76), $_mb_32($_mb_17, "model"), $_mb_19("start"), $_mb_24(750)]);
    $_mb_58(text, [a, $_mb_24(135), $_mb_24(110), $_mb_19("GB"), $_mb_24(30), $_mb_32($_mb_17, "muted")]);
    $_mb_58(rect, [a, $_mb_24(30), $_mb_24(145), $_mb_24(650), $_mb_24(65), $_mb_32($_mb_17, "model"), $_mb_19("none"), $_mb_24(4), $_mb_18(new $_mb_0([{ _0: "class", _1: $_mb_19("st-quantity") }], 1))]);
    $_mb_58(text, [a, $_mb_24(35), $_mb_24(249), $_mb_58(say, [$_mb_19("80 亿个数 × 2 字节 = 160 亿字节"), $_mb_19("8 billion values × 2 bytes = 16 billion bytes")]), $_mb_24(24)]);
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_58(head, [b, $_mb_24(30), $_mb_24(300), $_mb_24(2), $_mb_19("4 bit")]);
    $_mb_58(rect, [b, $_mb_24(30), $_mb_24(324), $_mb_22(162.5), $_mb_24(50), $_mb_32($_mb_17, "compute"), $_mb_19("none"), $_mb_24(4), $_mb_18(new $_mb_0([{ _0: "class", _1: $_mb_19("st-quantity") }], 1))]);
    $_mb_58(text, [b, $_mb_24(220), $_mb_24(362), $_mb_19("4 GB"), $_mb_24(40), $_mb_32($_mb_17, "compute"), $_mb_19("start"), $_mb_24(700)]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_58(path, [d, $_mb_19("M745 30 V384"), $_mb_32($_mb_17, "line"), $_mb_24(1)]);
    $_mb_58(text, [d, $_mb_24(790), $_mb_24(76), $_mb_58(say, [$_mb_19("运行时还会使用"), $_mb_19("ALSO AT RUNTIME")]), $_mb_24(22), $_mb_32($_mb_17, "muted"), $_mb_19("start"), $_mb_24(650)]);
    $_mb_26($_mb_23([$_mb_58(say, [$_mb_19("KV 缓存"), $_mb_19("KV cache")]), $_mb_58(say, [$_mb_19("临时计算数据"), $_mb_19("Intermediate data")]), $_mb_58(say, [$_mb_19("运行时工作区"), $_mb_19("Runtime workspace")])]), "forEach", [$_mb_19((label, i) => {
      $_mb_58(rect, [d, $_mb_24(790), $_mb_27($_mb_24(120), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(77)))), $_mb_24(248), $_mb_24(50), $_mb_33($_mb_23([$_mb_19("#e6eef7"), $_mb_19("#eee8f8"), $_mb_19("#e6f3ec")]), i), $_mb_19("none"), $_mb_24(4)]);
      $_mb_58(text, [d, $_mb_24(810), $_mb_27($_mb_24(153), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(77)))), label, $_mb_24(23)]);
      return $_mb_50();
    })]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("factory-input-output")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(text, [a, $_mb_24(40), $_mb_24(40), $_mb_58(say, [$_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("cluster-engine-path")]), "includes", [scene]))) ? $_mb_19("Kubernetes：安排运行位置") : $_mb_19("电力、散热、网络"), $_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("cluster-engine-path")]), "includes", [scene]))) ? $_mb_19("Kubernetes: place service instances") : $_mb_19("Power, cooling, networking")]), $_mb_24(26), $_mb_32($_mb_17, "ink"), $_mb_19("start"), $_mb_24(650)]);
    $_mb_58(path, [a, $_mb_19("M70 66 H1020"), $_mb_32($_mb_17, "line"), $_mb_24(2)]);
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_26($_mb_23([$_mb_24(0), $_mb_24(1), $_mb_24(2), $_mb_24(3)]), "forEach", [$_mb_19((i) => {
      $_mb_63(_env$2, b, $_mb_27($_mb_24(70), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(250)))), $_mb_24(120), $_mb_24(140), $_mb_24(215), $_mb_19(`NODE ${$_mb_52($_mb_27(i, $_mb_24(1)))}`));
      $_mb_58(path, [b, $_mb_19(`M${$_mb_52($_mb_27($_mb_24(140), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(250)))))} 71 V105`), $_mb_32($_mb_17, "compute"), $_mb_24(2)]);
      return $_mb_50();
    })]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_26($_mb_23([$_mb_24(0), $_mb_24(1), $_mb_24(2), $_mb_24(3)]), "forEach", [$_mb_19((i) => {
      $_mb_58(rect, [d, $_mb_27($_mb_24(89), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(250)))), $_mb_24(135), $_mb_24(102), $_mb_24(31), $_mb_19("#9584c9"), $_mb_19("none"), $_mb_24(2)]);
      $_mb_58(text, [d, $_mb_27($_mb_24(140), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(250)))), $_mb_24(157), $_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("factory-input-output")]), "includes", [scene]))) ? $_mb_19("MODEL") : $_mb_19("ENGINE"), $_mb_24(15), $_mb_19("#fff"), $_mb_19("middle"), $_mb_24(650)]);
      return $_mb_50();
    })]);
    const out = $_mb_58(stage, [root, $_mb_24(4)]);
    $_mb_58(path, [out, $_mb_19("M140 367 V396 H890 V367"), $_mb_32($_mb_17, "output"), $_mb_24(3)]);
    $_mb_58(text, [out, $_mb_24(515), $_mb_24(390), $_mb_58(say, [$_mb_19("请求与生成结果，在服务之间流动"), $_mb_19("Requests and generated results flow through services")]), $_mb_24(23), $_mb_32($_mb_17, "output"), $_mb_19("middle")]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("parallel-vs-replicas")]), "includes", [scene])))) {
    $_mb_26($_mb_23([$_mb_24(0), $_mb_24(1)]), "forEach", [$_mb_19((i) => {
      const g = $_mb_58(stage, [root, $_mb_27(i, $_mb_24(1))]);
      const x = $_mb_27($_mb_24(35), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(555))));
      $_mb_58(head, [g, x, $_mb_24(28), $_mb_27(i, $_mb_24(1)), $_mb_58(say, [$_mb_30(i) ? $_mb_19("多副本") : $_mb_19("模型并行"), $_mb_30(i) ? $_mb_19("Replicas") : $_mb_19("Model parallelism")])]);
      $_mb_61(rect, g, $_mb_27(x, $_mb_24(15)), $_mb_24(155), $_mb_24(185), $_mb_24(145));
      $_mb_61(rect, g, $_mb_27(x, $_mb_24(300)), $_mb_24(155), $_mb_24(185), $_mb_24(145));
      if ($_mb_30($_mb_31(!$_mb_30(i)))) {
        $_mb_58(rect, [g, $_mb_27(x, $_mb_24(45)), $_mb_24(113), $_mb_24(125), $_mb_24(35), $_mb_19("#b8a7dc")]);
        $_mb_58(text, [g, $_mb_27(x, $_mb_24(108)), $_mb_24(137), $_mb_58(say, [$_mb_19("半份模型"), $_mb_19("½ MODEL")]), $_mb_24(17), $_mb_32($_mb_17, "model"), $_mb_19("middle"), $_mb_24(650)]);
        $_mb_58(rect, [g, $_mb_27(x, $_mb_24(330)), $_mb_24(113), $_mb_24(125), $_mb_24(35), $_mb_19("#8f7dbb")]);
        $_mb_58(text, [g, $_mb_27(x, $_mb_24(393)), $_mb_24(137), $_mb_58(say, [$_mb_19("半份模型"), $_mb_19("½ MODEL")]), $_mb_24(17), $_mb_19("#fff"), $_mb_19("middle"), $_mb_24(650)]);
        $_mb_58(arrow, [g, $_mb_27(x, $_mb_24(213)), $_mb_24(227), $_mb_27(x, $_mb_24(285)), $_mb_24(227)]);
        $_mb_58(text, [g, $_mb_27(x, $_mb_24(250)), $_mb_24(367), $_mb_58(say, [$_mb_19("一个模型，设备间交换数据"), $_mb_19("One model, devices exchange data")]), $_mb_24(22), $_mb_32($_mb_17, "ink"), $_mb_19("middle")]);
      } else {
        $_mb_26($_mb_23([$_mb_24(0), $_mb_24(1)]), "forEach", [$_mb_19((k) => {
          $_mb_58(text, [g, $_mb_27($_mb_27(x, $_mb_24(105)), $_mb_22($_mb_25(k) * $_mb_25($_mb_24(285)))), $_mb_24(71), $_mb_58(say, [$_mb_19(`请求 ${$_mb_52($_mb_33($_mb_19("AB"), k))}`), $_mb_19(`Request ${$_mb_52($_mb_33($_mb_19("AB"), k))}`)]), $_mb_24(21), $_mb_32($_mb_17, "compute"), $_mb_19("middle")]);
          $_mb_58(arrow, [g, $_mb_27($_mb_27(x, $_mb_24(105)), $_mb_22($_mb_25(k) * $_mb_25($_mb_24(285)))), $_mb_24(80), $_mb_27($_mb_27(x, $_mb_24(105)), $_mb_22($_mb_25(k) * $_mb_25($_mb_24(285)))), $_mb_24(101)]);
          $_mb_58(rect, [g, $_mb_27($_mb_27(x, $_mb_24(35)), $_mb_22($_mb_25(k) * $_mb_25($_mb_24(285)))), $_mb_24(108), $_mb_24(140), $_mb_24(40), $_mb_19("#b7a7d9")]);
          $_mb_58(text, [g, $_mb_27($_mb_27(x, $_mb_24(105)), $_mb_22($_mb_25(k) * $_mb_25($_mb_24(285)))), $_mb_24(136), $_mb_58(say, [$_mb_19("完整模型"), $_mb_19("FULL MODEL")]), $_mb_24(19), $_mb_32($_mb_17, "model"), $_mb_19("middle"), $_mb_24(650)]);
          return $_mb_50();
        })]);
        $_mb_58(text, [g, $_mb_27(x, $_mb_24(250)), $_mb_24(367), $_mb_58(say, [$_mb_19("两份实例，各接一个请求"), $_mb_19("Two instances, separate requests")]), $_mb_24(22), $_mb_32($_mb_17, "ink"), $_mb_19("middle")]);
      }
      return $_mb_50();
    })]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("token-interval-arithmetic")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(text, [a, $_mb_24(28), $_mb_24(28), $_mb_58(say, [$_mb_19("先数 3 个 Token：只有 2 个间隔"), $_mb_19("First count three tokens: only two gaps")]), $_mb_24(24), $_mb_32($_mb_17, "ink"), $_mb_19("start"), $_mb_24(650)]);
    $_mb_26($_mb_23([$_mb_24(0), $_mb_24(1), $_mb_24(2)]), "forEach", [$_mb_19((i) => {
      $_mb_58(circle, [a, $_mb_27($_mb_24(90), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(220)))), $_mb_24(81), $_mb_24(17), $_mb_30(i) ? $_mb_32($_mb_17, "compute") : $_mb_32($_mb_17, "data")]);
      $_mb_58(text, [a, $_mb_27($_mb_24(90), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(220)))), $_mb_24(123), $_mb_58($_mb_28("String"), [$_mb_27(i, $_mb_24(1))]), $_mb_24(20), $_mb_32($_mb_17, "ink"), $_mb_19("middle")]);
      if ($_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_24(2))))) {
        $_mb_58(path, [a, $_mb_19(`M${$_mb_52($_mb_27($_mb_24(116), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(220)))))} 81 h168`), $_mb_32($_mb_17, "line"), $_mb_24(2)]);
        $_mb_58(text, [a, $_mb_27($_mb_24(200), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(220)))), $_mb_24(65), $_mb_19("20 ms"), $_mb_24(21), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
      }
      return $_mb_50();
    })]);
    $_mb_58(text, [a, $_mb_24(680), $_mb_24(85), $_mb_19("20 ms = 0.020 s"), $_mb_24(28), $_mb_32($_mb_17, "model")]);
    let _tmp = $_mb_24(0);
    while (true) {
      const i = _tmp;
      if ($_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_24(101))))) {
        $_mb_58(rect, [a, $_mb_27($_mb_24(35), $_mb_22($_mb_25(i) * $_mb_25($_mb_22(9.8)))), $_mb_24(164), $_mb_24(4), $_mb_24(35), $_mb_30(i) ? $_mb_19("#7faec0") : $_mb_32($_mb_17, "data"), $_mb_19("none"), $_mb_24(1)]);
        if ($_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_24(100))))) {
          $_mb_58(path, [a, $_mb_19(`M${$_mb_52($_mb_27($_mb_24(40), $_mb_22($_mb_25(i) * $_mb_25($_mb_22(9.8)))))} 209 h4.8`), $_mb_32($_mb_17, "line"), $_mb_24(1)]);
        }
        _tmp = $_mb_22($_mb_25(i) + 1);
        continue;
      } else {
        break;
      }
    }
    $_mb_58(text, [a, $_mb_24(40), $_mb_24(252), $_mb_58(say, [$_mb_19("101 个 Token → 100 个间隔"), $_mb_19("101 tokens → 100 gaps")]), $_mb_24(31), $_mb_32($_mb_17, "ink"), $_mb_19("start"), $_mb_24(650)]);
    $_mb_58(text, [a, $_mb_24(620), $_mb_24(252), $_mb_19("100 × 0.020 s = 2 s"), $_mb_24(28), $_mb_32($_mb_17, "model")]);
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_58(path, [b, $_mb_19("M40 281 H1060"), $_mb_32($_mb_17, "line"), $_mb_24(1)]);
    $_mb_58(text, [b, $_mb_24(40), $_mb_24(321), $_mb_58(say, [$_mb_19("只算首个之后"), $_mb_19("After the first token only")]), $_mb_24(22), $_mb_32($_mb_17, "compute")]);
    $_mb_58(text, [b, $_mb_24(40), $_mb_24(377), $_mb_19("100 ÷ 2 = 50 Token/s"), $_mb_24(34), $_mb_32($_mb_17, "compute"), $_mb_19("start"), $_mb_24(700)]);
    $_mb_58(text, [b, $_mb_24(570), $_mb_24(321), $_mb_58(say, [$_mb_19("全程包括首个之前的 0.8 秒"), $_mb_19("Whole request, including 0.8 s initial wait")]), $_mb_24(21), $_mb_32($_mb_17, "output")]);
    $_mb_58(text, [b, $_mb_24(570), $_mb_24(377), $_mb_19("101 ÷ 2.8 ≈ 36 Token/s"), $_mb_24(32), $_mb_32($_mb_17, "output"), $_mb_19("start"), $_mb_24(650)]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("diffusion-steps")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(text, [a, $_mb_24(20), $_mb_24(27), $_mb_58(say, [$_mb_19("文字条件：街边咖啡店，绿色遮阳篷。"), $_mb_19("Text condition: a street-side café with a green awning.")]), $_mb_24(23), $_mb_32($_mb_17, "model"), $_mb_19("start"), $_mb_24(600)]);
    $_mb_58(rect, [a, $_mb_24(20), $_mb_24(90), $_mb_24(210), $_mb_24(210), $_mb_19("#dfe7eb"), $_mb_19("#c5d1df"), $_mb_24(4)]);
    let _tmp = $_mb_24(0);
    while (true) {
      const r = _tmp;
      if ($_mb_30($_mb_31($_mb_25(r) < $_mb_25($_mb_24(6))))) {
        let _tmp$2 = $_mb_24(0);
        while (true) {
          const k = _tmp$2;
          if ($_mb_30($_mb_31($_mb_25(k) < $_mb_25($_mb_24(6))))) {
            const v_value = $_mb_30($_mb_57($_mb_31($_mb_53(r, $_mb_24(2))), () => $_mb_31($_mb_53(k, $_mb_24(2))))) ? $_mb_24(153) : $_mb_22($_mb_38($_mb_25($_mb_22($_mb_25($_mb_27($_mb_27($_mb_22($_mb_25(r) * $_mb_25($_mb_24(73))), $_mb_22($_mb_25(k) * $_mb_25($_mb_24(137)))), $_mb_24(19))) * $_mb_25($_mb_24(41)))), $_mb_25($_mb_24(251))));
            $_mb_58(rect, [a, $_mb_27($_mb_24(23), $_mb_22($_mb_25(k) * $_mb_25($_mb_24(34)))), $_mb_27($_mb_24(93), $_mb_22($_mb_25(r) * $_mb_25($_mb_24(34)))), $_mb_24(32), $_mb_24(32), $_mb_19(`rgb(${$_mb_52(v_value)},${$_mb_52(v_value)},${$_mb_52(v_value)})`), $_mb_30($_mb_57($_mb_31($_mb_53(r, $_mb_24(2))), () => $_mb_31($_mb_53(k, $_mb_24(2))))) ? $_mb_32($_mb_17, "data") : $_mb_19("none"), $_mb_24(1), $_mb_18(new $_mb_0([{ _0: "stroke-width", _1: $_mb_24(3) }], 1))]);
            _tmp$2 = $_mb_22($_mb_25(k) + 1);
            continue;
          } else {
            break;
          }
        }
        _tmp = $_mb_22($_mb_25(r) + 1);
        continue;
      } else {
        break;
      }
    }
    $_mb_58(text, [a, $_mb_24(125), $_mb_24(335), $_mb_58(say, [$_mb_19("当前噪声状态"), $_mb_19("Current noisy state")]), $_mb_24(22), $_mb_32($_mb_17, "ink"), $_mb_19("middle"), $_mb_24(600)]);
    $_mb_58(text, [a, $_mb_24(125), $_mb_24(365), $_mb_58(say, [$_mb_19("黄框一格：0.60"), $_mb_19("Gold-outlined cell: 0.60")]), $_mb_24(19), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_58(rect, [b, $_mb_24(350), $_mb_24(117), $_mb_24(210), $_mb_24(151), $_mb_19("#e6dff3"), $_mb_19("#b9a8d9"), $_mb_24(5)]);
    $_mb_58(text, [b, $_mb_24(455), $_mb_24(153), $_mb_58(say, [$_mb_19("训练好的模型"), $_mb_19("Trained model")]), $_mb_24(24), $_mb_32($_mb_17, "model"), $_mb_19("middle"), $_mb_24(650)]);
    $_mb_58(text, [b, $_mb_24(455), $_mb_24(195), $_mb_58(say, [$_mb_19("预测当前更新"), $_mb_19("Predict an update")]), $_mb_24(22), $_mb_32($_mb_17, "ink"), $_mb_19("middle")]);
    $_mb_58(text, [b, $_mb_24(455), $_mb_24(238), $_mb_58(say, [$_mb_19("示例：调整 −0.20"), $_mb_19("Toy update: −0.20")]), $_mb_24(20), $_mb_32($_mb_17, "model"), $_mb_19("middle")]);
    $_mb_58(text, [b, $_mb_24(455), $_mb_24(306), $_mb_58(say, [$_mb_19("训练：图像加噪 → 学更新"), $_mb_19("Train: add noise → learn updates")]), $_mb_24(18), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
    $_mb_58(arrow, [b, $_mb_24(245), $_mb_24(190), $_mb_24(335), $_mb_24(190)]);
    $_mb_58(path, [b, $_mb_19("M455 44 V100"), $_mb_32($_mb_17, "model"), $_mb_24(2)]);
    $_mb_58(text, [b, $_mb_24(585), $_mb_24(75), $_mb_58(say, [$_mb_19("当前第几步"), $_mb_19("Current step")]), $_mb_24(20), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
    $_mb_58(path, [b, $_mb_19("M585 82 L535 110"), $_mb_32($_mb_17, "line"), $_mb_24(2)]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_58(rect, [d, $_mb_24(650), $_mb_24(106), $_mb_24(170), $_mb_24(170), $_mb_19("#dfe7eb"), $_mb_19("#c5d1df"), $_mb_24(4)]);
    const tracked = new $_mb_13($_mb_50());
    let _tmp$2 = $_mb_24(0);
    while (true) {
      const r = _tmp$2;
      if ($_mb_30($_mb_31($_mb_25(r) < $_mb_25($_mb_24(6))))) {
        let _tmp$3 = $_mb_24(0);
        while (true) {
          const k = _tmp$3;
          if ($_mb_30($_mb_31($_mb_25(k) < $_mb_25($_mb_24(6))))) {
            const square = $_mb_58(rect, [d, $_mb_27($_mb_24(656), $_mb_22($_mb_25(k) * $_mb_25($_mb_24(27)))), $_mb_27($_mb_24(112), $_mb_22($_mb_25(r) * $_mb_25($_mb_24(27)))), $_mb_24(24), $_mb_24(24), $_mb_33($_mb_23([$_mb_19("#b2c9cf"), $_mb_19("#94b4bf"), $_mb_19("#dac7a8"), $_mb_19("#9ebdaa")]), $_mb_22($_mb_38($_mb_25($_mb_27($_mb_22($_mb_25(r) * $_mb_25($_mb_24(3))), $_mb_22($_mb_25(k) * $_mb_25($_mb_24(5))))), $_mb_25($_mb_24(4))))), $_mb_30($_mb_57($_mb_31($_mb_53(r, $_mb_24(2))), () => $_mb_31($_mb_53(k, $_mb_24(2))))) ? $_mb_32($_mb_17, "data") : $_mb_19("none"), $_mb_24(1), $_mb_18(new $_mb_0([{ _0: "stroke-width", _1: $_mb_24(3) }], 1))]);
            if ($_mb_30($_mb_57($_mb_31($_mb_53(r, $_mb_24(2))), () => $_mb_31($_mb_53(k, $_mb_24(2)))))) {
              tracked.val = square;
              tracked.val;
            }
            _tmp$3 = $_mb_22($_mb_25(k) + 1);
            continue;
          } else {
            break;
          }
        }
        _tmp$2 = $_mb_22($_mb_25(r) + 1);
        continue;
      } else {
        break;
      }
    }
    $_mb_58(arrow, [d, $_mb_24(575), $_mb_24(190), $_mb_24(635), $_mb_24(190)]);
    $_mb_58(text, [d, $_mb_24(735), $_mb_24(310), $_mb_58(say, [$_mb_19("更新后的数值状态"), $_mb_19("Updated numerical state")]), $_mb_24(21), $_mb_32($_mb_17, "ink"), $_mb_19("middle"), $_mb_24(600)]);
    const cell = $_mb_58(text, [d, $_mb_24(735), $_mb_24(345), $_mb_19("0.60 − 0.20 = 0.40"), $_mb_24(22), $_mb_32($_mb_17, "output"), $_mb_19("middle")]);
    $_mb_58(path, [d, $_mb_19("M735 358 V397 H125 V378"), $_mb_32($_mb_17, "output"), $_mb_24(2)]);
    $_mb_58(text, [d, $_mb_24(420), $_mb_24(389), $_mb_58(say, [$_mb_19("新状态送回同一个模型，再做一步。"), $_mb_19("Feed the new state into the same model again.")]), $_mb_24(21), $_mb_32($_mb_17, "output"), $_mb_19("middle")]);
    const out = $_mb_58(stage, [root, $_mb_24(4)]);
    $_mb_58(arrow, [out, $_mb_24(835), $_mb_24(190), $_mb_24(895), $_mb_24(190)]);
    $_mb_58(text, [out, $_mb_24(865), $_mb_24(140), $_mb_58(say, [$_mb_19("解码"), $_mb_19("Decode")]), $_mb_24(20), $_mb_32($_mb_17, "compute"), $_mb_19("middle")]);
    $_mb_67(_env$5, out, $_mb_24(910), $_mb_24(106), $_mb_24(170), $_mb_24(170));
    $_mb_58(text, [out, $_mb_24(995), $_mb_24(310), $_mb_58(say, [$_mb_19("可显示的像素图像"), $_mb_19("Visible pixel image")]), $_mb_24(20), $_mb_32($_mb_17, "ink"), $_mb_19("middle"), $_mb_24(600)]);
    $_mb_58(text, [out, $_mb_24(995), $_mb_24(345), $_mb_58(say, [$_mb_19("多轮后再转换"), $_mb_19("Convert after iterations")]), $_mb_24(18), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
    $_mb_55(root, "studio", $_mb_18(new $_mb_0([{ _0: "progress", _1: $_mb_19((step, p) => {
      if ($_mb_30($_mb_31($_mb_53(step, $_mb_24(3))))) {
        $_mb_55(cell, "textContent", $_mb_19(`0.60 − ${$_mb_52($_mb_26($_mb_22($_mb_25(p) * $_mb_25($_mb_22(0.2))), "toFixed", [$_mb_24(2)]))} = ${$_mb_52($_mb_26($_mb_22($_mb_25($_mb_22(0.6)) - $_mb_25($_mb_22($_mb_25(p) * $_mb_25($_mb_22(0.2))))), "toFixed", [$_mb_24(2)]))}`));
        const v_value = $_mb_26($_mb_28("Math"), "round", [$_mb_22($_mb_25($_mb_22($_mb_25($_mb_22(0.6)) - $_mb_25($_mb_22($_mb_25(p) * $_mb_25($_mb_22(0.2)))))) * $_mb_25($_mb_24(255)))]);
        $_mb_26(tracked.val, "setAttribute", [$_mb_19("fill"), $_mb_19(`rgb(${$_mb_52(v_value)},${$_mb_52(v_value)},${$_mb_52(v_value)})`)]);
      }
      return $_mb_50();
    }) }], 1)));
    $_mb_26($_mb_32(root, "studio"), "progress", [$_mb_24(3), $_mb_24(1)]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("creative-workflow")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_65(_env$4, a, $_mb_24(20), $_mb_24(65), $_mb_24(220), $_mb_24(270), $_mb_58(say, [$_mb_19("15 秒文稿"), $_mb_19("15-SECOND SCRIPT")]), $_mb_23([$_mb_58(say, [$_mb_19("街边的咖啡店"), $_mb_19("A street-side café")]), $_mb_58(say, [$_mb_19("镜头慢慢推进"), $_mb_19("A slow camera move")]), $_mb_58(say, [$_mb_19("一句简短旁白"), $_mb_19("A short narration")])]), $_mb_50());
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_26($_mb_23([$_mb_24(0), $_mb_24(1), $_mb_24(2)]), "forEach", [$_mb_19((i) => {
      const x = $_mb_27($_mb_24(290), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(200))));
      const picture = $_mb_67(_env$5, b, x, $_mb_24(68), $_mb_24(180), $_mb_24(166));
      $_mb_26(picture, "setAttribute", [$_mb_19("viewBox"), $_mb_19(`${$_mb_52($_mb_22($_mb_25(i) * $_mb_25($_mb_24(9))))} ${$_mb_52($_mb_22($_mb_25(i) * $_mb_25($_mb_24(6))))} ${$_mb_52($_mb_22($_mb_25($_mb_24(240)) - $_mb_25($_mb_22($_mb_25(i) * $_mb_25($_mb_24(18))))))} ${$_mb_52($_mb_22($_mb_25($_mb_24(210)) - $_mb_25($_mb_22($_mb_25(i) * $_mb_25($_mb_24(16))))))}`)]);
      $_mb_58(text, [b, $_mb_27(x, $_mb_24(90)), $_mb_24(251), $_mb_19(`00:${$_mb_52($_mb_26($_mb_58($_mb_28("String"), [$_mb_22($_mb_25(i) * $_mb_25($_mb_24(5)))]), "padStart", [$_mb_24(2), $_mb_19("0")]))}`), $_mb_24(18), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
      return $_mb_50();
    })]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_66(rect, d, $_mb_24(300), $_mb_24(314), $_mb_24(570), $_mb_24(50), $_mb_32($_mb_17, "model"));
    $_mb_58(text, [d, $_mb_24(910), $_mb_24(324), $_mb_58(say, [$_mb_19("旁白"), $_mb_19("Narration")]), $_mb_24(22), $_mb_32($_mb_17, "model")]);
    const out = $_mb_58(stage, [root, $_mb_24(4)]);
    $_mb_58(rect, [out, $_mb_24(290), $_mb_24(365), $_mb_24(705), $_mb_24(30), $_mb_19("#cadce6")]);
    $_mb_58(path, [out, $_mb_19("M305 355 V405 M620 355 V405 M985 355 V405"), $_mb_32($_mb_17, "ink"), $_mb_24(2)]);
    $_mb_58(text, [out, $_mb_24(1020), $_mb_24(391), $_mb_58(say, [$_mb_19("导出"), $_mb_19("Export")]), $_mb_24(21), $_mb_32($_mb_17, "output")]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("industry-value-map")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(head, [a, $_mb_24(20), $_mb_24(30), $_mb_24(1), $_mb_58(say, [$_mb_19("硬件与设施"), $_mb_19("Hardware / facilities")])]);
    $_mb_61(rect, a, $_mb_24(45), $_mb_24(95), $_mb_24(200), $_mb_24(145));
    $_mb_63(_env$2, a, $_mb_24(62), $_mb_24(282), $_mb_24(135), $_mb_24(95), $_mb_19("COMPUTE"));
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_58(head, [b, $_mb_24(420), $_mb_24(30), $_mb_24(2), $_mb_58(say, [$_mb_19("模型与服务"), $_mb_19("Models / services")])]);
    $_mb_62(_env, b, $_mb_24(455), $_mb_24(90), $_mb_24(200), $_mb_24(120), $_mb_50());
    $_mb_58(arrow, [b, $_mb_24(260), $_mb_24(165), $_mb_24(428), $_mb_24(165)]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    $_mb_64(_env$3, d, $_mb_24(420), $_mb_24(282), $_mb_24(315), $_mb_24(103), $_mb_19("ENGINES / TOOLS"), $_mb_31(true));
    $_mb_58(text, [d, $_mb_24(440), $_mb_24(351), $_mb_19("engine · API · harness"), $_mb_24(22), $_mb_19("#cbbde5")]);
    const out = $_mb_58(stage, [root, $_mb_24(4)]);
    $_mb_58(head, [out, $_mb_24(855), $_mb_24(30), $_mb_24(4), $_mb_58(say, [$_mb_19("应用"), $_mb_19("Applications")])]);
    $_mb_64(_env$3, out, $_mb_24(825), $_mb_24(128), $_mb_24(255), $_mb_24(194), $_mb_19("DOMAIN WORK"), $_mb_50());
    $_mb_58(text, [out, $_mb_24(847), $_mb_24(201), $_mb_58(say, [$_mb_19("代码 · 内容 · 科研"), $_mb_19("Code · content · science")]), $_mb_24(18)]);
    $_mb_58(text, [out, $_mb_24(847), $_mb_24(250), $_mb_58(say, [$_mb_19("连接到实际工作"), $_mb_19("Connect to real work")]), $_mb_24(20), $_mb_32($_mb_17, "output")]);
    $_mb_58(arrow, [out, $_mb_24(738), $_mb_24(169), $_mb_24(810), $_mb_24(169)]);
    $_mb_58(arrow, [out, $_mb_24(752), $_mb_24(330), $_mb_24(812), $_mb_24(291)]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("api-vs-selfhosting")]), "includes", [scene])))) {
    $_mb_26($_mb_23([$_mb_24(0), $_mb_24(1)]), "forEach", [$_mb_19((i) => {
      const g = $_mb_58(stage, [root, $_mb_27(i, $_mb_24(1))]);
      const y = $_mb_27($_mb_24(35), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(200))));
      $_mb_58(head, [g, $_mb_24(25), $_mb_27(y, $_mb_24(22)), $_mb_27(i, $_mb_24(1)), $_mb_58(say, [$_mb_30(i) ? $_mb_19("自行运行") : $_mb_19("调用模型 API"), $_mb_30(i) ? $_mb_19("Operate the model") : $_mb_19("Call a model API")])]);
      $_mb_64(_env$3, g, $_mb_24(30), $_mb_27(y, $_mb_24(48)), $_mb_24(210), $_mb_24(115), $_mb_19("APPLICATION"), $_mb_50());
      $_mb_58(text, [g, $_mb_24(46), $_mb_27(y, $_mb_24(119)), $_mb_58(say, [$_mb_19("发送请求"), $_mb_19("Send request")]), $_mb_24(22)]);
      $_mb_58(arrow, [g, $_mb_24(256), $_mb_27(y, $_mb_24(105)), $_mb_24(403), $_mb_27(y, $_mb_24(105))]);
      if ($_mb_30(i)) {
        $_mb_58(rect, [g, $_mb_24(425), $_mb_27(y, $_mb_24(53)), $_mb_24(300), $_mb_24(103), $_mb_19("#e5edf6"), $_mb_19("#9aafc4"), $_mb_24(4)]);
        $_mb_58(text, [g, $_mb_24(448), $_mb_27(y, $_mb_24(93)), $_mb_19("Engine + weights"), $_mb_24(25), $_mb_32($_mb_17, "compute")]);
        $_mb_58(text, [g, $_mb_24(448), $_mb_27(y, $_mb_24(127)), $_mb_58(say, [$_mb_19("自己的服务"), $_mb_19("Your model service")]), $_mb_24(20), $_mb_32($_mb_17, "muted")]);
      } else {
        $_mb_58(rect, [g, $_mb_24(425), $_mb_27(y, $_mb_24(53)), $_mb_24(300), $_mb_24(103), $_mb_19("#ece6f7"), $_mb_19("#bdafdc"), $_mb_24(4)]);
        $_mb_58(text, [g, $_mb_24(448), $_mb_27(y, $_mb_24(93)), $_mb_19("Model API"), $_mb_24(27), $_mb_32($_mb_17, "model")]);
        $_mb_58(text, [g, $_mb_24(448), $_mb_27(y, $_mb_24(127)), $_mb_58(say, [$_mb_19("服务方运行模型"), $_mb_19("Provider operates the model")]), $_mb_24(20), $_mb_32($_mb_17, "muted")]);
      }
      $_mb_58(arrow, [g, $_mb_24(742), $_mb_27(y, $_mb_24(105)), $_mb_24(864), $_mb_27(y, $_mb_24(105))]);
      $_mb_61(rect, g, $_mb_24(890), $_mb_27(y, $_mb_24(48)), $_mb_24(170), $_mb_24(115));
      return $_mb_50();
    })]);
    return $_mb_31(true);
  }
  if ($_mb_30($_mb_51($_mb_26($_mb_23([$_mb_19("protein-structure")]), "includes", [scene])))) {
    const a = $_mb_58(stage, [root, $_mb_24(1)]);
    $_mb_58(text, [a, $_mb_24(25), $_mb_24(50), $_mb_58(say, [$_mb_19("氨基酸序列"), $_mb_19("AMINO-ACID SEQUENCE")]), $_mb_24(18), $_mb_32($_mb_17, "muted"), $_mb_19("start"), $_mb_24(650)]);
    $_mb_26($_mb_23([$_mb_19("M"), $_mb_19("A"), $_mb_19("K"), $_mb_19("L"), $_mb_19("V"), $_mb_19("F")]), "forEach", [$_mb_19((letter, i) => {
      $_mb_58(rect, [a, $_mb_27($_mb_24(25), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(61)))), $_mb_24(94), $_mb_24(49), $_mb_24(62), $_mb_33($_mb_23([$_mb_19("#e5d9f5"), $_mb_19("#f4e4be"), $_mb_19("#d7e9e5")]), $_mb_22($_mb_38($_mb_25(i), $_mb_25($_mb_24(3))))), $_mb_19("none"), $_mb_24(5)]);
      $_mb_58(text, [a, $_mb_27($_mb_24(49), $_mb_22($_mb_25(i) * $_mb_25($_mb_24(61)))), $_mb_24(136), letter, $_mb_24(29), $_mb_32($_mb_17, "ink"), $_mb_19("middle"), $_mb_24(650)]);
      return $_mb_50();
    })]);
    const b = $_mb_58(stage, [root, $_mb_24(2)]);
    $_mb_58(text, [b, $_mb_24(210), $_mb_24(266), $_mb_19("AlphaFold"), $_mb_24(35), $_mb_32($_mb_17, "model"), $_mb_19("middle"), $_mb_24(650)]);
    $_mb_58(arrow, [b, $_mb_24(400), $_mb_24(215), $_mb_24(523), $_mb_24(215)]);
    const d = $_mb_58(stage, [root, $_mb_24(3)]);
    const points = $_mb_23([]);
    let _tmp = $_mb_24(0);
    while (true) {
      const i = _tmp;
      if ($_mb_30($_mb_31($_mb_25(i) < $_mb_25($_mb_24(180))))) {
        const t = $_mb_22($_mb_25($_mb_22($_mb_25($_mb_22($_mb_25(i) / $_mb_25($_mb_24(179)))) * $_mb_25($_mb_32($_mb_28("Math"), "PI")))) * $_mb_25($_mb_24(5)));
        const x = $_mb_27($_mb_27($_mb_24(785), $_mb_22($_mb_25($_mb_26($_mb_28("Math"), "cos", [t])) * $_mb_25($_mb_22($_mb_25($_mb_24(132)) - $_mb_25($_mb_22($_mb_25($_mb_24(45)) * $_mb_25($_mb_26($_mb_28("Math"), "sin", [$_mb_22($_mb_25(t) * $_mb_25($_mb_22(0.4)))])))))))), $_mb_22($_mb_25($_mb_26($_mb_28("Math"), "sin", [$_mb_22($_mb_25(t) * $_mb_25($_mb_22(0.5)))])) * $_mb_25($_mb_24(45))));
        const y = $_mb_27($_mb_27($_mb_24(202), $_mb_22($_mb_25($_mb_26($_mb_28("Math"), "sin", [t])) * $_mb_25($_mb_24(96)))), $_mb_22($_mb_25($_mb_26($_mb_28("Math"), "cos", [$_mb_22($_mb_25(t) * $_mb_25($_mb_22(0.5)))])) * $_mb_25($_mb_24(38))));
        $_mb_26(points, "push", [$_mb_19(`${$_mb_52($_mb_30(i) ? $_mb_19("L") : $_mb_19("M"))}${$_mb_52($_mb_26(x, "toFixed", [$_mb_24(1)]))} ${$_mb_52($_mb_26(y, "toFixed", [$_mb_24(1)]))}`)]);
        _tmp = $_mb_22($_mb_25(i) + 1);
        continue;
      } else {
        break;
      }
    }
    $_mb_58(path, [d, $_mb_26(points, "join", [$_mb_19(" ")]), $_mb_32($_mb_17, "model"), $_mb_24(8), $_mb_19("none"), $_mb_18(new $_mb_0([{ _0: "class", _1: $_mb_19("st-protein") }, { _0: "pathLength", _1: $_mb_24(100) }], 2))]);
    $_mb_58(text, [d, $_mb_24(790), $_mb_24(358), $_mb_58(say, [$_mb_19("同一条链，在空间中排列"), $_mb_19("The same chain, arranged in space")]), $_mb_24(24), $_mb_32($_mb_17, "ink"), $_mb_19("middle"), $_mb_24(600)]);
    $_mb_58(text, [d, $_mb_24(790), $_mb_24(396), $_mb_58(say, [$_mb_19("曲线示意形状；不是折叠过程动画。"), $_mb_19("A shape illustration, not a folding simulation.")]), $_mb_24(20), $_mb_32($_mb_17, "muted"), $_mb_19("middle")]);
    return $_mb_31(true);
  }
  $_mb_26($_mb_32(root, "classList"), "remove", [$_mb_19("studio-svg")]);
  return $_mb_31(false);
}
function $_mb_70(diagram, locale, advance, arg_3) {
  const before = $_mb_21(arg_3, () => $_mb_19(() => $_mb_50()));
  const study = $_mb_32(diagram, "studio");
  if ($_mb_30($_mb_31(!$_mb_30($_mb_32(study, "kind"))))) {
    return $_mb_16;
  }
  const en = $_mb_31($_mb_53(locale, $_mb_19("en")));
  const root = $_mb_26($_mb_28("document"), "createElement", [$_mb_19("span")]);
  $_mb_55(root, "className", $_mb_19("studio-controls"));
  const button = $_mb_19((label, run) => {
    const b = $_mb_26($_mb_28("document"), "createElement", [$_mb_19("button")]);
    $_mb_55(b, "type", $_mb_19("button"));
    $_mb_55(b, "textContent", label);
    $_mb_26(b, "addEventListener", [$_mb_19("click"), $_mb_19(() => {
      $_mb_58(before, []);
      $_mb_58(run, []);
      return $_mb_50();
    })]);
    $_mb_26(root, "append", [b]);
    return $_mb_50();
  });
  if ($_mb_30($_mb_31($_mb_53($_mb_32(study, "kind"), $_mb_19("sampling"))))) {
    const label = $_mb_26($_mb_28("document"), "createElement", [$_mb_19("label")]);
    $_mb_55(label, "textContent", $_mb_30(en) ? $_mb_19("Temperature ") : $_mb_19("温度 "));
    const input = $_mb_26($_mb_28("document"), "createElement", [$_mb_19("input")]);
    $_mb_55(input, "type", $_mb_19("range"));
    $_mb_55(input, "min", $_mb_19("0.5"));
    $_mb_55(input, "max", $_mb_19("2"));
    $_mb_55(input, "step", $_mb_19("0.1"));
    $_mb_55(input, "value", $_mb_19("1"));
    $_mb_26(input, "setAttribute", [$_mb_19("aria-label"), $_mb_30(en) ? $_mb_19("Temperature") : $_mb_19("温度")]);
    const number = $_mb_26($_mb_28("document"), "createElement", [$_mb_19("output")]);
    $_mb_55(number, "textContent", $_mb_19("1.0"));
    $_mb_26(input, "addEventListener", [$_mb_19("input"), $_mb_19(() => {
      $_mb_58(before, []);
      $_mb_55(number, "textContent", $_mb_26($_mb_58($_mb_28("Number"), [$_mb_32(input, "value")]), "toFixed", [$_mb_24(1)]));
      $_mb_26(study, "temperature", [$_mb_58($_mb_28("Number"), [$_mb_32(input, "value")])]);
      $_mb_58(advance, [$_mb_24(2)]);
      return $_mb_50();
    })]);
    $_mb_26(label, "append", [input, number]);
    $_mb_26(root, "append", [label]);
    $_mb_58(button, [$_mb_30(en) ? $_mb_19("Sample a token") : $_mb_19("抽样一个 Token"), $_mb_19(() => {
      $_mb_26(study, "sample", []);
      $_mb_58(advance, [$_mb_24(3)]);
      return $_mb_50();
    })]);
    $_mb_55(root, "reset", $_mb_19(() => {
      $_mb_55(input, "value", $_mb_19("1"));
      $_mb_55(number, "textContent", $_mb_19("1.0"));
      $_mb_26(study, "temperature", [$_mb_24(1)]);
      return $_mb_50();
    }));
  } else {
    if ($_mb_30($_mb_31($_mb_53($_mb_32(study, "kind"), $_mb_19("training"))))) {
      $_mb_58(button, [$_mb_30(en) ? $_mb_19("Train one more step") : $_mb_19("再训练一步"), $_mb_19(() => {
        $_mb_26(study, "train", []);
        $_mb_58(advance, [$_mb_24(3)]);
        return $_mb_50();
      })]);
      $_mb_55(root, "reset", $_mb_19(() => $_mb_26(study, "reset", [])));
    } else {
      if ($_mb_30($_mb_31($_mb_53($_mb_32(study, "kind"), $_mb_19("code"))))) {
        $_mb_58(button, [$_mb_30(en) ? $_mb_19("Run the example") : $_mb_19("运行这段示例"), $_mb_19(() => {
          $_mb_26(study, "run", []);
          $_mb_58(advance, [$_mb_24(2)]);
          return $_mb_50();
        })]);
      } else {
        if ($_mb_30($_mb_31($_mb_53($_mb_32(study, "kind"), $_mb_19("attention"))))) {
          $_mb_58(button, [$_mb_30(en) ? $_mb_19("Swap the weights") : $_mb_19("交换权重"), $_mb_19(() => {
            $_mb_26(study, "toggle", []);
            $_mb_58(advance, [$_mb_24(3)]);
            return $_mb_50();
          })]);
          $_mb_55(root, "reset", $_mb_19(() => $_mb_26(study, "reset", [])));
        } else {
          if ($_mb_30($_mb_31($_mb_53($_mb_32(study, "kind"), $_mb_19("weather"))))) {
            const label = $_mb_26($_mb_28("document"), "createElement", [$_mb_19("label")]);
            $_mb_55(label, "textContent", $_mb_30(en) ? $_mb_19("Tool result ") : $_mb_19("工具结果 "));
            const select = $_mb_26($_mb_28("document"), "createElement", [$_mb_19("select")]);
            $_mb_26(select, "setAttribute", [$_mb_19("aria-label"), $_mb_30(en) ? $_mb_19("Weather result") : $_mb_19("天气结果")]);
            $_mb_26($_mb_23([$_mb_23([$_mb_19("rain"), $_mb_30(en) ? $_mb_19("Rain") : $_mb_19("下雨")]), $_mb_23([$_mb_19("clear"), $_mb_30(en) ? $_mb_19("Clear") : $_mb_19("晴天")])]), "forEach", [$_mb_19((arg_0) => {
              const v_value = $_mb_32(arg_0, "0");
              const t = $_mb_32(arg_0, "1");
              const o = $_mb_26($_mb_28("document"), "createElement", [$_mb_19("option")]);
              $_mb_55(o, "value", v_value);
              $_mb_55(o, "textContent", t);
              $_mb_26(select, "append", [o]);
              return $_mb_50();
            })]);
            $_mb_26(select, "addEventListener", [$_mb_19("change"), $_mb_19(() => {
              $_mb_58(before, []);
              $_mb_26(study, "set", [$_mb_31($_mb_53($_mb_32(select, "value"), $_mb_19("rain")))]);
              $_mb_58(advance, [$_mb_24(4)]);
              return $_mb_50();
            })]);
            $_mb_26(label, "append", [select]);
            $_mb_26(root, "append", [label]);
            $_mb_55(root, "reset", $_mb_19(() => {
              $_mb_55(select, "value", $_mb_19("rain"));
              $_mb_26(study, "reset", []);
              return $_mb_50();
            }));
          } else {
            if ($_mb_30($_mb_31($_mb_53($_mb_32(study, "kind"), $_mb_19("batching"))))) {
              const count = $_mb_26($_mb_28("document"), "createElement", [$_mb_19("output")]);
              $_mb_26(count, "setAttribute", [$_mb_19("aria-live"), $_mb_19("polite")]);
              $_mb_55(study, "onRound", $_mb_19((tick) => {
                $_mb_55(count, "textContent", $_mb_30(en) ? $_mb_19(`Round ${$_mb_52(tick)} / 7`) : $_mb_19(`第 ${$_mb_52(tick)} / 7 轮`));
                return $_mb_50();
              }));
              $_mb_26(study, "onRound", [$_mb_24(0)]);
              $_mb_58(button, [$_mb_30(en) ? $_mb_19("Compute one round") : $_mb_19("计算一轮"), $_mb_19(() => {
                const tick = $_mb_26(study, "next", []);
                $_mb_58(advance, [$_mb_30($_mb_31($_mb_25(tick) >= $_mb_25($_mb_24(7)))) ? $_mb_24(3) : $_mb_24(2)]);
                return $_mb_50();
              })]);
              $_mb_26(root, "append", [count]);
              $_mb_55(root, "reset", $_mb_19(() => $_mb_26(study, "reset", [])));
            }
          }
        }
      }
    }
  }
  return root;
}
function $_mb_71() {
  return $_mb_18(new $_mb_0([{ _0: "render", _1: $_mb_19($_mb_69) }, { _0: "controls", _1: $_mb_19($_mb_70) }, { _0: "probabilities", _1: $_mb_36 }, { _0: "choose", _1: $_mb_29 }, { _0: "trainingStep", _1: $_mb_20 }, { _0: "sortExample", _1: $_mb_35 }, { _0: "scheduling", _1: $_mb_19($_mb_60) }, { _0: "weekendChoice", _1: $_mb_34 }, { _0: "weightedMix", _1: $_mb_37 }], 9));
}
const api = $_mb_71();
if (typeof window !== "undefined") window.LunaStudio = api;
if (typeof module !== "undefined") module.exports = api;
})();
