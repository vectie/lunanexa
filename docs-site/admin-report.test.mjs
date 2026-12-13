// Generated from docs-site/src/admin_tests by moon run docs-site/build.mbtx
import { createRequire as createRequire$2647 } from "node:module";
import { dirname as dirname$2630 } from "node:path";
import { deepStrictEqual as deepStrictEqual$2643, throws as throws$2645 } from "node:assert/strict";
import { test as test$2638 } from "node:test";
import { runInContext as runInContext$2635, createContext as createContext$2632 } from "node:vm";
import { readFileSync as readFileSync$2628 } from "node:fs";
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
function $_mb_2(param0, param1, param2) {
  this.str = param0;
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
function $make_array_len_and_init(a, b) {
  const arr = new Array(a);
  arr.fill(b);
  return arr;
}
function _M0TPB8MutLocalGiE(param0) {
  this.val = param0;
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
function $_mb_13(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function $_mb_14(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function $_mb_15(param0, param1, param2) {
  this.buf = param0;
  this.len = param1;
  this.head = param2;
}
function $_mb_16(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function $_mb_17(param0, param1, param2, param3, param4) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
}
function $_mb_18(param0, param1, param2, param3, param4) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
}
function $_mb_19(param0) {
  this.val = param0;
}
function $_mb_20() {}
$_mb_20.prototype.$tag = 0;
var $_mb_21 = new $_mb_20();
function $_mb_22(param0) {
  this._0 = param0;
}
$_mb_22.prototype.$tag = 1;
function $_mb_23() {}
$_mb_23.prototype.$tag = 2;
var $_mb_24 = new $_mb_23();
function $_mb_25() {}
$_mb_25.prototype.$tag = 3;
var $_mb_26 = new $_mb_25();
function $_mb_27(param0) {
  this._0 = param0;
}
$_mb_27.prototype.$tag = 4;
function $_mb_28(param0) {
  this._0 = param0;
}
$_mb_28.prototype.$tag = 0;
function $_mb_29(param0) {
  this._0 = param0;
}
$_mb_29.prototype.$tag = 1;
function $_mb_30() {}
$_mb_30.prototype.$tag = 1;
var $_mb_31 = new $_mb_30();
function $_mb_32(param0) {
  this._0 = param0;
}
$_mb_32.prototype.$tag = 0;
function $_mb_33(param0) {
  this._0 = param0;
}
$_mb_33.prototype.$tag = 0;
function $_mb_34(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_34.prototype.$tag = 0;
function $_mb_35(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_35.prototype.$tag = 1;
function $_mb_36(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_36.prototype.$tag = 2;
function $_mb_37(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_37.prototype.$tag = 3;
function $_mb_38(param0, param1, param2, param3, param4, param5, param6) {
  this.coro_id = param0;
  this.state = param1;
  this.shielded = param2;
  this.cancelled = param3;
  this.ready = param4;
  this.downstream = param5;
  this.loc = param6;
}
function $_mb_39(param0) {
  this._0 = param0;
}
$_mb_39.prototype.$tag = 0;
function $_mb_40(param0) {
  this._0 = param0;
}
$_mb_40.prototype.$tag = 1;
function $_mb_41(param0) {
  this._0 = param0;
}
$_mb_41.prototype.$tag = 0;
function $_mb_42(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_42.prototype.$tag = 1;
function $_mb_43(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_43.prototype.$tag = 2;
function $_mb_44(param0) {
  this._0 = param0;
}
$_mb_44.prototype.$tag = 0;
function $_mb_45(param0) {
  this._0 = param0;
}
$_mb_45.prototype.$tag = 1;
function $_mb_46() {}
$_mb_46.prototype.$tag = 0;
var $_mb_47 = new $_mb_46();
function $_mb_48(param0) {
  this._0 = param0;
}
$_mb_48.prototype.$tag = 1;
function $_mb_49(param0) {
  this._0 = param0;
}
$_mb_49.prototype.$tag = 0;
function $_mb_50(param0) {
  this._0 = param0;
}
$_mb_50.prototype.$tag = 1;
var $_mb_51 = (duration, f) => setTimeout(f, duration);
var $_mb_52 = (timer) => clearTimeout(timer);
function $_mb_53(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_53.prototype.$tag = 0;
function $_mb_54(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_54.prototype.$tag = 1;
var $_mb_55 = (controller) => controller.abort();
var $_mb_56 = (p, resolve, reject) => p.then(resolve, reject);
function $_mb_57(param0) {
  this._0 = param0;
}
$_mb_57.prototype.$tag = 0;
function $_mb_58(param0) {
  this._0 = param0;
}
$_mb_58.prototype.$tag = 1;
function $_mb_59(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_59.prototype.$tag = 0;
function $_mb_60(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_60.prototype.$tag = 1;
function $_mb_61(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_61.prototype.$tag = 2;
function $_mb_62(param0) {
  this._0 = param0;
}
$_mb_62.prototype.$tag = 0;
function $_mb_63(param0) {
  this._0 = param0;
}
$_mb_63.prototype.$tag = 1;
function $_mb_64(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_64.prototype.$tag = 0;
function $_mb_65(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_65.prototype.$tag = 1;
function $_mb_66(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_66.prototype.$tag = 2;
function $_mb_67() {}
$_mb_67.prototype.$tag = 0;
var $_mb_68 = new $_mb_67();
function $_mb_69(param0) {
  this._0 = param0;
}
$_mb_69.prototype.$tag = 1;
function $_mb_70(param0, param1, param2) {
  this.coro = param0;
  this.ret = param1;
  this.err = param2;
}
function $_mb_71(param0, param1, param2) {
  this.coro = param0;
  this.ret = param1;
  this.err = param2;
}
var $_mb_72 = (signal) => signal.aborted;
var $_mb_73 = (signal, f) => signal.addEventListener('abort', f, { once: true });
var $_mb_74 = (signal, f) => signal.removeEventListener('abort', f);
var $_mb_75 = () => {
   const err = new Error()
   err.name = 'AbortError'
   return err
 };
var $_mb_76 = (f) => new Promise(f);
function $_mb_77(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_77.prototype.$tag = 0;
function $_mb_78(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_78.prototype.$tag = 1;
function $_mb_79(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_79.prototype.$tag = 2;
function $_mb_80(param0, param1, param2, param3) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
  this._3 = param3;
}
$_mb_80.prototype.$tag = 3;
var $_mb_81 = (v) => v.toString();
var $_mb_82 = (self) => self.toString();
var $_mb_83 = () => globalThis;
var $_mb_84 = (obj, key) => obj[key];
var $_mb_85 = (obj, key, value) => { obj[key] = value };
var $_mb_86 = (self, args) => self(...args);
var $_mb_87 = (self, key, args) => self[key](...args);
var $_mb_88 = (self, args) => new self(...args);
var $_mb_89 = () => new Object();
var $_mb_90 = (n) => Object.is(n, null);
var $_mb_91 = (n) => Object.is(n, undefined);
function _M0TPB5ArrayGsE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function $_mb_92() {}
$_mb_92.prototype.$tag = 0;
var $_mb_93 = new $_mb_92();
function $_mb_94(param0) {
  this._0 = param0;
}
$_mb_94.prototype.$tag = 1;
function $_mb_95() {}
$_mb_95.prototype.$tag = 0;
var $_mb_96 = new $_mb_95();
function $_mb_97(param0) {
  this._0 = param0;
}
$_mb_97.prototype.$tag = 1;
function $_mb_98(param0) {
  this._0 = param0;
}
$_mb_98.prototype.$tag = 0;
function $_mb_99(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function $_mb_100(param0) {
  this._0 = param0;
}
$_mb_100.prototype.$tag = 0;
function $_mb_101(param0) {
  this._0 = param0;
}
$_mb_101.prototype.$tag = 1;
function $_mb_102(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9, param10, param11) {
  this.selectors = param0;
  this.sections = param1;
  this.downloads = param2;
  this.urls = param3;
  this.revocations = param4;
  this.timers = param5;
  this.writes = param6;
  this.body = param7;
  this.focused = param8;
  this.response = param9;
  this.calls = param10;
  this.refuse = param11;
}
function $_mb_103(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGUssEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function $_mb_104(param0) {
  this.val = param0;
}
function $_mb_105(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_105.prototype.$tag = 0;
function $_mb_106(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_106.prototype.$tag = 0;
function $_mb_107(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_107.prototype.$tag = 1;
function $_mb_108(param0, param1) {
  this._0 = param0;
  this._1 = param1;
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
function $_mb_111(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_111.prototype.$tag = 0;
function $_mb_112(param0, param1, param2, param3) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
  this._3 = param3;
}
$_mb_112.prototype.$tag = 1;
function $_mb_113(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_113.prototype.$tag = 2;
function $_mb_114(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
$_mb_114.prototype.$tag = 0;
function $_mb_115(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
$_mb_115.prototype.$tag = 1;
function $_mb_116(param0) {
  this._0 = param0;
}
$_mb_116.prototype.$tag = 0;
function $_mb_117(param0) {
  this._0 = param0;
}
$_mb_117.prototype.$tag = 0;
function $_mb_118(param0) {
  this._0 = param0;
}
$_mb_118.prototype.$tag = 0;
function $_mb_119(param0) {
  this._0 = param0;
}
$_mb_119.prototype.$tag = 0;
function $_mb_120(param0) {
  this._0 = param0;
}
$_mb_120.prototype.$tag = 0;
var $_mb_121 = { method_0: $_mb_122, method_1: $_mb_123 };
var $_mb_124 = { method_0: $_mb_125, method_1: $_mb_126, method_2: $_mb_127, method_3: $_mb_128, method_4: $_mb_129, method_5: $_mb_130 };
function $_mb_131(_e) {
  return $_mb_132[_e.$tag]._0;
}
function $_mb_133(_e) {
  const _f = $_mb_132[_e.$tag]._1;
  return _f(_e);
}
var $_mb_134 = { _0: "", _1: $_mb_135 };
var $_mb_136 = { _0: "moonbitlang/core/builtin.Cancelled.Cancelled", _1: $_mb_131 };
var $_mb_132 = [$_mb_134, $_mb_136];
var $_mb_137 = 0;
var $_mb_138 = 0;
var $_mb_139 = 0;
var $_mb_140 = 0;
var $_mb_141 = 0;
var $_mb_142 = 0;
var _M0FPB4seed = $_mb_5();
const _bind = [];
const _tmp = $_mb_143(new $_mb_1(_bind, 0, 0), undefined);
const _bind$2 = [];
var $_mb_144 = new $_mb_0(0, undefined, _tmp, $_mb_145(new $_mb_1(_bind$2, 0, 0), undefined));
var $_mb_146 = $_mb_144;
var $_mb_147 = 1;
var $_mb_148 = 0;
var $_mb_149 = new $_mb_2(".", 0, 1);
var $_mb_150 = $_mb_83();
var $_mb_151 = $_mb_152($_mb_153("guide-skills.json"));
var $_mb_154 = $_mb_152($_mb_153("coursebook-evidence.json"));
var $_mb_155 = $_mb_152($_mb_153("coursebook.json"));
var $_mb_156 = $_mb_157($_mb_158("Date"), "parse", [$_mb_159($_mb_154, "repository.inspected_at")]) + 1000;
var $_mb_160 = $_mb_153("admin-report.js");
var $_mb_161 = $_mb_156 + 60000;
var $_mb_162 = $_mb_153("admin.js");
var $_mb_163 = $_mb_153("admin.html");
var $_mb_164 = new $_mb_2("-", 0, 1);
var $_mb_165 = 1;
var $_mb_166 = new $_mb_2("private_node", 0, 12);
var $_mb_167 = new $_mb_2("excluded", 0, 8);
var $_mb_168 = { _0: "lunanexa.locale", _1: "en" };
var $_mb_169 = "zh-CN";
var $_mb_170 = "zh-CN";
var $_mb_171 = false;
var $_mb_172 = new $_mb_2("./admin-report.js", 0, 17);
var $_mb_173 = new $_mb_2("./admin.js", 0, 10);
function $_mb_174(self, start, end) {
  return new $_mb_2(self.str, self.start + start | 0, self.start + end | 0);
}
function $_mb_175(acc, input) {
  const _p = (acc >>> 0) + ((Math.imul(input, -1028477379) | 0) >>> 0) | 0;
  return Math.imul(_p << 17 | (_p >>> 15 | 0), 668265263) | 0;
}
function $_mb_176(self, input) {
  self.acc = $_mb_175(self.acc, input);
}
function $_mb_177(self, value) {
  self.acc = (self.acc >>> 0) + (4 >>> 0) | 0;
  $_mb_176(self, value);
}
function $_mb_178(self, start, end) {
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
function $_mb_179(dst, dst_offset, src, src_offset, len) {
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
function $_mb_180(dst, dst_offset, src, src_offset, len) {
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
function $_mb_181(dst, dst_offset, src, src_offset, len) {
  $_mb_179(dst, dst_offset, src, src_offset, len);
}
function $_mb_182(dst, dst_offset, src, src_offset, len) {
  $_mb_180(dst, dst_offset, src, src_offset, len);
}
function $_mb_183(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  $_mb_181(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function $_mb_184(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  $_mb_182(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function $_mb_185(self, obj) {
  $_mb_186(obj, { self: self, method_table: $_mb_124 });
}
function $_mb_187(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp$2;
  if (allocate_len >= 0) {
    let _tmp$3;
    if (len >= 0) {
      let _tmp$4;
      const _p = src.length;
      if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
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
    return $_mb_183(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = $_mb_188(8);
    const _p = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    $_mb_185(_string_builder, allocate_len);
    const _p$2 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    $_mb_185(_string_builder, src_offset);
    const _p$3 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    $_mb_185(_string_builder, dst_offset);
    const _p$4 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    $_mb_185(_string_builder, len);
    const _p$5 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    $_mb_185(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function $_mb_189(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp$2;
  if (allocate_len >= 0) {
    let _tmp$3;
    if (len >= 0) {
      let _tmp$4;
      const _p = src.length;
      if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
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
    const _p = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    $_mb_185(_string_builder, allocate_len);
    const _p$2 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    $_mb_185(_string_builder, src_offset);
    const _p$3 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    $_mb_185(_string_builder, dst_offset);
    const _p$4 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    $_mb_185(_string_builder, len);
    const _p$5 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    $_mb_185(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function $_mb_188(capacity) {
  return capacity >= 0 ? new $_mb_4("") : $panic("capacity must be non-negative");
}
function $_mb_128(self, ch) {
  self.val = `${self.val}${String.fromCodePoint(ch)}`;
}
function $_mb_125(self, str) {
  self.val = `${self.val}${str}`;
}
function $_mb_190(leading, trailing) {
  return (((Math.imul(leading - 55296 | 0, 1024) | 0) + trailing | 0) - 56320 | 0) + 65536 | 0;
}
function $_mb_191(self, start, end) {
  const len = self.end - self.start | 0;
  const str = self.str;
  const base = self.start;
  let lo;
  if (start <= 0) {
    lo = 0;
  } else {
    if (start >= len) {
      lo = len;
    } else {
      let _tmp$2;
      const _p = str.charCodeAt(base + start | 0);
      if (_p >= 56320 && _p <= 57343) {
        const _p$2 = str.charCodeAt((base + start | 0) - 1 | 0);
        _tmp$2 = _p$2 >= 55296 && _p$2 <= 56319;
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
        const _p = str.charCodeAt(base + _e | 0);
        if (_p >= 56320 && _p <= 57343) {
          const _p$2 = str.charCodeAt((base + _e | 0) - 1 | 0);
          _tmp$2 = _p$2 >= 55296 && _p$2 <= 56319;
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
  return lo >= hi ? new $_mb_2(str, base + lo | 0, base + lo | 0) : new $_mb_2(str, base + lo | 0, base + hi | 0);
}
function $_mb_192(self, value) {
  $_mb_177(self, value);
}
function $_mb_193(self, value) {
  $_mb_194(value, self);
}
function $_mb_195(self, value) {
  $_mb_196(value, self);
}
function $_mb_197(seed) {
  return new _M0TPB6Hasher((seed >>> 0) + (374761393 >>> 0) | 0);
}
function $_mb_198(seed$46$opt) {
  let seed;
  if (seed$46$opt === undefined) {
    seed = _M0FPB4seed;
  } else {
    const _Some = seed$46$opt;
    seed = _Some;
  }
  return $_mb_197(seed);
}
function $_mb_199(acc) {
  let acc$2 = acc;
  acc$2 = acc$2 ^ (acc$2 >>> 15 | 0);
  acc$2 = Math.imul(acc$2, -2048144777) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 13 | 0);
  acc$2 = Math.imul(acc$2, -1028477379) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 16 | 0);
  return acc$2;
}
function $_mb_200(acc) {
  return $_mb_199(acc);
}
function $_mb_201(self) {
  return $_mb_200(self.acc);
}
function $_mb_202(self) {
  const h = $_mb_198(undefined);
  $_mb_193(h, self);
  return $_mb_201(h);
}
function $_mb_203(self) {
  const h = $_mb_198(undefined);
  $_mb_195(h, self);
  return $_mb_201(h);
}
function $_mb_129(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: $_mb_124 });
}
function $_mb_130(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: $_mb_124 });
}
function $_mb_204(self, start, end) {
  const len = self.length;
  let lo;
  if (start <= 0) {
    lo = 0;
  } else {
    if (start >= len) {
      lo = len;
    } else {
      let _tmp$2;
      const _p = self.charCodeAt(start);
      if (_p >= 56320 && _p <= 57343) {
        const _p$2 = self.charCodeAt(start - 1 | 0);
        _tmp$2 = _p$2 >= 55296 && _p$2 <= 56319;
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
        const _p = self.charCodeAt(_e);
        if (_p >= 56320 && _p <= 57343) {
          const _p$2 = self.charCodeAt(_e - 1 | 0);
          _tmp$2 = _p$2 >= 55296 && _p$2 <= 56319;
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
  return lo >= hi ? new $_mb_2(self, lo, lo) : new $_mb_2(self, lo, hi);
}
function $_mb_126(self, value, start, len) {
  $_mb_127(self, $_mb_204(value, start, start + len | 0));
}
function $_mb_122(self, logger) {
  logger.method_table.method_0(logger.self, self);
}
function $_mb_186(self, logger) {
  logger.method_table.method_0(logger.self, $_mb_205(self));
}
function $_mb_135(self) {
  const logger = $_mb_188(8);
  $_mb_206(self, { self: logger, method_table: $_mb_124 });
  return logger.val;
}
function $_mb_207(self) {
  const _func = self.f;
  const result = _func();
  const _bind$3 = self.size_hint;
  if (result === undefined) {
    self.size_hint = $_mb_138;
  } else {
    if (_bind$3 === undefined) {
    } else {
      const _Some = _bind$3;
      const _n = _Some;
      self.size_hint = _n > 0 ? _n - 1 | 0 : $_mb_137;
    }
  }
  return result;
}
function _M0MPB4Iter4nextGcE(self) {
  const _func = self.f;
  const result = _func();
  const _bind$3 = self.size_hint;
  if (result === -1) {
    self.size_hint = $_mb_140;
  } else {
    if (_bind$3 === undefined) {
    } else {
      const _Some = _bind$3;
      const _n = _Some;
      self.size_hint = _n > 0 ? _n - 1 | 0 : $_mb_139;
    }
  }
  return result;
}
function $_mb_208(self, radix) {
  return $_mb_6(self, radix);
}
function $_mb_209(f, size_hint) {
  let size_hint$2;
  if (size_hint === undefined) {
    size_hint$2 = undefined;
  } else {
    const _Some = size_hint;
    const _n = _Some;
    size_hint$2 = _n > 0 ? _n : $_mb_141;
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
    size_hint$2 = _n > 0 ? _n : $_mb_142;
  }
  return new _M0TPB4IterGcE(f, size_hint$2);
}
function $_mb_210(length, value) {
  if (length <= 0) {
    return [];
  } else {
    const array = $make_array_len_and_init(length, value(0));
    let _tmp$2 = 1;
    while (true) {
      const i = _tmp$2;
      if (i < length) {
        if (i >>> 0 < array.length) {
          array[i] = value(i);
        } else {
          $oob();
        }
        _tmp$2 = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return array;
  }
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
          return $_mb_190(c1, c2);
        }
      }
      index.val = index.val + 1 | 0;
      return c1;
    } else {
      return -1;
    }
  }, undefined);
}
function $_mb_127(self, str) {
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
      return $_mb_148;
    }
    case 1: {
      return $_mb_223(self, str.str.charCodeAt(str.start));
    }
    default: {
      return pattern_len > (self.end - self.start | 0) ? undefined : $_mb_219(self, str);
    }
  }
}
function $_mb_225(self, str) {
  return $_mb_224(new $_mb_2(self, 0, self.length), str);
}
function $_mb_123(self) {
  return self;
}
function $_mb_226(self, n) {
  if (n < 0) {
    return $panic("negative repeat count");
  } else {
    if (n === 0) {
      return "";
    } else {
      if (n === 1) {
        return self;
      } else {
        const len = self.length;
        const total = Math.imul(len, n) | 0;
        if (len === 0 || (total / n | 0) === len) {
          const buf = $_mb_188(total);
          const str = self;
          let _tmp$2 = 0;
          while (true) {
            const _ = _tmp$2;
            if (_ < n) {
              buf.val = `${buf.val}${str}`;
              _tmp$2 = _ + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          return buf.val;
        } else {
          return $panic("repeat result too large");
        }
      }
    }
  }
}
function $_mb_227(self, pred) {
  const _p = new $_mb_2(self, 0, self.length);
  const _p$2 = _p.str;
  const _p$3 = _p.start;
  const _p$4 = _p.end;
  let _tmp$2 = _p$3;
  let _tmp$3 = 0;
  while (true) {
    const _p$5 = _tmp$2;
    const _p$6 = _tmp$3;
    if (_p$5 < _p$4) {
      let _p$7;
      let _p$8;
      _L: {
        const _p$9 = _p$2.charCodeAt(_p$5);
        if (_p$9 >= 55296 && _p$9 <= 56319 && (_p$5 + 1 | 0) < _p$4) {
          const _p$10 = _p$2.charCodeAt(_p$5 + 1 | 0);
          if (_p$10 >= 56320 && _p$10 <= 57343) {
            const _tmp$4 = _p$5 + 2 | 0;
            const _p$11 = (((Math.imul(_p$9 - 55296 | 0, 1024) | 0) + _p$10 | 0) - 56320 | 0) + 65536 | 0;
            _p$7 = _tmp$4;
            _p$8 = _p$11;
            break _L;
          } else {
            const _tmp$4 = _p$5 + 1 | 0;
            const _p$11 = _p$9;
            _p$7 = _tmp$4;
            _p$8 = _p$11;
            break _L;
          }
        } else {
          const _tmp$4 = _p$5 + 1 | 0;
          const _p$10 = _p$9;
          _p$7 = _tmp$4;
          _p$8 = _p$10;
          break _L;
        }
      }
      if (pred(_p$8)) {
        return _p$6;
      }
      _tmp$2 = _p$7;
      const _p$9 = _p$8;
      _tmp$3 = _p$6 + (_p$9 <= 65535 ? 1 : 2) | 0;
      continue;
    } else {
      return undefined;
    }
  }
}
function $_mb_228(current, len, required) {
  if (required < len) {
    $panic("Array capacity overflow");
  }
  const start = current === 0 ? 8 : current;
  let _tmp$2 = start;
  while (true) {
    const space = _tmp$2;
    if (space < required) {
      const next = Math.imul(space, 2) | 0;
      if (next <= space) {
        return required;
      }
      _tmp$2 = next;
      continue;
    } else {
      return space;
    }
  }
}
function $_mb_229(self) {
  return self.buf.length;
}
function $_mb_230(self) {
  return self.buf.length;
}
function $_mb_231(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = $_mb_187(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function $_mb_232(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = $_mb_189(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function $_mb_233(self, required) {
  const old_cap = $_mb_229(self);
  const new_cap = $_mb_228(old_cap, self.len, required);
  $_mb_231(self, new_cap);
}
function $_mb_234(self, required) {
  const old_cap = $_mb_230(self);
  const new_cap = $_mb_228(old_cap, self.len, required);
  $_mb_232(self, new_cap);
}
function $_mb_235(self, value) {
  if (self.len === self.buf.length) {
    $_mb_233(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function $_mb_236(self, value) {
  if (self.len === self.buf.length) {
    $_mb_234(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function $_mb_237(str, start, end, code) {
  let _tmp$2 = start;
  while (true) {
    const i = _tmp$2;
    if (i < end) {
      if (str.charCodeAt(i) === code) {
        return true;
      }
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function $_mb_238(str, start, end, code) {
  return $_mb_237(str, start, end, code);
}
function $_mb_239(self, code) {
  return $_mb_238(self.str, self.start, self.end, code);
}
function $_mb_240(self, str) {
  const _bind$3 = str.end - str.start | 0;
  switch (_bind$3) {
    case 0: {
      return true;
    }
    case 1: {
      return $_mb_239(self, str.str.charCodeAt(str.start));
    }
    default: {
      const _bind$4 = $_mb_224(self, str);
      return !(_bind$4 === undefined);
    }
  }
}
function $_mb_241(self, str) {
  return $_mb_240(new $_mb_2(self, 0, self.length), str);
}
function $_mb_242(self, f) {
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
function $_mb_243(self) {
  return String.fromCodePoint(self);
}
function $_mb_244(self, sep) {
  const sep_len = sep.end - sep.start | 0;
  if (sep_len === 0) {
    return $_mb_242($_mb_212(self), (c) => {
      const _bind$3 = $_mb_243(c);
      return new $_mb_2(_bind$3, 0, _bind$3.length);
    });
  }
  const remaining = new $_mb_11(self);
  return $_mb_209(() => {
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
        remaining.val = $_mb_174(_view, _end + sep_len | 0, _view.end - _view.start | 0);
        return $_mb_174(_view, 0, _end);
      }
    }
  }, undefined);
}
function $_mb_245(self, sep) {
  return $_mb_244(new $_mb_2(self, 0, self.length), sep);
}
function $_mb_246(self) {
  return self >= 97 && self <= 122;
}
function $_mb_247(self) {
  const _bind$3 = $_mb_227(self, (c) => $_mb_246(c));
  if (_bind$3 === undefined) {
    return self;
  } else {
    const _Some = _bind$3;
    const _idx = _Some;
    const buf = $_mb_188(self.length);
    const head = new $_mb_2(self, 0, _idx);
    $_mb_126(buf, head.str, head.start, _idx);
    const _bind_end = self.length;
    let _tmp$2 = _idx;
    while (true) {
      const _string_index = _tmp$2;
      if (_string_index < _bind_end) {
        let _decoded_next_string_index;
        let _decoded_char;
        _L: {
          const _bind$4 = self.charCodeAt(_string_index);
          if (_bind$4 >= 55296 && _bind$4 <= 56319 && (_string_index + 1 | 0) < _bind_end) {
            const _bind$5 = self.charCodeAt(_string_index + 1 | 0);
            if (_bind$5 >= 56320 && _bind$5 <= 57343) {
              const _tmp$3 = _string_index + 2 | 0;
              const _p = (((Math.imul(_bind$4 - 55296 | 0, 1024) | 0) + _bind$5 | 0) - 56320 | 0) + 65536 | 0;
              _decoded_next_string_index = _tmp$3;
              _decoded_char = _p;
              break _L;
            } else {
              const _tmp$3 = _string_index + 1 | 0;
              const _p = _bind$4;
              _decoded_next_string_index = _tmp$3;
              _decoded_char = _p;
              break _L;
            }
          } else {
            const _tmp$3 = _string_index + 1 | 0;
            const _p = _bind$4;
            _decoded_next_string_index = _tmp$3;
            _decoded_char = _p;
            break _L;
          }
        }
        if ($_mb_246(_decoded_char)) {
          $_mb_128(buf, _decoded_char - 32 | 0);
        } else {
          $_mb_128(buf, _decoded_char);
        }
        _tmp$2 = _decoded_next_string_index;
        continue;
      } else {
        break;
      }
    }
    return buf.val;
  }
}
function $_mb_205(self) {
  return $_mb_208(self, 10);
}
function $_mb_248(len) {
  return new $_mb_12(new Array(len), len);
}
function $_mb_249(self) {
  if (self.$tag === 0) {
    return $panic();
  } else {
    const _Some = self;
    return _Some._0;
  }
}
function $_mb_250(capacity) {
  return (Math.imul(capacity / 16 | 0, 13) | 0) + ((Math.imul(capacity % 16 | 0, 13) | 0) / 16 | 0) | 0;
}
function $_mb_251(self) {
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
function $_mb_252(capacity) {
  const capacity$2 = $_mb_251(capacity);
  const _bind$3 = capacity$2 - 1 | 0;
  const _bind$4 = $_mb_250(capacity$2);
  const _bind$5 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$6 = undefined;
  return new $_mb_13(_bind$5, 0, capacity$2, _bind$3, _bind$4, _bind$6, -1);
}
function $_mb_253(length) {
  if (length <= $_mb_250(1073741824)) {
    let capacity = $_mb_251(length);
    if (length > $_mb_250(capacity)) {
      capacity = Math.imul(capacity, 2) | 0;
    }
    return capacity;
  } else {
    return $panic("Map capacity overflow");
  }
}
function $_mb_254(self, idx, entry) {
  const _bind$3 = self.tail;
  if (_bind$3 === -1) {
    self.head = entry;
  } else {
    const _tmp$2 = self.entries;
    const _p = _bind$3 >>> 0 < _tmp$2.length ? _tmp$2[_bind$3] : $oob();
    let _tmp$3;
    if (_p === undefined) {
      _tmp$3 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$3 = _p$2;
    }
    _tmp$3.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function $_mb_255(self, entry, new_idx) {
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
function $_mb_256(self, idx, entry) {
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
      $_mb_255(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind$3;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        $_mb_255(self, entry$2, idx$2);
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
function $_mb_257(self, outer) {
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
      $_mb_254(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind$3;
      const _curr = _Some;
      if (psl > _curr.psl) {
        $_mb_256(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        $_mb_254(self, idx, outer);
        return undefined;
      } else {
        _tmp$2 = psl + 1 | 0;
        _tmp$3 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function $_mb_258(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = $_mb_250(self.capacity);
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
      $_mb_257(self, _e);
      _tmp$2 = next_in_chain;
      continue;
    }
  }
}
function $_mb_259(self, key, value, hash) {
  let _tmp$2 = 0;
  let _tmp$3 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp$2;
    const idx = _tmp$3;
    const _bind$3 = self.entries[idx];
    if (_bind$3 === undefined) {
      if (self.size >= self.grow_at) {
        $_mb_258(self);
        _tmp$2 = 0;
        _tmp$3 = hash & self.capacity_mask;
        continue;
      }
      const _bind$4 = self.tail;
      const _bind$5 = undefined;
      const entry = new $_mb_14(_bind$4, _bind$5, psl, hash, key, value);
      $_mb_254(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind$3;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          $_mb_258(self);
          _tmp$2 = 0;
          _tmp$3 = hash & self.capacity_mask;
          continue;
        }
        $_mb_256(self, idx, _curr_entry);
        const _bind$4 = self.tail;
        const _bind$5 = undefined;
        const entry = new $_mb_14(_bind$4, _bind$5, psl, hash, key, value);
        $_mb_254(self, idx, entry);
        return undefined;
      }
      _tmp$2 = psl + 1 | 0;
      _tmp$3 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function $_mb_260(self, key, value) {
  $_mb_259(self, key, value, $_mb_261(key));
}
function $_mb_262(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : $_mb_253(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? $_mb_253(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = $_mb_252(capacity$2);
  const _bind$3 = arr.end - arr.start | 0;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const e = arr.buf[arr.start + _ | 0];
      $_mb_260(m, e._0, e._1);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function $_mb_263(self, key) {
  const hash = $_mb_261(key);
  let _tmp$2 = 0;
  let _tmp$3 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp$2;
    const idx = _tmp$3;
    const _bind$3 = self.entries[idx];
    if (_bind$3 === undefined) {
      $panic();
    } else {
      const _Some = _bind$3;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i <= _entry.psl) {
        _tmp$2 = i + 1 | 0;
        _tmp$3 = idx + 1 & self.capacity_mask;
        continue;
      } else {
        $panic();
      }
    }
    continue;
  }
}
function $_mb_261(self) {
  let acc = (_M0FPB4seed >>> 0) + (374761393 >>> 0) | 0;
  const _bind$3 = self.length;
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < _bind$3) {
      acc = (acc >>> 0) + (4 >>> 0) | 0;
      const v = self.charCodeAt(i);
      acc = $_mb_175(acc, v);
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return $_mb_200(acc);
}
function $_mb_264(self, hasher) {
  $_mb_192(hasher, self);
}
function $_mb_265(self, value) {
  const _bind$3 = self.len;
  const _bind$4 = self.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const v = _bind$4[_];
      if (v === value) {
        return true;
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      return false;
    }
  }
}
function $_mb_266(self) {
  if (self.len !== 0) {
    const _buf = self.buf;
    const _head = self.head;
    const _len = self.len;
    const cap = _buf.length;
    const head_len = cap - _head | 0;
    if (head_len >= _len) {
      const _tmp$2 = $_mb_178(_buf, _head, _head + _len | 0);
      const _bind$3 = [];
      return { _0: _tmp$2, _1: new $_mb_3(_bind$3, 0, 0) };
    } else {
      return { _0: $_mb_178(_buf, _head, cap), _1: $_mb_178(_buf, 0, _len - head_len | 0) };
    }
  } else {
    const _bind$3 = [];
    const _tmp$2 = new $_mb_3(_bind$3, 0, 0);
    const _bind$4 = [];
    return { _0: _tmp$2, _1: new $_mb_3(_bind$4, 0, 0) };
  }
}
function $_mb_267(self, allocate_len, dst_offset) {
  if (self.len !== 0) {
    const _bind$3 = $_mb_266(self);
    const _front = _bind$3._0;
    const _back = _bind$3._1;
    const dst = $_mb_187(self.buf, allocate_len, _front.end - _front.start | 0, _front.start, dst_offset);
    $_mb_181(dst, dst_offset + (_front.end - _front.start | 0) | 0, self.buf, _back.start, _back.end - _back.start | 0);
    return dst;
  } else {
    return new Array(allocate_len);
  }
}
function $_mb_143(arr, capacity) {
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
  return new $_mb_15(buf, len, 0);
}
function $_mb_268(self) {
  const _p = self.buf;
  const old_cap = _p.length;
  const new_cap = old_cap === 0 ? 8 : Math.imul(old_cap, 2) | 0;
  const new_buf = $_mb_267(self, new_cap, 0);
  self.head = 0;
  self.buf = new_buf;
}
function $_mb_269(self, value) {
  const _tmp$2 = self.len;
  const _p = self.buf;
  if (_tmp$2 === _p.length) {
    $_mb_268(self);
  }
  const _p$2 = self.buf;
  const cap = _p$2.length;
  const _p$3 = self.head + self.len | 0;
  const write_idx = _p$3 >= cap ? _p$3 - cap | 0 : _p$3;
  const _tmp$3 = self.buf;
  if (write_idx >>> 0 < _tmp$3.length) {
    _tmp$3[write_idx] = value;
  } else {
    $oob();
  }
  self.len = self.len + 1 | 0;
}
function $_mb_270(self) {
  if (self.len > 0) {
    const _tmp$2 = self.buf;
    const _tmp$3 = self.head;
    const value = _tmp$3 >>> 0 < _tmp$2.length ? _tmp$2[_tmp$3] : $oob();
    const _p = self.head + 1 | 0;
    const _p$2 = self.buf;
    const _p$3 = _p$2.length;
    self.head = _p >= _p$3 ? _p - _p$3 | 0 : _p;
    self.len = self.len - 1 | 0;
    return value;
  } else {
    return undefined;
  }
}
function $_mb_271(capacity) {
  return (Math.imul(capacity / 16 | 0, 13) | 0) + ((Math.imul(capacity % 16 | 0, 13) | 0) / 16 | 0) | 0;
}
function $_mb_272(capacity) {
  const capacity$2 = $_mb_251(capacity);
  const _bind$3 = capacity$2 - 1 | 0;
  const _bind$4 = $_mb_271(capacity$2);
  const _bind$5 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$6 = undefined;
  return new $_mb_16(_bind$5, 0, capacity$2, _bind$3, _bind$4, _bind$6, -1);
}
function $_mb_273(length) {
  if (length <= $_mb_271(1073741824)) {
    let capacity = $_mb_251(length);
    if (length > $_mb_271(capacity)) {
      capacity = Math.imul(capacity, 2) | 0;
    }
    return capacity;
  } else {
    return $panic("Set capacity overflow");
  }
}
function $_mb_274(self, idx, entry) {
  const _bind$3 = self.tail;
  if (_bind$3 === -1) {
    self.head = entry;
  } else {
    const _tmp$2 = self.entries;
    const _p = _bind$3 >>> 0 < _tmp$2.length ? _tmp$2[_bind$3] : $oob();
    let _tmp$3;
    if (_p === undefined) {
      _tmp$3 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$3 = _p$2;
    }
    _tmp$3.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function $_mb_275(self, entry, new_idx) {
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
function $_mb_276(self, idx, entry) {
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
      $_mb_275(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind$3;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        $_mb_275(self, entry$2, idx$2);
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
function $_mb_277(self, outer) {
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
      $_mb_274(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind$3;
      const _curr = _Some;
      if (psl > _curr.psl) {
        $_mb_276(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        $_mb_274(self, idx, outer);
        return undefined;
      } else {
        _tmp$2 = psl + 1 | 0;
        _tmp$3 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function $_mb_278(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = $_mb_271(self.capacity);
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
      $_mb_277(self, _e);
      _tmp$2 = next_in_chain;
      continue;
    }
  }
}
function $_mb_279(self, key, hash) {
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
          $_mb_278(self);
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
          const _p = _curr_entry.key;
          _tmp$4 = _p.coro_id === key.coro_id;
        } else {
          _tmp$4 = false;
        }
        if (_tmp$4) {
          return undefined;
        }
        if (psl$2 > _curr_entry.psl) {
          if (self.size >= self.grow_at) {
            $_mb_278(self);
            _tmp$2 = 0;
            _tmp$3 = hash & self.capacity_mask;
            continue;
          }
          $_mb_276(self, idx$2, _curr_entry);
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
  const entry = new $_mb_17(_bind$3, _bind$4, psl, hash, key);
  $_mb_274(self, idx, entry);
}
function $_mb_280(self, key, hash) {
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
          $_mb_278(self);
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
          const _p = _curr_entry.key;
          _tmp$4 = _p.coro_id === key.coro_id;
        } else {
          _tmp$4 = false;
        }
        if (_tmp$4) {
          return undefined;
        }
        if (psl$2 > _curr_entry.psl) {
          if (self.size >= self.grow_at) {
            $_mb_278(self);
            _tmp$2 = 0;
            _tmp$3 = hash & self.capacity_mask;
            continue;
          }
          $_mb_276(self, idx$2, _curr_entry);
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
  const entry = new $_mb_18(_bind$3, _bind$4, psl, hash, key);
  $_mb_274(self, idx, entry);
}
function $_mb_281(self, key) {
  $_mb_279(self, key, $_mb_202(key));
}
function $_mb_282(self, key) {
  $_mb_280(self, key, $_mb_203(key));
}
function $_mb_145(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : $_mb_273(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? $_mb_273(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = $_mb_272(capacity$2);
  const _bind$3 = arr.end - arr.start | 0;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const e = arr.buf[arr.start + _ | 0];
      $_mb_281(m, e);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function $_mb_283(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : $_mb_273(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? $_mb_273(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = $_mb_272(capacity$2);
  const _bind$3 = arr.end - arr.start | 0;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const e = arr.buf[arr.start + _ | 0];
      $_mb_282(m, e);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function $_mb_284(self, entry) {
  const _bind$3 = entry.prev;
  if (_bind$3 === -1) {
    self.head = entry.next;
  } else {
    const _tmp$2 = self.entries;
    const _p = _bind$3 >>> 0 < _tmp$2.length ? _tmp$2[_bind$3] : $oob();
    let _tmp$3;
    if (_p === undefined) {
      _tmp$3 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$3 = _p$2;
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
function $_mb_285(self, idx) {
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
          $_mb_275(self, _x, cur);
          _tmp$2 = next;
          continue;
        }
      }
    }
    self.entries[cur] = undefined;
    return;
  }
}
function $_mb_286(self, key) {
  const hash = $_mb_203(key);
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
        const _p = _entry.key;
        _tmp$4 = _p.coro_id === key.coro_id;
      } else {
        _tmp$4 = false;
      }
      if (_tmp$4) {
        $_mb_284(self, _entry);
        $_mb_285(self, idx);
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
function $_mb_287(self) {
  const curr_entry = new $_mb_19(self.head);
  const len = self.size;
  const remaining = new _M0TPB8MutLocalGiE(len);
  return $_mb_209(() => {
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
function $_mb_194(self, hasher) {
  $_mb_264(self.coro_id, hasher);
}
function $_mb_288() {
  const _p = $_mb_146.curr_coro;
  if (_p === undefined) {
    return $panic();
  } else {
    const _p$2 = _p;
    return _p$2;
  }
}
function $_mb_289() {
  const _p = $_mb_146.run_later;
  return !(_p.len === 0);
}
function $_mb_290() {
  const _p = $_mb_146.run_later;
  const n = _p.len;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < n) {
      const _bind$3 = $_mb_270($_mb_146.run_later);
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
          _coro.state = $_mb_26;
          const last_coro = $_mb_146.curr_coro;
          $_mb_146.curr_coro = _coro;
          if (_coro.cancelled && !_coro.shielded) {
            _cont(1);
          } else {
            _cont(0);
          }
          $_mb_146.curr_coro = last_coro;
        }
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function $_mb_196(self, hasher) {
  $_mb_264(self.coro_id, hasher);
}
function $_mb_291(self) {
  if (!self.ready) {
    const _bind$3 = self.state;
    if (_bind$3.$tag === 4) {
      self.ready = true;
      $_mb_269($_mb_146.run_later, self);
      return;
    } else {
      return;
    }
  } else {
    return;
  }
}
function $_mb_292(self) {
  self.cancelled = true;
  if (!self.shielded) {
    $_mb_291(self);
    return;
  } else {
    return;
  }
}
function $_mb_293(_cont) {
  const _bind$3 = $_mb_146.curr_coro;
  if (_bind$3 === undefined) {
    return $panic();
  } else {
    const _Some = _bind$3;
    const _coro = _Some;
    if (_coro.cancelled && !_coro.shielded) {
      return $_mb_147;
    }
    const _bind$4 = _coro.state;
    if (_bind$4.$tag === 3) {
      _coro.state = new $_mb_27(_cont);
    } else {
      $panic();
    }
    return undefined;
  }
}
function $_mb_294(_state) {
  const _State_0 = _state;
  const _cont_param = _State_0._0;
  if (_cont_param === 0) {
    return new $_mb_29(undefined);
  } else {
    return new $_mb_28($_mb_31);
  }
}
function $_mb_295(_cont, _err_cont) {
  const _bind$3 = $_mb_293((_cont_param) => {
    let _err;
    _L: {
      const _bind$4 = $_mb_294(new $_mb_33(_cont_param));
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
    return new $_mb_29(-1);
  } else {
    const _Some = _bind$3;
    const _payload = _Some;
    return $_mb_294(new $_mb_33(_payload));
  }
}
function $_mb_296(_state) {
  let _tmp$2 = _state;
  _L: while (true) {
    const _state$2 = _tmp$2;
    switch (_state$2.$tag) {
      case 0: {
        const _State_0 = _state$2;
        const coro = _State_0._1;
        const _it = $_mb_287(coro.downstream);
        while (true) {
          const _bind$3 = $_mb_207(_it);
          if (_bind$3 === undefined) {
            break;
          } else {
            const _Some = _bind$3;
            const _coro = _Some;
            $_mb_291(_coro);
            continue;
          }
        }
        return $_mb_286($_mb_146.all_coros, coro);
      }
      case 1: {
        const _$42$try$47$98 = _state$2;
        const coro$2 = _$42$try$47$98._1;
        const _try_err = _$42$try$47$98._0;
        coro$2.state = new $_mb_22(_try_err);
        _tmp$2 = new $_mb_34(undefined, coro$2);
        continue _L;
      }
      case 2: {
        const _State_2 = _state$2;
        const coro$3 = _State_2._1;
        const _bind$3 = coro$3.state;
        if (_bind$3.$tag === 3) {
          coro$3.state = $_mb_21;
          _tmp$2 = new $_mb_34(undefined, coro$3);
          continue _L;
        } else {
          _tmp$2 = new $_mb_34(undefined, coro$3);
          continue _L;
        }
      }
      default: {
        const _$42$cancellation_handler$47$101 = _state$2;
        const coro$4 = _$42$cancellation_handler$47$101._1;
        const _err = _$42$cancellation_handler$47$101._0;
        if (_err.$tag === 1) {
          coro$4.state = $_mb_24;
          _tmp$2 = new $_mb_36(undefined, coro$4);
          continue _L;
        } else {
          _tmp$2 = new $_mb_35(_err, coro$4);
          continue _L;
        }
      }
    }
  }
}
function $_mb_297(f, loc) {
  $_mb_146.coro_id = $_mb_146.coro_id + 1 | 0;
  const _bind$3 = $_mb_26;
  const _bind$4 = [];
  const _bind$5 = $_mb_283(new $_mb_3(_bind$4, 0, 0), undefined);
  const _bind$6 = $_mb_146.coro_id;
  const coro = new $_mb_38(_bind$6, _bind$3, false, false, true, _bind$5, loc);
  const run = (_discard_) => {
    let _err;
    _L: {
      _L$2: {
        const _bind$7 = f((_cont_param) => {
          const _bind$8 = $_mb_296(new $_mb_36(_cont_param, coro));
          if (_bind$8 === -1) {
            return;
          } else {
            return;
          }
        }, (_cont_param) => {
          const _bind$8 = $_mb_296(new $_mb_37(_cont_param, coro));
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
          $_mb_296(new $_mb_36(_payload, coro));
        }
        break _L;
      }
      $_mb_296(new $_mb_37(_err, coro));
    }
  };
  coro.state = new $_mb_27(run);
  $_mb_269($_mb_146.run_later, coro);
  $_mb_282($_mb_146.all_coros, coro);
  return coro;
}
function $_mb_298(_state) {
  let _tmp$2 = _state;
  _L: while (true) {
    const _state$2 = _tmp$2;
    switch (_state$2.$tag) {
      case 0: {
        const _$42$cancellation_handler$47$167 = _state$2;
        const _err = _$42$cancellation_handler$47$167._0;
        if (_err.$tag === 1) {
          return new $_mb_40($panic());
        } else {
          return new $_mb_39(_err);
        }
      }
      case 1: {
        const _$42$defer_try$47$162 = _state$2;
        const _defer = _$42$defer_try$47$162._1;
        const _err$2 = _$42$defer_try$47$162._0;
        _defer();
        _tmp$2 = new $_mb_41(_err$2);
        continue _L;
      }
      default: {
        const _State_2 = _state$2;
        const _defer$2 = _State_2._1;
        const _cont_param = _State_2._0;
        _defer$2();
        return new $_mb_40(_cont_param);
      }
    }
  }
}
function $_mb_299(f, _cont, _err_cont) {
  const _bind$3 = $_mb_146.curr_coro;
  if (_bind$3 === undefined) {
    return new $_mb_40($panic());
  } else {
    const _Some = _bind$3;
    const _coro = _Some;
    if (_coro.shielded) {
      let _err;
      _L: {
        const _bind$4 = f(_cont, (_cont_param) => {
          let _err$2;
          _L$2: {
            const _bind$5 = $_mb_298(new $_mb_41(_cont_param));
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
          return new $_mb_40(-1);
        } else {
          const _Some$2 = _bind$5;
          const _payload = _Some$2;
          return new $_mb_40(_payload);
        }
      }
      return $_mb_298(new $_mb_41(_err));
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
            const _bind$5 = $_mb_298(new $_mb_43(_cont_param, _defer));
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
            const _bind$5 = $_mb_298(new $_mb_42(_cont_param, _defer));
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
          return new $_mb_40(-1);
        } else {
          const _Some$2 = _bind$5;
          const _payload = _Some$2;
          return $_mb_298(new $_mb_43(_payload, _defer));
        }
      }
      return $_mb_298(new $_mb_42(_err, _defer));
    }
  }
}
function $_mb_300(_state) {
  if (_state.$tag === 0) {
    const _$42$cancellation_handler$47$176 = _state;
    const _err = _$42$cancellation_handler$47$176._0;
    if (_err.$tag === 1) {
      return new $_mb_45(new $_mb_48(-1));
    } else {
      return new $_mb_44(_err);
    }
  } else {
    const _State_1 = _state;
    const _cont_param = _State_1._0;
    return new $_mb_45(new $_mb_48(_cont_param));
  }
}
function $_mb_301(f, _cont, _err_cont) {
  let _err;
  _L: {
    const _bind$3 = f((_cont_param) => {
      let _err$2;
      _L$2: {
        const _bind$4 = $_mb_300(new $_mb_50(_cont_param));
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
        const _bind$4 = $_mb_300(new $_mb_49(_cont_param));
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
      return new $_mb_45($_mb_47);
    } else {
      const _Some = _bind$4;
      const _payload = _Some;
      return $_mb_300(new $_mb_50(_payload));
    }
  }
  return $_mb_300(new $_mb_49(_err));
}
function $_mb_302() {
  const _p = $_mb_146.all_coros;
  if (!(_p.size === 0)) {
    $_mb_290();
    if ($_mb_289()) {
      $_mb_51(0, $_mb_302);
      return;
    } else {
      return;
    }
  } else {
    return;
  }
}
function $_mb_303(duration, f) {
  return $_mb_51(duration, () => {
    f();
    $_mb_302();
  });
}
function $_mb_304(_state) {
  if (_state.$tag === 0) {
    const _$42$defer_try$47$10 = _state;
    const _defer = _$42$defer_try$47$10._1;
    const _err = _$42$defer_try$47$10._0;
    _defer();
    return new $_mb_28(_err);
  } else {
    const _State_1 = _state;
    const _defer = _State_1._1;
    const _cont_param = _State_1._0;
    _defer();
    return new $_mb_29(_cont_param);
  }
}
function $_mb_305(duration, _cont, _err_cont) {
  const coro = $_mb_288();
  const timer = $_mb_303(duration, () => {
    $_mb_291(coro);
  });
  const _defer = () => {
    $_mb_52(timer);
  };
  let _err;
  _L: {
    const _bind$3 = $_mb_295((_cont_param) => {
      let _err$2;
      _L$2: {
        const _bind$4 = $_mb_304(new $_mb_54(_cont_param, _defer));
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
        const _bind$4 = $_mb_304(new $_mb_53(_cont_param, _defer));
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
    if (_bind$4 === -1) {
      return new $_mb_29(-1);
    } else {
      const _Some = _bind$4;
      const _payload = _Some;
      return $_mb_304(new $_mb_54(_payload, _defer));
    }
  }
  return $_mb_304(new $_mb_53(_err, _defer));
}
function $_mb_306(_state) {
  let _tmp$2 = _state;
  _L: while (true) {
    const _state$2 = _tmp$2;
    switch (_state$2.$tag) {
      case 0: {
        const _$42$defer_try$47$94 = _state$2;
        const _defer = _$42$defer_try$47$94._1;
        const _err = _$42$defer_try$47$94._0;
        _defer();
        return new $_mb_57(_err);
      }
      case 1: {
        const _State_1 = _state$2;
        const _defer$2 = _State_1._2;
        const waiter = _State_1._1;
        const _bind$3 = waiter.err;
        let _defer_result;
        if (_bind$3 === undefined) {
          const _p = waiter.ret;
          if (_p === undefined) {
            _defer_result = $panic();
          } else {
            const _p$2 = _p;
            _defer_result = _p$2;
          }
        } else {
          const _Some = _bind$3;
          const _err$2 = _Some;
          _tmp$2 = new $_mb_59(_err$2, _defer$2);
          continue _L;
        }
        _defer$2();
        return new $_mb_58(_defer_result);
      }
      default: {
        const _$42$defer_try$47$95 = _state$2;
        const _defer$3 = _$42$defer_try$47$95._2;
        const controller = _$42$defer_try$47$95._1;
        const _err$2 = _$42$defer_try$47$95._0;
        $_mb_55(controller);
        _tmp$2 = new $_mb_59(_err$2, _defer$3);
        continue _L;
      }
    }
  }
}
function $_mb_307(_state) {
  let _tmp$2 = _state;
  _L: while (true) {
    const _state$2 = _tmp$2;
    switch (_state$2.$tag) {
      case 0: {
        const _$42$defer_try$47$94 = _state$2;
        const _defer = _$42$defer_try$47$94._1;
        const _err = _$42$defer_try$47$94._0;
        _defer();
        return new $_mb_62(_err);
      }
      case 1: {
        const _State_1 = _state$2;
        const _defer$2 = _State_1._2;
        const waiter = _State_1._1;
        const _bind$3 = waiter.err;
        let _defer_result;
        if (_bind$3 === undefined) {
          _defer_result = $_mb_249(waiter.ret);
        } else {
          const _Some = _bind$3;
          const _err$2 = _Some;
          _tmp$2 = new $_mb_64(_err$2, _defer$2);
          continue _L;
        }
        _defer$2();
        return new $_mb_63(new $_mb_69(_defer_result));
      }
      default: {
        const _$42$defer_try$47$95 = _state$2;
        const _defer$3 = _$42$defer_try$47$95._2;
        const controller = _$42$defer_try$47$95._1;
        const _err$2 = _$42$defer_try$47$95._0;
        $_mb_55(controller);
        _tmp$2 = new $_mb_64(_err$2, _defer$3);
        continue _L;
      }
    }
  }
}
function $_mb_308(promise, abort_controller, _cont, _err_cont) {
  const waiter = new $_mb_70($_mb_288(), undefined, undefined);
  const resolve = (value) => {
    waiter.ret = value;
    const _bind$3 = waiter.coro;
    if (_bind$3 === undefined) {
      return;
    } else {
      const _Some = _bind$3;
      const _coro = _Some;
      $_mb_291(_coro);
      $_mb_302();
      return;
    }
  };
  const reject = (err) => {
    waiter.err = new $_mb_32(err);
    const _bind$3 = waiter.coro;
    if (_bind$3 === undefined) {
      return;
    } else {
      const _Some = _bind$3;
      const _coro = _Some;
      $_mb_291(_coro);
      $_mb_302();
      return;
    }
  };
  $_mb_56(promise, resolve, reject);
  const _defer = () => {
    waiter.coro = undefined;
  };
  if (abort_controller.$tag === 1) {
    const _Some = abort_controller;
    const _controller = _Some._0;
    let _err;
    _L: {
      const _bind$3 = $_mb_295((_cont_param) => {
        let _err$2;
        _L$2: {
          const _bind$4 = $_mb_306(new $_mb_60(_cont_param, waiter, _defer));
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
            const _Some$2 = _bind$5;
            const _payload = _Some$2;
            _cont(_payload);
            return;
          }
        }
        _err_cont(_err$2);
      }, (_cont_param) => {
        let _err$2;
        _L$2: {
          const _bind$4 = $_mb_306(new $_mb_61(_cont_param, _controller, _defer));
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
            const _Some$2 = _bind$5;
            const _payload = _Some$2;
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
      if (_bind$4 === -1) {
        return new $_mb_58(undefined);
      } else {
        const _Some$2 = _bind$4;
        const _payload = _Some$2;
        return $_mb_306(new $_mb_60(_payload, waiter, _defer));
      }
    }
    return $_mb_306(new $_mb_61(_err, _controller, _defer));
  } else {
    let _err;
    _L: {
      const _bind$3 = $_mb_299((_cont$2, _err_cont$2) => $_mb_295(_cont$2, _err_cont$2), (_cont_param) => {
        let _err$2;
        _L$2: {
          const _bind$4 = $_mb_306(new $_mb_60(_cont_param, waiter, _defer));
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
          const _bind$4 = $_mb_306(new $_mb_59(_cont_param, _defer));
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
        return new $_mb_58(undefined);
      } else {
        const _Some = _bind$4;
        const _payload = _Some;
        return $_mb_306(new $_mb_60(_payload, waiter, _defer));
      }
    }
    return $_mb_306(new $_mb_59(_err, _defer));
  }
}
function $_mb_309(promise, abort_controller, _cont, _err_cont) {
  const waiter = new $_mb_71($_mb_288(), $_mb_68, undefined);
  const resolve = (value) => {
    waiter.ret = new $_mb_69(value);
    const _bind$3 = waiter.coro;
    if (_bind$3 === undefined) {
      return;
    } else {
      const _Some = _bind$3;
      const _coro = _Some;
      $_mb_291(_coro);
      $_mb_302();
      return;
    }
  };
  const reject = (err) => {
    waiter.err = new $_mb_32(err);
    const _bind$3 = waiter.coro;
    if (_bind$3 === undefined) {
      return;
    } else {
      const _Some = _bind$3;
      const _coro = _Some;
      $_mb_291(_coro);
      $_mb_302();
      return;
    }
  };
  $_mb_56(promise, resolve, reject);
  const _defer = () => {
    waiter.coro = undefined;
  };
  if (abort_controller.$tag === 1) {
    const _Some = abort_controller;
    const _controller = _Some._0;
    let _err;
    _L: {
      const _bind$3 = $_mb_295((_cont_param) => {
        let _err$2;
        _L$2: {
          const _bind$4 = $_mb_307(new $_mb_65(_cont_param, waiter, _defer));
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
          const _bind$4 = $_mb_307(new $_mb_66(_cont_param, _controller, _defer));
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
        return new $_mb_63($_mb_68);
      } else {
        const _Some$2 = _bind$4;
        const _payload = _Some$2;
        return $_mb_307(new $_mb_65(_payload, waiter, _defer));
      }
    }
    return $_mb_307(new $_mb_66(_err, _controller, _defer));
  } else {
    let _err;
    _L: {
      const _bind$3 = $_mb_299((_cont$2, _err_cont$2) => $_mb_295(_cont$2, _err_cont$2), (_cont_param) => {
        let _err$2;
        _L$2: {
          const _bind$4 = $_mb_307(new $_mb_65(_cont_param, waiter, _defer));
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
          const _bind$4 = $_mb_307(new $_mb_64(_cont_param, _defer));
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
        return new $_mb_63($_mb_68);
      } else {
        const _Some = _bind$4;
        const _payload = _Some;
        return $_mb_307(new $_mb_65(_payload, waiter, _defer));
      }
    }
    return $_mb_307(new $_mb_64(_err, _defer));
  }
}
function $_mb_310(_state) {
  let _tmp$2 = _state;
  _L: while (true) {
    const _state$2 = _tmp$2;
    switch (_state$2.$tag) {
      case 0: {
        const _$42$defer_try$47$148 = _state$2;
        const _defer = _$42$defer_try$47$148._1;
        const _err = _$42$defer_try$47$148._0;
        _defer();
        return new $_mb_39(_err);
      }
      case 1: {
        const _State_1 = _state$2;
        const _defer$2 = _State_1._1;
        const _cont_param = _State_1._0;
        _defer$2();
        return new $_mb_40(_cont_param);
      }
      case 2: {
        const _$42$try$47$153 = _state$2;
        const _defer$3 = _$42$try$47$153._2;
        const reject = _$42$try$47$153._1;
        const _try_err = _$42$try$47$153._0;
        if (_try_err.$tag === 1) {
          _tmp$2 = new $_mb_77(_try_err, _defer$3);
          continue _L;
        } else {
          _tmp$2 = new $_mb_78(reject($_mb_133(_try_err)), _defer$3);
          continue _L;
        }
      }
      default: {
        const _State_3 = _state$2;
        const _defer$4 = _State_3._3;
        const reject$2 = _State_3._2;
        const resolve = _State_3._1;
        const _cont_param$2 = _State_3._0;
        if (_cont_param$2 === -1) {
          _tmp$2 = new $_mb_78(reject$2($_mb_75()), _defer$4);
          continue _L;
        } else {
          const _Some = _cont_param$2;
          const _ret = _Some;
          _tmp$2 = new $_mb_78(resolve(_ret), _defer$4);
          continue _L;
        }
      }
    }
  }
}
function $_mb_311(f, abort_signal) {
  const promise = $_mb_76((resolve, reject) => {
    $_mb_297((_cont, _err_cont) => {
      const coro = $_mb_288();
      const abort_handler = () => {
        $_mb_292(coro);
      };
      if (abort_signal.$tag === 1) {
        const _Some = abort_signal;
        const _signal = _Some._0;
        $_mb_73(_signal, abort_handler);
      }
      const _defer = () => {
        if (abort_signal.$tag === 1) {
          const _Some = abort_signal;
          const _signal = _Some._0;
          $_mb_74(_signal, abort_handler);
          return;
        } else {
          return;
        }
      };
      if (abort_signal.$tag === 1) {
        const _Some = abort_signal;
        const _signal = _Some._0;
        if ($_mb_72(_signal)) {
          $_mb_292(coro);
        }
      }
      let _err;
      _L: {
        const _bind$3 = $_mb_301(f, (_cont_param) => {
          let _err$2;
          _L$2: {
            const _bind$4 = $_mb_310(new $_mb_80(_cont_param, resolve, reject, _defer));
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
            const _bind$4 = $_mb_310(new $_mb_79(_cont_param, reject, _defer));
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
          return $_mb_310(new $_mb_80(_payload, resolve, reject, _defer));
        } else {
          return new $_mb_40(-1);
        }
      }
      return $_mb_310(new $_mb_79(_err, reject, _defer));
    }, "src/js_async/js_async.mbt:215:13-239:7@moonbitlang/async");
  });
  $_mb_302();
  return promise;
}
function $_mb_206(self, logger) {
  const _JsError = self;
  const _value = _JsError._0;
  logger.method_table.method_4(logger.self, { self: $_mb_81(_value), method_table: $_mb_121 });
}
function $_mb_312(self, key) {
  return $_mb_84(self, key);
}
function $_mb_313(self, key) {
  return $_mb_84(self, key);
}
function $_mb_314(self, key) {
  return $_mb_84(self, key);
}
function $_mb_315(self, index) {
  return $_mb_84(self, index);
}
function $_mb_316(self, key, value) {
  $_mb_85(self, key, value);
}
function $_mb_317(self, key, value) {
  $_mb_85(self, key, value);
}
function $_mb_318(self, key, value) {
  $_mb_85(self, key, value);
}
function $_mb_319(self, key, value) {
  $_mb_85(self, key, value);
}
function $_mb_320(self, args) {
  return $_mb_86(self, args);
}
function $_mb_321(self, args) {
  return $_mb_86(self, args);
}
function $_mb_322(self, key, args) {
  return $_mb_87(self, key, args);
}
function $_mb_323(self, key, args) {
  return $_mb_87(self, key, args);
}
function $_mb_324(self, key, args) {
  return $_mb_87(self, key, args);
}
function $_mb_157(self, key, args) {
  return $_mb_87(self, key, args);
}
function $_mb_325(self, args) {
  return $_mb_88(self, args);
}
function $_mb_326(self, key, value) {
  $_mb_85(self, key, value);
}
function $_mb_327(target, key) {
  return $_mb_314(target, key);
}
function $_mb_328(target, key) {
  return $_mb_312(target, key);
}
function $_mb_329(target, key) {
  return $_mb_313(target, key);
}
function $_mb_330(v) {
  return !$_mb_90(v) && !$_mb_91(v);
}
function $_mb_331(target, name, args) {
  return $_mb_323(target, name, args);
}
function $_mb_332(target, name, args) {
  $_mb_331(target, name, args);
}
function $_mb_158(name) {
  return $_mb_327($_mb_150, name);
}
function $_mb_333(_tmp$2, _tmp$3) {
  return readFileSync$2628(_tmp$2, _tmp$3);
}
function $_mb_334(_tmp$2) {
  return dirname$2630(_tmp$2);
}
function $_mb_335(_tmp$2) {
  return createContext$2632(_tmp$2);
}
function $_mb_336(_tmp$2, _tmp$3) {
  return runInContext$2635(_tmp$2, _tmp$3);
}
function $_mb_337(_tmp$2, _tmp$3) {
  return test$2638(_tmp$2, _tmp$3);
}
function $_mb_338(_tmp$2, _tmp$3) {
  return test$2638(_tmp$2, _tmp$3);
}
function $_mb_339(_tmp$2, _tmp$3) {
  return deepStrictEqual$2643(_tmp$2, _tmp$3);
}
function $_mb_340(_tmp$2) {
  return throws$2645(_tmp$2);
}
function $_mb_341(_tmp$2) {
  return createRequire$2647(_tmp$2);
}
function $_mb_159(item, path) {
  let node = item;
  const _it = $_mb_245(path, $_mb_149);
  while (true) {
    const _bind$3 = $_mb_207(_it);
    if (_bind$3 === undefined) {
      break;
    } else {
      const _Some = _bind$3;
      const _key = _Some;
      node = $_mb_327(node, $_mb_211(_key));
      continue;
    }
  }
  return node;
}
function $_mb_342(path) {
  const load = $_mb_341($_mb_315($_mb_159($_mb_158("process"), "argv"), 1));
  return $_mb_321(load, [path]);
}
function $_mb_343(options) {
  const api = $_mb_342("./guide-diagnostics.mjs");
  return $_mb_331(api, "buildGuideDiagnostics", [options]);
}
function $_mb_153(file) {
  const root = $_mb_334($_mb_315($_mb_159($_mb_158("process"), "argv"), 1));
  return $_mb_333(`${root}/${file}`, "utf8");
}
function $_mb_344(item) {
  return item;
}
function $_mb_345(item) {
  return item;
}
function $_mb_346(item) {
  return item;
}
function $_mb_347(item) {
  return item;
}
function $_mb_348(item) {
  return item;
}
function $_mb_152(s) {
  return $_mb_331($_mb_158("JSON"), "parse", [$_mb_344(s)]);
}
function $_mb_349(item) {
  return $_mb_324($_mb_158("JSON"), "stringify", [item]);
}
function $_mb_350(entries) {
  const result = $_mb_89();
  const _bind$3 = entries.len;
  const _bind$4 = entries.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const _foreach_element = _bind$4[_];
      const _key = _foreach_element._0;
      const _value = _foreach_element._1;
      $_mb_326(result, _key, _value);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return result;
}
function $_mb_351(actual, expected) {
  $_mb_339($_mb_344(actual), $_mb_344(expected));
}
function $_mb_352(actual, expected) {
  $_mb_339($_mb_347(actual), $_mb_347(expected));
}
function $_mb_353(actual, expected) {
  $_mb_339($_mb_348(actual), $_mb_348(expected));
}
function $_mb_354(actual, expected) {
  $_mb_339($_mb_345(actual), $_mb_345(expected));
}
function $_mb_355(actual, expected) {
  $_mb_339($_mb_348(actual), $_mb_344(expected));
}
function $_mb_356(actual, expected) {
  $_mb_339($_mb_344(actual), $_mb_348(expected));
}
function $_mb_357(actual, expected) {
  $_mb_339($_mb_348(actual), $_mb_345(expected));
}
function $_mb_358(actual, expected) {
  $_mb_339($_mb_348(actual), $_mb_346(expected));
}
function $_mb_359(actual, expected) {
  $_mb_339($_mb_348(actual), $_mb_347(expected));
}
function $_mb_360(actual, part) {
  $_mb_352($_mb_241(actual, new $_mb_2(part, 0, part.length)), true);
}
function $_mb_361(overrides) {
  const snapshots = $_mb_152("{\"health\":{\"ok\":true,\"value\":{\"status\":\"ok\"}},\n\"alerts\":{\"ok\":true,\"value\":[{\"lifecycle\":\"Unread\",\"event\":{\"code\":\"NodeUnreachable\",\"severity\":\"Critical\",\"parameters\":{\"node_ref\":\"private-node\"}}}]},\n\"nodes\":{\"ok\":true,\"value\":[{\"state\":\"Active\",\"node_id\":\"private-node\"}]},\n\"leases\":{\"ok\":true,\"value\":[]},\n\"recovery\":{\"ok\":true,\"value\":{\"actions\":[{\"private_assignment\":\"not-exported\"}]}}}");
  const _bind$3 = overrides.len;
  const _bind$4 = overrides.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const _foreach_element = _bind$4[_];
      const _key = _foreach_element._0;
      const _value = _foreach_element._1;
      $_mb_319(snapshots, _key, _value);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const projection = $_mb_343($_mb_350(new $_mb_12([{ _0: "book", _1: $_mb_155 }, { _0: "evidence", _1: $_mb_154 }, { _0: "manifest", _1: $_mb_151 }, { _0: "now", _1: $_mb_346($_mb_156) }, { _0: "snapshots", _1: snapshots }], 5)));
  return $_mb_350(new $_mb_12([{ _0: "ok", _1: $_mb_347(true) }, { _0: "category", _1: $_mb_344("overview") }, { _0: "correlation_receipt", _1: $_mb_344("guide-test-receipt") }, { _0: "diagnostics", _1: projection }], 4));
}
function $_mb_362(overrides$46$opt) {
  let overrides;
  if (overrides$46$opt === undefined) {
    overrides = new $_mb_12([], 0);
  } else {
    const _Some = overrides$46$opt;
    overrides = _Some;
  }
  return $_mb_361(overrides);
}
function $_mb_363(source, selected) {
  const sandbox = $_mb_335($_mb_350(new $_mb_12([{ _0: "TextEncoder", _1: $_mb_158("TextEncoder") }], 1)));
  $_mb_336($_mb_160, sandbox);
  return $_mb_331($_mb_159(sandbox, "LunaNexaDiagnosticReport"), "build", [source, $_mb_344(selected), $_mb_346($_mb_161)]);
}
function $_mb_364(source, selected) {
  return $_mb_152($_mb_328($_mb_363(source, selected), "content"));
}
function $_mb_365() {
  return `lunanexa-guide-support-${$_mb_82($_mb_346($_mb_156))}.json`;
}
function $_mb_366() {
  $_mb_337("actual diagnostic projection becomes a bounded allowlisted report with distinct original and report times", () => {
    const source = $_mb_362(undefined);
    $_mb_316(source, "private_credentials", "excluded");
    $_mb_316($_mb_159(source, "diagnostics.nodes"), "private_node", "excluded");
    $_mb_316($_mb_159(source, "diagnostics.components.0"), "raw_logs", "excluded");
    $_mb_316($_mb_159(source, "diagnostics.skills.0"), "prompt", "excluded");
    const before = $_mb_349(source);
    const result = $_mb_363(source, ["skills", "fleet", "health", "knowledge", "alerts"]);
    const content = $_mb_328(result, "content");
    const data = $_mb_152(content);
    $_mb_358($_mb_159(data, "observed_unix_ms"), $_mb_156);
    $_mb_358($_mb_159(data, "report_created_unix_ms"), $_mb_161);
    $_mb_353($_mb_159(data, "correlation_receipt"), $_mb_159(source, "correlation_receipt"));
    $_mb_355($_mb_159(data, "selected_sections"), ["health", "alerts", "fleet", "knowledge", "skills"]);
    $_mb_357($_mb_159(data, "sections.alerts.total"), 1);
    $_mb_357($_mb_159(data, "sections.fleet.exclusive_leases.total"), 0);
    $_mb_357($_mb_159(data, "sections.health.reconciliation.pending_actions"), 1);
    let _bind_buf = ["private-node", "private_assignment", "private_credentials", "raw_logs", "excluded"];
    let _bind_len = 5;
    const _bind$3 = _bind_len;
    const _bind$4 = _bind_buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$3) {
        const key = _bind$4[_];
        $_mb_352($_mb_241(content, new $_mb_2(key, 0, key.length)), false);
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    $_mb_351($_mb_349(source), before);
    const size = $_mb_322($_mb_158("Buffer"), "byteLength", [content]);
    $_mb_352(size < 131072, true);
    $_mb_355($_mb_159(result, "filename"), $_mb_365());
  });
  $_mb_337("missing aggregate evidence remains unknown and does not export fallback zero counts", () => {
    const missing = $_mb_152("{\"ok\":false,\"error_code\":\"Unavailable\"}");
    const _p = new _M0TPB5ArrayGsE(["alerts", "nodes", "leases", "recovery"], 4);
    const _p$2 = $_mb_248(_p.len);
    const _p$3 = _p.len;
    const _p$4 = _p.buf;
    let _tmp$2 = 0;
    while (true) {
      const _p$5 = _tmp$2;
      if (_p$5 < _p$3) {
        const _p$6 = _p$4[_p$5];
        const _p$7 = { _0: _p$6, _1: missing };
        _p$2.buf[_p$5] = _p$7;
        _tmp$2 = _p$5 + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const source = $_mb_361(_p$2);
    const result = $_mb_364(source, ["health", "fleet", "alerts"]);
    let _bind_buf = ["alerts", "fleet.nodes", "fleet.exclusive_leases", "health.reconciliation"];
    let _bind_len = 4;
    const _bind$3 = _bind_len;
    const _bind$4 = _bind_buf;
    let _tmp$3 = 0;
    while (true) {
      const _ = _tmp$3;
      if (_ < _bind$3) {
        const key = _bind$4[_];
        $_mb_353($_mb_159(result, `sections.${key}`), $_mb_350(new $_mb_12([{ _0: "evidence", _1: $_mb_344("missing") }], 1)));
        _tmp$3 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    $_mb_359($_mb_331($_mb_159(result, "missing_evidence"), "includes", [$_mb_344("node-summary")]), true);
  });
  $_mb_337("current fixed controller aggregate shape flows through production projection into report", () => {
    const aggregate = $_mb_152("{\"ok\":true,\"value\":{\n\"contract_version\":\"lunanexa.guide-controller-aggregate.v1\",\"health\":\"healthy\",\n\"alerts\":{\"total\":2,\"critical\":1,\"by_code\":[{\"code\":\"NodeUnreachable\",\"count\":2}]},\n\"nodes\":{\"total\":3,\"truncated\":false,\"by_state\":[{\"code\":\"Active\",\"count\":2},{\"code\":\"Unreachable\",\"count\":1}],\"private_node\":\"excluded\"},\n\"exclusive_leases\":{\"total\":1,\"truncated\":false,\"by_state\":[{\"code\":\"Active\",\"count\":1}]},\n\"reconciliation_pending_actions\":4}}");
    $_mb_316($_mb_159(aggregate, "value"), "generated_unix_ms", $_mb_82($_mb_346($_mb_156 - 100)));
    const data = $_mb_364($_mb_361(new $_mb_12([{ _0: "aggregate", _1: aggregate }], 1)), ["health", "alerts", "fleet"]);
    $_mb_357($_mb_159(data, "sections.health.reconciliation.pending_actions"), 4);
    $_mb_357($_mb_159(data, "sections.alerts.total"), 2);
    $_mb_357($_mb_159(data, "sections.fleet.nodes.total"), 3);
    $_mb_358($_mb_159(data, "observed_unix_ms"), $_mb_156);
    $_mb_352($_mb_241($_mb_349(data), $_mb_166) || $_mb_241($_mb_349(data), $_mb_167), false);
  });
  $_mb_337("operator can export only knowledge while retaining context and unavailable-evidence caveats", () => {
    const source = $_mb_362(undefined);
    const data = $_mb_364(source, ["knowledge"]);
    $_mb_355($_mb_331($_mb_158("Object"), "keys", [$_mb_159(data, "sections")]), ["knowledge"]);
    $_mb_353($_mb_159(data, "sections.knowledge.revision"), $_mb_159(source, "diagnostics.knowledge.revision"));
    const limits = $_mb_349($_mb_159(data, "limitations"));
    $_mb_360(limits, "Missing evidence is unknown");
    $_mb_360(limits, "not independently authenticated");
  });
  $_mb_337("reports preserve truncation, stale knowledge, Unicode names and null knowledge age", () => {
    const source = $_mb_362(undefined);
    $_mb_318($_mb_159(source, "diagnostics.nodes"), "truncated", true);
    const knowledge = $_mb_159(source, "diagnostics.knowledge");
    $_mb_318(knowledge, "stale", true);
    $_mb_319(knowledge, "age_ms", $_mb_152("null"));
    $_mb_319(knowledge, "last_successful_index_build", $_mb_152("null"));
    $_mb_316($_mb_159(source, "diagnostics.skills.0"), "name", "中文指南 · café");
    const data = $_mb_364(source, ["fleet", "knowledge", "skills"]);
    $_mb_359($_mb_159(data, "sections.fleet.nodes.truncated"), true);
    $_mb_352($_mb_90($_mb_159(data, "sections.knowledge.age_ms")), true);
    $_mb_359($_mb_159(data, "sections.knowledge.stale"), true);
    $_mb_355($_mb_159(data, "sections.skills.0.name"), "中文指南 · café");
  });
  $_mb_337("no empty, duplicate or unknown section and no malformed observation can produce a report", () => {
    let selections_buf = [[], ["logs"], ["health", "health"]];
    let selections_len = 3;
    const _bind$3 = selections_len;
    const _bind$4 = selections_buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$3) {
        const selection = _bind$4[_];
        $_mb_340(() => $_mb_363($_mb_362(undefined), selection));
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    let _bind_buf = [{ _0: "", _1: "ok", _2: $_mb_347(false) }, { _0: "", _1: "category", _2: $_mb_344("alerts") }, { _0: "diagnostics", _1: "generated_unix_ms", _2: $_mb_344("123") }, { _0: "diagnostics", _1: "contract_version", _2: $_mb_344("unknown") }, { _0: "diagnostics", _1: "missing_evidence", _2: $_mb_152("null") }, { _0: "", _1: "correlation_receipt", _2: $_mb_344("receipt\nextra") }, { _0: "diagnostics.nodes", _1: "total", _2: $_mb_345(-1) }];
    let _bind_len = 7;
    const _bind$5 = _bind_len;
    const _bind$6 = _bind_buf;
    let _tmp$3 = 0;
    while (true) {
      const _ = _tmp$3;
      if (_ < _bind$5) {
        const _foreach_element = _bind$6[_];
        const _path = _foreach_element._0;
        const _key = _foreach_element._1;
        const _value = _foreach_element._2;
        const source = $_mb_362(undefined);
        const target = _path === "" ? source : $_mb_159(source, _path);
        $_mb_319(target, _key, _value);
        $_mb_340(() => $_mb_363(source, ["fleet"]));
        _tmp$3 = _ + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  });
  $_mb_337("report size and projected collection bounds reject instead of silently truncating", () => {
    const source = $_mb_362(undefined);
    const row = $_mb_350(new $_mb_12([{ _0: "code", _1: $_mb_344("Alert") }, { _0: "count", _1: $_mb_345(1) }, { _0: "runbook_page_id", _1: $_mb_344("debug-controller") }], 3));
    $_mb_316($_mb_159(source, "diagnostics.active_alerts"), "by_code", $make_array_len_and_init(129, row));
    $_mb_340(() => $_mb_363(source, ["alerts"]));
    const large = $_mb_362(undefined);
    const skill = $_mb_159(large, "diagnostics.skills.0");
    $_mb_316(skill, "required_evidence", $make_array_len_and_init(32, $_mb_226("a", 128)));
    $_mb_316(skill, "missing_evidence", $make_array_len_and_init(32, $_mb_226("b", 128)));
    $_mb_316($_mb_159(large, "diagnostics"), "skills", $make_array_len_and_init(32, skill));
    $_mb_340(() => $_mb_363(large, ["skills"]));
  });
}
function $_mb_367(name, run) {
  $_mb_338(name, () => $_mb_311(run, $_mb_93));
}
function $_mb_368(self, key) {
  return $_mb_263(self.selectors, `[data-${key}]`);
}
function $_mb_369(self, key) {
  return $_mb_329($_mb_368(self, key), "disabled");
}
function $_mb_370(self, key) {
  return $_mb_329($_mb_368(self, key), "hidden");
}
function $_mb_371(self, key) {
  return $_mb_328($_mb_368(self, key), "textContent");
}
function $_mb_372(self) {
  return $_mb_371(self, "report-content");
}
function $_mb_373(self, _cont, _err_cont) {
  const _bind$3 = self.downloads;
  if (0 >= _bind$3.len) {
    $panic();
  }
  const bytes = $_mb_323($_mb_159(_bind$3.buf[0], "blob"), "text", []);
  return $_mb_308(bytes, $_mb_96, _cont, _err_cont);
}
function $_mb_374(node, event) {
  const callback = $_mb_159(node, `listeners.${event}`);
  if (!$_mb_330(callback) || $_mb_329(node, "disabled") && event === "click") {
    const _p = undefined;
    return _p;
  }
  return $_mb_320(callback, [$_mb_350(new $_mb_12([{ _0: "target", _1: node }], 1))]);
}
function $_mb_375(_state) {
  return new $_mb_40(undefined);
}
function $_mb_376(self, _cont, _err_cont) {
  const pending = $_mb_374($_mb_368(self, "refresh"), "click");
  const _bind$3 = $_mb_309(pending, $_mb_96, (_cont_param) => {
    let _err;
    _L: {
      const _bind$4 = $_mb_375(new $_mb_98(_cont_param));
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
    return $_mb_375(new $_mb_98(_payload));
  } else {
    return new $_mb_40(-1);
  }
}
function $_mb_377(value) {
  return $_mb_331($_mb_158("Promise"), "resolve", [value]);
}
function $_mb_378(self, tag) {
  const listeners = $_mb_350(new $_mb_12([], 0));
  const attrs = $_mb_350(new $_mb_12([], 0));
  const children = $_mb_152("[]");
  const node = $_mb_350(new $_mb_12([{ _0: "tagName", _1: $_mb_344(tag) }, { _0: "dataset", _1: $_mb_350(new $_mb_12([], 0)) }, { _0: "children", _1: children }, { _0: "attrs", _1: attrs }, { _0: "listeners", _1: listeners }, { _0: "textContent", _1: $_mb_344("") }, { _0: "hidden", _1: $_mb_347(false) }, { _0: "disabled", _1: $_mb_347(false) }, { _0: "checked", _1: $_mb_347(false) }, { _0: "setAttribute", _1: $_mb_344((key, value) => {
    $_mb_319(attrs, key, value);
  }) }, { _0: "addEventListener", _1: $_mb_344((event, callback) => {
    $_mb_319(listeners, event, callback);
  }) }], 11));
  $_mb_316(node, "focus", () => {
    self.focused = node;
  });
  $_mb_316(node, "append", (a, b, c) => {
    let _bind_buf = [a, b, c];
    let _bind_len = 3;
    const _bind$3 = _bind_len;
    const _bind$4 = _bind_buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$3) {
        const child = _bind$4[_];
        if ($_mb_330(child)) {
          $_mb_319(child, "parent", node);
          $_mb_332(children, "push", [child]);
        }
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    $_mb_319(node, "firstChild", $_mb_159(children, "0"));
  });
  $_mb_316(node, "remove", () => {
    const parent = $_mb_159(node, "parent");
    if ($_mb_330(parent)) {
      const siblings = $_mb_159(parent, "children");
      const index = $_mb_331(siblings, "indexOf", [node]);
      $_mb_332(siblings, "splice", [index, $_mb_345(1)]);
      $_mb_319(parent, "firstChild", $_mb_159(siblings, "0"));
      return;
    } else {
      return;
    }
  });
  $_mb_316(node, "click", () => {
    if (tag === "a") {
      if (self.refuse) {
        $panic("download refused");
      }
      $_mb_319(attrs, "blob", $_mb_263(self.urls, $_mb_328(attrs, "href")));
      $_mb_236(self.downloads, attrs);
      return;
    } else {
      $_mb_374(node, "click");
      return;
    }
  });
  return node;
}
function $_mb_379(raw) {
  let result = "";
  const _it = $_mb_245(raw, $_mb_164);
  while (true) {
    const _bind$3 = $_mb_207(_it);
    if (_bind$3 === undefined) {
      break;
    } else {
      const _Some = _bind$3;
      const _part = _Some;
      if (result === "") {
        result = $_mb_211(_part);
      } else {
        result = `${result}${$_mb_247($_mb_211($_mb_191(_part, 0, $_mb_165)))}${$_mb_211($_mb_191(_part, 1, undefined))}`;
      }
      continue;
    }
  }
  return result;
}
function $_mb_380(source, pattern) {
  const re = $_mb_325($_mb_158("RegExp"), [pattern, "gi"]);
  const results = new $_mb_99([], 0);
  while (true) {
    const row = $_mb_331(re, "exec", [$_mb_344(source)]);
    if ($_mb_90(row)) {
      break;
    }
    $_mb_236(results, row);
    continue;
  }
  return results;
}
function $_mb_381(self) {
  const _bind$3 = $_mb_380($_mb_163, "<([a-z][a-z0-9]*)\\b([^>]*\\bdata-[^>]*)>");
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const tag = _bind$5[_];
      const node = $_mb_378(self, $_mb_328(tag, "1"));
      const attributes = $_mb_328(tag, "2");
      let _bind_buf = ["disabled", "hidden", "checked"];
      let _bind_len = 3;
      const _bind$6 = _bind_len;
      const _bind$7 = _bind_buf;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$6) {
          const key = _bind$7[_$2];
          const _p = $_mb_380(attributes, `\\b${key}(?:\\s|>|$)`);
          $_mb_318(node, key, !(_p.len === 0));
          _tmp$3 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _bind$8 = $_mb_380(attributes, "\\b(data-[a-z-]+)(?:=\"([^\"]*)\")?");
      const _bind$9 = _bind$8.len;
      const _bind$10 = _bind$8.buf;
      let _tmp$4 = 0;
      while (true) {
        const _$2 = _tmp$4;
        if (_$2 < _bind$9) {
          const row = _bind$10[_$2];
          const key = $_mb_328(row, "1");
          $_mb_260(self.selectors, `[${key}]`, node);
          const value = $_mb_91($_mb_159(row, "2")) ? "" : $_mb_328(row, "2");
          $_mb_316($_mb_159(node, "dataset"), $_mb_379($_mb_211($_mb_204(key, 5, undefined))), value);
          _tmp$4 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if ($_mb_330($_mb_159(node, "dataset.reportSection"))) {
        $_mb_236(self.sections, node);
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function $_mb_382(_state) {
  const _State_0 = _state;
  const state = _State_0._1;
  return new $_mb_101(state);
}
function $_mb_383(initial, locale, enabled, _cont, _err_cont) {
  const _bind$3 = [];
  const _tmp$2 = $_mb_262(new $_mb_103(_bind$3, 0, 0), undefined);
  const _tmp$3 = new $_mb_99([], 0);
  const _tmp$4 = new $_mb_99([], 0);
  const _bind$4 = [];
  const state = new $_mb_102(_tmp$2, _tmp$3, _tmp$4, $_mb_262(new $_mb_103(_bind$4, 0, 0), undefined), new _M0TPB5ArrayGsE([], 0), new $_mb_99([], 0), new _M0TPB5ArrayGUssEE([], 0), $_mb_350(new $_mb_12([], 0)), $_mb_350(new $_mb_12([], 0)), initial, 0, false);
  $_mb_381(state);
  const body = $_mb_378(state, "body");
  $_mb_319(state.body, "children", $_mb_159(body, "children"));
  const root = $_mb_368(state, "coursebook-diagnostics");
  if (enabled) {
    $_mb_316($_mb_159(root, "dataset"), "coursebookDiagnostics", "enabled");
  }
  const document = $_mb_350(new $_mb_12([{ _0: "body", _1: body }, { _0: "documentElement", _1: root }, { _0: "createElement", _1: $_mb_344((tag) => $_mb_378(state, tag)) }, { _0: "querySelector", _1: $_mb_344((key) => $_mb_263(state.selectors, key)) }, { _0: "querySelectorAll", _1: $_mb_344((key) => {
    $_mb_351(key, "[data-report-section]");
    return $_mb_210(state.sections.len, (i) => {
      const _bind$5 = state.sections;
      if (i < 0 || i >= _bind$5.len) {
        $panic();
      }
      return _bind$5.buf[i];
    });
  }) }], 5));
  const ready = new $_mb_104($_mb_350(new $_mb_12([], 0)));
  const window = $_mb_350(new $_mb_12([{ _0: "addEventListener", _1: $_mb_344((name, callback) => {
    $_mb_351(name, "DOMContentLoaded");
    ready.val = callback;
  }) }], 1));
  const storage = $_mb_350(new $_mb_12([{ _0: "getItem", _1: $_mb_344(() => locale) }, { _0: "setItem", _1: $_mb_344((key, value) => {
    $_mb_235(state.writes, { _0: key, _1: value });
  }) }], 2));
  const url = $_mb_350(new $_mb_12([{ _0: "createObjectURL", _1: $_mb_344((blob) => {
    const _p = state.urls;
    const key = `blob:local-${$_mb_208(_p.size, 10)}`;
    $_mb_260(state.urls, key, blob);
    return key;
  }) }, { _0: "revokeObjectURL", _1: $_mb_344((key) => {
    $_mb_235(state.revocations, key);
  }) }], 2));
  const fetch = (path, options) => {
    $_mb_351(path, "./api/coursebook/admin/diagnostics?category=overview");
    $_mb_355($_mb_159(options, "cache"), "no-store");
    $_mb_355($_mb_159(options, "headers.Accept"), "application/json");
    state.calls = state.calls + 1 | 0;
    const response = state.response;
    state.response = $_mb_152("null");
    return $_mb_331($_mb_377(response), "then", [$_mb_344((value) => $_mb_350(new $_mb_12([{ _0: "ok", _1: $_mb_159(value, "ok") }, { _0: "json", _1: $_mb_344(() => $_mb_377(value)) }], 2)))]);
  };
  const sandbox = $_mb_335($_mb_350(new $_mb_12([{ _0: "document", _1: document }, { _0: "window", _1: window }, { _0: "URL", _1: url }, { _0: "localStorage", _1: storage }, { _0: "Date", _1: $_mb_350(new $_mb_12([{ _0: "now", _1: $_mb_344(() => $_mb_161) }], 1)) }, { _0: "fetch", _1: $_mb_344(fetch) }, { _0: "TextEncoder", _1: $_mb_158("TextEncoder") }, { _0: "Blob", _1: $_mb_158("Blob") }, { _0: "setTimeout", _1: $_mb_344((callback) => {
    $_mb_236(state.timers, callback);
  }) }], 9)));
  $_mb_336($_mb_160, sandbox);
  $_mb_336($_mb_162, sandbox);
  $_mb_320(ready.val, []);
  const _bind$5 = $_mb_305(1, (_cont_param) => {
    let _err;
    _L: {
      const _bind$6 = $_mb_382(new $_mb_105(_cont_param, state));
      let _bind$7;
      if (_bind$6.$tag === 1) {
        const _ok = _bind$6;
        _bind$7 = _ok._0;
      } else {
        const _err$2 = _bind$6;
        _err = _err$2._0;
        break _L;
      }
      if (_bind$7 === undefined) {
        return;
      } else {
        const _Some = _bind$7;
        const _payload = _Some;
        _cont(_payload);
        return;
      }
    }
    _err_cont(_err);
  }, _err_cont);
  let _bind$6;
  if (_bind$5.$tag === 1) {
    const _ok = _bind$5;
    _bind$6 = _ok._0;
  } else {
    return _bind$5;
  }
  if (_bind$6 === -1) {
    return new $_mb_101(undefined);
  } else {
    const _Some = _bind$6;
    const _payload = _Some;
    return $_mb_382(new $_mb_105(_payload, state));
  }
}
function $_mb_384(initial$46$opt, locale$46$opt, enabled$46$opt, _cont, _err_cont) {
  let initial;
  if (initial$46$opt.$tag === 1) {
    const _Some = initial$46$opt;
    initial = _Some._0;
  } else {
    initial = $_mb_362(undefined);
  }
  let locale;
  if (locale$46$opt === undefined) {
    locale = "en";
  } else {
    const _Some = locale$46$opt;
    locale = _Some;
  }
  const enabled = enabled$46$opt === -1 ? true : enabled$46$opt;
  return $_mb_383(initial, locale, enabled, _cont, _err_cont);
}
function $_mb_385(self, keys) {
  const _bind$3 = self.sections;
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const section = _bind$5[_];
      const key = $_mb_328($_mb_159(section, "dataset"), "reportSection");
      $_mb_318(section, "checked", $_mb_265(keys, key));
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$6 = self.sections;
  if (0 >= _bind$6.len) {
    $panic();
  }
  $_mb_374(_bind$6.buf[0], "change");
}
function $_mb_386(self, key) {
  $_mb_374($_mb_368(self, key), "click");
}
function $_mb_387(self) {
  const _bind$3 = self.timers;
  const _bind$4 = _bind$3.len;
  const _bind$5 = _bind$3.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$4) {
      const timer = _bind$5[_];
      $_mb_320(timer, []);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function $_mb_388(self, locale) {
  $_mb_316($_mb_368(self, "locale"), "value", locale);
  $_mb_374($_mb_368(self, "locale"), "change");
}
function $_mb_389(_state) {
  let _tmp$2 = _state;
  while (true) {
    const _state$2 = _tmp$2;
    if (_state$2.$tag === 0) {
      const _State_0 = _state$2;
      const preview = _State_0._2;
      const page = _State_0._1;
      const _cont_param = _State_0._0;
      $_mb_351(_cont_param, preview);
      const _bind$3 = page.downloads;
      if (0 >= _bind$3.len) {
        $panic();
      }
      $_mb_355($_mb_159(_bind$3.buf[0], "blob.type"), "application/json;charset=utf-8");
      const _bind$4 = page.downloads;
      if (0 >= _bind$4.len) {
        $panic();
      }
      $_mb_355($_mb_159(_bind$4.buf[0], "download"), $_mb_365());
      $_mb_354(page.calls, 1);
      $_mb_354(page.writes.len, 0);
      $_mb_357($_mb_159(page.body, "children.length"), 0);
      $_mb_351($_mb_372(page), "");
      $_mb_360($_mb_371(page, "report-status"), "saving has not been verified");
      $_mb_353(page.focused, $_mb_368(page, "report-review"));
      $_mb_386(page, "report-download");
      $_mb_354(page.downloads.len, 1);
      $_mb_387(page);
      $_mb_354(page.revocations.len, 1);
      const _bind$5 = page.revocations;
      if (0 >= _bind$5.len) {
        $panic();
      }
      const _tmp$3 = _bind$5.buf[0];
      const _bind$6 = page.downloads;
      if (0 >= _bind$6.len) {
        $panic();
      }
      return new $_mb_40($_mb_356(_tmp$3, $_mb_159(_bind$6.buf[0], "href")));
    } else {
      const _State_1 = _state$2;
      const _err_cont = _State_1._2;
      const _cont = _State_1._1;
      const _cont_param = _State_1._0;
      $_mb_354(_cont_param.calls, 1);
      $_mb_354(_cont_param.downloads.len, 0);
      $_mb_352($_mb_369(_cont_param, "report-download"), true);
      $_mb_386(_cont_param, "report-review");
      const preview = $_mb_372(_cont_param);
      $_mb_352($_mb_370(_cont_param, "report-preview"), false);
      $_mb_354(_cont_param.downloads.len, 0);
      $_mb_355($_mb_159($_mb_152(preview), "selected_sections"), ["health", "alerts", "knowledge"]);
      $_mb_353(_cont_param.focused, $_mb_368(_cont_param, "report-content"));
      $_mb_386(_cont_param, "report-download");
      $_mb_354(_cont_param.downloads.len, 1);
      const _bind$3 = $_mb_373(_cont_param, (_cont_param$2) => {
        let _err;
        _L: {
          const _bind$4 = $_mb_389(new $_mb_106(_cont_param$2, _cont_param, preview));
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
      }, _err_cont);
      let _bind$4;
      if (_bind$3.$tag === 1) {
        const _ok = _bind$3;
        _bind$4 = _ok._0;
      } else {
        return _bind$3;
      }
      if (_bind$4 === undefined) {
        return new $_mb_40(-1);
      } else {
        const _Some = _bind$4;
        const _payload = _Some;
        _tmp$2 = new $_mb_106(_payload, _cont_param, preview);
        continue;
      }
    }
  }
}
function $_mb_390(_state) {
  const _State_0 = _state;
  const _cont_param = _State_0._0;
  $_mb_386(_cont_param, "report-review");
  $_mb_385(_cont_param, new _M0TPB5ArrayGsE(["fleet"], 1));
  $_mb_352($_mb_369(_cont_param, "report-download"), true);
  $_mb_351($_mb_372(_cont_param), "");
  $_mb_386(_cont_param, "report-download");
  $_mb_354(_cont_param.downloads.len, 0);
  $_mb_386(_cont_param, "report-review");
  $_mb_355($_mb_331($_mb_158("Object"), "keys", [$_mb_159($_mb_152($_mb_372(_cont_param)), "sections")]), ["fleet"]);
  $_mb_385(_cont_param, new _M0TPB5ArrayGsE([], 0));
  $_mb_386(_cont_param, "report-review");
  return new $_mb_40($_mb_360($_mb_371(_cont_param, "report-status"), "at least one"));
}
function $_mb_391(_state) {
  const _State_0 = _state;
  const _cont_param = _State_0._0;
  $_mb_386(_cont_param, "report-review");
  $_mb_386(_cont_param, "report-cancel");
  $_mb_351($_mb_372(_cont_param), "");
  $_mb_352($_mb_370(_cont_param, "report-preview"), true);
  $_mb_352($_mb_369(_cont_param, "report-download"), true);
  $_mb_360($_mb_371(_cont_param, "report-status"), "Nothing was downloaded");
  $_mb_353(_cont_param.focused, $_mb_368(_cont_param, "report-review"));
  $_mb_386(_cont_param, "report-review");
  $_mb_352($_mb_369(_cont_param, "report-download"), false);
  return new $_mb_40($_mb_354(_cont_param.calls, 1));
}
function $_mb_392(_state) {
  let _tmp$2 = _state;
  _L: while (true) {
    const _state$2 = _tmp$2;
    switch (_state$2.$tag) {
      case 0: {
        const _State_0 = _state$2;
        const page = _State_0._1;
        $_mb_386(page, "report-review");
        return new $_mb_40($_mb_352($_mb_369(page, "report-download"), false));
      }
      case 1: {
        const _State_1 = _state$2;
        const _err_cont = _State_1._3;
        const _cont = _State_1._2;
        const page$2 = _State_1._1;
        $_mb_352($_mb_369(page$2, "report-review"), true);
        $_mb_352($_mb_370(page$2, "dashboard"), true);
        $_mb_354(page$2.downloads.len, 0);
        page$2.response = $_mb_362(undefined);
        const _bind$3 = $_mb_376(page$2, (_cont_param) => {
          let _err;
          _L$2: {
            const _bind$4 = $_mb_392(new $_mb_108(_cont_param, page$2));
            let _bind$5;
            if (_bind$4.$tag === 1) {
              const _ok = _bind$4;
              _bind$5 = _ok._0;
            } else {
              const _err$2 = _bind$4;
              _err = _err$2._0;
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
          _err_cont(_err);
        }, _err_cont);
        let _bind$4;
        if (_bind$3.$tag === 1) {
          const _ok = _bind$3;
          _bind$4 = _ok._0;
        } else {
          return _bind$3;
        }
        if (_bind$4 === -1) {
          return new $_mb_40(-1);
        } else {
          const _Some = _bind$4;
          const _payload = _Some;
          _tmp$2 = new $_mb_108(_payload, page$2);
          continue _L;
        }
      }
      default: {
        const _State_2 = _state$2;
        const _err_cont$2 = _State_2._2;
        const _cont$2 = _State_2._1;
        const _cont_param = _State_2._0;
        $_mb_386(_cont_param, "report-review");
        const finish = new $_mb_104($_mb_350(new $_mb_12([], 0)));
        _cont_param.response = $_mb_325($_mb_158("Promise"), [(resolve) => {
          finish.val = resolve;
        }]);
        const pending = $_mb_374($_mb_368(_cont_param, "refresh"), "click");
        $_mb_351($_mb_372(_cont_param), "");
        $_mb_352($_mb_369(_cont_param, "report-review"), true);
        $_mb_386(_cont_param, "report-download");
        $_mb_320(finish.val, [$_mb_350(new $_mb_12([{ _0: "ok", _1: $_mb_347(false) }], 1))]);
        const _bind$5 = $_mb_309(pending, $_mb_96, (_cont_param$2) => {
          let _err;
          _L$2: {
            const _bind$6 = $_mb_392(new $_mb_109(_cont_param$2, _cont_param, _cont$2, _err_cont$2));
            let _bind$7;
            if (_bind$6.$tag === 1) {
              const _ok = _bind$6;
              _bind$7 = _ok._0;
            } else {
              const _err$2 = _bind$6;
              _err = _err$2._0;
              break _L$2;
            }
            if (_bind$7 === -1) {
              return;
            } else {
              const _Some = _bind$7;
              const _payload = _Some;
              _cont$2(_payload);
              return;
            }
          }
          _err_cont$2(_err);
        }, _err_cont$2);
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
          _tmp$2 = new $_mb_109(_payload, _cont_param, _cont$2, _err_cont$2);
          continue _L;
        } else {
          return new $_mb_40(-1);
        }
      }
    }
  }
}
function $_mb_393(_state) {
  let _tmp$2 = _state;
  _L: while (true) {
    const _state$2 = _tmp$2;
    switch (_state$2.$tag) {
      case 0: {
        const _State_0 = _state$2;
        const preview = _State_0._1;
        const _cont_param = _State_0._0;
        $_mb_351(_cont_param, preview);
        $_mb_358($_mb_159($_mb_152(preview), "observed_unix_ms"), $_mb_156 + 5000);
        return new $_mb_40($_mb_355($_mb_159($_mb_152(preview), "correlation_receipt"), "guide-second-receipt"));
      }
      case 1: {
        const _State_1 = _state$2;
        const _err_cont = _State_1._3;
        const _cont = _State_1._2;
        const page = _State_1._1;
        $_mb_352($_mb_369(page, "report-download"), true);
        $_mb_386(page, "report-review");
        $_mb_386(page, "report-review");
        const preview$2 = $_mb_372(page);
        $_mb_386(page, "report-download");
        const _bind$3 = $_mb_373(page, (_cont_param$2) => {
          let _err;
          _L$2: {
            const _bind$4 = $_mb_393(new $_mb_111(_cont_param$2, preview$2));
            let _bind$5;
            if (_bind$4.$tag === 1) {
              const _ok = _bind$4;
              _bind$5 = _ok._0;
            } else {
              const _err$2 = _bind$4;
              _err = _err$2._0;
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
          _err_cont(_err);
        }, _err_cont);
        let _bind$4;
        if (_bind$3.$tag === 1) {
          const _ok = _bind$3;
          _bind$4 = _ok._0;
        } else {
          return _bind$3;
        }
        if (_bind$4 === undefined) {
          return new $_mb_40(-1);
        } else {
          const _Some = _bind$4;
          const _payload = _Some;
          _tmp$2 = new $_mb_111(_payload, preview$2);
          continue _L;
        }
      }
      default: {
        const _State_2 = _state$2;
        const _err_cont$2 = _State_2._2;
        const _cont$2 = _State_2._1;
        const _cont_param$2 = _State_2._0;
        $_mb_386(_cont_param$2, "report-review");
        const next = $_mb_362(undefined);
        $_mb_317($_mb_159(next, "diagnostics"), "generated_unix_ms", $_mb_156 + 5000);
        $_mb_316(next, "correlation_receipt", "guide-second-receipt");
        _cont_param$2.response = next;
        const _bind$5 = $_mb_376(_cont_param$2, (_cont_param$3) => {
          let _err;
          _L$2: {
            const _bind$6 = $_mb_393(new $_mb_112(_cont_param$3, _cont_param$2, _cont$2, _err_cont$2));
            let _bind$7;
            if (_bind$6.$tag === 1) {
              const _ok = _bind$6;
              _bind$7 = _ok._0;
            } else {
              const _err$2 = _bind$6;
              _err = _err$2._0;
              break _L$2;
            }
            if (_bind$7 === -1) {
              return;
            } else {
              const _Some = _bind$7;
              const _payload = _Some;
              _cont$2(_payload);
              return;
            }
          }
          _err_cont$2(_err);
        }, _err_cont$2);
        let _bind$6;
        if (_bind$5.$tag === 1) {
          const _ok = _bind$5;
          _bind$6 = _ok._0;
        } else {
          return _bind$5;
        }
        if (_bind$6 === -1) {
          return new $_mb_40(-1);
        } else {
          const _Some = _bind$6;
          const _payload = _Some;
          _tmp$2 = new $_mb_112(_payload, _cont_param$2, _cont$2, _err_cont$2);
          continue _L;
        }
      }
    }
  }
}
function $_mb_394(_state) {
  let _tmp$2 = _state;
  while (true) {
    const _state$2 = _tmp$2;
    if (_state$2.$tag === 0) {
      const _State_0 = _state$2;
      const page = _State_0._1;
      $_mb_351($_mb_371(page, "report-download"), "Download reviewed JSON");
      $_mb_351($_mb_372(page), "");
      $_mb_354(page.writes.len, 1);
      const _bind$3 = page.writes;
      if (0 >= _bind$3.len) {
        $panic();
      }
      return new $_mb_40($_mb_351(_bind$3.buf[0], $_mb_168));
    } else {
      const _State_1 = _state$2;
      const _err_cont = _State_1._2;
      const _cont = _State_1._1;
      const _cont_param = _State_1._0;
      $_mb_351($_mb_371(_cont_param, "report-download"), "下载已审阅的 JSON");
      $_mb_386(_cont_param, "report-review");
      _cont_param.response = $_mb_362(undefined);
      $_mb_388(_cont_param, "en");
      const _bind$3 = $_mb_305(1, (_cont_param$2) => {
        let _err;
        _L: {
          const _bind$4 = $_mb_394(new $_mb_114(_cont_param$2, _cont_param));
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
      }, _err_cont);
      let _bind$4;
      if (_bind$3.$tag === 1) {
        const _ok = _bind$3;
        _bind$4 = _ok._0;
      } else {
        return _bind$3;
      }
      if (_bind$4 === -1) {
        return new $_mb_40(-1);
      } else {
        const _Some = _bind$4;
        const _payload = _Some;
        _tmp$2 = new $_mb_114(_payload, _cont_param);
        continue;
      }
    }
  }
}
function $_mb_395(_state) {
  const _State_0 = _state;
  const _cont_param = _State_0._0;
  $_mb_351($_mb_371(_cont_param, "diagnostics-unavailable"), "此入口未启用指南诊断。");
  $_mb_351($_mb_371(_cont_param, "coursebook-link"), "返回指南");
  $_mb_360($_mb_163, "href=\"./\" data-coursebook-link");
  let _bind_buf = ["kicker", "summary", "refresh", "boundary", "loading", "error", "dashboard"];
  let _bind_len = 7;
  const _bind$3 = _bind_len;
  const _bind$4 = _bind_buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const key = _bind$4[_];
      $_mb_352($_mb_370(_cont_param, key), true);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  $_mb_386(_cont_param, "refresh");
  $_mb_388(_cont_param, "en");
  $_mb_351($_mb_371(_cont_param, "diagnostics-unavailable"), "Diagnostics are unavailable on this site.");
  $_mb_351($_mb_371(_cont_param, "coursebook-link"), "Back to guide");
  return new $_mb_40($_mb_354(_cont_param.calls, 0));
}
function $_mb_396(_state) {
  const _State_0 = _state;
  const _cont_param = _State_0._0;
  $_mb_386(_cont_param, "report-review");
  _cont_param.refuse = true;
  $_mb_386(_cont_param, "report-download");
  $_mb_360($_mb_371(_cont_param, "report-status"), "could not be prepared");
  $_mb_354(_cont_param.downloads.len, 0);
  $_mb_357($_mb_159(_cont_param.body, "children.length"), 0);
  $_mb_352($_mb_369(_cont_param, "report-download"), true);
  $_mb_387(_cont_param);
  return new $_mb_40($_mb_354(_cont_param.revocations.len, 1));
}
function $_mb_397(_state) {
  const _State_0 = _state;
  const _cont_param = _State_0._0;
  $_mb_386(_cont_param, "report-review");
  $_mb_351($_mb_372(_cont_param), "");
  $_mb_352($_mb_369(_cont_param, "report-download"), true);
  $_mb_360($_mb_371(_cont_param, "report-status"), "could not be prepared");
  return new $_mb_40($_mb_354(_cont_param.downloads.len, 0));
}
(() => {
  $_mb_366();
  $_mb_367("actual page review and explicit download produce exactly the reviewed bytes without another fetch", (_cont, _err_cont) => {
    const _bind$3 = $_mb_384($_mb_68, undefined, -1, (_cont_param) => {
      let _err;
      _L: {
        const _bind$4 = $_mb_389(new $_mb_107(_cont_param, _cont, _err_cont));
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
    }, _err_cont);
    let _bind$4;
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _bind$4 = _ok._0;
    } else {
      return _bind$3;
    }
    if (_bind$4 === undefined) {
      return new $_mb_40(-1);
    } else {
      const _Some = _bind$4;
      const _payload = _Some;
      return $_mb_389(new $_mb_107(_payload, _cont, _err_cont));
    }
  });
  $_mb_367("section selection invalidates a preview and new review contains only the selected subset", (_cont, _err_cont) => {
    const _bind$3 = $_mb_384($_mb_68, undefined, -1, (_cont_param) => {
      let _err;
      _L: {
        const _bind$4 = $_mb_390(new $_mb_116(_cont_param));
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
    }, _err_cont);
    let _bind$4;
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _bind$4 = _ok._0;
    } else {
      return _bind$3;
    }
    if (_bind$4 === undefined) {
      return new $_mb_40(-1);
    } else {
      const _Some = _bind$4;
      const _payload = _Some;
      return $_mb_390(new $_mb_116(_payload));
    }
  });
  $_mb_367("cancel discards review without download or network and permits a deliberate new review", (_cont, _err_cont) => {
    const _bind$3 = $_mb_384($_mb_68, undefined, -1, (_cont_param) => {
      let _err;
      _L: {
        const _bind$4 = $_mb_391(new $_mb_117(_cont_param));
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
    }, _err_cont);
    let _bind$4;
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _bind$4 = _ok._0;
    } else {
      return _bind$3;
    }
    if (_bind$4 === undefined) {
      return new $_mb_40(-1);
    } else {
      const _Some = _bind$4;
      const _payload = _Some;
      return $_mb_391(new $_mb_117(_payload));
    }
  });
  $_mb_367("refresh invalidates old review immediately and failed refresh cannot export stale evidence", (_cont, _err_cont) => {
    const _bind$3 = $_mb_384($_mb_68, undefined, -1, (_cont_param) => {
      let _err;
      _L: {
        const _bind$4 = $_mb_392(new $_mb_110(_cont_param, _cont, _err_cont));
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
    }, _err_cont);
    let _bind$4;
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _bind$4 = _ok._0;
    } else {
      return _bind$3;
    }
    if (_bind$4 === undefined) {
      return new $_mb_40(-1);
    } else {
      const _Some = _bind$4;
      const _payload = _Some;
      return $_mb_392(new $_mb_110(_payload, _cont, _err_cont));
    }
  });
  $_mb_367("new successful refresh and repeated reviews never substitute a different downloaded observation", (_cont, _err_cont) => {
    const _bind$3 = $_mb_384($_mb_68, undefined, -1, (_cont_param) => {
      let _err;
      _L: {
        const _bind$4 = $_mb_393(new $_mb_113(_cont_param, _cont, _err_cont));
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
    }, _err_cont);
    let _bind$4;
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _bind$4 = _ok._0;
    } else {
      return _bind$3;
    }
    if (_bind$4 === undefined) {
      return new $_mb_40(-1);
    } else {
      const _Some = _bind$4;
      const _payload = _Some;
      return $_mb_393(new $_mb_113(_payload, _cont, _err_cont));
    }
  });
  $_mb_367("Chinese and English report controls are live translations and language refresh clears review", (_cont, _err_cont) => {
    const _bind$3 = $_mb_384($_mb_68, $_mb_169, -1, (_cont_param) => {
      let _err;
      _L: {
        const _bind$4 = $_mb_394(new $_mb_115(_cont_param, _cont, _err_cont));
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
    }, _err_cont);
    let _bind$4;
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _bind$4 = _ok._0;
    } else {
      return _bind$3;
    }
    if (_bind$4 === undefined) {
      return new $_mb_40(-1);
    } else {
      const _Some = _bind$4;
      const _payload = _Some;
      return $_mb_394(new $_mb_115(_payload, _cont, _err_cont));
    }
  });
  $_mb_367("disabled diagnostics offer a localized return path without reading diagnostics", (_cont, _err_cont) => {
    const _bind$3 = $_mb_384($_mb_68, $_mb_170, $_mb_171, (_cont_param) => {
      let _err;
      _L: {
        const _bind$4 = $_mb_395(new $_mb_118(_cont_param));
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
    }, _err_cont);
    let _bind$4;
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _bind$4 = _ok._0;
    } else {
      return _bind$3;
    }
    if (_bind$4 === undefined) {
      return new $_mb_40(-1);
    } else {
      const _Some = _bind$4;
      const _payload = _Some;
      return $_mb_395(new $_mb_118(_payload));
    }
  });
  $_mb_367("download failure discards the review, removes temporary link and reports no save success", (_cont, _err_cont) => {
    const _bind$3 = $_mb_384($_mb_68, undefined, -1, (_cont_param) => {
      let _err;
      _L: {
        const _bind$4 = $_mb_396(new $_mb_119(_cont_param));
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
    }, _err_cont);
    let _bind$4;
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _bind$4 = _ok._0;
    } else {
      return _bind$3;
    }
    if (_bind$4 === undefined) {
      return new $_mb_40(-1);
    } else {
      const _Some = _bind$4;
      const _payload = _Some;
      return $_mb_396(new $_mb_119(_payload));
    }
  });
  $_mb_367("page reports projection failure without exposing partial preview or creating a file", (_cont, _err_cont) => {
    const source = $_mb_362(undefined);
    $_mb_316($_mb_159(source, "diagnostics"), "generated_unix_ms", "bad");
    const _bind$3 = $_mb_383(source, "en", true, (_cont_param) => {
      let _err;
      _L: {
        const _bind$4 = $_mb_397(new $_mb_120(_cont_param));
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
    }, _err_cont);
    let _bind$4;
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _bind$4 = _ok._0;
    } else {
      return _bind$3;
    }
    if (_bind$4 === undefined) {
      return new $_mb_40(-1);
    } else {
      const _Some = _bind$4;
      const _payload = _Some;
      return $_mb_397(new $_mb_120(_payload));
    }
  });
  $_mb_337("report asset is ordered before the actual page script and included in existing container packaging", () => {
    const _p = $_mb_225($_mb_163, $_mb_172);
    let _tmp$2;
    if (_p === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$2 = _p$2;
    }
    const _tmp$3 = _tmp$2;
    const _p$2 = $_mb_225($_mb_163, $_mb_173);
    let _tmp$4;
    if (_p$2 === undefined) {
      _tmp$4 = $panic();
    } else {
      const _p$3 = _p$2;
      _tmp$4 = _p$3;
    }
    $_mb_352(_tmp$3 < _tmp$4, true);
    $_mb_360($_mb_153("Containerfile"), "COPY --chown=node:node admin-report.js ./");
    let _bind_buf = ["fetch(", "localStorage", "sessionStorage", "innerHTML", "XMLHttpRequest"];
    let _bind_len = 5;
    const _bind$3 = _bind_len;
    const _bind$4 = _bind_buf;
    let _tmp$5 = 0;
    while (true) {
      const _ = _tmp$5;
      if (_ < _bind$3) {
        const forbidden = _bind$4[_];
        $_mb_352($_mb_241($_mb_160, new $_mb_2(forbidden, 0, forbidden.length)), false);
        _tmp$5 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    $_mb_360($_mb_163, "data-report-content tabindex=\"0\"");
  });
  $_mb_337("speaker action prints only after click and tolerates missing controls", () => {
    const source = $_mb_153("speaker-script.js");
    const prints = new _M0TPB8MutLocalGiE(0);
    const click = new $_mb_104($_mb_350(new $_mb_12([], 0)));
    const window = $_mb_350(new $_mb_12([{ _0: "print", _1: $_mb_344(() => {
      prints.val = prints.val + 1 | 0;
    }) }], 1));
    const button = $_mb_350(new $_mb_12([{ _0: "addEventListener", _1: $_mb_344((event, callback) => {
      $_mb_351(event, "click");
      click.val = callback;
    }) }], 1));
    let _bind_buf = [false, true];
    let _bind_len = 2;
    const _bind$3 = _bind_len;
    const _bind$4 = _bind_buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$3) {
        const present = _bind$4[_];
        const doc = $_mb_350(new $_mb_12([{ _0: "querySelector", _1: $_mb_344((key) => {
          $_mb_351(key, "[data-print-script]");
          return present ? button : $_mb_152("null");
        }) }], 1));
        $_mb_336(source, $_mb_335($_mb_350(new $_mb_12([{ _0: "document", _1: doc }, { _0: "window", _1: window }], 2))));
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    $_mb_354(prints.val, 0);
    $_mb_320(click.val, []);
    $_mb_354(prints.val, 1);
  });
})();
