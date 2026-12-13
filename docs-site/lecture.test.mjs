// Generated from docs-site/src/lecture_tests by moon run docs-site/build.mbtx
import { createRequire as createRequire$1903 } from "node:module";
import { dirname as dirname$1901 } from "node:path";
function $_mb_0(param0, param1, param2) {
  this.str = param0;
  this.start = param1;
  this.end = param2;
}
function $_mb_1(param0, param1, param2, param3) {
  this.coro_id = param0;
  this.curr_coro = param1;
  this.run_later = param2;
  this.all_coros = param3;
}
function $_mb_2(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function $_mb_3(param0, param1, param2) {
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
function $_mb_4(param0) {
  this.val = param0;
}
var $_mb_5 = () => {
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
var $_mb_6 = (x, radix) => {
  return x.toString(radix);
};
function $_mb_7(param0, param1) {
  this.f = param0;
  this.size_hint = param1;
}
function _M0TPB4IterGcE(param0, param1) {
  this.f = param0;
  this.size_hint = param1;
}
function _M0TPB8MutLocalGiE(param0) {
  this.val = param0;
}
function $make_array_len_and_init(a, b) {
  const arr = new Array(a);
  arr.fill(b);
  return arr;
}
var $_mb_8 = (s, start, end, p) => {
  if (end - start < p.length) return -1;
  if (end === s.length) return s.indexOf(p, start);
  const i = s.substring(start, end).indexOf(p);
  return i < 0 ? i : start + i;
};
var $_mb_9 = (s, start, end) => start === 0 && end === s.length ? s : s.substring(start, end);
var $_mb_10 = (c) => String.fromCharCode(c);
function $_mb_11(param0) {
  this.val = param0;
}
function $_mb_12(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function $_mb_13(param0, param1, param2) {
  this.buf = param0;
  this.len = param1;
  this.head = param2;
}
function $_mb_14(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function $_mb_15(param0, param1, param2, param3, param4) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
}
function $_mb_16(param0, param1, param2, param3, param4) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
}
function $_mb_17(param0) {
  this.val = param0;
}
function $_mb_18() {}
$_mb_18.prototype.$tag = 0;
var $_mb_19 = new $_mb_18();
function $_mb_20(param0) {
  this._0 = param0;
}
$_mb_20.prototype.$tag = 1;
function $_mb_21() {}
$_mb_21.prototype.$tag = 2;
var $_mb_22 = new $_mb_21();
function $_mb_23() {}
$_mb_23.prototype.$tag = 3;
var $_mb_24 = new $_mb_23();
function $_mb_25(param0) {
  this._0 = param0;
}
$_mb_25.prototype.$tag = 4;
function $_mb_26(param0) {
  this._0 = param0;
}
$_mb_26.prototype.$tag = 0;
function $_mb_27(param0) {
  this._0 = param0;
}
$_mb_27.prototype.$tag = 1;
function $_mb_28() {}
$_mb_28.prototype.$tag = 2;
var $_mb_29 = new $_mb_28();
function $_mb_30(param0) {
  this._0 = param0;
}
$_mb_30.prototype.$tag = 1;
function $_mb_31(param0) {
  this._0 = param0;
}
$_mb_31.prototype.$tag = 0;
function $_mb_32(param0) {
  this._0 = param0;
}
$_mb_32.prototype.$tag = 0;
function $_mb_33(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_33.prototype.$tag = 0;
function $_mb_34(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_34.prototype.$tag = 1;
function $_mb_35(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_35.prototype.$tag = 2;
function $_mb_36(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_36.prototype.$tag = 3;
function $_mb_37(param0, param1, param2, param3, param4, param5, param6) {
  this.coro_id = param0;
  this.state = param1;
  this.shielded = param2;
  this.cancelled = param3;
  this.ready = param4;
  this.downstream = param5;
  this.loc = param6;
}
function $_mb_38(param0) {
  this._0 = param0;
}
$_mb_38.prototype.$tag = 0;
function $_mb_39(param0) {
  this._0 = param0;
}
$_mb_39.prototype.$tag = 1;
function $_mb_40(param0) {
  this._0 = param0;
}
$_mb_40.prototype.$tag = 0;
function $_mb_41(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_41.prototype.$tag = 1;
function $_mb_42(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_42.prototype.$tag = 2;
function $_mb_43(param0) {
  this._0 = param0;
}
$_mb_43.prototype.$tag = 0;
function $_mb_44(param0) {
  this._0 = param0;
}
$_mb_44.prototype.$tag = 1;
function $_mb_45() {}
$_mb_45.prototype.$tag = 0;
var $_mb_46 = new $_mb_45();
function $_mb_47(param0) {
  this._0 = param0;
}
$_mb_47.prototype.$tag = 1;
function $_mb_48(param0) {
  this._0 = param0;
}
$_mb_48.prototype.$tag = 0;
function $_mb_49(param0) {
  this._0 = param0;
}
$_mb_49.prototype.$tag = 1;
var $_mb_50 = (duration, f) => setTimeout(f, duration);
var $_mb_51 = (controller) => controller.abort();
var $_mb_52 = (p, resolve, reject) => p.then(resolve, reject);
function $_mb_53(param0) {
  this._0 = param0;
}
$_mb_53.prototype.$tag = 0;
function $_mb_54(param0) {
  this._0 = param0;
}
$_mb_54.prototype.$tag = 1;
function $_mb_55(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_55.prototype.$tag = 0;
function $_mb_56(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_56.prototype.$tag = 1;
function $_mb_57(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_57.prototype.$tag = 2;
function $_mb_58(param0, param1, param2) {
  this.coro = param0;
  this.ret = param1;
  this.err = param2;
}
var $_mb_59 = (signal) => signal.aborted;
var $_mb_60 = (signal, f) => signal.addEventListener('abort', f, { once: true });
var $_mb_61 = (signal, f) => signal.removeEventListener('abort', f);
var $_mb_62 = () => {
   const err = new Error()
   err.name = 'AbortError'
   return err
 };
var $_mb_63 = (f) => new Promise(f);
function $_mb_64(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_64.prototype.$tag = 0;
function $_mb_65(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_65.prototype.$tag = 1;
function $_mb_66(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_66.prototype.$tag = 2;
function $_mb_67(param0, param1, param2, param3) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
  this._3 = param3;
}
$_mb_67.prototype.$tag = 3;
var $_mb_68 = (v) => v.toString();
var $_mb_69 = (self) => self.toString();
var $_mb_70 = () => globalThis;
var $_mb_71 = (obj, key) => obj[key];
var $_mb_72 = (obj, key, value) => { obj[key] = value };
var $_mb_73 = (self, args) => self(...args);
var $_mb_74 = (self, key, args) => self[key](...args);
var $_mb_75 = (self, args) => new self(...args);
var $_mb_76 = () => new Object();
var $_mb_77 = () => null;
var $_mb_78 = (op, on_ok, on_error) => { try { on_ok(op()); } catch (e) { on_error(e); } };
var $_mb_79 = () => undefined;
function $_mb_80(param0) {
  this.val = param0;
}
function $_mb_81(param0) {
  this._0 = param0;
}
$_mb_81.prototype.$tag = 0;
function $_mb_82(param0) {
  this._0 = param0;
}
$_mb_82.prototype.$tag = 1;
function $_mb_83(param0) {
  this._0 = param0;
}
$_mb_83.prototype.$tag = 0;
function $_mb_84(param0) {
  this._0 = param0;
}
$_mb_84.prototype.$tag = 1;
var $_mb_85 = (n) => Object.is(n, null);
var $_mb_86 = (n) => Object.is(n, undefined);
var $_mb_87 = (n) => Object.is(typeof n, "number");
var $_mb_88 = (n) => Object.is(typeof n, "string");
var $_mb_89 = (self) => self.cause;
function $_mb_90() {}
$_mb_90.prototype.$tag = 0;
var $_mb_91 = new $_mb_90();
function $_mb_92(param0) {
  this._0 = param0;
}
$_mb_92.prototype.$tag = 1;
function $_mb_93() {}
$_mb_93.prototype.$tag = 0;
var $_mb_94 = new $_mb_93();
function $_mb_95(param0) {
  this._0 = param0;
}
$_mb_95.prototype.$tag = 1;
function $_mb_96(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function $_mb_97(param0) {
  this.val = param0;
}
function $_mb_98(param0) {
  this._0 = param0;
}
$_mb_98.prototype.$tag = 0;
function $_mb_99(param0, param1, param2, param3, param4, param5) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
  this._3 = param3;
  this._4 = param4;
  this._5 = param5;
}
$_mb_99.prototype.$tag = 1;
function $_mb_100(param0, param1, param2, param3, param4, param5, param6, param7, param8) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
  this._3 = param3;
  this._4 = param4;
  this._5 = param5;
  this._6 = param6;
  this._7 = param7;
  this._8 = param8;
}
$_mb_100.prototype.$tag = 2;
function $_mb_101(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9) {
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
}
$_mb_101.prototype.$tag = 3;
function $_mb_102(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9) {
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
}
$_mb_102.prototype.$tag = 4;
function $_mb_103(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_103.prototype.$tag = 5;
function $_mb_104(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_104.prototype.$tag = 0;
function $_mb_105(param0, param1, param2, param3) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
  this._3 = param3;
}
$_mb_105.prototype.$tag = 1;
function $_mb_106(param0) {
  this._0 = param0;
}
$_mb_106.prototype.$tag = 0;
function $_mb_107(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_107.prototype.$tag = 0;
function $_mb_108(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_108.prototype.$tag = 0;
function $_mb_109(param0, param1, param2, param3) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
  this._3 = param3;
}
$_mb_109.prototype.$tag = 1;
function $_mb_110(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_110.prototype.$tag = 2;
var $_mb_111 = { method_0: $_mb_112, method_1: $_mb_113 };
var $_mb_114 = { method_0: $_mb_115, method_1: $_mb_116, method_2: $_mb_117, method_3: $_mb_118, method_4: $_mb_119, method_5: $_mb_120 };
function $_mb_121(_e) {
  return $_mb_122[_e.$tag]._0;
}
function $_mb_123(_e) {
  const _f = $_mb_122[_e.$tag]._1;
  return _f(_e);
}
var $_mb_124 = { _0: "", _1: $_mb_125 };
var $_mb_126 = { _0: "", _1: $_mb_127 };
var $_mb_128 = { _0: "moonbitlang/core/builtin.Cancelled.Cancelled", _1: $_mb_121 };
var $_mb_122 = [$_mb_124, $_mb_126, $_mb_128];
var $_mb_129 = 0;
var $_mb_130 = 0;
var $_mb_131 = 0;
var $_mb_132 = 0;
var $_mb_133 = 0;
var $_mb_134 = 0;
var $_mb_135 = $_mb_70();
var $_mb_136 = 0;
var $_mb_137 = new $_mb_0(".", 0, 1);
var $_mb_138 = $_mb_139();
var $_mb_140 = $_mb_141($_mb_142("node:module"), "createRequire");
var $_mb_143 = $_mb_144($_mb_140, [$_mb_145($_mb_138, "url")]);
var $_mb_146 = $_mb_144($_mb_143, [$_mb_147("./lecture.js")]);
var $_mb_148 = $_mb_145($_mb_146, "pointAlong");
var $_mb_149 = $_mb_144($_mb_143, [$_mb_147("./lecture-studio.js")]);
var $_mb_150 = $_mb_145($_mb_149, "weightedMix");
var $_mb_151 = $_mb_142("node:assert/strict");
var $_mb_152 = $_mb_145($_mb_146, "flatten");
var $_mb_153 = $_mb_154($_mb_155("JSON"), "parse", [$_mb_154($_mb_142("node:fs"), "readFileSync", [$_mb_156("URL", [$_mb_147("./ai-lecture.json"), $_mb_145($_mb_138, "url")]), $_mb_147("utf8")])]);
var $_mb_157 = $_mb_145($_mb_146, "pick");
var $_mb_158 = $_mb_154($_mb_155("JSON"), "parse", [$_mb_154($_mb_142("node:fs"), "readFileSync", [$_mb_156("URL", [$_mb_147("./coursebook.json"), $_mb_145($_mb_138, "url")]), $_mb_147("utf8")])]);
var $_mb_159 = $_mb_145($_mb_146, "indexItems");
var _M0FPB4seed = $_mb_5();
const _bind = [];
const _tmp = $_mb_160(new $_mb_2(_bind, 0, 0), undefined);
const _bind$2 = [];
var $_mb_161 = new $_mb_1(0, undefined, _tmp, $_mb_162(new $_mb_2(_bind$2, 0, 0), undefined));
var $_mb_163 = $_mb_161;
var $_mb_164 = 1;
var $_mb_165 = $_mb_141($_mb_142("node:fs/promises"), "readFile");
var $_mb_166 = $_mb_142("node:test");
var $_mb_167 = $_mb_145($_mb_149, "sortExample");
var $_mb_168 = $_mb_145($_mb_149, "trainingStep");
var $_mb_169 = $_mb_145($_mb_149, "probabilities");
var $_mb_170 = $_mb_145($_mb_149, "choose");
const _p = $_mb_171();
var $_mb_172 = _p;
var $_mb_173 = $_mb_145($_mb_149, "weekendChoice");
var $_mb_174 = $_mb_145($_mb_149, "scheduling");
var $_mb_175 = $_mb_144($_mb_143, [$_mb_147("./whiteboard-studio.js")]);
var $_mb_176 = $_mb_142("node:vm");
function $_mb_177(self, start, end) {
  return new $_mb_0(self.str, self.start + start | 0, self.start + end | 0);
}
function $_mb_178(acc, input) {
  const _p$2 = (acc >>> 0) + ((Math.imul(input, -1028477379) | 0) >>> 0) | 0;
  return Math.imul(_p$2 << 17 | (_p$2 >>> 15 | 0), 668265263) | 0;
}
function $_mb_179(self, input) {
  self.acc = $_mb_178(self.acc, input);
}
function $_mb_180(self, value) {
  self.acc = (self.acc >>> 0) + (4 >>> 0) | 0;
  $_mb_179(self, value);
}
function $_mb_181(self, start, end) {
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
  return new $_mb_3(self, lo, hi$2);
}
function $_mb_182(dst, dst_offset, src, src_offset, len) {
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
function $_mb_183(dst, dst_offset, src, src_offset, len) {
  $_mb_182(dst, dst_offset, src, src_offset, len);
}
function $_mb_184(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  $_mb_183(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function $_mb_185(self, obj) {
  $_mb_186(obj, { self: self, method_table: $_mb_114 });
}
function $_mb_187(src, allocate_len, len, src_offset, dst_offset) {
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
    return $_mb_184(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = $_mb_188(8);
    const _p$2 = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    $_mb_185(_string_builder, allocate_len);
    const _p$3 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    $_mb_185(_string_builder, src_offset);
    const _p$4 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    $_mb_185(_string_builder, dst_offset);
    const _p$5 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    $_mb_185(_string_builder, len);
    const _p$6 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$6}`;
    $_mb_185(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function $_mb_188(capacity) {
  return capacity >= 0 ? new $_mb_4("") : $panic("capacity must be non-negative");
}
function $_mb_118(self, ch) {
  self.val = `${self.val}${String.fromCodePoint(ch)}`;
}
function $_mb_115(self, str) {
  self.val = `${self.val}${str}`;
}
function $_mb_189(leading, trailing) {
  return (((Math.imul(leading - 55296 | 0, 1024) | 0) + trailing | 0) - 56320 | 0) + 65536 | 0;
}
function $_mb_190(self, value) {
  $_mb_180(self, value);
}
function $_mb_191(self, value) {
  $_mb_192(value, self);
}
function $_mb_193(self, value) {
  $_mb_194(value, self);
}
function $_mb_195(seed) {
  return new _M0TPB6Hasher((seed >>> 0) + (374761393 >>> 0) | 0);
}
function $_mb_196(seed$46$opt) {
  let seed;
  if (seed$46$opt === undefined) {
    seed = _M0FPB4seed;
  } else {
    const _Some = seed$46$opt;
    seed = _Some;
  }
  return $_mb_195(seed);
}
function $_mb_197(acc) {
  let acc$2 = acc;
  acc$2 = acc$2 ^ (acc$2 >>> 15 | 0);
  acc$2 = Math.imul(acc$2, -2048144777) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 13 | 0);
  acc$2 = Math.imul(acc$2, -1028477379) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 16 | 0);
  return acc$2;
}
function $_mb_198(acc) {
  return $_mb_197(acc);
}
function $_mb_199(self) {
  return $_mb_198(self.acc);
}
function $_mb_200(self) {
  const h = $_mb_196(undefined);
  $_mb_191(h, self);
  return $_mb_199(h);
}
function $_mb_201(self) {
  const h = $_mb_196(undefined);
  $_mb_193(h, self);
  return $_mb_199(h);
}
function $_mb_119(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: $_mb_114 });
}
function $_mb_120(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: $_mb_114 });
}
function $_mb_202(self, start, end) {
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
  return lo >= hi ? new $_mb_0(self, lo, lo) : new $_mb_0(self, lo, hi);
}
function $_mb_116(self, value, start, len) {
  $_mb_117(self, $_mb_202(value, start, start + len | 0));
}
function $_mb_112(self, logger) {
  logger.method_table.method_0(logger.self, self);
}
function $_mb_186(self, logger) {
  logger.method_table.method_0(logger.self, $_mb_203(self));
}
function $_mb_125(self) {
  const logger = $_mb_188(8);
  $_mb_204(self, { self: logger, method_table: $_mb_114 });
  return logger.val;
}
function $_mb_127(self) {
  const logger = $_mb_188(8);
  $_mb_205(self, { self: logger, method_table: $_mb_114 });
  return logger.val;
}
function $_mb_206(self, obj) {
  $_mb_207(obj, self);
}
function $_mb_208(self) {
  const _func = self.f;
  const result = _func();
  const _bind$3 = self.size_hint;
  if (result === undefined) {
    self.size_hint = $_mb_130;
  } else {
    if (_bind$3 === undefined) {
    } else {
      const _Some = _bind$3;
      const _n = _Some;
      self.size_hint = _n > 0 ? _n - 1 | 0 : $_mb_129;
    }
  }
  return result;
}
function _M0MPB4Iter4nextGcE(self) {
  const _func = self.f;
  const result = _func();
  const _bind$3 = self.size_hint;
  if (result === -1) {
    self.size_hint = $_mb_132;
  } else {
    if (_bind$3 === undefined) {
    } else {
      const _Some = _bind$3;
      const _n = _Some;
      self.size_hint = _n > 0 ? _n - 1 | 0 : $_mb_131;
    }
  }
  return result;
}
function $_mb_209(self, radix) {
  return $_mb_6(self, radix);
}
function $_mb_210(f, size_hint) {
  let size_hint$2;
  if (size_hint === undefined) {
    size_hint$2 = undefined;
  } else {
    const _Some = size_hint;
    const _n = _Some;
    size_hint$2 = _n > 0 ? _n : $_mb_133;
  }
  return new $_mb_7(f, size_hint$2);
}
function _M0MPB4Iter4IterGcE(f, size_hint) {
  let size_hint$2;
  if (size_hint === undefined) {
    size_hint$2 = undefined;
  } else {
    const _Some = size_hint;
    const _n = _Some;
    size_hint$2 = _n > 0 ? _n : $_mb_134;
  }
  return new _M0TPB4IterGcE(f, size_hint$2);
}
function $_mb_211(self) {
  return self.str.substring(self.start, self.end);
}
function $_mb_212(self) {
  const start = self.start;
  const end = self.end;
  const index = new _M0TPB8MutLocalGiE(start);
  return _M0MPB4Iter4IterGcE(() => {
    if (index.val < end) {
      const c1 = self.str.charCodeAt(index.val);
      if (c1 >= 55296 && c1 <= 56319 && (index.val + 1 | 0) < self.end) {
        const c2 = self.str.charCodeAt(index.val + 1 | 0);
        if (c2 >= 56320 && c2 <= 57343) {
          index.val = index.val + 2 | 0;
          return $_mb_189(c1, c2);
        }
      }
      index.val = index.val + 1 | 0;
      return c1;
    } else {
      return -1;
    }
  }, undefined);
}
function $_mb_117(self, str) {
  self.val = `${self.val}${$_mb_211(str)}`;
}
function $_mb_213(pattern) {
  const m = pattern.end - pattern.start | 0;
  const table = $make_array_len_and_init(m, 0);
  let k = 0;
  let _tmp$2 = 1;
  while (true) {
    const i = _tmp$2;
    if (i < m) {
      const c = pattern.str.charCodeAt(pattern.start + i | 0);
      while (true) {
        if (k > 0 && c !== pattern.str.charCodeAt(pattern.start + k | 0)) {
          const _tmp$3 = k - 1 | 0;
          k = _tmp$3 >>> 0 < table.length ? table[_tmp$3] : $oob();
          continue;
        } else {
          break;
        }
      }
      if (c === pattern.str.charCodeAt(pattern.start + k | 0)) {
        k = k + 1 | 0;
      }
      if (i >>> 0 < table.length) {
        table[i] = k;
      } else {
        $oob();
      }
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return table;
}
function $_mb_214(target, pattern, start) {
  const n = target.end - target.start | 0;
  const m = pattern.end - pattern.start | 0;
  const table = $_mb_213(pattern);
  let k = 0;
  let _tmp$2 = start;
  while (true) {
    const i = _tmp$2;
    if (i < n) {
      const c = target.str.charCodeAt(target.start + i | 0);
      while (true) {
        if (k > 0 && c !== pattern.str.charCodeAt(pattern.start + k | 0)) {
          const _tmp$3 = k - 1 | 0;
          k = _tmp$3 >>> 0 < table.length ? table[_tmp$3] : $oob();
          continue;
        } else {
          break;
        }
      }
      if (c === pattern.str.charCodeAt(pattern.start + k | 0)) {
        k = k + 1 | 0;
      }
      if (k === m) {
        return (i - m | 0) + 1 | 0;
      }
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function $_mb_215(data, start, candidate_end, first, last_offset, last) {
  let _tmp$2 = start;
  while (true) {
    const pos = _tmp$2;
    if (pos < candidate_end) {
      if (data.charCodeAt(pos) === first && data.charCodeAt(pos + last_offset | 0) === last) {
        return pos;
      }
      _tmp$2 = pos + 1 | 0;
      continue;
    } else {
      return -1;
    }
  }
}
function $_mb_216(data, start, candidate_end, first, last_offset, last) {
  return $_mb_215(data, start, candidate_end, first, last_offset, last);
}
function $_mb_217(left, left_start, right, right_start, length) {
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < length) {
      if (left.charCodeAt(left_start + i | 0) !== right.charCodeAt(right_start + i | 0)) {
        return false;
      }
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function $_mb_218(target, pattern) {
  const target_len = target.end - target.start | 0;
  const pattern_len = pattern.end - pattern.start | 0;
  const target_start = target.start;
  const pattern_start = pattern.start;
  const last_offset = pattern_len - 1 | 0;
  const candidate_end = ((target_start + target_len | 0) - pattern_len | 0) + 1 | 0;
  const first = pattern.str.charCodeAt(pattern.start);
  const last = pattern.str.charCodeAt(pattern.start + last_offset | 0);
  const middle_len = last_offset - 1 | 0;
  let _tmp$2 = target_start;
  let _tmp$3 = 0;
  while (true) {
    const pos = _tmp$2;
    const failures = _tmp$3;
    if (pos < candidate_end) {
      const found = $_mb_216(target.str, pos, candidate_end, first, last_offset, last);
      if (found < 0) {
        return undefined;
      }
      if ($_mb_217(target.str, found + 1 | 0, pattern.str, pattern_start + 1 | 0, middle_len)) {
        return found - target_start | 0;
      }
      const failures$2 = failures + 1 | 0;
      const scanned = found - target_start | 0;
      if (failures$2 > 64 || failures$2 > (4 + (scanned / 8 | 0) | 0)) {
        return $_mb_214(target, pattern, scanned + 1 | 0);
      }
      _tmp$2 = found + 1 | 0;
      _tmp$3 = failures$2;
      continue;
    } else {
      return undefined;
    }
  }
}
function $_mb_219(target, pattern) {
  if ((pattern.end - pattern.start | 0) <= 250) {
    const target_start = target.start;
    const pattern_start = pattern.start;
    const found = $_mb_8(target.str, target_start, target_start + (target.end - target.start | 0) | 0, $_mb_9(pattern.str, pattern_start, pattern_start + (pattern.end - pattern.start | 0) | 0));
    return found < 0 ? undefined : found - target_start | 0;
  } else {
    return $_mb_218(target, pattern);
  }
}
function $_mb_220(data, start, end, code) {
  let _tmp$2 = start;
  while (true) {
    const pos = _tmp$2;
    if (pos < end) {
      if (data.charCodeAt(pos) === code) {
        return pos;
      }
      _tmp$2 = pos + 1 | 0;
      continue;
    } else {
      return -1;
    }
  }
}
function $_mb_221(data, start, end, code) {
  return (end - start | 0) <= 8 ? $_mb_220(data, start, end, code) : $_mb_8(data, start, end, $_mb_10(code));
}
function $_mb_222(target, start, end, code) {
  const target_start = target.start;
  const found = $_mb_221(target.str, target_start + start | 0, target_start + end | 0, code);
  return found < 0 ? -1 : found - target_start | 0;
}
function $_mb_223(self, code) {
  const found = $_mb_222(self, 0, self.end - self.start | 0, code);
  return found < 0 ? undefined : found;
}
function $_mb_224(self, str) {
  const pattern_len = str.end - str.start | 0;
  switch (pattern_len) {
    case 0: {
      return $_mb_136;
    }
    case 1: {
      return $_mb_223(self, str.str.charCodeAt(str.start));
    }
    default: {
      return pattern_len > (self.end - self.start | 0) ? undefined : $_mb_219(self, str);
    }
  }
}
function $_mb_113(self) {
  return self;
}
function $_mb_225(self, f) {
  return new $_mb_7(() => {
    const _bind$3 = _M0MPB4Iter4nextGcE(self);
    if (_bind$3 === -1) {
      return undefined;
    } else {
      const _Some = _bind$3;
      const _x = _Some;
      return f(_x);
    }
  }, self.size_hint);
}
function $_mb_226(self) {
  return String.fromCodePoint(self);
}
function $_mb_227(self, sep) {
  const sep_len = sep.end - sep.start | 0;
  if (sep_len === 0) {
    return $_mb_225($_mb_212(self), (c) => {
      const _bind$3 = $_mb_226(c);
      return new $_mb_0(_bind$3, 0, _bind$3.length);
    });
  }
  const remaining = new $_mb_11(self);
  return $_mb_210(() => {
    const _bind$3 = remaining.val;
    if (_bind$3 === undefined) {
      return undefined;
    } else {
      const _Some = _bind$3;
      const _view = _Some;
      const _bind$4 = $_mb_224(_view, sep);
      if (_bind$4 === undefined) {
        remaining.val = undefined;
        return _view;
      } else {
        const _Some$2 = _bind$4;
        const _end = _Some$2;
        remaining.val = $_mb_177(_view, _end + sep_len | 0, _view.end - _view.start | 0);
        return $_mb_177(_view, 0, _end);
      }
    }
  }, undefined);
}
function $_mb_228(self, sep) {
  return $_mb_227(new $_mb_0(self, 0, self.length), sep);
}
function $_mb_203(self) {
  return $_mb_209(self, 10);
}
function $_mb_229(len) {
  return new $_mb_12(new Array(len), len);
}
function $_mb_230(self) {
  if (self.$tag === 0) {
    return $panic();
  } else {
    const _Some = self;
    return _Some._0;
  }
}
function $_mb_231(self) {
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
function $_mb_232(self, hasher) {
  $_mb_190(hasher, self);
}
function $_mb_233(self) {
  if (self.len !== 0) {
    const _buf = self.buf;
    const _head = self.head;
    const _len = self.len;
    const cap = _buf.length;
    const head_len = cap - _head | 0;
    if (head_len >= _len) {
      const _tmp$2 = $_mb_181(_buf, _head, _head + _len | 0);
      const _bind$3 = [];
      return { _0: _tmp$2, _1: new $_mb_3(_bind$3, 0, 0) };
    } else {
      return { _0: $_mb_181(_buf, _head, cap), _1: $_mb_181(_buf, 0, _len - head_len | 0) };
    }
  } else {
    const _bind$3 = [];
    const _tmp$2 = new $_mb_3(_bind$3, 0, 0);
    const _bind$4 = [];
    return { _0: _tmp$2, _1: new $_mb_3(_bind$4, 0, 0) };
  }
}
function $_mb_234(self, allocate_len, dst_offset) {
  if (self.len !== 0) {
    const _bind$3 = $_mb_233(self);
    const _front = _bind$3._0;
    const _back = _bind$3._1;
    const dst = $_mb_187(self.buf, allocate_len, _front.end - _front.start | 0, _front.start, dst_offset);
    $_mb_183(dst, dst_offset + (_front.end - _front.start | 0) | 0, self.buf, _back.start, _back.end - _back.start | 0);
    return dst;
  } else {
    return new Array(allocate_len);
  }
}
function $_mb_160(arr, capacity) {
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
  return new $_mb_13(buf, len, 0);
}
function $_mb_235(self) {
  const _p$2 = self.buf;
  const old_cap = _p$2.length;
  const new_cap = old_cap === 0 ? 8 : Math.imul(old_cap, 2) | 0;
  const new_buf = $_mb_234(self, new_cap, 0);
  self.head = 0;
  self.buf = new_buf;
}
function $_mb_236(self, value) {
  const _tmp$2 = self.len;
  const _p$2 = self.buf;
  if (_tmp$2 === _p$2.length) {
    $_mb_235(self);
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
function $_mb_237(self) {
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
function $_mb_238(capacity) {
  return (Math.imul(capacity / 16 | 0, 13) | 0) + ((Math.imul(capacity % 16 | 0, 13) | 0) / 16 | 0) | 0;
}
function $_mb_239(capacity) {
  const capacity$2 = $_mb_231(capacity);
  const _bind$3 = capacity$2 - 1 | 0;
  const _bind$4 = $_mb_238(capacity$2);
  const _bind$5 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$6 = undefined;
  return new $_mb_14(_bind$5, 0, capacity$2, _bind$3, _bind$4, _bind$6, -1);
}
function $_mb_240(length) {
  if (length <= $_mb_238(1073741824)) {
    let capacity = $_mb_231(length);
    if (length > $_mb_238(capacity)) {
      capacity = Math.imul(capacity, 2) | 0;
    }
    return capacity;
  } else {
    return $panic("Set capacity overflow");
  }
}
function $_mb_241(self, idx, entry) {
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
function $_mb_242(self, entry, new_idx) {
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
function $_mb_243(self, idx, entry) {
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
      $_mb_242(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind$3;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        $_mb_242(self, entry$2, idx$2);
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
function $_mb_244(self, outer) {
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
      $_mb_241(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind$3;
      const _curr = _Some;
      if (psl > _curr.psl) {
        $_mb_243(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        $_mb_241(self, idx, outer);
        return undefined;
      } else {
        _tmp$2 = psl + 1 | 0;
        _tmp$3 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function $_mb_245(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = $_mb_238(self.capacity);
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
      $_mb_244(self, _e);
      _tmp$2 = next_in_chain;
      continue;
    }
  }
}
function $_mb_246(self, key, hash) {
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
          $_mb_245(self);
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
            $_mb_245(self);
            _tmp$2 = 0;
            _tmp$3 = hash & self.capacity_mask;
            continue;
          }
          $_mb_243(self, idx$2, _curr_entry);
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
  const entry = new $_mb_15(_bind$3, _bind$4, psl, hash, key);
  $_mb_241(self, idx, entry);
}
function $_mb_247(self, key, hash) {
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
          $_mb_245(self);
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
            $_mb_245(self);
            _tmp$2 = 0;
            _tmp$3 = hash & self.capacity_mask;
            continue;
          }
          $_mb_243(self, idx$2, _curr_entry);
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
  const entry = new $_mb_16(_bind$3, _bind$4, psl, hash, key);
  $_mb_241(self, idx, entry);
}
function $_mb_248(self, key) {
  $_mb_246(self, key, $_mb_200(key));
}
function $_mb_249(self, key) {
  $_mb_247(self, key, $_mb_201(key));
}
function $_mb_162(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : $_mb_240(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? $_mb_240(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = $_mb_239(capacity$2);
  const _bind$3 = arr.end - arr.start | 0;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const e = arr.buf[arr.start + _ | 0];
      $_mb_248(m, e);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function $_mb_250(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : $_mb_240(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? $_mb_240(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = $_mb_239(capacity$2);
  const _bind$3 = arr.end - arr.start | 0;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const e = arr.buf[arr.start + _ | 0];
      $_mb_249(m, e);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function $_mb_251(self, entry) {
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
function $_mb_252(self, idx) {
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
          $_mb_242(self, _x, cur);
          _tmp$2 = next;
          continue;
        }
      }
    }
    self.entries[cur] = undefined;
    return;
  }
}
function $_mb_253(self, key) {
  const hash = $_mb_201(key);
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
        $_mb_251(self, _entry);
        $_mb_252(self, idx);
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
function $_mb_254(self) {
  const curr_entry = new $_mb_17(self.head);
  const len = self.size;
  const remaining = new _M0TPB8MutLocalGiE(len);
  return $_mb_210(() => {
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
function $_mb_192(self, hasher) {
  $_mb_232(self.coro_id, hasher);
}
function $_mb_255() {
  const _p$2 = $_mb_163.curr_coro;
  if (_p$2 === undefined) {
    return $panic();
  } else {
    const _p$3 = _p$2;
    return _p$3;
  }
}
function $_mb_256() {
  const _p$2 = $_mb_163.run_later;
  return !(_p$2.len === 0);
}
function $_mb_257() {
  const _p$2 = $_mb_163.run_later;
  const n = _p$2.len;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < n) {
      const _bind$3 = $_mb_237($_mb_163.run_later);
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
          _coro.state = $_mb_24;
          const last_coro = $_mb_163.curr_coro;
          $_mb_163.curr_coro = _coro;
          if (_coro.cancelled && !_coro.shielded) {
            _cont(1);
          } else {
            _cont(0);
          }
          $_mb_163.curr_coro = last_coro;
        }
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function $_mb_194(self, hasher) {
  $_mb_232(self.coro_id, hasher);
}
function $_mb_258(self) {
  if (!self.ready) {
    const _bind$3 = self.state;
    if (_bind$3.$tag === 4) {
      self.ready = true;
      $_mb_236($_mb_163.run_later, self);
      return;
    } else {
      return;
    }
  } else {
    return;
  }
}
function $_mb_259(self) {
  self.cancelled = true;
  if (!self.shielded) {
    $_mb_258(self);
    return;
  } else {
    return;
  }
}
function $_mb_260(_cont) {
  const _bind$3 = $_mb_163.curr_coro;
  if (_bind$3 === undefined) {
    return $panic();
  } else {
    const _Some = _bind$3;
    const _coro = _Some;
    if (_coro.cancelled && !_coro.shielded) {
      return $_mb_164;
    }
    const _bind$4 = _coro.state;
    if (_bind$4.$tag === 3) {
      _coro.state = new $_mb_25(_cont);
    } else {
      $panic();
    }
    return undefined;
  }
}
function $_mb_261(_state) {
  const _State_0 = _state;
  const _cont_param = _State_0._0;
  if (_cont_param === 0) {
    return new $_mb_27(undefined);
  } else {
    return new $_mb_26($_mb_29);
  }
}
function $_mb_262(_cont, _err_cont) {
  const _bind$3 = $_mb_260((_cont_param) => {
    let _err;
    _L: {
      const _bind$4 = $_mb_261(new $_mb_32(_cont_param));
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
    return new $_mb_27(-1);
  } else {
    const _Some = _bind$3;
    const _payload = _Some;
    return $_mb_261(new $_mb_32(_payload));
  }
}
function $_mb_263(_state) {
  let _tmp$2 = _state;
  _L: while (true) {
    const _state$2 = _tmp$2;
    switch (_state$2.$tag) {
      case 0: {
        const _State_0 = _state$2;
        const coro = _State_0._1;
        const _it = $_mb_254(coro.downstream);
        while (true) {
          const _bind$3 = $_mb_208(_it);
          if (_bind$3 === undefined) {
            break;
          } else {
            const _Some = _bind$3;
            const _coro = _Some;
            $_mb_258(_coro);
            continue;
          }
        }
        return $_mb_253($_mb_163.all_coros, coro);
      }
      case 1: {
        const _$42$try$47$98 = _state$2;
        const coro$2 = _$42$try$47$98._1;
        const _try_err = _$42$try$47$98._0;
        coro$2.state = new $_mb_20(_try_err);
        _tmp$2 = new $_mb_33(undefined, coro$2);
        continue _L;
      }
      case 2: {
        const _State_2 = _state$2;
        const coro$3 = _State_2._1;
        const _bind$3 = coro$3.state;
        if (_bind$3.$tag === 3) {
          coro$3.state = $_mb_19;
          _tmp$2 = new $_mb_33(undefined, coro$3);
          continue _L;
        } else {
          _tmp$2 = new $_mb_33(undefined, coro$3);
          continue _L;
        }
      }
      default: {
        const _$42$cancellation_handler$47$101 = _state$2;
        const coro$4 = _$42$cancellation_handler$47$101._1;
        const _err = _$42$cancellation_handler$47$101._0;
        if (_err.$tag === 2) {
          coro$4.state = $_mb_22;
          _tmp$2 = new $_mb_35(undefined, coro$4);
          continue _L;
        } else {
          _tmp$2 = new $_mb_34(_err, coro$4);
          continue _L;
        }
      }
    }
  }
}
function $_mb_264(f, loc) {
  $_mb_163.coro_id = $_mb_163.coro_id + 1 | 0;
  const _bind$3 = $_mb_24;
  const _bind$4 = [];
  const _bind$5 = $_mb_250(new $_mb_3(_bind$4, 0, 0), undefined);
  const _bind$6 = $_mb_163.coro_id;
  const coro = new $_mb_37(_bind$6, _bind$3, false, false, true, _bind$5, loc);
  const run = (_discard_) => {
    let _err;
    _L: {
      _L$2: {
        const _bind$7 = f((_cont_param) => {
          const _bind$8 = $_mb_263(new $_mb_35(_cont_param, coro));
          if (_bind$8 === -1) {
            return;
          } else {
            return;
          }
        }, (_cont_param) => {
          const _bind$8 = $_mb_263(new $_mb_36(_cont_param, coro));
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
          $_mb_263(new $_mb_35(_payload, coro));
        }
        break _L;
      }
      $_mb_263(new $_mb_36(_err, coro));
    }
  };
  coro.state = new $_mb_25(run);
  $_mb_236($_mb_163.run_later, coro);
  $_mb_249($_mb_163.all_coros, coro);
  return coro;
}
function $_mb_265(_state) {
  let _tmp$2 = _state;
  _L: while (true) {
    const _state$2 = _tmp$2;
    switch (_state$2.$tag) {
      case 0: {
        const _$42$cancellation_handler$47$167 = _state$2;
        const _err = _$42$cancellation_handler$47$167._0;
        if (_err.$tag === 2) {
          return new $_mb_39($panic());
        } else {
          return new $_mb_38(_err);
        }
      }
      case 1: {
        const _$42$defer_try$47$162 = _state$2;
        const _defer = _$42$defer_try$47$162._1;
        const _err$2 = _$42$defer_try$47$162._0;
        _defer();
        _tmp$2 = new $_mb_40(_err$2);
        continue _L;
      }
      default: {
        const _State_2 = _state$2;
        const _defer$2 = _State_2._1;
        const _cont_param = _State_2._0;
        _defer$2();
        return new $_mb_39(_cont_param);
      }
    }
  }
}
function $_mb_266(f, _cont, _err_cont) {
  const _bind$3 = $_mb_163.curr_coro;
  if (_bind$3 === undefined) {
    return new $_mb_39($panic());
  } else {
    const _Some = _bind$3;
    const _coro = _Some;
    if (_coro.shielded) {
      let _err;
      _L: {
        const _bind$4 = f(_cont, (_cont_param) => {
          let _err$2;
          _L$2: {
            const _bind$5 = $_mb_265(new $_mb_40(_cont_param));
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
          return new $_mb_39(-1);
        } else {
          const _Some$2 = _bind$5;
          const _payload = _Some$2;
          return new $_mb_39(_payload);
        }
      }
      return $_mb_265(new $_mb_40(_err));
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
            const _bind$5 = $_mb_265(new $_mb_42(_cont_param, _defer));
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
            const _bind$5 = $_mb_265(new $_mb_41(_cont_param, _defer));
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
          return new $_mb_39(-1);
        } else {
          const _Some$2 = _bind$5;
          const _payload = _Some$2;
          return $_mb_265(new $_mb_42(_payload, _defer));
        }
      }
      return $_mb_265(new $_mb_41(_err, _defer));
    }
  }
}
function $_mb_267(_state) {
  if (_state.$tag === 0) {
    const _$42$cancellation_handler$47$176 = _state;
    const _err = _$42$cancellation_handler$47$176._0;
    if (_err.$tag === 2) {
      return new $_mb_44($_mb_46);
    } else {
      return new $_mb_43(_err);
    }
  } else {
    const _State_1 = _state;
    const _cont_param = _State_1._0;
    return new $_mb_44(new $_mb_47(_cont_param));
  }
}
function $_mb_268(f, _cont, _err_cont) {
  let _err;
  _L: {
    const _bind$3 = f((_cont_param) => {
      let _err$2;
      _L$2: {
        const _bind$4 = $_mb_267(new $_mb_49(_cont_param));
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
        const _bind$4 = $_mb_267(new $_mb_48(_cont_param));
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
      return $_mb_267(new $_mb_49(_payload));
    } else {
      return new $_mb_44(undefined);
    }
  }
  return $_mb_267(new $_mb_48(_err));
}
function $_mb_269() {
  const _p$2 = $_mb_163.all_coros;
  if (!(_p$2.size === 0)) {
    $_mb_257();
    if ($_mb_256()) {
      $_mb_50(0, $_mb_269);
      return;
    } else {
      return;
    }
  } else {
    return;
  }
}
function $_mb_270(_state) {
  let _tmp$2 = _state;
  _L: while (true) {
    const _state$2 = _tmp$2;
    switch (_state$2.$tag) {
      case 0: {
        const _$42$defer_try$47$94 = _state$2;
        const _defer = _$42$defer_try$47$94._1;
        const _err = _$42$defer_try$47$94._0;
        _defer();
        return new $_mb_53(_err);
      }
      case 1: {
        const _State_1 = _state$2;
        const _defer$2 = _State_1._2;
        const waiter = _State_1._1;
        const _bind$3 = waiter.err;
        let _defer_result;
        if (_bind$3 === undefined) {
          _defer_result = $_mb_230(waiter.ret);
        } else {
          const _Some = _bind$3;
          const _err$2 = _Some;
          _tmp$2 = new $_mb_55(_err$2, _defer$2);
          continue _L;
        }
        _defer$2();
        return new $_mb_54(new $_mb_47(_defer_result));
      }
      default: {
        const _$42$defer_try$47$95 = _state$2;
        const _defer$3 = _$42$defer_try$47$95._2;
        const controller = _$42$defer_try$47$95._1;
        const _err$2 = _$42$defer_try$47$95._0;
        $_mb_51(controller);
        _tmp$2 = new $_mb_55(_err$2, _defer$3);
        continue _L;
      }
    }
  }
}
function $_mb_271(promise, abort_controller, _cont, _err_cont) {
  const waiter = new $_mb_58($_mb_255(), $_mb_46, undefined);
  const resolve = (value) => {
    waiter.ret = new $_mb_47(value);
    const _bind$3 = waiter.coro;
    if (_bind$3 === undefined) {
      return;
    } else {
      const _Some = _bind$3;
      const _coro = _Some;
      $_mb_258(_coro);
      $_mb_269();
      return;
    }
  };
  const reject = (err) => {
    waiter.err = new $_mb_31(err);
    const _bind$3 = waiter.coro;
    if (_bind$3 === undefined) {
      return;
    } else {
      const _Some = _bind$3;
      const _coro = _Some;
      $_mb_258(_coro);
      $_mb_269();
      return;
    }
  };
  $_mb_52(promise, resolve, reject);
  const _defer = () => {
    waiter.coro = undefined;
  };
  if (abort_controller.$tag === 1) {
    const _Some = abort_controller;
    const _controller = _Some._0;
    let _err;
    _L: {
      const _bind$3 = $_mb_262((_cont_param) => {
        let _err$2;
        _L$2: {
          const _bind$4 = $_mb_270(new $_mb_56(_cont_param, waiter, _defer));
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
          const _bind$4 = $_mb_270(new $_mb_57(_cont_param, _controller, _defer));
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
        return new $_mb_54($_mb_46);
      } else {
        const _Some$2 = _bind$4;
        const _payload = _Some$2;
        return $_mb_270(new $_mb_56(_payload, waiter, _defer));
      }
    }
    return $_mb_270(new $_mb_57(_err, _controller, _defer));
  } else {
    let _err;
    _L: {
      const _bind$3 = $_mb_266((_cont$2, _err_cont$2) => $_mb_262(_cont$2, _err_cont$2), (_cont_param) => {
        let _err$2;
        _L$2: {
          const _bind$4 = $_mb_270(new $_mb_56(_cont_param, waiter, _defer));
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
          const _bind$4 = $_mb_270(new $_mb_55(_cont_param, _defer));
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
        return new $_mb_54($_mb_46);
      } else {
        const _Some = _bind$4;
        const _payload = _Some;
        return $_mb_270(new $_mb_56(_payload, waiter, _defer));
      }
    }
    return $_mb_270(new $_mb_55(_err, _defer));
  }
}
function $_mb_272(_state) {
  let _tmp$2 = _state;
  _L: while (true) {
    const _state$2 = _tmp$2;
    switch (_state$2.$tag) {
      case 0: {
        const _$42$defer_try$47$148 = _state$2;
        const _defer = _$42$defer_try$47$148._1;
        const _err = _$42$defer_try$47$148._0;
        _defer();
        return new $_mb_38(_err);
      }
      case 1: {
        const _State_1 = _state$2;
        const _defer$2 = _State_1._1;
        const _cont_param = _State_1._0;
        _defer$2();
        return new $_mb_39(_cont_param);
      }
      case 2: {
        const _$42$try$47$153 = _state$2;
        const _defer$3 = _$42$try$47$153._2;
        const reject = _$42$try$47$153._1;
        const _try_err = _$42$try$47$153._0;
        if (_try_err.$tag === 2) {
          _tmp$2 = new $_mb_64(_try_err, _defer$3);
          continue _L;
        } else {
          _tmp$2 = new $_mb_65(reject($_mb_123(_try_err)), _defer$3);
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
          _tmp$2 = new $_mb_65(reject$2($_mb_62()), _defer$4);
          continue _L;
        } else {
          const _Some = _cont_param$2;
          const _ret = _Some._0;
          _tmp$2 = new $_mb_65(resolve(_ret), _defer$4);
          continue _L;
        }
      }
    }
  }
}
function $_mb_273(f, abort_signal) {
  const promise = $_mb_63((resolve, reject) => {
    $_mb_264((_cont, _err_cont) => {
      const coro = $_mb_255();
      const abort_handler = () => {
        $_mb_259(coro);
      };
      if (abort_signal.$tag === 1) {
        const _Some = abort_signal;
        const _signal = _Some._0;
        $_mb_60(_signal, abort_handler);
      }
      const _defer = () => {
        if (abort_signal.$tag === 1) {
          const _Some = abort_signal;
          const _signal = _Some._0;
          $_mb_61(_signal, abort_handler);
          return;
        } else {
          return;
        }
      };
      if (abort_signal.$tag === 1) {
        const _Some = abort_signal;
        const _signal = _Some._0;
        if ($_mb_59(_signal)) {
          $_mb_259(coro);
        }
      }
      let _err;
      _L: {
        const _bind$3 = $_mb_268(f, (_cont_param) => {
          let _err$2;
          _L$2: {
            const _bind$4 = $_mb_272(new $_mb_67(_cont_param, resolve, reject, _defer));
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
            const _bind$4 = $_mb_272(new $_mb_66(_cont_param, reject, _defer));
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
          return new $_mb_39(-1);
        } else {
          const _Some = _bind$4;
          const _payload = _Some;
          return $_mb_272(new $_mb_67(_payload, resolve, reject, _defer));
        }
      }
      return $_mb_272(new $_mb_66(_err, reject, _defer));
    }, "src/js_async/js_async.mbt:215:13-239:7@moonbitlang/async");
  });
  $_mb_269();
  return promise;
}
function $_mb_204(self, logger) {
  const _JsError = self;
  const _value = _JsError._0;
  logger.method_table.method_4(logger.self, { self: $_mb_68(_value), method_table: $_mb_111 });
}
function $_mb_274(self) {
  return self;
}
function $_mb_207(self, logger) {
  logger.method_table.method_0(logger.self, $_mb_69(self));
}
function $_mb_275(self, key) {
  return $_mb_71(self, key);
}
function $_mb_276(self, key) {
  return $_mb_71(self, key);
}
function $_mb_277(self, index) {
  return $_mb_71(self, index);
}
function $_mb_278(self, index) {
  return $_mb_71(self, index);
}
function $_mb_279(self, key, value) {
  $_mb_72(self, key, value);
}
function $_mb_280(self, args) {
  return $_mb_73(self, args);
}
function $_mb_281(self, args) {
  return $_mb_73(self, args);
}
function $_mb_282(self, args) {
  return $_mb_73(self, args);
}
function $_mb_283(self, args) {
  return $_mb_73(self, args);
}
function $_mb_284(self, args) {
  return $_mb_73(self, args);
}
function $_mb_285(self, key, args) {
  return $_mb_74(self, key, args);
}
function $_mb_286(self, key, args) {
  return $_mb_74(self, key, args);
}
function $_mb_287(self, args) {
  return $_mb_75(self, args);
}
function $_mb_288(op, map_ok) {
  const res = new $_mb_80(new $_mb_82($_mb_79()));
  $_mb_78(op, (v) => {
    res.val = new $_mb_82(v);
  }, (e) => {
    res.val = new $_mb_81(new $_mb_30(e));
  });
  const _bind$3 = res.val;
  if (_bind$3.$tag === 1) {
    const _Ok = _bind$3;
    const _v = _Ok._0;
    return new $_mb_84(map_ok(_v));
  } else {
    const _Err = _bind$3;
    const _e = _Err._0;
    return new $_mb_83(_e);
  }
}
function $_mb_289(op, map_ok$46$opt) {
  let map_ok;
  if (map_ok$46$opt === undefined) {
    map_ok = $_mb_274;
  } else {
    const _Some = map_ok$46$opt;
    map_ok = _Some;
  }
  return $_mb_288(op, map_ok);
}
function $_mb_290(self, key, value) {
  $_mb_72(self, key, value);
}
function $_mb_171() {
  return $_mb_77();
}
function $_mb_291(self) {
  const _Error_ = self;
  const _inner = _Error_._0;
  const cause = $_mb_89(_inner);
  return !$_mb_86(cause) ? new $_mb_47(cause) : $_mb_46;
}
function $_mb_205(self, logger) {
  logger.method_table.method_0(logger.self, "@js.Error: ");
  const _Error_ = self;
  const _inner = _Error_._0;
  $_mb_206(logger, _inner);
  const _bind$3 = $_mb_291(self);
  if (_bind$3.$tag === 1) {
    const _Some = _bind$3;
    const _cause_inner = _Some._0;
    logger.method_table.method_0(logger.self, "\n  caused by:\n");
    $_mb_206(logger, _cause_inner);
    return;
  } else {
    return;
  }
}
function $_mb_141(target, key) {
  return $_mb_276(target, key);
}
function $_mb_292(v) {
  return !$_mb_85(v) && !$_mb_86(v);
}
function $_mb_154(target, name, args) {
  return $_mb_285(target, name, args);
}
function $_mb_155(name) {
  return $_mb_141($_mb_135, name);
}
function $_mb_293(op) {
  return $_mb_289(op, undefined);
}
function $_mb_294(op, _cont, _err_cont) {
  const _tmp$2 = $_mb_155("Promise");
  const _bind$3 = $_mb_293(op);
  let _tmp$3;
  if (_bind$3.$tag === 1) {
    const _ok = _bind$3;
    _tmp$3 = _ok._0;
  } else {
    return _bind$3;
  }
  const pending = $_mb_154(_tmp$2, "resolve", [_tmp$3]);
  return $_mb_271(pending, $_mb_91, _cont, _err_cont);
}
function $_mb_295() {
  return $_mb_155("undefined");
}
function $_mb_145(target, key) {
  return $_mb_292(target) ? $_mb_141(target, key) : $_mb_295();
}
function $_mb_296(work) {
  return $_mb_273(work, $_mb_94);
}
function $_mb_156(name, args) {
  return $_mb_287($_mb_155(name), args);
}
function $_mb_147(item) {
  return item;
}
function $_mb_297(item) {
  return item;
}
function $_mb_298(item) {
  return item;
}
function $_mb_299(item) {
  return item;
}
function $_mb_300(item) {
  return item;
}
function $_mb_301(fields) {
  const result = $_mb_76();
  const _bind$3 = fields.len;
  const _bind$4 = fields.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const _foreach_element = _bind$4[_];
      const _key = _foreach_element._0;
      const _value = _foreach_element._1;
      $_mb_290(result, _key, _value);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return result;
}
function $_mb_302(item) {
  return $_mb_284($_mb_155("Boolean"), [item]);
}
function $_mb_303(item) {
  return $_mb_281($_mb_155("String"), [item]);
}
function $_mb_304(item) {
  return $_mb_286($_mb_155("Array"), "isArray", [item]);
}
function $_mb_305(item, limit) {
  if (!$_mb_304(item)) {
    return new $_mb_12([], 0);
  }
  const n = $_mb_275(item, "length");
  const _p$2 = n < limit ? n : limit;
  if (_p$2 <= 0) {
    return new $_mb_12([], 0);
  } else {
    const _p$3 = $_mb_229(_p$2);
    let _tmp$2 = 0;
    while (true) {
      const _p$4 = _tmp$2;
      if (_p$4 < _p$2) {
        const _p$5 = $_mb_278(item, _p$4);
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
function $_mb_306(item) {
  return $_mb_283($_mb_155("Number"), [item]);
}
function $_mb_307(left, right) {
  if ($_mb_87(left) && $_mb_87(right)) {
    return $_mb_306(left) === $_mb_306(right);
  }
  return $_mb_286($_mb_155("Object"), "is", [left, right]);
}
function $_mb_308(left, right) {
  return $_mb_88(left) || $_mb_88(right) ? $_mb_147(`${$_mb_303(left)}${$_mb_303(right)}`) : $_mb_299($_mb_306(left) + $_mb_306(right));
}
function $_mb_309(value) {
  return $_mb_305($_mb_154($_mb_155("Array"), "from", [value]), 2147483647);
}
function $_mb_310(items) {
  return $_mb_147(items);
}
function $_mb_311(items) {
  return $_mb_154($_mb_310(items), "flat", []);
}
function $_mb_312(source, key) {
  return $_mb_292(source) ? $_mb_276(source, $_mb_303(key)) : $_mb_295();
}
function $_mb_313(target, key, value) {
  $_mb_279(target, key, value);
  return value;
}
function $_mb_314(item, other) {
  return $_mb_302(item) ? item : other();
}
function $_mb_315(item, next) {
  return $_mb_302(item) ? next() : item;
}
function $_mb_144(callable, args) {
  return $_mb_280(callable, args);
}
function $_mb_316(target, key, args) {
  return $_mb_292($_mb_145(target, key)) ? $_mb_154(target, key, args) : $_mb_295();
}
function $_mb_317(_tmp$2) {
  return dirname$1901(_tmp$2);
}
function $_mb_318(_tmp$2) {
  return createRequire$1903(_tmp$2);
}
function $_mb_319(item, path) {
  let node = item;
  const _it = $_mb_228(path, $_mb_137);
  while (true) {
    const _bind$3 = $_mb_208(_it);
    if (_bind$3 === undefined) {
      break;
    } else {
      const _Some = _bind$3;
      const _key = _Some;
      node = $_mb_141(node, $_mb_211(_key));
      continue;
    }
  }
  return node;
}
function $_mb_142(path) {
  const load = $_mb_318($_mb_277($_mb_319($_mb_155("process"), "argv"), 1));
  return $_mb_282(load, [path]);
}
function $_mb_320(item) {
  return item;
}
function $_mb_321(entries) {
  const result = $_mb_76();
  const _bind$3 = entries.len;
  const _bind$4 = entries.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const _foreach_element = _bind$4[_];
      const _key = _foreach_element._0;
      const _value = _foreach_element._1;
      $_mb_290(result, _key, _value);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return result;
}
function $_mb_139() {
  const path = $_mb_277($_mb_319($_mb_155("process"), "argv"), 1);
  const url = $_mb_154($_mb_142("node:url"), "pathToFileURL", [$_mb_320(path)]);
  return $_mb_321(new $_mb_96([{ _0: "url", _1: $_mb_319(url, "href") }, { _0: "dirname", _1: $_mb_320($_mb_317(path)) }], 2));
}
function $_mb_322(promise, _cont, _err_cont) {
  return $_mb_294(() => promise, _cont, _err_cont);
}
function $_mb_323(_cont, _state) {
  let _tmp$2 = _state;
  _L: while (true) {
    const _state$2 = _tmp$2;
    switch (_state$2.$tag) {
      case 0: {
        return new $_mb_54(new $_mb_47($_mb_295()));
      }
      case 1: {
        const _$42$for_1 = _state$2;
        const _err_cont = _$42$for_1._5;
        const _bind$3 = _$42$for_1._4;
        const _bind$4 = _$42$for_1._3;
        const origin = _$42$for_1._2;
        const source = _$42$for_1._1;
        const _ = _$42$for_1._0;
        if (_ < _bind$4) {
          const element_1002 = _bind$3[_];
          const base = $_mb_145(element_1002, "0");
          const cache = $_mb_145(element_1002, "1");
          const location = $_mb_301(new $_mb_96([{ _0: "origin", _1: origin }, { _0: "href", _1: $_mb_147(`${$_mb_303(origin)}/docs/?page=ai-start&view=lecture`) }], 2));
          const requests = new $_mb_97($_mb_298(0));
          const context = $_mb_154($_mb_176, "createContext", [$_mb_301(new $_mb_96([{ _0: "URL", _1: $_mb_155("URL") }, { _0: "location", _1: location }, { _0: "document", _1: $_mb_301(new $_mb_96([{ _0: "currentScript", _1: $_mb_301(new $_mb_96([{ _0: "src", _1: $_mb_145($_mb_156("URL", [$_mb_147(`${$_mb_303(base)}lecture.js`), $_mb_145(location, "href")]), "href") }], 1)) }, { _0: "addEventListener", _1: $_mb_147(() => $_mb_295()) }], 2)) }, { _0: "window", _1: $_mb_301(new $_mb_96([{ _0: "addEventListener", _1: $_mb_147(() => $_mb_295()) }], 1)) }, { _0: "fetch", _1: $_mb_147((url, options) => $_mb_297($_mb_296((_cont$2, _err_cont$2) => {
            $_mb_154($_mb_151, "equal", [url, $_mb_147(`${$_mb_303(base)}ai-lecture.json`)]);
            $_mb_154($_mb_151, "equal", [$_mb_145(options, "cache"), cache]);
            requests.val = $_mb_308(requests.val, $_mb_298(1));
            requests.val;
            if ($_mb_302($_mb_300($_mb_307(requests.val, $_mb_298(1))))) {
              return new $_mb_54(new $_mb_47($_mb_301(new $_mb_96([{ _0: "ok", _1: $_mb_300(false) }], 1))));
            }
            if ($_mb_302($_mb_300($_mb_307(requests.val, $_mb_298(2))))) {
              return new $_mb_54(new $_mb_47($_mb_301(new $_mb_96([{ _0: "ok", _1: $_mb_300(true) }, { _0: "json", _1: $_mb_147(() => $_mb_297($_mb_296((_cont$3, _err_cont$3) => new $_mb_54(new $_mb_47($_mb_301(new $_mb_96([{ _0: "contract_version", _1: $_mb_145($_mb_153, "contract_version") }, { _0: "lessons", _1: $_mb_310([]) }], 2))))))) }], 2))));
            }
            $_mb_313(location, "href", $_mb_147(`${$_mb_303(origin)}/docs/?page=client-api`));
            return new $_mb_54(new $_mb_47($_mb_301(new $_mb_96([{ _0: "ok", _1: $_mb_300(true) }, { _0: "json", _1: $_mb_147(() => $_mb_297($_mb_296((_cont$3, _err_cont$3) => new $_mb_54(new $_mb_47($_mb_153))))) }], 2))));
          }))) }], 5))]);
          $_mb_154($_mb_176, "runInContext", [source, context]);
          const controller = $_mb_154($_mb_145($_mb_145(context, "window"), "LunaLecture"), "createController", [$_mb_301(new $_mb_96([], 0))]);
          const _bind$5 = $_mb_322($_mb_154($_mb_151, "rejects", [$_mb_154(controller, "open", [$_mb_147("ai-start")]), $_mb_156("RegExp", [$_mb_147("Unable to load class"), $_mb_147("")])]), (_cont_param) => {
            let _err;
            _L$2: {
              const _bind$6 = $_mb_323(_cont, new $_mb_102(_cont_param, source, origin, requests, controller, _, _bind$4, _bind$3, _cont, _err_cont));
              let _tmp$3;
              if (_bind$6.$tag === 1) {
                const _ok = _bind$6;
                _tmp$3 = _ok._0;
              } else {
                const _err$2 = _bind$6;
                _err = _err$2._0;
                break _L$2;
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
          if (_bind$5.$tag === 1) {
            const _ok = _bind$5;
            _tmp$3 = _ok._0;
          } else {
            return _bind$5;
          }
          const _tmp$4 = _tmp$3;
          if (_tmp$4.$tag === 1) {
            const _Some = _tmp$4;
            const _payload = _Some._0;
            _tmp$2 = new $_mb_102(_payload, source, origin, requests, controller, _, _bind$4, _bind$3, _cont, _err_cont);
            continue _L;
          } else {
            return new $_mb_54($_mb_46);
          }
        } else {
          _tmp$2 = new $_mb_98(undefined);
          continue _L;
        }
      }
      case 2: {
        const _State_2 = _state$2;
        const _err_cont$2 = _State_2._8;
        const _bind$5 = _State_2._7;
        const _bind$6 = _State_2._6;
        const _$2 = _State_2._5;
        const controller = _State_2._4;
        const requests = _State_2._3;
        const origin$2 = _State_2._2;
        const source$2 = _State_2._1;
        $_mb_154($_mb_151, "equal", [$_mb_145(controller, "active"), $_mb_300(false)]);
        $_mb_154($_mb_151, "equal", [requests.val, $_mb_298(3)]);
        _tmp$2 = new $_mb_99(_$2 + 1 | 0, source$2, origin$2, _bind$6, _bind$5, _err_cont$2);
        continue _L;
      }
      case 3: {
        const _State_3 = _state$2;
        const _err_cont$3 = _State_3._9;
        const _cont$2 = _State_3._8;
        const _bind$7 = _State_3._7;
        const _bind$8 = _State_3._6;
        const _$3 = _State_3._5;
        const controller$2 = _State_3._4;
        const requests$2 = _State_3._3;
        const origin$3 = _State_3._2;
        const source$3 = _State_3._1;
        const _bind$9 = $_mb_322($_mb_154(controller$2, "open", [$_mb_147("ai-start")]), (_cont_param) => {
          let _err;
          _L$2: {
            const _bind$10 = $_mb_323(_cont, new $_mb_100(_cont_param, source$3, origin$3, requests$2, controller$2, _$3, _bind$8, _bind$7, _err_cont$3));
            let _tmp$3;
            if (_bind$10.$tag === 1) {
              const _ok = _bind$10;
              _tmp$3 = _ok._0;
            } else {
              const _err$2 = _bind$10;
              _err = _err$2._0;
              break _L$2;
            }
            const _tmp$4 = _tmp$3;
            if (_tmp$4.$tag === 1) {
              const _Some = _tmp$4;
              const _payload = _Some._0;
              _cont$2(_payload);
              return;
            } else {
              return;
            }
          }
          _err_cont$3(_err);
        }, _err_cont$3);
        let _tmp$3;
        if (_bind$9.$tag === 1) {
          const _ok = _bind$9;
          _tmp$3 = _ok._0;
        } else {
          return _bind$9;
        }
        const _tmp$4 = _tmp$3;
        if (_tmp$4.$tag === 1) {
          const _Some = _tmp$4;
          const _payload = _Some._0;
          _tmp$2 = new $_mb_100(_payload, source$3, origin$3, requests$2, controller$2, _$3, _bind$8, _bind$7, _err_cont$3);
          continue _L;
        } else {
          return new $_mb_54($_mb_46);
        }
      }
      case 4: {
        const _State_4 = _state$2;
        const _err_cont$4 = _State_4._9;
        const _cont$3 = _State_4._8;
        const _bind$10 = _State_4._7;
        const _bind$11 = _State_4._6;
        const _$4 = _State_4._5;
        const controller$3 = _State_4._4;
        const requests$3 = _State_4._3;
        const origin$4 = _State_4._2;
        const source$4 = _State_4._1;
        const _bind$12 = $_mb_322($_mb_154($_mb_151, "rejects", [$_mb_154(controller$3, "open", [$_mb_147("ai-start")])]), (_cont_param) => {
          let _err;
          _L$2: {
            const _bind$13 = $_mb_323(_cont, new $_mb_101(_cont_param, source$4, origin$4, requests$3, controller$3, _$4, _bind$11, _bind$10, _cont$3, _err_cont$4));
            let _tmp$5;
            if (_bind$13.$tag === 1) {
              const _ok = _bind$13;
              _tmp$5 = _ok._0;
            } else {
              const _err$2 = _bind$13;
              _err = _err$2._0;
              break _L$2;
            }
            const _tmp$6 = _tmp$5;
            if (_tmp$6.$tag === 1) {
              const _Some = _tmp$6;
              const _payload = _Some._0;
              _cont$3(_payload);
              return;
            } else {
              return;
            }
          }
          _err_cont$4(_err);
        }, _err_cont$4);
        let _tmp$5;
        if (_bind$12.$tag === 1) {
          const _ok = _bind$12;
          _tmp$5 = _ok._0;
        } else {
          return _bind$12;
        }
        const _tmp$6 = _tmp$5;
        if (_tmp$6.$tag === 1) {
          const _Some = _tmp$6;
          const _payload = _Some._0;
          _tmp$2 = new $_mb_101(_payload, source$4, origin$4, requests$3, controller$3, _$4, _bind$11, _bind$10, _cont$3, _err_cont$4);
          continue _L;
        } else {
          return new $_mb_54($_mb_46);
        }
      }
      default: {
        const _State_5 = _state$2;
        const _err_cont$5 = _State_5._1;
        const _cont_param = _State_5._0;
        const origin$5 = $_mb_147("https://guide.example.test");
        const assets = $_mb_147(`${$_mb_303(origin$5)}/docs/releases/${$_mb_303($_mb_154($_mb_147("a"), "repeat", [$_mb_298(64)]))}/`);
        const _bind$13 = $_mb_309($_mb_310([$_mb_310([$_mb_147("./"), $_mb_147("no-store")]), $_mb_310([assets, $_mb_147("default")])]));
        const _bind$14 = _bind$13.len;
        const _bind$15 = _bind$13.buf;
        _tmp$2 = new $_mb_99(0, _cont_param, origin$5, _bind$14, _bind$15, _err_cont$5);
        continue _L;
      }
    }
  }
}
function $_mb_324() {
  return $_mb_297($_mb_296((_cont, _err_cont) => {
    const _bind$3 = $_mb_322($_mb_144($_mb_165, [$_mb_156("URL", [$_mb_147("./lecture.js"), $_mb_145($_mb_138, "url")]), $_mb_147("utf8")]), (_cont_param) => {
      let _err;
      _L: {
        const _bind$4 = $_mb_323(_cont, new $_mb_103(_cont_param, _err_cont));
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
      return $_mb_323(_cont, new $_mb_103(_payload, _err_cont));
    } else {
      return new $_mb_54($_mb_46);
    }
  }));
}
function $_mb_325() {
  $_mb_154($_mb_151, "deepEqual", [$_mb_154($_mb_175, "neuron", [$_mb_298(2)]), $_mb_301(new $_mb_96([{ _0: "sum", _1: $_mb_299(1.2) }, { _0: "output", _1: $_mb_299(1.2) }], 2))]);
  $_mb_154($_mb_151, "equal", [$_mb_145($_mb_154($_mb_175, "neuron", [$_mb_299(-$_mb_306($_mb_298(2)))]), "output"), $_mb_298(0)]);
  $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_154($_mb_155("Math"), "abs", [$_mb_299($_mb_306($_mb_154($_mb_175, "probabilityLoss", [$_mb_299(0.2)])) - $_mb_306($_mb_299(1.609437912)))])) < $_mb_306($_mb_299(1e-08)))]);
  $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_154($_mb_175, "probabilityLoss", [$_mb_299(0.6)])) < $_mb_306($_mb_154($_mb_175, "probabilityLoss", [$_mb_299(0.2)])))]);
  $_mb_154($_mb_151, "deepEqual", [$_mb_154($_mb_175, "advantages", [$_mb_310([$_mb_298(1), $_mb_298(0)])]), $_mb_301(new $_mb_96([{ _0: "baseline", _1: $_mb_299(0.5) }, { _0: "values", _1: $_mb_310([$_mb_299(0.5), $_mb_299(-$_mb_306($_mb_299(0.5)))]) }], 2))]);
  $_mb_154($_mb_151, "equal", [$_mb_145($_mb_154($_mb_175, "allocation", [$_mb_298(4)]), "loss"), $_mb_298(1)]);
  $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_145($_mb_154($_mb_175, "allocation", [$_mb_298(16)]), "loss")) > $_mb_306($_mb_145($_mb_154($_mb_175, "allocation", [$_mb_298(4)]), "loss")))]);
  $_mb_154($_mb_151, "equal", [$_mb_145($_mb_154($_mb_175, "allocation", [$_mb_298(8)]), "d"), $_mb_298(2)]);
  const a = $_mb_154($_mb_175, "route", [$_mb_310([$_mb_299(0.5), $_mb_299(0.2), $_mb_299(0.25), $_mb_299(0.05)])]);
  const b = $_mb_154($_mb_175, "route", [$_mb_310([$_mb_299(0.05), $_mb_299(0.45), $_mb_299(0.1), $_mb_299(0.4)])]);
  $_mb_154($_mb_151, "deepEqual", [$_mb_145(a, "selected"), $_mb_310([$_mb_298(0), $_mb_298(2)])]);
  $_mb_154($_mb_151, "deepEqual", [$_mb_145(b, "selected"), $_mb_310([$_mb_298(1), $_mb_298(3)])]);
  $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_154($_mb_155("Math"), "abs", [$_mb_299($_mb_306($_mb_145(a, "output")) - $_mb_306($_mb_299($_mb_306($_mb_298(8)) / $_mb_306($_mb_298(3)))))])) < $_mb_306($_mb_299(1e-09)))]);
  $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_154($_mb_155("Math"), "abs", [$_mb_299($_mb_306($_mb_154($_mb_145(a, "weights"), "reduce", [$_mb_147((x, y) => $_mb_308(x, y))])) - $_mb_306($_mb_298(1)))])) < $_mb_306($_mb_299(1e-09)))]);
  $_mb_154($_mb_151, "deepEqual", [$_mb_154($_mb_154($_mb_175, "quantize", [$_mb_310([$_mb_299(1.23), $_mb_299(-$_mb_306($_mb_299(0.78))), $_mb_299(0.41)]), $_mb_299(0.25)]), "map", [$_mb_147((v_value) => $_mb_145(v_value, "code"))]), $_mb_310([$_mb_298(5), $_mb_299(-$_mb_306($_mb_298(3))), $_mb_298(2)])]);
  const clipped = $_mb_312($_mb_154($_mb_175, "quantize", [$_mb_310([$_mb_299(1.23)]), $_mb_299(0.125)]), $_mb_298(0));
  $_mb_154($_mb_151, "equal", [$_mb_145(clipped, "code"), $_mb_298(7)]);
  $_mb_154($_mb_151, "equal", [$_mb_145(clipped, "clipped"), $_mb_300(true)]);
  $_mb_154($_mb_151, "equal", [$_mb_145(clipped, "restored"), $_mb_299(0.875)]);
  return $_mb_295();
}
function $_mb_326(_state) {
  let _tmp$2 = _state;
  while (true) {
    const _state$2 = _tmp$2;
    if (_state$2.$tag === 0) {
      const _State_0 = _state$2;
      const _arg = _State_0._2;
      const coverage = _State_0._1;
      const _cont_param = _State_0._0;
      const zh = $_mb_154(_arg, "parse", [_cont_param]);
      const groups = $_mb_145($_mb_312($_mb_145($_mb_154($_mb_145($_mb_158, "pages"), "find", [$_mb_147((p) => $_mb_300($_mb_307($_mb_145(p, "id"), $_mb_147("ai-course-map"))))]), "blocks"), $_mb_298(0)), "groups");
      const items = $_mb_144($_mb_159, [groups]);
      const frames = $_mb_154($_mb_144($_mb_152, [$_mb_153]), "filter", [$_mb_147((f) => $_mb_145(f, "visual"))]);
      $_mb_154($_mb_151, "equal", [$_mb_145(items, "length"), $_mb_298(60)]);
      $_mb_154($_mb_151, "equal", [$_mb_145(coverage, "mapped_points"), $_mb_298(186)]);
      $_mb_154($_mb_151, "equal", [$_mb_145(coverage, "sections"), $_mb_298(47)]);
      $_mb_154($_mb_151, "equal", [$_mb_145(coverage, "integration"), $_mb_147("primary-curriculum")]);
      $_mb_154($_mb_151, "deepEqual", [$_mb_154($_mb_145(coverage, "images"), "map", [$_mb_147((i) => $_mb_145(i, "download_rank"))]), $_mb_310([$_mb_298(7), $_mb_298(6), $_mb_298(5), $_mb_298(4), $_mb_298(3), $_mb_298(2), $_mb_298(1)])]);
      $_mb_154($_mb_151, "ok", [$_mb_300(!$_mb_302($_mb_154($_mb_145($_mb_158, "pages"), "some", [$_mb_147((page) => $_mb_154($_mb_145(page, "id"), "startsWith", [$_mb_147("ai-board-")]))])))]);
      $_mb_154($_mb_151, "ok", [$_mb_300(!$_mb_302($_mb_154($_mb_145($_mb_158, "navigation"), "some", [$_mb_147((group) => $_mb_300($_mb_307($_mb_145(group, "id"), $_mb_147("ai-board-notes"))))])))]);
      $_mb_154($_mb_151, "equal", [$_mb_145($_mb_145($_mb_153, "curriculum"), "primary_minutes"), $_mb_298(78)]);
      $_mb_154($_mb_151, "equal", [$_mb_145($_mb_145($_mb_153, "curriculum"), "support_minutes"), $_mb_298(27)]);
      const _bind$3 = $_mb_309($_mb_145(coverage, "points"));
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$3 = 0;
      while (true) {
        const _ = _tmp$3;
        if (_ < _bind$4) {
          const point = _bind$5[_];
          const page = $_mb_154($_mb_145($_mb_158, "pages"), "find", [$_mb_147((p) => $_mb_300($_mb_307($_mb_145(p, "id"), $_mb_145(point, "page_id"))))]);
          const localized = $_mb_312($_mb_145(zh, "pages"), $_mb_145(point, "page_id"));
          const _bind$6 = $_mb_309($_mb_310([page, localized]));
          const _bind$7 = _bind$6.len;
          const _bind$8 = _bind$6.buf;
          let _tmp$4 = 0;
          while (true) {
            const _$2 = _tmp$4;
            if (_$2 < _bind$7) {
              const projection = _bind$8[_$2];
              $_mb_154($_mb_151, "ok", [$_mb_154($_mb_145(projection, "blocks"), "some", [$_mb_147((block) => $_mb_315($_mb_300($_mb_307($_mb_145(block, "kind"), $_mb_147("heading"))), () => $_mb_300($_mb_307($_mb_145(block, "id"), $_mb_145(point, "anchor")))))]), $_mb_145(point, "id")]);
              _tmp$4 = _$2 + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          $_mb_154($_mb_151, "ok", [$_mb_154(items, "some", [$_mb_147((item) => $_mb_315($_mb_300($_mb_307($_mb_145(item, "id"), $_mb_145(point, "section_id"))), () => $_mb_300($_mb_307($_mb_145(item, "slide_id"), $_mb_145(point, "slide_id")))))])]);
          const frame = $_mb_154(frames, "find", [$_mb_147((frame$2) => $_mb_300($_mb_307($_mb_145(frame$2, "id"), $_mb_145(point, "slide_id"))))]);
          $_mb_154($_mb_151, "ok", [$_mb_316($_mb_145(frame, "source_sections"), "includes", [$_mb_145(point, "section_id")]), $_mb_145(point, "id")]);
          $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_145($_mb_145($_mb_145(frame, "primary_notes"), "zh"), "length")) > $_mb_306($_mb_298(0)))]);
          _tmp$3 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _bind$6 = $_mb_309($_mb_145($_mb_153, "lessons"));
      const _bind$7 = _bind$6.len;
      const _bind$8 = _bind$6.buf;
      let _tmp$4 = 0;
      while (true) {
        const _ = _tmp$4;
        if (_ < _bind$7) {
          const lesson = _bind$8[_];
          const _bind$9 = $_mb_309($_mb_154($_mb_145(lesson, "sections"), "filter", [$_mb_147((s) => $_mb_145(s, "primary"))]));
          const _bind$10 = _bind$9.len;
          const _bind$11 = _bind$9.buf;
          let _tmp$5 = 0;
          while (true) {
            const _$2 = _tmp$5;
            if (_$2 < _bind$10) {
              const section = _bind$11[_$2];
              const frame = $_mb_154($_mb_145(lesson, "slides"), "find", [$_mb_147((f) => $_mb_300($_mb_307($_mb_145(f, "id"), $_mb_145(section, "slide_id"))))]);
              const _bind$12 = $_mb_309($_mb_145(section, "paragraphs"));
              const _bind$13 = _bind$12.len;
              const _bind$14 = _bind$12.buf;
              let _tmp$6 = 0;
              while (true) {
                const _$3 = _tmp$6;
                if (_$3 < _bind$13) {
                  const paragraph = _bind$14[_$3];
                  $_mb_154($_mb_151, "ok", [$_mb_154($_mb_145($_mb_145(frame, "primary_notes"), "zh"), "includes", [$_mb_312(paragraph, $_mb_298(0))]), $_mb_145(section, "id")]);
                  $_mb_154($_mb_151, "ok", [$_mb_154($_mb_145($_mb_145(frame, "primary_notes"), "en"), "includes", [$_mb_312(paragraph, $_mb_298(1))]), $_mb_145(section, "id")]);
                  _tmp$6 = _$3 + 1 | 0;
                  continue;
                } else {
                  break;
                }
              }
              _tmp$5 = _$2 + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          _tmp$4 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _bind$9 = $_mb_309($_mb_310([$_mb_147("MoE"), $_mb_147("量化"), $_mb_147("Advantage"), $_mb_147("FP16"), $_mb_147("NPC"), $_mb_147("Mid-training"), $_mb_147("NVLink")]));
      const _bind$10 = _bind$9.len;
      const _bind$11 = _bind$9.buf;
      let _tmp$5 = 0;
      while (true) {
        const _ = _tmp$5;
        if (_ < _bind$10) {
          const term = _bind$11[_];
          $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_145($_mb_144($_mb_159, [groups, term]), "length")) > $_mb_306($_mb_298(0))), term]);
          _tmp$5 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _bind$12 = $_mb_309($_mb_145(coverage, "uncertain_readings"));
      const _bind$13 = _bind$12.len;
      const _bind$14 = _bind$12.buf;
      let _tmp$6 = 0;
      while (true) {
        const _ = _tmp$6;
        if (_ < _bind$13) {
          const reading = _bind$14[_];
          $_mb_154($_mb_151, "ok", [$_mb_154(items, "some", [$_mb_147((item) => $_mb_300($_mb_307($_mb_145(item, "id"), $_mb_145(reading, "concept_id"))))]), $_mb_145(reading, "id")]);
          _tmp$6 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      $_mb_154($_mb_151, "equal", [$_mb_145($_mb_156("Set", [$_mb_154(items, "map", [$_mb_147((i) => $_mb_145(i, "id"))])]), "size"), $_mb_145(items, "length")]);
      return new $_mb_54(new $_mb_47($_mb_295()));
    } else {
      const _State_1 = _state$2;
      const _arg = _State_1._3;
      const _err_cont = _State_1._2;
      const _cont = _State_1._1;
      const _cont_param = _State_1._0;
      const coverage = $_mb_154(_arg, "parse", [_cont_param]);
      const _arg$2 = $_mb_155("JSON");
      const _bind$3 = $_mb_322($_mb_144($_mb_165, [$_mb_156("URL", [$_mb_147("./coursebook.zh-CN.json"), $_mb_145($_mb_138, "url")]), $_mb_147("utf8")]), (_cont_param$2) => {
        let _err;
        _L: {
          const _bind$4 = $_mb_326(new $_mb_104(_cont_param$2, coverage, _arg$2));
          let _tmp$3;
          if (_bind$4.$tag === 1) {
            const _ok = _bind$4;
            _tmp$3 = _ok._0;
          } else {
            const _err$2 = _bind$4;
            _err = _err$2._0;
            break _L;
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
        _tmp$2 = new $_mb_104(_payload, coverage, _arg$2);
        continue;
      } else {
        return new $_mb_54($_mb_46);
      }
    }
  }
}
function $_mb_327() {
  return $_mb_297($_mb_296((_cont, _err_cont) => {
    const _arg = $_mb_155("JSON");
    const _bind$3 = $_mb_322($_mb_144($_mb_165, [$_mb_156("URL", [$_mb_147("../docs/ai-whiteboard-coverage.json"), $_mb_145($_mb_138, "url")]), $_mb_147("utf8")]), (_cont_param) => {
      let _err;
      _L: {
        const _bind$4 = $_mb_326(new $_mb_105(_cont_param, _cont, _err_cont, _arg));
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
      return $_mb_326(new $_mb_105(_payload, _cont, _err_cont, _arg));
    } else {
      return new $_mb_54($_mb_46);
    }
  }));
}
function $_mb_328() {
  const frames = $_mb_144($_mb_152, [$_mb_153]);
  $_mb_154($_mb_151, "equal", [$_mb_145($_mb_145($_mb_153, "lessons"), "length"), $_mb_298(24)]);
  $_mb_154($_mb_151, "equal", [$_mb_145(frames, "length"), $_mb_298(48)]);
  $_mb_154($_mb_151, "equal", [$_mb_145($_mb_156("Set", [$_mb_154(frames, "map", [$_mb_147((f) => $_mb_145(f, "id"))])]), "size"), $_mb_145(frames, "length")]);
  $_mb_154($_mb_151, "equal", [$_mb_154(frames, "reduce", [$_mb_147((sum, f) => $_mb_308(sum, $_mb_145(f, "minutes"))), $_mb_298(0)]), $_mb_298(120)]);
  const break_index = $_mb_154(frames, "findIndex", [$_mb_147((f) => $_mb_300($_mb_307($_mb_145(f, "kind"), $_mb_147("break"))))]);
  $_mb_154($_mb_151, "equal", [$_mb_154($_mb_154(frames, "slice", [$_mb_298(0), break_index]), "reduce", [$_mb_147((sum, f) => $_mb_308(sum, $_mb_145(f, "minutes"))), $_mb_298(0)]), $_mb_298(50)]);
  $_mb_154($_mb_151, "equal", [$_mb_145($_mb_154(frames, "at", [$_mb_299(-$_mb_306($_mb_298(1)))]), "kind"), $_mb_147("questions")]);
  $_mb_154($_mb_151, "equal", [$_mb_145($_mb_154(frames, "at", [$_mb_299(-$_mb_306($_mb_298(1)))]), "minutes"), $_mb_298(5)]);
  const _bind$3 = $_mb_309(frames);
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const frame = _bind$5[_];
      $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_145(frame, "minutes")) > $_mb_306($_mb_298(0)))]);
      $_mb_154($_mb_151, "ok", [$_mb_154($_mb_145($_mb_158, "pages"), "some", [$_mb_147((p) => $_mb_300($_mb_307($_mb_145(p, "id"), $_mb_145(frame, "page_id"))))])]);
      const _bind$6 = $_mb_309($_mb_310([$_mb_147("en"), $_mb_147("zh-CN")]));
      const _bind$7 = _bind$6.len;
      const _bind$8 = _bind$6.buf;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$7) {
          const locale = _bind$8[_$2];
          $_mb_154($_mb_151, "ok", [$_mb_144($_mb_157, [$_mb_145(frame, "title"), locale])]);
          $_mb_154($_mb_151, "ok", [$_mb_144($_mb_157, [$_mb_145(frame, "lead"), locale])]);
          $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_145($_mb_312($_mb_145(frame, "notes"), $_mb_302($_mb_300($_mb_307(locale, $_mb_147("en")))) ? $_mb_147("en") : $_mb_147("zh")), "length")) > $_mb_306($_mb_298(0)))]);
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
  return $_mb_295();
}
function $_mb_329() {
  const allowed = $_mb_156("Set", [$_mb_310([$_mb_147("flow"), $_mb_147("compare"), $_mb_147("tokens"), $_mb_147("prediction"), $_mb_147("graph"), $_mb_147("timeline"), $_mb_147("lanes"), $_mb_147("batch"), $_mb_147("diffusion"), $_mb_147("protein"), $_mb_147("code"), $_mb_147("weights"), $_mb_147("board")])]);
  const _bind$3 = $_mb_309($_mb_154($_mb_144($_mb_152, [$_mb_153]), "filter", [$_mb_147((f) => $_mb_145(f, "visual"))]));
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const frame = _bind$5[_];
      const visual = $_mb_145(frame, "visual");
      $_mb_154($_mb_151, "ok", [$_mb_154(allowed, "has", [$_mb_145(visual, "type")]), $_mb_145(frame, "id")]);
      $_mb_154($_mb_151, "ok", [$_mb_315($_mb_300($_mb_306($_mb_145($_mb_145(visual, "steps"), "length")) >= $_mb_306($_mb_298(2))), () => $_mb_300($_mb_306($_mb_145($_mb_145(visual, "steps"), "length")) <= $_mb_306($_mb_298(8)))), $_mb_145(frame, "id")]);
      $_mb_154($_mb_151, "ok", [$_mb_144($_mb_157, [$_mb_145(visual, "caption"), $_mb_147("zh-CN")])]);
      $_mb_154($_mb_151, "ok", [$_mb_144($_mb_157, [$_mb_145(visual, "caption"), $_mb_147("en")])]);
      const _bind$6 = $_mb_309($_mb_145(visual, "steps"));
      const _bind$7 = _bind$6.len;
      const _bind$8 = _bind$6.buf;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$7) {
          const step = _bind$8[_$2];
          $_mb_154($_mb_151, "ok", [$_mb_144($_mb_157, [step, $_mb_147("en")])]);
          $_mb_154($_mb_151, "ok", [$_mb_144($_mb_157, [step, $_mb_147("zh-CN")])]);
          _tmp$3 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if ($_mb_302($_mb_300($_mb_307($_mb_145(visual, "type"), $_mb_147("graph"))))) {
        const ids = $_mb_156("Set", [$_mb_154($_mb_145(visual, "nodes"), "map", [$_mb_147((n) => $_mb_145(n, "id"))])]);
        $_mb_154($_mb_151, "equal", [$_mb_145(ids, "size"), $_mb_145($_mb_145(visual, "nodes"), "length")]);
        const _bind$9 = $_mb_309($_mb_145(visual, "edges"));
        const _bind$10 = _bind$9.len;
        const _bind$11 = _bind$9.buf;
        let _tmp$4 = 0;
        while (true) {
          const _$2 = _tmp$4;
          if (_$2 < _bind$10) {
            const edge = _bind$11[_$2];
            $_mb_154($_mb_151, "ok", [$_mb_154(ids, "has", [$_mb_145(edge, "from")]), $_mb_145(frame, "id")]);
            $_mb_154($_mb_151, "ok", [$_mb_154(ids, "has", [$_mb_145(edge, "to")]), $_mb_145(frame, "id")]);
            _tmp$4 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        const _bind$12 = $_mb_309($_mb_145(visual, "nodes"));
        const _bind$13 = _bind$12.len;
        const _bind$14 = _bind$12.buf;
        let _tmp$5 = 0;
        while (true) {
          const _$2 = _tmp$5;
          if (_$2 < _bind$13) {
            const node = _bind$14[_$2];
            $_mb_154($_mb_151, "ok", [$_mb_315($_mb_315($_mb_315($_mb_300($_mb_306($_mb_145(node, "x")) >= $_mb_306($_mb_298(0))), () => $_mb_300($_mb_306($_mb_145(node, "y")) >= $_mb_306($_mb_298(0)))), () => $_mb_300($_mb_306($_mb_308($_mb_145(node, "x"), $_mb_145(node, "w"))) <= $_mb_306($_mb_298(1100)))), () => $_mb_300($_mb_306($_mb_308($_mb_145(node, "y"), $_mb_145(node, "h"))) <= $_mb_306($_mb_298(420)))), $_mb_145(frame, "id")]);
            $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_145(node, "step")) <= $_mb_306($_mb_145($_mb_145(visual, "steps"), "length"))), $_mb_145(frame, "id")]);
            _tmp$5 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
      $_mb_154($_mb_151, "doesNotMatch", [$_mb_154($_mb_155("JSON"), "stringify", [$_mb_310([$_mb_145(frame, "title"), $_mb_145(frame, "lead"), $_mb_145(frame, "key"), $_mb_145(frame, "visual")])]), $_mb_156("RegExp", [$_mb_147("hardening|生产就绪|风险清单|免责声明|验收|权限"), $_mb_147("i")]), $_mb_145(frame, "id")]);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return $_mb_295();
}
function $_mb_330() {
  $_mb_154($_mb_151, "deepEqual", [$_mb_154($_mb_310([$_mb_298(20), $_mb_298(100), $_mb_298(3)]), "sort", []), $_mb_310([$_mb_298(100), $_mb_298(20), $_mb_298(3)])]);
  $_mb_154($_mb_151, "deepEqual", [$_mb_154($_mb_310([$_mb_298(20), $_mb_298(100), $_mb_298(3)]), "sort", [$_mb_147((a, b) => $_mb_299($_mb_306(a) - $_mb_306(b)))]), $_mb_310([$_mb_298(3), $_mb_298(20), $_mb_298(100)])]);
  $_mb_154($_mb_151, "equal", [$_mb_299($_mb_306($_mb_299($_mb_306($_mb_299($_mb_306($_mb_299(8000000000)) * $_mb_306($_mb_298(16)))) / $_mb_306($_mb_298(8)))) / $_mb_306($_mb_299(1000000000))), $_mb_298(16)]);
  $_mb_154($_mb_151, "equal", [$_mb_299($_mb_306($_mb_299($_mb_306($_mb_299($_mb_306($_mb_299(8000000000)) * $_mb_306($_mb_298(4)))) / $_mb_306($_mb_298(8)))) / $_mb_306($_mb_299(1000000000))), $_mb_298(4)]);
  $_mb_154($_mb_151, "equal", [$_mb_299($_mb_306($_mb_299($_mb_306($_mb_298(101)) - $_mb_306($_mb_298(1)))) * $_mb_306($_mb_299(0.02))), $_mb_298(2)]);
  $_mb_154($_mb_151, "equal", [$_mb_299($_mb_306($_mb_299($_mb_306($_mb_298(20)) * $_mb_306($_mb_298(100)))) / $_mb_306($_mb_298(10))), $_mb_298(200)]);
  const parallel = $_mb_145($_mb_154($_mb_144($_mb_152, [$_mb_153]), "find", [$_mb_147((f) => $_mb_300($_mb_307($_mb_145(f, "id"), $_mb_147("parallel-time"))))]), "visual");
  const _bind$3 = $_mb_309($_mb_145(parallel, "rows"));
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const row = _bind$5[_];
      $_mb_154($_mb_151, "equal", [$_mb_154($_mb_145(row, "parts"), "reduce", [$_mb_147((sum, p) => $_mb_308(sum, $_mb_145(p, "value"))), $_mb_298(0)]), $_mb_145(row, "value")]);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return $_mb_295();
}
function $_mb_331() {
  const original = $_mb_144($_mb_169, [$_mb_298(1)]);
  $_mb_154(original, "forEach", [$_mb_147((p, i) => $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_154($_mb_155("Math"), "abs", [$_mb_299($_mb_306(p) - $_mb_306($_mb_312($_mb_310([$_mb_299(0.6), $_mb_299(0.3), $_mb_299(0.1)]), i)))])) < $_mb_306($_mb_299(1e-12)))]))]);
  $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_312($_mb_144($_mb_169, [$_mb_299(0.5)]), $_mb_298(0))) > $_mb_306($_mb_312(original, $_mb_298(0))))]);
  $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_312($_mb_144($_mb_169, [$_mb_298(2)]), $_mb_298(0))) < $_mb_306($_mb_312(original, $_mb_298(0))))]);
  const _bind$3 = $_mb_309($_mb_310([$_mb_299(0.5), $_mb_298(1), $_mb_298(2)]));
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const temperature = _bind$5[_];
      $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_154($_mb_155("Math"), "abs", [$_mb_299($_mb_306($_mb_154($_mb_144($_mb_169, [temperature]), "reduce", [$_mb_147((a, b) => $_mb_308(a, b)), $_mb_298(0)])) - $_mb_306($_mb_298(1)))])) < $_mb_306($_mb_299(1e-12)))]);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  $_mb_154($_mb_151, "equal", [$_mb_144($_mb_170, [original, $_mb_299(0.2)]), $_mb_298(0)]);
  $_mb_154($_mb_151, "equal", [$_mb_144($_mb_170, [original, $_mb_299(0.8)]), $_mb_298(1)]);
  $_mb_154($_mb_151, "equal", [$_mb_144($_mb_170, [original, $_mb_299(0.99)]), $_mb_298(2)]);
  const first = $_mb_144($_mb_168, [$_mb_299(0.5)]);
  $_mb_154($_mb_151, "equal", [$_mb_145(first, "loss"), $_mb_299(10.5)]);
  $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_154($_mb_155("Math"), "abs", [$_mb_299($_mb_306($_mb_145(first, "next")) - $_mb_306($_mb_299(1.2)))])) < $_mb_306($_mb_299(1e-12)))]);
  $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_145($_mb_144($_mb_168, [$_mb_145(first, "next")]), "loss")) < $_mb_306($_mb_145(first, "loss")))]);
  let w = $_mb_299(0.5);
  let _tmp$3 = $_mb_298(0);
  while (true) {
    const i = _tmp$3;
    if ($_mb_302($_mb_300($_mb_306(i) < $_mb_306($_mb_298(20))))) {
      w = $_mb_145($_mb_144($_mb_168, [w]), "next");
      w;
      _tmp$3 = $_mb_299($_mb_306(i) + 1);
      continue;
    } else {
      break;
    }
  }
  $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_154($_mb_155("Math"), "abs", [$_mb_299($_mb_306(w) - $_mb_306($_mb_298(2)))])) < $_mb_306($_mb_299(0.0001)))]);
  $_mb_154($_mb_151, "deepEqual", [$_mb_144($_mb_167, []), $_mb_301(new $_mb_96([{ _0: "input", _1: $_mb_310([$_mb_298(20), $_mb_298(100), $_mb_298(3)]) }, { _0: "ordinary", _1: $_mb_310([$_mb_298(100), $_mb_298(20), $_mb_298(3)]) }, { _0: "numeric", _1: $_mb_310([$_mb_298(3), $_mb_298(20), $_mb_298(100)]) }], 3))]);
  return $_mb_295();
}
function $_mb_332(_state) {
  const _State_0 = _state;
  const _cont_param = _State_0._0;
  $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_154(_cont_param, "indexOf", [$_mb_147("src=\"./lecture-studio.js")])) < $_mb_306($_mb_154(_cont_param, "indexOf", [$_mb_147("src=\"./lecture.js")])))]);
  $_mb_154($_mb_151, "ok", [$_mb_154(_cont_param, "includes", [$_mb_147("href=\"./lecture-studio.css")])]);
  const _bind$3 = $_mb_309($_mb_154($_mb_144($_mb_152, [$_mb_153]), "filter", [$_mb_147((f) => $_mb_145(f, "visual"))]));
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const frame = _bind$5[_];
      $_mb_154($_mb_151, "ok", [$_mb_145($_mb_145(frame, "visual"), "scene")]);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new $_mb_54(new $_mb_47($_mb_295()));
}
function $_mb_333() {
  return $_mb_297($_mb_296((_cont, _err_cont) => {
    const _bind$3 = $_mb_322($_mb_144($_mb_165, [$_mb_156("URL", [$_mb_147("./index.html"), $_mb_145($_mb_138, "url")]), $_mb_147("utf8")]), (_cont_param) => {
      let _err;
      _L: {
        const _bind$4 = $_mb_332(new $_mb_106(_cont_param));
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
      return $_mb_332(new $_mb_106(_payload));
    } else {
      return new $_mb_54($_mb_46);
    }
  }));
}
function $_mb_334() {
  const fixed = $_mb_144($_mb_174, [$_mb_147("fixed")]);
  const continuous = $_mb_144($_mb_174, [$_mb_147("continuous")]);
  $_mb_154($_mb_151, "equal", [$_mb_145(fixed, "length"), $_mb_298(7)]);
  $_mb_154($_mb_151, "equal", [$_mb_145(continuous, "length"), $_mb_298(6)]);
  $_mb_154($_mb_151, "equal", [$_mb_312($_mb_312(fixed, $_mb_298(2)), $_mb_298(0)), $_mb_172]);
  $_mb_154($_mb_151, "deepEqual", [$_mb_312($_mb_312(continuous, $_mb_298(2)), $_mb_298(0)), $_mb_301(new $_mb_96([{ _0: "id", _1: $_mb_147("C") }, { _0: "token", _1: $_mb_298(1) }, { _0: "length", _1: $_mb_298(1) }], 3))]);
  const _bind$3 = $_mb_309($_mb_310([fixed, continuous]));
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const rounds = _bind$5[_];
      $_mb_154($_mb_151, "equal", [$_mb_145($_mb_154($_mb_154(rounds, "flat", []), "filter", [$_mb_155("Boolean")]), "length"), $_mb_298(10)]);
      const _bind$6 = $_mb_309($_mb_310([$_mb_310([$_mb_147("A"), $_mb_298(2)]), $_mb_310([$_mb_147("B"), $_mb_298(4)]), $_mb_310([$_mb_147("C"), $_mb_298(1)]), $_mb_310([$_mb_147("D"), $_mb_298(3)])]));
      const _bind$7 = _bind$6.len;
      const _bind$8 = _bind$6.buf;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$7) {
          const element_9900 = _bind$8[_$2];
          const id = $_mb_145(element_9900, "0");
          const length = $_mb_145(element_9900, "1");
          $_mb_154($_mb_151, "deepEqual", [$_mb_154($_mb_154($_mb_154(rounds, "flat", []), "filter", [$_mb_147((v_value) => $_mb_300($_mb_307($_mb_145(v_value, "id"), id)))]), "map", [$_mb_147((v_value) => $_mb_145(v_value, "token"))]), $_mb_154($_mb_155("Array"), "from", [$_mb_301(new $_mb_96([{ _0: "length", _1: length }], 1)), $_mb_147((__value, i) => $_mb_308(i, $_mb_298(1)))])]);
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
  $_mb_154($_mb_151, "equal", [$_mb_145($_mb_144($_mb_173, [$_mb_300(true)]), "tool"), $_mb_147("museum_hours")]);
  $_mb_154($_mb_151, "equal", [$_mb_145($_mb_144($_mb_173, [$_mb_300(false)]), "tool"), $_mb_147("park_route")]);
  return $_mb_295();
}
function $_mb_335() {
  $_mb_154($_mb_151, "deepEqual", [$_mb_145($_mb_145($_mb_158, "lecture"), "page_ids"), $_mb_154($_mb_145($_mb_153, "lessons"), "map", [$_mb_147((l) => $_mb_145(l, "page_id"))])]);
  const _bind$3 = $_mb_309($_mb_145($_mb_153, "lessons"));
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const lesson = _bind$5[_];
      const page = $_mb_154($_mb_145($_mb_158, "pages"), "find", [$_mb_147((p) => $_mb_300($_mb_307($_mb_145(p, "id"), $_mb_145(lesson, "page_id"))))]);
      $_mb_154($_mb_151, "deepEqual", [$_mb_154($_mb_154($_mb_145(page, "blocks"), "filter", [$_mb_147((b) => $_mb_300($_mb_307($_mb_145(b, "kind"), $_mb_147("diagram"))))]), "map", [$_mb_147((b) => $_mb_145(b, "visual"))]), $_mb_154($_mb_145(lesson, "slides"), "map", [$_mb_147((s) => $_mb_145(s, "visual"))])]);
      $_mb_154($_mb_151, "equal", [$_mb_145(page, "estimated_minutes"), $_mb_154($_mb_145(lesson, "slides"), "reduce", [$_mb_147((sum, s) => $_mb_308(sum, $_mb_145(s, "minutes"))), $_mb_298(0)])]);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return $_mb_295();
}
function $_mb_336() {
  const _bind$3 = $_mb_309($_mb_154($_mb_144($_mb_152, [$_mb_153]), "filter", [$_mb_147((f) => $_mb_145(f, "visual"))]));
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const frame = _bind$5[_];
      $_mb_154($_mb_151, "equal", [$_mb_145($_mb_145($_mb_145(frame, "visual"), "beats"), "length"), $_mb_145($_mb_145($_mb_145(frame, "visual"), "steps"), "length"), $_mb_145(frame, "id")]);
      $_mb_154($_mb_151, "equal", [$_mb_145($_mb_145($_mb_145(frame, "visual"), "motion"), "length"), $_mb_145($_mb_145($_mb_145(frame, "visual"), "steps"), "length"), $_mb_145(frame, "id")]);
      $_mb_154($_mb_151, "ok", [$_mb_144($_mb_157, [$_mb_145(frame, "transition"), $_mb_147("en")])]);
      $_mb_154($_mb_151, "ok", [$_mb_144($_mb_157, [$_mb_145(frame, "transition"), $_mb_147("zh-CN")])]);
      const _bind$6 = $_mb_309($_mb_145($_mb_145(frame, "visual"), "beats"));
      const _bind$7 = _bind$6.len;
      const _bind$8 = _bind$6.buf;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$7) {
          const beat = _bind$8[_$2];
          $_mb_154($_mb_151, "ok", [$_mb_144($_mb_157, [beat, $_mb_147("en")])]);
          $_mb_154($_mb_151, "ok", [$_mb_144($_mb_157, [beat, $_mb_147("zh-CN")])]);
          _tmp$3 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _bind$9 = $_mb_309($_mb_145($_mb_145(frame, "visual"), "motion"));
      const _bind$10 = _bind$9.len;
      const _bind$11 = _bind$9.buf;
      let _tmp$4 = 0;
      while (true) {
        const _$2 = _tmp$4;
        if (_$2 < _bind$10) {
          const motion = _bind$11[_$2];
          $_mb_154($_mb_151, "ok", [$_mb_154($_mb_310([$_mb_147("flow"), $_mb_147("write"), $_mb_147("grow"), $_mb_147("draw"), $_mb_147("compute")]), "includes", [$_mb_145(motion, "kind")])]);
          if ($_mb_302($_mb_300($_mb_307($_mb_145(motion, "kind"), $_mb_147("flow"))))) {
            $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_145($_mb_145(motion, "points"), "length")) >= $_mb_306($_mb_298(2)))]);
            const _bind$12 = $_mb_309($_mb_145(motion, "points"));
            const _bind$13 = _bind$12.len;
            const _bind$14 = _bind$12.buf;
            let _tmp$5 = 0;
            while (true) {
              const _$3 = _tmp$5;
              if (_$3 < _bind$13) {
                const element_11371 = _bind$14[_$3];
                const x = $_mb_145(element_11371, "0");
                const y = $_mb_145(element_11371, "1");
                $_mb_154($_mb_151, "ok", [$_mb_315($_mb_315($_mb_315($_mb_300($_mb_306(x) >= $_mb_306($_mb_298(0))), () => $_mb_300($_mb_306(x) <= $_mb_306($_mb_298(1100)))), () => $_mb_300($_mb_306(y) >= $_mb_306($_mb_298(0)))), () => $_mb_300($_mb_306(y) <= $_mb_306($_mb_298(420))))]);
                _tmp$5 = _$3 + 1 | 0;
                continue;
              } else {
                break;
              }
            }
          }
          _tmp$4 = _$2 + 1 | 0;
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
  return $_mb_295();
}
function $_mb_337() {
  $_mb_154($_mb_151, "deepEqual", [$_mb_144($_mb_150, [$_mb_310([$_mb_299(0.8), $_mb_299(0.2)]), $_mb_310([$_mb_310([$_mb_298(1), $_mb_298(0)]), $_mb_310([$_mb_298(0), $_mb_298(1)])])]), $_mb_310([$_mb_299(0.8), $_mb_299(0.2)])]);
  $_mb_154($_mb_151, "deepEqual", [$_mb_144($_mb_150, [$_mb_310([$_mb_299(0.2), $_mb_299(0.8)]), $_mb_310([$_mb_310([$_mb_298(1), $_mb_298(0)]), $_mb_310([$_mb_298(0), $_mb_298(1)])])]), $_mb_310([$_mb_299(0.2), $_mb_299(0.8)])]);
  $_mb_154($_mb_151, "deepEqual", [$_mb_144($_mb_148, [$_mb_310([$_mb_310([$_mb_298(0), $_mb_298(0)]), $_mb_310([$_mb_298(3), $_mb_298(0)]), $_mb_310([$_mb_298(3), $_mb_298(4)])]), $_mb_298(0)]), $_mb_310([$_mb_298(0), $_mb_298(0)])]);
  $_mb_154($_mb_151, "deepEqual", [$_mb_144($_mb_148, [$_mb_310([$_mb_310([$_mb_298(0), $_mb_298(0)]), $_mb_310([$_mb_298(3), $_mb_298(0)]), $_mb_310([$_mb_298(3), $_mb_298(4)])]), $_mb_299($_mb_306($_mb_298(3)) / $_mb_306($_mb_298(7)))]), $_mb_310([$_mb_298(3), $_mb_298(0)])]);
  $_mb_154($_mb_151, "deepEqual", [$_mb_144($_mb_148, [$_mb_310([$_mb_310([$_mb_298(0), $_mb_298(0)]), $_mb_310([$_mb_298(3), $_mb_298(0)]), $_mb_310([$_mb_298(3), $_mb_298(4)])]), $_mb_298(1)]), $_mb_310([$_mb_298(3), $_mb_298(4)])]);
  return $_mb_295();
}
function $_mb_338() {
  const slides = $_mb_154($_mb_144($_mb_152, [$_mb_153]), "filter", [$_mb_147((frame) => $_mb_145(frame, "visual"))]);
  const items = $_mb_144($_mb_159, [$_mb_145($_mb_153, "outline")]);
  $_mb_154($_mb_151, "equal", [$_mb_145(items, "length"), $_mb_145(slides, "length")]);
  $_mb_154($_mb_151, "equal", [$_mb_145($_mb_156("Set", [$_mb_154(items, "map", [$_mb_147((item) => $_mb_145(item, "id"))])]), "size"), $_mb_298(46)]);
  const _bind$3 = $_mb_309(items);
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const item = _bind$5[_];
      const frame = $_mb_154(slides, "find", [$_mb_147((frame$2) => $_mb_300($_mb_307($_mb_145(frame$2, "id"), $_mb_145(item, "id"))))]);
      $_mb_154($_mb_151, "ok", [frame]);
      $_mb_154($_mb_151, "equal", [$_mb_145(frame, "page_id"), $_mb_145(item, "page_id")]);
      $_mb_154($_mb_151, "equal", [$_mb_145(item, "minutes"), $_mb_145(frame, "minutes")]);
      $_mb_154($_mb_151, "equal", [$_mb_145(item, "start"), $_mb_154($_mb_154($_mb_144($_mb_152, [$_mb_153]), "slice", [$_mb_298(0), $_mb_154($_mb_144($_mb_152, [$_mb_153]), "findIndex", [$_mb_147((f) => $_mb_300($_mb_307($_mb_145(f, "id"), $_mb_145(item, "id"))))])]), "reduce", [$_mb_147((sum, f) => $_mb_308(sum, $_mb_145(f, "minutes"))), $_mb_298(0)])]);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  $_mb_154($_mb_151, "ok", [$_mb_154($_mb_144($_mb_159, [$_mb_145($_mb_153, "outline"), $_mb_147("KV cache")]), "some", [$_mb_147((item) => $_mb_300($_mb_307($_mb_145(item, "id"), $_mb_147("cluster-engine-path"))))])]);
  $_mb_154($_mb_151, "ok", [$_mb_154($_mb_144($_mb_159, [$_mb_145($_mb_153, "outline"), $_mb_147("缓存")]), "some", [$_mb_147((item) => $_mb_300($_mb_307($_mb_145(item, "id"), $_mb_147("cluster-engine-path"))))])]);
  $_mb_154($_mb_151, "ok", [$_mb_154($_mb_144($_mb_159, [$_mb_145($_mb_153, "outline"), $_mb_147("ＲＡＧ")]), "some", [$_mb_147((item) => $_mb_300($_mb_307($_mb_145(item, "id"), $_mb_147("rag-retrieval"))))])]);
  $_mb_154($_mb_151, "deepEqual", [$_mb_144($_mb_159, [$_mb_145($_mb_153, "outline"), $_mb_147("no-such-concept-12345")]), $_mb_310([])]);
  const directory = $_mb_154($_mb_145($_mb_158, "pages"), "find", [$_mb_147((page) => $_mb_300($_mb_307($_mb_145(page, "id"), $_mb_147("ai-course-map"))))]);
  $_mb_154($_mb_151, "ok", [directory]);
  $_mb_154($_mb_151, "deepEqual", [$_mb_145($_mb_154($_mb_145(directory, "blocks"), "find", [$_mb_147((block) => $_mb_300($_mb_307($_mb_145(block, "kind"), $_mb_147("course-index"))))]), "groups"), $_mb_145($_mb_153, "concept_outline")]);
  return $_mb_295();
}
function $_mb_339() {
  $_mb_154($_mb_151, "deepEqual", [$_mb_154($_mb_145($_mb_153, "outline"), "map", [$_mb_147((group) => $_mb_310([$_mb_145(group, "start"), $_mb_145(group, "end")]))]), $_mb_310([$_mb_310([$_mb_298(0), $_mb_298(16)]), $_mb_310([$_mb_298(16), $_mb_298(39)]), $_mb_310([$_mb_298(39), $_mb_298(77)]), $_mb_310([$_mb_298(77), $_mb_298(104)]), $_mb_310([$_mb_298(104), $_mb_298(113)]), $_mb_310([$_mb_298(113), $_mb_298(115)])])]);
  const _bind$3 = $_mb_309($_mb_154($_mb_144($_mb_152, [$_mb_153]), "filter", [$_mb_147((frame) => $_mb_145(frame, "visual"))]));
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const frame = _bind$5[_];
      const teaching = $_mb_145(frame, "teaching");
      $_mb_154($_mb_151, "deepEqual", [$_mb_154($_mb_145(teaching, "questions"), "map", [$_mb_147((q) => $_mb_145(q, "kind"))]), $_mb_310([$_mb_147("why"), $_mb_147("how"), $_mb_147("link")])]);
      const _bind$6 = $_mb_309($_mb_145(teaching, "questions"));
      const _bind$7 = _bind$6.len;
      const _bind$8 = _bind$6.buf;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$7) {
          const q = _bind$8[_$2];
          const _bind$9 = $_mb_309($_mb_310([$_mb_147("en"), $_mb_147("zh-CN")]));
          const _bind$10 = _bind$9.len;
          const _bind$11 = _bind$9.buf;
          let _tmp$4 = 0;
          while (true) {
            const _$3 = _tmp$4;
            if (_$3 < _bind$10) {
              const lang = _bind$11[_$3];
              $_mb_154($_mb_151, "ok", [$_mb_144($_mb_157, [$_mb_145(q, "question"), lang])]);
              $_mb_154($_mb_151, "ok", [$_mb_144($_mb_157, [$_mb_145(q, "answer"), lang])]);
              _tmp$4 = _$3 + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          _tmp$3 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const p = $_mb_145(teaching, "pacing");
      $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_145(p, "margin_seconds")) >= $_mb_306($_mb_298(0))), $_mb_145(frame, "id")]);
      $_mb_154($_mb_151, "equal", [$_mb_308($_mb_308($_mb_308($_mb_308($_mb_308($_mb_145(p, "speech_seconds"), $_mb_145(p, "demo_seconds")), $_mb_145(p, "processing_seconds")), $_mb_145(p, "question_seconds")), $_mb_145(p, "transition_seconds")), $_mb_145(p, "margin_seconds")), $_mb_299($_mb_306($_mb_145(frame, "minutes")) * $_mb_306($_mb_298(60))), $_mb_145(frame, "id")]);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return $_mb_295();
}
function $_mb_340(_state) {
  const _State_0 = _state;
  const _arg = _State_0._2;
  const frames = _State_0._1;
  const _cont_param = _State_0._0;
  const audit = $_mb_154(_arg, "parse", [_cont_param]);
  $_mb_154($_mb_151, "equal", [$_mb_145($_mb_154($_mb_155("Object"), "keys", [$_mb_145($_mb_153, "speaking_pages")]), "length"), $_mb_298(48)]);
  let start = $_mb_298(0);
  let steps = $_mb_298(0);
  let characters = $_mb_298(0);
  const _bind$3 = $_mb_309($_mb_154(frames, "entries", []));
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const element_14067 = _bind$5[_];
      const index = $_mb_145(element_14067, "0");
      const frame = $_mb_145(element_14067, "1");
      const script = $_mb_145(frame, "speaking");
      $_mb_154($_mb_151, "ok", [script, $_mb_145(frame, "id")]);
      $_mb_154($_mb_151, "equal", [$_mb_145(script, "id"), $_mb_145(frame, "id")]);
      $_mb_154($_mb_151, "equal", [$_mb_145(script, "number"), $_mb_308(index, $_mb_298(1))]);
      $_mb_154($_mb_151, "equal", [$_mb_145(script, "start"), start]);
      $_mb_154($_mb_151, "equal", [$_mb_145(script, "minutes"), $_mb_145(frame, "minutes")]);
      $_mb_154($_mb_151, "equal", [$_mb_145(script, "page_id"), $_mb_145(frame, "page_id")]);
      $_mb_154($_mb_151, "equal", [$_mb_145(script, "language"), $_mb_147("zh-CN")]);
      $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_145($_mb_145(script, "opening"), "length")) > $_mb_306($_mb_298(5))), $_mb_145(frame, "id")]);
      $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_145($_mb_145(script, "closing"), "length")) > $_mb_306($_mb_298(5))), $_mb_145(frame, "id")]);
      $_mb_154($_mb_151, "deepEqual", [$_mb_154($_mb_145(script, "steps"), "map", [$_mb_147((s) => $_mb_145(s, "label"))]), $_mb_154($_mb_314($_mb_145($_mb_145(frame, "visual"), "steps"), () => $_mb_310([])), "map", [$_mb_147((s) => $_mb_144($_mb_157, [s, $_mb_147("zh-CN")]))]), $_mb_145(frame, "id")]);
      const _bind$6 = $_mb_309($_mb_154($_mb_145(script, "steps"), "entries", []));
      const _bind$7 = _bind$6.len;
      const _bind$8 = _bind$6.buf;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$7) {
          const element_14612 = _bind$8[_$2];
          const i = $_mb_145(element_14612, "0");
          const step = $_mb_145(element_14612, "1");
          $_mb_154($_mb_151, "equal", [$_mb_145(step, "step"), $_mb_308(i, $_mb_298(1))]);
          $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_145($_mb_145(step, "action"), "length")) > $_mb_306($_mb_298(5)))]);
          $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_145($_mb_145(step, "text"), "length")) > $_mb_306($_mb_298(5)))]);
          $_mb_154($_mb_151, "doesNotMatch", [$_mb_145(step, "text"), $_mb_156("RegExp", [$_mb_147("TODO|待补|此处展开|占位"), $_mb_147("")])]);
          _tmp$3 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const count = $_mb_145($_mb_154($_mb_310($_mb_311([$_mb_310([$_mb_145(script, "opening")]), $_mb_297($_mb_154($_mb_155("Array"), "from", [$_mb_154($_mb_145(script, "steps"), "map", [$_mb_147((s) => $_mb_145(s, "text"))])])), $_mb_310([$_mb_145(script, "closing")])])), "join", [$_mb_147("")]), "length");
      $_mb_154($_mb_151, "equal", [$_mb_145(script, "spoken_characters"), count, $_mb_145(frame, "id")]);
      $_mb_154($_mb_151, "equal", [$_mb_145(script, "estimated_speech_seconds"), $_mb_299($_mb_306($_mb_299($_mb_306(count) / $_mb_306($_mb_298(220)))) * $_mb_306($_mb_298(60)))]);
      if ($_mb_302($_mb_145(frame, "visual"))) {
        const p = $_mb_145($_mb_145(frame, "teaching"), "pacing");
        $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_145(script, "estimated_speech_seconds")) <= $_mb_306($_mb_308($_mb_145(p, "speech_seconds"), $_mb_145(p, "transition_seconds")))), $_mb_145(frame, "id")]);
      } else {
        $_mb_154($_mb_151, "equal", [$_mb_145($_mb_145(script, "steps"), "length"), $_mb_298(0)]);
        $_mb_154($_mb_151, "ok", [$_mb_300($_mb_306($_mb_145($_mb_145(script, "guidance"), "length")) > $_mb_306($_mb_298(0))), $_mb_145(frame, "id")]);
      }
      start = $_mb_308(start, $_mb_145(frame, "minutes"));
      start;
      steps = $_mb_308(steps, $_mb_145($_mb_145(script, "steps"), "length"));
      steps;
      characters = $_mb_308(characters, count);
      characters;
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  $_mb_154($_mb_151, "equal", [start, $_mb_298(120)]);
  $_mb_154($_mb_151, "equal", [steps, $_mb_298(149)]);
  $_mb_154($_mb_151, "equal", [$_mb_145(audit, "animation_steps"), steps]);
  $_mb_154($_mb_151, "equal", [$_mb_145(audit, "spoken_characters"), characters]);
  $_mb_154($_mb_151, "equal", [$_mb_145($_mb_145(audit, "pages_detail"), "length"), $_mb_298(48)]);
  $_mb_154($_mb_151, "ok", [$_mb_154($_mb_145(audit, "pages_detail"), "every", [$_mb_147((p) => $_mb_300(!$_mb_302($_mb_145(p, "over_budget"))))])]);
  return new $_mb_54(new $_mb_47($_mb_295()));
}
function $_mb_341() {
  return $_mb_297($_mb_296((_cont, _err_cont) => {
    const frames = $_mb_144($_mb_152, [$_mb_153]);
    const _arg = $_mb_155("JSON");
    const _bind$3 = $_mb_322($_mb_144($_mb_165, [$_mb_156("URL", [$_mb_147("../docs/ai-speaking-audit.json"), $_mb_145($_mb_138, "url")]), $_mb_147("utf8")]), (_cont_param) => {
      let _err;
      _L: {
        const _bind$4 = $_mb_340(new $_mb_107(_cont_param, frames, _arg));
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
      return $_mb_340(new $_mb_107(_payload, frames, _arg));
    } else {
      return new $_mb_54($_mb_46);
    }
  }));
}
function $_mb_342(_state) {
  let _tmp$2 = _state;
  _L: while (true) {
    const _state$2 = _tmp$2;
    switch (_state$2.$tag) {
      case 0: {
        const _State_0 = _state$2;
        const md = _State_0._2;
        const html = _State_0._1;
        const _cont_param = _State_0._0;
        $_mb_154($_mb_151, "equal", [md, _cont_param]);
        $_mb_154($_mb_151, "equal", [$_mb_145($_mb_314($_mb_154(html, "match", [$_mb_156("RegExp", [$_mb_147("class=script-page id="), $_mb_147("g")])]), () => $_mb_310([])), "length"), $_mb_298(48)]);
        $_mb_154($_mb_151, "equal", [$_mb_145($_mb_314($_mb_154(md, "match", [$_mb_156("RegExp", [$_mb_147("^## 第 \\d+ 页"), $_mb_147("gm")])]), () => $_mb_310([])), "length"), $_mb_298(48)]);
        const _bind$3 = $_mb_309($_mb_144($_mb_152, [$_mb_153]));
        const _bind$4 = _bind$3.len;
        const _bind$5 = _bind$3.buf;
        let _tmp$3 = 0;
        while (true) {
          const _ = _tmp$3;
          if (_ < _bind$4) {
            const frame = _bind$5[_];
            $_mb_154($_mb_151, "ok", [$_mb_154(html, "includes", [$_mb_147(`id=\"${$_mb_303($_mb_145(frame, "id"))}\"`)])]);
            $_mb_154($_mb_151, "ok", [$_mb_154(html, "includes", [$_mb_147(`href=\"#${$_mb_303($_mb_145(frame, "id"))}\"`)])]);
            $_mb_154($_mb_151, "ok", [$_mb_154(html, "includes", [$_mb_147(`slide=${$_mb_303($_mb_145(frame, "id"))}`)])]);
            $_mb_154($_mb_151, "ok", [$_mb_154(md, "includes", [$_mb_145($_mb_145(frame, "speaking"), "opening")])]);
            $_mb_154($_mb_151, "ok", [$_mb_154(md, "includes", [$_mb_145($_mb_145(frame, "speaking"), "closing")])]);
            const _bind$6 = $_mb_309($_mb_145($_mb_145(frame, "speaking"), "steps"));
            const _bind$7 = _bind$6.len;
            const _bind$8 = _bind$6.buf;
            let _tmp$4 = 0;
            while (true) {
              const _$2 = _tmp$4;
              if (_$2 < _bind$7) {
                const step = _bind$8[_$2];
                $_mb_154($_mb_151, "ok", [$_mb_154(md, "includes", [$_mb_145(step, "text")])]);
                $_mb_154($_mb_151, "ok", [$_mb_154(md, "includes", [$_mb_145(step, "action")])]);
                _tmp$4 = _$2 + 1 | 0;
                continue;
              } else {
                break;
              }
            }
            _tmp$3 = _ + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        $_mb_154($_mb_151, "doesNotMatch", [html, $_mb_156("RegExp", [$_mb_147("<script(?![^>]*src=)|<style[ >]"), $_mb_147("")])]);
        $_mb_154($_mb_151, "match", [html, $_mb_156("RegExp", [$_mb_147("打印讲稿"), $_mb_147("")])]);
        $_mb_154($_mb_151, "match", [html, $_mb_156("RegExp", [$_mb_147("download"), $_mb_147("")])]);
        return new $_mb_54(new $_mb_47($_mb_295()));
      }
      case 1: {
        const _State_1 = _state$2;
        const _err_cont = _State_1._3;
        const _cont = _State_1._2;
        const html$2 = _State_1._1;
        const _cont_param$2 = _State_1._0;
        const _bind$6 = $_mb_322($_mb_144($_mb_165, [$_mb_156("URL", [$_mb_147("../docs/AI_PAGE_SPEAKER_SCRIPT_20261116.md"), $_mb_145($_mb_138, "url")]), $_mb_147("utf8")]), (_cont_param$3) => {
          let _err;
          _L$2: {
            const _bind$7 = $_mb_342(new $_mb_108(_cont_param$3, html$2, _cont_param$2));
            let _tmp$4;
            if (_bind$7.$tag === 1) {
              const _ok = _bind$7;
              _tmp$4 = _ok._0;
            } else {
              const _err$2 = _bind$7;
              _err = _err$2._0;
              break _L$2;
            }
            const _tmp$5 = _tmp$4;
            if (_tmp$5.$tag === 1) {
              const _Some = _tmp$5;
              const _payload = _Some._0;
              _cont(_payload);
              return;
            } else {
              return;
            }
          }
          _err_cont(_err);
        }, _err_cont);
        let _tmp$4;
        if (_bind$6.$tag === 1) {
          const _ok = _bind$6;
          _tmp$4 = _ok._0;
        } else {
          return _bind$6;
        }
        const _tmp$5 = _tmp$4;
        if (_tmp$5.$tag === 1) {
          const _Some = _tmp$5;
          const _payload = _Some._0;
          _tmp$2 = new $_mb_108(_payload, html$2, _cont_param$2);
          continue _L;
        } else {
          return new $_mb_54($_mb_46);
        }
      }
      default: {
        const _State_2 = _state$2;
        const _err_cont$2 = _State_2._2;
        const _cont$2 = _State_2._1;
        const _cont_param$3 = _State_2._0;
        const _bind$7 = $_mb_322($_mb_144($_mb_165, [$_mb_156("URL", [$_mb_147("./ai-speaker-script.md"), $_mb_145($_mb_138, "url")]), $_mb_147("utf8")]), (_cont_param$4) => {
          let _err;
          _L$2: {
            const _bind$8 = $_mb_342(new $_mb_109(_cont_param$4, _cont_param$3, _cont$2, _err_cont$2));
            let _tmp$6;
            if (_bind$8.$tag === 1) {
              const _ok = _bind$8;
              _tmp$6 = _ok._0;
            } else {
              const _err$2 = _bind$8;
              _err = _err$2._0;
              break _L$2;
            }
            const _tmp$7 = _tmp$6;
            if (_tmp$7.$tag === 1) {
              const _Some = _tmp$7;
              const _payload = _Some._0;
              _cont$2(_payload);
              return;
            } else {
              return;
            }
          }
          _err_cont$2(_err);
        }, _err_cont$2);
        let _tmp$6;
        if (_bind$7.$tag === 1) {
          const _ok = _bind$7;
          _tmp$6 = _ok._0;
        } else {
          return _bind$7;
        }
        const _tmp$7 = _tmp$6;
        if (_tmp$7.$tag === 1) {
          const _Some = _tmp$7;
          const _payload = _Some._0;
          _tmp$2 = new $_mb_109(_payload, _cont_param$3, _cont$2, _err_cont$2);
          continue _L;
        } else {
          return new $_mb_54($_mb_46);
        }
      }
    }
  }
}
function $_mb_343() {
  return $_mb_297($_mb_296((_cont, _err_cont) => {
    const _bind$3 = $_mb_322($_mb_144($_mb_165, [$_mb_156("URL", [$_mb_147("./ai-speaker-script.html"), $_mb_145($_mb_138, "url")]), $_mb_147("utf8")]), (_cont_param) => {
      let _err;
      _L: {
        const _bind$4 = $_mb_342(new $_mb_110(_cont_param, _cont, _err_cont));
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
      return $_mb_342(new $_mb_110(_payload, _cont, _err_cont));
    } else {
      return new $_mb_54($_mb_46);
    }
  }));
}
(() => {
  $_mb_144($_mb_166, [$_mb_147("a failed presentation load retries without caching bad data or opening an obsolete route"), $_mb_147($_mb_324)]);
  $_mb_144($_mb_166, [$_mb_147("board worked examples preserve their mathematics and reveal clipping"), $_mb_147($_mb_325)]);
  $_mb_144($_mb_166, [$_mb_147("all source points are primary content in normal chapters and the main presentation"), $_mb_147($_mb_327)]);
  $_mb_144($_mb_166, [$_mb_147("the complete class has one 120-minute route with the break at minute 50"), $_mb_147($_mb_328)]);
  $_mb_144($_mb_166, [$_mb_147("each content slide has an explained visual and finite, named animation stages"), $_mb_147($_mb_329)]);
  $_mb_144($_mb_166, [$_mb_147("teaching arithmetic and runnable code examples agree with their outputs"), $_mb_147($_mb_330)]);
  $_mb_144($_mb_166, [$_mb_147("classroom experiments compute changed results rather than swapping static labels"), $_mb_147($_mb_331)]);
  $_mb_144($_mb_166, [$_mb_147("the original teaching-art module loads before the lecture viewer"), $_mb_147($_mb_333)]);
  $_mb_144($_mb_166, [$_mb_147("scheduling preserves each request and refills only available slots"), $_mb_147($_mb_334)]);
  $_mb_144($_mb_166, [$_mb_147("the existing book exposes its class through the same chapter IDs and diagrams"), $_mb_147($_mb_335)]);
  $_mb_144($_mb_166, [$_mb_147("every content screen has a spoken beat and a causal motion for every stage"), $_mb_147($_mb_336)]);
  $_mb_144($_mb_166, [$_mb_147("information is mixed numerically and motion follows distance along its path"), $_mb_147($_mb_337)]);
  $_mb_144($_mb_166, [$_mb_147("course directory covers every slide once and resolves bilingual concept queries"), $_mb_147($_mb_338)]);
  $_mb_144($_mb_166, [$_mb_147("teaching checkpoints preserve the two-hour route and have answered student questions"), $_mb_147($_mb_339)]);
  $_mb_144($_mb_166, [$_mb_147("every projected page has a complete manuscript aligned with its actual animation"), $_mb_147($_mb_341)]);
  $_mb_144($_mb_166, [$_mb_147("the printable and editable manuscripts contain every slide and its full spoken text"), $_mb_147($_mb_343)]);
})();
