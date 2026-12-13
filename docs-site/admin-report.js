// Generated from docs-site/src/report by moon run docs-site/build.mbtx
(() => {
  function $oob() {
    throw new Error("Index out of bounds");
  }
  class $PanicError extends Error {}
  function $panic(message) {
    throw new $PanicError(message);
  }
  function $_mb_0(param0) {
    this.val = param0;
  }
  function $_mb_1(param0, param1, param2) {
    this.str = param0;
    this.start = param1;
    this.end = param2;
  }
  var $_mb_2 = (x, radix) => {
    return x.toString(radix);
  };
  function _M0TPB4IterGsE(param0, param1) {
    this.f = param0;
    this.size_hint = param1;
  }
  function $make_array_len_and_init(a, b) {
    const arr = new Array(a);
    arr.fill(b);
    return arr;
  }
  function _M0TPB5ArrayGsE(param0, param1) {
    this.buf = param0;
    this.len = param1;
  }
  function _M0TPB8MutLocalGiE(param0) {
    this.val = param0;
  }
  function _M0TPB9ArrayViewGsE(param0, param1, param2) {
    this.buf = param0;
    this.start = param1;
    this.end = param2;
  }
  function $_mb_3(param0, param1) {
    this.buf = param0;
    this.len = param1;
  }
  var $_mb_4 = (self) => self.toString();
  var $_mb_5 = () => globalThis;
  var $_mb_6 = (obj, key) => obj[key];
  var $_mb_7 = (obj, key, value) => { obj[key] = value };
  var $_mb_8 = (self, key, args) => self[key](...args);
  var $_mb_9 = (self, args) => new self(...args);
  var $_mb_10 = () => new Object();
  var $_mb_11 = (value) => Object.is(typeof value, 'boolean');
  var $_mb_12 = (n) => Object.is(n, null);
  var $_mb_13 = (n) => Object.is(n, undefined);
  var $_mb_14 = (n) => Object.is(typeof n, "string");
  var $_mb_15 = (n) => Object.is(typeof n, "object");
  var $_mb_16 = { method_0: $_mb_17, method_1: $_mb_18, method_2: $_mb_19, method_3: $_mb_20, method_4: $_mb_21, method_5: $_mb_22 };
  var $_mb_23 = 0;
  var $_mb_24 = 0;
  var $_mb_25 = 0;
  var $_mb_26 = ["health", "alerts", "fleet", "knowledge", "skills"];
  var $_mb_27 = ["Selected aggregate diagnostics from one saved response; not a live or complete cluster report.", "Missing evidence is unknown, not zero. Available counts may be bounded or partial.", "Observation time is the server projection time, not a simultaneous controller snapshot or export time.", "Receipts and knowledge revisions are references, not independently authenticated proof.", "Review operational details before sharing; this download does not send a support request.", "No production, physical-cluster, model-response, payment or customer-access qualification is established."];
  var $_mb_28 = $_mb_5();
  function $_mb_29(dst, dst_offset, src, src_offset, len) {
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
  function $_mb_30(dst, dst_offset, src, src_offset, len) {
    $_mb_29(dst, dst_offset, src, src_offset, len);
  }
  function $_mb_31(src, allocate_len, src_offset, dst_offset, blit_len) {
    const dst = new Array(allocate_len);
    $_mb_30(dst, dst_offset, src, src_offset, blit_len);
    return dst;
  }
  function $_mb_32(self, obj) {
    $_mb_33(obj, { self: self, method_table: $_mb_16 });
  }
  function $_mb_34(src, allocate_len, len, src_offset, dst_offset) {
    let _tmp;
    if (allocate_len >= 0) {
      let _tmp$2;
      if (len >= 0) {
        let _tmp$3;
        const _p = src.length;
        if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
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
      return $_mb_31(src, allocate_len, src_offset, dst_offset, len);
    } else {
      const _string_builder = $_mb_35(8);
      const _p = "bounds check failed: allocate_len = ";
      _string_builder.val = `${_string_builder.val}${_p}`;
      $_mb_32(_string_builder, allocate_len);
      const _p$2 = ", src_offset = ";
      _string_builder.val = `${_string_builder.val}${_p$2}`;
      $_mb_32(_string_builder, src_offset);
      const _p$3 = ", dst_offset = ";
      _string_builder.val = `${_string_builder.val}${_p$3}`;
      $_mb_32(_string_builder, dst_offset);
      const _p$4 = ", len = ";
      _string_builder.val = `${_string_builder.val}${_p$4}`;
      $_mb_32(_string_builder, len);
      const _p$5 = ", src.length = ";
      _string_builder.val = `${_string_builder.val}${_p$5}`;
      $_mb_32(_string_builder, src.length);
      return $panic(_string_builder.val);
    }
  }
  function $_mb_35(capacity) {
    return capacity >= 0 ? new $_mb_0("") : $panic("capacity must be non-negative");
  }
  function $_mb_20(self, ch) {
    self.val = `${self.val}${String.fromCodePoint(ch)}`;
  }
  function $_mb_17(self, str) {
    self.val = `${self.val}${str}`;
  }
  function $_mb_21(self, show) {
    show.method_table.method_0(show.self, { self: self, method_table: $_mb_16 });
  }
  function $_mb_22(self, show) {
    show.method_table.method_0(show.self, { self: self, method_table: $_mb_16 });
  }
  function $_mb_36(self, start, end) {
    const len = self.length;
    let lo;
    if (start <= 0) {
      lo = 0;
    } else {
      if (start >= len) {
        lo = len;
      } else {
        let _tmp;
        const _p = self.charCodeAt(start);
        if (_p >= 56320 && _p <= 57343) {
          const _p$2 = self.charCodeAt(start - 1 | 0);
          _tmp = _p$2 >= 55296 && _p$2 <= 56319;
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
          const _p = self.charCodeAt(_e);
          if (_p >= 56320 && _p <= 57343) {
            const _p$2 = self.charCodeAt(_e - 1 | 0);
            _tmp = _p$2 >= 55296 && _p$2 <= 56319;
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
    return lo >= hi ? new $_mb_1(self, lo, lo) : new $_mb_1(self, lo, hi);
  }
  function $_mb_18(self, value, start, len) {
    $_mb_19(self, $_mb_36(value, start, start + len | 0));
  }
  function $_mb_33(self, logger) {
    logger.method_table.method_0(logger.self, $_mb_37(self));
  }
  function _M0MPB4Iter4nextGsE(self) {
    const _func = self.f;
    const result = _func();
    const _bind = self.size_hint;
    if (result === undefined) {
      self.size_hint = $_mb_24;
    } else {
      if (_bind === undefined) {
      } else {
        const _Some = _bind;
        const _n = _Some;
        self.size_hint = _n > 0 ? _n - 1 | 0 : $_mb_23;
      }
    }
    return result;
  }
  function $_mb_38(self, radix) {
    return $_mb_2(self, radix);
  }
  function _M0MPB4Iter4IterGsE(f, size_hint) {
    let size_hint$2;
    if (size_hint === undefined) {
      size_hint$2 = undefined;
    } else {
      const _Some = size_hint;
      const _n = _Some;
      size_hint$2 = _n > 0 ? _n : $_mb_25;
    }
    return new _M0TPB4IterGsE(f, size_hint$2);
  }
  function $_mb_39(length, value) {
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
  function $_mb_40(length, value) {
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
  function $_mb_41(self) {
    return self.str.substring(self.start, self.end);
  }
  function $_mb_19(self, str) {
    self.val = `${self.val}${$_mb_41(str)}`;
  }
  function $_mb_42(capacity) {
    return capacity >= 0 ? (capacity === 0 ? new _M0TPB5ArrayGsE([], 0) : new _M0TPB5ArrayGsE(new Array(capacity), 0)) : $panic("capacity must be non-negative");
  }
  function $_mb_43(current, len, required) {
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
  function $_mb_44(self) {
    return self.buf.length;
  }
  function $_mb_45(self, new_capacity) {
    const old_buf = self.buf;
    self.buf = [];
    const len = self.len;
    const copy_len = len < new_capacity ? len : new_capacity;
    const new_buf = $_mb_34(old_buf, new_capacity, copy_len, 0, 0);
    self.buf = new_buf;
  }
  function $_mb_46(self, required) {
    const old_cap = $_mb_44(self);
    const new_cap = $_mb_43(old_cap, self.len, required);
    $_mb_45(self, new_cap);
  }
  function $_mb_47(self, value) {
    if (self.len === self.buf.length) {
      $_mb_46(self, self.len + 1 | 0);
    }
    const length = self.len;
    self.buf[length] = value;
    self.len = length + 1 | 0;
  }
  function $_mb_48(self) {
    const _bind = self.size_hint;
    let result;
    if (_bind === undefined) {
      result = new _M0TPB5ArrayGsE([], 0);
    } else {
      const _Some = _bind;
      const _n = _Some;
      result = $_mb_42(_n);
    }
    while (true) {
      const _bind$2 = _M0MPB4Iter4nextGsE(self);
      if (_bind$2 === undefined) {
        break;
      } else {
        const _Some = _bind$2;
        const _x = _Some;
        $_mb_47(result, _x);
        continue;
      }
    }
    return result;
  }
  function $_mb_37(self) {
    return $_mb_38(self, 10);
  }
  function $_mb_49(self) {
    const i = new _M0TPB8MutLocalGiE(0);
    const len = self.end - self.start | 0;
    return _M0MPB4Iter4IterGsE(() => {
      if (i.val < len) {
        const elem = self.buf[self.start + i.val | 0];
        i.val = i.val + 1 | 0;
        return elem;
      } else {
        return undefined;
      }
    }, len);
  }
  function $_mb_50(self) {
    return $_mb_49(new _M0TPB9ArrayViewGsE(self, 0, self.length));
  }
  function $_mb_51(self, value) {
    const _bind = self.length;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const x = self[_];
        if (x === value) {
          return true;
        }
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return false;
  }
  function $_mb_52(len) {
    return new $_mb_3(new Array(len), len);
  }
  function $_mb_53(self, f) {
    return _M0MPB4Iter4IterGsE(() => {
      while (true) {
        const _bind = _M0MPB4Iter4nextGsE(self);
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
  function $_mb_54(self, key) {
    return $_mb_6(self, key);
  }
  function $_mb_55(self, key) {
    return $_mb_6(self, key);
  }
  function $_mb_56(self, index) {
    return $_mb_6(self, index);
  }
  function $_mb_57(self, key, value) {
    $_mb_7(self, key, value);
  }
  function $_mb_58(self, key, args) {
    return $_mb_8(self, key, args);
  }
  function $_mb_59(self, key, args) {
    return $_mb_8(self, key, args);
  }
  function $_mb_60(self, key, args) {
    return $_mb_8(self, key, args);
  }
  function $_mb_61(self, args) {
    return $_mb_9(self, args);
  }
  function $_mb_62(self, key, value) {
    $_mb_7(self, key, value);
  }
  function $_mb_63(target, key) {
    return $_mb_55(target, key);
  }
  function $_mb_64(v) {
    return !$_mb_12(v) && !$_mb_13(v);
  }
  function $_mb_65(target, name, args) {
    return $_mb_58(target, name, args);
  }
  function $_mb_66(name) {
    return $_mb_63($_mb_28, name);
  }
  function $_mb_67(v) {
    return $_mb_60($_mb_66("Array"), "isArray", [v]);
  }
  function $_mb_68(v) {
    return $_mb_64(v) && ($_mb_15(v) && !$_mb_67(v)) ? v : $panic("The selected diagnostic evidence cannot be exported.");
  }
  function $_mb_69(fields) {
    const result = $_mb_10();
    const _bind = fields.len;
    const _bind$2 = fields.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const _foreach_element = _bind$2[_];
        const _name = _foreach_element._0;
        const _value = _foreach_element._1;
        $_mb_62(result, _name, _value);
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return result;
  }
  function $_mb_70(v, max) {
    if ($_mb_14(v)) {
      const s = v;
      if (s.length > 0 && s.length <= max) {
        const _bind = s.length;
        let _tmp = 0;
        while (true) {
          const _string_index = _tmp;
          if (_string_index < _bind) {
            let _decoded_next_string_index;
            let _decoded_char;
            _L: {
              const _bind$2 = s.charCodeAt(_string_index);
              if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
                const _bind$3 = s.charCodeAt(_string_index + 1 | 0);
                if (_bind$3 >= 56320 && _bind$3 <= 57343) {
                  const _tmp$2 = _string_index + 2 | 0;
                  const _p = (((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0;
                  _decoded_next_string_index = _tmp$2;
                  _decoded_char = _p;
                  break _L;
                } else {
                  const _tmp$2 = _string_index + 1 | 0;
                  const _p = _bind$2;
                  _decoded_next_string_index = _tmp$2;
                  _decoded_char = _p;
                  break _L;
                }
              } else {
                const _tmp$2 = _string_index + 1 | 0;
                const _p = _bind$2;
                _decoded_next_string_index = _tmp$2;
                _decoded_char = _p;
                break _L;
              }
            }
            if (_decoded_char < 32 || _decoded_char === 127) {
              $panic("The selected diagnostic evidence cannot be exported.");
            }
            _tmp = _decoded_next_string_index;
            continue;
          } else {
            break;
          }
        }
        return s;
      } else {
        return $panic("The selected diagnostic evidence cannot be exported.");
      }
    } else {
      return $panic("The selected diagnostic evidence cannot be exported.");
    }
  }
  function $_mb_71(v) {
    const s = $_mb_70(v, 128);
    const _bind = s.length;
    let _tmp = 0;
    let _tmp$2 = 0;
    while (true) {
      const _string_index = _tmp;
      const i = _tmp$2;
      if (_string_index < _bind) {
        let _decoded_next_string_index;
        let _decoded_char;
        _L: {
          const _bind$2 = s.charCodeAt(_string_index);
          if (_bind$2 >= 55296 && _bind$2 <= 56319 && (_string_index + 1 | 0) < _bind) {
            const _bind$3 = s.charCodeAt(_string_index + 1 | 0);
            if (_bind$3 >= 56320 && _bind$3 <= 57343) {
              const _tmp$3 = _string_index + 2 | 0;
              const _p = (((Math.imul(_bind$2 - 55296 | 0, 1024) | 0) + _bind$3 | 0) - 56320 | 0) + 65536 | 0;
              _decoded_next_string_index = _tmp$3;
              _decoded_char = _p;
              break _L;
            } else {
              const _tmp$3 = _string_index + 1 | 0;
              const _p = _bind$2;
              _decoded_next_string_index = _tmp$3;
              _decoded_char = _p;
              break _L;
            }
          } else {
            const _tmp$3 = _string_index + 1 | 0;
            const _p = _bind$2;
            _decoded_next_string_index = _tmp$3;
            _decoded_char = _p;
            break _L;
          }
        }
        const _next_char_index = i + 1 | 0;
        _L$2: {
          _L$3: {
            if (_decoded_char >= 65 && _decoded_char <= 90) {
            } else {
              if (_decoded_char >= 97 && _decoded_char <= 122) {
              } else {
                if (_decoded_char >= 48 && _decoded_char <= 57) {
                } else {
                  if (_decoded_char === 46) {
                    if (i !== 0) {
                    } else {
                      break _L$3;
                    }
                  } else {
                    if (_decoded_char === 95) {
                      if (i !== 0) {
                      } else {
                        break _L$3;
                      }
                    } else {
                      if (_decoded_char === 58) {
                        if (i !== 0) {
                        } else {
                          break _L$3;
                        }
                      } else {
                        if (_decoded_char === 64) {
                          if (i !== 0) {
                          } else {
                            break _L$3;
                          }
                        } else {
                          if (_decoded_char === 47) {
                            if (i !== 0) {
                            } else {
                              break _L$3;
                            }
                          } else {
                            if (_decoded_char === 45) {
                              if (i !== 0) {
                              } else {
                                break _L$3;
                              }
                            } else {
                              break _L$3;
                            }
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
            break _L$2;
          }
          $panic("The selected diagnostic evidence cannot be exported.");
        }
        _tmp = _decoded_next_string_index;
        _tmp$2 = _next_char_index;
        continue;
      } else {
        break;
      }
    }
    return s;
  }
  function $_mb_72(v) {
    const valid = $_mb_60($_mb_66("Number"), "isSafeInteger", [v]);
    return valid && v >= 0 ? v : $panic("The selected diagnostic evidence cannot be exported.");
  }
  function $_mb_73(v) {
    return $_mb_11(v) ? v : $panic("The selected diagnostic evidence cannot be exported.");
  }
  function $_mb_74(v) {
    _L: {
      const _bind = $_mb_70(v, 128);
      switch (_bind) {
        case "healthy": {
          break _L;
        }
        case "degraded": {
          break _L;
        }
        case "unavailable": {
          break _L;
        }
        case "stale": {
          break _L;
        }
        case "disabled": {
          break _L;
        }
        default: {
          return $panic("The selected diagnostic evidence cannot be exported.");
        }
      }
    }
    return v;
  }
  function $_mb_75(v, project, max) {
    if ($_mb_67(v)) {
      const n = $_mb_54(v, "length");
      return n <= max ? $_mb_39(n, (i) => project($_mb_56(v, i))) : $panic("The selected diagnostic evidence cannot be exported.");
    } else {
      return $panic("The selected diagnostic evidence cannot be exported.");
    }
  }
  function $_mb_76(v, project, max) {
    if ($_mb_67(v)) {
      const n = $_mb_54(v, "length");
      return n <= max ? $_mb_40(n, (i) => project($_mb_56(v, i))) : $panic("The selected diagnostic evidence cannot be exported.");
    } else {
      return $panic("The selected diagnostic evidence cannot be exported.");
    }
  }
  function $_mb_77(item) {
    const _p = $_mb_71($_mb_63(item, "runbook_page_id"));
    return { _0: "runbook_page_id", _1: _p };
  }
  function $_mb_78() {
    const _p = "missing";
    return $_mb_69(new $_mb_3([{ _0: "evidence", _1: _p }], 1));
  }
  function $_mb_79(v, missing) {
    if (missing) {
      return $_mb_78();
    }
    const summary = $_mb_68(v);
    const _p = "available";
    const _tmp = { _0: "evidence", _1: _p };
    const _tmp$2 = { _0: "total", _1: $_mb_72($_mb_63(summary, "total")) };
    const _tmp$3 = { _0: "truncated", _1: $_mb_73($_mb_63(summary, "truncated")) };
    const _p$2 = $_mb_76($_mb_63(summary, "by_state"), (row) => {
      const _p$3 = $_mb_71($_mb_63(row, "code"));
      return $_mb_69(new $_mb_3([{ _0: "code", _1: _p$3 }, { _0: "count", _1: $_mb_72($_mb_63(row, "count")) }], 2));
    }, 128);
    return $_mb_69(new $_mb_3([_tmp, _tmp$2, _tmp$3, { _0: "by_state", _1: _p$2 }], 4));
  }
  function $_mb_80(v, section, missing) {
    switch (section) {
      case "health": {
        let reconciliation;
        if ($_mb_51(missing, "reconciliation-plan")) {
          reconciliation = $_mb_78();
        } else {
          const plan = $_mb_68($_mb_63(v, "reconciliation"));
          const _p = "available";
          reconciliation = $_mb_69(new $_mb_3([{ _0: "evidence", _1: _p }, { _0: "pending_actions", _1: $_mb_72($_mb_63(plan, "pending_actions")) }, $_mb_77(plan)], 3));
        }
        const _tmp = { _0: "adapter_health", _1: $_mb_74($_mb_63($_mb_68($_mb_63(v, "adapter")), "health")) };
        const _p = $_mb_76($_mb_63(v, "components"), (item) => {
          const _p$2 = $_mb_71($_mb_63(item, "code"));
          return $_mb_69(new $_mb_3([{ _0: "code", _1: _p$2 }, { _0: "health", _1: $_mb_74($_mb_63(item, "health")) }, $_mb_77(item)], 3));
        }, 128);
        return $_mb_69(new $_mb_3([_tmp, { _0: "components", _1: _p }, { _0: "reconciliation", _1: reconciliation }], 3));
      }
      case "alerts": {
        const alerts = $_mb_68($_mb_63(v, "active_alerts"));
        if ($_mb_51(missing, "operator-alerts")) {
          return $_mb_78();
        }
        const _p$2 = "available";
        const _tmp$2 = { _0: "evidence", _1: _p$2 };
        const _tmp$3 = { _0: "total", _1: $_mb_72($_mb_63(alerts, "total")) };
        const _tmp$4 = { _0: "critical", _1: $_mb_72($_mb_63(alerts, "critical")) };
        const _p$3 = $_mb_76($_mb_63(alerts, "by_code"), (item) => {
          const _p$4 = $_mb_71($_mb_63(item, "code"));
          return $_mb_69(new $_mb_3([{ _0: "code", _1: _p$4 }, { _0: "count", _1: $_mb_72($_mb_63(item, "count")) }, $_mb_77(item)], 3));
        }, 128);
        return $_mb_69(new $_mb_3([_tmp$2, _tmp$3, _tmp$4, { _0: "by_code", _1: _p$3 }], 4));
      }
      case "fleet": {
        return $_mb_69(new $_mb_3([{ _0: "nodes", _1: $_mb_79($_mb_63(v, "nodes"), $_mb_51(missing, "node-summary")) }, { _0: "exclusive_leases", _1: $_mb_79($_mb_63(v, "exclusive_leases"), $_mb_51(missing, "lease-summary")) }], 2));
      }
      case "knowledge": {
        const k = $_mb_68($_mb_63(v, "knowledge"));
        const built = $_mb_63(k, "last_successful_index_build");
        const age = $_mb_63(k, "age_ms");
        const _p$4 = $_mb_71($_mb_63(k, "revision"));
        const _tmp$5 = { _0: "revision", _1: _p$4 };
        let _tmp$6;
        if ($_mb_12(built)) {
          _tmp$6 = built;
        } else {
          const _p$5 = $_mb_70(built, 80);
          _tmp$6 = _p$5;
        }
        return $_mb_69(new $_mb_3([_tmp$5, { _0: "last_successful_index_build", _1: _tmp$6 }, { _0: "age_ms", _1: $_mb_12(age) ? age : $_mb_72(age) }, { _0: "maximum_age_ms", _1: $_mb_72($_mb_63(k, "maximum_age_ms")) }, { _0: "stale", _1: $_mb_73($_mb_63(k, "stale")) }], 5));
      }
      case "skills": {
        const _p$5 = $_mb_76($_mb_63(v, "skills"), (item) => {
          const _p$6 = $_mb_71($_mb_63(item, "id"));
          const _tmp$7 = { _0: "id", _1: _p$6 };
          const _p$7 = $_mb_70($_mb_63(item, "name"), 120);
          const _tmp$8 = { _0: "name", _1: _p$7 };
          const _p$8 = $_mb_70($_mb_63(item, "version"), 64);
          const _tmp$9 = { _0: "version", _1: _p$8 };
          const _tmp$10 = { _0: "enabled", _1: $_mb_73($_mb_63(item, "enabled")) };
          const _tmp$11 = { _0: "health", _1: $_mb_74($_mb_63(item, "health")) };
          const _p$9 = $_mb_75($_mb_63(item, "required_evidence"), $_mb_71, 32);
          const _tmp$12 = { _0: "required_evidence", _1: _p$9 };
          const _p$10 = $_mb_75($_mb_63(item, "missing_evidence"), $_mb_71, 32);
          return $_mb_69(new $_mb_3([_tmp$7, _tmp$8, _tmp$9, _tmp$10, _tmp$11, _tmp$12, { _0: "missing_evidence", _1: _p$10 }, $_mb_77(item)], 8));
        }, 32);
        return _p$5;
      }
      default: {
        return $panic("The selected diagnostic evidence cannot be exported.");
      }
    }
  }
  function $_mb_81(v) {
    return $_mb_65($_mb_66("Object"), "freeze", [v]);
  }
  function $_mb_82(payload, selection, created) {
    if ($_mb_73($_mb_63(payload, "ok")) && $_mb_70($_mb_63(payload, "category"), 128) === "overview") {
      const v = $_mb_68($_mb_63(payload, "diagnostics"));
      if ($_mb_70($_mb_63(v, "contract_version"), 128) === "lunanexa.guide-diagnostics.v1") {
        const requested = $_mb_75(selection, $_mb_71, $_mb_26.length);
        const chosen = $_mb_48($_mb_53($_mb_50($_mb_26), (s) => $_mb_51(requested, s)));
        if (!(chosen.len === 0) && chosen.len === requested.length) {
          const missing = $_mb_75($_mb_63(v, "missing_evidence"), $_mb_71, 128);
          const observation = $_mb_72($_mb_63(v, "generated_unix_ms"));
          const timestamp = $_mb_13(created) ? $_mb_65($_mb_66("Date"), "now", []) : created;
          const _p = "lunanexa.guide-support-report.v1";
          const _tmp = { _0: "contract_version", _1: _p };
          const _tmp$2 = { _0: "observed_unix_ms", _1: observation };
          const _tmp$3 = { _0: "report_created_unix_ms", _1: $_mb_72(timestamp) };
          const _p$2 = $_mb_71($_mb_63(payload, "correlation_receipt"));
          const _tmp$4 = { _0: "correlation_receipt", _1: _p$2 };
          const _p$3 = $_mb_39(chosen.len, (i) => {
            if (i < 0 || i >= chosen.len) {
              $panic();
            }
            return chosen.buf[i];
          });
          const _tmp$5 = { _0: "selected_sections", _1: _p$3 };
          const _tmp$6 = { _0: "missing_evidence", _1: missing };
          const _tmp$7 = { _0: "limitations", _1: $_mb_27 };
          const _p$4 = $_mb_52(chosen.len);
          const _p$5 = chosen.len;
          const _p$6 = chosen.buf;
          let _tmp$8 = 0;
          while (true) {
            const _p$7 = _tmp$8;
            if (_p$7 < _p$5) {
              const _p$8 = _p$6[_p$7];
              const _p$9 = { _0: _p$8, _1: $_mb_80(v, _p$8, missing) };
              _p$4.buf[_p$7] = _p$9;
              _tmp$8 = _p$7 + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          const output = $_mb_69(new $_mb_3([_tmp, _tmp$2, _tmp$3, _tmp$4, _tmp$5, _tmp$6, _tmp$7, { _0: "sections", _1: $_mb_69(_p$4) }], 8));
          const json = $_mb_59($_mb_66("JSON"), "stringify", [output, 0, 2]);
          const content = `${json}\n`;
          const encoder = $_mb_61($_mb_66("TextEncoder"), []);
          const bytes = $_mb_65(encoder, "encode", [content]);
          if ($_mb_54(bytes, "byteLength") <= 131072) {
            const _tmp$9 = { _0: "content", _1: content };
            const _p$7 = `lunanexa-guide-support-${$_mb_4(observation)}.json`;
            return $_mb_81($_mb_69(new $_mb_3([_tmp$9, { _0: "filename", _1: _p$7 }], 2)));
          } else {
            return $panic("The selected diagnostic evidence cannot be exported.");
          }
        } else {
          return $panic("The selected diagnostic evidence cannot be exported.");
        }
      } else {
        return $panic("The selected diagnostic evidence cannot be exported.");
      }
    } else {
      return $panic("The selected diagnostic evidence cannot be exported.");
    }
  }
  (() => {
    $_mb_57($_mb_28, "LunaNexaDiagnosticReport", $_mb_81($_mb_69(new $_mb_3([{ _0: "build", _1: $_mb_82 }, { _0: "sections", _1: $_mb_81($_mb_26) }], 2))));
  })();
})();
