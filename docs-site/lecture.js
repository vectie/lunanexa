// Generated from docs-site/src/lecture by moon run docs-site/build.mbtx
(() => {
function $_mb_0(param0, param1, param2, param3) {
  this.coro_id = param0;
  this.curr_coro = param1;
  this.run_later = param2;
  this.all_coros = param3;
}
function $_mb_1(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function $_mb_2(param0, param1) {
  this.marker = param0;
  this.canvas = param1;
}
function $_mb_3(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function $_mb_4(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function $oob() {
  throw new Error("Index out of bounds");
}
class $PanicError extends Error {}
function $panic(message) {
  throw new $PanicError(message);
}
function $_mb_5(param0) {
  this.val = param0;
}
var $_mb_6 = () => {
  const cryptoObj = globalThis.crypto;
  if (cryptoObj != null && typeof cryptoObj.getRandomValues === "function") {
    try {
      const array = new Uint32Array(1);
      cryptoObj.getRandomValues(array);
      return array[0] | 0; // Convert to signed 32
    } catch (_) {
      // The host refuses Web Crypto here, e.g. Workers at module load
    }
  }
  return Math.floor(Math.random() * 0x100000000) | 0; // Fallback to Math.random
};
function _M0TPB6Hasher(param0) {
  this.acc = param0;
}
function $_mb_7(param0, param1, param2) {
  this.str = param0;
  this.start = param1;
  this.end = param2;
}
var $_mb_8 = (x, radix) => {
  return x.toString(radix);
};
function $_mb_9(param0) {
  this._0 = param0;
}
$_mb_9.prototype.$tag = 0;
function $_mb_10(param0) {
  this._0 = param0;
}
$_mb_10.prototype.$tag = 1;
function $_mb_11() {}
$_mb_11.prototype.$tag = 3;
var $_mb_12 = new $_mb_11();
function $_mb_13(param0) {
  this._0 = param0;
}
$_mb_13.prototype.$tag = 2;
function $_mb_14(param0) {
  this._0 = param0;
}
$_mb_14.prototype.$tag = 1;
function $_mb_15(param0) {
  this._0 = param0;
}
$_mb_15.prototype.$tag = 0;
function $_mb_16(param0, param1) {
  this.f = param0;
  this.size_hint = param1;
}
function $_mb_17(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
var $_mb_18 = (a, b) => (a % b);
function $_mb_19(param0, param1, param2) {
  this.buf = param0;
  this.len = param1;
  this.head = param2;
}
function $make_array_len_and_init(a, b) {
  const arr = new Array(a);
  arr.fill(b);
  return arr;
}
function $_mb_20(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function $_mb_21(param0, param1, param2, param3, param4) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
}
function $_mb_22(param0, param1, param2, param3, param4) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
}
function $_mb_23(param0) {
  this.val = param0;
}
function _M0TPB8MutLocalGiE(param0) {
  this.val = param0;
}
function $_mb_24() {}
$_mb_24.prototype.$tag = 0;
var $_mb_25 = new $_mb_24();
function $_mb_26(param0) {
  this._0 = param0;
}
$_mb_26.prototype.$tag = 1;
function $_mb_27() {}
$_mb_27.prototype.$tag = 2;
var $_mb_28 = new $_mb_27();
function $_mb_29() {}
$_mb_29.prototype.$tag = 3;
var $_mb_30 = new $_mb_29();
function $_mb_31(param0) {
  this._0 = param0;
}
$_mb_31.prototype.$tag = 4;
function $_mb_32(param0) {
  this._0 = param0;
}
$_mb_32.prototype.$tag = 0;
function $_mb_33(param0) {
  this._0 = param0;
}
$_mb_33.prototype.$tag = 1;
function $_mb_34(param0) {
  this._0 = param0;
}
$_mb_34.prototype.$tag = 0;
function $_mb_35(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_35.prototype.$tag = 0;
function $_mb_36(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_36.prototype.$tag = 1;
function $_mb_37(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_37.prototype.$tag = 2;
function $_mb_38(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_38.prototype.$tag = 3;
function $_mb_39(param0, param1, param2, param3, param4, param5, param6) {
  this.coro_id = param0;
  this.state = param1;
  this.shielded = param2;
  this.cancelled = param3;
  this.ready = param4;
  this.downstream = param5;
  this.loc = param6;
}
function $_mb_40(param0) {
  this._0 = param0;
}
$_mb_40.prototype.$tag = 0;
function $_mb_41(param0) {
  this._0 = param0;
}
$_mb_41.prototype.$tag = 1;
function $_mb_42(param0) {
  this._0 = param0;
}
$_mb_42.prototype.$tag = 0;
function $_mb_43(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_43.prototype.$tag = 1;
function $_mb_44(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_44.prototype.$tag = 2;
function $_mb_45(param0) {
  this._0 = param0;
}
$_mb_45.prototype.$tag = 0;
function $_mb_46(param0) {
  this._0 = param0;
}
$_mb_46.prototype.$tag = 1;
function $_mb_47() {}
$_mb_47.prototype.$tag = 0;
var $_mb_48 = new $_mb_47();
function $_mb_49(param0) {
  this._0 = param0;
}
$_mb_49.prototype.$tag = 1;
function $_mb_50(param0) {
  this._0 = param0;
}
$_mb_50.prototype.$tag = 0;
function $_mb_51(param0) {
  this._0 = param0;
}
$_mb_51.prototype.$tag = 1;
var $_mb_52 = (duration, f) => setTimeout(f, duration);
var $_mb_53 = (controller) => controller.abort();
var $_mb_54 = (p, resolve, reject) => p.then(resolve, reject);
function $_mb_55(param0) {
  this._0 = param0;
}
$_mb_55.prototype.$tag = 0;
function $_mb_56(param0) {
  this._0 = param0;
}
$_mb_56.prototype.$tag = 1;
function $_mb_57(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_57.prototype.$tag = 0;
function $_mb_58(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_58.prototype.$tag = 1;
function $_mb_59(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_59.prototype.$tag = 2;
function $_mb_60(param0, param1, param2) {
  this.coro = param0;
  this.ret = param1;
  this.err = param2;
}
var $_mb_61 = (signal) => signal.aborted;
var $_mb_62 = (signal, f) => signal.addEventListener('abort', f, { once: true });
var $_mb_63 = (signal, f) => signal.removeEventListener('abort', f);
var $_mb_64 = () => {
   const err = new Error()
   err.name = 'AbortError'
   return err
 };
var $_mb_65 = (f) => new Promise(f);
function $_mb_66(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_66.prototype.$tag = 0;
function $_mb_67(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_67.prototype.$tag = 1;
function $_mb_68(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_68.prototype.$tag = 2;
function $_mb_69(param0, param1, param2, param3) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
  this._3 = param3;
}
$_mb_69.prototype.$tag = 3;
var $_mb_70 = (v) => v.toString();
var $_mb_71 = (self) => self.toString();
var $_mb_72 = () => globalThis;
var $_mb_73 = (obj, key) => obj[key];
var $_mb_74 = (obj, key, value) => { obj[key] = value };
var $_mb_75 = (self, args) => self(...args);
var $_mb_76 = (self, key, args) => self[key](...args);
var $_mb_77 = (self, args) => new self(...args);
var $_mb_78 = () => new Object();
var $_mb_79 = () => null;
var $_mb_80 = (op, on_ok, on_error) => { try { on_ok(op()); } catch (e) { on_error(e); } };
var $_mb_81 = () => undefined;
function $_mb_82(param0) {
  this.val = param0;
}
function $_mb_83(param0) {
  this._0 = param0;
}
$_mb_83.prototype.$tag = 0;
function $_mb_84(param0) {
  this._0 = param0;
}
$_mb_84.prototype.$tag = 1;
function $_mb_85(param0) {
  this._0 = param0;
}
$_mb_85.prototype.$tag = 0;
function $_mb_86(param0) {
  this._0 = param0;
}
$_mb_86.prototype.$tag = 1;
var $_mb_87 = (value) => Object.is(typeof value, 'boolean');
var $_mb_88 = (n) => Object.is(n, null);
var $_mb_89 = (n) => Object.is(n, undefined);
var $_mb_90 = (n) => Object.is(typeof n, "number");
var $_mb_91 = (n) => Object.is(typeof n, "string");
var $_mb_92 = (n) => Object.is(typeof n, "symbol");
var $_mb_93 = (self) => self.cause;
function $_mb_94() {}
$_mb_94.prototype.$tag = 0;
var $_mb_95 = new $_mb_94();
function $_mb_96(param0) {
  this._0 = param0;
}
$_mb_96.prototype.$tag = 1;
function $_mb_97() {}
$_mb_97.prototype.$tag = 0;
var $_mb_98 = new $_mb_97();
function $_mb_99(param0) {
  this._0 = param0;
}
$_mb_99.prototype.$tag = 1;
function $_mb_100(param0) {
  this.val = param0;
}
function $_mb_101(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9, param10) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
  this._3 = param3;
  this._4 = param4;
  this._5 = param5;
  this._6 = param6;
  this._7 = param7;
  this._8 = param8;
  this._9 = param9;
  this._10 = param10;
}
$_mb_101.prototype.$tag = 0;
function $_mb_102(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9, param10) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
  this._3 = param3;
  this._4 = param4;
  this._5 = param5;
  this._6 = param6;
  this._7 = param7;
  this._8 = param8;
  this._9 = param9;
  this._10 = param10;
}
$_mb_102.prototype.$tag = 1;
function $_mb_103(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9, param10, param11, param12) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
  this._3 = param3;
  this._4 = param4;
  this._5 = param5;
  this._6 = param6;
  this._7 = param7;
  this._8 = param8;
  this._9 = param9;
  this._10 = param10;
  this._11 = param11;
  this._12 = param12;
}
$_mb_103.prototype.$tag = 2;
var $_mb_104 = { method_0: $_mb_105, method_1: $_mb_106 };
var $_mb_107 = { method_0: $_mb_108, method_1: $_mb_109, method_2: $_mb_110, method_3: $_mb_111, method_4: $_mb_112, method_5: $_mb_113 };
function $_mb_114(_e) {
  return $_mb_115[_e.$tag]._0;
}
function $_mb_116(_e) {
  const _f = $_mb_115[_e.$tag]._1;
  return _f(_e);
}
var $_mb_117 = { _0: "", _1: $_mb_118 };
var $_mb_119 = { _0: "", _1: $_mb_120 };
var $_mb_121 = { _0: "", _1: $_mb_122 };
var $_mb_123 = { _0: "moonbitlang/core/builtin.Cancelled.Cancelled", _1: $_mb_114 };
var $_mb_115 = [$_mb_117, $_mb_119, $_mb_121, $_mb_123];
var $_mb_124 = 0;
var $_mb_125 = 0;
var $_mb_126 = 0;
var $_mb_127 = $_mb_72();
const _p = $_mb_128();
var $_mb_129 = _p;
var $_mb_130 = $_mb_131($_mb_132($_mb_133($_mb_134($_mb_135($_mb_136("document"))), $_mb_134("undefined")))) ? $_mb_129 : $_mb_137($_mb_137($_mb_136("document"), "currentScript"), "src");
var $_mb_138 = $_mb_131($_mb_130) ? $_mb_139("URL", [$_mb_130]) : $_mb_129;
var $_mb_140 = $_mb_131($_mb_141($_mb_141($_mb_138, () => $_mb_132($_mb_133($_mb_137($_mb_138, "origin"), $_mb_137($_mb_136("location"), "origin")))), () => $_mb_142($_mb_139("RegExp", [$_mb_134("\\/releases\\/[a-f0-9]{64}\\/lecture\\.js$"), $_mb_134("")]), "test", [$_mb_137($_mb_138, "pathname")]))) ? $_mb_139("URL", [$_mb_134("./"), $_mb_138]) : $_mb_129;
var $_mb_143 = $_mb_134((path) => $_mb_131($_mb_140) ? $_mb_137($_mb_139("URL", [path, $_mb_140]), "href") : path);
var _M0FPB4seed = $_mb_6();
const _bind = [];
const _tmp = $_mb_144(new $_mb_1(_bind, 0, 0), undefined);
const _bind$2 = [];
var $_mb_145 = new $_mb_0(0, undefined, _tmp, $_mb_146(new $_mb_1(_bind$2, 0, 0), undefined));
var $_mb_147 = $_mb_145;
var $_mb_148 = $_mb_134((value, locale) => $_mb_131($_mb_132($_mb_133($_mb_134($_mb_135(value)), $_mb_134("string")))) ? value : $_mb_149($_mb_136("String"), [$_mb_150($_mb_151(value, $_mb_131($_mb_132($_mb_133(locale, $_mb_134("en")))) ? $_mb_134("en") : $_mb_134("zh")), () => $_mb_134(""))]));
var $_mb_152 = $_mb_134((tag, class_name, content) => {
  const node = $_mb_142($_mb_136("document"), "createElement", [tag]);
  if ($_mb_131(class_name)) {
    $_mb_153(node, "className", class_name);
  }
  if ($_mb_131($_mb_132(!$_mb_133(content, $_mb_154())))) {
    $_mb_153(node, "textContent", content);
  }
  return node;
});
var $_mb_155 = new $_mb_2($_mb_156(0), $_mb_154());
var $_mb_157 = $_mb_134((tag, arg_1, content) => {
  const attributes = $_mb_158(arg_1, () => $_mb_159(new $_mb_3([], 0)));
  const node = $_mb_142($_mb_136("document"), "createElementNS", [$_mb_134("http://www.w3.org/2000/svg"), tag]);
  const _bind$3 = $_mb_160($_mb_142($_mb_136("Object"), "entries", [attributes]));
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const element_1942 = _bind$5[_];
      const key = $_mb_137(element_1942, "0");
      const value = $_mb_137(element_1942, "1");
      $_mb_142(node, "setAttribute", [key, $_mb_149($_mb_136("String"), [value])]);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if ($_mb_131($_mb_132(!$_mb_133(content, $_mb_154())))) {
    $_mb_153(node, "textContent", content);
  }
  return node;
});
var $_mb_161 = $_mb_134((parent, x, y, value, arg_4, arg_5, arg_6) => {
  const size = $_mb_158(arg_4, () => $_mb_156(24));
  const anchor = $_mb_158(arg_5, () => $_mb_134("middle"));
  const class_name = $_mb_158(arg_6, () => $_mb_134(""));
  const node = $_mb_149($_mb_157, [$_mb_134("text"), $_mb_159(new $_mb_3([{ _0: "x", _1: x }, { _0: "y", _1: y }, { _0: "font-size", _1: size }, { _0: "text-anchor", _1: anchor }, { _0: "class", _1: class_name }], 5))]);
  $_mb_142($_mb_142($_mb_149($_mb_136("String"), [value]), "split", [$_mb_134("\n")]), "forEach", [$_mb_134((line, index) => {
    if ($_mb_131($_mb_162(line, () => index))) {
      $_mb_142(node, "append", [$_mb_149($_mb_157, [$_mb_134("tspan"), $_mb_159(new $_mb_3([{ _0: "x", _1: x }, { _0: "dy", _1: $_mb_131(index) ? $_mb_134("1.4em") : $_mb_156(0) }], 2)), $_mb_162(line, () => $_mb_134(" "))])]);
    }
    return $_mb_154();
  })]);
  $_mb_142(parent, "append", [node]);
  return node;
});
var $_mb_163 = 1;
function $_mb_164(acc, input) {
  const _p$2 = (acc >>> 0) + ((Math.imul(input, -1028477379) | 0) >>> 0) | 0;
  return Math.imul(_p$2 << 17 | (_p$2 >>> 15 | 0), 668265263) | 0;
}
function $_mb_165(self, input) {
  self.acc = $_mb_164(self.acc, input);
}
function $_mb_166(self, value) {
  self.acc = (self.acc >>> 0) + (4 >>> 0) | 0;
  $_mb_165(self, value);
}
function $_mb_167(self, start, end) {
  const len = self.length;
  const lo = start < 0 ? 0 : start > len ? len : start;
  let hi;
  if (end === undefined) {
    hi = len;
  } else {
    const _Some = end;
    const _end = _Some;
    hi = _end < 0 ? 0 : _end > len ? len : _end;
  }
  const hi$2 = hi > lo ? hi : lo;
  return new $_mb_4(self, lo, hi$2);
}
function $_mb_168(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp$2 = 0;
    while (true) {
      const i = _tmp$2;
      if (i < len) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp$2 = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp$2 = len - 1 | 0;
    let _tmp$3 = len > 0;
    while (true) {
      const i = _tmp$2;
      const _more = _tmp$3;
      if (_more) {
        const _tmp$4 = dst_offset + i | 0;
        const _tmp$5 = src_offset + i | 0;
        if (_tmp$4 >>> 0 < dst.length) {
          dst[_tmp$4] = _tmp$5 >>> 0 < src.length ? src[_tmp$5] : $oob();
        } else {
          $oob();
        }
        _tmp$2 = i - 1 | 0;
        _tmp$3 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function $_mb_169(dst, dst_offset, src, src_offset, len) {
  $_mb_168(dst, dst_offset, src, src_offset, len);
}
function $_mb_170(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  $_mb_169(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function $_mb_171(self, obj) {
  const _p$2 = { self: self, method_table: $_mb_107 };
  _p$2.method_table.method_2(_p$2.self, obj);
}
function $_mb_172(self, obj) {
  const _p$2 = { self: self, method_table: $_mb_107 };
  _p$2.method_table.method_0(_p$2.self, obj);
}
function $_mb_173(self, obj) {
  $_mb_174(obj, { self: self, method_table: $_mb_107 });
}
function $_mb_175(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp$2;
  if (allocate_len >= 0) {
    let _tmp$3;
    if (len >= 0) {
      let _tmp$4;
      const _p$2 = src.length;
      if (src_offset >= 0 && src_offset <= (_p$2 - len | 0)) {
        _tmp$4 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$4 = false;
      }
      _tmp$3 = _tmp$4;
    } else {
      _tmp$3 = false;
    }
    _tmp$2 = _tmp$3;
  } else {
    _tmp$2 = false;
  }
  if (_tmp$2) {
    return $_mb_170(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = $_mb_176(8);
    const _p$2 = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    $_mb_173(_string_builder, allocate_len);
    const _p$3 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    $_mb_173(_string_builder, src_offset);
    const _p$4 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    $_mb_173(_string_builder, dst_offset);
    const _p$5 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    $_mb_173(_string_builder, len);
    const _p$6 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$6}`;
    $_mb_173(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function $_mb_176(capacity) {
  return capacity >= 0 ? new $_mb_5("") : $panic("capacity must be non-negative");
}
function $_mb_111(self, ch) {
  self.val = `${self.val}${String.fromCodePoint(ch)}`;
}
function $_mb_108(self, str) {
  self.val = `${self.val}${str}`;
}
function $_mb_177(self, value) {
  $_mb_166(self, value);
}
function $_mb_178(self, value) {
  $_mb_179(value, self);
}
function $_mb_180(self, value) {
  $_mb_181(value, self);
}
function $_mb_182(seed) {
  return new _M0TPB6Hasher((seed >>> 0) + (374761393 >>> 0) | 0);
}
function $_mb_183(seed$46$opt) {
  let seed;
  if (seed$46$opt === undefined) {
    seed = _M0FPB4seed;
  } else {
    const _Some = seed$46$opt;
    seed = _Some;
  }
  return $_mb_182(seed);
}
function $_mb_184(acc) {
  let acc$2 = acc;
  acc$2 = acc$2 ^ (acc$2 >>> 15 | 0);
  acc$2 = Math.imul(acc$2, -2048144777) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 13 | 0);
  acc$2 = Math.imul(acc$2, -1028477379) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 16 | 0);
  return acc$2;
}
function $_mb_185(acc) {
  return $_mb_184(acc);
}
function $_mb_186(self) {
  return $_mb_185(self.acc);
}
function $_mb_187(self) {
  const h = $_mb_183(undefined);
  $_mb_178(h, self);
  return $_mb_186(h);
}
function $_mb_188(self) {
  const h = $_mb_183(undefined);
  $_mb_180(h, self);
  return $_mb_186(h);
}
function $_mb_112(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: $_mb_107 });
}
function $_mb_113(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: $_mb_107 });
}
function $_mb_189(self, start, end) {
  const len = self.length;
  let lo;
  if (start <= 0) {
    lo = 0;
  } else {
    if (start >= len) {
      lo = len;
    } else {
      let _tmp$2;
      const _p$2 = self.charCodeAt(start);
      if (_p$2 >= 56320 && _p$2 <= 57343) {
        const _p$3 = self.charCodeAt(start - 1 | 0);
        _tmp$2 = _p$3 >= 55296 && _p$3 <= 56319;
      } else {
        _tmp$2 = false;
      }
      if (_tmp$2) {
        lo = start + 1 | 0;
      } else {
        lo = start;
      }
    }
  }
  let hi;
  if (end === undefined) {
    hi = len;
  } else {
    const _Some = end;
    const _e = _Some;
    if (_e <= 0) {
      hi = 0;
    } else {
      if (_e >= len) {
        hi = len;
      } else {
        let _tmp$2;
        const _p$2 = self.charCodeAt(_e);
        if (_p$2 >= 56320 && _p$2 <= 57343) {
          const _p$3 = self.charCodeAt(_e - 1 | 0);
          _tmp$2 = _p$3 >= 55296 && _p$3 <= 56319;
        } else {
          _tmp$2 = false;
        }
        if (_tmp$2) {
          hi = _e - 1 | 0;
        } else {
          hi = _e;
        }
      }
    }
  }
  return lo >= hi ? new $_mb_7(self, lo, lo) : new $_mb_7(self, lo, hi);
}
function $_mb_109(self, value, start, len) {
  $_mb_110(self, $_mb_189(value, start, start + len | 0));
}
function $_mb_105(self, logger) {
  logger.method_table.method_0(logger.self, self);
}
function $_mb_174(self, logger) {
  logger.method_table.method_0(logger.self, $_mb_190(self));
}
function $_mb_118(self) {
  const logger = $_mb_176(8);
  $_mb_191(self, { self: logger, method_table: $_mb_107 });
  return logger.val;
}
function $_mb_120(self) {
  const logger = $_mb_176(8);
  $_mb_192(self, { self: logger, method_table: $_mb_107 });
  return logger.val;
}
function $_mb_122(self) {
  const logger = $_mb_176(8);
  $_mb_193(self, { self: logger, method_table: $_mb_107 });
  return logger.val;
}
function $_mb_194(self, obj) {
  $_mb_195(obj, self);
}
function $_mb_196(self) {
  const _func = self.f;
  const result = _func();
  const _bind$3 = self.size_hint;
  if (result === undefined) {
    self.size_hint = $_mb_125;
  } else {
    if (_bind$3 === undefined) {
    } else {
      const _Some = _bind$3;
      const _n = _Some;
      self.size_hint = _n > 0 ? _n - 1 | 0 : $_mb_124;
    }
  }
  return result;
}
function $_mb_197(self, radix) {
  return $_mb_8(self, radix);
}
function _M0FPB4failGuE(msg, loc) {
  const _string_builder = $_mb_176(8);
  $_mb_172(_string_builder, loc);
  const _p$2 = " FAILED: ";
  _string_builder.val = `${_string_builder.val}${_p$2}`;
  $_mb_171(_string_builder, msg);
  return new $_mb_9(new $_mb_13(_string_builder.val));
}
function $_mb_198(f, size_hint) {
  let size_hint$2;
  if (size_hint === undefined) {
    size_hint$2 = undefined;
  } else {
    const _Some = size_hint;
    const _n = _Some;
    size_hint$2 = _n > 0 ? _n : $_mb_126;
  }
  return new $_mb_16(f, size_hint$2);
}
function $_mb_199(self) {
  return self.str.substring(self.start, self.end);
}
function $_mb_110(self, str) {
  self.val = `${self.val}${$_mb_199(str)}`;
}
function $_mb_106(self) {
  return self;
}
function $_mb_190(self) {
  return $_mb_197(self, 10);
}
function $_mb_200(len) {
  return new $_mb_17(new Array(len), len);
}
function $_mb_201(self) {
  if (self.$tag === 0) {
    return $panic();
  } else {
    const _Some = self;
    return _Some._0;
  }
}
function $_mb_202(self) {
  if (self >= 0) {
    if (self <= 1) {
      return 1;
    }
    if (self > 1073741824) {
      return 1073741824;
    }
    return (2147483647 >> (Math.clz32(self - 1 | 0) - 1 | 0)) + 1 | 0;
  } else {
    return $panic();
  }
}
function $_mb_203(self, hasher) {
  $_mb_177(hasher, self);
}
function $_mb_193(self, logger) {
  const _Failure = self;
  const _msg = _Failure._0;
  logger.method_table.method_0(logger.self, "Failure: ");
  logger.method_table.method_0(logger.self, _msg);
}
function $_mb_204(self, other) {
  return $_mb_18(self, other);
}
function $_mb_205(self) {
  if (self.len !== 0) {
    const _buf = self.buf;
    const _head = self.head;
    const _len = self.len;
    const cap = _buf.length;
    const head_len = cap - _head | 0;
    if (head_len >= _len) {
      const _tmp$2 = $_mb_167(_buf, _head, _head + _len | 0);
      const _bind$3 = [];
      return { _0: _tmp$2, _1: new $_mb_4(_bind$3, 0, 0) };
    } else {
      return { _0: $_mb_167(_buf, _head, cap), _1: $_mb_167(_buf, 0, _len - head_len | 0) };
    }
  } else {
    const _bind$3 = [];
    const _tmp$2 = new $_mb_4(_bind$3, 0, 0);
    const _bind$4 = [];
    return { _0: _tmp$2, _1: new $_mb_4(_bind$4, 0, 0) };
  }
}
function $_mb_206(self, allocate_len, dst_offset) {
  if (self.len !== 0) {
    const _bind$3 = $_mb_205(self);
    const _front = _bind$3._0;
    const _back = _bind$3._1;
    const dst = $_mb_175(self.buf, allocate_len, _front.end - _front.start | 0, _front.start, dst_offset);
    $_mb_169(dst, dst_offset + (_front.end - _front.start | 0) | 0, self.buf, _back.start, _back.end - _back.start | 0);
    return dst;
  } else {
    return new Array(allocate_len);
  }
}
function $_mb_144(arr, capacity) {
  const len = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = len;
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? (_capacity > len ? _capacity : len) : $panic("capacity must be non-negative");
  }
  const buf = new Array(capacity$2);
  const _bind$3 = arr.end - arr.start | 0;
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < _bind$3) {
      const x = arr.buf[arr.start + i | 0];
      if (i >>> 0 < buf.length) {
        buf[i] = x;
      } else {
        $oob();
      }
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new $_mb_19(buf, len, 0);
}
function $_mb_207(self) {
  const _p$2 = self.buf;
  const old_cap = _p$2.length;
  const new_cap = old_cap === 0 ? 8 : Math.imul(old_cap, 2) | 0;
  const new_buf = $_mb_206(self, new_cap, 0);
  self.head = 0;
  self.buf = new_buf;
}
function $_mb_208(self, value) {
  const _tmp$2 = self.len;
  const _p$2 = self.buf;
  if (_tmp$2 === _p$2.length) {
    $_mb_207(self);
  }
  const _p$3 = self.buf;
  const cap = _p$3.length;
  const _p$4 = self.head + self.len | 0;
  const write_idx = _p$4 >= cap ? _p$4 - cap | 0 : _p$4;
  const _tmp$3 = self.buf;
  if (write_idx >>> 0 < _tmp$3.length) {
    _tmp$3[write_idx] = value;
  } else {
    $oob();
  }
  self.len = self.len + 1 | 0;
}
function $_mb_209(self) {
  if (self.len > 0) {
    const _tmp$2 = self.buf;
    const _tmp$3 = self.head;
    const value = _tmp$3 >>> 0 < _tmp$2.length ? _tmp$2[_tmp$3] : $oob();
    const _p$2 = self.head + 1 | 0;
    const _p$3 = self.buf;
    const _p$4 = _p$3.length;
    self.head = _p$2 >= _p$4 ? _p$2 - _p$4 | 0 : _p$2;
    self.len = self.len - 1 | 0;
    return value;
  } else {
    return undefined;
  }
}
function $_mb_210(capacity) {
  return (Math.imul(capacity / 16 | 0, 13) | 0) + ((Math.imul(capacity % 16 | 0, 13) | 0) / 16 | 0) | 0;
}
function $_mb_211(capacity) {
  const capacity$2 = $_mb_202(capacity);
  const _bind$3 = capacity$2 - 1 | 0;
  const _bind$4 = $_mb_210(capacity$2);
  const _bind$5 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$6 = undefined;
  return new $_mb_20(_bind$5, 0, capacity$2, _bind$3, _bind$4, _bind$6, -1);
}
function $_mb_212(length) {
  if (length <= $_mb_210(1073741824)) {
    let capacity = $_mb_202(length);
    if (length > $_mb_210(capacity)) {
      capacity = Math.imul(capacity, 2) | 0;
    }
    return capacity;
  } else {
    return $panic("Set capacity overflow");
  }
}
function $_mb_213(self, idx, entry) {
  const _bind$3 = self.tail;
  if (_bind$3 === -1) {
    self.head = entry;
  } else {
    const _tmp$2 = self.entries;
    const _p$2 = _bind$3 >>> 0 < _tmp$2.length ? _tmp$2[_bind$3] : $oob();
    let _tmp$3;
    if (_p$2 === undefined) {
      _tmp$3 = $panic();
    } else {
      const _p$3 = _p$2;
      _tmp$3 = _p$3;
    }
    _tmp$3.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function $_mb_214(self, entry, new_idx) {
  const _bind$3 = entry.next;
  if (_bind$3 === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind$3;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function $_mb_215(self, idx, entry) {
  let _tmp$2 = entry.psl + 1 | 0;
  let _tmp$3 = idx + 1 & self.capacity_mask;
  let _tmp$4 = entry;
  while (true) {
    const psl = _tmp$2;
    const idx$2 = _tmp$3;
    const entry$2 = _tmp$4;
    const _bind$3 = self.entries[idx$2];
    if (_bind$3 === undefined) {
      entry$2.psl = psl;
      $_mb_214(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind$3;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        $_mb_214(self, entry$2, idx$2);
        _tmp$2 = _curr_entry.psl + 1 | 0;
        _tmp$3 = idx$2 + 1 & self.capacity_mask;
        _tmp$4 = _curr_entry;
        continue;
      } else {
        _tmp$2 = psl + 1 | 0;
        _tmp$3 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function $_mb_216(self, outer) {
  const hash = outer.hash;
  let _tmp$2 = 0;
  let _tmp$3 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp$2;
    const idx = _tmp$3;
    const _bind$3 = self.entries[idx];
    if (_bind$3 === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      $_mb_213(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind$3;
      const _curr = _Some;
      if (psl > _curr.psl) {
        $_mb_215(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        $_mb_213(self, idx, outer);
        return undefined;
      } else {
        _tmp$2 = psl + 1 | 0;
        _tmp$3 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function $_mb_217(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = $_mb_210(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp$2 = old_head;
  while (true) {
    const x = _tmp$2;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      $_mb_216(self, _e);
      _tmp$2 = next_in_chain;
      continue;
    }
  }
}
function $_mb_218(self, key, hash) {
  let idx;
  let psl;
  _L: {
    let _tmp$2 = 0;
    let _tmp$3 = hash & self.capacity_mask;
    while (true) {
      const psl$2 = _tmp$2;
      const idx$2 = _tmp$3;
      const _bind$3 = self.entries[idx$2];
      if (_bind$3 === undefined) {
        if (self.size >= self.grow_at) {
          $_mb_217(self);
          _tmp$2 = 0;
          _tmp$3 = hash & self.capacity_mask;
          continue;
        }
        idx = idx$2;
        psl = psl$2;
        break _L;
      } else {
        const _Some = _bind$3;
        const _curr_entry = _Some;
        let _tmp$4;
        if (_curr_entry.hash === hash) {
          const _p$2 = _curr_entry.key;
          _tmp$4 = _p$2.coro_id === key.coro_id;
        } else {
          _tmp$4 = false;
        }
        if (_tmp$4) {
          return undefined;
        }
        if (psl$2 > _curr_entry.psl) {
          if (self.size >= self.grow_at) {
            $_mb_217(self);
            _tmp$2 = 0;
            _tmp$3 = hash & self.capacity_mask;
            continue;
          }
          $_mb_215(self, idx$2, _curr_entry);
          idx = idx$2;
          psl = psl$2;
          break _L;
        }
        _tmp$2 = psl$2 + 1 | 0;
        _tmp$3 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
  const _bind$3 = self.tail;
  const _bind$4 = undefined;
  const entry = new $_mb_21(_bind$3, _bind$4, psl, hash, key);
  $_mb_213(self, idx, entry);
}
function $_mb_219(self, key, hash) {
  let idx;
  let psl;
  _L: {
    let _tmp$2 = 0;
    let _tmp$3 = hash & self.capacity_mask;
    while (true) {
      const psl$2 = _tmp$2;
      const idx$2 = _tmp$3;
      const _bind$3 = self.entries[idx$2];
      if (_bind$3 === undefined) {
        if (self.size >= self.grow_at) {
          $_mb_217(self);
          _tmp$2 = 0;
          _tmp$3 = hash & self.capacity_mask;
          continue;
        }
        idx = idx$2;
        psl = psl$2;
        break _L;
      } else {
        const _Some = _bind$3;
        const _curr_entry = _Some;
        let _tmp$4;
        if (_curr_entry.hash === hash) {
          const _p$2 = _curr_entry.key;
          _tmp$4 = _p$2.coro_id === key.coro_id;
        } else {
          _tmp$4 = false;
        }
        if (_tmp$4) {
          return undefined;
        }
        if (psl$2 > _curr_entry.psl) {
          if (self.size >= self.grow_at) {
            $_mb_217(self);
            _tmp$2 = 0;
            _tmp$3 = hash & self.capacity_mask;
            continue;
          }
          $_mb_215(self, idx$2, _curr_entry);
          idx = idx$2;
          psl = psl$2;
          break _L;
        }
        _tmp$2 = psl$2 + 1 | 0;
        _tmp$3 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
  const _bind$3 = self.tail;
  const _bind$4 = undefined;
  const entry = new $_mb_22(_bind$3, _bind$4, psl, hash, key);
  $_mb_213(self, idx, entry);
}
function $_mb_220(self, key) {
  $_mb_218(self, key, $_mb_187(key));
}
function $_mb_221(self, key) {
  $_mb_219(self, key, $_mb_188(key));
}
function $_mb_146(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : $_mb_212(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? $_mb_212(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = $_mb_211(capacity$2);
  const _bind$3 = arr.end - arr.start | 0;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const e = arr.buf[arr.start + _ | 0];
      $_mb_220(m, e);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function $_mb_222(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : $_mb_212(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? $_mb_212(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = $_mb_211(capacity$2);
  const _bind$3 = arr.end - arr.start | 0;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const e = arr.buf[arr.start + _ | 0];
      $_mb_221(m, e);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function $_mb_223(self, entry) {
  const _bind$3 = entry.prev;
  if (_bind$3 === -1) {
    self.head = entry.next;
  } else {
    const _tmp$2 = self.entries;
    const _p$2 = _bind$3 >>> 0 < _tmp$2.length ? _tmp$2[_bind$3] : $oob();
    let _tmp$3;
    if (_p$2 === undefined) {
      _tmp$3 = $panic();
    } else {
      const _p$3 = _p$2;
      _tmp$3 = _p$3;
    }
    _tmp$3.next = entry.next;
  }
  const _bind$4 = entry.next;
  if (_bind$4 === undefined) {
    self.tail = entry.prev;
    return;
  } else {
    const _Some = _bind$4;
    const _next = _Some;
    _next.prev = entry.prev;
    return;
  }
}
function $_mb_224(self, idx) {
  let _tmp$2 = idx;
  while (true) {
    const cur = _tmp$2;
    const next = cur + 1 & self.capacity_mask;
    _L: {
      const _bind$3 = self.entries[next];
      if (_bind$3 === undefined) {
        break _L;
      } else {
        const _Some = _bind$3;
        const _x = _Some;
        const _x$2 = _x.psl;
        if (_x$2 === 0) {
          break _L;
        } else {
          _x.psl = _x.psl - 1 | 0;
          $_mb_214(self, _x, cur);
          _tmp$2 = next;
          continue;
        }
      }
    }
    self.entries[cur] = undefined;
    return;
  }
}
function $_mb_225(self, key) {
  const hash = $_mb_188(key);
  let _tmp$2 = 0;
  let _tmp$3 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp$2;
    const idx = _tmp$3;
    const _bind$3 = self.entries[idx];
    if (_bind$3 === undefined) {
      return;
    } else {
      const _Some = _bind$3;
      const _entry = _Some;
      let _tmp$4;
      if (_entry.hash === hash) {
        const _p$2 = _entry.key;
        _tmp$4 = _p$2.coro_id === key.coro_id;
      } else {
        _tmp$4 = false;
      }
      if (_tmp$4) {
        $_mb_223(self, _entry);
        $_mb_224(self, idx);
        self.size = self.size - 1 | 0;
        return;
      }
      if (i > _entry.psl) {
        return;
      }
      _tmp$2 = i + 1 | 0;
      _tmp$3 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function $_mb_226(self) {
  const curr_entry = new $_mb_23(self.head);
  const len = self.size;
  const remaining = new _M0TPB8MutLocalGiE(len);
  return $_mb_198(() => {
    _L: {
      if (remaining.val > 0) {
        const _bind$3 = curr_entry.val;
        if (_bind$3 === undefined) {
          break _L;
        } else {
          const _Some = _bind$3;
          const _x = _Some;
          const _key = _x.key;
          const _next = _x.next;
          curr_entry.val = _next;
          remaining.val = remaining.val - 1 | 0;
          return _key;
        }
      } else {
        break _L;
      }
    }
    return undefined;
  }, len);
}
function $_mb_179(self, hasher) {
  $_mb_203(self.coro_id, hasher);
}
function $_mb_227() {
  const _p$2 = $_mb_147.curr_coro;
  if (_p$2 === undefined) {
    return $panic();
  } else {
    const _p$3 = _p$2;
    return _p$3;
  }
}
function $_mb_228() {
  const _p$2 = $_mb_147.run_later;
  return !(_p$2.len === 0);
}
function $_mb_229() {
  const _p$2 = $_mb_147.run_later;
  const n = _p$2.len;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < n) {
      const _bind$3 = $_mb_209($_mb_147.run_later);
      if (_bind$3 === undefined) {
        return;
      } else {
        const _Some = _bind$3;
        const _coro = _Some;
        _coro.ready = false;
        const _bind$4 = _coro.state;
        if (_bind$4.$tag === 4) {
          const _Suspend = _bind$4;
          const _cont = _Suspend._0;
          _coro.state = $_mb_30;
          const last_coro = $_mb_147.curr_coro;
          $_mb_147.curr_coro = _coro;
          if (_coro.cancelled && !_coro.shielded) {
            _cont(1);
          } else {
            _cont(0);
          }
          $_mb_147.curr_coro = last_coro;
        }
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function $_mb_181(self, hasher) {
  $_mb_203(self.coro_id, hasher);
}
function $_mb_230(self) {
  if (!self.ready) {
    const _bind$3 = self.state;
    if (_bind$3.$tag === 4) {
      self.ready = true;
      $_mb_208($_mb_147.run_later, self);
      return;
    } else {
      return;
    }
  } else {
    return;
  }
}
function $_mb_231(self) {
  self.cancelled = true;
  if (!self.shielded) {
    $_mb_230(self);
    return;
  } else {
    return;
  }
}
function $_mb_232(_cont) {
  const _bind$3 = $_mb_147.curr_coro;
  if (_bind$3 === undefined) {
    return $panic();
  } else {
    const _Some = _bind$3;
    const _coro = _Some;
    if (_coro.cancelled && !_coro.shielded) {
      return $_mb_163;
    }
    const _bind$4 = _coro.state;
    if (_bind$4.$tag === 3) {
      _coro.state = new $_mb_31(_cont);
    } else {
      $panic();
    }
    return undefined;
  }
}
function $_mb_233(_state) {
  const _State_0 = _state;
  const _cont_param = _State_0._0;
  if (_cont_param === 0) {
    return new $_mb_33(undefined);
  } else {
    return new $_mb_32($_mb_12);
  }
}
function $_mb_234(_cont, _err_cont) {
  const _bind$3 = $_mb_232((_cont_param) => {
    let _err;
    _L: {
      const _bind$4 = $_mb_233(new $_mb_34(_cont_param));
      let _bind$5;
      if (_bind$4.$tag === 1) {
        const _ok = _bind$4;
        _bind$5 = _ok._0;
      } else {
        const _err$2 = _bind$4;
        _err = _err$2._0;
        break _L;
      }
      if (_bind$5 === -1) {
        return;
      } else {
        const _Some = _bind$5;
        const _payload = _Some;
        _cont(_payload);
        return;
      }
    }
    _err_cont(_err);
  });
  if (_bind$3 === undefined) {
    return new $_mb_33(-1);
  } else {
    const _Some = _bind$3;
    const _payload = _Some;
    return $_mb_233(new $_mb_34(_payload));
  }
}
function $_mb_235(_state) {
  let _tmp$2 = _state;
  _L: while (true) {
    const _state$2 = _tmp$2;
    switch (_state$2.$tag) {
      case 0: {
        const _State_0 = _state$2;
        const coro = _State_0._1;
        const _it = $_mb_226(coro.downstream);
        while (true) {
          const _bind$3 = $_mb_196(_it);
          if (_bind$3 === undefined) {
            break;
          } else {
            const _Some = _bind$3;
            const _coro = _Some;
            $_mb_230(_coro);
            continue;
          }
        }
        return $_mb_225($_mb_147.all_coros, coro);
      }
      case 1: {
        const _$42$try$47$98 = _state$2;
        const coro$2 = _$42$try$47$98._1;
        const _try_err = _$42$try$47$98._0;
        coro$2.state = new $_mb_26(_try_err);
        _tmp$2 = new $_mb_35(undefined, coro$2);
        continue _L;
      }
      case 2: {
        const _State_2 = _state$2;
        const coro$3 = _State_2._1;
        const _bind$3 = coro$3.state;
        if (_bind$3.$tag === 3) {
          coro$3.state = $_mb_25;
          _tmp$2 = new $_mb_35(undefined, coro$3);
          continue _L;
        } else {
          _tmp$2 = new $_mb_35(undefined, coro$3);
          continue _L;
        }
      }
      default: {
        const _$42$cancellation_handler$47$101 = _state$2;
        const coro$4 = _$42$cancellation_handler$47$101._1;
        const _err = _$42$cancellation_handler$47$101._0;
        if (_err.$tag === 3) {
          coro$4.state = $_mb_28;
          _tmp$2 = new $_mb_37(undefined, coro$4);
          continue _L;
        } else {
          _tmp$2 = new $_mb_36(_err, coro$4);
          continue _L;
        }
      }
    }
  }
}
function $_mb_236(f, loc) {
  $_mb_147.coro_id = $_mb_147.coro_id + 1 | 0;
  const _bind$3 = $_mb_30;
  const _bind$4 = [];
  const _bind$5 = $_mb_222(new $_mb_4(_bind$4, 0, 0), undefined);
  const _bind$6 = $_mb_147.coro_id;
  const coro = new $_mb_39(_bind$6, _bind$3, false, false, true, _bind$5, loc);
  const run = (_discard_) => {
    let _err;
    _L: {
      _L$2: {
        const _bind$7 = f((_cont_param) => {
          const _bind$8 = $_mb_235(new $_mb_37(_cont_param, coro));
          if (_bind$8 === -1) {
            return;
          } else {
            return;
          }
        }, (_cont_param) => {
          const _bind$8 = $_mb_235(new $_mb_38(_cont_param, coro));
          if (_bind$8 === -1) {
            return;
          } else {
            return;
          }
        });
        let _bind$8;
        if (_bind$7.$tag === 1) {
          const _ok = _bind$7;
          _bind$8 = _ok._0;
        } else {
          const _err$2 = _bind$7;
          _err = _err$2._0;
          break _L$2;
        }
        if (_bind$8 === -1) {
        } else {
          const _Some = _bind$8;
          const _payload = _Some;
          $_mb_235(new $_mb_37(_payload, coro));
        }
        break _L;
      }
      $_mb_235(new $_mb_38(_err, coro));
    }
  };
  coro.state = new $_mb_31(run);
  $_mb_208($_mb_147.run_later, coro);
  $_mb_221($_mb_147.all_coros, coro);
  return coro;
}
function $_mb_237(_state) {
  let _tmp$2 = _state;
  _L: while (true) {
    const _state$2 = _tmp$2;
    switch (_state$2.$tag) {
      case 0: {
        const _$42$cancellation_handler$47$167 = _state$2;
        const _err = _$42$cancellation_handler$47$167._0;
        if (_err.$tag === 3) {
          return new $_mb_41($panic());
        } else {
          return new $_mb_40(_err);
        }
      }
      case 1: {
        const _$42$defer_try$47$162 = _state$2;
        const _defer = _$42$defer_try$47$162._1;
        const _err$2 = _$42$defer_try$47$162._0;
        _defer();
        _tmp$2 = new $_mb_42(_err$2);
        continue _L;
      }
      default: {
        const _State_2 = _state$2;
        const _defer$2 = _State_2._1;
        const _cont_param = _State_2._0;
        _defer$2();
        return new $_mb_41(_cont_param);
      }
    }
  }
}
function $_mb_238(f, _cont, _err_cont) {
  const _bind$3 = $_mb_147.curr_coro;
  if (_bind$3 === undefined) {
    return new $_mb_41($panic());
  } else {
    const _Some = _bind$3;
    const _coro = _Some;
    if (_coro.shielded) {
      let _err;
      _L: {
        const _bind$4 = f(_cont, (_cont_param) => {
          let _err$2;
          _L$2: {
            const _bind$5 = $_mb_237(new $_mb_42(_cont_param));
            let _bind$6;
            if (_bind$5.$tag === 1) {
              const _ok = _bind$5;
              _bind$6 = _ok._0;
            } else {
              const _err$3 = _bind$5;
              _err$2 = _err$3._0;
              break _L$2;
            }
            if (_bind$6 === -1) {
              return;
            } else {
              const _Some$2 = _bind$6;
              const _payload = _Some$2;
              _cont(_payload);
              return;
            }
          }
          _err_cont(_err$2);
        });
        let _bind$5;
        if (_bind$4.$tag === 1) {
          const _ok = _bind$4;
          _bind$5 = _ok._0;
        } else {
          const _err$2 = _bind$4;
          _err = _err$2._0;
          break _L;
        }
        if (_bind$5 === -1) {
          return new $_mb_41(-1);
        } else {
          const _Some$2 = _bind$5;
          const _payload = _Some$2;
          return new $_mb_41(_payload);
        }
      }
      return $_mb_237(new $_mb_42(_err));
    } else {
      _coro.shielded = true;
      const _defer = () => {
        _coro.shielded = false;
      };
      let _err;
      _L: {
        const _bind$4 = f((_cont_param) => {
          let _err$2;
          _L$2: {
            const _bind$5 = $_mb_237(new $_mb_44(_cont_param, _defer));
            let _bind$6;
            if (_bind$5.$tag === 1) {
              const _ok = _bind$5;
              _bind$6 = _ok._0;
            } else {
              const _err$3 = _bind$5;
              _err$2 = _err$3._0;
              break _L$2;
            }
            if (_bind$6 === -1) {
              return;
            } else {
              const _Some$2 = _bind$6;
              const _payload = _Some$2;
              _cont(_payload);
              return;
            }
          }
          _err_cont(_err$2);
        }, (_cont_param) => {
          let _err$2;
          _L$2: {
            const _bind$5 = $_mb_237(new $_mb_43(_cont_param, _defer));
            let _bind$6;
            if (_bind$5.$tag === 1) {
              const _ok = _bind$5;
              _bind$6 = _ok._0;
            } else {
              const _err$3 = _bind$5;
              _err$2 = _err$3._0;
              break _L$2;
            }
            if (_bind$6 === -1) {
              return;
            } else {
              const _Some$2 = _bind$6;
              const _payload = _Some$2;
              _cont(_payload);
              return;
            }
          }
          _err_cont(_err$2);
        });
        let _bind$5;
        if (_bind$4.$tag === 1) {
          const _ok = _bind$4;
          _bind$5 = _ok._0;
        } else {
          const _err$2 = _bind$4;
          _err = _err$2._0;
          break _L;
        }
        if (_bind$5 === -1) {
          return new $_mb_41(-1);
        } else {
          const _Some$2 = _bind$5;
          const _payload = _Some$2;
          return $_mb_237(new $_mb_44(_payload, _defer));
        }
      }
      return $_mb_237(new $_mb_43(_err, _defer));
    }
  }
}
function $_mb_239(_state) {
  if (_state.$tag === 0) {
    const _$42$cancellation_handler$47$176 = _state;
    const _err = _$42$cancellation_handler$47$176._0;
    if (_err.$tag === 3) {
      return new $_mb_46($_mb_48);
    } else {
      return new $_mb_45(_err);
    }
  } else {
    const _State_1 = _state;
    const _cont_param = _State_1._0;
    return new $_mb_46(new $_mb_49(_cont_param));
  }
}
function $_mb_240(f, _cont, _err_cont) {
  let _err;
  _L: {
    const _bind$3 = f((_cont_param) => {
      let _err$2;
      _L$2: {
        const _bind$4 = $_mb_239(new $_mb_51(_cont_param));
        let _bind$5;
        if (_bind$4.$tag === 1) {
          const _ok = _bind$4;
          _bind$5 = _ok._0;
        } else {
          const _err$3 = _bind$4;
          _err$2 = _err$3._0;
          break _L$2;
        }
        if (_bind$5 === undefined) {
          return;
        } else {
          const _Some = _bind$5;
          const _payload = _Some;
          _cont(_payload);
          return;
        }
      }
      _err_cont(_err$2);
    }, (_cont_param) => {
      let _err$2;
      _L$2: {
        const _bind$4 = $_mb_239(new $_mb_50(_cont_param));
        let _bind$5;
        if (_bind$4.$tag === 1) {
          const _ok = _bind$4;
          _bind$5 = _ok._0;
        } else {
          const _err$3 = _bind$4;
          _err$2 = _err$3._0;
          break _L$2;
        }
        if (_bind$5 === undefined) {
          return;
        } else {
          const _Some = _bind$5;
          const _payload = _Some;
          _cont(_payload);
          return;
        }
      }
      _err_cont(_err$2);
    });
    let _tmp$2;
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _tmp$2 = _ok._0;
    } else {
      const _err$2 = _bind$3;
      _err = _err$2._0;
      break _L;
    }
    const _tmp$3 = _tmp$2;
    if (_tmp$3.$tag === 1) {
      const _Some = _tmp$3;
      const _payload = _Some._0;
      return $_mb_239(new $_mb_51(_payload));
    } else {
      return new $_mb_46(undefined);
    }
  }
  return $_mb_239(new $_mb_50(_err));
}
function $_mb_241() {
  const _p$2 = $_mb_147.all_coros;
  if (!(_p$2.size === 0)) {
    $_mb_229();
    if ($_mb_228()) {
      $_mb_52(0, $_mb_241);
      return;
    } else {
      return;
    }
  } else {
    return;
  }
}
function $_mb_242(_state) {
  let _tmp$2 = _state;
  _L: while (true) {
    const _state$2 = _tmp$2;
    switch (_state$2.$tag) {
      case 0: {
        const _$42$defer_try$47$94 = _state$2;
        const _defer = _$42$defer_try$47$94._1;
        const _err = _$42$defer_try$47$94._0;
        _defer();
        return new $_mb_55(_err);
      }
      case 1: {
        const _State_1 = _state$2;
        const _defer$2 = _State_1._2;
        const waiter = _State_1._1;
        const _bind$3 = waiter.err;
        let _defer_result;
        if (_bind$3 === undefined) {
          _defer_result = $_mb_201(waiter.ret);
        } else {
          const _Some = _bind$3;
          const _err$2 = _Some;
          _tmp$2 = new $_mb_57(_err$2, _defer$2);
          continue _L;
        }
        _defer$2();
        return new $_mb_56(new $_mb_49(_defer_result));
      }
      default: {
        const _$42$defer_try$47$95 = _state$2;
        const _defer$3 = _$42$defer_try$47$95._2;
        const controller = _$42$defer_try$47$95._1;
        const _err$2 = _$42$defer_try$47$95._0;
        $_mb_53(controller);
        _tmp$2 = new $_mb_57(_err$2, _defer$3);
        continue _L;
      }
    }
  }
}
function $_mb_243(promise, abort_controller, _cont, _err_cont) {
  const waiter = new $_mb_60($_mb_227(), $_mb_48, undefined);
  const resolve = (value) => {
    waiter.ret = new $_mb_49(value);
    const _bind$3 = waiter.coro;
    if (_bind$3 === undefined) {
      return;
    } else {
      const _Some = _bind$3;
      const _coro = _Some;
      $_mb_230(_coro);
      $_mb_241();
      return;
    }
  };
  const reject = (err) => {
    waiter.err = new $_mb_15(err);
    const _bind$3 = waiter.coro;
    if (_bind$3 === undefined) {
      return;
    } else {
      const _Some = _bind$3;
      const _coro = _Some;
      $_mb_230(_coro);
      $_mb_241();
      return;
    }
  };
  $_mb_54(promise, resolve, reject);
  const _defer = () => {
    waiter.coro = undefined;
  };
  if (abort_controller.$tag === 1) {
    const _Some = abort_controller;
    const _controller = _Some._0;
    let _err;
    _L: {
      const _bind$3 = $_mb_234((_cont_param) => {
        let _err$2;
        _L$2: {
          const _bind$4 = $_mb_242(new $_mb_58(_cont_param, waiter, _defer));
          let _tmp$2;
          if (_bind$4.$tag === 1) {
            const _ok = _bind$4;
            _tmp$2 = _ok._0;
          } else {
            const _err$3 = _bind$4;
            _err$2 = _err$3._0;
            break _L$2;
          }
          const _tmp$3 = _tmp$2;
          if (_tmp$3.$tag === 1) {
            const _Some$2 = _tmp$3;
            const _payload = _Some$2._0;
            _cont(_payload);
            return;
          } else {
            return;
          }
        }
        _err_cont(_err$2);
      }, (_cont_param) => {
        let _err$2;
        _L$2: {
          const _bind$4 = $_mb_242(new $_mb_59(_cont_param, _controller, _defer));
          let _tmp$2;
          if (_bind$4.$tag === 1) {
            const _ok = _bind$4;
            _tmp$2 = _ok._0;
          } else {
            const _err$3 = _bind$4;
            _err$2 = _err$3._0;
            break _L$2;
          }
          const _tmp$3 = _tmp$2;
          if (_tmp$3.$tag === 1) {
            const _Some$2 = _tmp$3;
            const _payload = _Some$2._0;
            _cont(_payload);
            return;
          } else {
            return;
          }
        }
        _err_cont(_err$2);
      });
      let _bind$4;
      if (_bind$3.$tag === 1) {
        const _ok = _bind$3;
        _bind$4 = _ok._0;
      } else {
        const _err$2 = _bind$3;
        _err = _err$2._0;
        break _L;
      }
      if (_bind$4 === -1) {
        return new $_mb_56($_mb_48);
      } else {
        const _Some$2 = _bind$4;
        const _payload = _Some$2;
        return $_mb_242(new $_mb_58(_payload, waiter, _defer));
      }
    }
    return $_mb_242(new $_mb_59(_err, _controller, _defer));
  } else {
    let _err;
    _L: {
      const _bind$3 = $_mb_238((_cont$2, _err_cont$2) => $_mb_234(_cont$2, _err_cont$2), (_cont_param) => {
        let _err$2;
        _L$2: {
          const _bind$4 = $_mb_242(new $_mb_58(_cont_param, waiter, _defer));
          let _tmp$2;
          if (_bind$4.$tag === 1) {
            const _ok = _bind$4;
            _tmp$2 = _ok._0;
          } else {
            const _err$3 = _bind$4;
            _err$2 = _err$3._0;
            break _L$2;
          }
          const _tmp$3 = _tmp$2;
          if (_tmp$3.$tag === 1) {
            const _Some = _tmp$3;
            const _payload = _Some._0;
            _cont(_payload);
            return;
          } else {
            return;
          }
        }
        _err_cont(_err$2);
      }, (_cont_param) => {
        let _err$2;
        _L$2: {
          const _bind$4 = $_mb_242(new $_mb_57(_cont_param, _defer));
          let _tmp$2;
          if (_bind$4.$tag === 1) {
            const _ok = _bind$4;
            _tmp$2 = _ok._0;
          } else {
            const _err$3 = _bind$4;
            _err$2 = _err$3._0;
            break _L$2;
          }
          const _tmp$3 = _tmp$2;
          if (_tmp$3.$tag === 1) {
            const _Some = _tmp$3;
            const _payload = _Some._0;
            _cont(_payload);
            return;
          } else {
            return;
          }
        }
        _err_cont(_err$2);
      });
      let _bind$4;
      if (_bind$3.$tag === 1) {
        const _ok = _bind$3;
        _bind$4 = _ok._0;
      } else {
        const _err$2 = _bind$3;
        _err = _err$2._0;
        break _L;
      }
      if (_bind$4 === -1) {
        return new $_mb_56($_mb_48);
      } else {
        const _Some = _bind$4;
        const _payload = _Some;
        return $_mb_242(new $_mb_58(_payload, waiter, _defer));
      }
    }
    return $_mb_242(new $_mb_57(_err, _defer));
  }
}
function $_mb_244(_state) {
  let _tmp$2 = _state;
  _L: while (true) {
    const _state$2 = _tmp$2;
    switch (_state$2.$tag) {
      case 0: {
        const _$42$defer_try$47$148 = _state$2;
        const _defer = _$42$defer_try$47$148._1;
        const _err = _$42$defer_try$47$148._0;
        _defer();
        return new $_mb_40(_err);
      }
      case 1: {
        const _State_1 = _state$2;
        const _defer$2 = _State_1._1;
        const _cont_param = _State_1._0;
        _defer$2();
        return new $_mb_41(_cont_param);
      }
      case 2: {
        const _$42$try$47$153 = _state$2;
        const _defer$3 = _$42$try$47$153._2;
        const reject = _$42$try$47$153._1;
        const _try_err = _$42$try$47$153._0;
        if (_try_err.$tag === 3) {
          _tmp$2 = new $_mb_66(_try_err, _defer$3);
          continue _L;
        } else {
          _tmp$2 = new $_mb_67(reject($_mb_116(_try_err)), _defer$3);
          continue _L;
        }
      }
      default: {
        const _State_3 = _state$2;
        const _defer$4 = _State_3._3;
        const reject$2 = _State_3._2;
        const resolve = _State_3._1;
        const _cont_param$2 = _State_3._0;
        if (_cont_param$2.$tag === 0) {
          _tmp$2 = new $_mb_67(reject$2($_mb_64()), _defer$4);
          continue _L;
        } else {
          const _Some = _cont_param$2;
          const _ret = _Some._0;
          _tmp$2 = new $_mb_67(resolve(_ret), _defer$4);
          continue _L;
        }
      }
    }
  }
}
function $_mb_245(f, abort_signal) {
  const promise = $_mb_65((resolve, reject) => {
    $_mb_236((_cont, _err_cont) => {
      const coro = $_mb_227();
      const abort_handler = () => {
        $_mb_231(coro);
      };
      if (abort_signal.$tag === 1) {
        const _Some = abort_signal;
        const _signal = _Some._0;
        $_mb_62(_signal, abort_handler);
      }
      const _defer = () => {
        if (abort_signal.$tag === 1) {
          const _Some = abort_signal;
          const _signal = _Some._0;
          $_mb_63(_signal, abort_handler);
          return;
        } else {
          return;
        }
      };
      if (abort_signal.$tag === 1) {
        const _Some = abort_signal;
        const _signal = _Some._0;
        if ($_mb_61(_signal)) {
          $_mb_231(coro);
        }
      }
      let _err;
      _L: {
        const _bind$3 = $_mb_240(f, (_cont_param) => {
          let _err$2;
          _L$2: {
            const _bind$4 = $_mb_244(new $_mb_69(_cont_param, resolve, reject, _defer));
            let _bind$5;
            if (_bind$4.$tag === 1) {
              const _ok = _bind$4;
              _bind$5 = _ok._0;
            } else {
              const _err$3 = _bind$4;
              _err$2 = _err$3._0;
              break _L$2;
            }
            if (_bind$5 === -1) {
              return;
            } else {
              const _Some = _bind$5;
              const _payload = _Some;
              _cont(_payload);
              return;
            }
          }
          _err_cont(_err$2);
        }, (_cont_param) => {
          let _err$2;
          _L$2: {
            const _bind$4 = $_mb_244(new $_mb_68(_cont_param, reject, _defer));
            let _bind$5;
            if (_bind$4.$tag === 1) {
              const _ok = _bind$4;
              _bind$5 = _ok._0;
            } else {
              const _err$3 = _bind$4;
              _err$2 = _err$3._0;
              break _L$2;
            }
            if (_bind$5 === -1) {
              return;
            } else {
              const _Some = _bind$5;
              const _payload = _Some;
              _cont(_payload);
              return;
            }
          }
          _err_cont(_err$2);
        });
        let _bind$4;
        if (_bind$3.$tag === 1) {
          const _ok = _bind$3;
          _bind$4 = _ok._0;
        } else {
          const _err$2 = _bind$3;
          _err = _err$2._0;
          break _L;
        }
        if (_bind$4 === undefined) {
          return new $_mb_41(-1);
        } else {
          const _Some = _bind$4;
          const _payload = _Some;
          return $_mb_244(new $_mb_69(_payload, resolve, reject, _defer));
        }
      }
      return $_mb_244(new $_mb_68(_err, reject, _defer));
    }, "src/js_async/js_async.mbt:215:13-239:7@moonbitlang/async");
  });
  $_mb_241();
  return promise;
}
function $_mb_191(self, logger) {
  const _JsError = self;
  const _value = _JsError._0;
  logger.method_table.method_4(logger.self, { self: $_mb_70(_value), method_table: $_mb_104 });
}
function $_mb_246(self) {
  return self;
}
function $_mb_195(self, logger) {
  logger.method_table.method_0(logger.self, $_mb_71(self));
}
function $_mb_247(self, key) {
  return $_mb_73(self, key);
}
function $_mb_248(self, key) {
  return $_mb_73(self, key);
}
function $_mb_249(self, key) {
  return $_mb_73(self, key);
}
function $_mb_250(self, index) {
  return $_mb_73(self, index);
}
function $_mb_251(self, key, value) {
  $_mb_74(self, key, value);
}
function $_mb_252(self, args) {
  return $_mb_75(self, args);
}
function $_mb_253(self, args) {
  return $_mb_75(self, args);
}
function $_mb_254(self, args) {
  return $_mb_75(self, args);
}
function $_mb_255(self, args) {
  return $_mb_75(self, args);
}
function $_mb_256(self, key, args) {
  return $_mb_76(self, key, args);
}
function $_mb_257(self, key, args) {
  return $_mb_76(self, key, args);
}
function $_mb_258(self, args) {
  return $_mb_77(self, args);
}
function $_mb_259(op, map_ok) {
  const res = new $_mb_82(new $_mb_84($_mb_81()));
  $_mb_80(op, (v) => {
    res.val = new $_mb_84(v);
  }, (e) => {
    res.val = new $_mb_83(new $_mb_14(e));
  });
  const _bind$3 = res.val;
  if (_bind$3.$tag === 1) {
    const _Ok = _bind$3;
    const _v = _Ok._0;
    return new $_mb_86(map_ok(_v));
  } else {
    const _Err = _bind$3;
    const _e = _Err._0;
    return new $_mb_85(_e);
  }
}
function $_mb_260(op, map_ok$46$opt) {
  let map_ok;
  if (map_ok$46$opt === undefined) {
    map_ok = $_mb_246;
  } else {
    const _Some = map_ok$46$opt;
    map_ok = _Some;
  }
  return $_mb_259(op, map_ok);
}
function $_mb_261(self, key, value) {
  $_mb_74(self, key, value);
}
function $_mb_262(self, key, value) {
  $_mb_74(self, key, value);
}
function $_mb_128() {
  return $_mb_79();
}
function $_mb_263(self) {
  const _Error_ = self;
  const _inner = _Error_._0;
  const cause = $_mb_93(_inner);
  return !$_mb_89(cause) ? new $_mb_49(cause) : $_mb_48;
}
function $_mb_192(self, logger) {
  logger.method_table.method_0(logger.self, "@js.Error: ");
  const _Error_ = self;
  const _inner = _Error_._0;
  $_mb_194(logger, _inner);
  const _bind$3 = $_mb_263(self);
  if (_bind$3.$tag === 1) {
    const _Some = _bind$3;
    const _cause_inner = _Some._0;
    logger.method_table.method_0(logger.self, "\n  caused by:\n");
    $_mb_194(logger, _cause_inner);
    return;
  } else {
    return;
  }
}
function $_mb_264(target, key) {
  return $_mb_249(target, key);
}
function $_mb_265(target, key) {
  return $_mb_248(target, key);
}
function $_mb_266(v) {
  return !$_mb_88(v) && !$_mb_89(v);
}
function $_mb_142(target, name, args) {
  return $_mb_256(target, name, args);
}
function $_mb_267(target, name, args) {
  $_mb_142(target, name, args);
}
function $_mb_136(name) {
  return $_mb_264($_mb_127, name);
}
function $_mb_268(selector, parent) {
  const elements = $_mb_142(parent, "querySelectorAll", [selector]);
  const _p$2 = $_mb_247(elements, "length");
  if (_p$2 <= 0) {
    return new $_mb_17([], 0);
  } else {
    const _p$3 = $_mb_200(_p$2);
    let _tmp$2 = 0;
    while (true) {
      const _p$4 = _tmp$2;
      if (_p$4 < _p$2) {
        const _p$5 = $_mb_250(elements, _p$4);
        _p$3.buf[_p$4] = _p$5;
        _tmp$2 = _p$4 + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return _p$3;
  }
}
function $_mb_269(selector, parent$46$opt) {
  let parent;
  if (parent$46$opt.$tag === 1) {
    const _Some = parent$46$opt;
    parent = _Some._0;
  } else {
    parent = $_mb_136("document");
  }
  return $_mb_268(selector, parent);
}
function $_mb_270(target, event, listener, passive) {
  const options = $_mb_78();
  $_mb_261(options, "passive", passive);
  $_mb_267(target, "addEventListener", [event, listener, options]);
}
function $_mb_271(op) {
  return $_mb_260(op, undefined);
}
function $_mb_272(op, _cont, _err_cont) {
  const _tmp$2 = $_mb_136("Promise");
  const _bind$3 = $_mb_271(op);
  let _tmp$3;
  if (_bind$3.$tag === 1) {
    const _ok = _bind$3;
    _tmp$3 = _ok._0;
  } else {
    return _bind$3;
  }
  const pending = $_mb_142(_tmp$2, "resolve", [_tmp$3]);
  return $_mb_243(pending, $_mb_95, _cont, _err_cont);
}
function $_mb_154() {
  return $_mb_136("undefined");
}
function $_mb_137(target, key) {
  return $_mb_266(target) ? $_mb_264(target, key) : $_mb_154();
}
function $_mb_273(work) {
  return $_mb_245(work, $_mb_98);
}
function $_mb_139(name, args) {
  return $_mb_258($_mb_136(name), args);
}
function $_mb_134(item) {
  return item;
}
function $_mb_274(item) {
  return item;
}
function $_mb_156(item) {
  return item;
}
function $_mb_275(item) {
  return item;
}
function $_mb_132(item) {
  return item;
}
function $_mb_159(fields) {
  const result = $_mb_78();
  const _bind$3 = fields.len;
  const _bind$4 = fields.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const _foreach_element = _bind$4[_];
      const _key = _foreach_element._0;
      const _value = _foreach_element._1;
      $_mb_262(result, _key, _value);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return result;
}
function $_mb_131(item) {
  return $_mb_255($_mb_136("Boolean"), [item]);
}
function $_mb_276(item) {
  return $_mb_253($_mb_136("String"), [item]);
}
function $_mb_277(item) {
  return $_mb_257($_mb_136("Array"), "isArray", [item]);
}
function $_mb_278(item, limit) {
  if (!$_mb_277(item)) {
    return new $_mb_17([], 0);
  }
  const n = $_mb_247(item, "length");
  const _p$2 = n < limit ? n : limit;
  if (_p$2 <= 0) {
    return new $_mb_17([], 0);
  } else {
    const _p$3 = $_mb_200(_p$2);
    let _tmp$2 = 0;
    while (true) {
      const _p$4 = _tmp$2;
      if (_p$4 < _p$2) {
        const _p$5 = $_mb_250(item, _p$4);
        _p$3.buf[_p$4] = _p$5;
        _tmp$2 = _p$4 + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return _p$3;
  }
}
function $_mb_279(item) {
  return $_mb_254($_mb_136("Number"), [item]);
}
function $_mb_133(left, right) {
  if ($_mb_90(left) && $_mb_90(right)) {
    return $_mb_279(left) === $_mb_279(right);
  }
  return $_mb_257($_mb_136("Object"), "is", [left, right]);
}
function $_mb_280(left, right) {
  return $_mb_91(left) || $_mb_91(right) ? $_mb_134(`${$_mb_276(left)}${$_mb_276(right)}`) : $_mb_275($_mb_279(left) + $_mb_279(right));
}
function $_mb_160(value) {
  return $_mb_278($_mb_142($_mb_136("Array"), "from", [value]), 2147483647);
}
function $_mb_281(items) {
  return $_mb_134(items);
}
function $_mb_282(items) {
  return $_mb_142($_mb_281(items), "flat", []);
}
function $_mb_283(items) {
  return $_mb_142($_mb_136("Object"), "assign", items);
}
function $_mb_151(source, key) {
  return $_mb_266(source) ? $_mb_249(source, $_mb_276(key)) : $_mb_154();
}
function $_mb_153(target, key, value) {
  $_mb_251(target, key, value);
  return value;
}
function $_mb_284(target, key, read) {
  return $_mb_142($_mb_136("Object"), "defineProperty", [target, $_mb_134(key), $_mb_159(new $_mb_3([{ _0: "get", _1: read }, { _0: "enumerable", _1: $_mb_132(true) }, { _0: "configurable", _1: $_mb_132(true) }], 3))]);
}
function $_mb_162(item, other) {
  return $_mb_131(item) ? item : other();
}
function $_mb_150(item, other) {
  return $_mb_266(item) ? item : other();
}
function $_mb_141(item, next) {
  return $_mb_131(item) ? next() : item;
}
function $_mb_158(item, other) {
  return $_mb_89(item) ? other() : item;
}
function $_mb_149(callable, args) {
  return $_mb_252(callable, args);
}
function $_mb_285(target, key, args) {
  return $_mb_266($_mb_137(target, key)) ? $_mb_142(target, key, args) : $_mb_154();
}
function $_mb_286(callable, args) {
  return $_mb_266(callable) ? $_mb_252(callable, args) : $_mb_154();
}
function $_mb_135(value) {
  return $_mb_91(value) ? "string" : $_mb_87(value) ? "boolean" : $_mb_90(value) ? "number" : $_mb_89(value) ? "undefined" : $_mb_92(value) ? "symbol" : !$_mb_88(value) && $_mb_266($_mb_137(value, "call")) ? "function" : "object";
}
function $_mb_287(value, size, arg_2) {
  const weight = $_mb_158(arg_2, () => $_mb_156(400));
  $_mb_155.canvas = $_mb_162($_mb_155.canvas, () => $_mb_142($_mb_142($_mb_136("document"), "createElement", [$_mb_134("canvas")]), "getContext", [$_mb_134("2d")]));
  $_mb_155.canvas;
  if ($_mb_131($_mb_132(!$_mb_131($_mb_155.canvas)))) {
    return $_mb_275($_mb_279($_mb_275($_mb_279($_mb_137($_mb_142($_mb_136("Array"), "from", [value]), "length")) * $_mb_279(size))) * $_mb_279($_mb_275(0.7)));
  }
  $_mb_153($_mb_155.canvas, "font", $_mb_134(`${$_mb_276(weight)} ${$_mb_276(size)}px system-ui, -apple-system, \"PingFang SC\", sans-serif`));
  return $_mb_137($_mb_142($_mb_155.canvas, "measureText", [value]), "width");
}
function $_mb_288(value, width, size) {
  return $_mb_142($_mb_142($_mb_142($_mb_149($_mb_136("String"), [value]), "split", [$_mb_134("\n")]), "flatMap", [$_mb_134((paragraph) => {
    const parts = $_mb_131($_mb_142($_mb_139("RegExp", [$_mb_134("\\s"), $_mb_134("")]), "test", [paragraph])) ? $_mb_142(paragraph, "split", [$_mb_139("RegExp", [$_mb_134("\\s+"), $_mb_134("")])]) : $_mb_142($_mb_136("Array"), "from", [paragraph]);
    const joiner = $_mb_131($_mb_142($_mb_139("RegExp", [$_mb_134("\\s"), $_mb_134("")]), "test", [paragraph])) ? $_mb_134(" ") : $_mb_134("");
    const lines = $_mb_281([]);
    let line = $_mb_134("");
    const _bind$3 = $_mb_160(parts);
    const _bind$4 = _bind$3.len;
    const _bind$5 = _bind$3.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$4) {
        const part = _bind$5[_];
        const candidate = $_mb_131(line) ? $_mb_280($_mb_280(line, joiner), part) : part;
        if ($_mb_131($_mb_141(line, () => $_mb_132($_mb_279($_mb_287(candidate, size, $_mb_154())) > $_mb_279(width))))) {
          $_mb_142(lines, "push", [line]);
          line = part;
          line;
        } else {
          line = candidate;
          line;
        }
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    $_mb_142(lines, "push", [line]);
    return lines;
  })]), "join", [$_mb_134("\n")]);
}
function $_mb_289(parent, number_value, arg_2) {
  const class_name = $_mb_158(arg_2, () => $_mb_134(""));
  const node = $_mb_149($_mb_157, [$_mb_134("g"), $_mb_159(new $_mb_3([{ _0: "data-stage", _1: number_value }, { _0: "class", _1: class_name }], 2))]);
  $_mb_142(parent, "append", [node]);
  return node;
}
function $_mb_290(parent, x, y, w, h, title, arg_6, arg_7) {
  const detail = $_mb_158(arg_6, () => $_mb_134(""));
  const tone = $_mb_158(arg_7, () => $_mb_134("green"));
  $_mb_142(parent, "append", [$_mb_149($_mb_157, [$_mb_134("rect"), $_mb_159(new $_mb_3([{ _0: "x", _1: x }, { _0: "y", _1: y }, { _0: "width", _1: w }, { _0: "height", _1: h }, { _0: "rx", _1: $_mb_156(14) }, { _0: "class", _1: $_mb_134(`lv-box lv-${$_mb_276(tone)}`) }], 6))])]);
  const title_size = $_mb_142($_mb_136("Math"), "min", [$_mb_156(27), $_mb_275($_mb_279($_mb_275($_mb_279($_mb_156(27)) * $_mb_279($_mb_275($_mb_279(w) - $_mb_279($_mb_156(30)))))) / $_mb_279($_mb_142($_mb_136("Math"), "max", [$_mb_156(1), $_mb_287(title, $_mb_156(27), $_mb_156(650))])))]);
  $_mb_149($_mb_161, [parent, $_mb_280(x, $_mb_275($_mb_279(w) / $_mb_279($_mb_156(2)))), $_mb_280(y, $_mb_131(detail) ? $_mb_156(42) : $_mb_280($_mb_275($_mb_279(h) / $_mb_279($_mb_156(2))), $_mb_156(8))), title, title_size, $_mb_134("middle"), $_mb_134("lv-title")]);
  if ($_mb_131(detail)) {
    $_mb_149($_mb_161, [parent, $_mb_280(x, $_mb_275($_mb_279(w) / $_mb_279($_mb_156(2)))), $_mb_280(y, $_mb_156(82)), $_mb_288(detail, $_mb_275($_mb_279(w) - $_mb_279($_mb_156(28))), $_mb_156(23)), $_mb_156(23), $_mb_134("middle"), $_mb_134("lv-detail")]);
  }
  return $_mb_154();
}
function $_mb_291(parent, x1, y1, x2, y2, arg_5) {
  const label = $_mb_158(arg_5, () => $_mb_134(""));
  const d = $_mb_134(`M ${$_mb_276(x1)} ${$_mb_276(y1)} L ${$_mb_276(x2)} ${$_mb_276(y2)}`);
  $_mb_142(parent, "append", [$_mb_149($_mb_157, [$_mb_134("path"), $_mb_159(new $_mb_3([{ _0: "d", _1: d }, { _0: "class", _1: $_mb_134("lv-edge") }, { _0: "marker-end", _1: $_mb_134(`url(#${$_mb_276($_mb_142($_mb_142(parent, "closest", [$_mb_134("svg")]), "getAttribute", [$_mb_134("data-marker-id")]))})`) }], 3))])]);
  $_mb_142(parent, "append", [$_mb_149($_mb_157, [$_mb_134("path"), $_mb_159(new $_mb_3([{ _0: "d", _1: d }, { _0: "pathLength", _1: $_mb_156(100) }, { _0: "class", _1: $_mb_134("lv-signal") }], 3))])]);
  if ($_mb_131(label)) {
    $_mb_149($_mb_161, [parent, $_mb_275($_mb_279($_mb_280(x1, x2)) / $_mb_279($_mb_156(2))), $_mb_275($_mb_279($_mb_275($_mb_279($_mb_280(y1, y2)) / $_mb_279($_mb_156(2)))) - $_mb_279($_mb_156(14))), label, $_mb_156(18)]);
  }
  return $_mb_154();
}
function $_mb_292(visual, locale) {
  $_mb_155.marker = $_mb_280($_mb_155.marker, $_mb_156(1));
  const marker_id = $_mb_134(`lecture-arrow-${$_mb_276($_mb_155.marker)}`);
  const root = $_mb_149($_mb_157, [$_mb_134("svg"), $_mb_159(new $_mb_3([{ _0: "viewBox", _1: $_mb_134("0 0 1100 420") }, { _0: "role", _1: $_mb_134("img") }, { _0: "aria-label", _1: $_mb_149($_mb_148, [$_mb_162($_mb_137(visual, "alt"), () => $_mb_137(visual, "caption")), locale]) }, { _0: "data-marker-id", _1: marker_id }, { _0: "class", _1: $_mb_134(`lecture-svg lv-type-${$_mb_276($_mb_137(visual, "type"))}`) }], 5))]);
  const defs = $_mb_149($_mb_157, [$_mb_134("defs")]);
  const marker = $_mb_149($_mb_157, [$_mb_134("marker"), $_mb_159(new $_mb_3([{ _0: "id", _1: marker_id }, { _0: "viewBox", _1: $_mb_134("0 0 10 10") }, { _0: "refX", _1: $_mb_156(9) }, { _0: "refY", _1: $_mb_156(5) }, { _0: "markerWidth", _1: $_mb_156(7) }, { _0: "markerHeight", _1: $_mb_156(7) }, { _0: "orient", _1: $_mb_134("auto-start-reverse") }], 7))]);
  $_mb_142(marker, "append", [$_mb_149($_mb_157, [$_mb_134("path"), $_mb_159(new $_mb_3([{ _0: "d", _1: $_mb_134("M 0 0 L 10 5 L 0 10 z") }, { _0: "fill", _1: $_mb_134("#507c69") }], 2))])]);
  $_mb_142(defs, "append", [marker]);
  $_mb_142(root, "append", [defs]);
  const txt = $_mb_134((value) => $_mb_149($_mb_148, [value, locale]));
  if ($_mb_131($_mb_285($_mb_137($_mb_136("window"), "LunaWhiteboard"), "render", [root, visual, locale, $_mb_159(new $_mb_3([{ _0: "svg", _1: $_mb_157 }, { _0: "svgText", _1: $_mb_161 }, { _0: "stage", _1: $_mb_134($_mb_289) }, { _0: "arrow", _1: $_mb_134($_mb_291) }, { _0: "pick", _1: $_mb_148 }], 5))]))) {
    return root;
  }
  if ($_mb_131($_mb_285($_mb_137($_mb_136("window"), "LunaStudio"), "render", [root, visual, locale, $_mb_159(new $_mb_3([{ _0: "svg", _1: $_mb_157 }, { _0: "svgText", _1: $_mb_161 }, { _0: "stage", _1: $_mb_134($_mb_289) }, { _0: "arrow", _1: $_mb_134($_mb_291) }, { _0: "pick", _1: $_mb_148 }], 5))]))) {
    return root;
  }
  if ($_mb_131($_mb_132($_mb_133($_mb_137(visual, "type"), $_mb_134("flow"))))) {
    const items = $_mb_137(visual, "items");
    const gap = $_mb_156(42);
    const width = $_mb_142($_mb_136("Math"), "min", [$_mb_156(290), $_mb_275($_mb_279($_mb_275($_mb_279($_mb_156(1020)) - $_mb_279($_mb_275($_mb_279(gap) * $_mb_279($_mb_275($_mb_279($_mb_137(items, "length")) - $_mb_279($_mb_156(1)))))))) / $_mb_279($_mb_137(items, "length")))]);
    const left = $_mb_275($_mb_279($_mb_275($_mb_279($_mb_275($_mb_279($_mb_156(1100)) - $_mb_279($_mb_275($_mb_279(width) * $_mb_279($_mb_137(items, "length")))))) - $_mb_279($_mb_275($_mb_279(gap) * $_mb_279($_mb_275($_mb_279($_mb_137(items, "length")) - $_mb_279($_mb_156(1)))))))) / $_mb_279($_mb_156(2)));
    $_mb_142(items, "forEach", [$_mb_134((item, i) => {
      const g = $_mb_289(root, $_mb_280(i, $_mb_156(1)), $_mb_154());
      const x = $_mb_280(left, $_mb_275($_mb_279(i) * $_mb_279($_mb_280(width, gap))));
      $_mb_290(g, x, $_mb_156(120), width, $_mb_156(156), $_mb_149(txt, [$_mb_137(item, "title")]), $_mb_149(txt, [$_mb_137(item, "detail")]), $_mb_162($_mb_137(item, "tone"), () => $_mb_134("green")));
      if ($_mb_131(i)) {
        $_mb_291(g, $_mb_280($_mb_275($_mb_279(x) - $_mb_279(gap)), $_mb_156(7)), $_mb_156(198), $_mb_275($_mb_279(x) - $_mb_279($_mb_156(8))), $_mb_156(198), $_mb_154());
      }
      return $_mb_154();
    })]);
  } else {
    if ($_mb_131($_mb_132($_mb_133($_mb_137(visual, "type"), $_mb_134("compare"))))) {
      const cols = $_mb_137(visual, "columns");
      const width = $_mb_275($_mb_279($_mb_275($_mb_279($_mb_156(1040)) - $_mb_279($_mb_275($_mb_279($_mb_275($_mb_279($_mb_137(cols, "length")) - $_mb_279($_mb_156(1)))) * $_mb_279($_mb_156(26)))))) / $_mb_279($_mb_137(cols, "length")));
      $_mb_142(cols, "forEach", [$_mb_134((col, i) => {
        const g = $_mb_289(root, $_mb_280(i, $_mb_156(1)), $_mb_154());
        const x = $_mb_280($_mb_156(30), $_mb_275($_mb_279(i) * $_mb_279($_mb_280(width, $_mb_156(26)))));
        const colors = $_mb_281([$_mb_134("#7965c7"), $_mb_134("#338ea7"), $_mb_134("#26947e")]);
        $_mb_142(g, "append", [$_mb_149($_mb_157, [$_mb_134("rect"), $_mb_159(new $_mb_3([{ _0: "x", _1: x }, { _0: "y", _1: $_mb_156(35) }, { _0: "width", _1: width }, { _0: "height", _1: $_mb_156(5) }, { _0: "fill", _1: $_mb_151(colors, $_mb_275($_mb_204($_mb_279(i), $_mb_279($_mb_156(3))))) }], 5))])]);
        $_mb_149($_mb_161, [g, x, $_mb_156(83), $_mb_142($_mb_149($_mb_136("String"), [$_mb_280(i, $_mb_156(1))]), "padStart", [$_mb_156(2), $_mb_134("0")]), $_mb_156(18), $_mb_134("start"), $_mb_134("lv-comparison-index")]);
        $_mb_149($_mb_161, [g, $_mb_280(x, $_mb_156(35)), $_mb_156(83), $_mb_149(txt, [$_mb_137(col, "title")]), $_mb_142($_mb_136("Math"), "min", [$_mb_156(27), $_mb_275($_mb_279($_mb_275($_mb_279($_mb_156(27)) * $_mb_279($_mb_275($_mb_279(width) - $_mb_279($_mb_156(42)))))) / $_mb_279($_mb_142($_mb_136("Math"), "max", [$_mb_156(1), $_mb_287($_mb_149(txt, [$_mb_137(col, "title")]), $_mb_156(27), $_mb_156(650))])))]), $_mb_134("start"), $_mb_134("lv-title")]);
        $_mb_142($_mb_162($_mb_137(col, "lines"), () => $_mb_281([])), "forEach", [$_mb_134((line, j) => {
          $_mb_149($_mb_161, [g, $_mb_280(x, $_mb_156(5)), $_mb_280($_mb_156(157), $_mb_275($_mb_279(j) * $_mb_279($_mb_156(78)))), $_mb_288($_mb_149(txt, [line]), $_mb_275($_mb_279(width) - $_mb_279($_mb_156(12))), $_mb_131($_mb_137(col, "mono")) ? $_mb_156(22) : $_mb_156(25)), $_mb_131($_mb_137(col, "mono")) ? $_mb_156(22) : $_mb_156(25), $_mb_134("start"), $_mb_131($_mb_137(col, "mono")) ? $_mb_134("lv-mono") : $_mb_134("")]);
          return $_mb_154();
        })]);
        return $_mb_154();
      })]);
    } else {
      if ($_mb_131($_mb_132($_mb_133($_mb_137(visual, "type"), $_mb_134("tokens"))))) {
        const g1 = $_mb_289(root, $_mb_156(1), $_mb_154());
        $_mb_149($_mb_161, [g1, $_mb_156(550), $_mb_156(62), $_mb_149(txt, [$_mb_137(visual, "sentence")]), $_mb_156(32)]);
        const pieces = $_mb_137(visual, "pieces");
        const width = $_mb_142($_mb_136("Math"), "min", [$_mb_156(168), $_mb_275($_mb_279($_mb_156(990)) / $_mb_279($_mb_137(pieces, "length")))]);
        const left = $_mb_275($_mb_279($_mb_275($_mb_279($_mb_156(1100)) - $_mb_279($_mb_275($_mb_279($_mb_137(pieces, "length")) * $_mb_279(width))))) / $_mb_279($_mb_156(2)));
        $_mb_142(pieces, "forEach", [$_mb_134((part, i) => {
          const g = $_mb_289(root, $_mb_280(i, $_mb_156(2)), $_mb_134("lv-token"));
          const x = $_mb_280(left, $_mb_275($_mb_279(i) * $_mb_279(width)));
          $_mb_290(g, $_mb_280(x, $_mb_156(5)), $_mb_156(132), $_mb_275($_mb_279(width) - $_mb_279($_mb_156(10))), $_mb_156(98), $_mb_149(txt, [part]), $_mb_154(), $_mb_154());
          $_mb_149($_mb_161, [g, $_mb_280(x, $_mb_275($_mb_279(width) / $_mb_279($_mb_156(2)))), $_mb_156(278), $_mb_149($_mb_136("String"), [$_mb_150($_mb_151($_mb_137(visual, "ids"), i), () => $_mb_134(`ID ${$_mb_276($_mb_280(i, $_mb_156(1)))}`))]), $_mb_156(22), $_mb_134("middle"), $_mb_134("lv-mono")]);
          return $_mb_154();
        })]);
        const last = $_mb_289(root, $_mb_280($_mb_137(pieces, "length"), $_mb_156(2)), $_mb_154());
        $_mb_149($_mb_161, [last, $_mb_156(550), $_mb_156(365), $_mb_149(txt, [$_mb_137(visual, "result")]), $_mb_156(26)]);
      } else {
        if ($_mb_131($_mb_132($_mb_133($_mb_137(visual, "type"), $_mb_134("prediction"))))) {
          const g1 = $_mb_289(root, $_mb_156(1), $_mb_154());
          $_mb_290(g1, $_mb_156(32), $_mb_156(120), $_mb_156(390), $_mb_156(150), $_mb_149(txt, [$_mb_137(visual, "context")]), $_mb_149(txt, [$_mb_137(visual, "contextDetail")]), $_mb_154());
          $_mb_142($_mb_137(visual, "candidates"), "forEach", [$_mb_134((item, i) => {
            const g = $_mb_289(root, $_mb_156(2), $_mb_154());
            const y = $_mb_280($_mb_156(80), $_mb_275($_mb_279(i) * $_mb_279($_mb_156(86))));
            $_mb_149($_mb_161, [g, $_mb_156(460), $_mb_280(y, $_mb_156(29)), $_mb_149(txt, [$_mb_137(item, "label")]), $_mb_156(25), $_mb_134("start")]);
            $_mb_142(g, "append", [$_mb_149($_mb_157, [$_mb_134("rect"), $_mb_159(new $_mb_3([{ _0: "x", _1: $_mb_156(610) }, { _0: "y", _1: y }, { _0: "width", _1: $_mb_275($_mb_279($_mb_156(350)) * $_mb_279($_mb_137(item, "value"))) }, { _0: "height", _1: $_mb_156(42) }, { _0: "rx", _1: $_mb_156(6) }, { _0: "class", _1: $_mb_134("lv-bar") }], 6))])]);
            $_mb_149($_mb_161, [g, $_mb_156(1010), $_mb_280(y, $_mb_156(30)), $_mb_134(`${$_mb_276($_mb_142($_mb_136("Math"), "round", [$_mb_275($_mb_279($_mb_137(item, "value")) * $_mb_279($_mb_156(100)))]))}%`), $_mb_156(25)]);
            return $_mb_154();
          })]);
          const g3 = $_mb_289(root, $_mb_156(3), $_mb_154());
          $_mb_290(g3, $_mb_156(320), $_mb_156(318), $_mb_156(460), $_mb_156(72), $_mb_149(txt, [$_mb_137(visual, "result")]), $_mb_134(""), $_mb_134("gold"));
        } else {
          if ($_mb_131($_mb_132($_mb_133($_mb_137(visual, "type"), $_mb_134("graph"))))) {
            const _bind$3 = $_mb_160($_mb_162($_mb_137(visual, "edges"), () => $_mb_281([])));
            const _bind$4 = _bind$3.len;
            const _bind$5 = _bind$3.buf;
            let _tmp$2 = 0;
            while (true) {
              const _ = _tmp$2;
              if (_ < _bind$4) {
                const edge = _bind$5[_];
                _L: {
                  const g = $_mb_289(root, $_mb_162($_mb_137(edge, "step"), () => $_mb_156(1)), $_mb_154());
                  const a = $_mb_142($_mb_137(visual, "nodes"), "find", [$_mb_134((n) => $_mb_132($_mb_133($_mb_137(n, "id"), $_mb_137(edge, "from"))))]);
                  const b = $_mb_142($_mb_137(visual, "nodes"), "find", [$_mb_134((n) => $_mb_132($_mb_133($_mb_137(n, "id"), $_mb_137(edge, "to"))))]);
                  if ($_mb_131($_mb_162($_mb_132(!$_mb_131(a)), () => $_mb_132(!$_mb_131(b))))) {
                    break _L;
                  }
                  const horizontal = $_mb_132($_mb_279($_mb_142($_mb_136("Math"), "abs", [$_mb_275($_mb_279($_mb_137(b, "x")) - $_mb_279($_mb_137(a, "x")))])) > $_mb_279($_mb_142($_mb_136("Math"), "abs", [$_mb_275($_mb_279($_mb_137(b, "y")) - $_mb_279($_mb_137(a, "y")))])));
                  const x1 = $_mb_280($_mb_280($_mb_137(a, "x"), $_mb_275($_mb_279($_mb_137(a, "w")) / $_mb_279($_mb_156(2)))), $_mb_131(horizontal) ? $_mb_275($_mb_279($_mb_275($_mb_279($_mb_142($_mb_136("Math"), "sign", [$_mb_275($_mb_279($_mb_137(b, "x")) - $_mb_279($_mb_137(a, "x")))])) * $_mb_279($_mb_137(a, "w")))) / $_mb_279($_mb_156(2))) : $_mb_156(0));
                  const y1 = $_mb_280($_mb_280($_mb_137(a, "y"), $_mb_275($_mb_279($_mb_137(a, "h")) / $_mb_279($_mb_156(2)))), $_mb_131(horizontal) ? $_mb_156(0) : $_mb_275($_mb_279($_mb_275($_mb_279($_mb_142($_mb_136("Math"), "sign", [$_mb_275($_mb_279($_mb_137(b, "y")) - $_mb_279($_mb_137(a, "y")))])) * $_mb_279($_mb_137(a, "h")))) / $_mb_279($_mb_156(2))));
                  const x2 = $_mb_275($_mb_279($_mb_280($_mb_137(b, "x"), $_mb_275($_mb_279($_mb_137(b, "w")) / $_mb_279($_mb_156(2))))) - $_mb_279($_mb_131(horizontal) ? $_mb_275($_mb_279($_mb_275($_mb_279($_mb_142($_mb_136("Math"), "sign", [$_mb_275($_mb_279($_mb_137(b, "x")) - $_mb_279($_mb_137(a, "x")))])) * $_mb_279($_mb_137(b, "w")))) / $_mb_279($_mb_156(2))) : $_mb_156(0)));
                  const y2 = $_mb_275($_mb_279($_mb_280($_mb_137(b, "y"), $_mb_275($_mb_279($_mb_137(b, "h")) / $_mb_279($_mb_156(2))))) - $_mb_279($_mb_131(horizontal) ? $_mb_156(0) : $_mb_275($_mb_279($_mb_275($_mb_279($_mb_142($_mb_136("Math"), "sign", [$_mb_275($_mb_279($_mb_137(b, "y")) - $_mb_279($_mb_137(a, "y")))])) * $_mb_279($_mb_137(b, "h")))) / $_mb_279($_mb_156(2)))));
                  $_mb_291(g, x1, y1, x2, y2, $_mb_149(txt, [$_mb_137(edge, "label")]));
                  break _L;
                }
                _tmp$2 = _ + 1 | 0;
                continue;
              } else {
                break;
              }
            }
            const _bind$6 = $_mb_160($_mb_137(visual, "nodes"));
            const _bind$7 = _bind$6.len;
            const _bind$8 = _bind$6.buf;
            let _tmp$3 = 0;
            while (true) {
              const _ = _tmp$3;
              if (_ < _bind$7) {
                const node = _bind$8[_];
                const g = $_mb_289(root, $_mb_162($_mb_137(node, "step"), () => $_mb_156(1)), $_mb_154());
                $_mb_290(g, $_mb_137(node, "x"), $_mb_137(node, "y"), $_mb_137(node, "w"), $_mb_137(node, "h"), $_mb_149(txt, [$_mb_137(node, "title")]), $_mb_149(txt, [$_mb_137(node, "detail")]), $_mb_162($_mb_137(node, "tone"), () => $_mb_134("green")));
                _tmp$3 = _ + 1 | 0;
                continue;
              } else {
                break;
              }
            }
          } else {
            if ($_mb_131($_mb_132($_mb_133($_mb_137(visual, "type"), $_mb_134("timeline"))))) {
              const x = $_mb_156(70);
              const unit = $_mb_156(320);
              const g1 = $_mb_289(root, $_mb_156(1), $_mb_154());
              $_mb_291(g1, x, $_mb_156(270), $_mb_156(1030), $_mb_156(270), $_mb_154());
              $_mb_149($_mb_161, [g1, x, $_mb_156(315), $_mb_134("0"), $_mb_156(24)]);
              $_mb_149($_mb_161, [g1, $_mb_156(1030), $_mb_156(315), $_mb_134("t"), $_mb_156(24)]);
              const g2 = $_mb_289(root, $_mb_156(2), $_mb_154());
              $_mb_142(g2, "append", [$_mb_149($_mb_157, [$_mb_134("rect"), $_mb_159(new $_mb_3([{ _0: "x", _1: x }, { _0: "y", _1: $_mb_156(120) }, { _0: "width", _1: $_mb_275($_mb_279($_mb_275(0.8)) * $_mb_279(unit)) }, { _0: "height", _1: $_mb_156(80) }, { _0: "rx", _1: $_mb_156(10) }, { _0: "class", _1: $_mb_134("lv-wait lv-bar") }], 6))])]);
              $_mb_149($_mb_161, [g2, $_mb_280(x, $_mb_275($_mb_279($_mb_275(0.4)) * $_mb_279(unit))), $_mb_156(164), $_mb_149(txt, [$_mb_137(visual, "wait")]), $_mb_156(24)]);
              $_mb_149($_mb_161, [g2, $_mb_280(x, $_mb_275($_mb_279($_mb_275(0.8)) * $_mb_279(unit))), $_mb_156(245), $_mb_134("0.8 s"), $_mb_156(24)]);
              const g3 = $_mb_289(root, $_mb_156(3), $_mb_154());
              $_mb_142(g3, "append", [$_mb_149($_mb_157, [$_mb_134("rect"), $_mb_159(new $_mb_3([{ _0: "x", _1: $_mb_280(x, $_mb_275($_mb_279($_mb_275(0.8)) * $_mb_279(unit))) }, { _0: "y", _1: $_mb_156(120) }, { _0: "width", _1: $_mb_275($_mb_279($_mb_156(2)) * $_mb_279(unit)) }, { _0: "height", _1: $_mb_156(80) }, { _0: "rx", _1: $_mb_156(10) }, { _0: "class", _1: $_mb_134("lv-bar") }], 6))])]);
              $_mb_149($_mb_161, [g3, $_mb_280(x, $_mb_275($_mb_279($_mb_275(1.8)) * $_mb_279(unit))), $_mb_156(164), $_mb_149(txt, [$_mb_137(visual, "decode")]), $_mb_156(24)]);
              $_mb_149($_mb_161, [g3, $_mb_280(x, $_mb_275($_mb_279($_mb_275(2.8)) * $_mb_279(unit))), $_mb_156(245), $_mb_134("2.8 s"), $_mb_156(24)]);
              let _tmp$2 = $_mb_156(0);
              while (true) {
                const i = _tmp$2;
                if ($_mb_131($_mb_132($_mb_279(i) < $_mb_279($_mb_156(21))))) {
                  const dot = $_mb_289(root, $_mb_156(3), $_mb_154());
                  $_mb_142(dot, "append", [$_mb_149($_mb_157, [$_mb_134("circle"), $_mb_159(new $_mb_3([{ _0: "cx", _1: $_mb_280($_mb_280(x, $_mb_275($_mb_279($_mb_275(0.8)) * $_mb_279(unit))), $_mb_275($_mb_279(i) * $_mb_279($_mb_156(32)))) }, { _0: "cy", _1: $_mb_156(218) }, { _0: "r", _1: $_mb_156(4) }, { _0: "class", _1: $_mb_134("lv-dot") }], 4))])]);
                  _tmp$2 = $_mb_275($_mb_279(i) + 1);
                  continue;
                } else {
                  break;
                }
              }
              const g4 = $_mb_289(root, $_mb_156(4), $_mb_154());
              $_mb_149($_mb_161, [g4, $_mb_156(550), $_mb_156(378), $_mb_149(txt, [$_mb_137(visual, "result")]), $_mb_156(27)]);
            } else {
              if ($_mb_131($_mb_132($_mb_133($_mb_137(visual, "type"), $_mb_134("lanes"))))) {
                const max = $_mb_162($_mb_137(visual, "max"), () => $_mb_142($_mb_136("Math"), "max", $_mb_282([$_mb_274($_mb_142($_mb_136("Array"), "from", [$_mb_142($_mb_137(visual, "rows"), "map", [$_mb_134((r) => $_mb_137(r, "value"))])]))])));
                $_mb_142($_mb_137(visual, "rows"), "forEach", [$_mb_134((row, i) => {
                  const g = $_mb_289(root, $_mb_280(i, $_mb_156(1)), $_mb_154());
                  const y = $_mb_280($_mb_156(60), $_mb_275($_mb_279(i) * $_mb_279($_mb_156(130))));
                  $_mb_149($_mb_161, [g, $_mb_156(30), $_mb_280(y, $_mb_156(38)), $_mb_149(txt, [$_mb_137(row, "label")]), $_mb_156(24), $_mb_134("start")]);
                  const x = $_mb_156(260);
                  const offset = new $_mb_100($_mb_156(0));
                  const parts = $_mb_162($_mb_137(row, "parts"), () => $_mb_281([$_mb_159(new $_mb_3([{ _0: "value", _1: $_mb_137(row, "value") }, { _0: "label", _1: $_mb_280($_mb_280($_mb_137(row, "value"), $_mb_134(" ")), $_mb_162($_mb_137(visual, "unit"), () => $_mb_134(""))) }], 2))]));
                  $_mb_142(parts, "forEach", [$_mb_134((part, j) => {
                    const width = $_mb_275($_mb_279($_mb_275($_mb_279($_mb_137(part, "value")) / $_mb_279(max))) * $_mb_279($_mb_156(750)));
                    $_mb_142(g, "append", [$_mb_149($_mb_157, [$_mb_134("rect"), $_mb_159(new $_mb_3([{ _0: "x", _1: $_mb_280(x, offset.val) }, { _0: "y", _1: y }, { _0: "width", _1: $_mb_142($_mb_136("Math"), "max", [$_mb_275($_mb_279(width) - $_mb_279($_mb_156(5))), $_mb_156(3)]) }, { _0: "height", _1: $_mb_156(70) }, { _0: "rx", _1: $_mb_156(8) }, { _0: "class", _1: $_mb_134(`lv-bar ${$_mb_276($_mb_131($_mb_275($_mb_204($_mb_279(j), $_mb_279($_mb_156(2))))) ? $_mb_134("lv-wait") : $_mb_134(""))}`) }], 6))])]);
                    $_mb_149($_mb_161, [g, $_mb_280($_mb_280(x, offset.val), $_mb_275($_mb_279(width) / $_mb_279($_mb_156(2)))), $_mb_280(y, $_mb_156(43)), $_mb_149(txt, [$_mb_137(part, "label")]), $_mb_156(22)]);
                    offset.val = $_mb_280(offset.val, width);
                    offset.val;
                    return $_mb_154();
                  })]);
                  return $_mb_154();
                })]);
              } else {
                if ($_mb_131($_mb_132($_mb_133($_mb_137(visual, "type"), $_mb_134("batch"))))) {
                  $_mb_149($_mb_161, [root, $_mb_156(80), $_mb_156(38), $_mb_149(txt, [$_mb_137(visual, "incoming")]), $_mb_156(24), $_mb_134("start")]);
                  $_mb_149($_mb_161, [root, $_mb_156(550), $_mb_156(38), $_mb_149(txt, [$_mb_137(visual, "engine")]), $_mb_156(24)]);
                  $_mb_149($_mb_161, [root, $_mb_156(930), $_mb_156(38), $_mb_149(txt, [$_mb_137(visual, "output")]), $_mb_156(24)]);
                  let _tmp$2 = $_mb_156(0);
                  while (true) {
                    const i = _tmp$2;
                    if ($_mb_131($_mb_132($_mb_279(i) < $_mb_279($_mb_156(6))))) {
                      const g = $_mb_289(root, $_mb_156(1), $_mb_154());
                      $_mb_290(g, $_mb_156(50), $_mb_280($_mb_156(68), $_mb_275($_mb_279(i) * $_mb_279($_mb_156(51)))), $_mb_156(205), $_mb_156(40), $_mb_134(`R${$_mb_276($_mb_280(i, $_mb_156(1)))}`), $_mb_134(""), $_mb_134("gray"));
                      _tmp$2 = $_mb_275($_mb_279(i) + 1);
                      continue;
                    } else {
                      break;
                    }
                  }
                  const g2 = $_mb_289(root, $_mb_156(2), $_mb_154());
                  $_mb_290(g2, $_mb_156(390), $_mb_156(112), $_mb_156(320), $_mb_156(186), $_mb_149(txt, [$_mb_137(visual, "batch")]), $_mb_149(txt, [$_mb_137(visual, "batchDetail")]), $_mb_154());
                  $_mb_291(g2, $_mb_156(270), $_mb_156(205), $_mb_156(378), $_mb_156(205), $_mb_154());
                  const g3 = $_mb_289(root, $_mb_156(3), $_mb_154());
                  $_mb_291(g3, $_mb_156(724), $_mb_156(205), $_mb_156(820), $_mb_156(205), $_mb_154());
                  $_mb_290(g3, $_mb_156(835), $_mb_156(112), $_mb_156(220), $_mb_156(186), $_mb_149(txt, [$_mb_137(visual, "result")]), $_mb_149(txt, [$_mb_137(visual, "resultDetail")]), $_mb_134("gold"));
                } else {
                  if ($_mb_131($_mb_132($_mb_133($_mb_137(visual, "type"), $_mb_134("diffusion"))))) {
                    const labels = $_mb_137(visual, "labels");
                    let _tmp$2 = $_mb_156(0);
                    while (true) {
                      const i = _tmp$2;
                      if ($_mb_131($_mb_132($_mb_279(i) < $_mb_279($_mb_156(4))))) {
                        const g = $_mb_289(root, $_mb_280(i, $_mb_156(1)), $_mb_154());
                        const x = $_mb_280($_mb_156(20), $_mb_275($_mb_279(i) * $_mb_279($_mb_156(275))));
                        $_mb_142(g, "append", [$_mb_149($_mb_157, [$_mb_134("rect"), $_mb_159(new $_mb_3([{ _0: "x", _1: x }, { _0: "y", _1: $_mb_156(56) }, { _0: "width", _1: $_mb_156(240) }, { _0: "height", _1: $_mb_156(240) }, { _0: "rx", _1: $_mb_156(12) }, { _0: "fill", _1: $_mb_134("#edf2eb") }], 6))])]);
                        const picture = $_mb_149($_mb_157, [$_mb_134("g"), $_mb_159(new $_mb_3([{ _0: "opacity", _1: $_mb_275($_mb_279(i) / $_mb_279($_mb_156(3))) }], 1))]);
                        $_mb_142(picture, "append", [$_mb_149($_mb_157, [$_mb_134("circle"), $_mb_159(new $_mb_3([{ _0: "cx", _1: $_mb_280(x, $_mb_156(180)) }, { _0: "cy", _1: $_mb_156(108) }, { _0: "r", _1: $_mb_156(28) }, { _0: "fill", _1: $_mb_134("#e6ac54") }], 4))]), $_mb_149($_mb_157, [$_mb_134("path"), $_mb_159(new $_mb_3([{ _0: "d", _1: $_mb_134(`M${$_mb_276($_mb_280(x, $_mb_156(10)))} 286 L${$_mb_276($_mb_280(x, $_mb_156(85)))} 148 L${$_mb_276($_mb_280(x, $_mb_156(150)))} 235 L${$_mb_276($_mb_280(x, $_mb_156(193)))} 184 L${$_mb_276($_mb_280(x, $_mb_156(230)))} 286 Z`) }, { _0: "fill", _1: $_mb_134("#548970") }], 2))])]);
                        $_mb_142(g, "append", [picture]);
                        const noise = $_mb_149($_mb_157, [$_mb_134("g"), $_mb_159(new $_mb_3([{ _0: "class", _1: $_mb_131(i) ? $_mb_134("lv-denoise") : $_mb_134("") }], 1))]);
                        $_mb_142(g, "append", [noise]);
                        let _tmp$3 = $_mb_156(0);
                        while (true) {
                          const k = _tmp$3;
                          if ($_mb_131($_mb_132($_mb_279(k) < $_mb_279($_mb_156(150))))) {
                            const hash = $_mb_275($_mb_204($_mb_279($_mb_280($_mb_275($_mb_279(k) * $_mb_279($_mb_156(7919))), $_mb_156(104729))), $_mb_279($_mb_156(997))));
                            $_mb_142(noise, "append", [$_mb_149($_mb_157, [$_mb_134("rect"), $_mb_159(new $_mb_3([{ _0: "x", _1: $_mb_280(x, $_mb_275($_mb_279($_mb_275($_mb_204($_mb_279(hash), $_mb_279($_mb_156(23))))) * $_mb_279($_mb_156(10)))) }, { _0: "y", _1: $_mb_280($_mb_156(58), $_mb_275($_mb_279($_mb_275($_mb_204($_mb_279($_mb_275($_mb_279(hash) * $_mb_279($_mb_156(31)))), $_mb_279($_mb_156(23))))) * $_mb_279($_mb_156(10)))) }, { _0: "width", _1: $_mb_156(10) }, { _0: "height", _1: $_mb_156(10) }, { _0: "opacity", _1: $_mb_275($_mb_279($_mb_275($_mb_279($_mb_275($_mb_279($_mb_156(3)) - $_mb_279(i))) / $_mb_279($_mb_156(3)))) * $_mb_279($_mb_275(0.8))) }, { _0: "fill", _1: $_mb_131($_mb_275($_mb_204($_mb_279(k), $_mb_279($_mb_156(2))))) ? $_mb_134("#526a64") : $_mb_134("#cad7cb") }], 6))])]);
                            _tmp$3 = $_mb_275($_mb_279(k) + 1);
                            continue;
                          } else {
                            break;
                          }
                        }
                        $_mb_149($_mb_161, [g, $_mb_280(x, $_mb_156(120)), $_mb_156(342), $_mb_149(txt, [$_mb_151(labels, i)]), $_mb_156(24)]);
                        if ($_mb_131(i)) {
                          $_mb_291(g, $_mb_275($_mb_279(x) - $_mb_279($_mb_156(24))), $_mb_156(175), $_mb_275($_mb_279(x) - $_mb_279($_mb_156(5))), $_mb_156(175), $_mb_154());
                        }
                        _tmp$2 = $_mb_275($_mb_279(i) + 1);
                        continue;
                      } else {
                        break;
                      }
                    }
                  } else {
                    if ($_mb_131($_mb_132($_mb_133($_mb_137(visual, "type"), $_mb_134("protein"))))) {
                      const g1 = $_mb_289(root, $_mb_156(1), $_mb_154());
                      $_mb_290(g1, $_mb_156(20), $_mb_156(140), $_mb_156(320), $_mb_156(125), $_mb_134("M A K L V F …"), $_mb_149(txt, [$_mb_137(visual, "sequence")]), $_mb_154());
                      const g2 = $_mb_289(root, $_mb_156(2), $_mb_154());
                      $_mb_291(g2, $_mb_156(358), $_mb_156(205), $_mb_156(490), $_mb_156(205), $_mb_134("AlphaFold"));
                      const g3 = $_mb_289(root, $_mb_156(3), $_mb_154());
                      $_mb_142(g3, "append", [$_mb_149($_mb_157, [$_mb_134("path"), $_mb_159(new $_mb_3([{ _0: "d", _1: $_mb_134("M565 260 C510 60 750 20 810 150 C855 250 600 350 690 120 C760 -20 985 140 880 285 C800 400 650 255 1000 230") }, { _0: "class", _1: $_mb_134("lv-ribbon") }, { _0: "pathLength", _1: $_mb_156(100) }], 3))])]);
                      $_mb_149($_mb_161, [g3, $_mb_156(790), $_mb_156(365), $_mb_149(txt, [$_mb_137(visual, "structure")]), $_mb_156(26)]);
                    } else {
                      if ($_mb_131($_mb_132($_mb_133($_mb_137(visual, "type"), $_mb_134("weights"))))) {
                        const values = $_mb_281([$_mb_281([$_mb_134("0.12"), $_mb_134("0.40"), $_mb_134("−0.70"), $_mb_134("0.25"), $_mb_134("0.10"), $_mb_134("−0.32")]), $_mb_281([$_mb_134("0.15"), $_mb_134("0.36"), $_mb_134("−0.67"), $_mb_134("0.29"), $_mb_134("0.08"), $_mb_134("−0.30")])]);
                        $_mb_142($_mb_281([$_mb_156(0), $_mb_156(1)]), "forEach", [$_mb_134((version) => {
                          const g = $_mb_289(root, $_mb_131(version) ? $_mb_156(3) : $_mb_156(1), $_mb_154());
                          const left = $_mb_131(version) ? $_mb_156(675) : $_mb_156(40);
                          $_mb_149($_mb_161, [g, $_mb_280(left, $_mb_156(180)), $_mb_156(55), $_mb_149(txt, [$_mb_131(version) ? $_mb_137(visual, "after") : $_mb_137(visual, "before")]), $_mb_156(28)]);
                          $_mb_142($_mb_151(values, version), "forEach", [$_mb_134((value, i) => {
                            const x = $_mb_280(left, $_mb_275($_mb_279($_mb_275($_mb_204($_mb_279(i), $_mb_279($_mb_156(3))))) * $_mb_279($_mb_156(125))));
                            const y = $_mb_280($_mb_156(95), $_mb_275($_mb_279($_mb_142($_mb_136("Math"), "floor", [$_mb_275($_mb_279(i) / $_mb_279($_mb_156(3)))])) * $_mb_279($_mb_156(110))));
                            $_mb_142(g, "append", [$_mb_149($_mb_157, [$_mb_134("rect"), $_mb_159(new $_mb_3([{ _0: "x", _1: x }, { _0: "y", _1: y }, { _0: "width", _1: $_mb_156(110) }, { _0: "height", _1: $_mb_156(90) }, { _0: "rx", _1: $_mb_156(10) }, { _0: "class", _1: $_mb_131(version) ? $_mb_134("lv-box lv-gold") : $_mb_134("lv-box") }], 6))])]);
                            $_mb_149($_mb_161, [g, $_mb_280(x, $_mb_156(55)), $_mb_280(y, $_mb_156(54)), value, $_mb_156(27), $_mb_134("middle"), $_mb_134("lv-mono")]);
                            return $_mb_154();
                          })]);
                          return $_mb_154();
                        })]);
                        const feedback = $_mb_289(root, $_mb_156(2), $_mb_154());
                        $_mb_291(feedback, $_mb_156(425), $_mb_156(185), $_mb_156(650), $_mb_156(185), $_mb_154());
                        $_mb_149($_mb_161, [feedback, $_mb_156(540), $_mb_156(125), $_mb_149(txt, [$_mb_137(visual, "feedback")]), $_mb_156(25)]);
                        $_mb_149($_mb_161, [feedback, $_mb_156(540), $_mb_156(335), $_mb_149(txt, [$_mb_137(visual, "result")]), $_mb_156(24)]);
                      } else {
                        if ($_mb_131($_mb_132($_mb_133($_mb_137(visual, "type"), $_mb_134("code"))))) {
                          $_mb_142($_mb_137(visual, "panels"), "forEach", [$_mb_134((panel, i) => {
                            const g = $_mb_289(root, $_mb_280(i, $_mb_156(1)), $_mb_154());
                            const x = $_mb_280($_mb_156(25), $_mb_275($_mb_279(i) * $_mb_279($_mb_156(550))));
                            $_mb_142(g, "append", [$_mb_149($_mb_157, [$_mb_134("rect"), $_mb_159(new $_mb_3([{ _0: "x", _1: x }, { _0: "y", _1: $_mb_156(30) }, { _0: "width", _1: $_mb_156(520) }, { _0: "height", _1: $_mb_156(345) }, { _0: "rx", _1: $_mb_156(14) }, { _0: "class", _1: $_mb_134("lv-code-bg") }], 6))])]);
                            $_mb_149($_mb_161, [g, $_mb_280(x, $_mb_156(24)), $_mb_156(77), $_mb_149(txt, [$_mb_137(panel, "title")]), $_mb_156(26), $_mb_134("start"), $_mb_134("lv-code-title")]);
                            $_mb_142($_mb_162($_mb_137(panel, "lines"), () => $_mb_281([])), "forEach", [$_mb_134((line, j) => $_mb_149($_mb_161, [g, $_mb_280(x, $_mb_156(24)), $_mb_280($_mb_156(137), $_mb_275($_mb_279(j) * $_mb_279($_mb_156(49)))), $_mb_149(txt, [line]), $_mb_156(22), $_mb_134("start"), $_mb_134("lv-code-text lv-mono")]))]);
                            return $_mb_154();
                          })]);
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  return root;
}
function $_mb_293(points, fraction) {
  const lengths = $_mb_142($_mb_142(points, "slice", [$_mb_156(1)]), "map", [$_mb_134((p, i) => $_mb_142($_mb_136("Math"), "hypot", [$_mb_275($_mb_279($_mb_151(p, $_mb_156(0))) - $_mb_279($_mb_151($_mb_151(points, i), $_mb_156(0)))), $_mb_275($_mb_279($_mb_151(p, $_mb_156(1))) - $_mb_279($_mb_151($_mb_151(points, i), $_mb_156(1))))]))]);
  let remaining = $_mb_275($_mb_279($_mb_142(lengths, "reduce", [$_mb_134((a, b) => $_mb_280(a, b)), $_mb_156(0)])) * $_mb_279($_mb_142($_mb_136("Math"), "max", [$_mb_156(0), $_mb_142($_mb_136("Math"), "min", [$_mb_156(1), fraction])])));
  let _tmp$2 = $_mb_156(0);
  while (true) {
    const i = _tmp$2;
    if ($_mb_131($_mb_132($_mb_279(i) < $_mb_279($_mb_137(lengths, "length"))))) {
      if ($_mb_131($_mb_132($_mb_279(remaining) <= $_mb_279($_mb_151(lengths, i))))) {
        const t = $_mb_131($_mb_151(lengths, i)) ? $_mb_275($_mb_279(remaining) / $_mb_279($_mb_151(lengths, i))) : $_mb_156(0);
        return $_mb_281([$_mb_280($_mb_151($_mb_151(points, i), $_mb_156(0)), $_mb_275($_mb_279($_mb_275($_mb_279($_mb_151($_mb_151(points, $_mb_280(i, $_mb_156(1))), $_mb_156(0))) - $_mb_279($_mb_151($_mb_151(points, i), $_mb_156(0))))) * $_mb_279(t))), $_mb_280($_mb_151($_mb_151(points, i), $_mb_156(1)), $_mb_275($_mb_279($_mb_275($_mb_279($_mb_151($_mb_151(points, $_mb_280(i, $_mb_156(1))), $_mb_156(1))) - $_mb_279($_mb_151($_mb_151(points, i), $_mb_156(1))))) * $_mb_279(t)))]);
      }
      remaining = $_mb_275($_mb_279(remaining) - $_mb_279($_mb_151(lengths, i)));
      remaining;
      _tmp$2 = $_mb_275($_mb_279(i) + 1);
      continue;
    } else {
      break;
    }
  }
  return $_mb_162($_mb_142(points, "at", [$_mb_275(-$_mb_279($_mb_156(1)))]), () => $_mb_281([$_mb_156(0), $_mb_156(0)]));
}
function $_mb_294(_env, p) {
  const label = _env._9;
  const step = _env._8;
  const diagram = _env._7;
  const labels = _env._6;
  const bubble = _env._5;
  const effects = _env._4;
  const locale = _env._3;
  const layer = _env._2;
  const ignore_compute = _env._1;
  const visual = _env._0;
  const spec = $_mb_151($_mb_137(visual, "motion"), $_mb_275($_mb_279(step.val) - $_mb_279($_mb_156(1))));
  if ($_mb_131($_mb_132(!$_mb_131(spec)))) {
    return $_mb_154();
  }
  $_mb_153($_mb_137(diagram, "dataset"), "motionProgress", $_mb_142(p, "toFixed", [$_mb_156(3)]));
  if ($_mb_131($_mb_132($_mb_133($_mb_137(spec, "kind"), $_mb_134("flow"))))) {
    const words = $_mb_131($_mb_132($_mb_133(locale, $_mb_134("en")))) ? $_mb_137(spec, "label") : $_mb_162($_mb_151(labels, $_mb_137(spec, "label")), () => $_mb_137(spec, "label"));
    const group_15393 = $_mb_293($_mb_137(spec, "points"), p);
    const x = $_mb_137(group_15393, "0");
    const y = $_mb_137(group_15393, "1");
    const w = $_mb_142($_mb_136("Math"), "min", [$_mb_156(192), $_mb_142($_mb_136("Math"), "max", [$_mb_156(66), $_mb_280($_mb_287($_mb_162(words, () => $_mb_134("")), $_mb_156(17), $_mb_154()), $_mb_156(22))])]);
    $_mb_153($_mb_137(layer, "style"), "display", $_mb_131($_mb_132($_mb_279(p) >= $_mb_279($_mb_156(1)))) ? $_mb_134("none") : $_mb_134(""));
    const cx = $_mb_142($_mb_136("Math"), "max", [$_mb_280($_mb_275($_mb_279(w) / $_mb_279($_mb_156(2))), $_mb_156(2)), $_mb_142($_mb_136("Math"), "min", [$_mb_275($_mb_279($_mb_156(1098)) - $_mb_279($_mb_275($_mb_279(w) / $_mb_279($_mb_156(2))))), x])]);
    const cy = $_mb_142($_mb_136("Math"), "max", [$_mb_156(34), $_mb_142($_mb_136("Math"), "min", [$_mb_156(415), y])]);
    $_mb_142(bubble, "setAttribute", [$_mb_134("x"), $_mb_275($_mb_279(cx) - $_mb_279($_mb_275($_mb_279(w) / $_mb_279($_mb_156(2)))))]);
    $_mb_142(bubble, "setAttribute", [$_mb_134("y"), $_mb_275($_mb_279(cy) - $_mb_279($_mb_156(32)))]);
    $_mb_142(bubble, "setAttribute", [$_mb_134("width"), w]);
    $_mb_142(label, "setAttribute", [$_mb_134("x"), cx]);
    $_mb_142(label, "setAttribute", [$_mb_134("y"), $_mb_275($_mb_279(cy) - $_mb_279($_mb_156(11)))]);
    $_mb_153(label, "textContent", $_mb_162(words, () => $_mb_134("")));
  }
  const _bind$3 = $_mb_160(effects.val);
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const effect_value = _bind$5[_];
      $_mb_149(effect_value, [p]);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if ($_mb_131($_mb_141($_mb_132($_mb_133($_mb_137(spec, "kind"), $_mb_134("compute"))), () => $_mb_132(!$_mb_131(ignore_compute.val))))) {
    $_mb_285($_mb_137(diagram, "studio"), "progress", [step.val, p]);
  }
  return $_mb_154();
}
function $_mb_295(diagram, visual, locale) {
  const labels = $_mb_159(new $_mb_3([{ _0: "context", _1: $_mb_134("上下文") }, { _0: "tokens", _1: $_mb_134("Token") }, { _0: "compute", _1: $_mb_134("计算") }, { _0: "input", _1: $_mb_134("输入") }, { _0: "summary", _1: $_mb_134("摘要") }, { _0: "prefix", _1: $_mb_134("前文") }, { _0: "values", _1: $_mb_134("数值") }, { _0: "update", _1: $_mb_134("更新") }, { _0: "examples", _1: $_mb_134("例子") }, { _0: "source", _1: $_mb_134("原文") }, { _0: "instruction", _1: $_mb_134("任务说明") }, { _0: "history", _1: $_mb_134("相关对话") }, { _0: "evidence", _1: $_mb_134("依据") }, { _0: "query", _1: $_mb_134("检索问题") }, { _0: "passage", _1: $_mb_134("相关片段") }, { _0: "arguments", _1: $_mb_134("调用参数") }, { _0: "call", _1: $_mb_134("调用") }, { _0: "rain", _1: $_mb_134("下雨") }, { _0: "goal", _1: $_mb_134("目标") }, { _0: "observation", _1: $_mb_134("观察") }, { _0: "code", _1: $_mb_134("代码") }, { _0: "tools", _1: $_mb_134("工具") }, { _0: "weights", _1: $_mb_134("参数") }, { _0: "proposal", _1: $_mb_134("改进方案") }, { _0: "assignment", _1: $_mb_134("任务分配") }, { _0: "subtask", _1: $_mb_134("子任务") }, { _0: "findings", _1: $_mb_134("调研结果") }, { _0: "data", _1: $_mb_134("数据") }, { _0: "request", _1: $_mb_134("请求") }, { _0: "output", _1: $_mb_134("输出") }, { _0: "noise", _1: $_mb_134("噪声") }, { _0: "decode", _1: $_mb_134("解码") }, { _0: "sequence", _1: $_mb_134("序列") }, { _0: "prediction", _1: $_mb_134("预测") }, { _0: "candidates", _1: $_mb_134("候选") }, { _0: "investigate", _1: $_mb_134("研究") }, { _0: "observations", _1: $_mb_134("新观察") }, { _0: "audio", _1: $_mb_134("音频") }, { _0: "transcript", _1: $_mb_134("转录") }, { _0: "fields", _1: $_mb_134("字段") }, { _0: "tasks", _1: $_mb_134("待办") }, { _0: "class", _1: $_mb_134("类别") }, { _0: "value", _1: $_mb_134("数值") }, { _0: "actions", _1: $_mb_134("动作") }, { _0: "applications", _1: $_mb_134("应用") }, { _0: "task", _1: $_mb_134("任务") }, { _0: "result", _1: $_mb_134("结果") }, { _0: "route", _1: $_mb_134("路线") }, { _0: "estimate", _1: $_mb_134("估计") }, { _0: "cat", _1: $_mb_134("猫") }, { _0: "state + text", _1: $_mb_134("状态与文字") }, { _0: "1 token", _1: $_mb_134("1 个 Token") }, { _0: "next tool", _1: $_mb_134("下一工具") }, { _0: "runtime data", _1: $_mb_134("运行数据") }, { _0: "place service", _1: $_mb_134("放置服务") }, { _0: "shared work", _1: $_mb_134("协同计算") }, { _0: "request B", _1: $_mb_134("请求 B") }, { _0: "run result", _1: $_mb_134("运行结果") }, { _0: "model access", _1: $_mb_134("模型访问") }, { _0: "your service", _1: $_mb_134("自建服务") }], 60));
  $_mb_142($_mb_136("Object"), "assign", [labels, $_mb_159(new $_mb_3([{ _0: "ID → vector", _1: $_mb_134("编号 → 数值") }, { _0: "proportions", _1: $_mb_134("组合比例") }, { _0: "response", _1: $_mb_134("回答") }, { _0: "data → weights", _1: $_mb_134("数据 → 参数") }, { _0: "one task", _1: $_mb_134("本次任务") }, { _0: "Li · Thu", _1: $_mb_134("小李 · 周四") }, { _0: "5th", _1: $_mb_134("次月 5 日") }, { _0: "need data", _1: $_mb_134("需要天气") }, { _0: "audio → text", _1: $_mb_134("声音 → 文字") }, { _0: "next action", _1: $_mb_134("下一动作") }, { _0: "improve again", _1: $_mb_134("继续改进") }, { _0: "instance", _1: $_mb_134("服务实例") }, { _0: "send", _1: $_mb_134("发送") }, { _0: "same requests", _1: $_mb_134("相同请求") }, { _0: "power / network", _1: $_mb_134("电力 / 网络") }, { _0: "node", _1: $_mb_134("节点") }, { _0: "model service", _1: $_mb_134("模型服务") }, { _0: "files", _1: $_mb_134("文件") }, { _0: "edit", _1: $_mb_134("修改") }, { _0: "revise / run", _1: $_mb_134("修改 / 运行") }, { _0: "script", _1: $_mb_134("文稿") }, { _0: "time", _1: $_mb_134("时间") }, { _0: "timeline", _1: $_mb_134("时间线") }, { _0: "model", _1: $_mb_134("模型") }, { _0: "software", _1: $_mb_134("软件") }, { _0: "service", _1: $_mb_134("服务") }], 26))]);
  const raf = new $_mb_100($_mb_129);
  const step = new $_mb_100($_mb_156(0));
  const progress = new $_mb_100($_mb_156(1));
  const duration = new $_mb_100($_mb_156(1200));
  const start = new $_mb_100($_mb_156(0));
  const restore = new $_mb_100($_mb_281([]));
  const effects = new $_mb_100($_mb_281([]));
  const ignore_compute = new $_mb_100($_mb_132(false));
  const layer = $_mb_149($_mb_157, [$_mb_134("g"), $_mb_159(new $_mb_3([{ _0: "aria-hidden", _1: $_mb_134("true") }, { _0: "class", _1: $_mb_134("mechanism-carrier") }], 2))]);
  $_mb_142(diagram, "append", [layer]);
  const bubble = $_mb_149($_mb_157, [$_mb_134("rect"), $_mb_159(new $_mb_3([{ _0: "rx", _1: $_mb_156(5) }, { _0: "fill", _1: $_mb_134("#fff8df") }, { _0: "stroke", _1: $_mb_134("#b98a31") }, { _0: "stroke-width", _1: $_mb_275(1.5) }, { _0: "height", _1: $_mb_156(31) }], 5))]);
  const label = $_mb_149($_mb_157, [$_mb_134("text"), $_mb_159(new $_mb_3([{ _0: "text-anchor", _1: $_mb_134("middle") }, { _0: "font-size", _1: $_mb_156(17) }, { _0: "fill", _1: $_mb_134("#72531d") }], 3))]);
  $_mb_142(layer, "append", [bubble, label]);
  $_mb_153($_mb_137(layer, "style"), "display", $_mb_134("none"));
  const scope = $_mb_134((n) => $_mb_281($_mb_282([$_mb_274($_mb_142($_mb_136("Array"), "from", [$_mb_142(diagram, "querySelectorAll", [$_mb_134(`[data-stage=\"${$_mb_276(n)}\"]`)])]))])));
  const _env = { _0: visual, _1: ignore_compute, _2: layer, _3: locale, _4: effects, _5: bubble, _6: labels, _7: diagram, _8: step, _9: label };
  const cancel = $_mb_134(() => {
    if ($_mb_131($_mb_132(!$_mb_133(raf.val, $_mb_129)))) {
      $_mb_149($_mb_136("cancelAnimationFrame"), [raf.val]);
    }
    raf.val = $_mb_129;
    raf.val;
    return $_mb_154();
  });
  const frame = (now) => {
    progress.val = $_mb_142($_mb_136("Math"), "min", [$_mb_156(1), $_mb_275($_mb_279($_mb_275($_mb_279(now) - $_mb_279(start.val))) / $_mb_279(duration.val))]);
    progress.val;
    $_mb_294(_env, progress.val);
    if ($_mb_131($_mb_132($_mb_279(progress.val) < $_mb_279($_mb_156(1))))) {
      raf.val = $_mb_149($_mb_136("requestAnimationFrame"), [$_mb_134(frame)]);
      raf.val;
    } else {
      raf.val = $_mb_129;
      raf.val;
      $_mb_142(diagram, "dispatchEvent", [$_mb_139("Event", [$_mb_134("motionend")])]);
    }
    return $_mb_154();
  };
  const begin = $_mb_134((n, reason) => {
    let _return_value;
    _L: {
      _L$2: {
        $_mb_149(cancel, []);
        $_mb_142(restore.val, "forEach", [$_mb_134((fn_value) => $_mb_149(fn_value, []))]);
        restore.val = $_mb_281([]);
        restore.val;
        effects.val = $_mb_281([]);
        effects.val;
        $_mb_153($_mb_137(layer, "style"), "display", $_mb_134("none"));
        step.val = n;
        step.val;
        progress.val = $_mb_156(0);
        progress.val;
        const spec = $_mb_151($_mb_137(visual, "motion"), $_mb_275($_mb_279(n) - $_mb_279($_mb_156(1))));
        duration.val = $_mb_162($_mb_137(spec, "duration"), () => $_mb_156(1200));
        duration.val;
        ignore_compute.val = $_mb_141($_mb_132($_mb_133(reason, $_mb_134("experiment"))), () => $_mb_132($_mb_133($_mb_137($_mb_137(diagram, "studio"), "kind"), $_mb_134("batching"))));
        ignore_compute.val;
        if ($_mb_131($_mb_132(!$_mb_131(spec)))) {
          _return_value = $_mb_154();
          break _L$2;
        }
        const groups = $_mb_149(scope, [n]);
        if ($_mb_131($_mb_132($_mb_133($_mb_137(spec, "kind"), $_mb_134("write"))))) {
          const _bind$3 = $_mb_160(groups);
          const _bind$4 = _bind$3.len;
          const _bind$5 = _bind$3.buf;
          let _tmp$2 = 0;
          while (true) {
            const _ = _tmp$2;
            if (_ < _bind$4) {
              const group = _bind$5[_];
              const _bind$6 = $_mb_160($_mb_142(group, "querySelectorAll", [$_mb_134("text")]));
              const _bind$7 = _bind$6.len;
              const _bind$8 = _bind$6.buf;
              let _tmp$3 = 0;
              while (true) {
                const _$2 = _tmp$3;
                if (_$2 < _bind$7) {
                  const t = _bind$8[_$2];
                  _L$3: {
                    if ($_mb_131($_mb_132(!$_mb_131($_mb_142($_mb_139("RegExp", [$_mb_162($_mb_137(spec, "match"), () => $_mb_134("."))]), "test", [$_mb_137(t, "textContent")]))))) {
                      break _L$3;
                    }
                    const spans = $_mb_131($_mb_137($_mb_142(t, "querySelectorAll", [$_mb_134("tspan")]), "length")) ? $_mb_281($_mb_282([$_mb_274($_mb_142($_mb_136("Array"), "from", [$_mb_142(t, "querySelectorAll", [$_mb_134("tspan")])]))])) : $_mb_281([t]);
                    const strings = $_mb_142(spans, "map", [$_mb_134((s) => $_mb_137(s, "textContent"))]);
                    $_mb_142(restore.val, "push", [$_mb_134(() => $_mb_142(spans, "forEach", [$_mb_134((s, i) => {
                      $_mb_153(s, "textContent", $_mb_151(strings, i));
                      return $_mb_154();
                    })]))]);
                    $_mb_142(effects.val, "push", [$_mb_134((p) => {
                      const budget = new $_mb_100($_mb_142($_mb_136("Math"), "ceil", [$_mb_275($_mb_279($_mb_137($_mb_142(strings, "join", [$_mb_134("")]), "length")) * $_mb_279(p))]));
                      $_mb_142(spans, "forEach", [$_mb_134((s, i) => {
                        $_mb_153(s, "textContent", $_mb_142($_mb_151(strings, i), "slice", [$_mb_156(0), $_mb_142($_mb_136("Math"), "max", [$_mb_156(0), budget.val])]));
                        budget.val = $_mb_275($_mb_279(budget.val) - $_mb_279($_mb_137($_mb_151(strings, i), "length")));
                        budget.val;
                        return $_mb_154();
                      })]);
                      return $_mb_154();
                    })]);
                    break _L$3;
                  }
                  _tmp$3 = _$2 + 1 | 0;
                  continue;
                } else {
                  break;
                }
              }
              _tmp$2 = _ + 1 | 0;
              continue;
            } else {
              break;
            }
          }
        }
        if ($_mb_131($_mb_132($_mb_133($_mb_137(spec, "kind"), $_mb_134("grow"))))) {
          const _bind$3 = $_mb_160(groups);
          const _bind$4 = _bind$3.len;
          const _bind$5 = _bind$3.buf;
          let _tmp$2 = 0;
          while (true) {
            const _ = _tmp$2;
            if (_ < _bind$4) {
              const group = _bind$5[_];
              const _bind$6 = $_mb_160($_mb_142(group, "querySelectorAll", [$_mb_134(".lv-bar,.st-quantity")]));
              const _bind$7 = _bind$6.len;
              const _bind$8 = _bind$6.buf;
              let _tmp$3 = 0;
              while (true) {
                const _$2 = _tmp$3;
                if (_$2 < _bind$7) {
                  const bar = _bind$8[_$2];
                  const width = $_mb_149($_mb_136("Number"), [$_mb_142(bar, "getAttribute", [$_mb_134("width")])]);
                  $_mb_142(restore.val, "push", [$_mb_134(() => $_mb_142(bar, "setAttribute", [$_mb_134("width"), width]))]);
                  $_mb_142(effects.val, "push", [$_mb_134((p) => $_mb_142(bar, "setAttribute", [$_mb_134("width"), $_mb_275($_mb_279(width) * $_mb_279(p))]))]);
                  _tmp$3 = _$2 + 1 | 0;
                  continue;
                } else {
                  break;
                }
              }
              _tmp$2 = _ + 1 | 0;
              continue;
            } else {
              break;
            }
          }
        }
        if ($_mb_131($_mb_132($_mb_133($_mb_137(spec, "kind"), $_mb_134("draw"))))) {
          const _bind$3 = $_mb_160(groups);
          const _bind$4 = _bind$3.len;
          const _bind$5 = _bind$3.buf;
          let _tmp$2 = 0;
          while (true) {
            const _ = _tmp$2;
            if (_ < _bind$4) {
              const group = _bind$5[_];
              const _bind$6 = $_mb_160($_mb_142(group, "querySelectorAll", [$_mb_134(".st-protein,.lv-ribbon,[data-draw]")]));
              const _bind$7 = _bind$6.len;
              const _bind$8 = _bind$6.buf;
              let _tmp$3 = 0;
              while (true) {
                const _$2 = _tmp$3;
                if (_$2 < _bind$7) {
                  const path = _bind$8[_$2];
                  const old = $_mb_142(path, "getAttribute", [$_mb_134("stroke-dasharray")]);
                  const offset = $_mb_142(path, "getAttribute", [$_mb_134("stroke-dashoffset")]);
                  $_mb_142(path, "setAttribute", [$_mb_134("pathLength"), $_mb_156(100)]);
                  $_mb_142(path, "setAttribute", [$_mb_134("stroke-dasharray"), $_mb_156(100)]);
                  $_mb_142(restore.val, "push", [$_mb_134(() => {
                    if ($_mb_131($_mb_132($_mb_133(old, $_mb_129)))) {
                      $_mb_142(path, "removeAttribute", [$_mb_134("stroke-dasharray")]);
                    } else {
                      $_mb_142(path, "setAttribute", [$_mb_134("stroke-dasharray"), old]);
                    }
                    if ($_mb_131($_mb_132($_mb_133(offset, $_mb_129)))) {
                      $_mb_142(path, "removeAttribute", [$_mb_134("stroke-dashoffset")]);
                    } else {
                      $_mb_142(path, "setAttribute", [$_mb_134("stroke-dashoffset"), offset]);
                    }
                    return $_mb_154();
                  })]);
                  $_mb_142(effects.val, "push", [$_mb_134((p) => $_mb_142(path, "setAttribute", [$_mb_134("stroke-dashoffset"), $_mb_275($_mb_279($_mb_156(100)) * $_mb_279($_mb_275($_mb_279($_mb_156(1)) - $_mb_279(p))))]))]);
                  _tmp$3 = _$2 + 1 | 0;
                  continue;
                } else {
                  break;
                }
              }
              _tmp$2 = _ + 1 | 0;
              continue;
            } else {
              break;
            }
          }
        }
        if ($_mb_131($_mb_141($_mb_132($_mb_133(reason, $_mb_134("experiment"))), () => $_mb_132($_mb_133($_mb_137($_mb_137(diagram, "studio"), "kind"), $_mb_134("batching")))))) {
          progress.val = $_mb_156(1);
          progress.val;
        }
        if ($_mb_131($_mb_137($_mb_142($_mb_136("window"), "matchMedia", [$_mb_134("(prefers-reduced-motion: reduce)")]), "matches"))) {
          progress.val = $_mb_156(1);
          progress.val;
        }
        $_mb_294(_env, progress.val);
        $_mb_154();
        break _L;
      }
    }
    if ($_mb_131($_mb_132($_mb_279(progress.val) < $_mb_279($_mb_156(1))))) {
      start.val = $_mb_142($_mb_136("performance"), "now", []);
      start.val;
      raf.val = $_mb_149($_mb_136("requestAnimationFrame"), [$_mb_134(frame)]);
      raf.val;
    }
    return $_mb_154();
  });
  return $_mb_284($_mb_284($_mb_159(new $_mb_3([{ _0: "start", _1: begin }, { _0: "pause", _1: cancel }, { _0: "resume", _1: $_mb_134((n) => {
    if ($_mb_131($_mb_162($_mb_132(!$_mb_133(step.val, n)), () => $_mb_132($_mb_279(progress.val) >= $_mb_279($_mb_156(1)))))) {
      $_mb_149(begin, [n]);
    } else {
      start.val = $_mb_275($_mb_279($_mb_142($_mb_136("performance"), "now", [])) - $_mb_279($_mb_275($_mb_279(progress.val) * $_mb_279(duration.val))));
      start.val;
      raf.val = $_mb_149($_mb_136("requestAnimationFrame"), [$_mb_134(frame)]);
      raf.val;
    }
    return $_mb_154();
  }) }, { _0: "discard", _1: $_mb_134(() => {
    $_mb_149(cancel, []);
    progress.val = $_mb_156(1);
    progress.val;
    $_mb_142(restore.val, "forEach", [$_mb_134((fn_value) => $_mb_149(fn_value, []))]);
    restore.val = $_mb_281([]);
    restore.val;
    $_mb_153($_mb_137(layer, "style"), "display", $_mb_134("none"));
    return $_mb_154();
  }) }, { _0: "finish", _1: $_mb_134(() => {
    $_mb_149(cancel, []);
    $_mb_294(_env, $_mb_156(1));
    progress.val = $_mb_156(1);
    progress.val;
    $_mb_142(restore.val, "forEach", [$_mb_134((fn_value) => $_mb_149(fn_value, []))]);
    restore.val = $_mb_281([]);
    restore.val;
    $_mb_153($_mb_137(layer, "style"), "display", $_mb_134("none"));
    return $_mb_154();
  }) }, { _0: "remaining", _1: $_mb_134(() => $_mb_275($_mb_279(duration.val) * $_mb_279($_mb_275($_mb_279($_mb_156(1)) - $_mb_279(progress.val))))) }], 6)), "running", $_mb_134(() => $_mb_132(!$_mb_133(raf.val, $_mb_129)))), "complete", $_mb_134(() => $_mb_132($_mb_279(progress.val) >= $_mb_279($_mb_156(1)))));
}
function $_mb_296(_env) {
  const diagram = _env._8;
  const locale = _env._7;
  const next = _env._6;
  const explanation = _env._5;
  const total = _env._4;
  const caption = _env._3;
  const visual = _env._2;
  const current = _env._1;
  const root = _env._0;
  $_mb_142($_mb_142(root, "querySelectorAll", [$_mb_134("[data-stage]")]), "forEach", [$_mb_134((node) => {
    const step = $_mb_149($_mb_136("Number"), [$_mb_142(node, "getAttribute", [$_mb_134("data-stage")])]);
    $_mb_142($_mb_137(node, "classList"), "toggle", [$_mb_134("stage-hidden"), $_mb_132($_mb_279(step) > $_mb_279(current.val))]);
    $_mb_142($_mb_137(node, "classList"), "toggle", [$_mb_134("stage-active"), $_mb_132($_mb_133(step, current.val))]);
    return $_mb_154();
  })]);
  $_mb_153(caption, "textContent", $_mb_134(`${$_mb_276(current.val)}/${$_mb_276(total)} · ${$_mb_276($_mb_149($_mb_148, [$_mb_162($_mb_151($_mb_137(visual, "steps"), $_mb_275($_mb_279(current.val) - $_mb_279($_mb_156(1)))), () => $_mb_137(visual, "caption")), locale]))}`));
  $_mb_153($_mb_137(root, "dataset"), "step", $_mb_149($_mb_136("String"), [current.val]));
  if ($_mb_131(next.val)) {
    $_mb_153(next.val, "disabled", $_mb_132($_mb_279(current.val) >= $_mb_279(total)));
  }
  $_mb_285($_mb_137(diagram, "studio"), "stage", [current.val]);
  $_mb_153(explanation, "textContent", $_mb_162($_mb_285($_mb_137(diagram, "studio"), "explain", [current.val]), () => $_mb_149($_mb_148, [$_mb_162($_mb_151($_mb_137(visual, "beats"), $_mb_275($_mb_279(current.val) - $_mb_279($_mb_156(1)))), () => $_mb_134("")), locale])));
  $_mb_142(root, "dispatchEvent", [$_mb_139("CustomEvent", [$_mb_134("lecturestep"), $_mb_159(new $_mb_3([{ _0: "detail", _1: $_mb_159(new $_mb_3([{ _0: "step", _1: current.val }], 1)) }], 1))])]);
  return $_mb_154();
}
function $_mb_297(_env) {
  const motion = _env._5;
  const playback_label = _env._4;
  const total = _env._3;
  const _env$2 = _env._2;
  const current = _env._1;
  const root = _env._0;
  $_mb_142(motion, "finish", []);
  if ($_mb_131($_mb_132($_mb_279(current.val) < $_mb_279(total)))) {
    current.val = $_mb_280(current.val, $_mb_156(1));
    current.val;
  }
  $_mb_142($_mb_137(root, "classList"), "remove", [$_mb_134("animation-paused")]);
  $_mb_296(_env$2);
  $_mb_142(motion, "start", [current.val]);
  $_mb_149(playback_label, []);
  return $_mb_154();
}
function $_mb_298(visual, arg_1, arg_2) {
  const play = new $_mb_100($_mb_154());
  const next = new $_mb_100($_mb_154());
  const experiment = new $_mb_100($_mb_154());
  const locale = $_mb_158(arg_1, () => $_mb_134("zh-CN"));
  const group_18751 = $_mb_158(arg_2, () => $_mb_159(new $_mb_3([], 0)));
  const controls = $_mb_158($_mb_137(group_18751, "controls"), () => $_mb_132(true));
  const root = $_mb_149($_mb_152, [$_mb_134("figure"), $_mb_134("teaching-figure")]);
  const viewport = $_mb_149($_mb_152, [$_mb_134("div"), $_mb_134("teaching-viewport")]);
  const diagram = $_mb_292(visual, locale);
  $_mb_142(viewport, "append", [diagram]);
  $_mb_142(root, "append", [viewport]);
  if ($_mb_131($_mb_137(visual, "scene"))) {
    $_mb_153(root, "id", $_mb_134(`concept-${$_mb_276($_mb_137(visual, "scene"))}`));
  }
  const total = $_mb_142($_mb_136("Math"), "max", [$_mb_156(1), $_mb_162($_mb_137($_mb_137(visual, "steps"), "length"), () => $_mb_156(3))]);
  const current = new $_mb_100($_mb_131(controls) ? $_mb_156(1) : total);
  const playing = new $_mb_100($_mb_132(false));
  const motion = $_mb_295(diagram, visual, locale);
  if ($_mb_131($_mb_137(visual, "motion"))) {
    $_mb_142($_mb_137(root, "classList"), "add", [$_mb_134("has-mechanism-motion")]);
  }
  const explanation = $_mb_149($_mb_152, [$_mb_134("p"), $_mb_134("figure-explanation")]);
  $_mb_142(explanation, "setAttribute", [$_mb_134("aria-live"), $_mb_134("polite")]);
  const toolbar = $_mb_149($_mb_152, [$_mb_134("div"), $_mb_134("figure-controls")]);
  const caption = $_mb_149($_mb_152, [$_mb_134("span"), $_mb_134("figure-step-caption")]);
  $_mb_142(caption, "setAttribute", [$_mb_134("aria-live"), $_mb_134("polite")]);
  const button = $_mb_134((zh, en, action) => {
    const b = $_mb_149($_mb_152, [$_mb_134("button"), $_mb_134(""), $_mb_131($_mb_132($_mb_133(locale, $_mb_134("en")))) ? en : zh]);
    $_mb_153(b, "type", $_mb_134("button"));
    $_mb_142(b, "addEventListener", [$_mb_134("click"), action]);
    $_mb_142(toolbar, "append", [b]);
    return b;
  });
  const pause = $_mb_134(() => {
    playing.val = $_mb_132(false);
    playing.val;
    $_mb_142(motion, "pause", []);
    $_mb_142($_mb_137(root, "classList"), "add", [$_mb_134("animation-paused")]);
    if ($_mb_131(play.val)) {
      $_mb_153(play.val, "textContent", $_mb_131($_mb_132($_mb_133(locale, $_mb_134("en")))) ? $_mb_134("Play this step") : $_mb_134("播放这一步"));
    }
    return $_mb_154();
  });
  const _env = { _0: root, _1: current, _2: visual, _3: caption, _4: total, _5: explanation, _6: next, _7: locale, _8: diagram };
  const playback_label = $_mb_134(() => {
    if ($_mb_131(play.val)) {
      $_mb_153(play.val, "textContent", $_mb_131($_mb_137(motion, "running")) ? ($_mb_131($_mb_132($_mb_133(locale, $_mb_134("en")))) ? $_mb_134("Pause") : $_mb_134("暂停")) : $_mb_131($_mb_132($_mb_133(locale, $_mb_134("en")))) ? $_mb_134("Play this step") : $_mb_134("播放这一步"));
    }
    return $_mb_154();
  });
  const _env$2 = { _0: root, _1: current, _2: _env, _3: total, _4: playback_label, _5: motion };
  const reset = $_mb_131(controls) ? $_mb_149(button, [$_mb_134("重来"), $_mb_134("Restart"), $_mb_134(() => {
    $_mb_149(pause, []);
    $_mb_142(motion, "finish", []);
    current.val = $_mb_156(1);
    current.val;
    $_mb_285(experiment.val, "reset", []);
    $_mb_142($_mb_137(root, "classList"), "remove", [$_mb_134("animation-paused")]);
    $_mb_296(_env);
    return $_mb_154();
  })]) : $_mb_129;
  play.val = $_mb_131(controls) ? $_mb_149(button, [$_mb_134("播放这一步"), $_mb_134("Play this step"), $_mb_134(() => {
    if ($_mb_131($_mb_162(playing.val, () => $_mb_137(motion, "running")))) {
      $_mb_149(pause, []);
      return $_mb_154();
    }
    playing.val = $_mb_132(true);
    playing.val;
    $_mb_142($_mb_137(root, "classList"), "remove", [$_mb_134("animation-paused")]);
    $_mb_153(play.val, "textContent", $_mb_131($_mb_132($_mb_133(locale, $_mb_134("en")))) ? $_mb_134("Pause") : $_mb_134("暂停"));
    $_mb_296(_env);
    $_mb_142(motion, "resume", [current.val]);
    playing.val = $_mb_137(motion, "running");
    playing.val;
    $_mb_149(playback_label, []);
    return $_mb_154();
  })]) : $_mb_129;
  next.val = $_mb_131(controls) ? $_mb_149(button, [$_mb_134("下一步"), $_mb_134("Next step"), $_mb_134(() => {
    $_mb_149(pause, []);
    $_mb_297(_env$2);
    return $_mb_154();
  })]) : $_mb_129;
  $_mb_142(diagram, "addEventListener", [$_mb_134("motionend"), $_mb_134(() => {
    playing.val = $_mb_132(false);
    playing.val;
    $_mb_149(playback_label, []);
    return $_mb_154();
  })]);
  const experiment_factory = $_mb_131($_mb_285($_mb_137($_mb_137(diagram, "studio"), "kind"), "startsWith", [$_mb_134("board-")])) ? $_mb_137($_mb_136("window"), "LunaWhiteboard") : $_mb_137($_mb_136("window"), "LunaStudio");
  experiment.val = $_mb_131(controls) ? $_mb_285(experiment_factory, "controls", [diagram, locale, $_mb_134((step) => {
    current.val = $_mb_142($_mb_136("Math"), "max", [current.val, $_mb_142($_mb_136("Math"), "min", [total, step])]);
    current.val;
    $_mb_142($_mb_137(root, "classList"), "remove", [$_mb_134("animation-paused")]);
    $_mb_296(_env);
    $_mb_142(motion, "start", [current.val, $_mb_134("experiment")]);
    $_mb_149(playback_label, []);
    return $_mb_154();
  }), $_mb_134(() => {
    $_mb_149(pause, []);
    if ($_mb_131($_mb_132($_mb_133($_mb_137($_mb_137(diagram, "studio"), "kind"), $_mb_134("batching"))))) {
      $_mb_142(motion, "discard", []);
    } else {
      $_mb_142(motion, "finish", []);
    }
    return $_mb_154();
  })]) : $_mb_129;
  if ($_mb_131($_mb_137(visual, "beats"))) {
    $_mb_142(root, "append", [explanation]);
  }
  if ($_mb_131(controls)) {
    $_mb_142(toolbar, "append", [caption]);
    $_mb_142(root, "append", [toolbar]);
  }
  if ($_mb_131(experiment.val)) {
    $_mb_142(toolbar, "append", [experiment.val]);
  }
  if ($_mb_131($_mb_137(visual, "caption"))) {
    $_mb_142(root, "append", [$_mb_149($_mb_152, [$_mb_134("figcaption"), $_mb_134(""), $_mb_149($_mb_148, [$_mb_137(visual, "caption"), locale])])]);
  }
  $_mb_153(root, "stop", pause);
  $_mb_153(root, "advance", $_mb_134(() => {
    $_mb_149(pause, []);
    $_mb_297(_env$2);
    return $_mb_154();
  }));
  $_mb_153(root, "reset", $_mb_134(() => $_mb_285(reset, "click", [])));
  $_mb_153(root, "goToStep", $_mb_134((step, arg_1$2) => {
    const group_22404 = $_mb_158(arg_1$2, () => $_mb_159(new $_mb_3([], 0)));
    const reset_experiment = $_mb_158($_mb_137(group_22404, "resetExperiment"), () => $_mb_132(false));
    $_mb_149(pause, []);
    $_mb_142(motion, "finish", []);
    if ($_mb_131(reset_experiment)) {
      $_mb_285(experiment.val, "reset", []);
    }
    current.val = $_mb_142($_mb_136("Math"), "max", [$_mb_156(1), $_mb_142($_mb_136("Math"), "min", [total, $_mb_162($_mb_149($_mb_136("Number"), [step]), () => $_mb_156(1))])]);
    current.val;
    $_mb_142($_mb_137(root, "classList"), "remove", [$_mb_134("animation-paused")]);
    $_mb_296(_env);
    $_mb_142(motion, "start", [current.val]);
    $_mb_149(playback_label, []);
    return $_mb_154();
  }));
  $_mb_296(_env);
  return root;
}
function $_mb_299(data) {
  const frames = $_mb_281([]);
  const _bind$3 = $_mb_160($_mb_137(data, "lessons"));
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const lesson = _bind$5[_];
      const _bind$6 = $_mb_160($_mb_137(lesson, "slides"));
      const _bind$7 = _bind$6.len;
      const _bind$8 = _bind$6.buf;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$7) {
          const slide = _bind$8[_$2];
          $_mb_142(frames, "push", [$_mb_283([$_mb_159(new $_mb_3([], 0)), slide, $_mb_159(new $_mb_3([{ _0: "page_id", _1: $_mb_137(lesson, "page_id") }, { _0: "chapter", _1: $_mb_137(lesson, "title") }], 2))])]);
          _tmp$3 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if ($_mb_131($_mb_132($_mb_133($_mb_137(lesson, "page_id"), $_mb_137(data, "break_after"))))) {
        $_mb_142(frames, "push", [$_mb_159(new $_mb_3([{ _0: "id", _1: $_mb_134("class-break") }, { _0: "page_id", _1: $_mb_137(lesson, "page_id") }, { _0: "minutes", _1: $_mb_137(data, "break_minutes") }, { _0: "title", _1: $_mb_159(new $_mb_3([{ _0: "zh", _1: $_mb_134("休息 10 分钟") }, { _0: "en", _1: $_mb_134("10-minute break") }], 2)) }, { _0: "lead", _1: $_mb_159(new $_mb_3([{ _0: "zh", _1: $_mb_134("下半场：训练反馈、算力与选型，再看实际工作。") }, { _0: "en", _1: $_mb_134("Next: training and feedback, infrastructure, selection and actual work.") }], 2)) }, { _0: "notes", _1: $_mb_159(new $_mb_3([{ _0: "zh", _1: $_mb_281([$_mb_134("在 50 分钟处休息。回来从语料与参数计数接上，再解释训练信号，不重新做开场。")]) }, { _0: "en", _1: $_mb_281([$_mb_134("Break at minute 50. Resume with corpora and parameter counts, then training signals.")]) }], 2)) }, { _0: "kind", _1: $_mb_134("break") }], 7))]);
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  $_mb_142(frames, "push", [$_mb_159(new $_mb_3([{ _0: "id", _1: $_mb_134("class-questions") }, { _0: "page_id", _1: $_mb_137($_mb_142($_mb_137(data, "lessons"), "at", [$_mb_275(-$_mb_279($_mb_156(1)))]), "page_id") }, { _0: "minutes", _1: $_mb_137(data, "questions_minutes") }, { _0: "title", _1: $_mb_159(new $_mb_3([{ _0: "zh", _1: $_mb_134("问题与讨论") }, { _0: "en", _1: $_mb_134("Questions and discussion") }], 2)) }, { _0: "lead", _1: $_mb_159(new $_mb_3([{ _0: "zh", _1: $_mb_134("模型怎样生成？工具怎样接入？计算在哪里发生？") }, { _0: "en", _1: $_mb_134("How does generation work? How are tools connected? Where does computation happen?") }], 2)) }, { _0: "notes", _1: $_mb_159(new $_mb_3([{ _0: "zh", _1: $_mb_281([$_mb_134("留出最后 5 分钟。沿着模型、harness、基础设施定位问题，再回到相关图。")]) }, { _0: "en", _1: $_mb_281([$_mb_134("Reserve the final five minutes. Locate questions in the model, harness or infrastructure, then return to the relevant figure.")]) }], 2)) }, { _0: "kind", _1: $_mb_134("questions") }], 7))]);
  return $_mb_142(frames, "map", [$_mb_134((frame, index) => $_mb_283([$_mb_159(new $_mb_3([], 0)), frame, $_mb_159(new $_mb_3([{ _0: "number", _1: $_mb_280(index, $_mb_156(1)) }, { _0: "speaking", _1: $_mb_151($_mb_137(data, "speaking_pages"), $_mb_137(frame, "id")) }], 2))]))]);
}
function $_mb_300(groups, arg_1) {
  const query = $_mb_158(arg_1, () => $_mb_134(""));
  const terms = $_mb_142($_mb_142($_mb_142($_mb_142($_mb_142($_mb_149($_mb_136("String"), [query]), "normalize", [$_mb_134("NFKC")]), "toLocaleLowerCase", []), "trim", []), "split", [$_mb_139("RegExp", [$_mb_134("\\s+"), $_mb_134("")])]), "filter", [$_mb_136("Boolean")]);
  return $_mb_142(groups, "flatMap", [$_mb_134((group) => $_mb_142($_mb_162($_mb_137(group, "items"), () => $_mb_281([])), "filter", [$_mb_134((item) => {
    const haystack = $_mb_142($_mb_142($_mb_142($_mb_136("JSON"), "stringify", [$_mb_281([$_mb_137(group, "title"), $_mb_137(item, "title"), $_mb_137(item, "takeaway"), $_mb_137(item, "concepts")])]), "normalize", [$_mb_134("NFKC")]), "toLocaleLowerCase", []);
    return $_mb_142(terms, "every", [$_mb_134((term) => $_mb_142(haystack, "includes", [term]))]);
  })]))]);
}
function $_mb_301(_env) {
  const locale = _env._8;
  const count = _env._7;
  const link = _env._6;
  const input = _env._5;
  const on_present = _env._4;
  const body = _env._3;
  const en = _env._2;
  const on_read = _env._1;
  const groups = _env._0;
  const matches = $_mb_139("Set", [$_mb_142($_mb_300(groups, $_mb_137(input, "value")), "map", [$_mb_134((item) => $_mb_137(item, "id"))])]);
  $_mb_142(body, "replaceChildren", []);
  $_mb_153(count, "textContent", $_mb_131(en) ? $_mb_134(`${$_mb_276($_mb_137(matches, "size"))} concepts`) : $_mb_134(`${$_mb_276($_mb_137(matches, "size"))} 个概念`));
  const _bind$3 = $_mb_160(groups);
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const group = _bind$5[_];
      _L: {
        const items = $_mb_142($_mb_137(group, "items"), "filter", [$_mb_134((item) => $_mb_142(matches, "has", [$_mb_137(item, "id")]))]);
        if ($_mb_131($_mb_132(!$_mb_131($_mb_137(items, "length"))))) {
          break _L;
        }
        const section = $_mb_149($_mb_152, [$_mb_134("section"), $_mb_134("course-index-group")]);
        const heading = $_mb_149($_mb_152, [$_mb_134("h2"), $_mb_134(""), $_mb_149($_mb_148, [$_mb_137(group, "title"), locale])]);
        $_mb_153(heading, "id", $_mb_134(`course-${$_mb_276($_mb_137(group, "id"))}`));
        $_mb_142(section, "append", [heading]);
        const list = $_mb_149($_mb_152, [$_mb_134("ul")]);
        const _bind$6 = $_mb_160(items);
        const _bind$7 = _bind$6.len;
        const _bind$8 = _bind$6.buf;
        let _tmp$3 = 0;
        while (true) {
          const _$2 = _tmp$3;
          if (_$2 < _bind$7) {
            const item = _bind$8[_$2];
            const reading = $_mb_132($_mb_133($_mb_137(item, "presentation"), $_mb_132(false)));
            const row = $_mb_149($_mb_152, [$_mb_134("li"), $_mb_134(`course-index-row${$_mb_276($_mb_131(reading) ? $_mb_134(" is-reading") : $_mb_134(""))}`)]);
            const description = $_mb_149($_mb_152, [$_mb_134("div"), $_mb_134("course-index-description")]);
            $_mb_142(description, "append", [$_mb_149($_mb_152, [$_mb_134("strong"), $_mb_134(""), $_mb_149($_mb_148, [$_mb_137(item, "title"), locale])]), $_mb_149($_mb_152, [$_mb_134("p"), $_mb_134(""), $_mb_149($_mb_148, [$_mb_137(item, "takeaway"), locale])])]);
            const actions = $_mb_149($_mb_152, [$_mb_134("div"), $_mb_134("course-index-actions")]);
            const read = $_mb_134(`?page=${$_mb_276($_mb_149($_mb_136("encodeURIComponent"), [$_mb_137(item, "page_id")]))}#${$_mb_276($_mb_149($_mb_136("encodeURIComponent"), [$_mb_162($_mb_137(item, "anchor"), () => $_mb_134(`concept-${$_mb_276($_mb_137(item, "id"))}`))]))}`);
            const present = $_mb_134(`?page=${$_mb_276($_mb_149($_mb_136("encodeURIComponent"), [$_mb_137(item, "page_id")]))}&view=lecture&slide=${$_mb_276($_mb_149($_mb_136("encodeURIComponent"), [$_mb_162($_mb_137(item, "slide_id"), () => $_mb_137(item, "id"))]))}`);
            const read_link = $_mb_149(link, [$_mb_131(en) ? $_mb_134("Read") : $_mb_134("阅读"), read, on_read, item]);
            $_mb_142(read_link, "setAttribute", [$_mb_134("aria-label"), $_mb_134(`${$_mb_276($_mb_131(en) ? $_mb_134("Read") : $_mb_134("阅读"))}：${$_mb_276($_mb_149($_mb_148, [$_mb_137(item, "title"), locale]))}`)]);
            $_mb_142(actions, "append", [read_link]);
            if ($_mb_131($_mb_132(!$_mb_131(reading)))) {
              const present_link = $_mb_149(link, [$_mb_131(en) ? $_mb_134("Present") : $_mb_134("投屏"), present, on_present, item]);
              $_mb_142(present_link, "setAttribute", [$_mb_134("aria-label"), $_mb_134(`${$_mb_276($_mb_131(en) ? $_mb_134("Present") : $_mb_134("投屏"))}：${$_mb_276($_mb_149($_mb_148, [$_mb_137(item, "title"), locale]))}`)]);
              $_mb_142(actions, "append", [present_link]);
              $_mb_142(row, "append", [$_mb_149($_mb_152, [$_mb_134("span"), $_mb_134("course-index-time"), $_mb_134(`${$_mb_276($_mb_137(item, "start"))}–${$_mb_276($_mb_280($_mb_137(item, "start"), $_mb_137(item, "minutes")))} min`)])]);
            }
            $_mb_142(row, "append", [description, actions]);
            $_mb_142(list, "append", [row]);
            _tmp$3 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        $_mb_142(section, "append", [list]);
        $_mb_142(body, "append", [section]);
        break _L;
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if ($_mb_131($_mb_132(!$_mb_131($_mb_137(matches, "size"))))) {
    $_mb_142(body, "append", [$_mb_149($_mb_152, [$_mb_134("p"), $_mb_134("course-index-empty"), $_mb_131(en) ? $_mb_134("No matching concept. Try another term.") : $_mb_134("没有匹配的概念，请换一个关键词。")])]);
  }
  return $_mb_154();
}
function $_mb_302(groups, locale, arg_2) {
  const group_24420 = $_mb_158(arg_2, () => $_mb_159(new $_mb_3([], 0)));
  const on_read = $_mb_137(group_24420, "onRead");
  const on_present = $_mb_137(group_24420, "onPresent");
  const en = $_mb_132($_mb_133(locale, $_mb_134("en")));
  const root = $_mb_149($_mb_152, [$_mb_134("section"), $_mb_134("course-index")]);
  const search = $_mb_149($_mb_152, [$_mb_134("div"), $_mb_134("course-index-search")]);
  const label = $_mb_149($_mb_152, [$_mb_134("label"), $_mb_134(""), $_mb_131(en) ? $_mb_134("Find a concept") : $_mb_134("查找概念")]);
  const input = $_mb_149($_mb_152, [$_mb_134("input")]);
  $_mb_153(input, "type", $_mb_134("search"));
  $_mb_153(input, "placeholder", $_mb_131(en) ? $_mb_134("Token, RAG, cache, latency…") : $_mb_134("Token、RAG、缓存、延迟…"));
  $_mb_142(input, "setAttribute", [$_mb_134("aria-label"), $_mb_131(en) ? $_mb_134("Find a concept") : $_mb_134("查找概念")]);
  $_mb_142(label, "append", [input]);
  const count = $_mb_149($_mb_152, [$_mb_134("span"), $_mb_134("course-index-count")]);
  $_mb_142(count, "setAttribute", [$_mb_134("role"), $_mb_134("status")]);
  $_mb_142(search, "append", [label, count]);
  $_mb_142(root, "append", [search]);
  const body = $_mb_149($_mb_152, [$_mb_134("div"), $_mb_134("course-index-groups")]);
  $_mb_142(root, "append", [body]);
  const link = $_mb_134((label$2, href, handler, item) => {
    const a = $_mb_149($_mb_152, [$_mb_134("a"), $_mb_134(""), label$2]);
    $_mb_153(a, "href", href);
    if ($_mb_131(handler)) {
      $_mb_142(a, "addEventListener", [$_mb_134("click"), $_mb_134((event) => {
        if ($_mb_131($_mb_162($_mb_162($_mb_162($_mb_162($_mb_132(!$_mb_133($_mb_137(event, "button"), $_mb_156(0))), () => $_mb_137(event, "metaKey")), () => $_mb_137(event, "ctrlKey")), () => $_mb_137(event, "shiftKey")), () => $_mb_137(event, "altKey")))) {
          return $_mb_154();
        }
        $_mb_142(event, "preventDefault", []);
        $_mb_149(handler, [item]);
        return $_mb_154();
      })]);
    }
    return a;
  });
  const _env = { _0: groups, _1: on_read, _2: en, _3: body, _4: on_present, _5: input, _6: link, _7: count, _8: locale };
  $_mb_142(input, "addEventListener", [$_mb_134("input"), $_mb_134(() => {
    $_mb_301(_env);
    $_mb_142(root, "dispatchEvent", [$_mb_139("CustomEvent", [$_mb_134("courseindexchange")])]);
    return $_mb_154();
  })]);
  $_mb_301(_env);
  return root;
}
function $_mb_303(current_figure) {
  $_mb_285(current_figure.val, "stop", []);
  return $_mb_154();
}
function $_mb_304(_state) {
  let _tmp$2 = _state;
  _L: while (true) {
    const _state$2 = _tmp$2;
    switch (_state$2.$tag) {
      case 0: {
        const _State_0 = _state$2;
        const source_url = _State_0._10;
        const update_url = _State_0._9;
        const slide_id = _State_0._8;
        const page_id = _State_0._7;
        const show = _State_0._6;
        const language = _State_0._5;
        const focus_before = _State_0._4;
        const root = _State_0._3;
        const frames = _State_0._2;
        const data = _State_0._1;
        if ($_mb_131($_mb_132(!$_mb_133($_mb_137($_mb_136("location"), "href"), source_url)))) {
          return new $_mb_56(new $_mb_49($_mb_154()));
        }
        if ($_mb_131($_mb_132(!$_mb_131(root.val)))) {
          $_mb_142($_mb_142($_mb_136("document"), "querySelectorAll", [$_mb_134(".teaching-figure")]), "forEach", [$_mb_134((figure) => $_mb_285($_mb_274(figure), "stop", []))]);
          focus_before.val = $_mb_137($_mb_136("document"), "activeElement");
          focus_before.val;
          root.val = $_mb_149($_mb_152, [$_mb_134("section"), $_mb_134("lecture-shell")]);
          root.val;
          $_mb_142(root.val, "setAttribute", [$_mb_134("role"), $_mb_134("region")]);
          $_mb_142(root.val, "setAttribute", [$_mb_134("aria-label"), $_mb_131($_mb_132($_mb_133($_mb_149(language, []), $_mb_134("en")))) ? $_mb_134("AI class") : $_mb_134("AI 课堂")]);
          $_mb_142($_mb_137($_mb_136("document"), "body"), "append", [root.val]);
          $_mb_142($_mb_137($_mb_137($_mb_136("document"), "body"), "classList"), "add", [$_mb_134("lecture-open")]);
        }
        const found = $_mb_131(slide_id) ? $_mb_142(frames.val, "findIndex", [$_mb_134((f) => $_mb_132($_mb_133($_mb_137(f, "id"), slide_id)))]) : $_mb_142(frames.val, "findIndex", [$_mb_134((f) => $_mb_132($_mb_133($_mb_137(f, "page_id"), page_id)))]);
        let _try_err;
        _L$2: {
          _L$3: {
            const _bind$3 = $_mb_271(() => show($_mb_131($_mb_132($_mb_279(found) < $_mb_279($_mb_156(0)))) ? $_mb_156(0) : found, update_url));
            if (_bind$3.$tag === 1) {
              const _ok = _bind$3;
              _ok._0;
            } else {
              const _err = _bind$3;
              _try_err = _err._0;
              break _L$3;
            }
            break _L$2;
          }
          const error = $_mb_139("Error", [$_mb_134($_mb_116(_try_err))]);
          data.val = $_mb_154();
          data.val;
          frames.val = $_mb_281([]);
          frames.val;
          const _bind$3 = $_mb_276(error);
          const _bind$4 = _M0FPB4failGuE(new $_mb_7(_bind$3, 0, _bind$3.length), "docs-site/src/lecture/main.mbt:4375:13-4375:32@vectie/lunanexa");
          if (_bind$4.$tag === 1) {
            const _ok = _bind$4;
            _ok._0;
          } else {
            return _bind$4;
          }
        }
        return new $_mb_56(new $_mb_49($_mb_154()));
      }
      case 1: {
        const _State_1 = _state$2;
        const source_url$2 = _State_1._10;
        const update_url$2 = _State_1._9;
        const slide_id$2 = _State_1._8;
        const page_id$2 = _State_1._7;
        const show$2 = _State_1._6;
        const language$2 = _State_1._5;
        const focus_before$2 = _State_1._4;
        const root$2 = _State_1._3;
        const frames$2 = _State_1._2;
        const data$2 = _State_1._1;
        const _cont_param = _State_1._0;
        if ($_mb_131($_mb_132(!$_mb_133($_mb_137(_cont_param, "contract_version"), $_mb_134("lunanexa.ai-lecture.v1"))))) {
          const _bind$3 = $_mb_276($_mb_134("Unsupported class data"));
          const _bind$4 = _M0FPB4failGuE(new $_mb_7(_bind$3, 0, _bind$3.length), "docs-site/src/lecture/main.mbt:4273:13-4273:54@vectie/lunanexa");
          if (_bind$4.$tag === 1) {
            const _ok = _bind$4;
            _ok._0;
          } else {
            return _bind$4;
          }
        }
        const candidate_frames = $_mb_299(_cont_param);
        if ($_mb_131($_mb_132(!$_mb_131($_mb_142(candidate_frames, "some", [$_mb_134((frame) => $_mb_137(frame, "visual"))]))))) {
          const _bind$3 = $_mb_276($_mb_134("No class slides"));
          const _bind$4 = _M0FPB4failGuE(new $_mb_7(_bind$3, 0, _bind$3.length), "docs-site/src/lecture/main.mbt:4285:13-4285:47@vectie/lunanexa");
          if (_bind$4.$tag === 1) {
            const _ok = _bind$4;
            _ok._0;
          } else {
            return _bind$4;
          }
        }
        data$2.val = _cont_param;
        data$2.val;
        frames$2.val = candidate_frames;
        frames$2.val;
        _tmp$2 = new $_mb_101(undefined, data$2, frames$2, root$2, focus_before$2, language$2, show$2, page_id$2, slide_id$2, update_url$2, source_url$2);
        continue _L;
      }
      default: {
        const _State_2 = _state$2;
        const _err_cont = _State_2._12;
        const _cont = _State_2._11;
        const source_url$3 = _State_2._10;
        const update_url$3 = _State_2._9;
        const slide_id$3 = _State_2._8;
        const page_id$3 = _State_2._7;
        const show$3 = _State_2._6;
        const language$3 = _State_2._5;
        const focus_before$3 = _State_2._4;
        const root$3 = _State_2._3;
        const frames$3 = _State_2._2;
        const data$3 = _State_2._1;
        const _cont_param$2 = _State_2._0;
        if ($_mb_131($_mb_132(!$_mb_131($_mb_137(_cont_param$2, "ok"))))) {
          const _bind$3 = $_mb_276($_mb_134("Unable to load class"));
          const _bind$4 = _M0FPB4failGuE(new $_mb_7(_bind$3, 0, _bind$3.length), "docs-site/src/lecture/main.mbt:4262:13-4262:52@vectie/lunanexa");
          if (_bind$4.$tag === 1) {
            const _ok = _bind$4;
            _ok._0;
          } else {
            return _bind$4;
          }
        }
        const _bind$3 = $_mb_272(() => $_mb_142(_cont_param$2, "json", []), (_cont_param$3) => {
          let _err;
          _L$3: {
            const _bind$4 = $_mb_304(new $_mb_102(_cont_param$3, data$3, frames$3, root$3, focus_before$3, language$3, show$3, page_id$3, slide_id$3, update_url$3, source_url$3));
            let _tmp$3;
            if (_bind$4.$tag === 1) {
              const _ok = _bind$4;
              _tmp$3 = _ok._0;
            } else {
              const _err$2 = _bind$4;
              _err = _err$2._0;
              break _L$3;
            }
            const _tmp$4 = _tmp$3;
            if (_tmp$4.$tag === 1) {
              const _Some = _tmp$4;
              const _payload = _Some._0;
              _cont(_payload);
              return;
            } else {
              return;
            }
          }
          _err_cont(_err);
        }, _err_cont);
        let _tmp$3;
        if (_bind$3.$tag === 1) {
          const _ok = _bind$3;
          _tmp$3 = _ok._0;
        } else {
          return _bind$3;
        }
        const _tmp$4 = _tmp$3;
        if (_tmp$4.$tag === 1) {
          const _Some = _tmp$4;
          const _payload = _Some._0;
          _tmp$2 = new $_mb_102(_payload, data$3, frames$3, root$3, focus_before$3, language$3, show$3, page_id$3, slide_id$3, update_url$3, source_url$3);
          continue _L;
        } else {
          return new $_mb_56($_mb_48);
        }
      }
    }
  }
}
function $_mb_305(arg_0) {
  const get_locale = $_mb_137(arg_0, "getLocale");
  const get_page = $_mb_137(arg_0, "getPage");
  const get_index_groups = $_mb_137(arg_0, "getIndexGroups");
  const render_page = $_mb_137(arg_0, "renderPage");
  const change_locale = $_mb_137(arg_0, "changeLocale");
  const data = new $_mb_100($_mb_154());
  const frames = new $_mb_100($_mb_281([]));
  const index = new $_mb_100($_mb_156(0));
  const root = new $_mb_100($_mb_154());
  const current_figure = new $_mb_100($_mb_154());
  const notes_open = new $_mb_100($_mb_132(false));
  const focus_before = new $_mb_100($_mb_154());
  const language = $_mb_134(() => $_mb_131($_mb_132($_mb_133($_mb_149(get_locale, []), $_mb_134("en")))) ? $_mb_134("en") : $_mb_134("zh-CN"));
  const close = (arg_0$2) => {
    const group_27417 = $_mb_158(arg_0$2, () => $_mb_159(new $_mb_3([], 0)));
    const update_url = $_mb_158($_mb_137(group_27417, "updateUrl"), () => $_mb_132(true));
    const page_id = $_mb_137(group_27417, "pageId");
    if ($_mb_131($_mb_132(!$_mb_131(root.val)))) {
      return $_mb_154();
    }
    $_mb_303(current_figure);
    $_mb_142(root.val, "remove", []);
    root.val = $_mb_129;
    root.val;
    $_mb_142($_mb_137($_mb_137($_mb_136("document"), "body"), "classList"), "remove", [$_mb_134("lecture-open")]);
    const page = $_mb_162($_mb_162(page_id, () => $_mb_137($_mb_151(frames.val, index.val), "page_id")), () => $_mb_149(get_page, []));
    if ($_mb_131(update_url)) {
      const url = $_mb_139("URL", [$_mb_137($_mb_136("location"), "href")]);
      $_mb_142($_mb_137(url, "searchParams"), "delete", [$_mb_134("view")]);
      $_mb_142($_mb_137(url, "searchParams"), "delete", [$_mb_134("slide")]);
      $_mb_142($_mb_137(url, "searchParams"), "set", [$_mb_134("page"), page]);
      $_mb_142($_mb_136("history"), "pushState", [$_mb_159(new $_mb_3([], 0)), $_mb_134(""), url]);
    }
    $_mb_149(render_page, [page]);
    $_mb_285(focus_before.val, "focus", []);
    return $_mb_154();
  };
  const show = (next_index, arg_1) => {
    const update_url = $_mb_158(arg_1, () => $_mb_132(true));
    $_mb_303(current_figure);
    index.val = $_mb_142($_mb_136("Math"), "max", [$_mb_156(0), $_mb_142($_mb_136("Math"), "min", [$_mb_275($_mb_279($_mb_137(frames.val, "length")) - $_mb_279($_mb_156(1))), next_index])]);
    index.val;
    const frame = $_mb_151(frames.val, index.val);
    const locale = $_mb_149(language, []);
    const en = $_mb_132($_mb_133(locale, $_mb_134("en")));
    $_mb_142(root.val, "replaceChildren", []);
    $_mb_153($_mb_136("document"), "title", $_mb_134(`${$_mb_276($_mb_149($_mb_148, [$_mb_137(frame, "title"), locale]))} · ${$_mb_276($_mb_131(en) ? $_mb_134("AI class") : $_mb_134("AI 课堂"))}`));
    const top = $_mb_149($_mb_152, [$_mb_134("header"), $_mb_134("lecture-top")]);
    const chapter = $_mb_149($_mb_152, [$_mb_134("select"), $_mb_134("lecture-chapters")]);
    $_mb_142(chapter, "setAttribute", [$_mb_134("aria-label"), $_mb_131(en) ? $_mb_134("Lesson") : $_mb_134("课程章节")]);
    $_mb_142($_mb_137(data.val, "lessons"), "forEach", [$_mb_134((lesson) => {
      const option = $_mb_149($_mb_152, [$_mb_134("option"), $_mb_134(""), $_mb_149($_mb_148, [$_mb_137(lesson, "title"), locale])]);
      $_mb_153(option, "value", $_mb_137(lesson, "page_id"));
      $_mb_153(option, "selected", $_mb_132($_mb_133($_mb_137(frame, "page_id"), $_mb_137(lesson, "page_id"))));
      $_mb_142(chapter, "append", [option]);
      return $_mb_154();
    })]);
    $_mb_142(chapter, "addEventListener", [$_mb_134("change"), $_mb_134(() => show($_mb_142(frames.val, "findIndex", [$_mb_134((f) => $_mb_132($_mb_133($_mb_137(f, "page_id"), $_mb_137(chapter, "value"))))]), $_mb_154()))]);
    $_mb_142(top, "append", [chapter]);
    const controls = $_mb_149($_mb_152, [$_mb_134("div"), $_mb_134("lecture-top-actions")]);
    const b = $_mb_134((zh, english, fn_value) => {
      const button = $_mb_149($_mb_152, [$_mb_134("button"), $_mb_134(""), $_mb_131(en) ? english : zh]);
      $_mb_153(button, "type", $_mb_134("button"));
      $_mb_142(button, "addEventListener", [$_mb_134("click"), fn_value]);
      $_mb_142(controls, "append", [button]);
      return button;
    });
    $_mb_149(b, [$_mb_134("目录"), $_mb_134("Contents"), $_mb_134(() => {
      $_mb_303(current_figure);
      const focus_before_index = $_mb_137($_mb_136("document"), "activeElement");
      const locale$2 = $_mb_149(language, []);
      const en$2 = $_mb_132($_mb_133(locale$2, $_mb_134("en")));
      const dialog = $_mb_149($_mb_152, [$_mb_134("dialog"), $_mb_134("lecture-index-dialog")]);
      $_mb_142(dialog, "setAttribute", [$_mb_134("aria-label"), $_mb_131(en$2) ? $_mb_134("Course directory") : $_mb_134("课程目录")]);
      const header = $_mb_149($_mb_152, [$_mb_134("header"), $_mb_134("lecture-index-header")]);
      const title = $_mb_149($_mb_152, [$_mb_134("h2"), $_mb_134(""), $_mb_131(en$2) ? $_mb_134("Course directory") : $_mb_134("课程目录")]);
      const dismiss = $_mb_149($_mb_152, [$_mb_134("button"), $_mb_134(""), $_mb_131(en$2) ? $_mb_134("Back to class") : $_mb_134("返回课堂")]);
      $_mb_153(dismiss, "type", $_mb_134("button"));
      $_mb_142(dismiss, "addEventListener", [$_mb_134("click"), $_mb_134(() => $_mb_142(dialog, "close", []))]);
      $_mb_142(header, "append", [title, dismiss]);
      $_mb_142(dialog, "append", [header]);
      $_mb_142(dialog, "append", [$_mb_302($_mb_162($_mb_286(get_index_groups, []), () => $_mb_137(data.val, "outline")), locale$2, $_mb_159(new $_mb_3([{ _0: "onPresent", _1: $_mb_134((item) => {
        $_mb_142(dialog, "close", []);
        show($_mb_142(frames.val, "findIndex", [$_mb_134((frame$2) => $_mb_132($_mb_133($_mb_137(frame$2, "id"), $_mb_162($_mb_137(item, "slide_id"), () => $_mb_137(item, "id")))))]), $_mb_154());
        return $_mb_154();
      }) }, { _0: "onRead", _1: $_mb_134((item) => {
        $_mb_142(dialog, "close", []);
        const url = $_mb_139("URL", [$_mb_137($_mb_136("location"), "href")]);
        $_mb_142($_mb_137(url, "searchParams"), "delete", [$_mb_134("view")]);
        $_mb_142($_mb_137(url, "searchParams"), "delete", [$_mb_134("slide")]);
        $_mb_142($_mb_137(url, "searchParams"), "set", [$_mb_134("page"), $_mb_137(item, "page_id")]);
        $_mb_153(url, "hash", $_mb_162($_mb_137(item, "anchor"), () => $_mb_134(`concept-${$_mb_276($_mb_137(item, "id"))}`)));
        $_mb_142($_mb_136("history"), "pushState", [$_mb_159(new $_mb_3([], 0)), $_mb_134(""), url]);
        close($_mb_159(new $_mb_3([{ _0: "updateUrl", _1: $_mb_132(false) }, { _0: "pageId", _1: $_mb_137(item, "page_id") }], 2)));
        return $_mb_154();
      }) }], 2)))]);
      $_mb_142(dialog, "addEventListener", [$_mb_134("close"), $_mb_134(() => {
        $_mb_142(dialog, "remove", []);
        if ($_mb_131($_mb_285(root.val, "contains", [focus_before_index]))) {
          $_mb_142(focus_before_index, "focus", []);
        }
        return $_mb_154();
      })]);
      $_mb_142(root.val, "append", [dialog]);
      $_mb_142(dialog, "showModal", []);
      $_mb_142($_mb_142(dialog, "querySelector", [$_mb_134("input")]), "focus", []);
      return $_mb_154();
    })]);
    $_mb_149(b, [$_mb_131(en) ? $_mb_134("中文") : $_mb_134("English"), $_mb_134("中文"), $_mb_134(() => {
      $_mb_149(change_locale, [$_mb_131(en) ? $_mb_134("zh-CN") : $_mb_134("en")]);
      show(index.val, $_mb_132(false));
      return $_mb_154();
    })]);
    const notes = $_mb_149($_mb_152, [$_mb_134("aside"), $_mb_134("lecture-notes")]);
    const notes_button = new $_mb_100($_mb_154());
    notes_button.val = $_mb_149(b, [$_mb_134("讲稿"), $_mb_134("Speaker notes"), $_mb_134(() => {
      notes_open.val = $_mb_132(!$_mb_131(notes_open.val));
      notes_open.val;
      $_mb_153(notes, "hidden", $_mb_132(!$_mb_131(notes_open.val)));
      $_mb_142(notes_button.val, "setAttribute", [$_mb_134("aria-expanded"), $_mb_149($_mb_136("String"), [notes_open.val])]);
      return $_mb_154();
    })]);
    $_mb_142(notes_button.val, "setAttribute", [$_mb_134("aria-expanded"), $_mb_149($_mb_136("String"), [notes_open.val])]);
    $_mb_149(b, [$_mb_134("退出投屏"), $_mb_134("Exit presentation"), $_mb_134(() => close($_mb_154()))]);
    $_mb_142(top, "append", [controls]);
    $_mb_142(root.val, "append", [top]);
    const canvas = $_mb_149($_mb_152, [$_mb_134("section"), $_mb_134("lecture-canvas")]);
    $_mb_142(canvas, "setAttribute", [$_mb_134("aria-label"), $_mb_131(en) ? $_mb_134("Current slide") : $_mb_134("当前投屏页")]);
    $_mb_153($_mb_137(canvas, "dataset"), "scene", $_mb_137(frame, "id"));
    const heading = $_mb_149($_mb_152, [$_mb_134("h1"), $_mb_134(""), $_mb_149($_mb_148, [$_mb_137(frame, "title"), locale])]);
    $_mb_153(heading, "tabIndex", $_mb_275(-$_mb_279($_mb_156(1))));
    $_mb_142(canvas, "append", [heading, $_mb_149($_mb_152, [$_mb_134("p"), $_mb_134("lecture-lead"), $_mb_149($_mb_148, [$_mb_137(frame, "lead"), locale])])]);
    if ($_mb_131($_mb_137(frame, "visual"))) {
      current_figure.val = $_mb_298($_mb_137(frame, "visual"), locale, $_mb_154());
      current_figure.val;
      $_mb_142(canvas, "append", [current_figure.val]);
    } else {
      current_figure.val = $_mb_129;
      current_figure.val;
      $_mb_142($_mb_137(canvas, "classList"), "add", [$_mb_134("lecture-pause")]);
      const time = $_mb_149($_mb_152, [$_mb_134("div"), $_mb_134("lecture-break-time"), $_mb_131($_mb_132($_mb_133($_mb_137(frame, "kind"), $_mb_134("break")))) ? $_mb_134("10 min") : $_mb_134("5 min")]);
      $_mb_142(canvas, "append", [time]);
    }
    if ($_mb_131($_mb_137(frame, "key"))) {
      $_mb_142(canvas, "append", [$_mb_149($_mb_152, [$_mb_134("p"), $_mb_134("lecture-key"), $_mb_149($_mb_148, [$_mb_137(frame, "key"), locale])])]);
    }
    $_mb_142(root.val, "append", [canvas]);
    const footer = $_mb_149($_mb_152, [$_mb_134("footer"), $_mb_134("lecture-footer")]);
    const previous = $_mb_149($_mb_152, [$_mb_134("button"), $_mb_134(""), $_mb_131(en) ? $_mb_134("← Previous") : $_mb_134("← 上一页")]);
    $_mb_153(previous, "disabled", $_mb_132($_mb_133(index.val, $_mb_156(0))));
    $_mb_142(previous, "addEventListener", [$_mb_134("click"), $_mb_134(() => show($_mb_275($_mb_279(index.val) - $_mb_279($_mb_156(1))), $_mb_154()))]);
    const elapsed = $_mb_142($_mb_142(frames.val, "slice", [$_mb_156(0), index.val]), "reduce", [$_mb_134((sum, f) => $_mb_280(sum, $_mb_137(f, "minutes"))), $_mb_156(0)]);
    $_mb_142(footer, "append", [previous, $_mb_149($_mb_152, [$_mb_134("span"), $_mb_134("lecture-position"), $_mb_134(`${$_mb_276($_mb_280(index.val, $_mb_156(1)))} / ${$_mb_276($_mb_137(frames.val, "length"))} · ${$_mb_276(elapsed)}–${$_mb_276($_mb_280(elapsed, $_mb_137(frame, "minutes")))} min`)])]);
    const next = $_mb_149($_mb_152, [$_mb_134("button"), $_mb_134(""), $_mb_131(en) ? $_mb_134("Next →") : $_mb_134("下一页 →")]);
    $_mb_153(next, "disabled", $_mb_132($_mb_133(index.val, $_mb_275($_mb_279($_mb_137(frames.val, "length")) - $_mb_279($_mb_156(1))))));
    $_mb_142(next, "addEventListener", [$_mb_134("click"), $_mb_134(() => show($_mb_280(index.val, $_mb_156(1)), $_mb_154()))]);
    $_mb_142(footer, "append", [next]);
    $_mb_142(root.val, "append", [footer]);
    $_mb_153(notes, "hidden", $_mb_132(!$_mb_131(notes_open.val)));
    $_mb_142(notes, "setAttribute", [$_mb_134("aria-label"), $_mb_131(en) ? $_mb_134("Speaker notes") : $_mb_134("讲稿")]);
    $_mb_142(notes, "append", [$_mb_149($_mb_152, [$_mb_134("strong"), $_mb_134(""), $_mb_134(`${$_mb_276($_mb_131(en) ? $_mb_134("Speaking time") : $_mb_134("讲授时间"))} · ${$_mb_276($_mb_137(frame, "minutes"))} min`)])]);
    const script_links = $_mb_149($_mb_152, [$_mb_134("p"), $_mb_134("speaker-script-links")]);
    const script_link = $_mb_149($_mb_152, [$_mb_134("a"), $_mb_134(""), $_mb_131(en) ? $_mb_134("Complete Chinese script") : $_mb_134("整套逐页讲稿")]);
    $_mb_153(script_link, "href", $_mb_149($_mb_143, [$_mb_134(`./ai-speaker-script.html#${$_mb_276($_mb_149($_mb_136("encodeURIComponent"), [$_mb_137(frame, "id")]))}`)]));
    $_mb_153(script_link, "target", $_mb_134("_blank"));
    $_mb_153(script_link, "rel", $_mb_134("noopener"));
    $_mb_142(script_links, "append", [script_link]);
    $_mb_142(notes, "append", [script_links]);
    if ($_mb_131($_mb_141($_mb_132(!$_mb_131(en)), () => $_mb_137(frame, "speaking")))) {
      const script = $_mb_137(frame, "speaking");
      const verbatim = $_mb_149($_mb_152, [$_mb_134("section"), $_mb_134("speaker-verbatim")]);
      $_mb_142(verbatim, "setAttribute", [$_mb_134("aria-label"), $_mb_134("逐字讲解稿")]);
      $_mb_142(verbatim, "append", [$_mb_149($_mb_152, [$_mb_134("h2"), $_mb_134(""), $_mb_134(`第 ${$_mb_276($_mb_137(frame, "number"))} / ${$_mb_276($_mb_137(frames.val, "length"))} 页 · ${$_mb_276(elapsed)}–${$_mb_276($_mb_280(elapsed, $_mb_137(frame, "minutes")))} 分钟`)]), $_mb_149($_mb_152, [$_mb_134("p"), $_mb_134("speaker-spoken"), $_mb_137(script, "opening")])]);
      if ($_mb_131($_mb_137($_mb_137(script, "steps"), "length"))) {
        $_mb_142(verbatim, "append", [$_mb_149($_mb_152, [$_mb_134("p"), $_mb_134("speaker-direction"), $_mb_134("演示按钮会恢复该示例的初始数值。灰色操作提示不朗读。")])]);
      }
      const _bind$3 = $_mb_160($_mb_137(script, "steps"));
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind$4) {
          const item = _bind$5[_];
          const section = $_mb_149($_mb_152, [$_mb_134("section"), $_mb_134(`speaker-segment${$_mb_276($_mb_131($_mb_132($_mb_133($_mb_137(item, "step"), $_mb_156(1)))) ? $_mb_134(" note-current") : $_mb_134(""))}`)]);
          $_mb_153($_mb_137(section, "dataset"), "noteStep", $_mb_149($_mb_136("String"), [$_mb_137(item, "step")]));
          $_mb_142(section, "append", [$_mb_149($_mb_152, [$_mb_134("h3"), $_mb_134(""), $_mb_134(`${$_mb_276($_mb_137(item, "step"))} · ${$_mb_276($_mb_137(item, "label"))}`)])]);
          const action = $_mb_149($_mb_152, [$_mb_134("p"), $_mb_134("speaker-direction"), $_mb_137(item, "action")]);
          const show_step = $_mb_149($_mb_152, [$_mb_134("button"), $_mb_134("speaker-demo"), $_mb_134("演示这一步")]);
          $_mb_153(show_step, "type", $_mb_134("button"));
          $_mb_142(show_step, "setAttribute", [$_mb_134("aria-label"), $_mb_134(`演示第 ${$_mb_276($_mb_137(item, "step"))} 步：${$_mb_276($_mb_137(item, "label"))}`)]);
          $_mb_142(show_step, "addEventListener", [$_mb_134("click"), $_mb_134(() => $_mb_285(current_figure.val, "goToStep", [$_mb_137(item, "step"), $_mb_159(new $_mb_3([{ _0: "resetExperiment", _1: $_mb_132(true) }], 1))]))]);
          $_mb_142(section, "append", [action, show_step, $_mb_149($_mb_152, [$_mb_134("p"), $_mb_134("speaker-spoken"), $_mb_137(item, "text")])]);
          $_mb_142(verbatim, "append", [section]);
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _bind$6 = $_mb_160($_mb_162($_mb_137(script, "guidance"), () => $_mb_281([])));
      const _bind$7 = _bind$6.len;
      const _bind$8 = _bind$6.buf;
      let _tmp$3 = 0;
      while (true) {
        const _ = _tmp$3;
        if (_ < _bind$7) {
          const item = _bind$8[_];
          $_mb_142(verbatim, "append", [$_mb_149($_mb_152, [$_mb_134("p"), $_mb_134("speaker-direction"), $_mb_137(item, "action")]), $_mb_149($_mb_152, [$_mb_134("p"), $_mb_134("speaker-spoken"), $_mb_137(item, "text")])]);
          _tmp$3 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      $_mb_142(verbatim, "append", [$_mb_149($_mb_152, [$_mb_134("h3"), $_mb_134(""), $_mb_134("收束与衔接")]), $_mb_149($_mb_152, [$_mb_134("p"), $_mb_134("speaker-spoken"), $_mb_137(script, "closing")])]);
      $_mb_142(notes, "append", [verbatim]);
    }
    const preparation = $_mb_149($_mb_152, [$_mb_134("details"), $_mb_134("speaker-preparation")]);
    const preparation_title = $_mb_149($_mb_152, [$_mb_134("summary"), $_mb_134(""), $_mb_131(en) ? $_mb_134("Teaching outline and reference") : $_mb_134("备课参考：原理、节奏与学生追问")]);
    $_mb_142(preparation, "append", [preparation_title]);
    $_mb_153(preparation, "open", $_mb_162(en, () => $_mb_132(!$_mb_131($_mb_137(frame, "speaking")))));
    const reference = $_mb_149($_mb_152, [$_mb_134("div"), $_mb_134("speaker-reference")]);
    if ($_mb_131($_mb_137(frame, "teaching"))) {
      const teaching = $_mb_137(frame, "teaching");
      $_mb_142(reference, "append", [$_mb_149($_mb_152, [$_mb_134("p"), $_mb_134("speaker-opening"), $_mb_149($_mb_148, [$_mb_137(teaching, "opening"), locale])])]);
      if ($_mb_131($_mb_137(teaching, "pacing"))) {
        $_mb_142(reference, "append", [$_mb_149($_mb_152, [$_mb_134("p"), $_mb_134("speaker-pacing"), $_mb_131(en) ? $_mb_134(`Plan: explain ${$_mb_276($_mb_137($_mb_137(teaching, "pacing"), "speech_seconds"))}s · demonstrate ${$_mb_276($_mb_137($_mb_137(teaching, "pacing"), "demo_seconds"))}s · observe/question ${$_mb_276($_mb_280($_mb_137($_mb_137(teaching, "pacing"), "processing_seconds"), $_mb_137($_mb_137(teaching, "pacing"), "question_seconds")))}s · transition/margin ${$_mb_276($_mb_280($_mb_137($_mb_137(teaching, "pacing"), "transition_seconds"), $_mb_137($_mb_137(teaching, "pacing"), "margin_seconds")))}s`) : $_mb_134(`安排：讲述 ${$_mb_276($_mb_137($_mb_137(teaching, "pacing"), "speech_seconds"))} 秒 · 演示 ${$_mb_276($_mb_137($_mb_137(teaching, "pacing"), "demo_seconds"))} 秒 · 观察/追问 ${$_mb_276($_mb_280($_mb_137($_mb_137(teaching, "pacing"), "processing_seconds"), $_mb_137($_mb_137(teaching, "pacing"), "question_seconds")))} 秒 · 转场/余量 ${$_mb_276($_mb_280($_mb_137($_mb_137(teaching, "pacing"), "transition_seconds"), $_mb_137($_mb_137(teaching, "pacing"), "margin_seconds")))} 秒`)])]);
      }
      $_mb_142(reference, "append", [$_mb_149($_mb_152, [$_mb_134("p"), $_mb_134("speaker-action"), $_mb_149($_mb_148, [$_mb_137(teaching, "demonstration"), locale])]), $_mb_149($_mb_152, [$_mb_134("p"), $_mb_134("speaker-pause"), $_mb_149($_mb_148, [$_mb_137(teaching, "pause"), locale])])]);
    }
    const paragraphs = $_mb_162($_mb_151($_mb_137(frame, "notes"), $_mb_131(en) ? $_mb_134("en") : $_mb_134("zh")), () => $_mb_281([]));
    $_mb_142(paragraphs, "forEach", [$_mb_134((paragraph, i) => {
      const p = $_mb_149($_mb_152, [$_mb_134("p"), $_mb_131($_mb_132($_mb_133(i, $_mb_156(0)))) ? $_mb_134("note-current") : $_mb_134(""), paragraph]);
      if ($_mb_131($_mb_132($_mb_279(i) < $_mb_279($_mb_162($_mb_137($_mb_137($_mb_137(frame, "visual"), "steps"), "length"), () => $_mb_156(0)))))) {
        $_mb_153($_mb_137(p, "dataset"), "noteStep", $_mb_280(i, $_mb_156(1)));
      } else {
        $_mb_142($_mb_137(p, "classList"), "add", [$_mb_134("note-transition")]);
      }
      $_mb_142(reference, "append", [p]);
      return $_mb_154();
    })]);
    if ($_mb_131($_mb_137(frame, "background_notes"))) {
      const more = $_mb_149($_mb_152, [$_mb_134("details"), $_mb_134("note-background")]);
      const summary = $_mb_149($_mb_152, [$_mb_134("summary"), $_mb_134(""), $_mb_131(en) ? $_mb_134("Further explanation") : $_mb_134("补充说明")]);
      $_mb_142(more, "append", [summary]);
      const _bind$3 = $_mb_160($_mb_151($_mb_137(frame, "background_notes"), $_mb_131(en) ? $_mb_134("en") : $_mb_134("zh")));
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind$4) {
          const p = _bind$5[_];
          $_mb_142(more, "append", [$_mb_149($_mb_152, [$_mb_134("p"), $_mb_134(""), p])]);
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      $_mb_142(reference, "append", [more]);
    }
    if ($_mb_131($_mb_137(frame, "primary_notes"))) {
      const section = $_mb_149($_mb_152, [$_mb_134("section"), $_mb_134("note-primary")]);
      $_mb_142(section, "append", [$_mb_149($_mb_152, [$_mb_134("h2"), $_mb_134(""), $_mb_131(en) ? $_mb_134("Teaching detail") : $_mb_134("讲解细节")])]);
      const _bind$3 = $_mb_160($_mb_151($_mb_137(frame, "primary_notes"), $_mb_131(en) ? $_mb_134("en") : $_mb_134("zh")));
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind$4) {
          const p = _bind$5[_];
          $_mb_142(section, "append", [$_mb_149($_mb_152, [$_mb_134("p"), $_mb_134(""), p])]);
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      $_mb_142(reference, "append", [section]);
    }
    if ($_mb_131($_mb_137(frame, "teaching"))) {
      const more = $_mb_149($_mb_152, [$_mb_134("details"), $_mb_134("note-questions")]);
      const summary = $_mb_149($_mb_152, [$_mb_134("summary"), $_mb_134(""), $_mb_131(en) ? $_mb_134("Student questions: why, how, connection") : $_mb_134("学生追问：为什么、怎么算、怎样衔接")]);
      $_mb_142(more, "append", [summary]);
      const _bind$3 = $_mb_160($_mb_137($_mb_137(frame, "teaching"), "questions"));
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind$4) {
          const item = _bind$5[_];
          $_mb_142(more, "append", [$_mb_149($_mb_152, [$_mb_134("h3"), $_mb_134(""), $_mb_149($_mb_148, [$_mb_137(item, "question"), locale])]), $_mb_149($_mb_152, [$_mb_134("p"), $_mb_134(""), $_mb_149($_mb_148, [$_mb_137(item, "answer"), locale])])]);
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      $_mb_142(reference, "append", [more]);
      if ($_mb_131($_mb_132($_mb_279($_mb_137($_mb_137($_mb_137(frame, "teaching"), "recovery"), "seconds")) > $_mb_279($_mb_156(0))))) {
        const cut = $_mb_149($_mb_152, [$_mb_134("details"), $_mb_134("note-recovery")]);
        $_mb_142(cut, "append", [$_mb_149($_mb_152, [$_mb_134("summary"), $_mb_134(""), $_mb_131(en) ? $_mb_134(`If behind: save ${$_mb_276($_mb_137($_mb_137($_mb_137(frame, "teaching"), "recovery"), "seconds"))}s`) : $_mb_134(`若落后：可缩短 ${$_mb_276($_mb_137($_mb_137($_mb_137(frame, "teaching"), "recovery"), "seconds"))} 秒`)]), $_mb_149($_mb_152, [$_mb_134("p"), $_mb_134(""), $_mb_149($_mb_148, [$_mb_137($_mb_137($_mb_137(frame, "teaching"), "recovery"), "instruction"), locale])])]);
        $_mb_142(reference, "append", [cut]);
      }
    }
    $_mb_142(preparation, "append", [reference]);
    $_mb_142(notes, "append", [preparation]);
    $_mb_285(current_figure.val, "addEventListener", [$_mb_134("lecturestep"), $_mb_134((event) => {
      $_mb_142($_mb_142(notes, "querySelectorAll", [$_mb_134("[data-note-step]")]), "forEach", [$_mb_134((p) => $_mb_142($_mb_137(p, "classList"), "toggle", [$_mb_134("note-current"), $_mb_132($_mb_133($_mb_149($_mb_136("Number"), [$_mb_137($_mb_137(p, "dataset"), "noteStep")]), $_mb_137($_mb_137(event, "detail"), "step")))]))]);
      return $_mb_154();
    })]);
    $_mb_142(root.val, "append", [notes]);
    $_mb_153($_mb_137(root.val, "dataset"), "slideId", $_mb_137(frame, "id"));
    $_mb_142(root.val, "setAttribute", [$_mb_134("aria-label"), $_mb_131(en) ? $_mb_134("AI class") : $_mb_134("AI 课堂")]);
    if ($_mb_131(update_url)) {
      const url = $_mb_139("URL", [$_mb_137($_mb_136("location"), "href")]);
      $_mb_142($_mb_137(url, "searchParams"), "set", [$_mb_134("view"), $_mb_134("lecture")]);
      $_mb_142($_mb_137(url, "searchParams"), "set", [$_mb_134("page"), $_mb_137(frame, "page_id")]);
      $_mb_142($_mb_137(url, "searchParams"), "set", [$_mb_134("slide"), $_mb_137(frame, "id")]);
      $_mb_142($_mb_136("history"), "pushState", [$_mb_159(new $_mb_3([], 0)), $_mb_134(""), url]);
    }
    $_mb_142(heading, "focus", [$_mb_159(new $_mb_3([{ _0: "preventScroll", _1: $_mb_132(true) }], 1))]);
    return $_mb_154();
  };
  const open = (page_id, slide_id, arg_2) => $_mb_274($_mb_273((_cont, _err_cont) => {
    const update_url = $_mb_158(arg_2, () => $_mb_132(true));
    const source_url = $_mb_137($_mb_136("location"), "href");
    if ($_mb_131($_mb_132(!$_mb_131(data.val)))) {
      const _bind$3 = $_mb_272(() => $_mb_149($_mb_136("fetch"), [$_mb_149($_mb_143, [$_mb_134("./ai-lecture.json")]), $_mb_159(new $_mb_3([{ _0: "cache", _1: $_mb_131($_mb_140) ? $_mb_134("default") : $_mb_134("no-store") }], 1))]), (_cont_param) => {
        let _err;
        _L: {
          const _bind$4 = $_mb_304(new $_mb_103(_cont_param, data, frames, root, focus_before, language, show, page_id, slide_id, update_url, source_url, _cont, _err_cont));
          let _tmp$2;
          if (_bind$4.$tag === 1) {
            const _ok = _bind$4;
            _tmp$2 = _ok._0;
          } else {
            const _err$2 = _bind$4;
            _err = _err$2._0;
            break _L;
          }
          const _tmp$3 = _tmp$2;
          if (_tmp$3.$tag === 1) {
            const _Some = _tmp$3;
            const _payload = _Some._0;
            _cont(_payload);
            return;
          } else {
            return;
          }
        }
        _err_cont(_err);
      }, _err_cont);
      let _tmp$2;
      if (_bind$3.$tag === 1) {
        const _ok = _bind$3;
        _tmp$2 = _ok._0;
      } else {
        return _bind$3;
      }
      const _tmp$3 = _tmp$2;
      if (_tmp$3.$tag === 1) {
        const _Some = _tmp$3;
        const _payload = _Some._0;
        return $_mb_304(new $_mb_103(_payload, data, frames, root, focus_before, language, show, page_id, slide_id, update_url, source_url, _cont, _err_cont));
      } else {
        return new $_mb_56($_mb_48);
      }
    } else {
      return $_mb_304(new $_mb_101(undefined, data, frames, root, focus_before, language, show, page_id, slide_id, update_url, source_url));
    }
  }));
  $_mb_142($_mb_136("window"), "addEventListener", [$_mb_134("keydown"), $_mb_134((event) => {
    if ($_mb_131($_mb_162($_mb_162($_mb_162($_mb_162($_mb_132(!$_mb_131(root.val)), () => $_mb_137(event, "ctrlKey")), () => $_mb_137(event, "metaKey")), () => $_mb_137(event, "altKey")), () => $_mb_142($_mb_281([$_mb_134("INPUT"), $_mb_134("TEXTAREA"), $_mb_134("SELECT")]), "includes", [$_mb_137($_mb_137(event, "target"), "tagName")])))) {
      return $_mb_154();
    }
    if ($_mb_131($_mb_142(root.val, "querySelector", [$_mb_134("dialog[open]")]))) {
      return $_mb_154();
    }
    if ($_mb_131($_mb_132($_mb_133($_mb_137(event, "key"), $_mb_134("Escape"))))) {
      close($_mb_154());
    } else {
      if ($_mb_131($_mb_142($_mb_281([$_mb_134("ArrowRight"), $_mb_134("PageDown")]), "includes", [$_mb_137(event, "key")]))) {
        show($_mb_280(index.val, $_mb_156(1)), $_mb_154());
      } else {
        if ($_mb_131($_mb_142($_mb_281([$_mb_134("ArrowLeft"), $_mb_134("PageUp")]), "includes", [$_mb_137(event, "key")]))) {
          show($_mb_275($_mb_279(index.val) - $_mb_279($_mb_156(1))), $_mb_154());
        } else {
          if ($_mb_131($_mb_141($_mb_132($_mb_133($_mb_137(event, "code"), $_mb_134("Space"))), () => $_mb_132(!$_mb_133($_mb_137($_mb_137(event, "target"), "tagName"), $_mb_134("BUTTON")))))) {
            $_mb_285(current_figure.val, "advance", []);
          } else {
            return $_mb_154();
          }
        }
      }
    }
    $_mb_142(event, "preventDefault", []);
    $_mb_142(event, "stopImmediatePropagation", []);
    return $_mb_154();
  }), $_mb_132(true)]);
  $_mb_142($_mb_136("document"), "addEventListener", [$_mb_134("visibilitychange"), $_mb_134(() => {
    if ($_mb_131($_mb_137($_mb_136("document"), "hidden"))) {
      $_mb_303(current_figure);
    }
    return $_mb_154();
  })]);
  return $_mb_284($_mb_159(new $_mb_3([{ _0: "open", _1: $_mb_134(open) }, { _0: "close", _1: $_mb_134(close) }], 2)), "active", $_mb_134(() => $_mb_149($_mb_136("Boolean"), [root.val])));
}
function $_mb_306() {
  const document = $_mb_136("document");
  if ($_mb_266(document)) {
    $_mb_270(document, "visibilitychange", (_discard_) => {
      if ($_mb_265(document, "hidden")) {
        const _bind$3 = $_mb_269(".teaching-figure", $_mb_48);
        const _bind$4 = _bind$3.len;
        const _bind$5 = _bind$3.buf;
        let _tmp$2 = 0;
        while (true) {
          const _ = _tmp$2;
          if (_ < _bind$4) {
            const figure_node = _bind$5[_];
            $_mb_285(figure_node, "stop", []);
            _tmp$2 = _ + 1 | 0;
            continue;
          } else {
            return;
          }
        }
      } else {
        return;
      }
    }, false);
  }
  return $_mb_159(new $_mb_3([{ _0: "pick", _1: $_mb_148 }, { _0: "flatten", _1: $_mb_134($_mb_299) }, { _0: "pointAlong", _1: $_mb_134($_mb_293) }, { _0: "figure", _1: $_mb_134($_mb_298) }, { _0: "courseIndex", _1: $_mb_134($_mb_302) }, { _0: "indexItems", _1: $_mb_134($_mb_300) }, { _0: "createController", _1: $_mb_134($_mb_305) }], 7));
}
const api = $_mb_306();
if (typeof window !== "undefined") window.LunaLecture = api;
if (typeof module !== "undefined") module.exports = api;
})();
