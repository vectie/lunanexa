// Generated from docs-site/src/browser_setup by moon run docs-site/build.mbtx
(() => {
  var $_mb_0 = () => globalThis;
  var $_mb_1 = (obj, key) => obj[key];
  var $_mb_2 = (obj, key, value) => { obj[key] = value };
  var $_mb_3 = (self, key, args) => self[key](...args);
  var $_mb_4 = () => new Object();
  function $_mb_5(param0, param1) {
    this.buf = param0;
    this.len = param1;
  }
  var $_mb_6 = $_mb_0();
  function $_mb_7(self, key) {
    return $_mb_1(self, key);
  }
  function $_mb_8(self, key, value) {
    $_mb_2(self, key, value);
  }
  function $_mb_9(self, key, args) {
    return $_mb_3(self, key, args);
  }
  function $_mb_10(self, key, value) {
    $_mb_2(self, key, value);
  }
  function $_mb_11(target, key) {
    return $_mb_7(target, key);
  }
  function $_mb_12(target, name, args) {
    return $_mb_9(target, name, args);
  }
  function $_mb_13(target, name, args) {
    $_mb_12(target, name, args);
  }
  function $_mb_14(name) {
    return $_mb_11($_mb_6, name);
  }
  function $_mb_15(item) {
    return item;
  }
  function $_mb_16(item) {
    return item;
  }
  function $_mb_17(fields) {
    const result = $_mb_4();
    const _bind = fields.len;
    const _bind$2 = fields.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const _foreach_element = _bind$2[_];
        const _key = _foreach_element._0;
        const _value = _foreach_element._1;
        $_mb_10(result, _key, _value);
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return result;
  }
  (() => {
    const window = $_mb_14("window");
    const write = (value) => {
      $_mb_8(window, "copiedField", value);
      return $_mb_12($_mb_14("Promise"), "resolve", []);
    };
    $_mb_13($_mb_14("Object"), "defineProperty", [$_mb_14("navigator"), $_mb_15("clipboard"), $_mb_17(new $_mb_5([{ _0: "value", _1: $_mb_17(new $_mb_5([{ _0: "writeText", _1: $_mb_15(write) }], 1)) }], 1))]);
    $_mb_8(window, "print", $_mb_15(() => {
      $_mb_8(window, "__printCalled", $_mb_16(true));
    }));
  })();
})();
