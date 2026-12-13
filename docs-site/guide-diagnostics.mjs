// Generated from docs-site/src/diagnostics by moon run docs-site/build.mbtx
import { createHash as createHash$2135, timingSafeEqual as timingSafeEqual$2169, createHmac as createHmac$2166 } from "node:crypto";
function $_mb_0(param0, param1, param2) {
  this.str = param0;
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
function $_mb_1(param0) {
  this.val = param0;
}
var $_mb_2 = () => {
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
var $_mb_3 = (x, radix) => {
  return x.toString(radix);
};
function $_mb_4(param0, param1) {
  this.f = param0;
  this.size_hint = param1;
}
function _M0TPB4IterGcE(param0, param1) {
  this.f = param0;
  this.size_hint = param1;
}
function $_mb_5(param0, param1) {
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
var $_mb_6 = (s, start, end, p) => {
  if (end - start < p.length) return -1;
  if (end === s.length) return s.indexOf(p, start);
  const i = s.substring(start, end).indexOf(p);
  return i < 0 ? i : start + i;
};
var $_mb_7 = (s, start, end) => start === 0 && end === s.length ? s : s.substring(start, end);
var $_mb_8 = (c) => String.fromCharCode(c);
function _M0TPB5ArrayGsE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function $_mb_9(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function $_mb_10(param0) {
  this.val = param0;
}
function $_mb_11() {}
$_mb_11.prototype.$tag = 0;
var $_mb_12 = new $_mb_11();
function $_mb_13(param0) {
  this._0 = param0;
}
$_mb_13.prototype.$tag = 1;
function $_mb_14(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB3MapGsiE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB3MapGsbE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB5EntryGsiE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGsbE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function $_mb_15(param0) {
  this.val = param0;
}
function $_mb_16(param0) {
  this.val = param0;
}
function $_mb_17(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB9ArrayViewGsE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPC13set3SetGsE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function $_mb_18(param0, param1, param2, param3, param4) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
}
var $_mb_19 = () => globalThis;
var $_mb_20 = (obj, key) => obj[key];
var $_mb_21 = (obj, key, value) => { obj[key] = value };
var $_mb_22 = (self, args) => self(...args);
var $_mb_23 = (self, key, args) => self[key](...args);
var $_mb_24 = (self, args) => new self(...args);
var $_mb_25 = () => new Object();
var $_mb_26 = () => null;
var $_mb_27 = (op, on_ok, on_error) => { try { on_ok(op()); } catch (e) { on_error(e); } };
var $_mb_28 = () => undefined;
function $_mb_29(param0) {
  this.val = param0;
}
function $_mb_30(param0) {
  this._0 = param0;
}
$_mb_30.prototype.$tag = 0;
function $_mb_31(param0) {
  this._0 = param0;
}
$_mb_31.prototype.$tag = 1;
function $_mb_32(param0) {
  this._0 = param0;
}
$_mb_32.prototype.$tag = 0;
function $_mb_33(param0) {
  this._0 = param0;
}
$_mb_33.prototype.$tag = 0;
function $_mb_34(param0) {
  this._0 = param0;
}
$_mb_34.prototype.$tag = 1;
var $_mb_35 = (value) => Object.is(typeof value, 'boolean');
var $_mb_36 = (n) => Object.is(n, null);
var $_mb_37 = (n) => Object.is(n, undefined);
var $_mb_38 = (n) => Object.is(typeof n, "string");
var $_mb_39 = (n) => Object.is(typeof n, "object");
function $_mb_40(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB8MutLocalGdE(param0) {
  this.val = param0;
}
function $_mb_41(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB8MutLocalGbE(param0) {
  this.val = param0;
}
function $_mb_42(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
var $_mb_43 = { method_0: $_mb_44, method_1: $_mb_45, method_2: $_mb_46, method_3: $_mb_47, method_4: $_mb_48, method_5: $_mb_49 };
var $_mb_50 = 0;
var $_mb_51 = 0;
var $_mb_52 = 0;
var $_mb_53 = 0;
var $_mb_54 = 0;
var $_mb_55 = 0;
var $_mb_56 = 0;
var $_mb_57 = 0;
var $_mb_58 = 0;
var $_mb_59 = $_mb_19();
const _p = $_mb_60();
var $_mb_61 = _p;
var $_mb_62 = 0;
var $_mb_63 = new $_mb_0(".", 0, 1);
var $_mb_64 = new $_mb_0("", 0, 0);
var $_mb_65 = new $_mb_0("\t\n\r ", 0, 4);
var _M0FPB4seed = $_mb_2();
var $_mb_66 = 20;
var $_mb_67 = 0;
var $_mb_68 = 0;
var $_mb_69 = new $_mb_0("\n", 0, 1);
function $_mb_70(self, start, end) {
  return new $_mb_0(self.str, self.start + start | 0, self.start + end | 0);
}
function $_mb_71(acc, input) {
  const _p$2 = (acc >>> 0) + ((Math.imul(input, -1028477379) | 0) >>> 0) | 0;
  return Math.imul(_p$2 << 17 | (_p$2 >>> 15 | 0), 668265263) | 0;
}
function $_mb_72(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function $_mb_73(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function $_mb_74(dst, dst_offset, src, src_offset, len) {
  $_mb_72(dst, dst_offset, src, src_offset, len);
}
function $_mb_75(dst, dst_offset, src, src_offset, len) {
  $_mb_73(dst, dst_offset, src, src_offset, len);
}
function $_mb_76(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  $_mb_74(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function $_mb_77(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  $_mb_75(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function $_mb_78(self, obj) {
  $_mb_79(obj, { self: self, method_table: $_mb_43 });
}
function $_mb_80(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp;
  if (allocate_len >= 0) {
    let _tmp$2;
    if (len >= 0) {
      let _tmp$3;
      const _p$2 = src.length;
      if (src_offset >= 0 && src_offset <= (_p$2 - len | 0)) {
        _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return $_mb_76(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = $_mb_81(8);
    const _p$2 = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    $_mb_78(_string_builder, allocate_len);
    const _p$3 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    $_mb_78(_string_builder, src_offset);
    const _p$4 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    $_mb_78(_string_builder, dst_offset);
    const _p$5 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    $_mb_78(_string_builder, len);
    const _p$6 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$6}`;
    $_mb_78(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function $_mb_82(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp;
  if (allocate_len >= 0) {
    let _tmp$2;
    if (len >= 0) {
      let _tmp$3;
      const _p$2 = src.length;
      if (src_offset >= 0 && src_offset <= (_p$2 - len | 0)) {
        _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return $_mb_77(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = $_mb_81(8);
    const _p$2 = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    $_mb_78(_string_builder, allocate_len);
    const _p$3 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    $_mb_78(_string_builder, src_offset);
    const _p$4 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    $_mb_78(_string_builder, dst_offset);
    const _p$5 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    $_mb_78(_string_builder, len);
    const _p$6 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$6}`;
    $_mb_78(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function $_mb_81(capacity) {
  return capacity >= 0 ? new $_mb_1("") : $panic("capacity must be non-negative");
}
function $_mb_47(self, ch) {
  self.val = `${self.val}${String.fromCodePoint(ch)}`;
}
function $_mb_44(self, str) {
  self.val = `${self.val}${str}`;
}
function $_mb_83(leading, trailing) {
  return (((Math.imul(leading - 55296 | 0, 1024) | 0) + trailing | 0) - 56320 | 0) + 65536 | 0;
}
function $_mb_84(self, index) {
  const c1 = self.charCodeAt(index);
  if (c1 >= 55296 && c1 <= 56319) {
    const c2 = self.charCodeAt(index + 1 | 0);
    return $_mb_83(c1, c2);
  } else {
    return c1;
  }
}
function $_mb_85(acc) {
  let acc$2 = acc;
  acc$2 = acc$2 ^ (acc$2 >>> 15 | 0);
  acc$2 = Math.imul(acc$2, -2048144777) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 13 | 0);
  acc$2 = Math.imul(acc$2, -1028477379) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 16 | 0);
  return acc$2;
}
function $_mb_86(acc) {
  return $_mb_85(acc);
}
function $_mb_48(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: $_mb_43 });
}
function $_mb_49(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: $_mb_43 });
}
function $_mb_87(self, start, end) {
  const len = self.length;
  let lo;
  if (start <= 0) {
    lo = 0;
  } else {
    if (start >= len) {
      lo = len;
    } else {
      let _tmp;
      const _p$2 = self.charCodeAt(start);
      if (_p$2 >= 56320 && _p$2 <= 57343) {
        const _p$3 = self.charCodeAt(start - 1 | 0);
        _tmp = _p$3 >= 55296 && _p$3 <= 56319;
      } else {
        _tmp = false;
      }
      if (_tmp) {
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
        let _tmp;
        const _p$2 = self.charCodeAt(_e);
        if (_p$2 >= 56320 && _p$2 <= 57343) {
          const _p$3 = self.charCodeAt(_e - 1 | 0);
          _tmp = _p$3 >= 55296 && _p$3 <= 56319;
        } else {
          _tmp = false;
        }
        if (_tmp) {
          hi = _e - 1 | 0;
        } else {
          hi = _e;
        }
      }
    }
  }
  return lo >= hi ? new $_mb_0(self, lo, lo) : new $_mb_0(self, lo, hi);
}
function $_mb_45(self, value, start, len) {
  $_mb_46(self, $_mb_87(value, start, start + len | 0));
}
function $_mb_79(self, logger) {
  logger.method_table.method_0(logger.self, $_mb_88(self));
}
function $_mb_89(self) {
  const _func = self.f;
  const result = _func();
  const _bind = self.size_hint;
  if (result === undefined) {
    self.size_hint = $_mb_51;
  } else {
    if (_bind === undefined) {
    } else {
      const _Some = _bind;
      const _n = _Some;
      self.size_hint = _n > 0 ? _n - 1 | 0 : $_mb_50;
    }
  }
  return result;
}
function _M0MPB4Iter4nextGcE(self) {
  const _func = self.f;
  const result = _func();
  const _bind = self.size_hint;
  if (result === -1) {
    self.size_hint = $_mb_53;
  } else {
    if (_bind === undefined) {
    } else {
      const _Some = _bind;
      const _n = _Some;
      self.size_hint = _n > 0 ? _n - 1 | 0 : $_mb_52;
    }
  }
  return result;
}
function $_mb_90(self) {
  const _func = self.f;
  const result = _func();
  const _bind = self.size_hint;
  if (result.$tag === 1) {
    if (_bind === undefined) {
    } else {
      const _Some = _bind;
      const _n = _Some;
      self.size_hint = _n > 0 ? _n - 1 | 0 : $_mb_54;
    }
  } else {
    self.size_hint = $_mb_55;
  }
  return result;
}
function $_mb_91(self, radix) {
  return $_mb_3(self, radix);
}
function $_mb_92(f, size_hint) {
  let size_hint$2;
  if (size_hint === undefined) {
    size_hint$2 = undefined;
  } else {
    const _Some = size_hint;
    const _n = _Some;
    size_hint$2 = _n > 0 ? _n : $_mb_56;
  }
  return new $_mb_4(f, size_hint$2);
}
function _M0MPB4Iter4IterGcE(f, size_hint) {
  let size_hint$2;
  if (size_hint === undefined) {
    size_hint$2 = undefined;
  } else {
    const _Some = size_hint;
    const _n = _Some;
    size_hint$2 = _n > 0 ? _n : $_mb_57;
  }
  return new _M0TPB4IterGcE(f, size_hint$2);
}
function $_mb_93(f, size_hint) {
  let size_hint$2;
  if (size_hint === undefined) {
    size_hint$2 = undefined;
  } else {
    const _Some = size_hint;
    const _n = _Some;
    size_hint$2 = _n > 0 ? _n : $_mb_58;
  }
  return new $_mb_5(f, size_hint$2);
}
function $_mb_94(length, value) {
  if (length <= 0) {
    return [];
  } else {
    const array = $make_array_len_and_init(length, value(0));
    let _tmp = 1;
    while (true) {
      const i = _tmp;
      if (i < length) {
        if (i >>> 0 < array.length) {
          array[i] = value(i);
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return array;
  }
}
function $_mb_95(length, value) {
  if (length <= 0) {
    return [];
  } else {
    const array = $make_array_len_and_init(length, value(0));
    let _tmp = 1;
    while (true) {
      const i = _tmp;
      if (i < length) {
        if (i >>> 0 < array.length) {
          array[i] = value(i);
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return array;
  }
}
function $_mb_96(self) {
  return self.str.substring(self.start, self.end);
}
function $_mb_97(self) {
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
          return $_mb_83(c1, c2);
        }
      }
      index.val = index.val + 1 | 0;
      return c1;
    } else {
      return -1;
    }
  }, undefined);
}
function $_mb_98(self, n, start_offset, end_offset) {
  let _tmp = end_offset;
  let _tmp$2 = 0;
  while (true) {
    const utf16_offset = _tmp;
    const char_count = _tmp$2;
    if ((utf16_offset - 1 | 0) >= start_offset && char_count < n) {
      const c = self.charCodeAt(utf16_offset - 1 | 0);
      if (c >= 56320 && c <= 57343) {
        _tmp = utf16_offset - 2 | 0;
        _tmp$2 = char_count + 1 | 0;
        continue;
      } else {
        _tmp = utf16_offset - 1 | 0;
        _tmp$2 = char_count + 1 | 0;
        continue;
      }
    } else {
      return char_count < n || utf16_offset < start_offset ? undefined : utf16_offset;
    }
  }
}
function $_mb_99(self, n, start_offset, end_offset) {
  if (start_offset >= 0 && start_offset <= end_offset) {
    let _tmp = start_offset;
    let _tmp$2 = 0;
    while (true) {
      const utf16_offset = _tmp;
      const char_count = _tmp$2;
      if (utf16_offset < end_offset && char_count < n) {
        const c = self.charCodeAt(utf16_offset);
        if (c >= 55296 && c <= 56319) {
          _tmp = utf16_offset + 2 | 0;
          _tmp$2 = char_count + 1 | 0;
          continue;
        } else {
          _tmp = utf16_offset + 1 | 0;
          _tmp$2 = char_count + 1 | 0;
          continue;
        }
      } else {
        return char_count < n || utf16_offset >= end_offset ? undefined : utf16_offset;
      }
    }
  } else {
    return $panic("Invalid start index");
  }
}
function $_mb_100(self, i, start, end) {
  let end$2;
  if (end === undefined) {
    end$2 = self.length;
  } else {
    const _Some = end;
    end$2 = _Some;
  }
  return i >= 0 ? $_mb_99(self, i, start, end$2) : $_mb_98(self, -i | 0, start, end$2);
}
function $_mb_46(self, str) {
  self.val = `${self.val}${$_mb_96(str)}`;
}
function $_mb_101(pattern) {
  const m = pattern.end - pattern.start | 0;
  const table = $make_array_len_and_init(m, 0);
  let k = 0;
  let _tmp = 1;
  while (true) {
    const i = _tmp;
    if (i < m) {
      const c = pattern.str.charCodeAt(pattern.start + i | 0);
      while (true) {
        if (k > 0 && c !== pattern.str.charCodeAt(pattern.start + k | 0)) {
          const _tmp$2 = k - 1 | 0;
          k = _tmp$2 >>> 0 < table.length ? table[_tmp$2] : $oob();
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
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return table;
}
function $_mb_102(target, pattern, start) {
  const n = target.end - target.start | 0;
  const m = pattern.end - pattern.start | 0;
  const table = $_mb_101(pattern);
  let k = 0;
  let _tmp = start;
  while (true) {
    const i = _tmp;
    if (i < n) {
      const c = target.str.charCodeAt(target.start + i | 0);
      while (true) {
        if (k > 0 && c !== pattern.str.charCodeAt(pattern.start + k | 0)) {
          const _tmp$2 = k - 1 | 0;
          k = _tmp$2 >>> 0 < table.length ? table[_tmp$2] : $oob();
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
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function $_mb_103(data, start, candidate_end, first, last_offset, last) {
  let _tmp = start;
  while (true) {
    const pos = _tmp;
    if (pos < candidate_end) {
      if (data.charCodeAt(pos) === first && data.charCodeAt(pos + last_offset | 0) === last) {
        return pos;
      }
      _tmp = pos + 1 | 0;
      continue;
    } else {
      return -1;
    }
  }
}
function $_mb_104(data, start, candidate_end, first, last_offset, last) {
  return $_mb_103(data, start, candidate_end, first, last_offset, last);
}
function $_mb_105(left, left_start, right, right_start, length) {
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < length) {
      if (left.charCodeAt(left_start + i | 0) !== right.charCodeAt(right_start + i | 0)) {
        return false;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function $_mb_106(target, pattern) {
  const target_len = target.end - target.start | 0;
  const pattern_len = pattern.end - pattern.start | 0;
  const target_start = target.start;
  const pattern_start = pattern.start;
  const last_offset = pattern_len - 1 | 0;
  const candidate_end = ((target_start + target_len | 0) - pattern_len | 0) + 1 | 0;
  const first = pattern.str.charCodeAt(pattern.start);
  const last = pattern.str.charCodeAt(pattern.start + last_offset | 0);
  const middle_len = last_offset - 1 | 0;
  let _tmp = target_start;
  let _tmp$2 = 0;
  while (true) {
    const pos = _tmp;
    const failures = _tmp$2;
    if (pos < candidate_end) {
      const found = $_mb_104(target.str, pos, candidate_end, first, last_offset, last);
      if (found < 0) {
        return undefined;
      }
      if ($_mb_105(target.str, found + 1 | 0, pattern.str, pattern_start + 1 | 0, middle_len)) {
        return found - target_start | 0;
      }
      const failures$2 = failures + 1 | 0;
      const scanned = found - target_start | 0;
      if (failures$2 > 64 || failures$2 > (4 + (scanned / 8 | 0) | 0)) {
        return $_mb_102(target, pattern, scanned + 1 | 0);
      }
      _tmp = found + 1 | 0;
      _tmp$2 = failures$2;
      continue;
    } else {
      return undefined;
    }
  }
}
function $_mb_107(target, pattern) {
  if ((pattern.end - pattern.start | 0) <= 250) {
    const target_start = target.start;
    const pattern_start = pattern.start;
    const found = $_mb_6(target.str, target_start, target_start + (target.end - target.start | 0) | 0, $_mb_7(pattern.str, pattern_start, pattern_start + (pattern.end - pattern.start | 0) | 0));
    return found < 0 ? undefined : found - target_start | 0;
  } else {
    return $_mb_106(target, pattern);
  }
}
function $_mb_108(data, start, end, code) {
  let _tmp = start;
  while (true) {
    const pos = _tmp;
    if (pos < end) {
      if (data.charCodeAt(pos) === code) {
        return pos;
      }
      _tmp = pos + 1 | 0;
      continue;
    } else {
      return -1;
    }
  }
}
function $_mb_109(data, start, end, code) {
  return (end - start | 0) <= 8 ? $_mb_108(data, start, end, code) : $_mb_6(data, start, end, $_mb_8(code));
}
function $_mb_110(target, start, end, code) {
  const target_start = target.start;
  const found = $_mb_109(target.str, target_start + start | 0, target_start + end | 0, code);
  return found < 0 ? -1 : found - target_start | 0;
}
function $_mb_111(self, code) {
  const found = $_mb_110(self, 0, self.end - self.start | 0, code);
  return found < 0 ? undefined : found;
}
function $_mb_112(self, str) {
  const pattern_len = str.end - str.start | 0;
  switch (pattern_len) {
    case 0: {
      return $_mb_62;
    }
    case 1: {
      return $_mb_111(self, str.str.charCodeAt(str.start));
    }
    default: {
      return pattern_len > (self.end - self.start | 0) ? undefined : $_mb_107(self, str);
    }
  }
}
function $_mb_113(self, pred) {
  const _p$2 = new $_mb_0(self, 0, self.length);
  const _p$3 = _p$2.str;
  const _p$4 = _p$2.start;
  const _p$5 = _p$2.end;
  let _tmp = _p$4;
  let _tmp$2 = 0;
  while (true) {
    const _p$6 = _tmp;
    const _p$7 = _tmp$2;
    if (_p$6 < _p$5) {
      let _p$8;
      let _p$9;
      _L: {
        const _p$10 = _p$3.charCodeAt(_p$6);
        if (_p$10 >= 55296 && _p$10 <= 56319 && (_p$6 + 1 | 0) < _p$5) {
          const _p$11 = _p$3.charCodeAt(_p$6 + 1 | 0);
          if (_p$11 >= 56320 && _p$11 <= 57343) {
            const _tmp$3 = _p$6 + 2 | 0;
            const _p$12 = (((Math.imul(_p$10 - 55296 | 0, 1024) | 0) + _p$11 | 0) - 56320 | 0) + 65536 | 0;
            _p$8 = _tmp$3;
            _p$9 = _p$12;
            break _L;
          } else {
            const _tmp$3 = _p$6 + 1 | 0;
            const _p$12 = _p$10;
            _p$8 = _tmp$3;
            _p$9 = _p$12;
            break _L;
          }
        } else {
          const _tmp$3 = _p$6 + 1 | 0;
          const _p$11 = _p$10;
          _p$8 = _tmp$3;
          _p$9 = _p$11;
          break _L;
        }
      }
      if (pred(_p$9)) {
        return _p$7;
      }
      _tmp = _p$8;
      const _p$10 = _p$9;
      _tmp$2 = _p$7 + (_p$10 <= 65535 ? 1 : 2) | 0;
      continue;
    } else {
      return undefined;
    }
  }
}
function $_mb_114(capacity) {
  return capacity >= 0 ? (capacity === 0 ? new _M0TPB5ArrayGsE([], 0) : new _M0TPB5ArrayGsE(new Array(capacity), 0)) : $panic("capacity must be non-negative");
}
function $_mb_115(capacity) {
  return capacity >= 0 ? (capacity === 0 ? new $_mb_9([], 0) : new $_mb_9(new Array(capacity), 0)) : $panic("capacity must be non-negative");
}
function $_mb_116(current, len, required) {
  if (required < len) {
    $panic("Array capacity overflow");
  }
  const start = current === 0 ? 8 : current;
  let _tmp = start;
  while (true) {
    const space = _tmp;
    if (space < required) {
      const next = Math.imul(space, 2) | 0;
      if (next <= space) {
        return required;
      }
      _tmp = next;
      continue;
    } else {
      return space;
    }
  }
}
function $_mb_117(self) {
  return self.buf.length;
}
function $_mb_118(self) {
  return self.buf.length;
}
function $_mb_119(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = $_mb_80(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function $_mb_120(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = $_mb_82(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function $_mb_121(self, required) {
  const old_cap = $_mb_117(self);
  const new_cap = $_mb_116(old_cap, self.len, required);
  $_mb_119(self, new_cap);
}
function $_mb_122(self, required) {
  const old_cap = $_mb_118(self);
  const new_cap = $_mb_116(old_cap, self.len, required);
  $_mb_120(self, new_cap);
}
function $_mb_123(self, value) {
  if (self.len === self.buf.length) {
    $_mb_121(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function $_mb_124(self, value) {
  if (self.len === self.buf.length) {
    $_mb_122(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function $_mb_125(str, start, end, code) {
  let _tmp = start;
  while (true) {
    const i = _tmp;
    if (i < end) {
      if (str.charCodeAt(i) === code) {
        return true;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function $_mb_126(str, start, end, code) {
  return $_mb_125(str, start, end, code);
}
function $_mb_127(self, code) {
  return $_mb_126(self.str, self.start, self.end, code);
}
function $_mb_128(chars) {
  let bits0 = 0;
  let bits1 = 0;
  let bits2 = 0;
  let bits3 = 0;
  const _bind = chars.str;
  const _bind$2 = chars.start;
  const _bind$3 = chars.end;
  let _tmp = _bind$2;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind$3) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$4 = _bind.charCodeAt(_string_index);
        if (_bind$4 >= 55296 && _bind$4 <= 56319 && (_string_index + 1 | 0) < _bind$3) {
          const _bind$5 = _bind.charCodeAt(_string_index + 1 | 0);
          if (_bind$5 >= 56320 && _bind$5 <= 57343) {
            const _tmp$2 = _string_index + 2 | 0;
            const _p$2 = (((Math.imul(_bind$4 - 55296 | 0, 1024) | 0) + _bind$5 | 0) - 56320 | 0) + 65536 | 0;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p$2;
            break _L;
          } else {
            const _tmp$2 = _string_index + 1 | 0;
            const _p$2 = _bind$4;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p$2;
            break _L;
          }
        } else {
          const _tmp$2 = _string_index + 1 | 0;
          const _p$2 = _bind$4;
          _decoded_next_string_index = _tmp$2;
          _decoded_char = _p$2;
          break _L;
        }
      }
      const code = _decoded_char;
      if (code >>> 0 < 128 >>> 0) {
        const bit = 1 << (code & 31);
        const _bind$4 = code >>> 5 | 0;
        switch (_bind$4) {
          case 0: {
            bits0 = bits0 | bit;
            break;
          }
          case 1: {
            bits1 = bits1 | bit;
            break;
          }
          case 2: {
            bits2 = bits2 | bit;
            break;
          }
          default: {
            bits3 = bits3 | bit;
          }
        }
      } else {
        return undefined;
      }
      _tmp = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  return { _0: bits0, _1: bits1, _2: bits2, _3: bits3 };
}
function $_mb_129(bits0, bits1, bits2, bits3, code) {
  if (code >>> 0 < 128 >>> 0) {
    const bit = 1 << (code & 31);
    const _bind = code >>> 5 | 0;
    switch (_bind) {
      case 0: {
        return (bits0 & bit) !== 0;
      }
      case 1: {
        return (bits1 & bit) !== 0;
      }
      case 2: {
        return (bits2 & bit) !== 0;
      }
      default: {
        return (bits3 & bit) !== 0;
      }
    }
  } else {
    return false;
  }
}
function $_mb_130(str, start, end, bits0, bits1, bits2, bits3) {
  let _tmp = start;
  while (true) {
    const pos = _tmp;
    let _tmp$2;
    if (pos < end) {
      const _p$2 = str.charCodeAt(pos);
      _tmp$2 = $_mb_129(bits0, bits1, bits2, bits3, _p$2);
    } else {
      _tmp$2 = false;
    }
    if (_tmp$2) {
      _tmp = pos + 1 | 0;
      continue;
    } else {
      return pos;
    }
  }
}
function $_mb_131(str, start, end, bits0, bits1, bits2, bits3) {
  let _tmp = end;
  while (true) {
    const pos = _tmp;
    let _tmp$2;
    if (pos > start) {
      const _p$2 = str.charCodeAt(pos - 1 | 0);
      _tmp$2 = $_mb_129(bits0, bits1, bits2, bits3, _p$2);
    } else {
      _tmp$2 = false;
    }
    if (_tmp$2) {
      _tmp = pos - 1 | 0;
      continue;
    } else {
      return pos;
    }
  }
}
function $_mb_132(str, start, end, _chars, bits0, bits1, bits2, bits3) {
  return $_mb_130(str, start, end, bits0, bits1, bits2, bits3);
}
function $_mb_133(str, start, end, _chars, bits0, bits1, bits2, bits3) {
  return $_mb_131(str, start, end, bits0, bits1, bits2, bits3);
}
function $_mb_134(self, c) {
  const len = self.end - self.start | 0;
  if (len > 0) {
    const c$2 = c;
    if (c$2 >= 0 && c$2 <= 65535) {
      return $_mb_127(self, c$2 & 65535);
    } else {
      if (c$2 < 0) {
        return false;
      } else {
        if (len >= 2) {
          const adj = c$2 - 65536 | 0;
          const high = 55296 + (adj >> 10) | 0;
          if (high <= 65535) {
            const high$2 = high & 65535;
            const low = (56320 + (adj & 1023) | 0) & 65535;
            let _tmp = 0;
            while (true) {
              const i = _tmp;
              if (i < (len - 1 | 0)) {
                if (self.str.charCodeAt(self.start + i | 0) === high$2) {
                  if (self.str.charCodeAt(self.start + (i + 1 | 0) | 0) === low) {
                    return true;
                  }
                  _tmp = i + 2 | 0;
                  continue;
                }
                _tmp = i + 1 | 0;
                continue;
              } else {
                break;
              }
            }
          } else {
            return false;
          }
        } else {
          return false;
        }
      }
    }
    return false;
  } else {
    return false;
  }
}
function $_mb_135(self, chars) {
  let _tmp = self;
  while (true) {
    const x = _tmp;
    if ((x.end - x.start | 0) === 0) {
      return x;
    } else {
      const _c = $_mb_84(x.str, $_mb_100(x.str, 0, x.start, x.end));
      const _tmp$2 = x.str;
      const _bind = $_mb_100(x.str, 1, x.start, x.end);
      let _tmp$3;
      if (_bind === undefined) {
        _tmp$3 = x.end;
      } else {
        const _Some = _bind;
        _tmp$3 = _Some;
      }
      const _x = new $_mb_0(_tmp$2, _tmp$3, x.end);
      if ($_mb_134(chars, _c)) {
        _tmp = _x;
        continue;
      } else {
        return x;
      }
    }
  }
}
function $_mb_136(self, chars) {
  let _tmp = self;
  while (true) {
    const x = _tmp;
    if ((x.end - x.start | 0) === 0) {
      return x;
    } else {
      const _c = $_mb_84(x.str, $_mb_100(x.str, -1, x.start, x.end));
      const _x = new $_mb_0(x.str, x.start, $_mb_100(x.str, -1, x.start, x.end));
      if ($_mb_134(chars, _c)) {
        _tmp = _x;
        continue;
      } else {
        return x;
      }
    }
  }
}
function $_mb_137(self, chars) {
  const _bind = $_mb_128(chars);
  if (_bind === undefined) {
    return $_mb_136($_mb_135(self, chars), chars);
  } else {
    const _Some = _bind;
    const _x = _Some;
    const _bits0 = _x._0;
    const _bits1 = _x._1;
    const _bits2 = _x._2;
    const _bits3 = _x._3;
    const start = $_mb_132(self.str, self.start, self.end, chars, _bits0, _bits1, _bits2, _bits3);
    const end = $_mb_133(self.str, start, self.end, chars, _bits0, _bits1, _bits2, _bits3);
    return new $_mb_0(self.str, start, end);
  }
}
function $_mb_138(self, chars) {
  return $_mb_137(new $_mb_0(self, 0, self.length), chars);
}
function $_mb_139(self, chars$46$opt) {
  let chars;
  if (chars$46$opt === undefined) {
    chars = $_mb_65;
  } else {
    const _Some = chars$46$opt;
    chars = _Some;
  }
  return $_mb_138(self, chars);
}
function $_mb_140(self, f) {
  return new $_mb_4(() => {
    const _bind = _M0MPB4Iter4nextGcE(self);
    if (_bind === -1) {
      return undefined;
    } else {
      const _Some = _bind;
      const _x = _Some;
      return f(_x);
    }
  }, self.size_hint);
}
function $_mb_141(self) {
  return String.fromCodePoint(self);
}
function $_mb_142(self, sep) {
  const sep_len = sep.end - sep.start | 0;
  if (sep_len === 0) {
    return $_mb_140($_mb_97(self), (c) => {
      const _bind = $_mb_141(c);
      return new $_mb_0(_bind, 0, _bind.length);
    });
  }
  const remaining = new $_mb_10(self);
  return $_mb_92(() => {
    const _bind = remaining.val;
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _view = _Some;
      const _bind$2 = $_mb_112(_view, sep);
      if (_bind$2 === undefined) {
        remaining.val = undefined;
        return _view;
      } else {
        const _Some$2 = _bind$2;
        const _end = _Some$2;
        remaining.val = $_mb_70(_view, _end + sep_len | 0, _view.end - _view.start | 0);
        return $_mb_70(_view, 0, _end);
      }
    }
  }, undefined);
}
function $_mb_143(self, sep) {
  return $_mb_142(new $_mb_0(self, 0, self.length), sep);
}
function $_mb_144(self) {
  const _bind = self.size_hint;
  let result;
  if (_bind === undefined) {
    result = new _M0TPB5ArrayGsE([], 0);
  } else {
    const _Some = _bind;
    const _n = _Some;
    result = $_mb_114(_n);
  }
  while (true) {
    const _bind$2 = $_mb_89(self);
    if (_bind$2 === undefined) {
      break;
    } else {
      const _Some = _bind$2;
      const _x = _Some;
      $_mb_123(result, _x);
      continue;
    }
  }
  return result;
}
function $_mb_145(self) {
  const _bind = self.size_hint;
  let result;
  if (_bind === undefined) {
    result = new $_mb_9([], 0);
  } else {
    const _Some = _bind;
    const _n = _Some;
    result = $_mb_115(_n);
  }
  while (true) {
    const _bind$2 = $_mb_90(self);
    if (_bind$2.$tag === 1) {
      const _Some = _bind$2;
      const _x = _Some._0;
      $_mb_124(result, _x);
      continue;
    } else {
      break;
    }
  }
  return result;
}
function $_mb_146(self) {
  return self >= 65 && self <= 90;
}
function $_mb_147(self) {
  const _bind = $_mb_113(self, (c) => $_mb_146(c));
  if (_bind === undefined) {
    return self;
  } else {
    const _Some = _bind;
    const _idx = _Some;
    const buf = $_mb_81(self.length);
    const head = new $_mb_0(self, 0, _idx);
    $_mb_45(buf, head.str, head.start, _idx);
    const _bind_end = self.length;
    let _tmp = _idx;
    while (true) {
      const _string_index = _tmp;
      if (_string_index < _bind_end) {
        let _decoded_next_string_index;
        let _decoded_char;
        _L: {
          const _bind$2 = self.charCodeAt(_string_index);
          if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind_end) {
            const _bind$3 = self.charCodeAt(_string_index + 1 | 0);
            if (_bind$3 >= 56320 && _bind$3 <= 57343) {
              const _tmp$2 = _string_index + 2 | 0;
              const _p$2 = (((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0;
              _decoded_next_string_index = _tmp$2;
              _decoded_char = _p$2;
              break _L;
            } else {
              const _tmp$2 = _string_index + 1 | 0;
              const _p$2 = _bind$2;
              _decoded_next_string_index = _tmp$2;
              _decoded_char = _p$2;
              break _L;
            }
          } else {
            const _tmp$2 = _string_index + 1 | 0;
            const _p$2 = _bind$2;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p$2;
            break _L;
          }
        }
        if ($_mb_146(_decoded_char)) {
          $_mb_47(buf, _decoded_char + 32 | 0);
        } else {
          $_mb_47(buf, _decoded_char);
        }
        _tmp = _decoded_next_string_index;
        continue;
      } else {
        break;
      }
    }
    return buf.val;
  }
}
function $_mb_148(self) {
  return self >= 97 && self <= 122;
}
function $_mb_149(self) {
  const _bind = $_mb_113(self, (c) => $_mb_148(c));
  if (_bind === undefined) {
    return self;
  } else {
    const _Some = _bind;
    const _idx = _Some;
    const buf = $_mb_81(self.length);
    const head = new $_mb_0(self, 0, _idx);
    $_mb_45(buf, head.str, head.start, _idx);
    const _bind_end = self.length;
    let _tmp = _idx;
    while (true) {
      const _string_index = _tmp;
      if (_string_index < _bind_end) {
        let _decoded_next_string_index;
        let _decoded_char;
        _L: {
          const _bind$2 = self.charCodeAt(_string_index);
          if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind_end) {
            const _bind$3 = self.charCodeAt(_string_index + 1 | 0);
            if (_bind$3 >= 56320 && _bind$3 <= 57343) {
              const _tmp$2 = _string_index + 2 | 0;
              const _p$2 = (((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0;
              _decoded_next_string_index = _tmp$2;
              _decoded_char = _p$2;
              break _L;
            } else {
              const _tmp$2 = _string_index + 1 | 0;
              const _p$2 = _bind$2;
              _decoded_next_string_index = _tmp$2;
              _decoded_char = _p$2;
              break _L;
            }
          } else {
            const _tmp$2 = _string_index + 1 | 0;
            const _p$2 = _bind$2;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p$2;
            break _L;
          }
        }
        if ($_mb_148(_decoded_char)) {
          $_mb_47(buf, _decoded_char - 32 | 0);
        } else {
          $_mb_47(buf, _decoded_char);
        }
        _tmp = _decoded_next_string_index;
        continue;
      } else {
        break;
      }
    }
    return buf.val;
  }
}
function $_mb_150(self) {
  return new $_mb_0(self, 0, self.length);
}
function $_mb_151(parts, separator) {
  if ((parts.end - parts.start | 0) === 0) {
    return "";
  } else {
    if ((parts.end - parts.start | 0) === 1) {
      const _one = parts.buf[parts.start];
      return $_mb_96($_mb_150(_one));
    } else {
      const _first = parts.buf[parts.start];
      const _x_buf = parts.buf;
      const _x_start = 1 + parts.start | 0;
      const _x_end = parts.end;
      const separator$2 = $_mb_96(separator);
      let result = $_mb_96($_mb_150(_first));
      const _bind = _x_end - _x_start | 0;
      let _tmp = 0;
      while (true) {
        const _ = _tmp;
        if (_ < _bind) {
          const part = _x_buf[_x_start + _ | 0];
          result = `${result}${separator$2}`;
          result = `${result}${$_mb_96($_mb_150(part))}`;
          _tmp = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return result;
    }
  }
}
function $_mb_88(self) {
  return $_mb_91(self, 10);
}
function $_mb_152(self) {
  const i = new _M0TPB8MutLocalGiE(0);
  const len = self.end - self.start | 0;
  return $_mb_93(() => {
    if (i.val < len) {
      const elem = self.buf[self.start + i.val | 0];
      i.val = i.val + 1 | 0;
      return new $_mb_13(elem);
    } else {
      return $_mb_12;
    }
  }, len);
}
function $_mb_153(self) {
  return $_mb_152(new $_mb_14(self.buf, 0, self.len));
}
function $_mb_154(len) {
  return new _M0TPB5ArrayGsE(new Array(len), len);
}
function $_mb_155(len) {
  return new $_mb_9(new Array(len), len);
}
function $_mb_156(self, separator) {
  return $_mb_151(self, separator);
}
function $_mb_157(self, default$$) {
  if (self === undefined) {
    return default$$;
  } else {
    const _Some = self;
    const _t = _Some;
    return _t;
  }
}
function $_mb_158(self, default$$) {
  if (self === -1) {
    return default$$;
  } else {
    const _Some = self;
    const _t = _Some;
    return _t;
  }
}
function $_mb_159(capacity) {
  return (Math.imul(capacity / 16 | 0, 13) | 0) + ((Math.imul(capacity % 16 | 0, 13) | 0) / 16 | 0) | 0;
}
function $_mb_160(self) {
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
function _M0FPB8new__mapGsiE(capacity) {
  const capacity$2 = $_mb_160(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = $_mb_159(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGsiE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB8new__mapGsbE(capacity) {
  const capacity$2 = $_mb_160(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = $_mb_159(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGsbE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function $_mb_161(length) {
  if (length <= $_mb_159(1073741824)) {
    let capacity = $_mb_160(length);
    if (length > $_mb_159(capacity)) {
      capacity = Math.imul(capacity, 2) | 0;
    }
    return capacity;
  } else {
    return $panic("Map capacity overflow");
  }
}
function $_mb_162(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p$2 = _bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob();
    let _tmp$2;
    if (_p$2 === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$3 = _p$2;
      _tmp$2 = _p$3;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function $_mb_163(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p$2 = _bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob();
    let _tmp$2;
    if (_p$2 === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$3 = _p$2;
      _tmp$2 = _p$3;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function $_mb_164(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function $_mb_165(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function $_mb_166(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      $_mb_164(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        $_mb_164(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function $_mb_167(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      $_mb_165(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        $_mb_165(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function $_mb_168(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      $_mb_162(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        $_mb_166(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        $_mb_162(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function $_mb_169(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      $_mb_163(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        $_mb_167(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        $_mb_163(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map4growGsiE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = $_mb_159(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      $_mb_168(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map4growGsbE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = $_mb_159(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      $_mb_169(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function $_mb_170(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGsiE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsiE(_bind$2, _bind$3, psl, hash, key, value);
      $_mb_162(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGsiE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        $_mb_166(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsiE(_bind$2, _bind$3, psl, hash, key, value);
        $_mb_162(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function $_mb_171(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGsbE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsbE(_bind$2, _bind$3, psl, hash, key, value);
      $_mb_163(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGsbE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        $_mb_167(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsbE(_bind$2, _bind$3, psl, hash, key, value);
        $_mb_163(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3setGsiE(self, key, value) {
  $_mb_170(self, key, value, $_mb_172(key));
}
function _M0MPB3Map3setGsbE(self, key, value) {
  $_mb_171(self, key, value, $_mb_172(key));
}
function _M0MPB3Map3MapGsiE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : $_mb_161(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? $_mb_161(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGsiE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsiE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsbE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : $_mb_161(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? $_mb_161(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGsbE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsbE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3getGsiE(self, key) {
  const hash = $_mb_172(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGsbE(self, key) {
  const hash = $_mb_172(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return -1;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return -1;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map2atGsiE(self, key) {
  const hash = $_mb_172(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      $panic();
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i <= _entry.psl) {
        _tmp = i + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      } else {
        $panic();
      }
    }
    continue;
  }
}
function _M0MPB3Map2atGsbE(self, key) {
  const hash = $_mb_172(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      $panic();
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i <= _entry.psl) {
        _tmp = i + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      } else {
        $panic();
      }
    }
    continue;
  }
}
function _M0MPB3Map4keysGsiE(self) {
  const curr_entry = new $_mb_15(self.head);
  const len = self.size;
  const remaining = new _M0TPB8MutLocalGiE(len);
  return $_mb_92(() => {
    _L: {
      if (remaining.val > 0) {
        const _bind = curr_entry.val;
        if (_bind === undefined) {
          break _L;
        } else {
          const _Some = _bind;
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
function _M0MPB3Map4keysGsbE(self) {
  const curr_entry = new $_mb_16(self.head);
  const len = self.size;
  const remaining = new _M0TPB8MutLocalGiE(len);
  return $_mb_92(() => {
    _L: {
      if (remaining.val > 0) {
        const _bind = curr_entry.val;
        if (_bind === undefined) {
          break _L;
        } else {
          const _Some = _bind;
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
function $_mb_173(self, f) {
  return $_mb_92(() => {
    while (true) {
      const _bind = $_mb_89(self);
      if (_bind === undefined) {
        return undefined;
      } else {
        const _Some = _bind;
        const _x = _Some;
        if (f(_x)) {
          return _x;
        }
        continue;
      }
    }
  }, undefined);
}
function $_mb_174(self, n) {
  const remaining = new _M0TPB8MutLocalGiE(n);
  const _bind = self.size_hint;
  let size_hint;
  if (_bind === undefined) {
    size_hint = n <= 0 ? $_mb_68 : undefined;
  } else {
    const _Some = _bind;
    if (n <= 0) {
      size_hint = $_mb_67;
    } else {
      const _len = _Some;
      size_hint = n < _len ? n : _len;
    }
  }
  return new $_mb_5(() => {
    if (remaining.val > 0) {
      const result = $_mb_90(self);
      if (result.$tag === 1) {
        remaining.val = remaining.val - 1 | 0;
      }
      return result;
    } else {
      return $_mb_12;
    }
  }, size_hint);
}
function $_mb_172(self) {
  let acc = (_M0FPB4seed >>> 0) + (374761393 >>> 0) | 0;
  const _bind = self.length;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < _bind) {
      acc = (acc >>> 0) + (4 >>> 0) | 0;
      const v = self.charCodeAt(i);
      acc = $_mb_71(acc, v);
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return $_mb_86(acc);
}
function $_mb_175(arr, i, j) {
  const temp = arr.buf[arr.start + i | 0];
  arr.buf[arr.start + i | 0] = arr.buf[arr.start + j | 0];
  arr.buf[arr.start + j | 0] = temp;
}
function $_mb_176(arr, start, end) {
  const _bind = arr.end - arr.start | 0;
  if (start < 0 || (start > end || end > _bind)) {
    $panic();
  }
  return new $_mb_17(arr.buf, start + arr.start | 0, end + arr.start | 0);
}
function $_mb_177(arr) {
  const len = arr.end - arr.start | 0;
  const mid_len = len / 2 | 0;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < mid_len) {
      const j = (len - i | 0) - 1 | 0;
      const temp = arr.buf[arr.start + i | 0];
      arr.buf[arr.start + i | 0] = arr.buf[arr.start + j | 0];
      arr.buf[arr.start + j | 0] = temp;
      _tmp = i + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function $_mb_178(len) {
  let _tmp = len;
  let _tmp$2 = 0;
  while (true) {
    const len$2 = _tmp;
    const limit = _tmp$2;
    if (len$2 > 0) {
      _tmp = len$2 / 2 | 0;
      _tmp$2 = limit + 1 | 0;
      continue;
    } else {
      return limit;
    }
  }
}
function $_mb_179(arr, cmp) {
  const _bind = arr.end - arr.start | 0;
  let _tmp = 1;
  while (true) {
    const i = _tmp;
    if (i < _bind) {
      let _tmp$2 = i;
      while (true) {
        const j = _tmp$2;
        if (j > 0 && cmp(arr.buf[arr.start + (j - 1 | 0) | 0], arr.buf[arr.start + j | 0]) > 0) {
          $_mb_175(arr, j, j - 1 | 0);
          _tmp$2 = j - 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function $_mb_180(_env, a, b) {
  const swaps = _env._2;
  const cmp = _env._1;
  const arr = _env._0;
  if (cmp(arr.buf[arr.start + a | 0], arr.buf[arr.start + b | 0]) > 0) {
    $_mb_175(arr, a, b);
    swaps.val = swaps.val + 1 | 0;
    return;
  } else {
    return;
  }
}
function $_mb_181(_env, a, b, c) {
  $_mb_180(_env, a, b);
  $_mb_180(_env, b, c);
  $_mb_180(_env, a, b);
}
function $_mb_182(arr, cmp) {
  const len = arr.end - arr.start | 0;
  const swaps = new _M0TPB8MutLocalGiE(0);
  const b = Math.imul(len / 4 | 0, 2) | 0;
  if (len >= 8) {
    const a = Math.imul(len / 4 | 0, 1) | 0;
    const c = Math.imul(len / 4 | 0, 3) | 0;
    const _env = { _0: arr, _1: cmp, _2: swaps };
    if (len > 50) {
      $_mb_181(_env, a - 1 | 0, a, a + 1 | 0);
      $_mb_181(_env, b - 1 | 0, b, b + 1 | 0);
      $_mb_181(_env, c - 1 | 0, c, c + 1 | 0);
    }
    $_mb_181(_env, a, b, c);
  }
  if (swaps.val === 12) {
    $_mb_177(arr);
    return { _0: (len - b | 0) - 1 | 0, _1: true };
  } else {
    return { _0: b, _1: swaps.val === 0 };
  }
}
function $_mb_183(arr, index, cmp) {
  const len = arr.end - arr.start | 0;
  let _tmp = index;
  let _tmp$2 = (Math.imul(index, 2) | 0) + 1 | 0;
  while (true) {
    const index$2 = _tmp;
    const child = _tmp$2;
    if (child < len) {
      const child$2 = (child + 1 | 0) < len && cmp(arr.buf[arr.start + child | 0], arr.buf[arr.start + (child + 1 | 0) | 0]) < 0 ? child + 1 | 0 : child;
      if (cmp(arr.buf[arr.start + index$2 | 0], arr.buf[arr.start + child$2 | 0]) >= 0) {
        return undefined;
      }
      $_mb_175(arr, index$2, child$2);
      _tmp = child$2;
      _tmp$2 = (Math.imul(child$2, 2) | 0) + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function $_mb_184(arr, cmp) {
  const len = arr.end - arr.start | 0;
  const _bind = len / 2 | 0;
  let _tmp = _bind - 1 | 0;
  let _tmp$2 = _bind > 0;
  while (true) {
    const i = _tmp;
    const _more = _tmp$2;
    if (_more) {
      $_mb_183(arr, i, cmp);
      _tmp = i - 1 | 0;
      _tmp$2 = i > 0;
      continue;
    } else {
      break;
    }
  }
  let _tmp$3 = len - 1 | 0;
  let _tmp$4 = len > 1;
  while (true) {
    const i = _tmp$3;
    const _more = _tmp$4;
    if (_more) {
      $_mb_175(arr, 0, i);
      $_mb_183($_mb_176(arr, 0, i), 0, cmp);
      _tmp$3 = i - 1 | 0;
      _tmp$4 = i > 1;
      continue;
    } else {
      return;
    }
  }
}
function $_mb_185(arr, cmp, pivot_index) {
  $_mb_175(arr, pivot_index, (arr.end - arr.start | 0) - 1 | 0);
  const pivot = arr.buf[arr.start + ((arr.end - arr.start | 0) - 1 | 0) | 0];
  const _bind = (arr.end - arr.start | 0) - 1 | 0;
  let _tmp = 0;
  let _tmp$2 = 0;
  let _tmp$3 = true;
  while (true) {
    const j = _tmp;
    const i = _tmp$2;
    const partitioned = _tmp$3;
    if (j < _bind) {
      if (cmp(arr.buf[arr.start + j | 0], pivot) < 0) {
        if (i !== j) {
          $_mb_175(arr, i, j);
          _tmp = j + 1 | 0;
          _tmp$2 = i + 1 | 0;
          _tmp$3 = false;
          continue;
        } else {
          _tmp = j + 1 | 0;
          _tmp$2 = i + 1 | 0;
          continue;
        }
      } else {
        _tmp = j + 1 | 0;
        continue;
      }
    } else {
      $_mb_175(arr, i, (arr.end - arr.start | 0) - 1 | 0);
      return { _0: i, _1: partitioned };
    }
  }
}
function $_mb_186(arr, cmp) {
  const _bind = arr.end - arr.start | 0;
  let _tmp = 1;
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp;
    const tries = _tmp$2;
    if (i < _bind) {
      let sorted;
      let _tmp$3 = i;
      let _tmp$4 = true;
      while (true) {
        const j = _tmp$3;
        const sorted$2 = _tmp$4;
        if (j > 0 && cmp(arr.buf[arr.start + (j - 1 | 0) | 0], arr.buf[arr.start + j | 0]) > 0) {
          $_mb_175(arr, j, j - 1 | 0);
          _tmp$3 = j - 1 | 0;
          _tmp$4 = false;
          continue;
        } else {
          sorted = sorted$2;
          break;
        }
      }
      if (!sorted) {
        const tries$2 = tries + 1 | 0;
        if (tries$2 > 8) {
          return false;
        }
        _tmp = i + 1 | 0;
        _tmp$2 = tries$2;
        continue;
      } else {
        _tmp = i + 1 | 0;
        continue;
      }
    } else {
      return true;
    }
  }
}
function $_mb_187(arr, cmp, pred, limit) {
  let _tmp = limit;
  let _tmp$2 = arr;
  let _tmp$3 = pred;
  let _tmp$4 = true;
  let _tmp$5 = true;
  while (true) {
    const limit$2 = _tmp;
    const arr$2 = _tmp$2;
    const pred$2 = _tmp$3;
    const was_partitioned = _tmp$4;
    const balanced = _tmp$5;
    const len = arr$2.end - arr$2.start | 0;
    if (len <= 16) {
      if (len >= 2) {
        $_mb_179(arr$2, cmp);
      }
      return undefined;
    }
    if (limit$2 === 0) {
      $_mb_184(arr$2, cmp);
      return undefined;
    }
    const _bind = $_mb_182(arr$2, cmp);
    const _pivot_index = _bind._0;
    const _likely_sorted = _bind._1;
    if (was_partitioned && (balanced && _likely_sorted)) {
      if ($_mb_186(arr$2, cmp)) {
        return undefined;
      }
    }
    const _bind$2 = $_mb_185(arr$2, cmp, _pivot_index);
    const _pivot = _bind$2._0;
    const _partitioned = _bind$2._1;
    const _p$2 = len - _pivot | 0;
    const balanced$2 = (_pivot > _p$2 ? _p$2 : _pivot) >= (len / 8 | 0);
    const limit$3 = !balanced$2 ? limit$2 - 1 | 0 : limit$2;
    if (pred$2 === undefined) {
    } else {
      const _Some = pred$2;
      const _p$3 = _Some;
      if (cmp(_p$3, arr$2.buf[arr$2.start + _pivot | 0]) === 0) {
        let i;
        let _tmp$6 = _pivot;
        while (true) {
          const i$2 = _tmp$6;
          if (i$2 < len && cmp(_p$3, arr$2.buf[arr$2.start + i$2 | 0]) === 0) {
            _tmp$6 = i$2 + 1 | 0;
            continue;
          } else {
            i = i$2;
            break;
          }
        }
        _tmp = limit$3;
        _tmp$2 = $_mb_176(arr$2, i, len);
        _tmp$4 = _partitioned;
        _tmp$5 = balanced$2;
        continue;
      }
    }
    const left = $_mb_176(arr$2, 0, _pivot);
    const right = $_mb_176(arr$2, _pivot + 1 | 0, len);
    if ((left.end - left.start | 0) < (right.end - right.start | 0)) {
      $_mb_187(left, cmp, pred$2, limit$3);
      _tmp = limit$3;
      _tmp$2 = right;
      _tmp$3 = arr$2.buf[arr$2.start + _pivot | 0];
      _tmp$4 = _partitioned;
      _tmp$5 = balanced$2;
      continue;
    } else {
      $_mb_187(right, cmp, arr$2.buf[arr$2.start + _pivot | 0], limit$3);
      _tmp = limit$3;
      _tmp$2 = left;
      _tmp$4 = _partitioned;
      _tmp$5 = balanced$2;
      continue;
    }
  }
}
function $_mb_188(self, cmp) {
  $_mb_187(self, cmp, undefined, $_mb_178(self.end - self.start | 0));
}
function $_mb_189(self, cmp) {
  const _bind = self.len;
  $_mb_188(new $_mb_17(self.buf, 0, _bind), cmp);
}
function $_mb_190(self, value) {
  const _bind = self.len;
  const _bind$2 = self.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const v = _bind$2[_];
      if (v === value) {
        return true;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      return false;
    }
  }
}
function $_mb_191(self, separator) {
  return $_mb_156(new _M0TPB9ArrayViewGsE(self.buf, 0, self.len), separator);
}
function $_mb_192(capacity) {
  return (Math.imul(capacity / 16 | 0, 13) | 0) + ((Math.imul(capacity % 16 | 0, 13) | 0) / 16 | 0) | 0;
}
function $_mb_193(capacity) {
  const capacity$2 = $_mb_160(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = $_mb_192(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPC13set3SetGsE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function $_mb_194(length) {
  if (length <= $_mb_192(1073741824)) {
    let capacity = $_mb_160(length);
    if (length > $_mb_192(capacity)) {
      capacity = Math.imul(capacity, 2) | 0;
    }
    return capacity;
  } else {
    return $panic("Set capacity overflow");
  }
}
function $_mb_195(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p$2 = _bind >>> 0 < _tmp.length ? _tmp[_bind] : $oob();
    let _tmp$2;
    if (_p$2 === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$3 = _p$2;
      _tmp$2 = _p$3;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function $_mb_196(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function $_mb_197(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      $_mb_196(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        $_mb_196(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function $_mb_198(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      $_mb_195(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        $_mb_197(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        $_mb_195(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function $_mb_199(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = $_mb_192(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      $_mb_198(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function $_mb_200(self, key, hash) {
  let idx;
  let psl;
  _L: {
    let _tmp = 0;
    let _tmp$2 = hash & self.capacity_mask;
    while (true) {
      const psl$2 = _tmp;
      const idx$2 = _tmp$2;
      const _bind = self.entries[idx$2];
      if (_bind === undefined) {
        if (self.size >= self.grow_at) {
          $_mb_199(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        idx = idx$2;
        psl = psl$2;
        break _L;
      } else {
        const _Some = _bind;
        const _curr_entry = _Some;
        if (_curr_entry.hash === hash && _curr_entry.key === key) {
          return undefined;
        }
        if (psl$2 > _curr_entry.psl) {
          if (self.size >= self.grow_at) {
            $_mb_199(self);
            _tmp = 0;
            _tmp$2 = hash & self.capacity_mask;
            continue;
          }
          $_mb_197(self, idx$2, _curr_entry);
          idx = idx$2;
          psl = psl$2;
          break _L;
        }
        _tmp = psl$2 + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
  const _bind = self.tail;
  const _bind$2 = undefined;
  const entry = new $_mb_18(_bind, _bind$2, psl, hash, key);
  $_mb_195(self, idx, entry);
}
function $_mb_201(self, key) {
  $_mb_200(self, key, $_mb_172(key));
}
function $_mb_202(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : $_mb_194(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? $_mb_194(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = $_mb_193(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      $_mb_201(m, e);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function $_mb_203(self, key, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return false;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return true;
      }
      if (i > _entry.psl) {
        return false;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function $_mb_204(self, key) {
  return $_mb_203(self, key, $_mb_172(key));
}
function $_mb_205(self) {
  return self;
}
function $_mb_206(self, key) {
  return $_mb_20(self, key);
}
function $_mb_207(self, key) {
  return $_mb_20(self, key);
}
function $_mb_208(self, index) {
  return $_mb_20(self, index);
}
function $_mb_209(self, index) {
  return $_mb_20(self, index);
}
function $_mb_210(self, key, value) {
  $_mb_21(self, key, value);
}
function $_mb_211(self, args) {
  return $_mb_22(self, args);
}
function $_mb_212(self, args) {
  return $_mb_22(self, args);
}
function $_mb_213(self, args) {
  return $_mb_22(self, args);
}
function $_mb_214(self, args) {
  return $_mb_22(self, args);
}
function $_mb_215(self, key, args) {
  return $_mb_23(self, key, args);
}
function $_mb_216(self, key, args) {
  return $_mb_23(self, key, args);
}
function $_mb_217(self, key, args) {
  return $_mb_23(self, key, args);
}
function $_mb_218(self, key, args) {
  return $_mb_23(self, key, args);
}
function $_mb_219(self, key, args) {
  return $_mb_23(self, key, args);
}
function $_mb_220(self, key, args) {
  return $_mb_23(self, key, args);
}
function $_mb_221(self, key, args) {
  return $_mb_23(self, key, args);
}
function $_mb_222(self, key, args) {
  return $_mb_23(self, key, args);
}
function $_mb_223(self, key, args) {
  return $_mb_23(self, key, args);
}
function $_mb_224(self, args) {
  return $_mb_24(self, args);
}
function $_mb_225(self, args) {
  return $_mb_24(self, args);
}
function $_mb_226(op, map_ok) {
  const res = new $_mb_29(new $_mb_31($_mb_28()));
  $_mb_27(op, (v) => {
    res.val = new $_mb_31(v);
  }, (e) => {
    res.val = new $_mb_30(new $_mb_32(e));
  });
  const _bind = res.val;
  if (_bind.$tag === 1) {
    const _Ok = _bind;
    const _v = _Ok._0;
    return new $_mb_34(map_ok(_v));
  } else {
    const _Err = _bind;
    const _e = _Err._0;
    return new $_mb_33(_e);
  }
}
function $_mb_227(op, map_ok$46$opt) {
  let map_ok;
  if (map_ok$46$opt === undefined) {
    map_ok = $_mb_205;
  } else {
    const _Some = map_ok$46$opt;
    map_ok = _Some;
  }
  return $_mb_226(op, map_ok);
}
function $_mb_228(self, key, value) {
  $_mb_21(self, key, value);
}
function $_mb_60() {
  return $_mb_26();
}
function $_mb_229(target, key) {
  return $_mb_207(target, key);
}
function $_mb_230(v) {
  return !$_mb_36(v) && !$_mb_37(v);
}
function $_mb_231(target, name, args) {
  return $_mb_216(target, name, args);
}
function $_mb_232(target, name, args) {
  $_mb_231(target, name, args);
}
function $_mb_233(name) {
  return $_mb_229($_mb_59, name);
}
function $_mb_234(item) {
  return item;
}
function $_mb_235(item) {
  return item;
}
function $_mb_236(item) {
  return item;
}
function $_mb_237(item) {
  return item;
}
function $_mb_238(fields) {
  const result = $_mb_25();
  const _bind = fields.len;
  const _bind$2 = fields.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const _foreach_element = _bind$2[_];
      const _key = _foreach_element._0;
      const _value = _foreach_element._1;
      $_mb_228(result, _key, _value);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return result;
}
function $_mb_239(item, path) {
  let node = item;
  const _it = $_mb_143(path, $_mb_63);
  while (true) {
    const _bind = $_mb_89(_it);
    if (_bind === undefined) {
      break;
    } else {
      const _Some = _bind;
      const _key = _Some;
      if (!$_mb_230(node)) {
        return $_mb_61;
      }
      node = $_mb_229(node, $_mb_96(_key));
      continue;
    }
  }
  return node;
}
function $_mb_240(item) {
  return $_mb_214($_mb_233("Boolean"), [item]);
}
function $_mb_241(item) {
  return $_mb_212($_mb_233("String"), [item]);
}
function $_mb_242(item, key, fallback) {
  const value = $_mb_239(item, key);
  return $_mb_240(value) ? $_mb_241(value) : fallback;
}
function $_mb_243(item) {
  const fields = $_mb_231($_mb_233("Object"), "keys", [item]);
  const _p$2 = $_mb_206(fields, "length");
  if (_p$2 <= 0) {
    return new _M0TPB5ArrayGsE([], 0);
  } else {
    const _p$3 = $_mb_154(_p$2);
    let _tmp = 0;
    while (true) {
      const _p$4 = _tmp;
      if (_p$4 < _p$2) {
        const _p$5 = $_mb_208(fields, _p$4);
        _p$3.buf[_p$4] = _p$5;
        _tmp = _p$4 + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return _p$3;
  }
}
function $_mb_244(item) {
  return $_mb_223($_mb_233("Array"), "isArray", [item]);
}
function $_mb_245(item, limit) {
  if (!$_mb_244(item)) {
    return new $_mb_9([], 0);
  }
  const n = $_mb_206(item, "length");
  const _p$2 = n < limit ? n : limit;
  if (_p$2 <= 0) {
    return new $_mb_9([], 0);
  } else {
    const _p$3 = $_mb_155(_p$2);
    let _tmp = 0;
    while (true) {
      const _p$4 = _tmp;
      if (_p$4 < _p$2) {
        const _p$5 = $_mb_209(item, _p$4);
        _p$3.buf[_p$4] = _p$5;
        _tmp = _p$4 + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return _p$3;
  }
}
function $_mb_246(items) {
  return $_mb_234($_mb_94(items.len, (i) => {
    if (i < 0 || i >= items.len) {
      $panic();
    }
    return items.buf[i];
  }));
}
function $_mb_247(items) {
  return $_mb_234($_mb_95(items.len, (i) => {
    if (i < 0 || i >= items.len) {
      $panic();
    }
    return items.buf[i];
  }));
}
function $_mb_248(item, pattern, flags) {
  const re = $_mb_225($_mb_233("RegExp"), [pattern, flags]);
  return $_mb_220(re, "test", [item]);
}
function $_mb_249(item) {
  return $_mb_223($_mb_233("Number"), "isSafeInteger", [item]);
}
function $_mb_250(item) {
  return $_mb_213($_mb_233("Number"), [item]);
}
function $_mb_251(item) {
  const n = $_mb_250(item);
  return $_mb_249($_mb_236(n)) && n >= 0 ? n : 0;
}
function $_mb_252(text) {
  return $_mb_215($_mb_233("Buffer"), "byteLength", [text, "utf8"]);
}
function $_mb_253(item) {
  return $_mb_221($_mb_233("JSON"), "stringify", [$_mb_240(item) ? item : $_mb_61]);
}
function $_mb_254(code) {
  return $_mb_238(new $_mb_40([{ _0: "ok", _1: $_mb_237(false) }, { _0: "error_code", _1: $_mb_234(code) }], 2));
}
function $_mb_255(value) {
  return $_mb_231($_mb_233("Promise"), "resolve", [value]);
}
function $_mb_256(text) {
  if ($_mb_252(text) > 262144) {
    return $_mb_254("ResponseTooLarge");
  }
  let value;
  let _try_err;
  _L: {
    _L$2: {
      const _bind = $_mb_227(() => $_mb_231($_mb_233("JSON"), "parse", [$_mb_234(text)]), undefined);
      if (_bind.$tag === 1) {
        const _ok = _bind;
        value = _ok._0;
      } else {
        const _err = _bind;
        _try_err = _err._0;
        break _L$2;
      }
      break _L;
    }
    return $_mb_254("MalformedResponse");
  }
  return $_mb_238(new $_mb_40([{ _0: "ok", _1: $_mb_237(true) }, { _0: "value", _1: value }], 2));
}
function $_mb_257(reader, code) {
  const result = $_mb_254(code);
  let _try_err;
  _L: {
    const _bind = $_mb_227(() => {
      const cancelled = $_mb_231(reader, "cancel", [$_mb_234("invalid or oversized diagnostic input")]);
      const done = $_mb_234((_discard_) => result);
      return $_mb_231(cancelled, "then", [done, done]);
    }, undefined);
    if (_bind.$tag === 1) {
      const _ok = _bind;
      return _ok._0;
    } else {
      const _err = _bind;
      _try_err = _err._0;
      break _L;
    }
  }
  return result;
}
function $_mb_258(body) {
  const reader = $_mb_231(body, "getReader", []);
  const decoder = $_mb_224($_mb_233("TextDecoder"), [$_mb_234("utf-8"), $_mb_238(new $_mb_40([{ _0: "fatal", _1: $_mb_237(true) }], 1))]);
  const parts = new _M0TPB5ArrayGsE([], 0);
  const total = new _M0TPB8MutLocalGdE(0);
  const next = (chunk) => {
    if ($_mb_240($_mb_239(chunk, "done"))) {
      $_mb_123(parts, $_mb_221(decoder, "decode", []));
      return $_mb_256($_mb_191(parts, $_mb_64));
    }
    const value = $_mb_239(chunk, "value");
    total.val = total.val + $_mb_250($_mb_239(value, "byteLength"));
    if (total.val > 262144 + 0) {
      return $_mb_257(reader, "ResponseTooLarge");
    }
    $_mb_123(parts, $_mb_221(decoder, "decode", [value, $_mb_238(new $_mb_40([{ _0: "stream", _1: $_mb_237(true) }], 1))]));
    return $_mb_231($_mb_231(reader, "read", []), "then", [$_mb_234(next)]);
  };
  const read = $_mb_231($_mb_231(reader, "read", []), "then", [$_mb_234(next)]);
  return $_mb_231(read, "catch", [$_mb_234((_discard_) => $_mb_257(reader, "MalformedResponse"))]);
}
function $_mb_259(response) {
  if (!$_mb_240($_mb_239(response, "ok"))) {
    const status = $_mb_251($_mb_239(response, "status"));
    return $_mb_254(status === 401 || status === 403 ? "Unauthorized" : "Unavailable");
  }
  if ($_mb_230($_mb_239(response, "body.getReader"))) {
    return $_mb_258($_mb_239(response, "body"));
  }
  const content = $_mb_231(response, "text", []);
  return $_mb_231(content, "then", [$_mb_234($_mb_256)]);
}
function $_mb_260(fetcher, url, token, timeout) {
  const headers = $_mb_238(new $_mb_40([{ _0: "Accept", _1: $_mb_234("application/json") }], 1));
  const _p$2 = "";
  if (!(token === _p$2)) {
    $_mb_210(headers, "Authorization", `Bearer ${token}`);
  }
  let pending;
  let _try_err;
  _L: {
    _L$2: {
      const _bind = $_mb_227(() => {
        const options = $_mb_238(new $_mb_40([{ _0: "method", _1: $_mb_234("GET") }, { _0: "headers", _1: headers }, { _0: "redirect", _1: $_mb_234("error") }, { _0: "signal", _1: $_mb_231($_mb_233("AbortSignal"), "timeout", [$_mb_236(timeout)]) }], 4));
        return $_mb_211(fetcher, [$_mb_234(url), options]);
      }, undefined);
      if (_bind.$tag === 1) {
        const _ok = _bind;
        pending = _ok._0;
      } else {
        const _err = _bind;
        _try_err = _err._0;
        break _L$2;
      }
      break _L;
    }
    return $_mb_255($_mb_254("Unavailable"));
  }
  const accepted = $_mb_231($_mb_255(pending), "then", [$_mb_234($_mb_259)]);
  return $_mb_231(accepted, "catch", [$_mb_234((_discard_) => $_mb_254("Unavailable"))]);
}
function $_mb_261(options) {
  const supplied = $_mb_239(options, "timeoutMs");
  const timeout = $_mb_249(supplied) && ($_mb_250(supplied) >= 500 && $_mb_250(supplied) <= 10000) ? $_mb_250(supplied) : 2500;
  const origin = $_mb_242(options, "origin", "");
  const fetcher = $_mb_37($_mb_239(options, "fetcher")) ? $_mb_233("fetch") : $_mb_239(options, "fetcher");
  const pending = [$_mb_260(fetcher, `${origin}/health`, "", timeout), $_mb_260(fetcher, `${origin}/v1/guide-diagnostics/aggregate`, $_mb_242(options, "operatorToken", ""), timeout)];
  const all = $_mb_231($_mb_233("Promise"), "all", [$_mb_234(pending)]);
  return $_mb_231(all, "then", [$_mb_234((entries) => $_mb_238(new $_mb_40([{ _0: "health", _1: $_mb_239(entries, "0") }, { _0: "aggregate", _1: $_mb_239(entries, "1") }], 2)))]);
}
function $_mb_262(value) {
  let key;
  if ($_mb_38(value)) {
    key = $_mb_241(value);
  } else {
    if ($_mb_230(value) && ($_mb_39(value) && !$_mb_244(value))) {
      const names = $_mb_243(value);
      if (names.len === 1) {
        if (0 >= names.len) {
          $panic();
        }
        key = names.buf[0];
      } else {
        key = "";
      }
    } else {
      key = "";
    }
  }
  return $_mb_248(key, "^[A-Za-z][A-Za-z0-9._-]{0,63}$", "") ? key : "Unknown";
}
function $_mb_263(snapshots, key) {
  const found = $_mb_239(snapshots, key);
  return $_mb_240($_mb_239(found, "ok")) ? $_mb_239(found, "value") : $_mb_61;
}
function $_mb_264(codes) {
  const _bind = [];
  const counts = _M0MPB3Map3MapGsiE(new $_mb_41(_bind, 0, 0), undefined);
  const _bind$2 = codes.len;
  const _bind$3 = codes.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const code = _bind$3[_];
      _M0MPB3Map3setGsiE(counts, code, $_mb_157(_M0MPB3Map3getGsiE(counts, code), 0) + 1 | 0);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const names = $_mb_144(_M0MPB3Map4keysGsiE(counts));
  $_mb_189(names, (a, b) => $_mb_215($_mb_234(a), "localeCompare", [b]));
  const _p$2 = $_mb_155(names.len);
  const _p$3 = names.len;
  const _p$4 = names.buf;
  let _tmp$2 = 0;
  while (true) {
    const _p$5 = _tmp$2;
    if (_p$5 < _p$3) {
      const _p$6 = _p$4[_p$5];
      const _p$7 = $_mb_238(new $_mb_40([{ _0: "code", _1: $_mb_234(_p$6) }, { _0: "count", _1: $_mb_235(_M0MPB3Map2atGsiE(counts, _p$6)) }], 2));
      _p$2.buf[_p$5] = _p$7;
      _tmp$2 = _p$5 + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _p$2;
}
function $_mb_265(source, aggregated) {
  if (aggregated) {
    const _p$2 = $_mb_245($_mb_239(source, "by_state"), 128);
    const _p$3 = $_mb_155(_p$2.len);
    const _p$4 = _p$2.len;
    const _p$5 = _p$2.buf;
    let _tmp = 0;
    while (true) {
      const _p$6 = _tmp;
      if (_p$6 < _p$4) {
        const _p$7 = _p$5[_p$6];
        const _p$8 = $_mb_238(new $_mb_40([{ _0: "code", _1: $_mb_234($_mb_262($_mb_239(_p$7, "code"))) }, { _0: "count", _1: $_mb_236($_mb_251($_mb_239(_p$7, "count"))) }], 2));
        _p$3.buf[_p$6] = _p$8;
        _tmp = _p$6 + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const groups = _p$3;
    return $_mb_238(new $_mb_40([{ _0: "total", _1: $_mb_236($_mb_251($_mb_239(source, "total"))) }, { _0: "truncated", _1: $_mb_237($_mb_240($_mb_239(source, "truncated")) || $_mb_251($_mb_239(source, "by_state.length")) > 128) }, { _0: "by_state", _1: $_mb_247(groups) }], 3));
  }
  const items = $_mb_245(source, 10000);
  const _tmp = { _0: "total", _1: $_mb_235(items.len) };
  const _tmp$2 = { _0: "truncated", _1: $_mb_237($_mb_244(source) && $_mb_251($_mb_239(source, "length")) > 10000) };
  const _p$2 = $_mb_154(items.len);
  const _p$3 = items.len;
  const _p$4 = items.buf;
  let _tmp$3 = 0;
  while (true) {
    const _p$5 = _tmp$3;
    if (_p$5 < _p$3) {
      const _p$6 = _p$4[_p$5];
      const _p$7 = $_mb_262($_mb_239(_p$6, "state"));
      _p$2.buf[_p$5] = _p$7;
      _tmp$3 = _p$5 + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return $_mb_238(new $_mb_40([_tmp, _tmp$2, { _0: "by_state", _1: $_mb_247($_mb_264(_p$2)) }], 3));
}
function $_mb_266(source, aggregated, runbooks) {
  let total;
  let critical;
  let groups;
  _L: {
    if (aggregated) {
      total = $_mb_251($_mb_239(source, "total"));
      critical = $_mb_251($_mb_239(source, "critical"));
      groups = $_mb_245($_mb_239(source, "by_code"), 128);
      break _L;
    } else {
      const codes = new _M0TPB5ArrayGsE([], 0);
      let critical$2 = 0;
      if ($_mb_244(source)) {
        const size = $_mb_206(source, "length");
        let _tmp = 0;
        while (true) {
          const i = _tmp;
          if (i < size) {
            _L$2: {
              const row = $_mb_209(source, i);
              if ($_mb_262($_mb_239(row, "lifecycle")) === "Resolved") {
                break _L$2;
              }
              const code = $_mb_242(row, "event.code", "");
              $_mb_123(codes, $_mb_248(code, "^[A-Za-z][A-Za-z0-9._-]{0,63}$", "") ? code : "Unknown");
              if ($_mb_262($_mb_239(row, "event.severity")) === "Critical") {
                critical$2 = critical$2 + 1 | 0;
              }
              if (codes.len >= 10000) {
                break;
              }
              break _L$2;
            }
            _tmp = i + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
      total = codes.len + 0;
      critical = critical$2 + 0;
      groups = $_mb_145($_mb_174($_mb_153($_mb_264(codes)), 128));
      break _L;
    }
  }
  const _p$2 = $_mb_155(groups.len);
  const _p$3 = groups.len;
  const _p$4 = groups.buf;
  let _tmp = 0;
  while (true) {
    const _p$5 = _tmp;
    if (_p$5 < _p$3) {
      const _p$6 = _p$4[_p$5];
      const _p$7 = $_mb_242(_p$6, "code", "");
      const _p$8 = $_mb_248(_p$7, "^[A-Za-z0-9._:-]{1,80}$", "") ? _p$7 : "Unknown";
      const _p$9 = $_mb_229(runbooks, _p$8);
      const _p$10 = $_mb_238(new $_mb_40([{ _0: "code", _1: $_mb_234(_p$8) }, { _0: "count", _1: $_mb_236($_mb_251($_mb_239(_p$6, "count"))) }, { _0: "runbook_page_id", _1: $_mb_38(_p$9) ? _p$9 : $_mb_239(runbooks, "UnknownDiagnostic") }], 3));
      _p$2.buf[_p$5] = _p$10;
      _tmp = _p$5 + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const by_code = _p$2;
  return $_mb_238(new $_mb_40([{ _0: "total", _1: $_mb_236(total) }, { _0: "critical", _1: $_mb_236(critical) }, { _0: "by_code", _1: $_mb_247(by_code) }], 3));
}
function $_mb_267(code, health, page) {
  return $_mb_238(new $_mb_40([{ _0: "code", _1: $_mb_234(code) }, { _0: "health", _1: $_mb_234(health) }, { _0: "runbook_page_id", _1: $_mb_234(page) }], 3));
}
function $_mb_268(manifest, available, pet, admin) {
  const _bind = [];
  const needed = $_mb_202(new _M0TPB9ArrayViewGsE(_bind, 0, 0), undefined);
  const degraded = new _M0TPB8MutLocalGbE(true);
  const _p$2 = $_mb_245($_mb_239(manifest, "skills"), 2147483647);
  const _p$3 = $_mb_155(_p$2.len);
  const _p$4 = _p$2.len;
  const _p$5 = _p$2.buf;
  let _tmp = 0;
  while (true) {
    const _p$6 = _tmp;
    if (_p$6 < _p$4) {
      const _p$7 = _p$5[_p$6];
      const _p$8 = $_mb_242(_p$7, "id", "");
      let _p$9;
      switch (_p$8) {
        case "moonbook.repository-coursebook": {
          _p$9 = true;
          break;
        }
        case "moonbook.book-pet-query": {
          _p$9 = pet;
          break;
        }
        case "lunanexa.admin-guide-diagnostics": {
          _p$9 = admin;
          break;
        }
        default: {
          _p$9 = false;
        }
      }
      const _p$10 = $_mb_245($_mb_239(_p$7, "required_evidence"), 2147483647);
      const _p$11 = $_mb_154(_p$10.len);
      const _p$12 = _p$10.len;
      const _p$13 = _p$10.buf;
      let _tmp$2 = 0;
      while (true) {
        const _p$14 = _tmp$2;
        if (_p$14 < _p$12) {
          const _p$15 = _p$13[_p$14];
          const _p$16 = $_mb_241(_p$15);
          _p$11.buf[_p$14] = _p$16;
          _tmp$2 = _p$14 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _p$14 = _p$11;
      const _p$15 = new _M0TPB5ArrayGsE([], 0);
      const _p$16 = _p$14.len;
      const _p$17 = _p$14.buf;
      let _p$18;
      let _tmp$3 = 0;
      while (true) {
        const _p$19 = _tmp$3;
        if (_p$19 < _p$16) {
          const _p$20 = _p$17[_p$19];
          if (!$_mb_158(_M0MPB3Map3getGsbE(available, _p$20), false)) {
            $_mb_123(_p$15, _p$20);
          }
          _tmp$3 = _p$19 + 1 | 0;
          continue;
        } else {
          _p$18 = _p$15;
          break;
        }
      }
      if (_p$9) {
        const _p$19 = _p$14.len;
        const _p$20 = _p$14.buf;
        let _tmp$4 = 0;
        while (true) {
          const _p$21 = _tmp$4;
          if (_p$21 < _p$19) {
            const _p$22 = _p$20[_p$21];
            $_mb_201(needed, _p$22);
            _tmp$4 = _p$21 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
      }
      if (_p$8 === "lunanexa.admin-guide-diagnostics") {
        degraded.val = !(_p$18.len === 0);
      }
      const _p$19 = !_p$9 ? "disabled" : _p$18.len === 0 ? "healthy" : "degraded";
      const _p$20 = $_mb_238(new $_mb_40([{ _0: "id", _1: $_mb_234(_p$8) }, { _0: "name", _1: $_mb_234($_mb_242(_p$7, "name", "")) }, { _0: "version", _1: $_mb_234($_mb_242(_p$7, "version", "")) }, { _0: "audience", _1: $_mb_247($_mb_245($_mb_239(_p$7, "audience"), 2147483647)) }, { _0: "enabled", _1: $_mb_237(_p$9) }, { _0: "health", _1: $_mb_234(_p$19) }, { _0: "required_evidence", _1: $_mb_246(_p$14) }, { _0: "missing_evidence", _1: $_mb_246(_p$18) }, { _0: "allowed_tools", _1: $_mb_247($_mb_245($_mb_239(_p$7, "allowed_tools"), 2147483647)) }, { _0: "allowed_data", _1: $_mb_247($_mb_245($_mb_239(_p$7, "allowed_data"), 2147483647)) }, { _0: "runbook_page_id", _1: $_mb_234($_mb_242(_p$7, "runbook_page_id", "")) }], 11));
      _p$3.buf[_p$6] = _p$20;
      _tmp = _p$6 + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const skills = _p$3;
  const missing = $_mb_144($_mb_173(_M0MPB3Map4keysGsbE(available), (key) => $_mb_204(needed, key) && !_M0MPB3Map2atGsbE(available, key)));
  $_mb_189(missing, (a, b) => $_mb_215($_mb_234(a), "localeCompare", [b]));
  return { _0: $_mb_247(skills), _1: missing, _2: degraded.val };
}
function $_mb_269(_tmp) {
  return createHash$2135(_tmp);
}
function $_mb_270(parts) {
  const digest = $_mb_269("sha256");
  const _bind = parts.len;
  const _bind$2 = parts.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const part = _bind$2[_];
      $_mb_232(digest, "update", [$_mb_234(part)]);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const hex = $_mb_217(digest, "digest", ["hex"]);
  return $_mb_96($_mb_87(hex, 0, $_mb_66));
}
function $_mb_271(options) {
  const value = $_mb_239(options, "now");
  return $_mb_37(value) ? $_mb_222($_mb_233("Date"), "now", []) : $_mb_250(value);
}
function $_mb_272(manifest, book) {
  const skills = $_mb_239(manifest, "skills");
  if ($_mb_242(manifest, "contract_version", "") === "lunanexa.guide-skills.v1" && $_mb_244(skills)) {
    const _p$2 = $_mb_245($_mb_239(book, "pages"), 2147483647);
    const _p$3 = $_mb_154(_p$2.len);
    const _p$4 = _p$2.len;
    const _p$5 = _p$2.buf;
    let _tmp = 0;
    while (true) {
      const _p$6 = _tmp;
      if (_p$6 < _p$4) {
        const _p$7 = _p$5[_p$6];
        const _p$8 = $_mb_242(_p$7, "id", "");
        _p$3.buf[_p$6] = _p$8;
        _tmp = _p$6 + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const pages = _p$3;
    const _bind = [];
    const ids = $_mb_202(new _M0TPB9ArrayViewGsE(_bind, 0, 0), undefined);
    const _bind$2 = $_mb_245(skills, 2147483647);
    const _bind$3 = _bind$2.len;
    const _bind$4 = _bind$2.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$3) {
        const skill = _bind$4[_];
        const id = $_mb_242(skill, "id", "");
        if ($_mb_248(id, "^[A-Za-z0-9][A-Za-z0-9._-]{0,127}$", "")) {
          if (!$_mb_204(ids, id)) {
            $_mb_201(ids, id);
            if ($_mb_248($_mb_242(skill, "version", ""), "^[A-Za-z0-9][A-Za-z0-9.+_-]{0,63}$", "")) {
              const name = $_mb_242(skill, "name", "");
              let _tmp$3;
              const _p$6 = $_mb_139(name, undefined);
              if (!((_p$6.end - _p$6.start | 0) === 0)) {
                _tmp$3 = name.length <= 120;
              } else {
                _tmp$3 = false;
              }
              if (_tmp$3) {
                const audience = $_mb_245($_mb_239(skill, "audience"), 2147483647);
                let _tmp$4;
                if (!(audience.len === 0)) {
                  let _tmp$5;
                  let _p$7;
                  _L: {
                    _L$2: {
                      const _p$8 = audience.len;
                      const _p$9 = audience.buf;
                      let _tmp$6 = 0;
                      while (true) {
                        const _p$10 = _tmp$6;
                        if (_p$10 < _p$8) {
                          const _p$11 = _p$9[_p$10];
                          if (!($_mb_38(_p$11) && $_mb_190(new _M0TPB5ArrayGsE(["public", "operator"], 2), $_mb_241(_p$11)))) {
                            _p$7 = false;
                            break _L$2;
                          }
                          _tmp$6 = _p$10 + 1 | 0;
                          continue;
                        } else {
                          break;
                        }
                      }
                      _tmp$5 = true;
                      break _L;
                    }
                    _tmp$5 = _p$7;
                  }
                  _tmp$4 = _tmp$5;
                } else {
                  _tmp$4 = false;
                }
                if (_tmp$4) {
                  let _bind_buf = ["required_evidence", "allowed_tools", "allowed_data"];
                  let _bind_len = 3;
                  const _bind$5 = _bind_len;
                  const _bind$6 = _bind_buf;
                  let _tmp$5 = 0;
                  while (true) {
                    const _$2 = _tmp$5;
                    if (_$2 < _bind$5) {
                      const field = _bind$6[_$2];
                      const source = $_mb_239(skill, field);
                      let _tmp$6;
                      if ($_mb_244(source)) {
                        let _tmp$7;
                        if ($_mb_239(source, "length") <= 32) {
                          const _p$7 = $_mb_245(source, 2147483647);
                          let _tmp$8;
                          let _p$8;
                          _L: {
                            _L$2: {
                              const _p$9 = _p$7.len;
                              const _p$10 = _p$7.buf;
                              let _tmp$9 = 0;
                              while (true) {
                                const _p$11 = _tmp$9;
                                if (_p$11 < _p$9) {
                                  const _p$12 = _p$10[_p$11];
                                  if (!($_mb_38(_p$12) && $_mb_248($_mb_241(_p$12), "^[A-Za-z0-9][A-Za-z0-9._-]{0,79}$", ""))) {
                                    _p$8 = false;
                                    break _L$2;
                                  }
                                  _tmp$9 = _p$11 + 1 | 0;
                                  continue;
                                } else {
                                  break;
                                }
                              }
                              _tmp$8 = true;
                              break _L;
                            }
                            _tmp$8 = _p$8;
                          }
                          _tmp$7 = _tmp$8;
                        } else {
                          _tmp$7 = false;
                        }
                        _tmp$6 = _tmp$7;
                      } else {
                        _tmp$6 = false;
                      }
                      if (_tmp$6) {
                      } else {
                        $panic(`invalid guide skill ${field}`);
                      }
                      _tmp$5 = _$2 + 1 | 0;
                      continue;
                    } else {
                      break;
                    }
                  }
                  if ($_mb_190(pages, $_mb_242(skill, "runbook_page_id", ""))) {
                  } else {
                    $panic("guide skill runbook is missing");
                  }
                } else {
                  $panic("invalid guide skill audience");
                }
              } else {
                $panic("invalid guide skill name");
              }
            } else {
              $panic("invalid skill version");
            }
          } else {
            $panic("duplicate guide skill id");
          }
        } else {
          $panic("invalid skill id");
        }
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const runbooks = $_mb_239(manifest, "diagnostic_runbooks");
    if ($_mb_230(runbooks)) {
      const _bind$5 = $_mb_243(runbooks);
      const _bind$6 = _bind$5.len;
      const _bind$7 = _bind$5.buf;
      let _tmp$3 = 0;
      while (true) {
        const _ = _tmp$3;
        if (_ < _bind$6) {
          const code = _bind$7[_];
          if ($_mb_248(code, "^[A-Za-z0-9][A-Za-z0-9._-]{0,127}$", "")) {
            if ($_mb_190(pages, $_mb_241($_mb_229(runbooks, code)))) {
            } else {
              $panic("diagnostic runbook is missing");
            }
          } else {
            $panic("invalid diagnostic code");
          }
          _tmp$3 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
    }
    return manifest;
  } else {
    return $panic("unsupported guide skill manifest");
  }
}
function $_mb_273(_env, key, fallback) {
  const aggregated = _env._2;
  const aggregate = _env._1;
  const snapshots = _env._0;
  return aggregated ? $_mb_239(aggregate, key) : $_mb_263(snapshots, fallback);
}
function $_mb_274(options) {
  const book = $_mb_239(options, "book");
  const manifest = $_mb_272($_mb_239(options, "manifest"), book);
  const runbooks = $_mb_239(manifest, "diagnostic_runbooks");
  const evidence = $_mb_239(options, "evidence");
  const snapshots = $_mb_239(options, "snapshots");
  const metrics = $_mb_239(options, "adapterMetrics");
  const observed = $_mb_271(options);
  const inspected = $_mb_242(evidence, "repository.inspected_at", "");
  const at = $_mb_219($_mb_233("Date"), "parse", [inspected]);
  const age = observed - at;
  const known = $_mb_218($_mb_233("Number"), "isFinite", [at]);
  const limit = $_mb_251($_mb_239(options, "knowledgeMaxAgeMs"));
  const max_age = limit > 0 ? limit : 604800000;
  const stale = !known || age > max_age;
  const aggregate = $_mb_263(snapshots, "aggregate");
  const aggregated = $_mb_242(aggregate, "contract_version", "") === "lunanexa.guide-controller-aggregate.v1";
  const pet = $_mb_240($_mb_239(options, "petEnabled"));
  const assistant = $_mb_240($_mb_239(options, "assistantHealthy"));
  const admin = $_mb_37($_mb_239(options, "adminEnabled")) || $_mb_240($_mb_239(options, "adminEnabled"));
  const _bind = [{ _0: "coursebook", _1: $_mb_242(book, "contract_version", "") === "moonbook.repository-coursebook.v1" }, { _0: "coursebook-evidence", _1: $_mb_242(evidence, "contract_version", "") === "moonbook.repository-coursebook-evidence.v1" }, { _0: "moonclaw-health", _1: pet && assistant }, { _0: "controller-health", _1: $_mb_240($_mb_239(snapshots, "health.ok")) }, { _0: "operator-alerts", _1: aggregated || $_mb_240($_mb_239(snapshots, "alerts.ok")) }, { _0: "node-summary", _1: aggregated || $_mb_240($_mb_239(snapshots, "nodes.ok")) }, { _0: "lease-summary", _1: aggregated || $_mb_240($_mb_239(snapshots, "leases.ok")) }, { _0: "reconciliation-plan", _1: aggregated || $_mb_240($_mb_239(snapshots, "recovery.ok")) }];
  const available = _M0MPB3Map3MapGsbE(new $_mb_42(_bind, 0, 8), undefined);
  const _bind$2 = $_mb_268(manifest, available, pet, admin);
  const _skills = _bind$2._0;
  const _missing = _bind$2._1;
  const _degraded = _bind$2._2;
  const components = new $_mb_9([$_mb_267("Coursebook", _M0MPB3Map2atGsbE(available, "coursebook") ? "healthy" : "unavailable", "source-ledger"), $_mb_267("KnowledgeIndex", stale ? "stale" : "healthy", $_mb_242(runbooks, "KnowledgeRevisionStale", "")), $_mb_267("GuideAssistant", !pet ? "disabled" : assistant ? "healthy" : "unavailable", $_mb_242(runbooks, "GuideAdapterUnavailable", "")), $_mb_267("PlatformController", _M0MPB3Map2atGsbE(available, "controller-health") ? "healthy" : "unavailable", $_mb_242(runbooks, "ControllerUnavailable", "")), $_mb_267("AdministratorDiagnostics", _degraded ? "degraded" : "healthy", "debug-controller")], 5);
  const _env = { _0: snapshots, _1: aggregate, _2: aggregated };
  let pending;
  if (aggregated) {
    pending = $_mb_251($_mb_239(aggregate, "reconciliation_pending_actions"));
  } else {
    const actions = $_mb_239($_mb_263(snapshots, "recovery"), "actions");
    pending = $_mb_244(actions) ? $_mb_251($_mb_239(actions, "length")) : 0;
  }
  const last = $_mb_251($_mb_239(metrics, "last_success_unix_ms"));
  const result = $_mb_238(new $_mb_40([{ _0: "contract_version", _1: $_mb_234("lunanexa.guide-diagnostics.v1") }, { _0: "generated_unix_ms", _1: $_mb_236($_mb_251($_mb_236(observed))) }, { _0: "knowledge", _1: $_mb_238(new $_mb_40([{ _0: "revision", _1: $_mb_234($_mb_270(new _M0TPB5ArrayGsE([$_mb_253(book), $_mb_253(evidence)], 2))) }, { _0: "last_successful_index_build", _1: inspected === "" ? $_mb_61 : $_mb_234(inspected) }, { _0: "age_ms", _1: !known ? $_mb_61 : age < 0 ? $_mb_235(0) : $_mb_236(age) }, { _0: "maximum_age_ms", _1: $_mb_236(max_age) }, { _0: "stale", _1: $_mb_237(stale) }], 5)) }, { _0: "components", _1: $_mb_247(components) }, { _0: "active_alerts", _1: $_mb_266($_mb_273(_env, "alerts", "alerts"), aggregated, runbooks) }, { _0: "reconciliation", _1: $_mb_238(new $_mb_40([{ _0: "pending_actions", _1: $_mb_236(pending) }, { _0: "runbook_page_id", _1: pending > 0 ? $_mb_239(runbooks, "ReconciliationBacklog") : $_mb_234("observability-recovery") }], 2)) }, { _0: "nodes", _1: $_mb_265($_mb_273(_env, "nodes", "nodes"), aggregated) }, { _0: "exclusive_leases", _1: $_mb_265($_mb_273(_env, "exclusive_leases", "leases"), aggregated) }, { _0: "skills", _1: _skills }, { _0: "missing_evidence", _1: $_mb_246(_missing) }, { _0: "adapter", _1: $_mb_238(new $_mb_40([{ _0: "health", _1: $_mb_234(_missing.len === 0 ? "healthy" : "degraded") }, { _0: "requests_total", _1: $_mb_236($_mb_251($_mb_239(metrics, "requests_total"))) }, { _0: "failures_total", _1: $_mb_236($_mb_251($_mb_239(metrics, "failures_total"))) }, { _0: "last_success_unix_ms", _1: last === 0 ? $_mb_61 : $_mb_236(last) }], 4)) }], 11));
  return $_mb_252($_mb_253(result)) <= 65536 ? result : $panic("diagnostic projection exceeds output budget");
}
function $_mb_275() {
  return $_mb_231($_mb_233("Object"), "freeze", [$_mb_238(new $_mb_40([{ _0: "maximumUpstreamBytes", _1: $_mb_235(262144) }, { _0: "maximumDiagnosticBytes", _1: $_mb_235(65536) }], 2))]);
}
function $_mb_276(value) {
  if (!$_mb_240(value)) {
    return $_mb_234("overview");
  }
  _L: {
    const _bind = $_mb_241(value);
    switch (_bind) {
      case "overview": {
        break _L;
      }
      case "cluster": {
        break _L;
      }
      case "alerts": {
        break _L;
      }
      case "skills": {
        break _L;
      }
      case "knowledge": {
        break _L;
      }
      default: {
        return $_mb_61;
      }
    }
  }
  return $_mb_234($_mb_241(value));
}
function $_mb_277(value, allow_https) {
  let url;
  let _try_err;
  _L: {
    _L$2: {
      const _bind = $_mb_227(() => $_mb_225($_mb_233("URL"), [$_mb_96($_mb_139($_mb_241(value), undefined))]), undefined);
      if (_bind.$tag === 1) {
        const _ok = _bind;
        url = _ok._0;
      } else {
        const _err = _bind;
        _try_err = _err._0;
        break _L$2;
      }
      break _L;
    }
    return false;
  }
  const protocol = $_mb_242(url, "protocol", "");
  const loopback = protocol === "http:" && $_mb_190(new _M0TPB5ArrayGsE(["127.0.0.1", "localhost", "[::1]"], 3), $_mb_242(url, "hostname", ""));
  const secure = protocol === "https:" && ($_mb_35(allow_https) && allow_https);
  if (loopback || secure) {
    let _tmp;
    const _p$2 = new _M0TPB5ArrayGsE(["username", "password", "search", "hash"], 4);
    let _tmp$2;
    let _p$3;
    _L$2: {
      _L$3: {
        const _p$4 = _p$2.len;
        const _p$5 = _p$2.buf;
        let _tmp$3 = 0;
        while (true) {
          const _p$6 = _tmp$3;
          if (_p$6 < _p$4) {
            const _p$7 = _p$5[_p$6];
            if (!($_mb_242(url, _p$7, "") === "")) {
              _p$3 = false;
              break _L$3;
            }
            _tmp$3 = _p$6 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        _tmp$2 = true;
        break _L$2;
      }
      _tmp$2 = _p$3;
    }
    if (_tmp$2) {
      _tmp = $_mb_190(new _M0TPB5ArrayGsE(["", "/"], 2), $_mb_242(url, "pathname", ""));
    } else {
      _tmp = false;
    }
    return _tmp;
  } else {
    return false;
  }
}
function $_mb_278(_tmp, _tmp$2) {
  return createHmac$2166(_tmp, _tmp$2);
}
function $_mb_279(_tmp, _tmp$2) {
  return timingSafeEqual$2169(_tmp, _tmp$2);
}
function $_mb_280(headers, name) {
  if (!$_mb_230(headers)) {
    return "";
  }
  if ($_mb_230($_mb_239(headers, "get"))) {
    const value = $_mb_231(headers, "get", [$_mb_234(name)]);
    return $_mb_240(value) ? $_mb_241(value) : "";
  }
  const _bind = $_mb_243(headers);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const key = _bind$3[_];
      if ($_mb_147(key) === name) {
        return $_mb_242(headers, key, "");
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return "";
}
function $_mb_281(identity) {
  return $_mb_191(new _M0TPB5ArrayGsE([$_mb_149($_mb_242(identity, "method", "GET")), $_mb_242(identity, "pathname", "/"), $_mb_241($_mb_239(identity, "actor")), $_mb_241($_mb_239(identity, "role")), $_mb_241($_mb_239(identity, "timestamp"))], 5), $_mb_69);
}
function $_mb_282(identity, key) {
  const mac = $_mb_278("sha256", key);
  $_mb_232(mac, "update", [$_mb_234($_mb_281(identity))]);
  return $_mb_217(mac, "digest", ["hex"]);
}
function $_mb_283(options) {
  const key = $_mb_239(options, "key");
  if ($_mb_38(key) && $_mb_252($_mb_241(key)) >= 32) {
    const headers = $_mb_239(options, "headers");
    const actor = $_mb_280(headers, "x-lunanexa-actor");
    const role = $_mb_147($_mb_280(headers, "x-lunanexa-role"));
    const timestamp = $_mb_250($_mb_234($_mb_280(headers, "x-lunanexa-auth-timestamp")));
    const signature = $_mb_147($_mb_280(headers, "x-lunanexa-auth-signature"));
    const skew = $_mb_239(options, "maximumSkewMs");
    const bound = $_mb_249(skew) && ($_mb_250(skew) >= 1000 && $_mb_250(skew) <= 300000) ? $_mb_250(skew) : 60000;
    if ($_mb_248(actor, "^[A-Za-z0-9][A-Za-z0-9._:@/-]{0,127}$", "") && ($_mb_190(new _M0TPB5ArrayGsE(["operator", "administrator"], 2), role) && ($_mb_249($_mb_236(timestamp)) && (Math.abs($_mb_271(options) - timestamp) <= bound && $_mb_248(signature, "^[a-f0-9]{64}$", ""))))) {
      const identity = $_mb_238(new $_mb_40([{ _0: "method", _1: $_mb_239(options, "method") }, { _0: "pathname", _1: $_mb_239(options, "pathname") }, { _0: "actor", _1: $_mb_234(actor) }, { _0: "role", _1: $_mb_234(role) }, { _0: "timestamp", _1: $_mb_236(timestamp) }], 5));
      const expected = $_mb_282(identity, key);
      const left = $_mb_231($_mb_233("Buffer"), "from", [$_mb_234(signature), $_mb_234("hex")]);
      const right = $_mb_231($_mb_233("Buffer"), "from", [$_mb_234(expected), $_mb_234("hex")]);
      return $_mb_279(left, right) ? $_mb_238(new $_mb_40([{ _0: "actor_ref", _1: $_mb_234($_mb_270(new _M0TPB5ArrayGsE([actor], 1))) }, { _0: "role", _1: $_mb_234(role) }], 2)) : $_mb_61;
    } else {
      return $_mb_61;
    }
  } else {
    return $_mb_61;
  }
}
const guideDiagnosticsLimits = $_mb_275();
export { $_mb_261 as collectControllerDiagnostics, $_mb_272 as assertGuideSkillManifest, $_mb_274 as buildGuideDiagnostics, guideDiagnosticsLimits, $_mb_276 as diagnosticCategory, $_mb_277 as safeControllerUrl, $_mb_281 as adminAuthPayload, $_mb_282 as signAdminIdentity, $_mb_283 as verifyAdminIdentity }
