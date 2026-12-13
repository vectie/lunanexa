// Generated from docs-site/src/browser_probe by moon run docs-site/build.mbtx
(() => {
function $_mb_0(param0, param1, param2) {
  this.str = param0;
  this.start = param1;
  this.end = param2;
}
class $PanicError extends Error {}
function $panic(message) {
  throw new $PanicError(message);
}
function $_mb_1(param0, param1) {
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
function $oob() {
  throw new Error("Index out of bounds");
}
function _M0TPB8MutLocalGiE(param0) {
  this.val = param0;
}
var $_mb_2 = (s, start, end, p) => {
  if (end - start < p.length) return -1;
  if (end === s.length) return s.indexOf(p, start);
  const i = s.substring(start, end).indexOf(p);
  return i < 0 ? i : start + i;
};
var $_mb_3 = (s, start, end) => start === 0 && end === s.length ? s : s.substring(start, end);
var $_mb_4 = (c) => String.fromCharCode(c);
function $_mb_5(param0) {
  this.val = param0;
}
function $_mb_6(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
var $_mb_7 = () => globalThis;
var $_mb_8 = (obj, key) => obj[key];
var $_mb_9 = (obj, key, value) => { obj[key] = value };
var $_mb_10 = (self, args) => self(...args);
var $_mb_11 = (self, key, args) => self[key](...args);
var $_mb_12 = () => new Object();
var $_mb_13 = () => null;
var $_mb_14 = (n) => Object.is(n, null);
var $_mb_15 = (n) => Object.is(n, undefined);
function $_mb_16() {}
$_mb_16.prototype.$tag = 0;
var $_mb_17 = new $_mb_16();
function $_mb_18(param0) {
  this._0 = param0;
}
$_mb_18.prototype.$tag = 1;
function $_mb_19(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
var $_mb_20 = 0;
var $_mb_21 = 0;
var $_mb_22 = 0;
var $_mb_23 = 0;
var $_mb_24 = 0;
var $_mb_25 = 0;
var $_mb_26 = $_mb_7();
const _p = $_mb_27();
var $_mb_28 = _p;
var $_mb_29 = 0;
var $_mb_30 = new $_mb_0(".", 0, 1);
function $_mb_31(self, start, end) {
  return new $_mb_0(self.str, self.start + start | 0, self.start + end | 0);
}
function $_mb_32(leading, trailing) {
  return (((Math.imul(leading - 55296 | 0, 1024) | 0) + trailing | 0) - 56320 | 0) + 65536 | 0;
}
function $_mb_33(self) {
  const _func = self.f;
  const result = _func();
  const _bind = self.size_hint;
  if (result === undefined) {
    self.size_hint = $_mb_21;
  } else {
    if (_bind === undefined) {
    } else {
      const _Some = _bind;
      const _n = _Some;
      self.size_hint = _n > 0 ? _n - 1 | 0 : $_mb_20;
    }
  }
  return result;
}
function _M0MPB4Iter4nextGcE(self) {
  const _func = self.f;
  const result = _func();
  const _bind = self.size_hint;
  if (result === -1) {
    self.size_hint = $_mb_23;
  } else {
    if (_bind === undefined) {
    } else {
      const _Some = _bind;
      const _n = _Some;
      self.size_hint = _n > 0 ? _n - 1 | 0 : $_mb_22;
    }
  }
  return result;
}
function $_mb_34(f, size_hint) {
  let size_hint$2;
  if (size_hint === undefined) {
    size_hint$2 = undefined;
  } else {
    const _Some = size_hint;
    const _n = _Some;
    size_hint$2 = _n > 0 ? _n : $_mb_24;
  }
  return new $_mb_1(f, size_hint$2);
}
function _M0MPB4Iter4IterGcE(f, size_hint) {
  let size_hint$2;
  if (size_hint === undefined) {
    size_hint$2 = undefined;
  } else {
    const _Some = size_hint;
    const _n = _Some;
    size_hint$2 = _n > 0 ? _n : $_mb_25;
  }
  return new _M0TPB4IterGcE(f, size_hint$2);
}
function $_mb_35(length, value) {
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
function $_mb_36(self) {
  return self.str.substring(self.start, self.end);
}
function $_mb_37(self) {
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
          return $_mb_32(c1, c2);
        }
      }
      index.val = index.val + 1 | 0;
      return c1;
    } else {
      return -1;
    }
  }, undefined);
}
function $_mb_38(pattern) {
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
function $_mb_39(target, pattern, start) {
  const n = target.end - target.start | 0;
  const m = pattern.end - pattern.start | 0;
  const table = $_mb_38(pattern);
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
function $_mb_40(data, start, candidate_end, first, last_offset, last) {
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
function $_mb_41(data, start, candidate_end, first, last_offset, last) {
  return $_mb_40(data, start, candidate_end, first, last_offset, last);
}
function $_mb_42(left, left_start, right, right_start, length) {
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
function $_mb_43(target, pattern) {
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
      const found = $_mb_41(target.str, pos, candidate_end, first, last_offset, last);
      if (found < 0) {
        return undefined;
      }
      if ($_mb_42(target.str, found + 1 | 0, pattern.str, pattern_start + 1 | 0, middle_len)) {
        return found - target_start | 0;
      }
      const failures$2 = failures + 1 | 0;
      const scanned = found - target_start | 0;
      if (failures$2 > 64 || failures$2 > (4 + (scanned / 8 | 0) | 0)) {
        return $_mb_39(target, pattern, scanned + 1 | 0);
      }
      _tmp = found + 1 | 0;
      _tmp$2 = failures$2;
      continue;
    } else {
      return undefined;
    }
  }
}
function $_mb_44(target, pattern) {
  if ((pattern.end - pattern.start | 0) <= 250) {
    const target_start = target.start;
    const pattern_start = pattern.start;
    const found = $_mb_2(target.str, target_start, target_start + (target.end - target.start | 0) | 0, $_mb_3(pattern.str, pattern_start, pattern_start + (pattern.end - pattern.start | 0) | 0));
    return found < 0 ? undefined : found - target_start | 0;
  } else {
    return $_mb_43(target, pattern);
  }
}
function $_mb_45(data, start, end, code) {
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
function $_mb_46(data, start, end, code) {
  return (end - start | 0) <= 8 ? $_mb_45(data, start, end, code) : $_mb_2(data, start, end, $_mb_4(code));
}
function $_mb_47(target, start, end, code) {
  const target_start = target.start;
  const found = $_mb_46(target.str, target_start + start | 0, target_start + end | 0, code);
  return found < 0 ? -1 : found - target_start | 0;
}
function $_mb_48(self, code) {
  const found = $_mb_47(self, 0, self.end - self.start | 0, code);
  return found < 0 ? undefined : found;
}
function $_mb_49(self, str) {
  const pattern_len = str.end - str.start | 0;
  switch (pattern_len) {
    case 0: {
      return $_mb_29;
    }
    case 1: {
      return $_mb_48(self, str.str.charCodeAt(str.start));
    }
    default: {
      return pattern_len > (self.end - self.start | 0) ? undefined : $_mb_44(self, str);
    }
  }
}
function $_mb_50(self, f) {
  return new $_mb_1(() => {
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
function $_mb_51(self) {
  return String.fromCodePoint(self);
}
function $_mb_52(self, sep) {
  const sep_len = sep.end - sep.start | 0;
  if (sep_len === 0) {
    return $_mb_50($_mb_37(self), (c) => {
      const _bind = $_mb_51(c);
      return new $_mb_0(_bind, 0, _bind.length);
    });
  }
  const remaining = new $_mb_5(self);
  return $_mb_34(() => {
    const _bind = remaining.val;
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _view = _Some;
      const _bind$2 = $_mb_49(_view, sep);
      if (_bind$2 === undefined) {
        remaining.val = undefined;
        return _view;
      } else {
        const _Some$2 = _bind$2;
        const _end = _Some$2;
        remaining.val = $_mb_31(_view, _end + sep_len | 0, _view.end - _view.start | 0);
        return $_mb_31(_view, 0, _end);
      }
    }
  }, undefined);
}
function $_mb_53(self, sep) {
  return $_mb_52(new $_mb_0(self, 0, self.length), sep);
}
function $_mb_54(len) {
  return new $_mb_6(new Array(len), len);
}
function $_mb_55(self, key) {
  return $_mb_8(self, key);
}
function $_mb_56(self, key) {
  return $_mb_8(self, key);
}
function $_mb_57(self, index) {
  return $_mb_8(self, index);
}
function $_mb_58(self, args) {
  return $_mb_10(self, args);
}
function $_mb_59(self, key, args) {
  return $_mb_11(self, key, args);
}
function $_mb_60(self, key, value) {
  $_mb_9(self, key, value);
}
function $_mb_27() {
  return $_mb_13();
}
function $_mb_61(target, key) {
  return $_mb_56(target, key);
}
function $_mb_62(v) {
  return !$_mb_14(v) && !$_mb_15(v);
}
function $_mb_63(target, name, args) {
  return $_mb_59(target, name, args);
}
function $_mb_64(target, name, args) {
  $_mb_63(target, name, args);
}
function $_mb_65(name) {
  return $_mb_61($_mb_26, name);
}
function $_mb_66(selector, parent) {
  return $_mb_63(parent, "querySelector", [selector]);
}
function $_mb_67(selector, parent$46$opt) {
  let parent;
  if (parent$46$opt.$tag === 1) {
    const _Some = parent$46$opt;
    parent = _Some._0;
  } else {
    parent = $_mb_65("document");
  }
  return $_mb_66(selector, parent);
}
function $_mb_68(selector, parent) {
  const elements = $_mb_63(parent, "querySelectorAll", [selector]);
  const _p$2 = $_mb_55(elements, "length");
  if (_p$2 <= 0) {
    return new $_mb_6([], 0);
  } else {
    const _p$3 = $_mb_54(_p$2);
    let _tmp = 0;
    while (true) {
      const _p$4 = _tmp;
      if (_p$4 < _p$2) {
        const _p$5 = $_mb_57(elements, _p$4);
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
function $_mb_69(selector, parent$46$opt) {
  let parent;
  if (parent$46$opt.$tag === 1) {
    const _Some = parent$46$opt;
    parent = _Some._0;
  } else {
    parent = $_mb_65("document");
  }
  return $_mb_68(selector, parent);
}
function $_mb_70(a, b) {
  return $_mb_63($_mb_65("Object"), "is", [a, b]);
}
function $_mb_71(item) {
  return item;
}
function $_mb_72(item) {
  return item;
}
function $_mb_73(fields) {
  const result = $_mb_12();
  const _bind = fields.len;
  const _bind$2 = fields.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind) {
      const _foreach_element = _bind$2[_];
      const _key = _foreach_element._0;
      const _value = _foreach_element._1;
      $_mb_60(result, _key, _value);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return result;
}
function $_mb_74(item, path) {
  let node = item;
  const _it = $_mb_53(path, $_mb_30);
  while (true) {
    const _bind = $_mb_33(_it);
    if (_bind === undefined) {
      break;
    } else {
      const _Some = _bind;
      const _key = _Some;
      if (!$_mb_62(node)) {
        return $_mb_28;
      }
      node = $_mb_61(node, $_mb_36(_key));
      continue;
    }
  }
  return node;
}
function $_mb_75(items) {
  return $_mb_71($_mb_35(items.len, (i) => {
    if (i < 0 || i >= items.len) {
      $panic();
    }
    return items.buf[i];
  }));
}
function $_mb_76(item) {
  return $_mb_58($_mb_65("Number"), [item]);
}
function $_mb_77(doc) {
  const mark = $_mb_67("[data-project-mark]", $_mb_17);
  if (!$_mb_62(mark)) {
    return false;
  }
  const box = $_mb_63(mark, "getBoundingClientRect", []);
  const range = $_mb_63(doc, "createRange", []);
  $_mb_64(range, "selectNodeContents", [mark]);
  const lines = $_mb_63(range, "getClientRects", []);
  if ($_mb_76($_mb_74(lines, "length")) !== 1) {
    return false;
  }
  const first = $_mb_57(lines, 0);
  return $_mb_76($_mb_74(first, "left")) >= $_mb_76($_mb_74(box, "left")) && ($_mb_76($_mb_74(first, "right")) <= $_mb_76($_mb_74(box, "right")) && ($_mb_76($_mb_74(first, "top")) >= $_mb_76($_mb_74(box, "top")) && $_mb_76($_mb_74(first, "bottom")) <= $_mb_76($_mb_74(box, "bottom"))));
}
function $_mb_78() {
  const doc = $_mb_65("document");
  const window = $_mb_65("window");
  const manuscript = $_mb_67(".lecture-shell .speaker-verbatim", $_mb_17);
  const links = $_mb_69("[data-sidebar-nav] [data-page-id]", $_mb_17);
  const _tmp = { _0: "markFits", _1: $_mb_72($_mb_77(doc)) };
  const _tmp$2 = { _0: "focus", _1: $_mb_72($_mb_70($_mb_74(doc, "activeElement"), $_mb_67("#coursebook-main", $_mb_17))) };
  const _p$2 = $_mb_54(links.len);
  const _p$3 = links.len;
  const _p$4 = links.buf;
  let _tmp$3 = 0;
  while (true) {
    const _p$5 = _tmp$3;
    if (_p$5 < _p$3) {
      const _p$6 = _p$4[_p$5];
      const _p$7 = $_mb_74(_p$6, "dataset.pageId");
      _p$2.buf[_p$5] = _p$7;
      _tmp$3 = _p$5 + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return $_mb_73(new $_mb_19([_tmp, _tmp$2, { _0: "ids", _1: $_mb_75(_p$2) }, { _0: "widthFits", _1: $_mb_72($_mb_76($_mb_74(doc, "documentElement.scrollWidth")) <= $_mb_76($_mb_74(window, "innerWidth"))) }, { _0: "copied", _1: $_mb_74(window, "copiedField") }, { _0: "printed", _1: $_mb_74(window, "__printCalled") }, { _0: "manuscript", _1: $_mb_73(new $_mb_19([{ _0: "width", _1: $_mb_74(manuscript, "clientWidth") }, { _0: "scroll", _1: $_mb_74(manuscript, "scrollWidth") }], 2)) }], 7));
}
return $_mb_78();
})()