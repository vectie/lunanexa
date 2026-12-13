///|
/// Only these messages are safe to show. Host exceptions are untrusted.
priv suberror ClientError {
  ClientError(String)
}

///|
impl Show for ClientError with fn output(self, logger) {
  let ClientError(message) = self
  logger.write_string(message)
}

///|
fn[T] v(x : T) -> @js.Value {
  @web.value(x)
}

///|
fn global(name : String) -> @js.Value {
  @web.global(name)
}

///|
fn exists(val : @js.Value) -> Bool {
  @web.exists(val)
}

///|
fn undef() -> @js.Value {
  global("undefined")
}

///|
fn nil() -> @js.Value {
  call(global("JSON"), "parse", [v("null")])
}

///|
fn obj(entries : Map[String, @js.Value]) -> @js.Value {
  @js.Object::from_iter2(entries.iter2()).to_value()
}

///|
fn arr(items : Array[@js.Value]) -> @js.Value {
  let array = @js.JsArray::new()
  for item in items {
    array.push(item)
  }
  v(array)
}

///|
fn array(val : @js.Value) -> Array[@js.Value] {
  if is_array(val) {
    Array::makei(val.get_with_string("length"), i => val.get_with_index(i))
  } else {
    []
  }
}

///|
fn is_array(val : @js.Value) -> Bool {
  call(global("Array"), "isArray", [val]).cast()
}

///|
fn g(target : @js.Value, key : String) -> @js.Value {
  if exists(target) {
    @web.get(target, key)
  } else {
    undef()
  }
}

///|
fn str(val : @js.Value, default~ : String = "") -> String {
  if val.is_string() {
    val.cast()
  } else {
    default
  }
}

///|
fn s(target : @js.Value, key : String) -> String {
  str(g(target, key))
}

///|
fn flag(target : @js.Value, key : String) -> Bool {
  let x = g(target, key)
  x.is_bool() && x.cast()
}

///|
fn n(val : @js.Value) -> Double {
  if val.is_number() {
    val.cast()
  } else {
    -1.0
  }
}

///|
fn positive_int(val : @js.Value, fallback : Int32) -> Int32 {
  if int(val) && n(val) > 0 && n(val) <= 2147483647 {
    val.cast()
  } else {
    fallback
  }
}

///|
fn int(val : @js.Value) -> Bool {
  call(global("Number"), "isSafeInteger", [val]).cast()
}

///|
fn call(
  target : @js.Value,
  host_call : String,
  args : FixedArray[@js.Value],
) -> @js.Value {
  @web.call(target, host_call, args)
}

///|
fn invoke(
  target : @js.Value,
  host_call : String,
  args : FixedArray[@js.Value],
) -> Unit {
  @web.invoke(target, host_call, args)
}

///|
fn apply(callback : @js.Value, args : FixedArray[@js.Value]) -> @js.Value {
  callback.apply(args)
}

///|
fn create(name : String, args : FixedArray[@js.Value]) -> @js.Value {
  global(name).new(args)
}

///|
fn checked(op : () -> @js.Value) -> @js.Value raise {
  @js.Error_::wrap(op)
}

///|
fn promise(work : async () -> @js.Value) -> @js.Value {
  v(@js_async.Promise::from_async(work))
}

///|
async fn wait(op : () -> @js.Value) -> @js.Value {
  let result : @js_async.Promise[@js.Value] = call(
    global("Promise"),
    "resolve",
    [checked(op)],
  ).cast()
  result.wait()
}

///|
async fn host_call(
  target : @js.Value,
  key : String,
  args : FixedArray[@js.Value],
) -> @js.Value {
  wait(() => call(target, key, args))
}

///|
fn json(val : @js.Value, pretty~ : Bool = false) -> String {
  str(
    call(
      global("JSON"),
      "stringify",
      if pretty {
        [val, nil(), v(2)]
      } else {
        [val]
      },
    ),
  )
}

///|
fn parse(content : String) -> @js.Value raise {
  checked(() => call(global("JSON"), "parse", [v(content)]))
}

///|
fn bytes(text : String) -> Int32 {
  call(global("Buffer"), "byteLength", [v(text), v("utf8")]).cast()
}

///|
fn same(a : @js.Value, b : @js.Value) -> Bool {
  call(global("Object"), "is", [a, b]).cast()
}

///|
fn merge(target : @js.Value, source : @js.Value) -> @js.Value {
  call(global("Object"), "assign", [
    @js.Object::new().to_value(),
    target,
    source,
  ])
}
