///|
pub fn[T] value(v : T) -> @js.Value {
  @js.Value::cast_from(v)
}

///|
pub fn get(target : @js.Value, key : String) -> @js.Value {
  target.get_with_string(key)
}

///|
pub fn text(target : @js.Value, key : String) -> String {
  target.get_with_string(key)
}

///|
pub fn flag(target : @js.Value, key : String) -> Bool {
  target.get_with_string(key)
}

///|
pub fn exists(v : @js.Value) -> Bool {
  !v.is_null() && !v.is_undefined()
}

///|
pub fn call(
  target : @js.Value,
  name : String,
  args : FixedArray[@js.Value],
) -> @js.Value {
  target.apply_with_string(name, args)
}

///|
pub fn invoke(
  target : @js.Value,
  name : String,
  args : FixedArray[@js.Value],
) -> Unit {
  call(target, name, args) |> ignore
}

///|
pub fn global(name : String) -> @js.Value {
  get(@js.globalThis, name)
}

///|
pub fn query(
  selector : String,
  parent~ : @js.Value = global("document"),
) -> @js.Value {
  call(parent, "querySelector", [value(selector)])
}

///|
pub fn list(
  selector : String,
  parent~ : @js.Value = global("document"),
) -> Array[@js.Value] {
  let elements = call(parent, "querySelectorAll", [value(selector)])
  Array::makei(elements.get_with_string("length"), i => {
    elements.get_with_index(i)
  })
}

///|
pub fn label(selector : String, content : String) -> Unit {
  query(selector).set_with_string("textContent", content)
}

///|
pub fn attr(target : @js.Value, key : String, content : String) -> Unit {
  invoke(target, "setAttribute", [value(key), value(content)])
}

///|
pub fn on(
  target : @js.Value,
  event : String,
  listener : (@js.Value) -> Unit,
  passive~ : Bool = false,
) -> Unit {
  let options = @js.Object::new()
  options["passive"] = passive
  invoke(target, "addEventListener", [
    value(event),
    value(listener),
    options.to_value(),
  ])
}

///|
/// Handle both a synchronous exception (for example missing clipboard access)
/// and a rejected browser promise.
pub fn request(
  start : () -> @js.Value,
  done : (@js.Value) -> Unit,
  failed : (@js.Value) -> Unit,
) -> Unit {
  let _ : @js.Value = @js.Error_::wrap(() => {
    call(call(start(), "then", [value(done)]), "catch", [value(failed)])
  }) catch {
    Error_(error) => return failed(error)
  }
}

///|
pub fn timer(ms : Int32, callback : () -> Unit) -> @js.Value {
  call(@js.globalThis, "setTimeout", [value(callback), value(ms)])
}

///|
pub fn clear(handle : @js.Value?) -> Unit {
  if handle is Some(id) {
    invoke(@js.globalThis, "clearTimeout", [id])
  }
}
