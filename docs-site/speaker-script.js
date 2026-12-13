// Generated from docs-site/src/speaker by moon run docs-site/build.mbtx
(() => {
  var $_mb_0 = () => globalThis;
  var $_mb_1 = (obj, key) => obj[key];
  var $_mb_2 = (obj, key, value) => { obj[key] = value };
  var $_mb_3 = (self, key, args) => self[key](...args);
  var $_mb_4 = () => new Object();
  var $_mb_5 = (n) => Object.is(n, null);
  var $_mb_6 = (n) => Object.is(n, undefined);
  function $_mb_7() {}
  $_mb_7.prototype.$tag = 0;
  var $_mb_8 = new $_mb_7();
  function $_mb_9(param0) {
    this._0 = param0;
  }
  $_mb_9.prototype.$tag = 1;
  var $_mb_10 = $_mb_0();
  function $_mb_11(self, key) {
    return $_mb_1(self, key);
  }
  function $_mb_12(self, key, args) {
    return $_mb_3(self, key, args);
  }
  function $_mb_13(self, key, value) {
    $_mb_2(self, key, value);
  }
  function $_mb_14(target, key) {
    return $_mb_11(target, key);
  }
  function $_mb_15(v) {
    return !$_mb_5(v) && !$_mb_6(v);
  }
  function $_mb_16(target, name, args) {
    return $_mb_12(target, name, args);
  }
  function $_mb_17(target, name, args) {
    $_mb_16(target, name, args);
  }
  function $_mb_18(name) {
    return $_mb_14($_mb_10, name);
  }
  function $_mb_19(selector, parent) {
    return $_mb_16(parent, "querySelector", [selector]);
  }
  function $_mb_20(selector, parent$46$opt) {
    let parent;
    if (parent$46$opt.$tag === 1) {
      const _Some = parent$46$opt;
      parent = _Some._0;
    } else {
      parent = $_mb_18("document");
    }
    return $_mb_19(selector, parent);
  }
  function $_mb_21(target, event, listener, passive) {
    const options = $_mb_4();
    $_mb_13(options, "passive", passive);
    $_mb_17(target, "addEventListener", [event, listener, options]);
  }
  (() => {
    const button = $_mb_20("[data-print-script]", $_mb_8);
    if ($_mb_15(button)) {
      $_mb_21(button, "click", (_discard_) => {
        $_mb_17($_mb_18("window"), "print", []);
      }, false);
      return;
    } else {
      return;
    }
  })();
})();
