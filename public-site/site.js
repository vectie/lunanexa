(() => {
  function _M0TPB13StringBuilder(param0) {
    this.val = param0;
  }
  class $PanicError extends Error {}
  function $panic(message) {
    throw new $PanicError(message);
  }
  function _M0TPC16string10StringView(param0, param1, param2) {
    this.str = param0;
    this.start = param1;
    this.end = param2;
  }
  var _M0FP319moonbit_2dcommunity7rabbita2js15get__globalThis = () => globalThis;
  var _M0MP319moonbit_2dcommunity7rabbita2js5Value8get__ffi = (obj, key) => obj[key];
  var _M0MP319moonbit_2dcommunity7rabbita2js5Value8set__ffi = (obj, key, value) => { obj[key] = value };
  var _M0MP319moonbit_2dcommunity7rabbita2js5Value10apply__ffi = (self, key, args) => self[key](...args);
  var _M0MP319moonbit_2dcommunity7rabbita2js6Object3new = () => new Object();
  var _M0MP319moonbit_2dcommunity7rabbita2js7Error__9wrap__ffi = (op, on_ok, on_error) => { try { on_ok(op()); } catch (e) { on_error(e); } };
  var _M0MP319moonbit_2dcommunity7rabbita2js5Value9undefined = () => undefined;
  function _M0TPB8MutLocalGRPB6ResultGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js7Error__EE(param0) {
    this.val = param0;
  }
  function _M0DTPB6ResultGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js7Error__E3Err(param0) {
    this._0 = param0;
  }
  _M0DTPB6ResultGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js7Error__E3Err.prototype.$tag = 0;
  function _M0DTPB6ResultGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js7Error__E2Ok(param0) {
    this._0 = param0;
  }
  _M0DTPB6ResultGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js7Error__E2Ok.prototype.$tag = 1;
  function _M0DTPC15error5Error54moonbit_2dcommunity_2frabbita_2fjs_2eError___2eError__(param0) {
    this._0 = param0;
  }
  _M0DTPC15error5Error54moonbit_2dcommunity_2frabbita_2fjs_2eError___2eError__.prototype.$tag = 0;
  function _M0DTPC16result6ResultGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js7Error__E3Err(param0) {
    this._0 = param0;
  }
  _M0DTPC16result6ResultGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js7Error__E3Err.prototype.$tag = 0;
  function _M0DTPC16result6ResultGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js7Error__E2Ok(param0) {
    this._0 = param0;
  }
  _M0DTPC16result6ResultGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js7Error__E2Ok.prototype.$tag = 1;
  var _M0MP319moonbit_2dcommunity7rabbita2js5Value8is__null = (n) => Object.is(n, null);
  var _M0MP319moonbit_2dcommunity7rabbita2js5Value13is__undefined = (n) => Object.is(n, undefined);
  function _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None() {}
  _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None.prototype.$tag = 0;
  var _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None__ = new _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None();
  function _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4Some(param0) {
    this._0 = param0;
  }
  _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4Some.prototype.$tag = 1;
  var _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger = { method_0: _M0IPB13StringBuilderPB6Logger13write__string, method_1: _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE, method_2: _M0IPB13StringBuilderPB6Logger11write__view, method_3: _M0IPB13StringBuilderPB6Logger11write__char, method_4: _M0IP016_24default__implPB6Logger28write__string__interpolationGRPB13StringBuilderE, method_5: _M0IP016_24default__implPB6Logger5writeGRPB13StringBuilderE };
  var _M0FP319moonbit_2dcommunity7rabbita2js10globalThis = _M0FP319moonbit_2dcommunity7rabbita2js15get__globalThis();
  function _M0MPB13StringBuilder13write__objectGsE(self, obj) {
    _M0IP016_24default__implPB4Show6outputGsE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
  }
  function _M0MPB13StringBuilder21StringBuilder_2einner(capacity) {
    return capacity >= 0 ? new _M0TPB13StringBuilder("") : $panic("capacity must be non-negative");
  }
  function _M0IPB13StringBuilderPB6Logger11write__char(self, ch) {
    self.val = `${self.val}${String.fromCodePoint(ch)}`;
  }
  function _M0IPB13StringBuilderPB6Logger13write__string(self, str) {
    self.val = `${self.val}${str}`;
  }
  function _M0IP016_24default__implPB6Logger28write__string__interpolationGRPB13StringBuilderE(self, show) {
    show.method_table.method_0(show.self, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
  }
  function _M0IP016_24default__implPB6Logger5writeGRPB13StringBuilderE(self, show) {
    show.method_table.method_0(show.self, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
  }
  function _M0MPC16string6String21clamped__view_2einner(self, start, end) {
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
    return lo >= hi ? new _M0TPC16string10StringView(self, lo, lo) : new _M0TPC16string10StringView(self, lo, hi);
  }
  function _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE(self, value, start, len) {
    _M0IPB13StringBuilderPB6Logger11write__view(self, _M0MPC16string6String21clamped__view_2einner(value, start, start + len | 0));
  }
  function _M0IP016_24default__implPB4Show6outputGsE(self, logger) {
    logger.method_table.method_0(logger.self, self);
  }
  function _M0MPC16string10StringView9to__owned(self) {
    return self.str.substring(self.start, self.end);
  }
  function _M0IPB13StringBuilderPB6Logger11write__view(self, str) {
    self.val = `${self.val}${_M0MPC16string10StringView9to__owned(str)}`;
  }
  function _M0MP319moonbit_2dcommunity7rabbita2js5Value4castGRP319moonbit_2dcommunity7rabbita2js5ValueE(self) {
    return self;
  }
  function _M0MP319moonbit_2dcommunity7rabbita2js5Value17get__with__stringGsE(self, key) {
    return _M0MP319moonbit_2dcommunity7rabbita2js5Value8get__ffi(self, key);
  }
  function _M0MP319moonbit_2dcommunity7rabbita2js5Value17get__with__stringGRP319moonbit_2dcommunity7rabbita2js5ValueE(self, key) {
    return _M0MP319moonbit_2dcommunity7rabbita2js5Value8get__ffi(self, key);
  }
  function _M0MP319moonbit_2dcommunity7rabbita2js5Value17set__with__stringGsE(self, key, value) {
    _M0MP319moonbit_2dcommunity7rabbita2js5Value8set__ffi(self, key, value);
  }
  function _M0MP319moonbit_2dcommunity7rabbita2js5Value19apply__with__stringGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js5ValueE(self, key, args) {
    return _M0MP319moonbit_2dcommunity7rabbita2js5Value10apply__ffi(self, key, args);
  }
  function _M0MP319moonbit_2dcommunity7rabbita2js7Error__12wrap_2einnerGRP319moonbit_2dcommunity7rabbita2js5ValueE(op, map_ok) {
    const res = new _M0TPB8MutLocalGRPB6ResultGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js7Error__EE(new _M0DTPB6ResultGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js7Error__E2Ok(_M0MP319moonbit_2dcommunity7rabbita2js5Value9undefined()));
    _M0MP319moonbit_2dcommunity7rabbita2js7Error__9wrap__ffi(op, (v) => {
      res.val = new _M0DTPB6ResultGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js7Error__E2Ok(v);
    }, (e) => {
      res.val = new _M0DTPB6ResultGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js7Error__E3Err(new _M0DTPC15error5Error54moonbit_2dcommunity_2frabbita_2fjs_2eError___2eError__(e));
    });
    const _bind = res.val;
    if (_bind.$tag === 1) {
      const _Ok = _bind;
      const _v = _Ok._0;
      return new _M0DTPC16result6ResultGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js7Error__E2Ok(map_ok(_v));
    } else {
      const _Err = _bind;
      const _e = _Err._0;
      return new _M0DTPC16result6ResultGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js7Error__E3Err(_e);
    }
  }
  function _M0MP319moonbit_2dcommunity7rabbita2js7Error__4wrapGRP319moonbit_2dcommunity7rabbita2js5ValueE(op, map_ok$46$opt) {
    let map_ok;
    if (map_ok$46$opt === undefined) {
      map_ok = _M0MP319moonbit_2dcommunity7rabbita2js5Value4castGRP319moonbit_2dcommunity7rabbita2js5ValueE;
    } else {
      const _Some = map_ok$46$opt;
      map_ok = _Some;
    }
    return _M0MP319moonbit_2dcommunity7rabbita2js7Error__12wrap_2einnerGRP319moonbit_2dcommunity7rabbita2js5ValueE(op, map_ok);
  }
  function _M0MP319moonbit_2dcommunity7rabbita2js6Object3setGsbE(self, key, value) {
    _M0MP319moonbit_2dcommunity7rabbita2js5Value8set__ffi(self, key, value);
  }
  function _M0FP46vectie8lunanexa2ui8web__api3get(target, key) {
    return _M0MP319moonbit_2dcommunity7rabbita2js5Value17get__with__stringGRP319moonbit_2dcommunity7rabbita2js5ValueE(target, key);
  }
  function _M0FP46vectie8lunanexa2ui8web__api4text(target, key) {
    return _M0MP319moonbit_2dcommunity7rabbita2js5Value17get__with__stringGsE(target, key);
  }
  function _M0FP46vectie8lunanexa2ui8web__api6exists(v) {
    return !_M0MP319moonbit_2dcommunity7rabbita2js5Value8is__null(v) && !_M0MP319moonbit_2dcommunity7rabbita2js5Value13is__undefined(v);
  }
  function _M0FP46vectie8lunanexa2ui8web__api4call(target, name, args) {
    return _M0MP319moonbit_2dcommunity7rabbita2js5Value19apply__with__stringGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js5ValueE(target, name, args);
  }
  function _M0FP46vectie8lunanexa2ui8web__api6invoke(target, name, args) {
    _M0FP46vectie8lunanexa2ui8web__api4call(target, name, args);
  }
  function _M0FP46vectie8lunanexa2ui8web__api6global(name) {
    return _M0FP46vectie8lunanexa2ui8web__api3get(_M0FP319moonbit_2dcommunity7rabbita2js10globalThis, name);
  }
  function _M0FP46vectie8lunanexa2ui8web__api10on_2einner(target, event, listener, passive) {
    const options = _M0MP319moonbit_2dcommunity7rabbita2js6Object3new();
    _M0MP319moonbit_2dcommunity7rabbita2js6Object3setGsbE(options, "passive", passive);
    _M0FP46vectie8lunanexa2ui8web__api6invoke(target, "addEventListener", [event, listener, options]);
  }
  function _M0FP46vectie8lunanexa2ui8web__api7request(start, done, failed) {
    let _try_err;
    _L: {
      _L$2: {
        const _bind = _M0MP319moonbit_2dcommunity7rabbita2js7Error__4wrapGRP319moonbit_2dcommunity7rabbita2js5ValueE(() => _M0FP46vectie8lunanexa2ui8web__api4call(_M0FP46vectie8lunanexa2ui8web__api4call(start(), "then", [done]), "catch", [failed]), undefined);
        if (_bind.$tag === 1) {
          const _ok = _bind;
          _ok._0;
        } else {
          const _err = _bind;
          _try_err = _err._0;
          break _L$2;
        }
        break _L;
      }
      const _Error_ = _try_err;
      const _error = _Error_._0;
      return failed(_error);
    }
  }
  function _M0FP46vectie8lunanexa3cmd15public__landing7element(name) {
    return _M0FP46vectie8lunanexa2ui8web__api4call(_M0FP46vectie8lunanexa2ui8web__api6global("document"), "getElementById", [name]);
  }
  function _M0FP46vectie8lunanexa3cmd15public__landing4copy(event) {
    const _tmp = _M0FP46vectie8lunanexa2ui8web__api3get(event, "target");
    const _p = "button[data-copy]";
    const button = _M0FP46vectie8lunanexa2ui8web__api4call(_tmp, "closest", [_p]);
    if (_M0FP46vectie8lunanexa2ui8web__api6exists(button)) {
      const target = _M0FP46vectie8lunanexa2ui8web__api4text(_M0FP46vectie8lunanexa2ui8web__api3get(button, "dataset"), "copy");
      const status = _M0FP46vectie8lunanexa3cmd15public__landing7element("api-copy-status");
      const base = _M0FP46vectie8lunanexa3cmd15public__landing7element("public-api-base");
      const model = _M0FP46vectie8lunanexa3cmd15public__landing7element("public-api-model");
      const key = _M0FP46vectie8lunanexa3cmd15public__landing7element("public-api-key");
      if (_M0FP46vectie8lunanexa2ui8web__api6exists(status) && (_M0FP46vectie8lunanexa2ui8web__api6exists(base) && (_M0FP46vectie8lunanexa2ui8web__api6exists(model) && _M0FP46vectie8lunanexa2ui8web__api6exists(key)))) {
        const all = target === "all";
        const field = all ? _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None__ : new _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4Some(_M0FP46vectie8lunanexa3cmd15public__landing7element(target));
        let content;
        if (field.$tag === 1) {
          const _Some = field;
          const _input = _Some._0;
          if (_M0FP46vectie8lunanexa2ui8web__api6exists(_input)) {
            content = _M0FP46vectie8lunanexa2ui8web__api4text(_input, "value");
          } else {
            return undefined;
          }
        } else {
          const api = _M0FP46vectie8lunanexa2ui8web__api4text(base, "value");
          const id = _M0FP46vectie8lunanexa2ui8web__api4text(model, "value");
          const token = _M0FP46vectie8lunanexa2ui8web__api4text(key, "value");
          const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
          const _p$2 = "API 协议: OpenAI Chat Completions\nBase URL: ";
          _string_builder.val = `${_string_builder.val}${_p$2}`;
          _M0MPB13StringBuilder13write__objectGsE(_string_builder, api);
          const _p$3 = "\nModel ID: ";
          _string_builder.val = `${_string_builder.val}${_p$3}`;
          _M0MPB13StringBuilder13write__objectGsE(_string_builder, id);
          const _p$4 = "\nAPI Key: ";
          _string_builder.val = `${_string_builder.val}${_p$4}`;
          _M0MPB13StringBuilder13write__objectGsE(_string_builder, token);
          const _p$5 = "\nmax_tokens: 16384";
          _string_builder.val = `${_string_builder.val}${_p$5}`;
          content = _string_builder.val;
        }
        _M0FP46vectie8lunanexa2ui8web__api7request(() => _M0FP46vectie8lunanexa2ui8web__api4call(_M0FP46vectie8lunanexa2ui8web__api3get(_M0FP46vectie8lunanexa2ui8web__api6global("navigator"), "clipboard"), "writeText", [content]), (_discard_) => {
          _M0MP319moonbit_2dcommunity7rabbita2js5Value17set__with__stringGsE(status, "textContent", all ? "全部配置已复制，可粘贴到你的客户端。" : "已复制。");
        }, (_discard_) => {
          if (field.$tag === 1) {
            const _Some = field;
            const _input = _Some._0;
            _M0FP46vectie8lunanexa2ui8web__api6invoke(_input, "focus", []);
            _M0FP46vectie8lunanexa2ui8web__api6invoke(_input, "select", []);
          }
          _M0MP319moonbit_2dcommunity7rabbita2js5Value17set__with__stringGsE(status, "textContent", "浏览器未允许自动复制，请选中配置后手动复制。");
        });
        return;
      } else {
        return;
      }
    } else {
      return;
    }
  }
  (() => {
    _M0FP46vectie8lunanexa2ui8web__api10on_2einner(_M0FP46vectie8lunanexa2ui8web__api6global("document"), "click", _M0FP46vectie8lunanexa3cmd15public__landing4copy, false);
  })();
})();
