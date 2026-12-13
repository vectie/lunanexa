///|
pub fn undef() -> @js.Value {
  global("undefined")
}

///|
pub fn opt(target : @js.Value, key : String) -> @js.Value {
  if exists(target) {
    get(target, key)
  } else {
    undef()
  }
}

///|
pub fn string_or(val : @js.Value, fallback~ : String = "") -> String {
  if val.is_string() {
    val.cast()
  } else {
    fallback
  }
}

///|
pub fn field(target : @js.Value, key : String) -> String {
  string_or(opt(target, key))
}

///|
pub fn truth(val : @js.Value) -> Bool {
  global("Boolean").apply([val])
}

///|
pub fn obj(items : Map[String, @js.Value]) -> @js.Value {
  @js.Object::from_iter2(items.iter2()).to_value()
}

///|
pub fn create(name : String, args : FixedArray[@js.Value]) -> @js.Value {
  global(name).new(args)
}

///|
pub fn attempt(op : () -> @js.Value) -> @js.Value {
  @js.Error_::wrap(op) catch {
    _ => undef()
  }
}

///|
pub fn checked(op : () -> @js.Value) -> @js.Value raise {
  @js.Error_::wrap(op)
}

///|
pub fn promise(work : async () -> @js.Value) -> @js.Promise[@js.Value] {
  @js.Promise::from_async(work)
}

///|
pub async fn wait(op : () -> @js.Value) -> @js.Value {
  let pending : @js.Promise[@js.Value] = call(global("Promise"), "resolve", [
    checked(op),
  ]).cast()
  pending.wait()
}

///|
pub async fn run(
  target : @js.Value,
  name : String,
  args : FixedArray[@js.Value],
) -> @js.Value {
  wait(() => call(target, name, args))
}

///|
pub fn location(key : String) -> String {
  field(global("location"), key)
}

///|
pub fn endpoint(site : String) -> String {
  let override_url = string_or(global("LUNANEXA_API_ENDPOINT"))
  if override_url != "" {
    return override_url
  }
  location("origin") +
  (if location("pathname").has_prefix(site + "/") { site } else { "" })
}

///|
pub fn url(raw : String) -> @js.Value {
  attempt(() => create("URL", [value(raw)]))
}

///|
pub fn param(url : @js.Value, name : String, unique~ : Bool = false) -> String {
  guard exists(url) else { return "" }
  let params = get(url, "searchParams")
  if unique {
    let items = call(params, "getAll", [value(name)])
    if items.get_with_string("length") != 1 {
      return ""
    }
  }
  string_or(call(params, "get", [value(name)]))
}

///|
pub fn trial() -> String {
  let params = create("URLSearchParams", [value(location("search"))])
  string_or(call(params, "get", [value("trial")]))
}

///|
pub fn encode(text : String) -> String {
  global("encodeURIComponent").apply([text])
}

///|
pub fn meta(name : String) -> String {
  let result = attempt(() => {
    call(query("meta[name=\"" + name + "\"]"), "getAttribute", [
      value("content"),
    ])
  })
  string_or(result)
}

///|
pub fn preference(name : String, fallback~ : String = "") -> String {
  let stored = string_or(
    attempt(() => call(global("localStorage"), "getItem", [value(name)])),
  )
  if stored == "" {
    fallback
  } else {
    stored
  }
}

///|
pub fn persist(name : String, content : String) -> Unit {
  attempt(() => {
    call(global("localStorage"), "setItem", [value(name), value(content)])
  })
  |> ignore
}

///|
pub fn document_locale(tag : String, title : String) -> Unit {
  attempt(() => {
    let doc = global("document")
    let root = opt(doc, "documentElement")
    if exists(root) {
      root.set_with_string("lang", tag)
    }
    if exists(doc) {
      doc.set_with_string("title", title)
    }
    undef()
  })
  |> ignore
}

///|
pub fn now() -> Int64 {
  let number : Double = call(global("Date"), "now", []).cast()
  number.to_int64()
}

///|
pub fn delay(ms : Int32, clock~ : Bool = false) -> @js.Promise[@js.Value] {
  fn executor(resolve : (@js.Value) -> Unit, _reject : @js.Value) {
    timer(ms, () => resolve(if clock { value(now()) } else { undef() }))
    |> ignore
  }
  create("Promise", [value(executor)]).cast()
}

///|
pub fn lease_clock(expires : Int64) -> @js.Promise[@js.Value] {
  let current = now()
  delay(
    if expires <= current {
      0
    } else {
      Int64::min(expires - current, 60000L).to_int()
    },
    clock=true,
  )
}

///|
pub fn identifier(prefix : String) -> String {
  let data = create("Uint8Array", [value(16)])
  let random = attempt(() => call(global("crypto"), "getRandomValues", [data]))
  let digits = "0123456789abcdef"
  let result = StringBuilder()
  result.write_string(prefix)
  for i in 0..<16 {
    if i is (0 | 4 | 6 | 8 | 10) {
      result.write_char('-')
    }
    let raw : Int32 = if exists(random) {
      data.get_with_index(i)
    } else {
      let sample : Double = call(global("Math"), "random", []).cast()
      (sample * 256).to_int()
    }
    let octet = match i {
      6 => (raw & 15) | 64
      8 => (raw & 63) | 128
      _ => raw
    }
    let high = octet >> 4
    let low = octet & 15
    result.write_string(digits[high:high + 1].to_owned())
    result.write_string(digits[low:low + 1].to_owned())
  }
  result.to_string()
}

///|
pub fn same(a : @js.Value, b : @js.Value) -> Bool {
  call(global("Object"), "is", [a, b]).cast()
}

///|
pub fn stringify(val : @js.Value) -> String {
  call(global("JSON"), "stringify", [val]).cast()
}

///|
pub fn parse(text : String) -> @js.Value {
  attempt(() => call(global("JSON"), "parse", [value(text)]))
}

///|
pub fn controller() -> @js.Value {
  create("AbortController", [])
}

///|
pub fn deadline(controller : @js.Value, timeout : Int32) -> @js.Value {
  timer(timeout, () => invoke(controller, "abort", []))
}

///|
pub fn aborted(controller : @js.Value) -> Bool {
  flag(get(controller, "signal"), "aborted")
}

///|
pub fn status(response : @js.Value) -> Int32 {
  let code = opt(response, "status")
  if code.is_number() {
    code.cast()
  } else {
    0
  }
}

///|
pub fn request_options(
  verb : String,
  headers : @js.Value,
  controller? : @js.Value,
  body? : @js.Value,
) -> @js.Value {
  let options = obj({
    "method": value(verb),
    "headers": headers,
    "credentials": value("same-origin"),
    "cache": value("no-store"),
    "redirect": value("error"),
  })
  if controller is Some(control) {
    options.set_with_string("signal", get(control, "signal"))
  }
  if body is Some(payload) {
    options.set_with_string("body", payload)
  }
  options
}

///|
pub async fn fetch(path : String, options : @js.Value) -> @js.Value {
  run(@js.globalThis, "fetch", [value(path), options])
}

///|
pub async fn read_text(response : @js.Value) -> String {
  run(response, "text", []).cast()
}
