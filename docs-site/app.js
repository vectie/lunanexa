// Generated from docs-site/src/reader by moon run docs-site/build.mbtx
(() => {
  function $_mb_0(param0, param1) {
    this.buf = param0;
    this.len = param1;
  }
  function $_mb_1(param0, param1) {
    this.controller = param0;
    this.search = param1;
  }
  function $_mb_2(param0, param1, param2, param3) {
    this.coro_id = param0;
    this.curr_coro = param1;
    this.run_later = param2;
    this.all_coros = param3;
  }
  function $_mb_3(param0, param1, param2) {
    this.buf = param0;
    this.start = param1;
    this.end = param2;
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
  function $_mb_18(param0, param1, param2) {
    this.buf = param0;
    this.len = param1;
    this.head = param2;
  }
  function $make_array_len_and_init(a, b) {
    const arr = new Array(a);
    arr.fill(b);
    return arr;
  }
  function $_mb_19(param0, param1, param2, param3, param4, param5, param6) {
    this.entries = param0;
    this.size = param1;
    this.capacity = param2;
    this.capacity_mask = param3;
    this.grow_at = param4;
    this.head = param5;
    this.tail = param6;
  }
  function $_mb_20(param0, param1, param2, param3, param4) {
    this.prev = param0;
    this.next = param1;
    this.psl = param2;
    this.hash = param3;
    this.key = param4;
  }
  function $_mb_21(param0, param1, param2, param3, param4) {
    this.prev = param0;
    this.next = param1;
    this.psl = param2;
    this.hash = param3;
    this.key = param4;
  }
  function $_mb_22(param0) {
    this.val = param0;
  }
  function _M0TPB8MutLocalGiE(param0) {
    this.val = param0;
  }
  function $_mb_23() {}
  $_mb_23.prototype.$tag = 0;
  var $_mb_24 = new $_mb_23();
  function $_mb_25(param0) {
    this._0 = param0;
  }
  $_mb_25.prototype.$tag = 1;
  function $_mb_26() {}
  $_mb_26.prototype.$tag = 2;
  var $_mb_27 = new $_mb_26();
  function $_mb_28() {}
  $_mb_28.prototype.$tag = 3;
  var $_mb_29 = new $_mb_28();
  function $_mb_30(param0) {
    this._0 = param0;
  }
  $_mb_30.prototype.$tag = 4;
  function $_mb_31(param0) {
    this._0 = param0;
  }
  $_mb_31.prototype.$tag = 0;
  function $_mb_32(param0) {
    this._0 = param0;
  }
  $_mb_32.prototype.$tag = 1;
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
  var $_mb_52 = (controller) => controller.abort();
  var $_mb_53 = (p, resolve, reject) => p.then(resolve, reject);
  function $_mb_54(param0) {
    this._0 = param0;
  }
  $_mb_54.prototype.$tag = 0;
  function $_mb_55(param0) {
    this._0 = param0;
  }
  $_mb_55.prototype.$tag = 1;
  function $_mb_56(param0, param1) {
    this._0 = param0;
    this._1 = param1;
  }
  $_mb_56.prototype.$tag = 0;
  function $_mb_57(param0, param1, param2) {
    this._0 = param0;
    this._1 = param1;
    this._2 = param2;
  }
  $_mb_57.prototype.$tag = 1;
  function $_mb_58(param0, param1, param2) {
    this._0 = param0;
    this._1 = param1;
    this._2 = param2;
  }
  $_mb_58.prototype.$tag = 2;
  function $_mb_59(param0, param1, param2) {
    this.coro = param0;
    this.ret = param1;
    this.err = param2;
  }
  var $_mb_60 = (signal) => signal.aborted;
  var $_mb_61 = (signal, f) => signal.addEventListener('abort', f, { once: true });
  var $_mb_62 = (signal, f) => signal.removeEventListener('abort', f);
  var $_mb_63 = () => {
     const err = new Error()
     err.name = 'AbortError'
     return err
   };
  var $_mb_64 = (f) => new Promise(f);
  function $_mb_65(param0, param1) {
    this._0 = param0;
    this._1 = param1;
  }
  $_mb_65.prototype.$tag = 0;
  function $_mb_66(param0, param1) {
    this._0 = param0;
    this._1 = param1;
  }
  $_mb_66.prototype.$tag = 1;
  function $_mb_67(param0, param1, param2) {
    this._0 = param0;
    this._1 = param1;
    this._2 = param2;
  }
  $_mb_67.prototype.$tag = 2;
  function $_mb_68(param0, param1, param2, param3) {
    this._0 = param0;
    this._1 = param1;
    this._2 = param2;
    this._3 = param3;
  }
  $_mb_68.prototype.$tag = 3;
  var $_mb_69 = (v) => v.toString();
  var $_mb_70 = (self) => self.toString();
  var $_mb_71 = () => globalThis;
  var $_mb_72 = (obj, key) => obj[key];
  var $_mb_73 = (obj, key, value) => { obj[key] = value };
  var $_mb_74 = (self, args) => self(...args);
  var $_mb_75 = (self, key, args) => self[key](...args);
  var $_mb_76 = (self, args) => new self(...args);
  var $_mb_77 = () => new Object();
  var $_mb_78 = () => null;
  var $_mb_79 = (op, on_ok, on_error) => { try { on_ok(op()); } catch (e) { on_error(e); } };
  var $_mb_80 = () => undefined;
  function $_mb_81(param0) {
    this.val = param0;
  }
  function $_mb_82(param0) {
    this._0 = param0;
  }
  $_mb_82.prototype.$tag = 0;
  function $_mb_83(param0) {
    this._0 = param0;
  }
  $_mb_83.prototype.$tag = 1;
  function $_mb_84(param0) {
    this._0 = param0;
  }
  $_mb_84.prototype.$tag = 0;
  function $_mb_85(param0) {
    this._0 = param0;
  }
  $_mb_85.prototype.$tag = 1;
  var $_mb_86 = (value) => Object.is(typeof value, 'boolean');
  var $_mb_87 = (n) => Object.is(n, null);
  var $_mb_88 = (n) => Object.is(n, undefined);
  var $_mb_89 = (n) => Object.is(typeof n, "number");
  var $_mb_90 = (n) => Object.is(typeof n, "string");
  var $_mb_91 = (n) => Object.is(typeof n, "symbol");
  var $_mb_92 = (self) => self.cause;
  function $_mb_93() {}
  $_mb_93.prototype.$tag = 0;
  var $_mb_94 = new $_mb_93();
  function $_mb_95(param0) {
    this._0 = param0;
  }
  $_mb_95.prototype.$tag = 1;
  function $_mb_96() {}
  $_mb_96.prototype.$tag = 0;
  var $_mb_97 = new $_mb_96();
  function $_mb_98(param0) {
    this._0 = param0;
  }
  $_mb_98.prototype.$tag = 1;
  function $_mb_99(param0, param1, param2) {
    this._0 = param0;
    this._1 = param1;
    this._2 = param2;
  }
  $_mb_99.prototype.$tag = 0;
  function $_mb_100(param0) {
    this._0 = param0;
  }
  $_mb_100.prototype.$tag = 0;
  function $_mb_101(param0) {
    this._0 = param0;
  }
  $_mb_101.prototype.$tag = 0;
  function $_mb_102(param0, param1, param2, param3) {
    this._0 = param0;
    this._1 = param1;
    this._2 = param2;
    this._3 = param3;
  }
  $_mb_102.prototype.$tag = 1;
  function $_mb_103(param0) {
    this._0 = param0;
  }
  $_mb_103.prototype.$tag = 2;
  function $_mb_104(param0) {
    this._0 = param0;
  }
  $_mb_104.prototype.$tag = 0;
  function $_mb_105(param0, param1) {
    this._0 = param0;
    this._1 = param1;
  }
  $_mb_105.prototype.$tag = 1;
  function $_mb_106(param0, param1, param2, param3, param4) {
    this._0 = param0;
    this._1 = param1;
    this._2 = param2;
    this._3 = param3;
    this._4 = param4;
  }
  $_mb_106.prototype.$tag = 2;
  function $_mb_107(param0) {
    this.val = param0;
  }
  function $_mb_108(param0, param1) {
    this._0 = param0;
    this._1 = param1;
  }
  $_mb_108.prototype.$tag = 0;
  function $_mb_109(param0, param1) {
    this._0 = param0;
    this._1 = param1;
  }
  $_mb_109.prototype.$tag = 1;
  function $_mb_110(param0, param1, param2) {
    this._0 = param0;
    this._1 = param1;
    this._2 = param2;
  }
  $_mb_110.prototype.$tag = 2;
  function $_mb_111(param0, param1, param2, param3) {
    this._0 = param0;
    this._1 = param1;
    this._2 = param2;
    this._3 = param3;
  }
  $_mb_111.prototype.$tag = 3;
  function $_mb_112(param0, param1, param2, param3, param4) {
    this._0 = param0;
    this._1 = param1;
    this._2 = param2;
    this._3 = param3;
    this._4 = param4;
  }
  $_mb_112.prototype.$tag = 4;
  function $_mb_113(param0) {
    this._0 = param0;
  }
  $_mb_113.prototype.$tag = 0;
  function $_mb_114(param0) {
    this._0 = param0;
  }
  $_mb_114.prototype.$tag = 1;
  function $_mb_115(param0) {
    this._0 = param0;
  }
  $_mb_115.prototype.$tag = 2;
  var $_mb_116 = { method_0: $_mb_117, method_1: $_mb_118 };
  var $_mb_119 = { method_0: $_mb_120, method_1: $_mb_121, method_2: $_mb_122, method_3: $_mb_123, method_4: $_mb_124, method_5: $_mb_125 };
  function $_mb_126(_e) {
    return $_mb_127[_e.$tag]._0;
  }
  function $_mb_128(_e) {
    const _f = $_mb_127[_e.$tag]._1;
    return _f(_e);
  }
  var $_mb_129 = { _0: "", _1: $_mb_130 };
  var $_mb_131 = { _0: "", _1: $_mb_132 };
  var $_mb_133 = { _0: "", _1: $_mb_134 };
  var $_mb_135 = { _0: "moonbitlang/core/builtin.Cancelled.Cancelled", _1: $_mb_126 };
  var $_mb_127 = [$_mb_129, $_mb_131, $_mb_133, $_mb_135];
  var $_mb_136 = 0;
  var $_mb_137 = 0;
  var $_mb_138 = 0;
  var $_mb_139 = $_mb_71();
  var $_mb_140 = $_mb_141((selector, arg_1) => {
    const root = $_mb_142(arg_1, () => $_mb_143("document"));
    return $_mb_144(root, "querySelector", [selector]);
  });
  var $_mb_145 = $_mb_141((node) => {
    while (true) {
      if ($_mb_146($_mb_147(node, "firstChild"))) {
        $_mb_144($_mb_147(node, "firstChild"), "remove", []);
        continue;
      } else {
        break;
      }
    }
    return $_mb_148();
  });
  var $_mb_149 = $_mb_141("lunanexa.locale");
  const _p = $_mb_150();
  var $_mb_151 = _p;
  var $_mb_152 = $_mb_153(new $_mb_0([{ _0: "book", _1: $_mb_151 }, { _0: "evidence", _1: $_mb_151 }, { _0: "page", _1: $_mb_151 }, { _0: "pageById", _1: $_mb_154("Map", []) }, { _0: "groupById", _1: $_mb_154("Map", []) }, { _0: "sourceById", _1: $_mb_154("Map", []) }, { _0: "petPending", _1: $_mb_155(false) }, { _0: "advancedVisible", _1: $_mb_155(false) }, { _0: "locale", _1: $_mb_141("zh-CN") }, { _0: "localization", _1: $_mb_151 }], 10));
  var $_mb_156 = $_mb_141((value) => $_mb_157($_mb_143("String"), [$_mb_158(value, () => $_mb_141(""))]));
  var $_mb_159 = $_mb_141((tag, arg_1) => {
    const options = $_mb_142(arg_1, () => $_mb_153(new $_mb_0([], 0)));
    const node = $_mb_144($_mb_143("document"), "createElement", [tag]);
    if ($_mb_146($_mb_147(options, "className"))) {
      $_mb_160(node, "className", $_mb_147(options, "className"));
    }
    if ($_mb_146($_mb_155(!$_mb_161($_mb_147(options, "text"), $_mb_148())))) {
      $_mb_160(node, "textContent", $_mb_157($_mb_156, [$_mb_147(options, "text")]));
    }
    if ($_mb_146($_mb_147(options, "attrs"))) {
      const _bind = $_mb_162($_mb_144($_mb_143("Object"), "entries", [$_mb_147(options, "attrs")]));
      const _bind$2 = _bind.len;
      const _bind$3 = _bind.buf;
      let _tmp = 0;
      while (true) {
        const _ = _tmp;
        if (_ < _bind$2) {
          const element_2167 = _bind$3[_];
          const name = $_mb_147(element_2167, "0");
          const value = $_mb_147(element_2167, "1");
          if ($_mb_146($_mb_163($_mb_155(!$_mb_161(value, $_mb_148())), () => $_mb_155(!$_mb_161(value, $_mb_151))))) {
            $_mb_144(node, "setAttribute", [name, $_mb_157($_mb_156, [value])]);
          }
          _tmp = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
    }
    return node;
  });
  var $_mb_164 = $_mb_141((value) => $_mb_146($_mb_144($_mb_143("Array"), "isArray", [value])) ? value : $_mb_165([]));
  var $_mb_166 = $_mb_147($_mb_147($_mb_143("document"), "currentScript"), "src");
  var $_mb_167 = $_mb_146($_mb_166) ? $_mb_154("URL", [$_mb_166]) : $_mb_151;
  var $_mb_168 = $_mb_146($_mb_163($_mb_163($_mb_167, () => $_mb_155($_mb_161($_mb_147($_mb_167, "origin"), $_mb_147($_mb_147($_mb_143("window"), "location"), "origin")))), () => $_mb_144($_mb_154("RegExp", [$_mb_141("\\/releases\\/[a-f0-9]{64}\\/app\\.js$"), $_mb_141("")]), "test", [$_mb_147($_mb_167, "pathname")]))) ? $_mb_154("URL", [$_mb_141("./"), $_mb_167]) : $_mb_151;
  var $_mb_169 = $_mb_141((path) => $_mb_146($_mb_168) ? $_mb_147($_mb_154("URL", [path, $_mb_168]), "href") : path);
  var $_mb_170 = $_mb_141((value) => $_mb_155($_mb_161($_mb_147(value, "visibility"), $_mb_141("advanced"))));
  var $_mb_171 = $_mb_141((selector, arg_1) => {
    const root = $_mb_142(arg_1, () => $_mb_143("document"));
    return $_mb_165($_mb_172([$_mb_173($_mb_144($_mb_143("Array"), "from", [$_mb_144(root, "querySelectorAll", [selector])]))]));
  });
  var $_mb_174 = new $_mb_1($_mb_148(), $_mb_148());
  var _M0FPB4seed = $_mb_6();
  const _bind = [];
  const _tmp = $_mb_175(new $_mb_3(_bind, 0, 0), undefined);
  const _bind$2 = [];
  var $_mb_176 = new $_mb_2(0, undefined, _tmp, $_mb_177(new $_mb_3(_bind$2, 0, 0), undefined));
  var $_mb_178 = $_mb_176;
  var $_mb_179 = 1;
  var $_mb_180 = $_mb_141((page) => $_mb_163($_mb_157($_mb_143("Boolean"), [page]), () => $_mb_181($_mb_147($_mb_152, "advancedVisible"), () => $_mb_155(!$_mb_146($_mb_157($_mb_170, [page]))))));
  var $_mb_182 = $_mb_165([$_mb_153(new $_mb_0([{ _0: "key", _1: $_mb_141("guide_area") }, { _0: "title", _1: $_mb_141("User guide") }, { _0: "start", _1: $_mb_141("client-api") }, { _0: "groups", _1: $_mb_165([$_mb_141("quickstart"), $_mb_141("tutorials"), $_mb_141("overview"), $_mb_141("roadmap")]) }], 4)), $_mb_153(new $_mb_0([{ _0: "key", _1: $_mb_141("operator_area") }, { _0: "title", _1: $_mb_141("Operations") }, { _0: "start", _1: $_mb_141("operator-console") }, { _0: "groups", _1: $_mb_165([$_mb_141("operator-start"), $_mb_141("operations"), $_mb_141("deployment"), $_mb_141("troubleshooting"), $_mb_141("reference"), $_mb_141("concepts"), $_mb_141("advanced")]) }], 4)), $_mb_153(new $_mb_0([{ _0: "key", _1: $_mb_141("course_area") }, { _0: "title", _1: $_mb_141("Courses") }, { _0: "start", _1: $_mb_141("ai-course-map") }, { _0: "groups", _1: $_mb_165([]) }], 4))]);
  var $_mb_183 = $_mb_155($_mb_161($_mb_147($_mb_147($_mb_147($_mb_143("document"), "documentElement"), "dataset"), "coursebookAsk"), $_mb_141("enabled")));
  var $_mb_184 = $_mb_141((block) => $_mb_181($_mb_147($_mb_152, "advancedVisible"), () => $_mb_155(!$_mb_146($_mb_157($_mb_170, [block])))));
  var $_mb_185 = $_mb_141("moonbook.repository-coursebook.v1");
  var $_mb_186 = $_mb_141("moonbook.repository-coursebook-evidence.v1");
  function $_mb_187(acc, input) {
    const _p$2 = (acc >>> 0) + ((Math.imul(input, -1028477379) | 0) >>> 0) | 0;
    return Math.imul(_p$2 << 17 | (_p$2 >>> 15 | 0), 668265263) | 0;
  }
  function $_mb_188(self, input) {
    self.acc = $_mb_187(self.acc, input);
  }
  function $_mb_189(self, value) {
    self.acc = (self.acc >>> 0) + (4 >>> 0) | 0;
    $_mb_188(self, value);
  }
  function $_mb_190(self, start, end) {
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
  function $_mb_191(dst, dst_offset, src, src_offset, len) {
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
  function $_mb_192(dst, dst_offset, src, src_offset, len) {
    $_mb_191(dst, dst_offset, src, src_offset, len);
  }
  function $_mb_193(src, allocate_len, src_offset, dst_offset, blit_len) {
    const dst = new Array(allocate_len);
    $_mb_192(dst, dst_offset, src, src_offset, blit_len);
    return dst;
  }
  function $_mb_194(self, obj) {
    const _p$2 = { self: self, method_table: $_mb_119 };
    _p$2.method_table.method_2(_p$2.self, obj);
  }
  function $_mb_195(self, obj) {
    const _p$2 = { self: self, method_table: $_mb_119 };
    _p$2.method_table.method_0(_p$2.self, obj);
  }
  function $_mb_196(self, obj) {
    $_mb_197(obj, { self: self, method_table: $_mb_119 });
  }
  function $_mb_198(src, allocate_len, len, src_offset, dst_offset) {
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
      return $_mb_193(src, allocate_len, src_offset, dst_offset, len);
    } else {
      const _string_builder = $_mb_199(8);
      const _p$2 = "bounds check failed: allocate_len = ";
      _string_builder.val = `${_string_builder.val}${_p$2}`;
      $_mb_196(_string_builder, allocate_len);
      const _p$3 = ", src_offset = ";
      _string_builder.val = `${_string_builder.val}${_p$3}`;
      $_mb_196(_string_builder, src_offset);
      const _p$4 = ", dst_offset = ";
      _string_builder.val = `${_string_builder.val}${_p$4}`;
      $_mb_196(_string_builder, dst_offset);
      const _p$5 = ", len = ";
      _string_builder.val = `${_string_builder.val}${_p$5}`;
      $_mb_196(_string_builder, len);
      const _p$6 = ", src.length = ";
      _string_builder.val = `${_string_builder.val}${_p$6}`;
      $_mb_196(_string_builder, src.length);
      return $panic(_string_builder.val);
    }
  }
  function $_mb_199(capacity) {
    return capacity >= 0 ? new $_mb_5("") : $panic("capacity must be non-negative");
  }
  function $_mb_123(self, ch) {
    self.val = `${self.val}${String.fromCodePoint(ch)}`;
  }
  function $_mb_120(self, str) {
    self.val = `${self.val}${str}`;
  }
  function $_mb_200(self, value) {
    $_mb_189(self, value);
  }
  function $_mb_201(self, value) {
    $_mb_202(value, self);
  }
  function $_mb_203(self, value) {
    $_mb_204(value, self);
  }
  function $_mb_205(seed) {
    return new _M0TPB6Hasher((seed >>> 0) + (374761393 >>> 0) | 0);
  }
  function $_mb_206(seed$46$opt) {
    let seed;
    if (seed$46$opt === undefined) {
      seed = _M0FPB4seed;
    } else {
      const _Some = seed$46$opt;
      seed = _Some;
    }
    return $_mb_205(seed);
  }
  function $_mb_207(acc) {
    let acc$2 = acc;
    acc$2 = acc$2 ^ (acc$2 >>> 15 | 0);
    acc$2 = Math.imul(acc$2, -2048144777) | 0;
    acc$2 = acc$2 ^ (acc$2 >>> 13 | 0);
    acc$2 = Math.imul(acc$2, -1028477379) | 0;
    acc$2 = acc$2 ^ (acc$2 >>> 16 | 0);
    return acc$2;
  }
  function $_mb_208(acc) {
    return $_mb_207(acc);
  }
  function $_mb_209(self) {
    return $_mb_208(self.acc);
  }
  function $_mb_210(self) {
    const h = $_mb_206(undefined);
    $_mb_201(h, self);
    return $_mb_209(h);
  }
  function $_mb_211(self) {
    const h = $_mb_206(undefined);
    $_mb_203(h, self);
    return $_mb_209(h);
  }
  function $_mb_124(self, show) {
    show.method_table.method_0(show.self, { self: self, method_table: $_mb_119 });
  }
  function $_mb_125(self, show) {
    show.method_table.method_0(show.self, { self: self, method_table: $_mb_119 });
  }
  function $_mb_212(self, start, end) {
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
  function $_mb_121(self, value, start, len) {
    $_mb_122(self, $_mb_212(value, start, start + len | 0));
  }
  function $_mb_117(self, logger) {
    logger.method_table.method_0(logger.self, self);
  }
  function $_mb_197(self, logger) {
    logger.method_table.method_0(logger.self, $_mb_213(self));
  }
  function $_mb_130(self) {
    const logger = $_mb_199(8);
    $_mb_214(self, { self: logger, method_table: $_mb_119 });
    return logger.val;
  }
  function $_mb_132(self) {
    const logger = $_mb_199(8);
    $_mb_215(self, { self: logger, method_table: $_mb_119 });
    return logger.val;
  }
  function $_mb_134(self) {
    const logger = $_mb_199(8);
    $_mb_216(self, { self: logger, method_table: $_mb_119 });
    return logger.val;
  }
  function $_mb_217(self, obj) {
    $_mb_218(obj, self);
  }
  function $_mb_219(self) {
    const _func = self.f;
    const result = _func();
    const _bind$3 = self.size_hint;
    if (result === undefined) {
      self.size_hint = $_mb_137;
    } else {
      if (_bind$3 === undefined) {
      } else {
        const _Some = _bind$3;
        const _n = _Some;
        self.size_hint = _n > 0 ? _n - 1 | 0 : $_mb_136;
      }
    }
    return result;
  }
  function $_mb_220(self, radix) {
    return $_mb_8(self, radix);
  }
  function _M0FPB4failGuE(msg, loc) {
    const _string_builder = $_mb_199(8);
    $_mb_195(_string_builder, loc);
    const _p$2 = " FAILED: ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    $_mb_194(_string_builder, msg);
    return new $_mb_9(new $_mb_13(_string_builder.val));
  }
  function $_mb_221(f, size_hint) {
    let size_hint$2;
    if (size_hint === undefined) {
      size_hint$2 = undefined;
    } else {
      const _Some = size_hint;
      const _n = _Some;
      size_hint$2 = _n > 0 ? _n : $_mb_138;
    }
    return new $_mb_16(f, size_hint$2);
  }
  function $_mb_222(self) {
    return self.str.substring(self.start, self.end);
  }
  function $_mb_122(self, str) {
    self.val = `${self.val}${$_mb_222(str)}`;
  }
  function $_mb_118(self) {
    return self;
  }
  function $_mb_213(self) {
    return $_mb_220(self, 10);
  }
  function $_mb_223(len) {
    return new $_mb_17(new Array(len), len);
  }
  function $_mb_224(self) {
    if (self.$tag === 0) {
      return $panic();
    } else {
      const _Some = self;
      return _Some._0;
    }
  }
  function $_mb_225(self) {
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
  function $_mb_226(self, hasher) {
    $_mb_200(hasher, self);
  }
  function $_mb_216(self, logger) {
    const _Failure = self;
    const _msg = _Failure._0;
    logger.method_table.method_0(logger.self, "Failure: ");
    logger.method_table.method_0(logger.self, _msg);
  }
  function $_mb_227(self) {
    if (self.len !== 0) {
      const _buf = self.buf;
      const _head = self.head;
      const _len = self.len;
      const cap = _buf.length;
      const head_len = cap - _head | 0;
      if (head_len >= _len) {
        const _tmp$2 = $_mb_190(_buf, _head, _head + _len | 0);
        const _bind$3 = [];
        return { _0: _tmp$2, _1: new $_mb_4(_bind$3, 0, 0) };
      } else {
        return { _0: $_mb_190(_buf, _head, cap), _1: $_mb_190(_buf, 0, _len - head_len | 0) };
      }
    } else {
      const _bind$3 = [];
      const _tmp$2 = new $_mb_4(_bind$3, 0, 0);
      const _bind$4 = [];
      return { _0: _tmp$2, _1: new $_mb_4(_bind$4, 0, 0) };
    }
  }
  function $_mb_228(self, allocate_len, dst_offset) {
    if (self.len !== 0) {
      const _bind$3 = $_mb_227(self);
      const _front = _bind$3._0;
      const _back = _bind$3._1;
      const dst = $_mb_198(self.buf, allocate_len, _front.end - _front.start | 0, _front.start, dst_offset);
      $_mb_192(dst, dst_offset + (_front.end - _front.start | 0) | 0, self.buf, _back.start, _back.end - _back.start | 0);
      return dst;
    } else {
      return new Array(allocate_len);
    }
  }
  function $_mb_175(arr, capacity) {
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
    return new $_mb_18(buf, len, 0);
  }
  function $_mb_229(self) {
    const _p$2 = self.buf;
    const old_cap = _p$2.length;
    const new_cap = old_cap === 0 ? 8 : Math.imul(old_cap, 2) | 0;
    const new_buf = $_mb_228(self, new_cap, 0);
    self.head = 0;
    self.buf = new_buf;
  }
  function $_mb_230(self, value) {
    const _tmp$2 = self.len;
    const _p$2 = self.buf;
    if (_tmp$2 === _p$2.length) {
      $_mb_229(self);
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
  function $_mb_231(self) {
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
  function $_mb_232(capacity) {
    return (Math.imul(capacity / 16 | 0, 13) | 0) + ((Math.imul(capacity % 16 | 0, 13) | 0) / 16 | 0) | 0;
  }
  function $_mb_233(capacity) {
    const capacity$2 = $_mb_225(capacity);
    const _bind$3 = capacity$2 - 1 | 0;
    const _bind$4 = $_mb_232(capacity$2);
    const _bind$5 = $make_array_len_and_init(capacity$2, undefined);
    const _bind$6 = undefined;
    return new $_mb_19(_bind$5, 0, capacity$2, _bind$3, _bind$4, _bind$6, -1);
  }
  function $_mb_234(length) {
    if (length <= $_mb_232(1073741824)) {
      let capacity = $_mb_225(length);
      if (length > $_mb_232(capacity)) {
        capacity = Math.imul(capacity, 2) | 0;
      }
      return capacity;
    } else {
      return $panic("Set capacity overflow");
    }
  }
  function $_mb_235(self, idx, entry) {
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
  function $_mb_236(self, entry, new_idx) {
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
  function $_mb_237(self, idx, entry) {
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
        $_mb_236(self, entry$2, idx$2);
        return;
      } else {
        const _Some = _bind$3;
        const _curr_entry = _Some;
        if (psl > _curr_entry.psl) {
          entry$2.psl = psl;
          $_mb_236(self, entry$2, idx$2);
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
  function $_mb_238(self, outer) {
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
        $_mb_235(self, idx, outer);
        return undefined;
      } else {
        const _Some = _bind$3;
        const _curr = _Some;
        if (psl > _curr.psl) {
          $_mb_237(self, idx, _curr);
          outer.psl = psl;
          outer.prev = self.tail;
          $_mb_235(self, idx, outer);
          return undefined;
        } else {
          _tmp$2 = psl + 1 | 0;
          _tmp$3 = idx + 1 & self.capacity_mask;
          continue;
        }
      }
    }
  }
  function $_mb_239(self) {
    const old_head = self.head;
    const new_capacity = self.capacity << 1;
    self.entries = $make_array_len_and_init(new_capacity, undefined);
    self.capacity = new_capacity;
    self.capacity_mask = new_capacity - 1 | 0;
    self.grow_at = $_mb_232(self.capacity);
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
        $_mb_238(self, _e);
        _tmp$2 = next_in_chain;
        continue;
      }
    }
  }
  function $_mb_240(self, key, hash) {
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
            $_mb_239(self);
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
              $_mb_239(self);
              _tmp$2 = 0;
              _tmp$3 = hash & self.capacity_mask;
              continue;
            }
            $_mb_237(self, idx$2, _curr_entry);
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
    const entry = new $_mb_20(_bind$3, _bind$4, psl, hash, key);
    $_mb_235(self, idx, entry);
  }
  function $_mb_241(self, key, hash) {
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
            $_mb_239(self);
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
              $_mb_239(self);
              _tmp$2 = 0;
              _tmp$3 = hash & self.capacity_mask;
              continue;
            }
            $_mb_237(self, idx$2, _curr_entry);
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
    $_mb_235(self, idx, entry);
  }
  function $_mb_242(self, key) {
    $_mb_240(self, key, $_mb_210(key));
  }
  function $_mb_243(self, key) {
    $_mb_241(self, key, $_mb_211(key));
  }
  function $_mb_177(arr, capacity) {
    const length = arr.end - arr.start | 0;
    let capacity$2;
    if (capacity === undefined) {
      capacity$2 = length === 0 ? 8 : $_mb_234(length);
    } else {
      const _Some = capacity;
      const _capacity = _Some;
      capacity$2 = _capacity >= 0 ? $_mb_234(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
    }
    const m = $_mb_233(capacity$2);
    const _bind$3 = arr.end - arr.start | 0;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$3) {
        const e = arr.buf[arr.start + _ | 0];
        $_mb_242(m, e);
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return m;
  }
  function $_mb_244(arr, capacity) {
    const length = arr.end - arr.start | 0;
    let capacity$2;
    if (capacity === undefined) {
      capacity$2 = length === 0 ? 8 : $_mb_234(length);
    } else {
      const _Some = capacity;
      const _capacity = _Some;
      capacity$2 = _capacity >= 0 ? $_mb_234(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
    }
    const m = $_mb_233(capacity$2);
    const _bind$3 = arr.end - arr.start | 0;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$3) {
        const e = arr.buf[arr.start + _ | 0];
        $_mb_243(m, e);
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return m;
  }
  function $_mb_245(self, entry) {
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
  function $_mb_246(self, idx) {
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
            $_mb_236(self, _x, cur);
            _tmp$2 = next;
            continue;
          }
        }
      }
      self.entries[cur] = undefined;
      return;
    }
  }
  function $_mb_247(self, key) {
    const hash = $_mb_211(key);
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
          $_mb_245(self, _entry);
          $_mb_246(self, idx);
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
  function $_mb_248(self) {
    const curr_entry = new $_mb_22(self.head);
    const len = self.size;
    const remaining = new _M0TPB8MutLocalGiE(len);
    return $_mb_221(() => {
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
  function $_mb_202(self, hasher) {
    $_mb_226(self.coro_id, hasher);
  }
  function $_mb_249() {
    const _p$2 = $_mb_178.curr_coro;
    if (_p$2 === undefined) {
      return $panic();
    } else {
      const _p$3 = _p$2;
      return _p$3;
    }
  }
  function $_mb_250() {
    const _p$2 = $_mb_178.run_later;
    return !(_p$2.len === 0);
  }
  function $_mb_251() {
    const _p$2 = $_mb_178.run_later;
    const n = _p$2.len;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < n) {
        const _bind$3 = $_mb_231($_mb_178.run_later);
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
            _coro.state = $_mb_29;
            const last_coro = $_mb_178.curr_coro;
            $_mb_178.curr_coro = _coro;
            if (_coro.cancelled && !_coro.shielded) {
              _cont(1);
            } else {
              _cont(0);
            }
            $_mb_178.curr_coro = last_coro;
          }
        }
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  }
  function $_mb_204(self, hasher) {
    $_mb_226(self.coro_id, hasher);
  }
  function $_mb_252(self) {
    if (!self.ready) {
      const _bind$3 = self.state;
      if (_bind$3.$tag === 4) {
        self.ready = true;
        $_mb_230($_mb_178.run_later, self);
        return;
      } else {
        return;
      }
    } else {
      return;
    }
  }
  function $_mb_253(self) {
    self.cancelled = true;
    if (!self.shielded) {
      $_mb_252(self);
      return;
    } else {
      return;
    }
  }
  function $_mb_254(_cont) {
    const _bind$3 = $_mb_178.curr_coro;
    if (_bind$3 === undefined) {
      return $panic();
    } else {
      const _Some = _bind$3;
      const _coro = _Some;
      if (_coro.cancelled && !_coro.shielded) {
        return $_mb_179;
      }
      const _bind$4 = _coro.state;
      if (_bind$4.$tag === 3) {
        _coro.state = new $_mb_30(_cont);
      } else {
        $panic();
      }
      return undefined;
    }
  }
  function $_mb_255(_state) {
    const _State_0 = _state;
    const _cont_param = _State_0._0;
    if (_cont_param === 0) {
      return new $_mb_32(undefined);
    } else {
      return new $_mb_31($_mb_12);
    }
  }
  function $_mb_256(_cont, _err_cont) {
    const _bind$3 = $_mb_254((_cont_param) => {
      let _err;
      _L: {
        const _bind$4 = $_mb_255(new $_mb_33(_cont_param));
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
      return new $_mb_32(-1);
    } else {
      const _Some = _bind$3;
      const _payload = _Some;
      return $_mb_255(new $_mb_33(_payload));
    }
  }
  function $_mb_257(_state) {
    let _tmp$2 = _state;
    _L: while (true) {
      const _state$2 = _tmp$2;
      switch (_state$2.$tag) {
        case 0: {
          const _State_0 = _state$2;
          const coro = _State_0._1;
          const _it = $_mb_248(coro.downstream);
          while (true) {
            const _bind$3 = $_mb_219(_it);
            if (_bind$3 === undefined) {
              break;
            } else {
              const _Some = _bind$3;
              const _coro = _Some;
              $_mb_252(_coro);
              continue;
            }
          }
          return $_mb_247($_mb_178.all_coros, coro);
        }
        case 1: {
          const _$42$try$47$98 = _state$2;
          const coro$2 = _$42$try$47$98._1;
          const _try_err = _$42$try$47$98._0;
          coro$2.state = new $_mb_25(_try_err);
          _tmp$2 = new $_mb_34(undefined, coro$2);
          continue _L;
        }
        case 2: {
          const _State_2 = _state$2;
          const coro$3 = _State_2._1;
          const _bind$3 = coro$3.state;
          if (_bind$3.$tag === 3) {
            coro$3.state = $_mb_24;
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
          if (_err.$tag === 3) {
            coro$4.state = $_mb_27;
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
  function $_mb_258(f, loc) {
    $_mb_178.coro_id = $_mb_178.coro_id + 1 | 0;
    const _bind$3 = $_mb_29;
    const _bind$4 = [];
    const _bind$5 = $_mb_244(new $_mb_4(_bind$4, 0, 0), undefined);
    const _bind$6 = $_mb_178.coro_id;
    const coro = new $_mb_38(_bind$6, _bind$3, false, false, true, _bind$5, loc);
    const run = (_discard_) => {
      let _err;
      _L: {
        _L$2: {
          const _bind$7 = f((_cont_param) => {
            const _bind$8 = $_mb_257(new $_mb_36(_cont_param, coro));
            if (_bind$8 === -1) {
              return;
            } else {
              return;
            }
          }, (_cont_param) => {
            const _bind$8 = $_mb_257(new $_mb_37(_cont_param, coro));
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
            $_mb_257(new $_mb_36(_payload, coro));
          }
          break _L;
        }
        $_mb_257(new $_mb_37(_err, coro));
      }
    };
    coro.state = new $_mb_30(run);
    $_mb_230($_mb_178.run_later, coro);
    $_mb_243($_mb_178.all_coros, coro);
    return coro;
  }
  function $_mb_259(_state) {
    let _tmp$2 = _state;
    _L: while (true) {
      const _state$2 = _tmp$2;
      switch (_state$2.$tag) {
        case 0: {
          const _$42$cancellation_handler$47$167 = _state$2;
          const _err = _$42$cancellation_handler$47$167._0;
          if (_err.$tag === 3) {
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
  function $_mb_260(f, _cont, _err_cont) {
    const _bind$3 = $_mb_178.curr_coro;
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
              const _bind$5 = $_mb_259(new $_mb_41(_cont_param));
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
        return $_mb_259(new $_mb_41(_err));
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
              const _bind$5 = $_mb_259(new $_mb_43(_cont_param, _defer));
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
              const _bind$5 = $_mb_259(new $_mb_42(_cont_param, _defer));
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
            return $_mb_259(new $_mb_43(_payload, _defer));
          }
        }
        return $_mb_259(new $_mb_42(_err, _defer));
      }
    }
  }
  function $_mb_261(_state) {
    if (_state.$tag === 0) {
      const _$42$cancellation_handler$47$176 = _state;
      const _err = _$42$cancellation_handler$47$176._0;
      if (_err.$tag === 3) {
        return new $_mb_45($_mb_47);
      } else {
        return new $_mb_44(_err);
      }
    } else {
      const _State_1 = _state;
      const _cont_param = _State_1._0;
      return new $_mb_45(new $_mb_48(_cont_param));
    }
  }
  function $_mb_262(f, _cont, _err_cont) {
    let _err;
    _L: {
      const _bind$3 = f((_cont_param) => {
        let _err$2;
        _L$2: {
          const _bind$4 = $_mb_261(new $_mb_50(_cont_param));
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
          const _bind$4 = $_mb_261(new $_mb_49(_cont_param));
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
        return $_mb_261(new $_mb_50(_payload));
      } else {
        return new $_mb_45(undefined);
      }
    }
    return $_mb_261(new $_mb_49(_err));
  }
  function $_mb_263() {
    const _p$2 = $_mb_178.all_coros;
    if (!(_p$2.size === 0)) {
      $_mb_251();
      if ($_mb_250()) {
        $_mb_51(0, $_mb_263);
        return;
      } else {
        return;
      }
    } else {
      return;
    }
  }
  function $_mb_264(_state) {
    let _tmp$2 = _state;
    _L: while (true) {
      const _state$2 = _tmp$2;
      switch (_state$2.$tag) {
        case 0: {
          const _$42$defer_try$47$94 = _state$2;
          const _defer = _$42$defer_try$47$94._1;
          const _err = _$42$defer_try$47$94._0;
          _defer();
          return new $_mb_54(_err);
        }
        case 1: {
          const _State_1 = _state$2;
          const _defer$2 = _State_1._2;
          const waiter = _State_1._1;
          const _bind$3 = waiter.err;
          let _defer_result;
          if (_bind$3 === undefined) {
            _defer_result = $_mb_224(waiter.ret);
          } else {
            const _Some = _bind$3;
            const _err$2 = _Some;
            _tmp$2 = new $_mb_56(_err$2, _defer$2);
            continue _L;
          }
          _defer$2();
          return new $_mb_55(new $_mb_48(_defer_result));
        }
        default: {
          const _$42$defer_try$47$95 = _state$2;
          const _defer$3 = _$42$defer_try$47$95._2;
          const controller = _$42$defer_try$47$95._1;
          const _err$2 = _$42$defer_try$47$95._0;
          $_mb_52(controller);
          _tmp$2 = new $_mb_56(_err$2, _defer$3);
          continue _L;
        }
      }
    }
  }
  function $_mb_265(promise, abort_controller, _cont, _err_cont) {
    const waiter = new $_mb_59($_mb_249(), $_mb_47, undefined);
    const resolve = (value) => {
      waiter.ret = new $_mb_48(value);
      const _bind$3 = waiter.coro;
      if (_bind$3 === undefined) {
        return;
      } else {
        const _Some = _bind$3;
        const _coro = _Some;
        $_mb_252(_coro);
        $_mb_263();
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
        $_mb_252(_coro);
        $_mb_263();
        return;
      }
    };
    $_mb_53(promise, resolve, reject);
    const _defer = () => {
      waiter.coro = undefined;
    };
    if (abort_controller.$tag === 1) {
      const _Some = abort_controller;
      const _controller = _Some._0;
      let _err;
      _L: {
        const _bind$3 = $_mb_256((_cont_param) => {
          let _err$2;
          _L$2: {
            const _bind$4 = $_mb_264(new $_mb_57(_cont_param, waiter, _defer));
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
            const _bind$4 = $_mb_264(new $_mb_58(_cont_param, _controller, _defer));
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
          return new $_mb_55($_mb_47);
        } else {
          const _Some$2 = _bind$4;
          const _payload = _Some$2;
          return $_mb_264(new $_mb_57(_payload, waiter, _defer));
        }
      }
      return $_mb_264(new $_mb_58(_err, _controller, _defer));
    } else {
      let _err;
      _L: {
        const _bind$3 = $_mb_260((_cont$2, _err_cont$2) => $_mb_256(_cont$2, _err_cont$2), (_cont_param) => {
          let _err$2;
          _L$2: {
            const _bind$4 = $_mb_264(new $_mb_57(_cont_param, waiter, _defer));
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
            const _bind$4 = $_mb_264(new $_mb_56(_cont_param, _defer));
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
          return new $_mb_55($_mb_47);
        } else {
          const _Some = _bind$4;
          const _payload = _Some;
          return $_mb_264(new $_mb_57(_payload, waiter, _defer));
        }
      }
      return $_mb_264(new $_mb_56(_err, _defer));
    }
  }
  function $_mb_266(_state) {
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
          if (_try_err.$tag === 3) {
            _tmp$2 = new $_mb_65(_try_err, _defer$3);
            continue _L;
          } else {
            _tmp$2 = new $_mb_66(reject($_mb_128(_try_err)), _defer$3);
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
            _tmp$2 = new $_mb_66(reject$2($_mb_63()), _defer$4);
            continue _L;
          } else {
            const _Some = _cont_param$2;
            const _ret = _Some._0;
            _tmp$2 = new $_mb_66(resolve(_ret), _defer$4);
            continue _L;
          }
        }
      }
    }
  }
  function $_mb_267(f, abort_signal) {
    const promise = $_mb_64((resolve, reject) => {
      $_mb_258((_cont, _err_cont) => {
        const coro = $_mb_249();
        const abort_handler = () => {
          $_mb_253(coro);
        };
        if (abort_signal.$tag === 1) {
          const _Some = abort_signal;
          const _signal = _Some._0;
          $_mb_61(_signal, abort_handler);
        }
        const _defer = () => {
          if (abort_signal.$tag === 1) {
            const _Some = abort_signal;
            const _signal = _Some._0;
            $_mb_62(_signal, abort_handler);
            return;
          } else {
            return;
          }
        };
        if (abort_signal.$tag === 1) {
          const _Some = abort_signal;
          const _signal = _Some._0;
          if ($_mb_60(_signal)) {
            $_mb_253(coro);
          }
        }
        let _err;
        _L: {
          const _bind$3 = $_mb_262(f, (_cont_param) => {
            let _err$2;
            _L$2: {
              const _bind$4 = $_mb_266(new $_mb_68(_cont_param, resolve, reject, _defer));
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
              const _bind$4 = $_mb_266(new $_mb_67(_cont_param, reject, _defer));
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
            return new $_mb_40(-1);
          } else {
            const _Some = _bind$4;
            const _payload = _Some;
            return $_mb_266(new $_mb_68(_payload, resolve, reject, _defer));
          }
        }
        return $_mb_266(new $_mb_67(_err, reject, _defer));
      }, "src/js_async/js_async.mbt:215:13-239:7@moonbitlang/async");
    });
    $_mb_263();
    return promise;
  }
  function $_mb_214(self, logger) {
    const _JsError = self;
    const _value = _JsError._0;
    logger.method_table.method_4(logger.self, { self: $_mb_69(_value), method_table: $_mb_116 });
  }
  function $_mb_268(self) {
    return self;
  }
  function $_mb_218(self, logger) {
    logger.method_table.method_0(logger.self, $_mb_70(self));
  }
  function $_mb_269(self, key) {
    return $_mb_72(self, key);
  }
  function $_mb_270(self, key) {
    return $_mb_72(self, key);
  }
  function $_mb_271(self, index) {
    return $_mb_72(self, index);
  }
  function $_mb_272(self, key, value) {
    $_mb_73(self, key, value);
  }
  function $_mb_273(self, args) {
    return $_mb_74(self, args);
  }
  function $_mb_274(self, args) {
    return $_mb_74(self, args);
  }
  function $_mb_275(self, args) {
    return $_mb_74(self, args);
  }
  function $_mb_276(self, args) {
    return $_mb_74(self, args);
  }
  function $_mb_277(self, key, args) {
    return $_mb_75(self, key, args);
  }
  function $_mb_278(self, key, args) {
    return $_mb_75(self, key, args);
  }
  function $_mb_279(self, args) {
    return $_mb_76(self, args);
  }
  function $_mb_280(op, map_ok) {
    const res = new $_mb_81(new $_mb_83($_mb_80()));
    $_mb_79(op, (v) => {
      res.val = new $_mb_83(v);
    }, (e) => {
      res.val = new $_mb_82(new $_mb_14(e));
    });
    const _bind$3 = res.val;
    if (_bind$3.$tag === 1) {
      const _Ok = _bind$3;
      const _v = _Ok._0;
      return new $_mb_85(map_ok(_v));
    } else {
      const _Err = _bind$3;
      const _e = _Err._0;
      return new $_mb_84(_e);
    }
  }
  function $_mb_281(op, map_ok$46$opt) {
    let map_ok;
    if (map_ok$46$opt === undefined) {
      map_ok = $_mb_268;
    } else {
      const _Some = map_ok$46$opt;
      map_ok = _Some;
    }
    return $_mb_280(op, map_ok);
  }
  function $_mb_282(self, key, value) {
    $_mb_73(self, key, value);
  }
  function $_mb_150() {
    return $_mb_78();
  }
  function $_mb_283(self) {
    const _Error_ = self;
    const _inner = _Error_._0;
    const cause = $_mb_92(_inner);
    return !$_mb_88(cause) ? new $_mb_48(cause) : $_mb_47;
  }
  function $_mb_215(self, logger) {
    logger.method_table.method_0(logger.self, "@js.Error: ");
    const _Error_ = self;
    const _inner = _Error_._0;
    $_mb_217(logger, _inner);
    const _bind$3 = $_mb_283(self);
    if (_bind$3.$tag === 1) {
      const _Some = _bind$3;
      const _cause_inner = _Some._0;
      logger.method_table.method_0(logger.self, "\n  caused by:\n");
      $_mb_217(logger, _cause_inner);
      return;
    } else {
      return;
    }
  }
  function $_mb_284(target, key) {
    return $_mb_270(target, key);
  }
  function $_mb_285(v) {
    return !$_mb_87(v) && !$_mb_88(v);
  }
  function $_mb_144(target, name, args) {
    return $_mb_277(target, name, args);
  }
  function $_mb_143(name) {
    return $_mb_284($_mb_139, name);
  }
  function $_mb_286(op) {
    return $_mb_281(op, undefined);
  }
  function $_mb_287(op, _cont, _err_cont) {
    const _tmp$2 = $_mb_143("Promise");
    const _bind$3 = $_mb_286(op);
    let _tmp$3;
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _tmp$3 = _ok._0;
    } else {
      return _bind$3;
    }
    const pending = $_mb_144(_tmp$2, "resolve", [_tmp$3]);
    return $_mb_265(pending, $_mb_94, _cont, _err_cont);
  }
  function $_mb_148() {
    return $_mb_143("undefined");
  }
  function $_mb_147(target, key) {
    return $_mb_285(target) ? $_mb_284(target, key) : $_mb_148();
  }
  function $_mb_288(val, fallback) {
    return $_mb_90(val) ? val : fallback;
  }
  function $_mb_289(work) {
    return $_mb_267(work, $_mb_97);
  }
  function $_mb_154(name, args) {
    return $_mb_279($_mb_143(name), args);
  }
  function $_mb_290(op) {
    let _try_err;
    _L: {
      const _bind$3 = $_mb_281(op, undefined);
      if (_bind$3.$tag === 1) {
        const _ok = _bind$3;
        return _ok._0;
      } else {
        const _err = _bind$3;
        _try_err = _err._0;
        break _L;
      }
    }
    return $_mb_148();
  }
  function $_mb_291(name, fallback) {
    const stored = $_mb_288($_mb_290(() => $_mb_144($_mb_143("localStorage"), "getItem", [name])), "");
    return stored === "" ? fallback : stored;
  }
  function $_mb_292(name, content) {
    $_mb_290(() => $_mb_144($_mb_143("localStorage"), "setItem", [name, content]));
  }
  function $_mb_141(item) {
    return item;
  }
  function $_mb_173(item) {
    return item;
  }
  function $_mb_293(item) {
    return item;
  }
  function $_mb_294(item) {
    return item;
  }
  function $_mb_155(item) {
    return item;
  }
  function $_mb_153(fields) {
    const result = $_mb_77();
    const _bind$3 = fields.len;
    const _bind$4 = fields.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$3) {
        const _foreach_element = _bind$4[_];
        const _key = _foreach_element._0;
        const _value = _foreach_element._1;
        $_mb_282(result, _key, _value);
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return result;
  }
  function $_mb_146(item) {
    return $_mb_276($_mb_143("Boolean"), [item]);
  }
  function $_mb_295(item) {
    return $_mb_274($_mb_143("String"), [item]);
  }
  function $_mb_296(item) {
    return $_mb_278($_mb_143("Array"), "isArray", [item]);
  }
  function $_mb_297(item, limit) {
    if (!$_mb_296(item)) {
      return new $_mb_17([], 0);
    }
    const n = $_mb_269(item, "length");
    const _p$2 = n < limit ? n : limit;
    if (_p$2 <= 0) {
      return new $_mb_17([], 0);
    } else {
      const _p$3 = $_mb_223(_p$2);
      let _tmp$2 = 0;
      while (true) {
        const _p$4 = _tmp$2;
        if (_p$4 < _p$2) {
          const _p$5 = $_mb_271(item, _p$4);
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
  function $_mb_298(item) {
    return $_mb_275($_mb_143("Number"), [item]);
  }
  function $_mb_161(left, right) {
    if ($_mb_89(left) && $_mb_89(right)) {
      return $_mb_298(left) === $_mb_298(right);
    }
    return $_mb_278($_mb_143("Object"), "is", [left, right]);
  }
  function $_mb_299(left, right) {
    return $_mb_90(left) || $_mb_90(right) ? $_mb_141(`${$_mb_295(left)}${$_mb_295(right)}`) : $_mb_294($_mb_298(left) + $_mb_298(right));
  }
  function $_mb_162(value) {
    return $_mb_297($_mb_144($_mb_143("Array"), "from", [value]), 2147483647);
  }
  function $_mb_165(items) {
    return $_mb_141(items);
  }
  function $_mb_172(items) {
    return $_mb_144($_mb_165(items), "flat", []);
  }
  function $_mb_300(items) {
    return $_mb_144($_mb_143("Object"), "assign", items);
  }
  function $_mb_301(source, key) {
    return $_mb_285(source) ? $_mb_270(source, $_mb_295(key)) : $_mb_148();
  }
  function $_mb_160(target, key, value) {
    $_mb_272(target, key, value);
    return value;
  }
  function $_mb_181(item, other) {
    return $_mb_146(item) ? item : other();
  }
  function $_mb_158(item, other) {
    return $_mb_285(item) ? item : other();
  }
  function $_mb_163(item, next) {
    return $_mb_146(item) ? next() : item;
  }
  function $_mb_142(item, other) {
    return $_mb_88(item) ? other() : item;
  }
  function $_mb_157(callable, args) {
    return $_mb_273(callable, args);
  }
  function $_mb_302(target, key, args) {
    return $_mb_285($_mb_147(target, key)) ? $_mb_144(target, key, args) : $_mb_148();
  }
  function $_mb_303(value) {
    return $_mb_90(value) ? "string" : $_mb_86(value) ? "boolean" : $_mb_89(value) ? "number" : $_mb_88(value) ? "undefined" : $_mb_91(value) ? "symbol" : !$_mb_87(value) && $_mb_285($_mb_147(value, "call")) ? "function" : "object";
  }
  function $_mb_304(value) {
    const normalized = $_mb_144($_mb_144($_mb_144($_mb_144($_mb_157($_mb_156, [value]), "normalize", [$_mb_141("NFKC")]), "toLowerCase", []), "replace", [$_mb_154("RegExp", [$_mb_141("[^\\p{L}\\p{N}]+"), $_mb_141("gu")]), $_mb_141("-")]), "replace", [$_mb_154("RegExp", [$_mb_141("^-+|-+$"), $_mb_141("g")]), $_mb_141("")]);
    return $_mb_181(normalized, () => $_mb_141("section"));
  }
  function $_mb_305(value) {
    return $_mb_144($_mb_154("RegExp", [$_mb_141("^[a-z0-9][a-z0-9-]{0,79}$"), $_mb_141("")]), "test", [$_mb_157($_mb_156, [value])]);
  }
  function $_mb_306(value) {
    return $_mb_163($_mb_163($_mb_144($_mb_154("RegExp", [$_mb_141("^\\.\\/images\\/[A-Za-z0-9][A-Za-z0-9._/-]*$"), $_mb_141("")]), "test", [$_mb_157($_mb_156, [value])]), () => $_mb_155(!$_mb_146($_mb_144($_mb_157($_mb_156, [value]), "includes", [$_mb_141("..")])))), () => $_mb_155(!$_mb_146($_mb_144($_mb_157($_mb_156, [value]), "includes", [$_mb_141("//")]))));
  }
  function $_mb_307(book) {
    if ($_mb_146($_mb_181($_mb_155(!$_mb_146(book)), () => $_mb_155(!$_mb_161($_mb_147(book, "contract_version"), $_mb_185))))) {
      $panic($_mb_295($_mb_141("Unsupported coursebook contract.")));
    }
    if ($_mb_146($_mb_181($_mb_155(!$_mb_146($_mb_147(book, "project"))), () => $_mb_155(!$_mb_146($_mb_144($_mb_157($_mb_156, [$_mb_147($_mb_147(book, "project"), "name")]), "trim", [])))))) {
      $panic($_mb_295($_mb_141("Project metadata is incomplete.")));
    }
    if ($_mb_146($_mb_181($_mb_155(!$_mb_146($_mb_147($_mb_157($_mb_164, [$_mb_147(book, "navigation")]), "length"))), () => $_mb_155(!$_mb_146($_mb_147($_mb_157($_mb_164, [$_mb_147(book, "pages")]), "length")))))) {
      $panic($_mb_295($_mb_141("The coursebook has no navigation or pages.")));
    }
    const page_ids = $_mb_154("Set", []);
    const _bind$3 = $_mb_162($_mb_147(book, "pages"));
    const _bind$4 = _bind$3.len;
    const _bind$5 = _bind$3.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$4) {
        const page = _bind$5[_];
        if ($_mb_146($_mb_181($_mb_155(!$_mb_146($_mb_305($_mb_147(page, "id")))), () => $_mb_144(page_ids, "has", [$_mb_147(page, "id")])))) {
          $panic($_mb_295($_mb_141("Page ids must be unique lowercase slugs.")));
        }
        if ($_mb_146($_mb_181($_mb_155(!$_mb_146($_mb_144($_mb_157($_mb_156, [$_mb_147(page, "title")]), "trim", []))), () => $_mb_155(!$_mb_146($_mb_157($_mb_164, [$_mb_147(page, "blocks")])))))) {
          $panic($_mb_295($_mb_141(`Page ${$_mb_295($_mb_147(page, "id"))} is incomplete.`)));
        }
        if ($_mb_146($_mb_163($_mb_155(!$_mb_161($_mb_147(page, "visibility"), $_mb_148())), () => $_mb_155(!$_mb_161($_mb_147(page, "visibility"), $_mb_141("advanced")))))) {
          $panic($_mb_295($_mb_141(`Page ${$_mb_295($_mb_147(page, "id"))} has an unsupported visibility.`)));
        }
        const _bind$6 = $_mb_162($_mb_147(page, "blocks"));
        const _bind$7 = _bind$6.len;
        const _bind$8 = _bind$6.buf;
        let _tmp$3 = 0;
        while (true) {
          const _$2 = _tmp$3;
          if (_$2 < _bind$7) {
            const block = _bind$8[_$2];
            if ($_mb_146($_mb_163($_mb_155(!$_mb_161($_mb_147(block, "visibility"), $_mb_148())), () => $_mb_155(!$_mb_161($_mb_147(block, "visibility"), $_mb_141("advanced")))))) {
              $panic($_mb_295($_mb_141(`Page ${$_mb_295($_mb_147(page, "id"))} has a block with unsupported visibility.`)));
            }
            if ($_mb_146($_mb_163($_mb_155($_mb_161($_mb_147(block, "kind"), $_mb_141("image"))), () => $_mb_181($_mb_155(!$_mb_146($_mb_306($_mb_147(block, "src")))), () => $_mb_155(!$_mb_146($_mb_144($_mb_157($_mb_156, [$_mb_147(block, "alt")]), "trim", []))))))) {
              $panic($_mb_295($_mb_141(`Page ${$_mb_295($_mb_147(page, "id"))} has an unsafe image.`)));
            }
            _tmp$3 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        $_mb_144(page_ids, "add", [$_mb_147(page, "id")]);
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const nav_ids = $_mb_165([]);
    const group_ids = $_mb_154("Set", []);
    const _bind$6 = $_mb_162($_mb_147(book, "navigation"));
    const _bind$7 = _bind$6.len;
    const _bind$8 = _bind$6.buf;
    let _tmp$3 = 0;
    while (true) {
      const _ = _tmp$3;
      if (_ < _bind$7) {
        const group = _bind$8[_];
        if ($_mb_146($_mb_181($_mb_155(!$_mb_146($_mb_305($_mb_147(group, "id")))), () => $_mb_144(group_ids, "has", [$_mb_147(group, "id")])))) {
          $panic($_mb_295($_mb_141("Navigation group ids must be unique lowercase slugs.")));
        }
        if ($_mb_146($_mb_163($_mb_155(!$_mb_161($_mb_147(group, "visibility"), $_mb_148())), () => $_mb_155(!$_mb_161($_mb_147(group, "visibility"), $_mb_141("advanced")))))) {
          $panic($_mb_295($_mb_141(`Navigation group ${$_mb_295($_mb_147(group, "id"))} has an unsupported visibility.`)));
        }
        $_mb_144(group_ids, "add", [$_mb_147(group, "id")]);
        const _bind$9 = $_mb_162($_mb_157($_mb_164, [$_mb_147(group, "page_ids")]));
        const _bind$10 = _bind$9.len;
        const _bind$11 = _bind$9.buf;
        let _tmp$4 = 0;
        while (true) {
          const _$2 = _tmp$4;
          if (_$2 < _bind$10) {
            const id = _bind$11[_$2];
            if ($_mb_146($_mb_155(!$_mb_146($_mb_144(page_ids, "has", [id]))))) {
              $panic($_mb_295($_mb_141(`Navigation references missing page ${$_mb_295(id)}.`)));
            }
            $_mb_144(nav_ids, "push", [id]);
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
    if ($_mb_146($_mb_181($_mb_155(!$_mb_161($_mb_147(nav_ids, "length"), $_mb_147(page_ids, "size"))), () => $_mb_155(!$_mb_161($_mb_147($_mb_154("Set", [nav_ids]), "size"), $_mb_147(page_ids, "size")))))) {
      $panic($_mb_295($_mb_141("Every page must appear exactly once in navigation.")));
    }
    return $_mb_148();
  }
  function $_mb_308(localization, book) {
    if ($_mb_146($_mb_155(!$_mb_146(localization)))) {
      return $_mb_148();
    }
    if ($_mb_146($_mb_181($_mb_155(!$_mb_161($_mb_147(localization, "contract_version"), $_mb_141("moonbook.repository-coursebook-locale.v1"))), () => $_mb_155(!$_mb_161($_mb_147(localization, "locale"), $_mb_141("zh-CN")))))) {
      $panic($_mb_295($_mb_141("Unsupported coursebook localization contract.")));
    }
    const page_by_id = $_mb_154("Map", [$_mb_144($_mb_147(book, "pages"), "map", [$_mb_141((page) => $_mb_165([$_mb_147(page, "id"), page]))])]);
    const localized_ids = $_mb_144($_mb_143("Object"), "keys", [$_mb_181($_mb_147(localization, "pages"), () => $_mb_153(new $_mb_0([], 0)))]);
    if ($_mb_146($_mb_155(!$_mb_161($_mb_147(localized_ids, "length"), $_mb_147($_mb_147(book, "pages"), "length"))))) {
      $panic($_mb_295($_mb_141("Localization must cover every coursebook page.")));
    }
    const _bind$3 = $_mb_162($_mb_144($_mb_143("Object"), "entries", [$_mb_181($_mb_147(localization, "pages"), () => $_mb_153(new $_mb_0([], 0)))]));
    const _bind$4 = _bind$3.len;
    const _bind$5 = _bind$3.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$4) {
        const element_5341 = _bind$5[_];
        const id = $_mb_147(element_5341, "0");
        const overlay = $_mb_147(element_5341, "1");
        const page = $_mb_144(page_by_id, "get", [id]);
        if ($_mb_146($_mb_155(!$_mb_146(page)))) {
          $panic($_mb_295($_mb_141(`Localization references missing page ${$_mb_295(id)}.`)));
        }
        if ($_mb_146($_mb_163($_mb_147(overlay, "blocks"), () => $_mb_155(!$_mb_161($_mb_147($_mb_147(overlay, "blocks"), "length"), $_mb_147($_mb_147(page, "blocks"), "length")))))) {
          $panic($_mb_295($_mb_141(`Localization block count differs for page ${$_mb_295(id)}.`)));
        }
        let _tmp$3 = $_mb_293(0);
        while (true) {
          const index = _tmp$3;
          if ($_mb_146($_mb_155($_mb_298(index) < $_mb_298($_mb_147($_mb_181($_mb_147(overlay, "blocks"), () => $_mb_165([])), "length"))))) {
            if ($_mb_146($_mb_163($_mb_147($_mb_301($_mb_147(overlay, "blocks"), index), "kind"), () => $_mb_155(!$_mb_161($_mb_147($_mb_301($_mb_147(overlay, "blocks"), index), "kind"), $_mb_147($_mb_301($_mb_147(page, "blocks"), index), "kind")))))) {
              $panic($_mb_295($_mb_141(`Localization block kind differs for page ${$_mb_295(id)}.`)));
            }
            if ($_mb_146($_mb_144($_mb_147($_mb_147($_mb_143("Object"), "prototype"), "hasOwnProperty"), "call", [$_mb_181($_mb_301($_mb_147(overlay, "blocks"), index), () => $_mb_153(new $_mb_0([], 0))), $_mb_141("code")]))) {
              $panic($_mb_295($_mb_141(`Localization may not replace code on page ${$_mb_295(id)}.`)));
            }
            _tmp$3 = $_mb_294($_mb_298(index) + 1);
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
    return $_mb_148();
  }
  function $_mb_309() {
    return $_mb_141($_mb_291($_mb_295($_mb_149), "") === "en" ? "en" : "zh-CN");
  }
  function $_mb_310(locale) {
    $_mb_292($_mb_295($_mb_149), $_mb_295(locale));
    return $_mb_148();
  }
  function $_mb_311(key, fallback) {
    return $_mb_146($_mb_155($_mb_161($_mb_147($_mb_152, "locale"), $_mb_141("zh-CN")))) ? $_mb_157($_mb_156, [$_mb_158($_mb_301($_mb_147($_mb_147($_mb_152, "localization"), "ui"), key), () => fallback)]) : fallback;
  }
  function $_mb_312(base, overlay) {
    if ($_mb_146($_mb_181($_mb_155($_mb_161(overlay, $_mb_148())), () => $_mb_155($_mb_161(overlay, $_mb_151))))) {
      return base;
    }
    if ($_mb_146($_mb_163($_mb_144($_mb_143("Array"), "isArray", [base]), () => $_mb_144($_mb_143("Array"), "isArray", [overlay])))) {
      return $_mb_144(base, "map", [$_mb_141((item, index) => $_mb_312(item, $_mb_301(overlay, index)))]);
    }
    if ($_mb_146($_mb_163($_mb_163($_mb_163($_mb_163(base, () => $_mb_155($_mb_161($_mb_141($_mb_303(base)), $_mb_141("object")))), () => $_mb_155(!$_mb_146($_mb_144($_mb_143("Array"), "isArray", [base])))), () => $_mb_155($_mb_161($_mb_141($_mb_303(overlay)), $_mb_141("object")))), () => $_mb_155(!$_mb_146($_mb_144($_mb_143("Array"), "isArray", [overlay])))))) {
      const result = $_mb_300([$_mb_153(new $_mb_0([], 0)), base, $_mb_153(new $_mb_0([], 0))]);
      const _bind$3 = $_mb_162($_mb_144($_mb_143("Object"), "entries", [overlay]));
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind$4) {
          const element_6921 = _bind$5[_];
          const key = $_mb_147(element_6921, "0");
          const value = $_mb_147(element_6921, "1");
          $_mb_160(result, $_mb_295(key), $_mb_312($_mb_301(base, key), value));
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return result;
    }
    return overlay;
  }
  function $_mb_313(page_or_id) {
    const page = $_mb_146($_mb_155($_mb_161($_mb_141($_mb_303(page_or_id)), $_mb_141("string")))) ? $_mb_144($_mb_147($_mb_152, "pageById"), "get", [page_or_id]) : page_or_id;
    if ($_mb_146($_mb_181($_mb_155(!$_mb_146(page)), () => $_mb_155(!$_mb_161($_mb_147($_mb_152, "locale"), $_mb_141("zh-CN")))))) {
      return page;
    }
    return $_mb_312(page, $_mb_301($_mb_147($_mb_147($_mb_152, "localization"), "pages"), $_mb_147(page, "id")));
  }
  function $_mb_314(group) {
    if ($_mb_146($_mb_155(!$_mb_161($_mb_147($_mb_152, "locale"), $_mb_141("zh-CN"))))) {
      return $_mb_181($_mb_147(group, "label"), () => $_mb_141("Coursebook"));
    }
    return $_mb_157($_mb_156, [$_mb_181($_mb_181($_mb_301($_mb_147($_mb_147($_mb_152, "localization"), "navigation"), $_mb_147(group, "id")), () => $_mb_147(group, "label")), () => $_mb_141("Coursebook"))]);
  }
  function $_mb_315(_state) {
    const _State_0 = _state;
    const required = _State_0._2;
    const path = _State_0._1;
    const _cont_param = _State_0._0;
    if ($_mb_146($_mb_155(!$_mb_146($_mb_147(_cont_param, "ok"))))) {
      if ($_mb_146($_mb_163($_mb_155(!$_mb_146(required)), () => $_mb_155($_mb_161($_mb_147(_cont_param, "status"), $_mb_293(404)))))) {
        return new $_mb_55(new $_mb_48($_mb_151));
      }
      const _bind$3 = $_mb_295($_mb_141(`Unable to load ${$_mb_295(path)}.`));
      const _bind$4 = _M0FPB4failGuE(new $_mb_7(_bind$3, 0, _bind$3.length), "docs-site/src/reader/main.mbt:741:9-741:64@vectie/lunanexa");
      if (_bind$4.$tag === 1) {
        const _ok = _bind$4;
        _ok._0;
      } else {
        return _bind$4;
      }
    }
    return new $_mb_55(new $_mb_48($_mb_144(_cont_param, "json", [])));
  }
  function $_mb_316(path, required) {
    return $_mb_173($_mb_289((_cont, _err_cont) => {
      const _bind$3 = $_mb_287(() => $_mb_157($_mb_143("fetch"), [$_mb_157($_mb_169, [path]), $_mb_153(new $_mb_0([{ _0: "headers", _1: $_mb_153(new $_mb_0([{ _0: "Accept", _1: $_mb_141("application/json") }], 1)) }, { _0: "cache", _1: $_mb_146($_mb_168) ? $_mb_141("default") : $_mb_141("no-store") }], 2))]), (_cont_param) => {
        let _err;
        _L: {
          const _bind$4 = $_mb_315(new $_mb_99(_cont_param, path, required));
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
        return $_mb_315(new $_mb_99(_payload, path, required));
      } else {
        return new $_mb_55($_mb_47);
      }
    }));
  }
  function $_mb_317(_state) {
    const _State_0 = _state;
    const _cont_param = _State_0._0;
    const book = $_mb_147(_cont_param, "0");
    const evidence = $_mb_147(_cont_param, "1");
    const localization = $_mb_147(_cont_param, "2");
    const _bind$3 = $_mb_286(() => $_mb_307(book));
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _ok._0;
    } else {
      return _bind$3;
    }
    const _bind$4 = $_mb_286(() => $_mb_308(localization, book));
    if (_bind$4.$tag === 1) {
      const _ok = _bind$4;
      _ok._0;
    } else {
      return _bind$4;
    }
    if ($_mb_146($_mb_163(evidence, () => $_mb_155(!$_mb_161($_mb_147(evidence, "contract_version"), $_mb_186))))) {
      const _bind$5 = $_mb_295($_mb_141("Unsupported coursebook evidence contract."));
      const _bind$6 = _M0FPB4failGuE(new $_mb_7(_bind$5, 0, _bind$5.length), "docs-site/src/reader/main.mbt:776:9-776:69@vectie/lunanexa");
      if (_bind$6.$tag === 1) {
        const _ok = _bind$6;
        _ok._0;
      } else {
        return _bind$6;
      }
    }
    $_mb_160($_mb_152, "book", book);
    $_mb_160($_mb_152, "evidence", evidence);
    $_mb_160($_mb_152, "localization", localization);
    $_mb_160($_mb_152, "locale", $_mb_146($_mb_163(localization, () => $_mb_155($_mb_161($_mb_309(), $_mb_141("zh-CN"))))) ? $_mb_141("zh-CN") : $_mb_141("en"));
    $_mb_160($_mb_152, "pageById", $_mb_154("Map", [$_mb_144($_mb_147(book, "pages"), "map", [$_mb_141((page) => $_mb_165([$_mb_147(page, "id"), page]))])]));
    $_mb_160($_mb_152, "groupById", $_mb_154("Map", [$_mb_144($_mb_147(book, "navigation"), "map", [$_mb_141((group) => $_mb_165([$_mb_147(group, "id"), group]))])]));
    const lessons = $_mb_144($_mb_182, "find", [$_mb_141((area) => $_mb_155($_mb_161($_mb_147(area, "key"), $_mb_141("course_area"))))]);
    $_mb_160(lessons, "groups", $_mb_144($_mb_144($_mb_147(book, "navigation"), "filter", [$_mb_141((group) => $_mb_144($_mb_147(group, "id"), "startsWith", [$_mb_141("ai-")]))]), "map", [$_mb_141((group) => $_mb_147(group, "id"))]));
    $_mb_160($_mb_152, "sourceById", $_mb_154("Map", [$_mb_144($_mb_157($_mb_164, [$_mb_147(evidence, "sources")]), "map", [$_mb_141((source) => $_mb_165([$_mb_147(source, "id"), source]))])]));
    return new $_mb_55(new $_mb_48($_mb_148()));
  }
  function $_mb_318() {
    return $_mb_173($_mb_289((_cont, _err_cont) => {
      const _bind$3 = $_mb_287(() => $_mb_144($_mb_143("Promise"), "all", [$_mb_165([$_mb_316($_mb_141("./coursebook.json"), $_mb_155(true)), $_mb_316($_mb_141("./coursebook-evidence.json"), $_mb_155(false)), $_mb_316($_mb_141("./coursebook.zh-CN.json"), $_mb_155(false))])]), (_cont_param) => {
        let _err;
        _L: {
          const _bind$4 = $_mb_317(new $_mb_100(_cont_param));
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
        return $_mb_317(new $_mb_100(_payload));
      } else {
        return new $_mb_55($_mb_47);
      }
    }));
  }
  function $_mb_319(page_id, arg_1) {
    const section_id = $_mb_142(arg_1, () => $_mb_141(""));
    const url = $_mb_154("URL", [$_mb_147($_mb_147($_mb_143("window"), "location"), "href")]);
    $_mb_144($_mb_147(url, "searchParams"), "set", [$_mb_141("page"), page_id]);
    $_mb_144($_mb_147(url, "searchParams"), "delete", [$_mb_141("slide")]);
    if ($_mb_146($_mb_147($_mb_152, "advancedVisible"))) {
      $_mb_144($_mb_147(url, "searchParams"), "set", [$_mb_141("view"), $_mb_141("advanced")]);
    } else {
      $_mb_144($_mb_147(url, "searchParams"), "delete", [$_mb_141("view")]);
    }
    $_mb_160(url, "hash", $_mb_146(section_id) ? $_mb_141(`#${$_mb_295($_mb_157($_mb_143("encodeURIComponent"), [section_id]))}`) : $_mb_141(""));
    return $_mb_141(`${$_mb_295($_mb_147(url, "pathname"))}${$_mb_295($_mb_147(url, "search"))}${$_mb_295($_mb_147(url, "hash"))}`);
  }
  function $_mb_320(hash) {
    let _try_err;
    _L: {
      const _bind$3 = $_mb_286(() => $_mb_157($_mb_143("decodeURIComponent"), [$_mb_144(hash, "slice", [$_mb_293(1)])]));
      if (_bind$3.$tag === 1) {
        const _ok = _bind$3;
        return _ok._0;
      } else {
        const _err = _bind$3;
        _try_err = _err._0;
        break _L;
      }
    }
    return $_mb_141("");
  }
  function $_mb_321() {
    const url = $_mb_154("URL", [$_mb_147($_mb_147($_mb_143("window"), "location"), "href")]);
    const candidate = $_mb_181($_mb_144($_mb_147(url, "searchParams"), "get", [$_mb_141("page")]), () => $_mb_146($_mb_155($_mb_161($_mb_144($_mb_147(url, "searchParams"), "get", [$_mb_141("view")]), $_mb_141("lecture")))) ? $_mb_141("ai-start") : $_mb_141("client-api"));
    const alias_value = $_mb_301($_mb_147($_mb_147($_mb_152, "book"), "page_aliases"), candidate);
    const routed = $_mb_146(alias_value) ? $_mb_181($_mb_301($_mb_147($_mb_147($_mb_152, "book"), "concept_pages"), $_mb_320($_mb_147(url, "hash"))), () => alias_value) : candidate;
    const page = $_mb_144($_mb_147($_mb_152, "pageById"), "get", [routed]);
    if ($_mb_146($_mb_163(alias_value, () => page))) {
      $_mb_144($_mb_147(url, "searchParams"), "set", [$_mb_141("page"), $_mb_147(page, "id")]);
      $_mb_144($_mb_143("history"), "replaceState", [$_mb_153(new $_mb_0([], 0)), $_mb_141(""), url]);
    }
    $_mb_160($_mb_152, "advancedVisible", $_mb_181($_mb_155($_mb_161($_mb_144($_mb_147(url, "searchParams"), "get", [$_mb_141("view")]), $_mb_141("advanced"))), () => $_mb_155($_mb_161($_mb_147(page, "visibility"), $_mb_141("advanced")))));
    return $_mb_181($_mb_147(page, "id"), () => $_mb_141("client-api"));
  }
  function $_mb_322() {
    return $_mb_144($_mb_182, "find", [$_mb_141((area) => $_mb_144($_mb_147(area, "groups"), "includes", [$_mb_147($_mb_147($_mb_152, "page"), "group_id")]))]);
  }
  function $_mb_323() {
    return $_mb_144($_mb_144($_mb_147($_mb_322(), "groups"), "map", [$_mb_141((id) => $_mb_144($_mb_147($_mb_152, "groupById"), "get", [id]))]), "filter", [$_mb_141((group) => $_mb_163($_mb_181($_mb_147($_mb_152, "advancedVisible"), () => $_mb_155(!$_mb_146($_mb_157($_mb_170, [group])))), () => $_mb_144($_mb_147(group, "page_ids"), "some", [$_mb_141((id) => $_mb_157($_mb_180, [$_mb_144($_mb_147($_mb_152, "pageById"), "get", [id])]))])))]);
  }
  function $_mb_324(page) {
    return $_mb_181($_mb_144($_mb_147($_mb_152, "groupById"), "get", [$_mb_147(page, "group_id")]), () => $_mb_144($_mb_147($_mb_147($_mb_152, "book"), "navigation"), "find", [$_mb_141((group) => $_mb_144($_mb_157($_mb_164, [$_mb_147(group, "page_ids")]), "includes", [$_mb_147(page, "id")]))]));
  }
  function $_mb_325() {
    if ($_mb_146($_mb_163($_mb_144($_mb_147($_mb_147($_mb_143("document"), "body"), "classList"), "contains", [$_mb_141("nav-open")]), () => $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-sidebar]")]), "contains", [$_mb_147($_mb_143("document"), "activeElement")])))) {
      $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-toggle-nav]")]), "focus", [$_mb_153(new $_mb_0([{ _0: "preventScroll", _1: $_mb_155(true) }], 1))]);
    }
    $_mb_144($_mb_147($_mb_147($_mb_143("document"), "body"), "classList"), "remove", [$_mb_141("nav-open")]);
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-toggle-nav]")]), "setAttribute", [$_mb_141("aria-expanded"), $_mb_141("false")]);
    if ($_mb_146($_mb_147($_mb_157($_mb_140, [$_mb_141("[data-pet-panel]")]), "hidden"))) {
      $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-scrim]")]), "hidden", $_mb_155(true));
    }
    return $_mb_148();
  }
  function $_mb_326(parent, items) {
    const list = $_mb_157($_mb_159, [$_mb_141("ul")]);
    const _bind$3 = $_mb_162($_mb_157($_mb_164, [items]));
    const _bind$4 = _bind$3.len;
    const _bind$5 = _bind$3.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$4) {
        const item = _bind$5[_];
        $_mb_144(list, "append", [$_mb_157($_mb_159, [$_mb_141("li"), $_mb_153(new $_mb_0([{ _0: "text", _1: item }], 1))])]);
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    $_mb_144(parent, "append", [list]);
    return $_mb_148();
  }
  function $_mb_327(value) {
    return $_mb_146($_mb_155($_mb_161($_mb_141($_mb_303(value)), $_mb_141("string")))) ? value : $_mb_157($_mb_156, [$_mb_301(value, $_mb_146($_mb_155($_mb_161($_mb_147($_mb_152, "locale"), $_mb_141("en")))) ? $_mb_141("en") : $_mb_141("zh"))]);
  }
  function $_mb_328(message) {
    const toast = $_mb_157($_mb_140, [$_mb_141("[data-toast]")]);
    $_mb_160(toast, "textContent", message);
    $_mb_160(toast, "hidden", $_mb_155(false));
    $_mb_144($_mb_143("window"), "clearTimeout", [$_mb_147($_mb_141($_mb_328), "timer")]);
    $_mb_160($_mb_141($_mb_328), "timer", $_mb_144($_mb_143("window"), "setTimeout", [$_mb_141(() => {
      $_mb_160(toast, "hidden", $_mb_155(true));
      return $_mb_148();
    }), $_mb_293(1800)]));
    return $_mb_148();
  }
  function $_mb_329(_state) {
    let _tmp$2 = _state;
    _L: while (true) {
      const _state$2 = _tmp$2;
      switch (_state$2.$tag) {
        case 0: {
          return new $_mb_55(new $_mb_48($_mb_148()));
        }
        case 1: {
          const _$42$try$47$419 = _state$2;
          const original_url = _$42$try$47$419._3;
          const from_location = _$42$try$47$419._2;
          const page_id = _$42$try$47$419._1;
          const _try_err = _$42$try$47$419._0;
          if (_try_err.$tag === 3) {
            return new $_mb_54(_try_err);
          } else {
            if ($_mb_146($_mb_155(!$_mb_161($_mb_147($_mb_147($_mb_143("window"), "location"), "href"), original_url)))) {
              return new $_mb_55(new $_mb_48($_mb_148()));
            }
            if ($_mb_146(from_location)) {
              $_mb_144($_mb_143("history"), "replaceState", [$_mb_153(new $_mb_0([{ _0: "page", _1: page_id }], 1)), $_mb_141(""), $_mb_319(page_id, $_mb_320($_mb_147($_mb_147($_mb_143("window"), "location"), "hash")))]);
            }
            if ($_mb_146($_mb_147($_mb_174.controller, "active"))) {
              $_mb_144($_mb_174.controller, "close", [$_mb_153(new $_mb_0([{ _0: "updateUrl", _1: $_mb_155(false) }, { _0: "pageId", _1: page_id }], 2))]);
            }
            const en = $_mb_155($_mb_161($_mb_147($_mb_152, "locale"), $_mb_141("en")));
            $_mb_328($_mb_146($_mb_174.controller) ? ($_mb_146(en) ? $_mb_141("Presentation could not load. Try again.") : $_mb_141("投屏加载失败，请重试。")) : $_mb_146(en) ? $_mb_141("Presentation unavailable. Reload to retry.") : $_mb_141("投屏暂不可用，请刷新后重试。"));
            _tmp$2 = new $_mb_101(undefined);
            continue _L;
          }
        }
        default: {
          _tmp$2 = new $_mb_101(undefined);
          continue _L;
        }
      }
    }
  }
  function $_mb_330(page_id, slide_id, arg_2) {
    return $_mb_173($_mb_289((_cont, _err_cont) => {
      const from_location = $_mb_142(arg_2, () => $_mb_155(false));
      const original_url = $_mb_147($_mb_147($_mb_143("window"), "location"), "href");
      if ($_mb_146($_mb_155(!$_mb_146($_mb_174.controller)))) {
        let _err;
        _L: {
          _L$2: {
            const _bind$3 = $_mb_295($_mb_141("Presentation script unavailable"));
            const _bind$4 = _M0FPB4failGuE(new $_mb_7(_bind$3, 0, _bind$3.length), "docs-site/src/reader/main.mbt:4001:11-4001:61@vectie/lunanexa");
            if (_bind$4.$tag === 1) {
              const _ok = _bind$4;
              _ok._0;
            } else {
              const _err$2 = _bind$4;
              _err = _err$2._0;
              break _L$2;
            }
            break _L;
          }
          const _bind$3 = $_mb_329(new $_mb_102(_err, page_id, from_location, original_url));
          let _tmp$2;
          if (_bind$3.$tag === 1) {
            const _ok = _bind$3;
            _tmp$2 = _ok._0;
          } else {
            return _bind$3;
          }
          return new $_mb_55(_tmp$2);
        }
      }
      let _err;
      _L: {
        const _bind$3 = $_mb_287(() => $_mb_144($_mb_174.controller, "open", [page_id, slide_id, $_mb_155(!$_mb_146(from_location))]), (_cont_param) => {
          let _err$2;
          _L$2: {
            const _bind$4 = $_mb_329(new $_mb_103(_cont_param));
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
            const _bind$4 = $_mb_329(new $_mb_102(_cont_param, page_id, from_location, original_url));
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
          return $_mb_329(new $_mb_103(_payload));
        } else {
          return new $_mb_55($_mb_47);
        }
      }
      return $_mb_329(new $_mb_102(_err, page_id, from_location, original_url));
    }));
  }
  function $_mb_331(headings) {
    const toc = $_mb_157($_mb_140, [$_mb_141("[data-toc]")]);
    const has_toc = $_mb_155($_mb_298($_mb_147(headings, "length")) > $_mb_298($_mb_293(1)));
    $_mb_160($_mb_144(toc, "closest", [$_mb_141("aside")]), "hidden", $_mb_155(!$_mb_146(has_toc)));
    $_mb_144($_mb_147($_mb_157($_mb_140, [$_mb_141(".coursebook-layout")]), "classList"), "toggle", [$_mb_141("without-toc"), $_mb_155(!$_mb_146(has_toc))]);
    $_mb_157($_mb_145, [toc]);
    const _bind$3 = $_mb_162(headings);
    const _bind$4 = _bind$3.len;
    const _bind$5 = _bind$3.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$4) {
        const heading = _bind$5[_];
        const link = $_mb_157($_mb_159, [$_mb_141("a"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(heading, "textContent") }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "href", _1: $_mb_141(`#${$_mb_295($_mb_157($_mb_143("encodeURIComponent"), [$_mb_147(heading, "id")]))}`) }, { _0: "data-level", _1: $_mb_146($_mb_155($_mb_161($_mb_147(heading, "tagName"), $_mb_141("H3")))) ? $_mb_141("3") : $_mb_141("2") }], 2)) }], 2))]);
        $_mb_144(link, "addEventListener", [$_mb_141("click"), $_mb_141((event) => {
          $_mb_144(event, "preventDefault", []);
          $_mb_144($_mb_143("history"), "replaceState", [$_mb_153(new $_mb_0([{ _0: "page", _1: $_mb_147($_mb_147($_mb_152, "page"), "id") }], 1)), $_mb_141(""), $_mb_319($_mb_147($_mb_147($_mb_152, "page"), "id"), $_mb_147(heading, "id"))]);
          $_mb_144(heading, "scrollIntoView", [$_mb_153(new $_mb_0([{ _0: "behavior", _1: $_mb_146($_mb_147($_mb_157($_mb_143("matchMedia"), [$_mb_141("(prefers-reduced-motion: reduce)")]), "matches")) ? $_mb_141("auto") : $_mb_141("smooth") }], 1))]);
          return $_mb_148();
        })]);
        $_mb_144(toc, "append", [link]);
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return $_mb_148();
  }
  function $_mb_332() {
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-pet-panel]")]), "hidden", $_mb_155(true));
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-open-pet]")]), "setAttribute", [$_mb_141("aria-expanded"), $_mb_141("false")]);
    if ($_mb_146($_mb_155(!$_mb_146($_mb_144($_mb_147($_mb_147($_mb_143("document"), "body"), "classList"), "contains", [$_mb_141("nav-open")]))))) {
      $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-scrim]")]), "hidden", $_mb_155(true));
    }
    return $_mb_148();
  }
  function $_mb_333() {
    const key = $_mb_141("moonbook.coursebook.pet.session.v1");
    let _try_err;
    _L: {
      const _bind$3 = $_mb_286(() => {
        const current = $_mb_144($_mb_143("sessionStorage"), "getItem", [key]);
        if ($_mb_146($_mb_144($_mb_154("RegExp", [$_mb_141("^[A-Za-z0-9_-]{1,80}$"), $_mb_141("")]), "test", [$_mb_181(current, () => $_mb_141(""))]))) {
          return current;
        }
        const generated = $_mb_144($_mb_141(`browser-${$_mb_295($_mb_144($_mb_144($_mb_143("crypto"), "randomUUID", []), "replaceAll", [$_mb_141("-"), $_mb_141("")]))}`), "slice", [$_mb_293(0), $_mb_293(80)]);
        $_mb_144($_mb_143("sessionStorage"), "setItem", [key, generated]);
        return generated;
      });
      if (_bind$3.$tag === 1) {
        const _ok = _bind$3;
        return _ok._0;
      } else {
        const _err = _bind$3;
        _try_err = _err._0;
        break _L;
      }
    }
    return $_mb_141("browser");
  }
  function $_mb_334() {
    return $_mb_144($_mb_323(), "flatMap", [$_mb_141((group) => $_mb_144($_mb_157($_mb_164, [$_mb_147(group, "page_ids")]), "filter", [$_mb_141((id) => $_mb_157($_mb_180, [$_mb_144($_mb_147($_mb_152, "pageById"), "get", [id])]))]))]);
  }
  function $_mb_335(page) {
    const container = $_mb_157($_mb_140, [$_mb_141("[data-source-list]")]);
    $_mb_157($_mb_145, [container]);
    const list = $_mb_157($_mb_159, [$_mb_141("ul"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("source-list") }], 1))]);
    const _bind$3 = $_mb_162($_mb_157($_mb_164, [$_mb_147(page, "source_ids")]));
    const _bind$4 = _bind$3.len;
    const _bind$5 = _bind$3.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$4) {
        const source_id = _bind$5[_];
        const source = $_mb_144($_mb_147($_mb_152, "sourceById"), "get", [source_id]);
        const label = $_mb_146(source) ? $_mb_141(`${$_mb_295($_mb_147(source, "id"))} · ${$_mb_295($_mb_181($_mb_181($_mb_147(source, "path"), () => $_mb_147(source, "kind")), () => $_mb_141("source")))}`) : $_mb_141(`${$_mb_295(source_id)} · evidence record unavailable`);
        $_mb_144(list, "append", [$_mb_157($_mb_159, [$_mb_141("li"), $_mb_153(new $_mb_0([{ _0: "text", _1: label }], 1))])]);
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    if ($_mb_146($_mb_155(!$_mb_146($_mb_147(list, "childElementCount"))))) {
      $_mb_144(list, "append", [$_mb_157($_mb_159, [$_mb_141("li"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_311($_mb_141("no_sources"), $_mb_141("No source references were published for this page.")) }], 1))])]);
    }
    const repo = $_mb_147($_mb_147($_mb_152, "evidence"), "repository");
    if ($_mb_146(repo)) {
      $_mb_144(list, "append", [$_mb_157($_mb_159, [$_mb_141("li"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_144($_mb_144($_mb_144($_mb_311($_mb_141("inspected_repository"), $_mb_141(`Inspected ${$_mb_295($_mb_181($_mb_147(repo, "revision"), () => $_mb_141("unknown revision")))} · working tree ${$_mb_295($_mb_181($_mb_147(repo, "working_tree"), () => $_mb_141("unknown")))} · ${$_mb_295($_mb_181($_mb_147(repo, "inspected_at"), () => $_mb_141("time unavailable")))}`)), "replace", [$_mb_141("{revision}"), $_mb_181($_mb_147(repo, "revision"), () => $_mb_141("unknown revision"))]), "replace", [$_mb_141("{working_tree}"), $_mb_181($_mb_147(repo, "working_tree"), () => $_mb_141("unknown"))]), "replace", [$_mb_141("{time}"), $_mb_181($_mb_147(repo, "inspected_at"), () => $_mb_141("time unavailable"))]) }], 1))])]);
    }
    $_mb_144(container, "append", [list]);
    return $_mb_148();
  }
  function $_mb_336(page_id, label, arg_2) {
    const group_10955 = $_mb_142(arg_2, () => $_mb_153(new $_mb_0([], 0)));
    const class_name = $_mb_142($_mb_147(group_10955, "className"), () => $_mb_141(""));
    const section_id = $_mb_142($_mb_147(group_10955, "sectionId"), () => $_mb_141(""));
    const link = $_mb_157($_mb_159, [$_mb_141("a"), $_mb_153(new $_mb_0([{ _0: "className", _1: class_name }, { _0: "text", _1: label }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "href", _1: $_mb_319(page_id, section_id) }], 1)) }], 3))]);
    $_mb_144(link, "addEventListener", [$_mb_141("click"), $_mb_141((event) => {
      if ($_mb_146($_mb_181($_mb_181($_mb_181($_mb_181($_mb_155(!$_mb_161($_mb_147(event, "button"), $_mb_293(0))), () => $_mb_147(event, "metaKey")), () => $_mb_147(event, "ctrlKey")), () => $_mb_147(event, "shiftKey")), () => $_mb_147(event, "altKey")))) {
        return $_mb_148();
      }
      $_mb_144(event, "preventDefault", []);
      const client_switch = $_mb_302($_mb_147($_mb_147(link, "parentElement"), "classList"), "contains", [$_mb_141("client-nav")]);
      $_mb_337(page_id, $_mb_153(new $_mb_0([{ _0: "sectionId", _1: section_id }], 1)));
      if ($_mb_146(client_switch)) {
        $_mb_302($_mb_157($_mb_140, [$_mb_141(".client-nav [aria-current]")]), "focus", [$_mb_153(new $_mb_0([{ _0: "preventScroll", _1: $_mb_155(true) }], 1))]);
      }
      return $_mb_148();
    })]);
    return link;
  }
  function $_mb_337(page_id, arg_1) {
    const options = $_mb_142(arg_1, () => $_mb_153(new $_mb_0([], 0)));
    if ($_mb_146($_mb_155(!$_mb_146($_mb_144($_mb_147($_mb_152, "pageById"), "has", [page_id]))))) {
      return $_mb_148();
    }
    if ($_mb_146($_mb_157($_mb_170, [$_mb_144($_mb_147($_mb_152, "pageById"), "get", [page_id])]))) {
      $_mb_160($_mb_152, "advancedVisible", $_mb_155(true));
    }
    if ($_mb_146($_mb_147(options, "replace"))) {
      $_mb_144($_mb_143("history"), "replaceState", [$_mb_153(new $_mb_0([{ _0: "page", _1: page_id }], 1)), $_mb_141(""), $_mb_319(page_id, $_mb_181($_mb_147(options, "sectionId"), () => $_mb_141("")))]);
    } else {
      $_mb_144($_mb_143("history"), "pushState", [$_mb_153(new $_mb_0([{ _0: "page", _1: page_id }], 1)), $_mb_141(""), $_mb_319(page_id, $_mb_181($_mb_147(options, "sectionId"), () => $_mb_141("")))]);
    }
    $_mb_338(page_id, $_mb_155(true));
    return $_mb_148();
  }
  function $_mb_338(page_id, arg_1) {
    const focus_main = $_mb_142(arg_1, () => $_mb_155(false));
    const requested = $_mb_144($_mb_147($_mb_152, "pageById"), "get", [page_id]);
    if ($_mb_146($_mb_157($_mb_170, [requested]))) {
      $_mb_160($_mb_152, "advancedVisible", $_mb_155(true));
    }
    const page = $_mb_313($_mb_146($_mb_157($_mb_180, [requested])) ? requested : $_mb_141("client-api"));
    $_mb_160($_mb_152, "page", page);
    const group = $_mb_324(page);
    $_mb_339();
    $_mb_160($_mb_143("document"), "title", $_mb_141(`${$_mb_295($_mb_147(page, "title"))} · ${$_mb_295($_mb_147($_mb_147($_mb_147($_mb_152, "book"), "project"), "name"))}`));
    const status = $_mb_157($_mb_140, [$_mb_141("[data-page-status]")]);
    $_mb_160(status, "hidden", $_mb_155(!$_mb_146($_mb_147($_mb_152, "advancedVisible"))));
    $_mb_160(status, "textContent", $_mb_311($_mb_141(`status_${$_mb_295($_mb_157($_mb_156, [$_mb_181($_mb_147(page, "status"), () => $_mb_141("documented"))]))}`), $_mb_157($_mb_156, [$_mb_181($_mb_147(page, "status"), () => $_mb_141("documented"))])));
    $_mb_160($_mb_147(status, "dataset"), "status", $_mb_157($_mb_156, [$_mb_181($_mb_147(page, "status"), () => $_mb_141("documented"))]));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-page-effort]")]), "textContent", $_mb_146($_mb_155($_mb_298($_mb_157($_mb_143("Number"), [$_mb_147(page, "estimated_minutes")])) > $_mb_298($_mb_293(0)))) ? $_mb_141(`${$_mb_295($_mb_157($_mb_143("Number"), [$_mb_147(page, "estimated_minutes")]))} ${$_mb_295($_mb_311($_mb_141("minutes"), $_mb_141("min")))}`) : $_mb_141(""));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-page-effort]")]), "hidden", $_mb_155(!$_mb_146($_mb_147($_mb_152, "advancedVisible"))));
    $_mb_160($_mb_157($_mb_140, [$_mb_141(".article-status-row")]), "hidden", $_mb_155(!$_mb_146($_mb_147($_mb_152, "advancedVisible"))));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-page-title]")]), "textContent", $_mb_147(page, "title"));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-page-summary]")]), "textContent", $_mb_147(page, "summary"));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-page-audience]")]), "textContent", $_mb_146($_mb_147(page, "audience")) ? $_mb_144($_mb_311($_mb_141("for_audience"), $_mb_141(`For ${$_mb_295($_mb_147(page, "audience"))}`)), "replace", [$_mb_141("{audience}"), $_mb_147(page, "audience")]) : $_mb_141(""));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-page-audience]")]), "hidden", $_mb_181($_mb_155(!$_mb_146($_mb_147($_mb_152, "advancedVisible"))), () => $_mb_155(!$_mb_146($_mb_147(page, "audience")))));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-open-lecture]")]), "hidden", $_mb_155(!$_mb_146($_mb_302($_mb_147($_mb_147($_mb_147($_mb_152, "book"), "lecture"), "page_ids"), "includes", [$_mb_147(page, "id")]))));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-open-lecture]")]), "textContent", $_mb_146($_mb_155($_mb_161($_mb_147($_mb_152, "locale"), $_mb_141("en")))) ? $_mb_141("Start presentation") : $_mb_141("开始上课"));
    let directory = $_mb_157($_mb_140, [$_mb_141("[data-course-directory]")]);
    if ($_mb_146($_mb_155(!$_mb_146(directory)))) {
      directory = $_mb_157($_mb_159, [$_mb_141("a"), $_mb_153(new $_mb_0([{ _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "data-course-directory", _1: $_mb_141("") }, { _0: "href", _1: $_mb_141("?page=ai-course-map") }], 2)) }], 1))]);
      directory;
      $_mb_144(directory, "addEventListener", [$_mb_141("click"), $_mb_141((event) => {
        if ($_mb_146($_mb_181($_mb_181($_mb_181($_mb_181($_mb_155(!$_mb_161($_mb_147(event, "button"), $_mb_293(0))), () => $_mb_147(event, "metaKey")), () => $_mb_147(event, "ctrlKey")), () => $_mb_147(event, "shiftKey")), () => $_mb_147(event, "altKey")))) {
          return $_mb_148();
        }
        $_mb_144(event, "preventDefault", []);
        $_mb_337($_mb_141("ai-course-map"), $_mb_148());
        return $_mb_148();
      })]);
      $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-open-lecture]")]), "after", [directory]);
    }
    $_mb_160(directory, "textContent", $_mb_146($_mb_155($_mb_161($_mb_147($_mb_152, "locale"), $_mb_141("en")))) ? $_mb_141("Course directory") : $_mb_141("课程目录"));
    $_mb_160(directory, "hidden", $_mb_181($_mb_155(!$_mb_146($_mb_144($_mb_147(page, "id"), "startsWith", [$_mb_141("ai-")]))), () => $_mb_155($_mb_161($_mb_147(page, "id"), $_mb_141("ai-course-map")))));
    let manuscript = $_mb_157($_mb_140, [$_mb_141("[data-course-manuscript]")]);
    if ($_mb_146($_mb_155(!$_mb_146(manuscript)))) {
      manuscript = $_mb_157($_mb_159, [$_mb_141("a"), $_mb_153(new $_mb_0([{ _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "data-course-manuscript", _1: $_mb_141("") }, { _0: "href", _1: $_mb_157($_mb_169, [$_mb_141("./ai-speaker-script.html")]) }, { _0: "target", _1: $_mb_141("_blank") }, { _0: "rel", _1: $_mb_141("noopener") }], 4)) }], 1))]);
      manuscript;
      $_mb_144(directory, "after", [manuscript]);
    }
    $_mb_160(manuscript, "textContent", $_mb_146($_mb_155($_mb_161($_mb_147($_mb_152, "locale"), $_mb_141("en")))) ? $_mb_141("Chinese speaking script") : $_mb_141("逐页讲稿"));
    $_mb_160(manuscript, "hidden", $_mb_155(!$_mb_146($_mb_144($_mb_147(page, "id"), "startsWith", [$_mb_141("ai-")]))));
    const breadcrumbs = $_mb_157($_mb_140, [$_mb_141("[data-breadcrumbs]")]);
    $_mb_144(breadcrumbs, "setAttribute", [$_mb_141("aria-label"), $_mb_311($_mb_141("breadcrumb"), $_mb_141("Breadcrumb"))]);
    $_mb_157($_mb_145, [breadcrumbs]);
    const area = $_mb_322();
    $_mb_144(breadcrumbs, "append", [$_mb_336($_mb_147(area, "start"), $_mb_311($_mb_147(area, "key"), $_mb_147(area, "title")), $_mb_148())]);
    $_mb_144(breadcrumbs, "append", [$_mb_157($_mb_159, [$_mb_141("span"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_141("›") }], 1))]), $_mb_157($_mb_159, [$_mb_141("span"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_314(group) }], 1))])]);
    const body = $_mb_157($_mb_140, [$_mb_141("[data-page-body]")]);
    $_mb_302($_mb_157($_mb_140, [$_mb_141(".models-link")]), "remove", []);
    $_mb_144($_mb_147($_mb_157($_mb_140, [$_mb_141("[data-article]")]), "classList"), "toggle", [$_mb_141("connection-guide"), $_mb_155($_mb_161($_mb_147(page, "id"), $_mb_141("client-api")))]);
    $_mb_144($_mb_157($_mb_171, [$_mb_141(".teaching-figure"), body]), "forEach", [$_mb_141((figure) => $_mb_302(figure, "stop", []))]);
    $_mb_157($_mb_145, [body]);
    if ($_mb_146($_mb_155($_mb_161($_mb_147(page, "id"), $_mb_141("client-api"))))) {
      $_mb_340(page, body);
    } else {
      const used_heading_ids = $_mb_154("Set", []);
      const _bind$3 = $_mb_162($_mb_144($_mb_157($_mb_164, [$_mb_147(page, "blocks")]), "filter", [$_mb_184]));
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind$4) {
          const block = _bind$5[_];
          const rendered = $_mb_341(block, used_heading_ids);
          if ($_mb_146(rendered)) {
            $_mb_144(body, "append", [rendered]);
          }
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
    }
    const headings = $_mb_157($_mb_171, [$_mb_141("h2[id], h3[id]"), body]);
    $_mb_331(headings);
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-source-disclosure]")]), "hidden", $_mb_155(!$_mb_146($_mb_147($_mb_152, "advancedVisible"))));
    if ($_mb_146($_mb_147($_mb_152, "advancedVisible"))) {
      $_mb_335(page);
    }
    $_mb_342(page);
    $_mb_144($_mb_157($_mb_171, [$_mb_141("[data-page-id]")]), "forEach", [$_mb_141((link) => $_mb_144(link, "setAttribute", [$_mb_141("aria-current"), $_mb_146($_mb_155($_mb_161($_mb_147($_mb_147(link, "dataset"), "pageId"), $_mb_147(page, "id")))) ? $_mb_141("page") : $_mb_141("false")]))]);
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-loading]")]), "hidden", $_mb_155(true));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-error]")]), "hidden", $_mb_155(true));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-article]")]), "hidden", $_mb_155(false));
    $_mb_325();
    if ($_mb_146(focus_main)) {
      $_mb_144($_mb_157($_mb_140, [$_mb_141("#coursebook-main")]), "focus", [$_mb_153(new $_mb_0([{ _0: "preventScroll", _1: $_mb_155(true) }], 1))]);
    }
    const section = $_mb_320($_mb_147($_mb_147($_mb_143("window"), "location"), "hash"));
    const is_client = $_mb_163($_mb_155($_mb_161($_mb_147(page, "id"), $_mb_141("client-api"))), () => $_mb_181($_mb_155($_mb_161(section, $_mb_141("clients"))), () => $_mb_155($_mb_161(section, $_mb_147($_mb_144(body, "querySelector", [$_mb_141(".client-settings")]), "id")))));
    if ($_mb_146($_mb_163(section, () => $_mb_155(!$_mb_146(is_client))))) {
      $_mb_144($_mb_143("window"), "requestAnimationFrame", [$_mb_141(() => $_mb_302($_mb_144($_mb_143("document"), "getElementById", [section]), "scrollIntoView", []))]);
    } else {
      $_mb_144($_mb_143("window"), "scrollTo", [$_mb_153(new $_mb_0([{ _0: "top", _1: $_mb_293(0) }, { _0: "behavior", _1: $_mb_141("auto") }], 2))]);
    }
    return $_mb_148();
  }
  function $_mb_343(_state) {
    let _tmp$2 = _state;
    _L: while (true) {
      const _state$2 = _tmp$2;
      switch (_state$2.$tag) {
        case 0: {
          return new $_mb_55(new $_mb_48($_mb_148()));
        }
        case 1: {
          const _$42$try$47$465 = _state$2;
          const pre = _$42$try$47$465._1;
          const _try_err = _$42$try$47$465._0;
          if (_try_err.$tag === 3) {
            return new $_mb_54(_try_err);
          } else {
            const range = $_mb_144($_mb_143("document"), "createRange", []);
            $_mb_144(range, "selectNodeContents", [pre]);
            const selection = $_mb_144($_mb_143("window"), "getSelection", []);
            $_mb_302(selection, "removeAllRanges", []);
            $_mb_302(selection, "addRange", [range]);
            $_mb_328($_mb_311($_mb_141("copy_unavailable"), $_mb_141("Copy is unavailable in this browser")));
            _tmp$2 = new $_mb_104(undefined);
            continue _L;
          }
        }
        default: {
          const _State_2 = _state$2;
          const reset_copy = _State_2._4;
          const copy = _State_2._3;
          const action = _State_2._2;
          const label = _State_2._1;
          $_mb_160(copy, "textContent", $_mb_311($_mb_141("copied"), $_mb_141("Copied")));
          $_mb_144(copy, "setAttribute", [$_mb_141("aria-label"), $_mb_141(`${$_mb_295($_mb_147(copy, "textContent"))} ${$_mb_295(label)}`)]);
          $_mb_144($_mb_143("window"), "clearTimeout", [reset_copy.val]);
          reset_copy.val = $_mb_144($_mb_143("window"), "setTimeout", [$_mb_141(() => {
            $_mb_160(copy, "textContent", action);
            $_mb_144(copy, "setAttribute", [$_mb_141("aria-label"), $_mb_141(`${$_mb_295(action)} ${$_mb_295(label)}`)]);
            return $_mb_148();
          }), $_mb_293(1400)]);
          reset_copy.val;
          _tmp$2 = new $_mb_104(undefined);
          continue _L;
        }
      }
    }
  }
  function $_mb_341(block, used_heading_ids) {
    const kind = $_mb_157($_mb_156, [$_mb_147(block, "kind")]);
    if ($_mb_146($_mb_155($_mb_161(kind, $_mb_141("course-index"))))) {
      return $_mb_344(block);
    }
    if ($_mb_146($_mb_155($_mb_161(kind, $_mb_141("references"))))) {
      const details = $_mb_157($_mb_159, [$_mb_141("details"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("course-references") }], 1))]);
      $_mb_144(details, "append", [$_mb_157($_mb_159, [$_mb_141("summary"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(block, "label") }], 1))])]);
      const list = $_mb_157($_mb_159, [$_mb_141("ul")]);
      const _bind$3 = $_mb_162($_mb_157($_mb_164, [$_mb_147(block, "items")]));
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind$4) {
          const item = _bind$5[_];
          _L: {
            if ($_mb_146($_mb_155(!$_mb_146($_mb_144($_mb_154("RegExp", [$_mb_141("^https:\\/\\/"), $_mb_141("")]), "test", [$_mb_147(item, "url")]))))) {
              break _L;
            }
            const li = $_mb_157($_mb_159, [$_mb_141("li")]);
            $_mb_144(li, "append", [$_mb_157($_mb_159, [$_mb_141("a"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(item, "title") }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "href", _1: $_mb_147(item, "url") }, { _0: "target", _1: $_mb_141("_blank") }, { _0: "rel", _1: $_mb_141("noopener noreferrer") }], 3)) }], 2))])]);
            $_mb_144(list, "append", [li]);
            break _L;
          }
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      $_mb_144(details, "append", [list]);
      return details;
    }
    if ($_mb_146($_mb_155($_mb_161(kind, $_mb_141("diagram"))))) {
      if ($_mb_146($_mb_174.controller)) {
        const figure = $_mb_144($_mb_147($_mb_143("window"), "LunaLecture"), "figure", [$_mb_147(block, "visual"), $_mb_147($_mb_152, "locale")]);
        if ($_mb_146($_mb_144(used_heading_ids, "has", [$_mb_147(figure, "id")]))) {
          $_mb_144(figure, "removeAttribute", [$_mb_141("id")]);
        }
        return figure;
      }
      const caption = $_mb_327($_mb_181($_mb_147($_mb_147(block, "visual"), "caption"), () => $_mb_147(block, "alt")));
      return $_mb_146(caption) ? $_mb_157($_mb_159, [$_mb_141("p"), $_mb_153(new $_mb_0([{ _0: "text", _1: caption }], 1))]) : $_mb_151;
    }
    if ($_mb_146($_mb_155($_mb_161(kind, $_mb_141("heading"))))) {
      const level = $_mb_146($_mb_155($_mb_161($_mb_157($_mb_143("Number"), [$_mb_147(block, "level")]), $_mb_293(3)))) ? $_mb_293(3) : $_mb_293(2);
      const node = $_mb_157($_mb_159, [$_mb_141(`h${$_mb_295(level)}`), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(block, "text") }], 1))]);
      let id = $_mb_146($_mb_305($_mb_147(block, "id"))) ? $_mb_147(block, "id") : $_mb_304($_mb_147(block, "text"));
      let suffix = $_mb_293(2);
      const base = id;
      while (true) {
        if ($_mb_146($_mb_144(used_heading_ids, "has", [id]))) {
          const _tmp$2 = $_mb_295(base);
          const prior = suffix;
          suffix = $_mb_299(suffix, $_mb_293(1));
          suffix;
          id = $_mb_141(`${_tmp$2}-${$_mb_295(prior)}`);
          id;
          continue;
        } else {
          break;
        }
      }
      $_mb_144(used_heading_ids, "add", [id]);
      $_mb_160(node, "id", id);
      return node;
    }
    if ($_mb_146($_mb_155($_mb_161(kind, $_mb_141("paragraph"))))) {
      return $_mb_157($_mb_159, [$_mb_141("p"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(block, "text") }], 1))]);
    }
    if ($_mb_146($_mb_155($_mb_161(kind, $_mb_141("image"))))) {
      if ($_mb_146($_mb_155(!$_mb_146($_mb_306($_mb_147(block, "src")))))) {
        return $_mb_151;
      }
      const figure = $_mb_157($_mb_159, [$_mb_141("figure"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("coursebook-image") }], 1))]);
      $_mb_144(figure, "append", [$_mb_157($_mb_159, [$_mb_141("img"), $_mb_153(new $_mb_0([{ _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "src", _1: $_mb_157($_mb_169, [$_mb_147(block, "src")]) }, { _0: "alt", _1: $_mb_181($_mb_147(block, "alt"), () => $_mb_141("")) }, { _0: "loading", _1: $_mb_141("lazy") }, { _0: "decoding", _1: $_mb_141("async") }], 4)) }], 1))])]);
      if ($_mb_146($_mb_147(block, "caption"))) {
        $_mb_144(figure, "append", [$_mb_157($_mb_159, [$_mb_141("figcaption"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(block, "caption") }], 1))])]);
      }
      return figure;
    }
    if ($_mb_146($_mb_155($_mb_161(kind, $_mb_141("bullets"))))) {
      const list = $_mb_157($_mb_159, [$_mb_141("ul")]);
      const _bind$3 = $_mb_162($_mb_157($_mb_164, [$_mb_147(block, "items")]));
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind$4) {
          const item = _bind$5[_];
          $_mb_144(list, "append", [$_mb_157($_mb_159, [$_mb_141("li"), $_mb_153(new $_mb_0([{ _0: "text", _1: item }], 1))])]);
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return list;
    }
    if ($_mb_146($_mb_155($_mb_161(kind, $_mb_141("steps"))))) {
      const list = $_mb_157($_mb_159, [$_mb_141("ol"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("step-list") }], 1))]);
      const _bind$3 = $_mb_162($_mb_144($_mb_157($_mb_164, [$_mb_147(block, "items")]), "entries", []));
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind$4) {
          const element_19940 = _bind$5[_];
          const index = $_mb_147(element_19940, "0");
          const item = $_mb_147(element_19940, "1");
          const body = $_mb_157($_mb_159, [$_mb_141("div")]);
          if ($_mb_146($_mb_155($_mb_161($_mb_141($_mb_303(item)), $_mb_141("string"))))) {
            $_mb_144(body, "append", [$_mb_157($_mb_159, [$_mb_141("p"), $_mb_153(new $_mb_0([{ _0: "text", _1: item }], 1))])]);
          } else {
            $_mb_144(body, "append", [$_mb_157($_mb_159, [$_mb_141("strong"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(item, "title") }], 1))]), $_mb_157($_mb_159, [$_mb_141("p"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(item, "text") }], 1))])]);
          }
          const row = $_mb_157($_mb_159, [$_mb_141("li")]);
          $_mb_144(row, "append", [$_mb_157($_mb_159, [$_mb_141("span"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("step-number") }, { _0: "text", _1: $_mb_157($_mb_143("String"), [$_mb_299(index, $_mb_293(1))]) }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "aria-hidden", _1: $_mb_141("true") }], 1)) }], 3))]), body]);
          $_mb_144(list, "append", [row]);
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return list;
    }
    if ($_mb_146($_mb_155($_mb_161(kind, $_mb_141("callout"))))) {
      const node = $_mb_157($_mb_159, [$_mb_141("aside"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("callout") }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "data-tone", _1: $_mb_181($_mb_147(block, "tone"), () => $_mb_141("info")) }], 1)) }], 2))]);
      $_mb_144(node, "append", [$_mb_157($_mb_159, [$_mb_141("strong"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(block, "title") }], 1))]), $_mb_157($_mb_159, [$_mb_141("p"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(block, "text") }], 1))])]);
      return node;
    }
    if ($_mb_146($_mb_155($_mb_161(kind, $_mb_141("code"))))) {
      const node = $_mb_157($_mb_159, [$_mb_141("section"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_146($_mb_155($_mb_161($_mb_147(block, "language"), $_mb_141("text")))) ? $_mb_141("code-block copy-field") : $_mb_141("code-block") }], 1))]);
      if ($_mb_146($_mb_144($_mb_147(block, "code"), "startsWith", [$_mb_141("https://")]))) {
        $_mb_144($_mb_147(node, "classList"), "add", [$_mb_141("url-field")]);
      }
      const header = $_mb_157($_mb_159, [$_mb_141("header")]);
      const label = $_mb_181($_mb_181($_mb_147(block, "label"), () => $_mb_147(block, "language")), () => $_mb_311($_mb_141("code"), $_mb_141("Code")));
      const action = $_mb_311($_mb_141("copy"), $_mb_141("Copy"));
      $_mb_144(header, "append", [$_mb_157($_mb_159, [$_mb_141("span"), $_mb_153(new $_mb_0([{ _0: "text", _1: label }], 1))])]);
      const copy = $_mb_157($_mb_159, [$_mb_141("button"), $_mb_153(new $_mb_0([{ _0: "text", _1: action }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "type", _1: $_mb_141("button") }, { _0: "aria-label", _1: $_mb_141(`${$_mb_295(action)} ${$_mb_295(label)}`) }, { _0: "aria-live", _1: $_mb_141("polite") }], 3)) }], 2))]);
      const pre = $_mb_157($_mb_159, [$_mb_141("pre")]);
      const reset_copy = new $_mb_107($_mb_148());
      $_mb_144(copy, "addEventListener", [$_mb_141("click"), $_mb_141(() => $_mb_173($_mb_289((_cont, _err_cont) => {
        let _err;
        _L: {
          const _bind$3 = $_mb_287(() => $_mb_144($_mb_147($_mb_143("navigator"), "clipboard"), "writeText", [$_mb_157($_mb_156, [$_mb_147(block, "code")])]), (_cont_param) => {
            let _err$2;
            _L$2: {
              const _bind$4 = $_mb_343(new $_mb_106(_cont_param, label, action, copy, reset_copy));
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
              const _bind$4 = $_mb_343(new $_mb_105(_cont_param, pre));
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
            return $_mb_343(new $_mb_106(_payload, label, action, copy, reset_copy));
          } else {
            return new $_mb_55($_mb_47);
          }
        }
        return $_mb_343(new $_mb_105(_err, pre));
      })))]);
      $_mb_144(header, "append", [copy]);
      $_mb_144(pre, "append", [$_mb_157($_mb_159, [$_mb_141("code"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(block, "code") }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "data-language", _1: $_mb_181($_mb_147(block, "language"), () => $_mb_141("text")) }], 1)) }], 2))])]);
      $_mb_144(node, "append", [header, pre]);
      return node;
    }
    if ($_mb_146($_mb_155($_mb_161(kind, $_mb_141("table"))))) {
      const wrap = $_mb_157($_mb_159, [$_mb_141("div"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("table-wrap") }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "tabindex", _1: $_mb_141("0") }, { _0: "role", _1: $_mb_141("region") }, { _0: "aria-label", _1: $_mb_181($_mb_147(block, "label"), () => $_mb_311($_mb_141("data_table"), $_mb_141("Data table"))) }], 3)) }], 2))]);
      const table = $_mb_157($_mb_159, [$_mb_141("table")]);
      const head = $_mb_157($_mb_159, [$_mb_141("thead")]);
      const head_row = $_mb_157($_mb_159, [$_mb_141("tr")]);
      const _bind$3 = $_mb_162($_mb_157($_mb_164, [$_mb_147(block, "columns")]));
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind$4) {
          const column = _bind$5[_];
          $_mb_144(head_row, "append", [$_mb_157($_mb_159, [$_mb_141("th"), $_mb_153(new $_mb_0([{ _0: "text", _1: column }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "scope", _1: $_mb_141("col") }], 1)) }], 2))])]);
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      $_mb_144(head, "append", [head_row]);
      const body = $_mb_157($_mb_159, [$_mb_141("tbody")]);
      const _bind$6 = $_mb_162($_mb_157($_mb_164, [$_mb_147(block, "rows")]));
      const _bind$7 = _bind$6.len;
      const _bind$8 = _bind$6.buf;
      let _tmp$3 = 0;
      while (true) {
        const _ = _tmp$3;
        if (_ < _bind$7) {
          const values = _bind$8[_];
          const row = $_mb_157($_mb_159, [$_mb_141("tr")]);
          const _bind$9 = $_mb_162($_mb_157($_mb_164, [values]));
          const _bind$10 = _bind$9.len;
          const _bind$11 = _bind$9.buf;
          let _tmp$4 = 0;
          while (true) {
            const _$2 = _tmp$4;
            if (_$2 < _bind$10) {
              const value = _bind$11[_$2];
              $_mb_144(row, "append", [$_mb_157($_mb_159, [$_mb_141("td"), $_mb_153(new $_mb_0([{ _0: "text", _1: value }], 1))])]);
              _tmp$4 = _$2 + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          $_mb_144(body, "append", [row]);
          _tmp$3 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      $_mb_144(table, "append", [head, body]);
      $_mb_144(wrap, "append", [table]);
      return wrap;
    }
    if ($_mb_146($_mb_155($_mb_161(kind, $_mb_141("flow"))))) {
      const node = $_mb_157($_mb_159, [$_mb_141("section"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("flow-block") }], 1))]);
      if ($_mb_146($_mb_147(block, "title"))) {
        $_mb_144(node, "append", [$_mb_157($_mb_159, [$_mb_141("strong"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(block, "title") }], 1))])]);
      }
      const track = $_mb_157($_mb_159, [$_mb_141("div"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("flow-track") }], 1))]);
      const _bind$3 = $_mb_162($_mb_157($_mb_164, [$_mb_147(block, "steps")]));
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind$4) {
          const step = _bind$5[_];
          const card = $_mb_157($_mb_159, [$_mb_141("div"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("flow-step") }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "data-tone", _1: $_mb_181($_mb_147(step, "tone"), () => $_mb_141("default")) }], 1)) }], 2))]);
          $_mb_144(card, "append", [$_mb_157($_mb_159, [$_mb_141("strong"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(step, "title") }], 1))]), $_mb_157($_mb_159, [$_mb_141("p"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(step, "text") }], 1))])]);
          $_mb_144(track, "append", [card]);
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      $_mb_144(node, "append", [track]);
      return node;
    }
    if ($_mb_146($_mb_155($_mb_161(kind, $_mb_141("cards"))))) {
      const grid = $_mb_157($_mb_159, [$_mb_141("div"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("card-grid") }], 1))]);
      const _bind$3 = $_mb_162($_mb_157($_mb_164, [$_mb_147(block, "items")]));
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind$4) {
          const item = _bind$5[_];
          let card = $_mb_148();
          if ($_mb_146($_mb_144($_mb_147($_mb_152, "pageById"), "has", [$_mb_147(item, "href")]))) {
            card = $_mb_336($_mb_147(item, "href"), $_mb_141(""), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("content-card") }], 1)));
            card;
          } else {
            if ($_mb_146($_mb_144($_mb_154("RegExp", [$_mb_141("^https:\\/\\/"), $_mb_141("")]), "test", [$_mb_157($_mb_156, [$_mb_147(item, "href")])]))) {
              card = $_mb_157($_mb_159, [$_mb_141("a"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("content-card") }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "href", _1: $_mb_147(item, "href") }, { _0: "target", _1: $_mb_141("_blank") }, { _0: "rel", _1: $_mb_141("noreferrer") }], 3)) }], 2))]);
              card;
            } else {
              card = $_mb_157($_mb_159, [$_mb_141("article"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("content-card") }], 1))]);
              card;
            }
          }
          $_mb_144(card, "append", [$_mb_157($_mb_159, [$_mb_141("strong"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(item, "title") }], 1))])]);
          if ($_mb_146($_mb_147(item, "text"))) {
            $_mb_144(card, "append", [$_mb_157($_mb_159, [$_mb_141("p"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(item, "text") }], 1))])]);
          }
          $_mb_144(grid, "append", [card]);
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return grid;
    }
    if ($_mb_146($_mb_155($_mb_161(kind, $_mb_141("troubleshooting"))))) {
      const node = $_mb_157($_mb_159, [$_mb_141("section"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("troubleshooting") }], 1))]);
      const header = $_mb_157($_mb_159, [$_mb_141("header")]);
      $_mb_144(header, "append", [$_mb_157($_mb_159, [$_mb_141("small"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_311($_mb_141("symptom"), $_mb_141("Symptom")) }], 1))]), $_mb_157($_mb_159, [$_mb_141("strong"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(block, "symptom") }], 1))])]);
      const grid = $_mb_157($_mb_159, [$_mb_141("div"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("troubleshooting-grid") }], 1))]);
      const sections = $_mb_165([$_mb_165([$_mb_311($_mb_141("likely_causes"), $_mb_141("Likely causes")), $_mb_147(block, "likely_causes")]), $_mb_165([$_mb_311($_mb_141("safe_checks"), $_mb_141("Safe checks")), $_mb_147(block, "checks")]), $_mb_165([$_mb_311($_mb_141("resolution"), $_mb_141("Resolution")), $_mb_147(block, "resolution")]), $_mb_165([$_mb_311($_mb_141("escalate_when"), $_mb_141("Escalate when")), $_mb_181($_mb_147(block, "escalate_when"), () => $_mb_165([$_mb_311($_mb_141("escalate_default"), $_mb_141("The documented checks do not isolate the failure."))]))])]);
      const _bind$3 = $_mb_162(sections);
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind$4) {
          const element_25210 = _bind$5[_];
          const title = $_mb_147(element_25210, "0");
          const items = $_mb_147(element_25210, "1");
          const section = $_mb_157($_mb_159, [$_mb_141("section")]);
          $_mb_144(section, "append", [$_mb_157($_mb_159, [$_mb_141("h3"), $_mb_153(new $_mb_0([{ _0: "text", _1: title }], 1))])]);
          $_mb_326(section, items);
          $_mb_144(grid, "append", [section]);
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      $_mb_144(node, "append", [header, grid]);
      return node;
    }
    if ($_mb_146($_mb_155($_mb_161(kind, $_mb_141("checkpoint"))))) {
      const node = $_mb_157($_mb_159, [$_mb_141("aside"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("checkpoint") }], 1))]);
      $_mb_144(node, "append", [$_mb_157($_mb_159, [$_mb_141("strong"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(block, "question") }], 1))])]);
      const details = $_mb_157($_mb_159, [$_mb_141("details")]);
      $_mb_144(details, "append", [$_mb_157($_mb_159, [$_mb_141("summary"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_311($_mb_141("reveal_answer"), $_mb_141("Reveal answer")) }], 1))]), $_mb_157($_mb_159, [$_mb_141("p"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(block, "answer") }], 1))])]);
      $_mb_144(node, "append", [details]);
      if ($_mb_146($_mb_155($_mb_298($_mb_157($_mb_143("Number"), [$_mb_147(block, "revisit_after_days")])) > $_mb_298($_mb_293(0))))) {
        $_mb_144(node, "append", [$_mb_157($_mb_159, [$_mb_141("small"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_144($_mb_311($_mb_141("revisit_after"), $_mb_141(`Revisit after ${$_mb_295($_mb_157($_mb_143("Number"), [$_mb_147(block, "revisit_after_days")]))} days.`)), "replace", [$_mb_141("{days}"), $_mb_157($_mb_143("String"), [$_mb_157($_mb_143("Number"), [$_mb_147(block, "revisit_after_days")])])]) }], 1))])]);
      }
      return node;
    }
    return $_mb_151;
  }
  function $_mb_344(block) {
    const section_id = $_mb_141((item) => $_mb_181($_mb_147(item, "anchor"), () => $_mb_141(`concept-${$_mb_295($_mb_147(item, "id"))}`)));
    if ($_mb_146($_mb_174.controller)) {
      const index = $_mb_144($_mb_147($_mb_143("window"), "LunaLecture"), "courseIndex", [$_mb_147(block, "groups"), $_mb_147($_mb_152, "locale"), $_mb_153(new $_mb_0([{ _0: "onRead", _1: $_mb_141((item) => $_mb_337($_mb_147(item, "page_id"), $_mb_153(new $_mb_0([{ _0: "sectionId", _1: $_mb_157(section_id, [item]) }], 1)))) }, { _0: "onPresent", _1: $_mb_141((item) => $_mb_330($_mb_147(item, "page_id"), $_mb_181($_mb_147(item, "slide_id"), () => $_mb_147(item, "id")), $_mb_148())) }], 2))]);
      $_mb_144(index, "addEventListener", [$_mb_141("courseindexchange"), $_mb_141(() => $_mb_331($_mb_157($_mb_171, [$_mb_141("h2[id], h3[id]"), index])))]);
      $_mb_144(index, "setAttribute", [$_mb_141("aria-label"), $_mb_147(block, "label")]);
      return index;
    }
    const index = $_mb_157($_mb_159, [$_mb_141("section"), $_mb_153(new $_mb_0([{ _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "aria-label", _1: $_mb_147(block, "label") }], 1)) }], 1))]);
    const _bind$3 = $_mb_162($_mb_157($_mb_164, [$_mb_147(block, "groups")]));
    const _bind$4 = _bind$3.len;
    const _bind$5 = _bind$3.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$4) {
        const group = _bind$5[_];
        const list = $_mb_157($_mb_159, [$_mb_141("ul")]);
        const _bind$6 = $_mb_162($_mb_157($_mb_164, [$_mb_147(group, "items")]));
        const _bind$7 = _bind$6.len;
        const _bind$8 = _bind$6.buf;
        let _tmp$3 = 0;
        while (true) {
          const _$2 = _tmp$3;
          if (_$2 < _bind$7) {
            const item = _bind$8[_$2];
            const row = $_mb_157($_mb_159, [$_mb_141("li")]);
            $_mb_144(row, "append", [$_mb_336($_mb_147(item, "page_id"), $_mb_327($_mb_147(item, "title")), $_mb_153(new $_mb_0([{ _0: "sectionId", _1: $_mb_157(section_id, [item]) }], 1)))]);
            $_mb_144(list, "append", [row]);
            _tmp$3 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        $_mb_144(index, "append", [$_mb_157($_mb_159, [$_mb_141("h2"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_327($_mb_147(group, "title")) }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "id", _1: $_mb_141(`course-${$_mb_295($_mb_147(group, "id"))}`) }], 1)) }], 2))]), list]);
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return index;
  }
  function $_mb_339() {
    const project = $_mb_147($_mb_147($_mb_152, "book"), "project");
    $_mb_160($_mb_147($_mb_143("document"), "documentElement"), "lang", $_mb_147($_mb_152, "locale"));
    $_mb_160($_mb_143("document"), "title", $_mb_141(`${$_mb_295($_mb_147(project, "name"))} · ${$_mb_295($_mb_311($_mb_141("coursebook"), $_mb_141("Coursebook")))}`));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-project-mark]")]), "textContent", $_mb_144($_mb_144($_mb_157($_mb_156, [$_mb_181($_mb_147(project, "short_name"), () => $_mb_144($_mb_147(project, "name"), "slice", [$_mb_293(0), $_mb_293(2)]))]), "slice", [$_mb_293(0), $_mb_293(3)]), "toUpperCase", []));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-project-name]")]), "textContent", $_mb_147(project, "name"));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-skip-label]")]), "textContent", $_mb_311($_mb_141("skip_to_content"), $_mb_141("Skip to content")));
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-brand-home]")]), "setAttribute", [$_mb_141("aria-label"), $_mb_311($_mb_141("coursebook_home"), $_mb_141("Documentation home"))]);
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-product-nav]")]), "setAttribute", [$_mb_141("aria-label"), $_mb_311($_mb_141("coursebook_sections"), $_mb_141("Documentation sections"))]);
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-sidebar]")]), "setAttribute", [$_mb_141("aria-label"), $_mb_311($_mb_141("coursebook_navigation"), $_mb_141("Coursebook navigation"))]);
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-pet-name]")]), "textContent", $_mb_144($_mb_311($_mb_141("pet_name"), $_mb_141(`${$_mb_295($_mb_147(project, "name"))} guide`)), "replace", [$_mb_141("{project}"), $_mb_147(project, "name")]));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-locale-select]")]), "value", $_mb_147($_mb_152, "locale"));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-language-label]")]), "textContent", $_mb_311($_mb_141("language"), $_mb_141("Language")));
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-locale-select]")]), "setAttribute", [$_mb_141("aria-label"), $_mb_311($_mb_141("language"), $_mb_141("Language"))]);
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-search-label]")]), "textContent", $_mb_311($_mb_141("search"), $_mb_141("Search")));
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-open-search]")]), "setAttribute", [$_mb_141("aria-label"), $_mb_311($_mb_141("search"), $_mb_141("Search"))]);
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-ask-label]")]), "textContent", $_mb_311($_mb_141("ask_guide"), $_mb_141("Ask guide")));
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-open-pet]")]), "setAttribute", [$_mb_141("aria-label"), $_mb_311($_mb_141("ask_guide"), $_mb_141("Ask guide"))]);
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-menu-label]")]), "textContent", $_mb_311($_mb_141("menu"), $_mb_141("Menu")));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-toc-label]")]), "textContent", $_mb_311($_mb_141("on_this_page"), $_mb_141("On this page")));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-search-title]")]), "textContent", $_mb_311($_mb_141("search"), $_mb_141("Search")));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-close-search]")]), "textContent", $_mb_311($_mb_141("close"), $_mb_141("Close")));
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-close-search]")]), "setAttribute", [$_mb_141("aria-label"), $_mb_311($_mb_141("close_search"), $_mb_141("Close search"))]);
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-search-field-label]")]), "textContent", $_mb_311($_mb_141("search_coursebook"), $_mb_141("Search the coursebook")));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-search-input]")]), "placeholder", $_mb_311($_mb_141("search_placeholder"), $_mb_141("Try “node enrollment” or an error code")));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-source-summary]")]), "textContent", $_mb_311($_mb_141("sources_freshness"), $_mb_141("Sources and freshness")));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-pet-subtitle]")]), "textContent", $_mb_311($_mb_141("pet_subtitle"), $_mb_141("Read-only coursebook assistant")));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-close-pet-label]")]), "textContent", $_mb_311($_mb_141("close"), $_mb_141("Close")));
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-close-pet]")]), "setAttribute", [$_mb_141("aria-label"), $_mb_311($_mb_141("close_assistant"), $_mb_141("Close assistant"))]);
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-pet-boundary]")]), "textContent", $_mb_311($_mb_141("pet_boundary"), $_mb_141("Answers from this published coursebook · No commands are executed")));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-pet-question-label]")]), "textContent", $_mb_311($_mb_141("pet_question_label"), $_mb_141("Ask about features, architecture, usage, or debugging")));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-pet-input]")]), "placeholder", $_mb_311($_mb_141("pet_placeholder"), $_mb_141("How does a request reach a model runtime?")));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-pet-submit-label]")]), "textContent", $_mb_311($_mb_141("ask"), $_mb_141("Ask")));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-loading-label]")]), "textContent", $_mb_311($_mb_141("loading"), $_mb_141("Loading the coursebook…")));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-error-title]")]), "textContent", $_mb_311($_mb_141("load_error"), $_mb_141("The coursebook could not be loaded.")));
    const advanced_meta = $_mb_157($_mb_140, [$_mb_141("[data-advanced-meta]")]);
    $_mb_160(advanced_meta, "hidden", $_mb_155(!$_mb_146($_mb_147($_mb_152, "advancedVisible"))));
    const freshness = $_mb_157($_mb_140, [$_mb_141("[data-freshness]")]);
    $_mb_160(freshness, "textContent", $_mb_157($_mb_156, [$_mb_181($_mb_147(project, "freshness"), () => $_mb_141("draft"))]));
    $_mb_160($_mb_147(freshness, "dataset"), "tone", $_mb_157($_mb_156, [$_mb_181($_mb_147(project, "freshness"), () => $_mb_141("draft"))]));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-revision]")]), "textContent", $_mb_146($_mb_147(project, "revision")) ? $_mb_141(`${$_mb_295($_mb_311($_mb_141("revision"), $_mb_141("Revision")))} ${$_mb_295($_mb_147(project, "revision"))}`) : $_mb_311($_mb_141("revision_unavailable"), $_mb_141("Revision unavailable")));
    const advanced_toggle = $_mb_157($_mb_140, [$_mb_141("[data-toggle-advanced]")]);
    const has_advanced = $_mb_144($_mb_147($_mb_147($_mb_152, "book"), "pages"), "some", [$_mb_170]);
    $_mb_160(advanced_toggle, "hidden", $_mb_155(!$_mb_146(has_advanced)));
    $_mb_160(advanced_toggle, "textContent", $_mb_146($_mb_147($_mb_152, "advancedVisible")) ? $_mb_311($_mb_141("hide_technical_notes"), $_mb_141("Hide technical notes")) : $_mb_311($_mb_141("show_technical_notes"), $_mb_141("Show technical notes")));
    $_mb_144(advanced_toggle, "setAttribute", [$_mb_141("aria-pressed"), $_mb_146($_mb_147($_mb_152, "advancedVisible")) ? $_mb_141("true") : $_mb_141("false")]);
    const product_nav = $_mb_157($_mb_140, [$_mb_141("[data-product-nav]")]);
    const sidebar = $_mb_157($_mb_140, [$_mb_141("[data-sidebar-nav]")]);
    $_mb_157($_mb_145, [product_nav]);
    $_mb_157($_mb_145, [sidebar]);
    const _bind$3 = $_mb_162($_mb_182);
    const _bind$4 = _bind$3.len;
    const _bind$5 = _bind$3.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$4) {
        const area = _bind$5[_];
        const link = $_mb_336($_mb_147(area, "start"), $_mb_311($_mb_147(area, "key"), $_mb_147(area, "title")), $_mb_148());
        if ($_mb_146($_mb_155($_mb_161(area, $_mb_322())))) {
          $_mb_144(link, "setAttribute", [$_mb_141("aria-current"), $_mb_141("true")]);
        }
        $_mb_144(product_nav, "append", [link]);
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const _bind$6 = $_mb_162($_mb_323());
    const _bind$7 = _bind$6.len;
    const _bind$8 = _bind$6.buf;
    let _tmp$3 = 0;
    while (true) {
      const _ = _tmp$3;
      if (_ < _bind$7) {
        const group = _bind$8[_];
        const page_ids = $_mb_144($_mb_157($_mb_164, [$_mb_147(group, "page_ids")]), "filter", [$_mb_141((id) => $_mb_157($_mb_180, [$_mb_144($_mb_147($_mb_152, "pageById"), "get", [id])]))]);
        const section = $_mb_157($_mb_159, [$_mb_141("details"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("sidebar-group") }], 1))]);
        $_mb_160(section, "open", $_mb_144(page_ids, "includes", [$_mb_147($_mb_147($_mb_152, "page"), "id")]));
        $_mb_144(section, "append", [$_mb_157($_mb_159, [$_mb_141("summary"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_314(group) }], 1))])]);
        const _bind$9 = $_mb_162(page_ids);
        const _bind$10 = _bind$9.len;
        const _bind$11 = _bind$9.buf;
        let _tmp$4 = 0;
        while (true) {
          const _$2 = _tmp$4;
          if (_$2 < _bind$10) {
            const page_id = _bind$11[_$2];
            const title = $_mb_146($_mb_155($_mb_161($_mb_147($_mb_152, "locale"), $_mb_141("zh-CN")))) ? $_mb_147($_mb_301($_mb_147($_mb_147($_mb_152, "localization"), "pages"), page_id), "title") : $_mb_147($_mb_144($_mb_147($_mb_152, "pageById"), "get", [page_id]), "title");
            const link = $_mb_336(page_id, title, $_mb_148());
            $_mb_160($_mb_147(link, "dataset"), "pageId", page_id);
            $_mb_144(section, "append", [link]);
            _tmp$4 = _$2 + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        $_mb_144(sidebar, "append", [section]);
        _tmp$3 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    if ($_mb_146($_mb_183)) {
      $_mb_345();
    }
    return $_mb_148();
  }
  function $_mb_345() {
    const node = $_mb_157($_mb_140, [$_mb_141("[data-pet-suggestions]")]);
    $_mb_157($_mb_145, [node]);
    const questions = $_mb_146($_mb_155($_mb_161($_mb_147($_mb_152, "locale"), $_mb_141("zh-CN")))) ? $_mb_157($_mb_164, [$_mb_147($_mb_147($_mb_152, "localization"), "suggested_questions")]) : $_mb_157($_mb_164, [$_mb_147($_mb_147($_mb_152, "book"), "suggested_questions")]);
    const _bind$3 = $_mb_162($_mb_144(questions, "slice", [$_mb_293(0), $_mb_293(6)]));
    const _bind$4 = _bind$3.len;
    const _bind$5 = _bind$3.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$4) {
        const question = _bind$5[_];
        const button = $_mb_157($_mb_159, [$_mb_141("button"), $_mb_153(new $_mb_0([{ _0: "text", _1: question }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "type", _1: $_mb_141("button") }], 1)) }], 2))]);
        $_mb_144(button, "addEventListener", [$_mb_141("click"), $_mb_141(() => $_mb_346(question))]);
        $_mb_144(node, "append", [button]);
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return $_mb_148();
  }
  function $_mb_347(_state) {
    let _tmp$2 = _state;
    _L: while (true) {
      const _state$2 = _tmp$2;
      switch (_state$2.$tag) {
        case 0: {
          const _$42$defer_try$47$543 = _state$2;
          const _defer = _$42$defer_try$47$543._1;
          const _err = _$42$defer_try$47$543._0;
          _defer();
          return new $_mb_54(_err);
        }
        case 1: {
          const _State_1 = _state$2;
          const _defer$2 = _State_1._1;
          const _defer_result = $_mb_148();
          _defer$2();
          return new $_mb_55(new $_mb_48(_defer_result));
        }
        case 2: {
          const _$42$try$47$544 = _state$2;
          const _defer$3 = _$42$try$47$544._2;
          const pending = _$42$try$47$544._1;
          const _try_err = _$42$try$47$544._0;
          if (_try_err.$tag === 3) {
            _tmp$2 = new $_mb_108(_try_err, _defer$3);
            continue _L;
          } else {
            $_mb_144(pending, "remove", []);
            $_mb_348($_mb_141("assistant"), $_mb_311($_mb_141("pet_offline"), $_mb_141("The guide is offline right now. The coursebook remains fully available through search and navigation.")), $_mb_165([]), $_mb_311($_mb_141("unavailable"), $_mb_141("unavailable")));
            _tmp$2 = new $_mb_109(undefined, _defer$3);
            continue _L;
          }
        }
        case 3: {
          const _State_3 = _state$2;
          const _defer$4 = _State_3._3;
          const response = _State_3._2;
          const pending$2 = _State_3._1;
          const _cont_param = _State_3._0;
          $_mb_144(pending$2, "remove", []);
          if ($_mb_146($_mb_181($_mb_155(!$_mb_146($_mb_147(response, "ok"))), () => $_mb_155(!$_mb_161($_mb_147(_cont_param, "ok"), $_mb_155(true)))))) {
            let _err$2;
            _L$2: {
              _L$3: {
                const _bind$3 = $_mb_295($_mb_157($_mb_156, [$_mb_181($_mb_147(_cont_param, "error"), () => $_mb_141("The guide is unavailable."))]));
                const _bind$4 = _M0FPB4failGuE(new $_mb_7(_bind$3, 0, _bind$3.length), "docs-site/src/reader/main.mbt:3918:11-3926:12@vectie/lunanexa");
                if (_bind$4.$tag === 1) {
                  const _ok = _bind$4;
                  _ok._0;
                } else {
                  const _err$3 = _bind$4;
                  _err$2 = _err$3._0;
                  break _L$3;
                }
                break _L$2;
              }
              _tmp$2 = new $_mb_110(_err$2, pending$2, _defer$4);
              continue _L;
            }
          }
          $_mb_348($_mb_141("assistant"), $_mb_147(_cont_param, "answer"), $_mb_157($_mb_164, [$_mb_147(_cont_param, "citations")]), $_mb_147(_cont_param, "confidence"));
          if ($_mb_146($_mb_147(_cont_param, "next_step"))) {
            $_mb_348($_mb_141("assistant"), $_mb_147(_cont_param, "next_step"), $_mb_148(), $_mb_148());
            _tmp$2 = new $_mb_109(undefined, _defer$4);
            continue _L;
          } else {
            _tmp$2 = new $_mb_109(undefined, _defer$4);
            continue _L;
          }
        }
        default: {
          const _State_4 = _state$2;
          const _err_cont = _State_4._4;
          const _cont = _State_4._3;
          const _defer$5 = _State_4._2;
          const pending$3 = _State_4._1;
          const _cont_param$2 = _State_4._0;
          let _err$2;
          _L$2: {
            const _bind$3 = $_mb_287(() => $_mb_144($_mb_144(_cont_param$2, "json", []), "catch", [$_mb_141(() => $_mb_153(new $_mb_0([], 0)))]), (_cont_param$3) => {
              let _err$3;
              _L$3: {
                const _bind$4 = $_mb_347(new $_mb_111(_cont_param$3, pending$3, _cont_param$2, _defer$5));
                let _tmp$3;
                if (_bind$4.$tag === 1) {
                  const _ok = _bind$4;
                  _tmp$3 = _ok._0;
                } else {
                  const _err$4 = _bind$4;
                  _err$3 = _err$4._0;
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
              _err_cont(_err$3);
            }, (_cont_param$3) => {
              let _err$3;
              _L$3: {
                const _bind$4 = $_mb_347(new $_mb_110(_cont_param$3, pending$3, _defer$5));
                let _tmp$3;
                if (_bind$4.$tag === 1) {
                  const _ok = _bind$4;
                  _tmp$3 = _ok._0;
                } else {
                  const _err$4 = _bind$4;
                  _err$3 = _err$4._0;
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
              _err_cont(_err$3);
            });
            let _tmp$3;
            if (_bind$3.$tag === 1) {
              const _ok = _bind$3;
              _tmp$3 = _ok._0;
            } else {
              const _err$3 = _bind$3;
              _err$2 = _err$3._0;
              break _L$2;
            }
            const _tmp$4 = _tmp$3;
            if (_tmp$4.$tag === 1) {
              const _Some = _tmp$4;
              const _payload = _Some._0;
              _tmp$2 = new $_mb_111(_payload, pending$3, _cont_param$2, _defer$5);
              continue _L;
            } else {
              return new $_mb_55($_mb_47);
            }
          }
          _tmp$2 = new $_mb_110(_err$2, pending$3, _defer$5);
          continue _L;
        }
      }
    }
  }
  function $_mb_349() {
    $_mb_160($_mb_152, "petPending", $_mb_155(false));
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-pet-submit]")]), "disabled", $_mb_155(false));
  }
  function $_mb_346(question) {
    return $_mb_173($_mb_289((_cont, _err_cont) => {
      const value = $_mb_144($_mb_157($_mb_156, [question]), "trim", []);
      if ($_mb_146($_mb_181($_mb_155(!$_mb_146(value)), () => $_mb_147($_mb_152, "petPending")))) {
        return new $_mb_55(new $_mb_48($_mb_148()));
      }
      $_mb_160($_mb_152, "petPending", $_mb_155(true));
      $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-pet-input]")]), "value", $_mb_141(""));
      $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-pet-submit]")]), "disabled", $_mb_155(true));
      $_mb_348($_mb_141("user"), value, $_mb_148(), $_mb_148());
      const pending = $_mb_157($_mb_159, [$_mb_141("div"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("pet-message") }, { _0: "text", _1: $_mb_311($_mb_141("pet_reading"), $_mb_141("Reading the published coursebook…")) }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "data-role", _1: $_mb_141("assistant") }, { _0: "data-pending", _1: $_mb_141("true") }], 2)) }], 3))]);
      $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-pet-thread]")]), "append", [pending]);
      let _err;
      _L: {
        const _bind$3 = $_mb_287(() => $_mb_157($_mb_143("fetch"), [$_mb_141("./api/coursebook/ask"), $_mb_153(new $_mb_0([{ _0: "method", _1: $_mb_141("POST") }, { _0: "headers", _1: $_mb_153(new $_mb_0([{ _0: "Content-Type", _1: $_mb_141("application/json") }, { _0: "Accept", _1: $_mb_141("application/json") }], 2)) }, { _0: "body", _1: $_mb_144($_mb_143("JSON"), "stringify", [$_mb_153(new $_mb_0([{ _0: "question", _1: value }, { _0: "page_id", _1: $_mb_181($_mb_147($_mb_147($_mb_152, "page"), "id"), () => $_mb_141("")) }, { _0: "session_id", _1: $_mb_333() }], 3))]) }], 3))]), (_cont_param) => {
          let _err$2;
          _L$2: {
            const _bind$4 = $_mb_347(new $_mb_112(_cont_param, pending, $_mb_349, _cont, _err_cont));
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
            const _bind$4 = $_mb_347(new $_mb_110(_cont_param, pending, $_mb_349));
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
          return $_mb_347(new $_mb_112(_payload, pending, $_mb_349, _cont, _err_cont));
        } else {
          return new $_mb_55($_mb_47);
        }
      }
      return $_mb_347(new $_mb_110(_err, pending, $_mb_349));
    }));
  }
  function $_mb_348(role, value, arg_2, arg_3) {
    const citations = $_mb_142(arg_2, () => $_mb_165([]));
    const confidence = $_mb_142(arg_3, () => $_mb_141(""));
    const node = $_mb_157($_mb_159, [$_mb_141("div"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("pet-message") }, { _0: "text", _1: value }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "data-role", _1: role }], 1)) }], 3))]);
    if ($_mb_146($_mb_163($_mb_155($_mb_161(role, $_mb_141("assistant"))), () => confidence))) {
      $_mb_144(node, "append", [$_mb_157($_mb_159, [$_mb_141("small"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_141(`${$_mb_295($_mb_311($_mb_141("evidence"), $_mb_141("Evidence")))}: ${$_mb_295($_mb_311($_mb_141(`confidence_${$_mb_295(confidence)}`), confidence))}`) }], 1))])]);
    }
    if ($_mb_146($_mb_163($_mb_155($_mb_161(role, $_mb_141("assistant"))), () => $_mb_147(citations, "length")))) {
      const list = $_mb_157($_mb_159, [$_mb_141("div"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("pet-citations") }], 1))]);
      const _bind$3 = $_mb_162(citations);
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind$4) {
          const citation = _bind$5[_];
          _L: {
            const page = $_mb_313($_mb_147(citation, "page_id"));
            if ($_mb_146($_mb_155(!$_mb_146(page)))) {
              break _L;
            }
            const button = $_mb_157($_mb_159, [$_mb_141("button"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(page, "title") }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "type", _1: $_mb_141("button") }], 1)) }], 2))]);
            $_mb_144(button, "addEventListener", [$_mb_141("click"), $_mb_141(() => {
              $_mb_332();
              $_mb_337($_mb_147(page, "id"), $_mb_153(new $_mb_0([{ _0: "sectionId", _1: $_mb_181($_mb_147(citation, "section_id"), () => $_mb_141("")) }], 1)));
              return $_mb_148();
            })]);
            $_mb_144(list, "append", [button]);
            break _L;
          }
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      if ($_mb_146($_mb_147(list, "childElementCount"))) {
        $_mb_144(node, "append", [list]);
      }
    }
    const thread = $_mb_157($_mb_140, [$_mb_141("[data-pet-thread]")]);
    $_mb_144(thread, "append", [node]);
    $_mb_160(thread, "scrollTop", $_mb_147(thread, "scrollHeight"));
    return $_mb_148();
  }
  function $_mb_340(page, body) {
    const sections = $_mb_165([]);
    const _bind$3 = $_mb_162($_mb_144($_mb_147(page, "blocks"), "filter", [$_mb_184]));
    const _bind$4 = _bind$3.len;
    const _bind$5 = _bind$3.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$4) {
        const block = _bind$5[_];
        if ($_mb_146($_mb_155($_mb_161($_mb_147(block, "kind"), $_mb_141("heading"))))) {
          $_mb_144(sections, "push", [$_mb_300([$_mb_153(new $_mb_0([], 0)), block, $_mb_153(new $_mb_0([{ _0: "content", _1: $_mb_165([]) }], 1))])]);
        } else {
          if ($_mb_146($_mb_147(sections, "length"))) {
            $_mb_144($_mb_147($_mb_144(sections, "at", [$_mb_294(-$_mb_298($_mb_293(1)))]), "content"), "push", [block]);
          } else {
            if ($_mb_146($_mb_155($_mb_161($_mb_147(block, "kind"), $_mb_141("cards"))))) {
              const link = $_mb_144($_mb_341(block, $_mb_148()), "querySelector", [$_mb_141("a")]);
              $_mb_160(link, "className", $_mb_141("models-link"));
              $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-page-title]")]), "after", [link]);
            }
          }
        }
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const clients = $_mb_144(sections, "filter", [$_mb_141((section) => $_mb_147(section, "client"))]);
    const hash = $_mb_320($_mb_147($_mb_147($_mb_143("window"), "location"), "hash"));
    const target = $_mb_146($_mb_155($_mb_161(hash, $_mb_141("clients")))) ? $_mb_141("workbuddy") : hash;
    const current = $_mb_181($_mb_144(clients, "find", [$_mb_141((section) => $_mb_155($_mb_161($_mb_147(section, "id"), target)))]), () => $_mb_301(clients, $_mb_293(0)));
    const nav = $_mb_157($_mb_159, [$_mb_141("nav"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("client-nav") }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "aria-label", _1: $_mb_311($_mb_141("client"), $_mb_141("Client")) }], 1)) }], 2))]);
    const _bind$6 = $_mb_162(clients);
    const _bind$7 = _bind$6.len;
    const _bind$8 = _bind$6.buf;
    let _tmp$3 = 0;
    while (true) {
      const _ = _tmp$3;
      if (_ < _bind$7) {
        const client = _bind$8[_];
        const link = $_mb_336($_mb_147(page, "id"), $_mb_181($_mb_147(client, "tab"), () => $_mb_147(client, "text")), $_mb_153(new $_mb_0([{ _0: "sectionId", _1: $_mb_147(client, "id") }], 1)));
        if ($_mb_146($_mb_155($_mb_161(client, current)))) {
          $_mb_144(link, "setAttribute", [$_mb_141("aria-current"), $_mb_141("location")]);
        }
        $_mb_144(nav, "append", [link]);
        _tmp$3 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    $_mb_144(body, "append", [nav]);
    const panel = $_mb_157($_mb_159, [$_mb_141("section"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("client-settings") }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "id", _1: $_mb_147(current, "id") }, { _0: "aria-label", _1: $_mb_147(current, "text") }], 2)) }], 2))]);
    const _bind$9 = $_mb_162($_mb_147(current, "content"));
    const _bind$10 = _bind$9.len;
    const _bind$11 = _bind$9.buf;
    let _tmp$4 = 0;
    while (true) {
      const _ = _tmp$4;
      if (_ < _bind$10) {
        const block = _bind$11[_];
        $_mb_144(panel, "append", [$_mb_341(block, $_mb_148())]);
        _tmp$4 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    $_mb_144(body, "append", [panel]);
    const _bind$12 = $_mb_162($_mb_144(sections, "filter", [$_mb_141((section) => $_mb_155(!$_mb_146($_mb_147(section, "client"))))]));
    const _bind$13 = _bind$12.len;
    const _bind$14 = _bind$12.buf;
    let _tmp$5 = 0;
    while (true) {
      const _ = _tmp$5;
      if (_ < _bind$13) {
        const section = _bind$14[_];
        const details = $_mb_157($_mb_159, [$_mb_141("details"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("guide-details") }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "id", _1: $_mb_147(section, "id") }], 1)) }], 2))]);
        $_mb_160(details, "open", $_mb_155($_mb_161($_mb_147(section, "id"), target)));
        $_mb_144(details, "append", [$_mb_157($_mb_159, [$_mb_141("summary"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(section, "text") }], 1))])]);
        if ($_mb_146($_mb_155($_mb_161($_mb_147(section, "id"), $_mb_141("examples"))))) {
          $_mb_350(details, $_mb_147(section, "content"));
        } else {
          const _bind$15 = $_mb_162($_mb_147(section, "content"));
          const _bind$16 = _bind$15.len;
          const _bind$17 = _bind$15.buf;
          let _tmp$6 = 0;
          while (true) {
            const _$2 = _tmp$6;
            if (_$2 < _bind$16) {
              const block = _bind$17[_$2];
              $_mb_144(details, "append", [$_mb_341(block, $_mb_148())]);
              _tmp$6 = _$2 + 1 | 0;
              continue;
            } else {
              break;
            }
          }
        }
        $_mb_144(body, "append", [details]);
        _tmp$5 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return $_mb_148();
  }
  function $_mb_350(container, blocks) {
    const models = $_mb_144(blocks, "filter", [$_mb_141((block) => $_mb_147(block, "model_example"))]);
    const label = $_mb_157($_mb_159, [$_mb_141("label"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("example-model") }, { _0: "text", _1: $_mb_311($_mb_141("example_model"), $_mb_141("Example model")) }], 2))]);
    const select = $_mb_157($_mb_159, [$_mb_141("select")]);
    const _bind$3 = $_mb_162(models);
    const _bind$4 = _bind$3.len;
    const _bind$5 = _bind$3.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$4) {
        const model = _bind$5[_];
        $_mb_144(select, "append", [$_mb_157($_mb_159, [$_mb_141("option"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(model, "code") }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "value", _1: $_mb_147(model, "code") }], 1)) }], 2))])]);
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    $_mb_144(label, "append", [select]);
    const result = $_mb_157($_mb_159, [$_mb_141("div")]);
    const update = $_mb_141(() => {
      $_mb_157($_mb_145, [result]);
      const model = $_mb_301(models, $_mb_147(select, "selectedIndex"));
      $_mb_144(result, "append", [$_mb_341(model, $_mb_148())]);
      const _bind$6 = $_mb_162(blocks);
      const _bind$7 = _bind$6.len;
      const _bind$8 = _bind$6.buf;
      let _tmp$3 = 0;
      while (true) {
        const _ = _tmp$3;
        if (_ < _bind$7) {
          const block = _bind$8[_];
          _L: {
            if ($_mb_146($_mb_147(block, "model_example"))) {
              break _L;
            }
            if ($_mb_146($_mb_155(!$_mb_161($_mb_147(block, "kind"), $_mb_141("code"))))) {
              $_mb_144(result, "append", [$_mb_341(block, $_mb_148())]);
            } else {
              $_mb_144(result, "append", [$_mb_341($_mb_300([$_mb_153(new $_mb_0([], 0)), block, $_mb_153(new $_mb_0([{ _0: "code", _1: $_mb_144($_mb_147(block, "code"), "replace", [$_mb_144($_mb_143("JSON"), "stringify", [$_mb_147($_mb_301(models, $_mb_293(0)), "code")]), $_mb_144($_mb_143("JSON"), "stringify", [$_mb_147(model, "code")])]) }], 1))]), $_mb_148())]);
            }
            break _L;
          }
          _tmp$3 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return $_mb_148();
    });
    $_mb_144(select, "addEventListener", [$_mb_141("change"), update]);
    $_mb_144(container, "append", [label, result]);
    $_mb_157(update, []);
    return $_mb_148();
  }
  function $_mb_342(page) {
    const node = $_mb_157($_mb_140, [$_mb_141("[data-pagination]")]);
    $_mb_144(node, "setAttribute", [$_mb_141("aria-label"), $_mb_311($_mb_141("previous_next"), $_mb_141("Previous and next pages"))]);
    $_mb_157($_mb_145, [node]);
    const ids = $_mb_334();
    const index = $_mb_144(ids, "indexOf", [$_mb_147(page, "id")]);
    const links = $_mb_165([$_mb_146($_mb_155($_mb_298(index) > $_mb_298($_mb_293(0)))) ? $_mb_165([$_mb_301(ids, $_mb_294($_mb_298(index) - $_mb_298($_mb_293(1)))), $_mb_311($_mb_141("previous"), $_mb_141("Previous"))]) : $_mb_151, $_mb_146($_mb_155($_mb_298(index) < $_mb_298($_mb_294($_mb_298($_mb_147(ids, "length")) - $_mb_298($_mb_293(1)))))) ? $_mb_165([$_mb_301(ids, $_mb_299(index, $_mb_293(1))), $_mb_311($_mb_141("next"), $_mb_141("Next"))]) : $_mb_151]);
    const _bind$3 = $_mb_162(links);
    const _bind$4 = _bind$3.len;
    const _bind$5 = _bind$3.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$4) {
        const item = _bind$5[_];
        _L: {
          if ($_mb_146($_mb_155(!$_mb_146(item)))) {
            $_mb_144(node, "append", [$_mb_157($_mb_159, [$_mb_141("span")])]);
            break _L;
          }
          const target = $_mb_313($_mb_301(item, $_mb_293(0)));
          const link = $_mb_336($_mb_147(target, "id"), $_mb_141(""), $_mb_148());
          $_mb_144(link, "append", [$_mb_157($_mb_159, [$_mb_141("small"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_301(item, $_mb_293(1)) }], 1))]), $_mb_157($_mb_159, [$_mb_141("strong"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(target, "title") }], 1))])]);
          $_mb_144(node, "append", [link]);
          break _L;
        }
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return $_mb_148();
  }
  function $_mb_351(value) {
    if ($_mb_146($_mb_155($_mb_161($_mb_141($_mb_303(value)), $_mb_141("string"))))) {
      return value;
    }
    if ($_mb_146($_mb_144($_mb_143("Array"), "isArray", [value]))) {
      return $_mb_144($_mb_144(value, "map", [$_mb_141($_mb_351)]), "join", [$_mb_141(" ")]);
    }
    if ($_mb_146($_mb_163(value, () => $_mb_155($_mb_161($_mb_141($_mb_303(value)), $_mb_141("object")))))) {
      return $_mb_144($_mb_144($_mb_144($_mb_143("Object"), "values", [value]), "map", [$_mb_141($_mb_351)]), "join", [$_mb_141(" ")]);
    }
    return $_mb_141("");
  }
  function $_mb_352(page) {
    return $_mb_144($_mb_157($_mb_141($_mb_351), [$_mb_165([$_mb_147(page, "title"), $_mb_147(page, "summary"), $_mb_147(page, "tags"), $_mb_144($_mb_157($_mb_164, [$_mb_147(page, "blocks")]), "filter", [$_mb_184])])]), "toLocaleLowerCase", []);
  }
  function $_mb_353() {
    if ($_mb_146($_mb_163($_mb_155($_mb_161($_mb_147($_mb_174.search, "locale"), $_mb_147($_mb_152, "locale"))), () => $_mb_155($_mb_161($_mb_147($_mb_174.search, "advanced"), $_mb_147($_mb_152, "advancedVisible")))))) {
      return $_mb_147($_mb_174.search, "entries");
    }
    const entries = $_mb_144($_mb_144($_mb_147($_mb_147($_mb_152, "book"), "pages"), "filter", [$_mb_180]), "map", [$_mb_141((page) => {
      const localized_page = $_mb_313(page);
      return $_mb_153(new $_mb_0([{ _0: "page", _1: localized_page }, { _0: "title", _1: $_mb_144($_mb_147(localized_page, "title"), "toLocaleLowerCase", []) }, { _0: "haystack", _1: $_mb_352(localized_page) }], 3));
    })]);
    $_mb_174.search = $_mb_153(new $_mb_0([{ _0: "locale", _1: $_mb_147($_mb_152, "locale") }, { _0: "advanced", _1: $_mb_147($_mb_152, "advancedVisible") }, { _0: "entries", _1: entries }], 3));
    $_mb_174.search;
    return entries;
  }
  function $_mb_354(input_value) {
    const results = $_mb_157($_mb_140, [$_mb_141("[data-search-results]")]);
    $_mb_157($_mb_145, [results]);
    const words = $_mb_144($_mb_144($_mb_144($_mb_144($_mb_157($_mb_156, [input_value]), "trim", []), "toLocaleLowerCase", []), "split", [$_mb_154("RegExp", [$_mb_141("\\s+"), $_mb_141("u")])]), "filter", [$_mb_143("Boolean")]);
    if ($_mb_146($_mb_155(!$_mb_146($_mb_147(words, "length"))))) {
      return $_mb_148();
    }
    const ranked = $_mb_144($_mb_144($_mb_144($_mb_144($_mb_353(), "map", [$_mb_141((arg_0) => {
      const page = $_mb_147(arg_0, "page");
      const title = $_mb_147(arg_0, "title");
      const haystack = $_mb_147(arg_0, "haystack");
      const score = $_mb_144(words, "reduce", [$_mb_141((total, word) => $_mb_299(total, $_mb_146($_mb_144(haystack, "includes", [word])) ? $_mb_293(1) : $_mb_293(0))), $_mb_293(0)]);
      const title_score = $_mb_144(words, "reduce", [$_mb_141((total, word) => $_mb_299(total, $_mb_146($_mb_144(title, "includes", [word])) ? $_mb_293(1) : $_mb_293(0))), $_mb_293(0)]);
      const section_id = $_mb_146($_mb_155($_mb_161($_mb_147(page, "id"), $_mb_141("client-api")))) ? $_mb_147($_mb_144($_mb_147(page, "blocks"), "find", [$_mb_141((block) => $_mb_163($_mb_147(block, "client"), () => $_mb_181($_mb_144(words, "includes", [$_mb_147(block, "id")]), () => $_mb_144($_mb_144($_mb_147(block, "id"), "split", [$_mb_141("-")]), "every", [$_mb_141((word) => $_mb_144(words, "includes", [word]))]))))]), "id") : $_mb_148();
      return $_mb_153(new $_mb_0([{ _0: "page", _1: page }, { _0: "score", _1: score }, { _0: "titleScore", _1: title_score }, { _0: "sectionId", _1: section_id }], 4));
    })]), "filter", [$_mb_141((item) => $_mb_155($_mb_298($_mb_147(item, "score")) > $_mb_298($_mb_293(0))))]), "sort", [$_mb_141((a, b) => $_mb_181($_mb_181($_mb_294($_mb_298($_mb_147(b, "score")) - $_mb_298($_mb_147(a, "score"))), () => $_mb_294($_mb_298($_mb_157($_mb_143("Number"), [$_mb_157($_mb_143("Boolean"), [$_mb_147(b, "sectionId")])])) - $_mb_298($_mb_157($_mb_143("Number"), [$_mb_157($_mb_143("Boolean"), [$_mb_147(a, "sectionId")])])))), () => $_mb_294($_mb_298($_mb_147(b, "titleScore")) - $_mb_298($_mb_147(a, "titleScore")))))]), "slice", [$_mb_293(0), $_mb_293(20)]);
    if ($_mb_146($_mb_155(!$_mb_146($_mb_147(ranked, "length"))))) {
      $_mb_144(results, "append", [$_mb_157($_mb_159, [$_mb_141("div"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("search-empty") }, { _0: "text", _1: $_mb_311($_mb_141("search_empty"), $_mb_141("No matching page. Try a component name, command, error code, or shorter phrase.")) }], 2))])]);
      return $_mb_148();
    }
    const _bind$3 = $_mb_162(ranked);
    const _bind$4 = _bind$3.len;
    const _bind$5 = _bind$3.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$4) {
        const element_38763 = _bind$5[_];
        const page = $_mb_147(element_38763, "page");
        const section_id = $_mb_147(element_38763, "sectionId");
        const link = $_mb_157($_mb_159, [$_mb_141("a"), $_mb_153(new $_mb_0([{ _0: "className", _1: $_mb_141("search-result") }, { _0: "attrs", _1: $_mb_153(new $_mb_0([{ _0: "href", _1: $_mb_319($_mb_147(page, "id"), section_id) }], 1)) }], 2))]);
        $_mb_144(link, "append", [$_mb_157($_mb_159, [$_mb_141("strong"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(page, "title") }], 1))]), $_mb_157($_mb_159, [$_mb_141("small"), $_mb_153(new $_mb_0([{ _0: "text", _1: $_mb_147(page, "summary") }], 1))])]);
        $_mb_144(link, "addEventListener", [$_mb_141("click"), $_mb_141((event) => {
          if ($_mb_146($_mb_181($_mb_181($_mb_181($_mb_181($_mb_155(!$_mb_161($_mb_147(event, "button"), $_mb_293(0))), () => $_mb_147(event, "metaKey")), () => $_mb_147(event, "ctrlKey")), () => $_mb_147(event, "shiftKey")), () => $_mb_147(event, "altKey")))) {
            return $_mb_148();
          }
          $_mb_144(event, "preventDefault", []);
          $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-search-dialog]")]), "close", []);
          $_mb_337($_mb_147(page, "id"), $_mb_153(new $_mb_0([{ _0: "sectionId", _1: section_id }], 1)));
          return $_mb_148();
        })]);
        $_mb_144(results, "append", [link]);
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return $_mb_148();
  }
  function $_mb_355() {
    const dialog = $_mb_157($_mb_140, [$_mb_141("[data-search-dialog]")]);
    if ($_mb_146($_mb_147(dialog, "open"))) {
      return $_mb_148();
    }
    const input = $_mb_157($_mb_140, [$_mb_141("[data-search-input]")]);
    $_mb_160(input, "value", $_mb_141(""));
    $_mb_354($_mb_141(""));
    $_mb_144(dialog, "showModal", []);
    $_mb_144(input, "focus", []);
    return $_mb_148();
  }
  function $_mb_356() {
    $_mb_144($_mb_147($_mb_147($_mb_143("document"), "body"), "classList"), "add", [$_mb_141("nav-open")]);
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-toggle-nav]")]), "setAttribute", [$_mb_141("aria-expanded"), $_mb_141("true")]);
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-scrim]")]), "hidden", $_mb_155(false));
    $_mb_302($_mb_157($_mb_140, [$_mb_141("[data-sidebar-nav] summary")]), "focus", [$_mb_153(new $_mb_0([{ _0: "preventScroll", _1: $_mb_155(true) }], 1))]);
    return $_mb_148();
  }
  function $_mb_357() {
    $_mb_160($_mb_152, "advancedVisible", $_mb_155(!$_mb_146($_mb_147($_mb_152, "advancedVisible"))));
    const page_id = $_mb_146($_mb_163($_mb_155(!$_mb_146($_mb_147($_mb_152, "advancedVisible"))), () => $_mb_157($_mb_170, [$_mb_147($_mb_152, "page")]))) ? $_mb_141("operator-console") : $_mb_147($_mb_147($_mb_152, "page"), "id");
    const url = $_mb_154("URL", [$_mb_147($_mb_147($_mb_143("window"), "location"), "href")]);
    if ($_mb_146($_mb_147($_mb_152, "advancedVisible"))) {
      $_mb_144($_mb_147(url, "searchParams"), "set", [$_mb_141("view"), $_mb_141("advanced")]);
    } else {
      $_mb_144($_mb_147(url, "searchParams"), "delete", [$_mb_141("view")]);
    }
    $_mb_144($_mb_147(url, "searchParams"), "set", [$_mb_141("page"), page_id]);
    if ($_mb_146($_mb_155(!$_mb_161(page_id, $_mb_147($_mb_147($_mb_152, "page"), "id"))))) {
      $_mb_160(url, "hash", $_mb_141(""));
    }
    $_mb_144($_mb_143("history"), "replaceState", [$_mb_153(new $_mb_0([{ _0: "page", _1: page_id }], 1)), $_mb_141(""), url]);
    $_mb_338(page_id, $_mb_155(true));
    return $_mb_148();
  }
  function $_mb_358(locale) {
    const next = $_mb_146($_mb_163($_mb_155($_mb_161(locale, $_mb_141("zh-CN"))), () => $_mb_147($_mb_152, "localization"))) ? $_mb_141("zh-CN") : $_mb_141("en");
    if ($_mb_146($_mb_155($_mb_161(next, $_mb_147($_mb_152, "locale"))))) {
      return $_mb_148();
    }
    $_mb_160($_mb_152, "locale", next);
    $_mb_310(next);
    $_mb_157($_mb_145, [$_mb_157($_mb_140, [$_mb_141("[data-pet-thread]")])]);
    $_mb_338($_mb_181($_mb_147($_mb_147($_mb_152, "page"), "id"), () => $_mb_321()), $_mb_148());
    if ($_mb_146($_mb_147($_mb_157($_mb_140, [$_mb_141("[data-search-dialog]")]), "open"))) {
      $_mb_354($_mb_147($_mb_157($_mb_140, [$_mb_141("[data-search-input]")]), "value"));
    }
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-locale-select]")]), "focus", []);
    return $_mb_148();
  }
  function $_mb_359() {
    const panel = $_mb_157($_mb_140, [$_mb_141("[data-pet-panel]")]);
    $_mb_160(panel, "hidden", $_mb_155(false));
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-open-pet]")]), "setAttribute", [$_mb_141("aria-expanded"), $_mb_141("true")]);
    $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-scrim]")]), "hidden", $_mb_155(false));
    if ($_mb_146($_mb_155(!$_mb_146($_mb_147($_mb_157($_mb_140, [$_mb_141("[data-pet-thread]")]), "childElementCount"))))) {
      $_mb_348($_mb_141("assistant"), $_mb_144($_mb_311($_mb_141("pet_welcome"), $_mb_141(`Ask me about ${$_mb_295($_mb_147($_mb_147($_mb_147($_mb_152, "book"), "project"), "name"))}. I answer only from this published coursebook and never run commands.`)), "replace", [$_mb_141("{project}"), $_mb_147($_mb_147($_mb_147($_mb_152, "book"), "project"), "name")]), $_mb_148(), $_mb_148());
    }
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-pet-input]")]), "focus", []);
    return $_mb_148();
  }
  function $_mb_360(arg_0) {
    const canonicalize = $_mb_142(arg_0, () => $_mb_155(false));
    const page_id = $_mb_321();
    const requested = $_mb_154("URL", [$_mb_147($_mb_147($_mb_143("window"), "location"), "href")]);
    if ($_mb_146($_mb_155($_mb_161($_mb_144($_mb_147(requested, "searchParams"), "get", [$_mb_141("view")]), $_mb_141("lecture"))))) {
      if ($_mb_146($_mb_155(!$_mb_146($_mb_147($_mb_174.controller, "active"))))) {
        $_mb_338(page_id, $_mb_148());
      }
      $_mb_330(page_id, $_mb_144($_mb_147(requested, "searchParams"), "get", [$_mb_141("slide")]), $_mb_155(true));
      $_mb_148();
      return $_mb_148();
    }
    if ($_mb_146(canonicalize)) {
      $_mb_144($_mb_143("history"), "replaceState", [$_mb_153(new $_mb_0([{ _0: "page", _1: page_id }], 1)), $_mb_141(""), $_mb_319(page_id, $_mb_320($_mb_147(requested, "hash")))]);
    }
    if ($_mb_146($_mb_147($_mb_174.controller, "active"))) {
      $_mb_144($_mb_174.controller, "close", [$_mb_153(new $_mb_0([{ _0: "updateUrl", _1: $_mb_155(false) }, { _0: "pageId", _1: page_id }], 2))]);
    } else {
      $_mb_338(page_id, $_mb_148());
    }
    return $_mb_148();
  }
  function $_mb_361() {
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-open-lecture]")]), "addEventListener", [$_mb_141("click"), $_mb_141(() => $_mb_330($_mb_147($_mb_147($_mb_152, "page"), "id"), $_mb_148(), $_mb_148()))]);
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-open-search]")]), "addEventListener", [$_mb_141("click"), $_mb_141($_mb_355)]);
    const search_dialog = $_mb_157($_mb_140, [$_mb_141("[data-search-dialog]")]);
    $_mb_144(search_dialog, "addEventListener", [$_mb_141("click"), $_mb_141((event) => {
      if ($_mb_146($_mb_155($_mb_161($_mb_147(event, "target"), search_dialog)))) {
        $_mb_144(search_dialog, "close", []);
      }
      return $_mb_148();
    })]);
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-close-search]")]), "addEventListener", [$_mb_141("click"), $_mb_141(() => $_mb_144(search_dialog, "close", []))]);
    $_mb_144(search_dialog, "addEventListener", [$_mb_141("keydown"), $_mb_141((event) => {
      if ($_mb_146($_mb_155(!$_mb_161($_mb_147(event, "key"), $_mb_141("Escape"))))) {
        return $_mb_148();
      }
      $_mb_144(event, "preventDefault", []);
      $_mb_144(event, "stopPropagation", []);
      $_mb_144(search_dialog, "close", []);
      return $_mb_148();
    })]);
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-search-form]")]), "addEventListener", [$_mb_141("submit"), $_mb_141((event) => {
      $_mb_144(event, "preventDefault", []);
      $_mb_302($_mb_157($_mb_140, [$_mb_141(".search-result"), $_mb_157($_mb_140, [$_mb_141("[data-search-results]")])]), "click", []);
      return $_mb_148();
    })]);
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-locale-select]")]), "addEventListener", [$_mb_141("change"), $_mb_141((event) => $_mb_358($_mb_147($_mb_147(event, "target"), "value")))]);
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-search-input]")]), "addEventListener", [$_mb_141("input"), $_mb_141((event) => $_mb_354($_mb_147($_mb_147(event, "target"), "value")))]);
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-toggle-advanced]")]), "addEventListener", [$_mb_141("click"), $_mb_141($_mb_357)]);
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-toggle-nav]")]), "addEventListener", [$_mb_141("click"), $_mb_141(() => $_mb_146($_mb_144($_mb_147($_mb_147($_mb_143("document"), "body"), "classList"), "contains", [$_mb_141("nav-open")])) ? $_mb_325() : $_mb_356())]);
    $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-scrim]")]), "addEventListener", [$_mb_141("click"), $_mb_141(() => {
      $_mb_332();
      $_mb_325();
      return $_mb_148();
    })]);
    if ($_mb_146($_mb_183)) {
      $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-open-pet]")]), "addEventListener", [$_mb_141("click"), $_mb_141($_mb_359)]);
      $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-close-pet]")]), "addEventListener", [$_mb_141("click"), $_mb_141($_mb_332)]);
      $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-pet-form]")]), "addEventListener", [$_mb_141("submit"), $_mb_141((event) => {
        $_mb_144(event, "preventDefault", []);
        $_mb_346($_mb_147($_mb_157($_mb_140, [$_mb_141("[data-pet-input]")]), "value"));
        return $_mb_148();
      })]);
      $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-pet-input]")]), "addEventListener", [$_mb_141("keydown"), $_mb_141((event) => {
        if ($_mb_146($_mb_163($_mb_155($_mb_161($_mb_147(event, "key"), $_mb_141("Enter"))), () => $_mb_155(!$_mb_146($_mb_147(event, "shiftKey")))))) {
          $_mb_144(event, "preventDefault", []);
          $_mb_144($_mb_157($_mb_140, [$_mb_141("[data-pet-form]")]), "requestSubmit", []);
        }
        return $_mb_148();
      })]);
      $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-open-pet]")]), "hidden", $_mb_155(false));
    }
    $_mb_144($_mb_143("window"), "addEventListener", [$_mb_141("popstate"), $_mb_141(() => $_mb_360($_mb_148()))]);
    $_mb_144($_mb_143("window"), "addEventListener", [$_mb_141("keydown"), $_mb_141((event) => {
      if ($_mb_146($_mb_163($_mb_181($_mb_147(event, "metaKey"), () => $_mb_147(event, "ctrlKey")), () => $_mb_155($_mb_161($_mb_144($_mb_147(event, "key"), "toLowerCase", []), $_mb_141("k")))))) {
        $_mb_144(event, "preventDefault", []);
        $_mb_355();
      } else {
        if ($_mb_146($_mb_163($_mb_155($_mb_161($_mb_147(event, "key"), $_mb_141("/"))), () => $_mb_155(!$_mb_146($_mb_144($_mb_165([$_mb_141("INPUT"), $_mb_141("TEXTAREA")]), "includes", [$_mb_147($_mb_147($_mb_143("document"), "activeElement"), "tagName")])))))) {
          $_mb_144(event, "preventDefault", []);
          $_mb_355();
        } else {
          if ($_mb_146($_mb_155($_mb_161($_mb_147(event, "key"), $_mb_141("Escape"))))) {
            $_mb_332();
            $_mb_325();
          }
        }
      }
      return $_mb_148();
    })]);
    return $_mb_148();
  }
  function $_mb_362(_state) {
    let _tmp$2 = _state;
    _L: while (true) {
      const _state$2 = _tmp$2;
      switch (_state$2.$tag) {
        case 0: {
          return new $_mb_55(new $_mb_48($_mb_148()));
        }
        case 1: {
          const _$42$try$47$612 = _state$2;
          const _try_err = _$42$try$47$612._0;
          if (_try_err.$tag === 3) {
            return new $_mb_54(_try_err);
          } else {
            const error = $_mb_154("Error", [$_mb_141($_mb_128(_try_err))]);
            $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-loading]")]), "hidden", $_mb_155(true));
            $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-error]")]), "hidden", $_mb_155(false));
            $_mb_160($_mb_157($_mb_140, [$_mb_141("[data-error-message]")]), "textContent", $_mb_146($_mb_144($_mb_284($_mb_143("Error"), "prototype"), "isPrototypeOf", [error])) ? $_mb_147(error, "message") : $_mb_141("Unknown coursebook error."));
            _tmp$2 = new $_mb_113(undefined);
            continue _L;
          }
        }
        default: {
          $_mb_174.controller = $_mb_302($_mb_147($_mb_143("window"), "LunaLecture"), "createController", [$_mb_153(new $_mb_0([{ _0: "getLocale", _1: $_mb_141(() => $_mb_147($_mb_152, "locale")) }, { _0: "getPage", _1: $_mb_141(() => $_mb_147($_mb_147($_mb_152, "page"), "id")) }, { _0: "getIndexGroups", _1: $_mb_141(() => $_mb_147($_mb_302($_mb_147($_mb_144($_mb_147($_mb_147($_mb_152, "book"), "pages"), "find", [$_mb_141((page) => $_mb_155($_mb_161($_mb_147(page, "id"), $_mb_141("ai-course-map"))))]), "blocks"), "find", [$_mb_141((block) => $_mb_155($_mb_161($_mb_147(block, "kind"), $_mb_141("course-index"))))]), "groups")) }, { _0: "renderPage", _1: $_mb_141((page_id) => $_mb_338(page_id, $_mb_155(true))) }, { _0: "changeLocale", _1: $_mb_141((locale) => {
            const href = $_mb_147($_mb_147($_mb_143("window"), "location"), "href");
            $_mb_358(locale);
            $_mb_144($_mb_143("history"), "replaceState", [$_mb_153(new $_mb_0([], 0)), $_mb_141(""), href]);
            return $_mb_148();
          }) }], 5))]);
          $_mb_174.controller;
          let _err;
          _L$2: {
            _L$3: {
              const _bind$3 = $_mb_286($_mb_361);
              if (_bind$3.$tag === 1) {
                const _ok = _bind$3;
                _ok._0;
              } else {
                const _err$2 = _bind$3;
                _err = _err$2._0;
                break _L$3;
              }
              break _L$2;
            }
            _tmp$2 = new $_mb_114(_err);
            continue _L;
          }
          let _err$2;
          _L$3: {
            _L$4: {
              const _bind$3 = $_mb_286(() => $_mb_360($_mb_155(true)));
              if (_bind$3.$tag === 1) {
                const _ok = _bind$3;
                _ok._0;
              } else {
                const _err$3 = _bind$3;
                _err$2 = _err$3._0;
                break _L$4;
              }
              break _L$3;
            }
            _tmp$2 = new $_mb_114(_err$2);
            continue _L;
          }
          _tmp$2 = new $_mb_113(undefined);
          continue _L;
        }
      }
    }
  }
  function $_mb_363() {
    return $_mb_173($_mb_289((_cont, _err_cont) => {
      let _err;
      _L: {
        const _bind$3 = $_mb_287(() => $_mb_318(), (_cont_param) => {
          let _err$2;
          _L$2: {
            const _bind$4 = $_mb_362(new $_mb_115(_cont_param));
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
            const _bind$4 = $_mb_362(new $_mb_114(_cont_param));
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
          return $_mb_362(new $_mb_115(_payload));
        } else {
          return new $_mb_55($_mb_47);
        }
      }
      return $_mb_362(new $_mb_114(_err));
    }));
  }
  (() => {
    $_mb_363();
  })();
})();
