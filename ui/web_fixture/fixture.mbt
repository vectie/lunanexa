///|
pub fn set(key : String, val : @js.Value) -> Unit {
  @web.invoke(@web.global("Object"), "defineProperty", [
    @js.globalThis,
    @web.value(key),
    @web.obj({
      "value": val,
      "writable": @web.value(true),
      "configurable": @web.value(true),
    }),
  ])
}

///|
pub fn remove(key : String) -> Unit {
  @web.invoke(@web.global("Reflect"), "deleteProperty", [
    @js.globalThis,
    @web.value(key),
  ])
}

///|
pub fn save(keys : Array[String]) -> () -> Unit {
  let object = @web.global("Object")
  let originals = keys.map(key => {
    @web.call(object, "getOwnPropertyDescriptor", [
      @js.globalThis,
      @web.value(key),
    ])
  })
  () => {
    for i, key in keys {
      if @web.exists(originals[i]) {
        @web.invoke(object, "defineProperty", [
          @js.globalThis,
          @web.value(key),
          originals[i],
        ])
      } else {
        remove(key)
      }
    }
  }
}

///|
pub fn reject(reason : String) -> @js.Value {
  @web.call(@web.global("Promise"), "reject", [@web.value(reason)])
}

///|
pub fn resolve(val : @js.Value) -> @js.Value {
  @web.call(@web.global("Promise"), "resolve", [val])
}

///|
pub fn wait_abort(signal : @js.Value) -> @js.Value {
  fn executor(_resolve : @js.Value, fail : (@js.Value) -> Unit) {
    fn abort_request() {
      fail(@web.value("fixture aborted"))
    }
    if @web.truth(@web.opt(signal, "aborted")) {
      abort_request()
    } else {
      @web.invoke(signal, "addEventListener", [
        @web.value("abort"),
        @web.value(abort_request),
        @web.obj({ "once": @web.value(true) }),
      ])
    }
  }
  @web.create("Promise", [@web.value(executor)])
}

///|
pub fn body(options : @js.Value) -> @js.Value {
  let raw = @web.field(options, "body")
  @web.parse(if raw == "" { "null" } else { raw })
}

///|
pub fn reply(status : Int32, text : String) -> @js.Value {
  @web.obj({
    "status": @web.value(status),
    "ok": @web.value(status >= 200 && status < 300),
    "text": @web.value(() => @web.value(text)),
  })
}

///|
pub fn meta(
  origin : String,
  key : String,
  content : String,
  check : () -> Bool,
) -> Bool {
  let restore = save(["document", "location"])
  defer restore()
  fn query(selector : String) -> @js.Value {
    if selector != "meta[name=\"" + key + "\"]" {
      return @web.undef()
    }
    @web.obj({
      "getAttribute": @web.value((name : String) => {
        if name == "content" {
          content
        } else {
          ""
        }
      }),
    })
  }
  set("location", @web.obj({ "origin": @web.value(origin) }))
  set("document", @web.obj({ "querySelector": @web.value(query) }))
  check()
}

///|
pub fn short_timer(ms : Int32) -> Unit {
  let previous = @web.global("setTimeout")
  fn timer(callback : @js.Value, delay : Int32) -> @js.Value {
    previous.apply([
      @web.value(callback),
      @web.value(if delay == ms { 0 } else { delay }),
    ])
  }
  set("setTimeout", @web.value(timer))
}

///|
pub fn requests(
  host : String,
  post_status : Int32,
  post_body : String,
  read_status : Int32,
  read_body : String,
  stall~ : Bool = false,
) -> (Bool) -> String {
  let restore = save(["fetch", "__lunanexaGetCache", "setTimeout"])
  if stall {
    short_timer(15000)
  }
  let calls : Array[@js.Value] = []
  let origin = "https://" + host
  if host is ("hosted-api-fixture.invalid" | "alert-action-fixture.invalid") {
    let cache = @js.Object::new().to_value()
    let hosted = host == "hosted-api-fixture.invalid"
    let path = if hosted {
      "/v1/operator/hosted-api/offers"
    } else {
      "/v1/notifications/operator"
    }
    let text = if hosted {
      "{\"offers\":[],\"configured_models\":[]}"
    } else {
      "[]"
    }
    cache.set_with_string(origin + path, resolve(@web.value(text)))
    set("__lunanexaGetCache", cache)
  }
  fn fetch(url : String, options : @js.Value) -> @js.Value {
    let target = @web.url(url)
    guard @web.field(target, "origin") == origin else {
      return reject("Unexpected API origin")
    }
    let path = @web.field(target, "pathname")
    let verb = @web.field(options, "method")
    let signal = @web.opt(options, "signal")
    let bounded = @web.exists(signal)
    let item = @web.obj({
      "path": @web.value(path),
      "method": @web.value(verb),
      "body": body(options),
    })
    if host == "organization-approval.invalid" {
      @web.invoke(@web.global("Reflect"), "deleteProperty", [
        item,
        @web.value("path"),
      ])
      item.set_with_string("url", url)
      item.set_with_string("bounded", bounded)
    } else if host == "hosted-api-fixture.invalid" {
      item.set_with_string("bounded", bounded)
    } else if host != "contract-approval.fixture.invalid" && !bounded {
      return reject("missing request deadline")
    }
    calls.push(item)
    let write = if host == "grant-fixture.invalid" {
      path != "/v1/operator/list-page"
    } else {
      verb == "POST"
    }
    let (status, content) = if write {
      (post_status, post_body)
    } else {
      (read_status, read_body)
    }
    if status == 0 && host != "organization-approval.invalid" {
      return reject("response lost")
    }
    let response = reply(status, content)
    if status == 0 {
      response.set_with_string("text", () => reject("body unavailable"))
    }
    if stall && write {
      response.set_with_string("text", () => wait_abort(signal))
    }
    response
  }
  set("fetch", @web.value(fetch))
  fn read(finished : Bool) -> String {
    if finished {
      restore()
    }
    @web.stringify(@web.as_array(calls))
  }
  read
}
