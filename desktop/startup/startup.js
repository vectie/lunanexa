(() => {
  function _M0TPC16string10StringView(param0, param1, param2) {
    this.str = param0;
    this.start = param1;
    this.end = param2;
  }
  var _M0FP319moonbit_2dcommunity7rabbita2js15get__globalThis = () => globalThis;
  var _M0MP319moonbit_2dcommunity7rabbita2js5Value8get__ffi = (obj, key) => obj[key];
  var _M0MP319moonbit_2dcommunity7rabbita2js5Value8set__ffi = (obj, key, value) => { obj[key] = value };
  var _M0MP319moonbit_2dcommunity7rabbita2js5Value10apply__ffi = (self, key, args) => self[key](...args);
  var _M0MP319moonbit_2dcommunity7rabbita2js5Value14new__self__ffi = (self, args) => new self(...args);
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
  var _M0MP319moonbit_2dcommunity7rabbita2js5Value10is__string = (n) => Object.is(typeof n, "string");
  var _M0MP319moonbit_2dcommunity7rabbita2js5Value10is__object = (n) => Object.is(typeof n, "object");
  function _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None() {}
  _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None.prototype.$tag = 0;
  var _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None__ = new _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None();
  function _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4Some(param0) {
    this._0 = param0;
  }
  _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4Some.prototype.$tag = 1;
  function $make_array_len_and_init(a, b) {
    const arr = new Array(a);
    arr.fill(b);
    return arr;
  }
  function _M0TPB8MutLocalGORP319moonbit_2dcommunity7rabbita2js5ValueE(param0) {
    this.val = param0;
  }
  function _M0TPB8MutLocalGiE(param0) {
    this.val = param0;
  }
  var _M0FP319moonbit_2dcommunity7rabbita2js10globalThis = _M0FP319moonbit_2dcommunity7rabbita2js15get__globalThis();
  var _M0FP46vectie8lunanexa3cmd16desktop__startup7_2amainN6recordS122 = new _M0TPC16string10StringView("https://", 0, 8);
  function _M0MPC16string6String20unsafe__range__equal(self, start, other, other_start, len) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        if (self.charCodeAt(start + i | 0) === other.charCodeAt(other_start + i | 0)) {
        } else {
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
  function _M0MPC16string10StringView11has__prefix(self, str) {
    const str_len = str.end - str.start | 0;
    return str_len <= (self.end - self.start | 0) ? (str_len === 0 || self.str.charCodeAt(self.start) === str.str.charCodeAt(str.start) ? _M0MPC16string6String20unsafe__range__equal(self.str, self.start, str.str, str.start, str_len) : false) : false;
  }
  function _M0MPC16string6String11has__prefix(self, str) {
    return _M0MPC16string10StringView11has__prefix(new _M0TPC16string10StringView(self, 0, self.length), str);
  }
  function _M0MP319moonbit_2dcommunity7rabbita2js5Value4castGRP319moonbit_2dcommunity7rabbita2js5ValueE(self) {
    return self;
  }
  function _M0MP319moonbit_2dcommunity7rabbita2js5Value17get__with__stringGsE(self, key) {
    return _M0MP319moonbit_2dcommunity7rabbita2js5Value8get__ffi(self, key);
  }
  function _M0MP319moonbit_2dcommunity7rabbita2js5Value17get__with__stringGiE(self, key) {
    return _M0MP319moonbit_2dcommunity7rabbita2js5Value8get__ffi(self, key);
  }
  function _M0MP319moonbit_2dcommunity7rabbita2js5Value17get__with__stringGRP319moonbit_2dcommunity7rabbita2js5ValueE(self, key) {
    return _M0MP319moonbit_2dcommunity7rabbita2js5Value8get__ffi(self, key);
  }
  function _M0MP319moonbit_2dcommunity7rabbita2js5Value17set__with__stringGsE(self, key, value) {
    _M0MP319moonbit_2dcommunity7rabbita2js5Value8set__ffi(self, key, value);
  }
  function _M0MP319moonbit_2dcommunity7rabbita2js5Value17set__with__stringGbE(self, key, value) {
    _M0MP319moonbit_2dcommunity7rabbita2js5Value8set__ffi(self, key, value);
  }
  function _M0MP319moonbit_2dcommunity7rabbita2js5Value19apply__with__stringGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js5ValueE(self, key, args) {
    return _M0MP319moonbit_2dcommunity7rabbita2js5Value10apply__ffi(self, key, args);
  }
  function _M0MP319moonbit_2dcommunity7rabbita2js5Value3newGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js5ValueE(self, args) {
    return _M0MP319moonbit_2dcommunity7rabbita2js5Value14new__self__ffi(self, args);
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
  function _M0MP319moonbit_2dcommunity7rabbita2js6Object3setGssE(self, key, value) {
    _M0MP319moonbit_2dcommunity7rabbita2js5Value8set__ffi(self, key, value);
  }
  function _M0MP319moonbit_2dcommunity7rabbita2js6Object3setGsbE(self, key, value) {
    _M0MP319moonbit_2dcommunity7rabbita2js5Value8set__ffi(self, key, value);
  }
  function _M0MP319moonbit_2dcommunity7rabbita2js6Object3setGsRP319moonbit_2dcommunity7rabbita2js5ValueE(self, key, value) {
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
  function _M0FP46vectie8lunanexa2ui8web__api13query_2einner(selector, parent) {
    return _M0FP46vectie8lunanexa2ui8web__api4call(parent, "querySelector", [selector]);
  }
  function _M0FP46vectie8lunanexa2ui8web__api5query(selector, parent$46$opt) {
    let parent;
    if (parent$46$opt.$tag === 1) {
      const _Some = parent$46$opt;
      parent = _Some._0;
    } else {
      parent = _M0FP46vectie8lunanexa2ui8web__api6global("document");
    }
    return _M0FP46vectie8lunanexa2ui8web__api13query_2einner(selector, parent);
  }
  function _M0FP46vectie8lunanexa2ui8web__api5label(selector, content) {
    _M0MP319moonbit_2dcommunity7rabbita2js5Value17set__with__stringGsE(_M0FP46vectie8lunanexa2ui8web__api5query(selector, _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None__), "textContent", content);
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
  function _M0FP46vectie8lunanexa2ui8web__api5timer(ms, callback) {
    return _M0FP46vectie8lunanexa2ui8web__api4call(_M0FP319moonbit_2dcommunity7rabbita2js10globalThis, "setTimeout", [callback, ms]);
  }
  function _M0FP46vectie8lunanexa2ui8web__api5clear(handle) {
    if (handle.$tag === 1) {
      const _Some = handle;
      const _id = _Some._0;
      _M0FP46vectie8lunanexa2ui8web__api6invoke(_M0FP319moonbit_2dcommunity7rabbita2js10globalThis, "clearTimeout", [_id]);
      return;
    } else {
      return;
    }
  }
  function _M0FP46vectie8lunanexa3cmd16desktop__startup15release__config() {
    const tag = _M0FP46vectie8lunanexa2ui8web__api5query("meta[name=lunanexa-config]", _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None__);
    if (_M0FP46vectie8lunanexa2ui8web__api6exists(tag)) {
      let config;
      let _try_err;
      _L: {
        _L$2: {
          const _bind = _M0MP319moonbit_2dcommunity7rabbita2js7Error__4wrapGRP319moonbit_2dcommunity7rabbita2js5ValueE(() => {
            const ascii = _M0FP46vectie8lunanexa2ui8web__api4call(_M0FP319moonbit_2dcommunity7rabbita2js10globalThis, "atob", [_M0FP46vectie8lunanexa2ui8web__api3get(tag, "content")]);
            return _M0FP46vectie8lunanexa2ui8web__api4call(_M0FP46vectie8lunanexa2ui8web__api6global("JSON"), "parse", [ascii]);
          }, undefined);
          if (_bind.$tag === 1) {
            const _ok = _bind;
            config = _ok._0;
          } else {
            const _err = _bind;
            _try_err = _err._0;
            break _L$2;
          }
          break _L;
        }
        return _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None__;
      }
      if (_M0FP46vectie8lunanexa2ui8web__api6exists(config) && _M0MP319moonbit_2dcommunity7rabbita2js5Value10is__object(config)) {
        let _bind_buf = ["targetUrl", "managementOrigin"];
        let _bind_len = 2;
        const _bind = _bind_len;
        const _bind$2 = _bind_buf;
        let _tmp = 0;
        while (true) {
          const _ = _tmp;
          if (_ < _bind) {
            const name = _bind$2[_];
            const value = _M0FP46vectie8lunanexa2ui8web__api3get(config, name);
            let _tmp$2;
            if (_M0MP319moonbit_2dcommunity7rabbita2js5Value10is__string(value)) {
              const _p = _M0FP46vectie8lunanexa2ui8web__api4text(config, name);
              const _p$2 = "";
              _tmp$2 = !(_p === _p$2);
            } else {
              _tmp$2 = false;
            }
            if (_tmp$2) {
            } else {
              return _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None__;
            }
            _tmp = _ + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        const timeout = _M0FP46vectie8lunanexa2ui8web__api3get(config, "probeTimeoutMs");
        const integer = _M0FP46vectie8lunanexa2ui8web__api4call(_M0FP46vectie8lunanexa2ui8web__api6global("Number"), "isInteger", [timeout]);
        if (integer) {
          const ms = timeout;
          return ms >= 1000 && ms <= 30000 ? new _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4Some(config) : _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None__;
        } else {
          return _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None__;
        }
      } else {
        return _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None__;
      }
    } else {
      return _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None__;
    }
  }
  function _M0FP46vectie8lunanexa3cmd16desktop__startup5state(error, eyebrow, title, message, detail) {
    const retry = _M0FP46vectie8lunanexa2ui8web__api5query("#retry-button", _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None__);
    const _tmp = _M0FP46vectie8lunanexa2ui8web__api3get(_M0FP46vectie8lunanexa2ui8web__api5query(".startup-card", _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None__), "classList");
    const _tmp$2 = error ? "add" : "remove";
    const _p = "is-error";
    _M0FP46vectie8lunanexa2ui8web__api6invoke(_tmp, _tmp$2, [_p]);
    _M0FP46vectie8lunanexa2ui8web__api5label("#status-eyebrow", eyebrow);
    _M0FP46vectie8lunanexa2ui8web__api5label("#startup-title", title);
    _M0FP46vectie8lunanexa2ui8web__api5label("#status-message", message);
    _M0FP46vectie8lunanexa2ui8web__api5label("#attempt-state", detail);
    _M0MP319moonbit_2dcommunity7rabbita2js5Value17set__with__stringGbE(retry, "hidden", !error);
    _M0MP319moonbit_2dcommunity7rabbita2js5Value17set__with__stringGbE(retry, "disabled", !error);
    _M0MP319moonbit_2dcommunity7rabbita2js5Value17set__with__stringGbE(_M0FP46vectie8lunanexa2ui8web__api5query("#diagnostics", _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None__), "hidden", !error);
    if (error) {
      _M0FP46vectie8lunanexa2ui8web__api6invoke(retry, "focus", []);
      return;
    } else {
      return;
    }
  }
  function _M0FP46vectie8lunanexa3cmd16desktop__startup11unavailable(detail) {
    _M0FP46vectie8lunanexa3cmd16desktop__startup5state(true, "CONNECTION UNAVAILABLE", "Management node could not be reached", "LunaNexa stayed on this safe startup screen. Check the management service and network, then retry.", detail);
  }
  function _M0FP46vectie8lunanexa3cmd16desktop__startup7_2amainN7connectS121(_env) {
    const config = _env._2;
    const current = _env._1;
    const serial = _env._0;
    if (config.$tag === 1) {
      const _Some = config;
      const _settings = _Some._0;
      serial.val = serial.val + 1 | 0;
      const this_attempt = serial.val;
      const _bind = current.val;
      if (_bind.$tag === 1) {
        const _Some$2 = _bind;
        const _active = _Some$2._0;
        _M0FP46vectie8lunanexa2ui8web__api6invoke(_active, "abort", []);
      }
      const controller = _M0MP319moonbit_2dcommunity7rabbita2js5Value3newGRP319moonbit_2dcommunity7rabbita2js5ValueRP319moonbit_2dcommunity7rabbita2js5ValueE(_M0FP46vectie8lunanexa2ui8web__api6global("AbortController"), $make_array_len_and_init(0, _settings));
      current.val = new _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4Some(controller);
      _M0FP46vectie8lunanexa3cmd16desktop__startup5state(false, "MANAGEMENT CONNECTION", "Connecting to LunaNexa", "Checking the configured management node before opening the app.", "Checking…");
      const timer = _M0FP46vectie8lunanexa2ui8web__api5timer(_M0MP319moonbit_2dcommunity7rabbita2js5Value17get__with__stringGiE(_settings, "probeTimeoutMs"), () => {
        _M0FP46vectie8lunanexa2ui8web__api6invoke(controller, "abort", []);
      });
      const options = _M0MP319moonbit_2dcommunity7rabbita2js6Object3new();
      _M0MP319moonbit_2dcommunity7rabbita2js6Object3setGssE(options, "method", "GET");
      _M0MP319moonbit_2dcommunity7rabbita2js6Object3setGssE(options, "mode", "no-cors");
      _M0MP319moonbit_2dcommunity7rabbita2js6Object3setGssE(options, "credentials", "include");
      _M0MP319moonbit_2dcommunity7rabbita2js6Object3setGssE(options, "cache", "no-store");
      _M0MP319moonbit_2dcommunity7rabbita2js6Object3setGssE(options, "redirect", "follow");
      _M0MP319moonbit_2dcommunity7rabbita2js6Object3setGsRP319moonbit_2dcommunity7rabbita2js5ValueE(options, "signal", _M0FP46vectie8lunanexa2ui8web__api3get(controller, "signal"));
      const destination = _M0FP46vectie8lunanexa2ui8web__api3get(_settings, "targetUrl");
      _M0FP46vectie8lunanexa2ui8web__api7request(() => _M0FP46vectie8lunanexa2ui8web__api4call(_M0FP319moonbit_2dcommunity7rabbita2js10globalThis, "fetch", [destination, options]), (_discard_) => {
        _M0FP46vectie8lunanexa2ui8web__api5clear(new _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4Some(timer));
        if (serial.val === this_attempt) {
          _M0FP46vectie8lunanexa2ui8web__api5label("#attempt-state", "Connected · opening app");
          _M0FP46vectie8lunanexa2ui8web__api6invoke(_M0FP46vectie8lunanexa2ui8web__api6global("location"), "replace", [destination]);
          return;
        } else {
          return;
        }
      }, (error) => {
        _M0FP46vectie8lunanexa2ui8web__api5clear(new _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4Some(timer));
        if (serial.val === this_attempt) {
          _M0FP46vectie8lunanexa3cmd16desktop__startup11unavailable(_M0FP46vectie8lunanexa2ui8web__api6exists(error) && _M0FP46vectie8lunanexa2ui8web__api4text(error, "name") === "AbortError" ? "Connection timed out" : "Connection failed");
          return;
        } else {
          return;
        }
      });
      return;
    } else {
      _M0FP46vectie8lunanexa3cmd16desktop__startup11unavailable("Invalid desktop release configuration");
      return;
    }
  }
  (() => {
    const config = _M0FP46vectie8lunanexa3cmd16desktop__startup15release__config();
    if (config.$tag === 0) {
      _M0FP46vectie8lunanexa2ui8web__api5label("#management-origin", "Invalid release configuration");
      _M0FP46vectie8lunanexa2ui8web__api5label("#application-route", "—");
      _M0FP46vectie8lunanexa2ui8web__api5label("#required-transport", "HTTPS in production");
    } else {
      const _Some = config;
      const _settings = _Some._0;
      _M0MP319moonbit_2dcommunity7rabbita2js5Value17set__with__stringGsE(_M0FP46vectie8lunanexa2ui8web__api6global("document"), "title", _M0FP46vectie8lunanexa2ui8web__api4text(_settings, "productName"));
      _M0FP46vectie8lunanexa2ui8web__api5label("#product-edition", _M0FP46vectie8lunanexa2ui8web__api4text(_settings, "edition"));
      const origin = _M0FP46vectie8lunanexa2ui8web__api4text(_settings, "managementOrigin");
      _M0FP46vectie8lunanexa2ui8web__api5label("#management-origin", origin);
      _M0FP46vectie8lunanexa2ui8web__api5label("#application-route", _M0FP46vectie8lunanexa2ui8web__api4text(_settings, "applicationRoute"));
      _M0FP46vectie8lunanexa2ui8web__api5label("#required-transport", _M0MPC16string6String11has__prefix(origin, _M0FP46vectie8lunanexa3cmd16desktop__startup7_2amainN6recordS122) ? "HTTPS" : "Loopback HTTP · development only");
    }
    const current = new _M0TPB8MutLocalGORP319moonbit_2dcommunity7rabbita2js5ValueE(_M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None__);
    const serial = new _M0TPB8MutLocalGiE(0);
    const _env = { _0: serial, _1: current, _2: config };
    _M0FP46vectie8lunanexa2ui8web__api10on_2einner(_M0FP46vectie8lunanexa2ui8web__api5query("#retry-button", _M0DTPC16option6OptionGRP319moonbit_2dcommunity7rabbita2js5ValueE4None__), "click", (_discard_) => {
      _M0FP46vectie8lunanexa3cmd16desktop__startup7_2amainN7connectS121(_env);
    }, false);
    _M0FP46vectie8lunanexa3cmd16desktop__startup7_2amainN7connectS121(_env);
  })();
})();
