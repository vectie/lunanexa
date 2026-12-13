///|
pub fn record_timers(
  waits : Array[@js.Value],
  active : @js.Value,
  immediate : (Int32) -> Bool,
) -> Unit {
  let original = @web.global("setTimeout")
  let clear = @web.global("clearTimeout")
  fn schedule(callback : @js.Value, delay : Int32) -> @js.Value {
    waits.push(@web.value(delay))
    let handle : @js.Value = original.apply([
      callback,
      @web.value(if immediate(delay) { 0 } else { delay }),
    ])
    @web.invoke(active, "add", [handle])
    handle
  }
  fn cancel(timer : @js.Value) {
    @web.invoke(active, "delete", [timer])
    let _ : @js.Value = clear.apply([timer])
  }
  set("setTimeout", @web.value(schedule))
  set("clearTimeout", @web.value(cancel))
}

///|
pub fn session(token : String) -> String {
  @web.stringify(
    @web.obj({
      "session_token": @web.value(token),
      "csrf_token": @web.value("fixture"),
      "expires_unix_ms": @web.value((@web.now() + 60000L).to_string()),
    }),
  )
}

///|
pub fn draft_file(data : @js.Value, text : String, mode : String) -> @js.Value {
  let bytes = if mode == "utf8" {
    @web.create("Uint8Array", [@web.as_array([@web.value(255)])])
  } else {
    @web.call(@web.create("TextEncoder", []), "encode", [@web.value(text)])
  }
  let file = @web.create("File", [
    @web.as_array([bytes]),
    @web.value("../../never-a-filesystem-path.json"),
    @web.obj({ "type": @web.value("application/json") }),
  ])
  if mode == "oversized" {
    @web.invoke(@web.global("Object"), "defineProperty", [
      file,
      @web.value("size"),
      @web.obj({ "value": @web.value(16777217) }),
    ])
  }
  fn read() -> @js.Value {
    increment(data, "reads")
    if mode == "reject" {
      return reject("private raw error must not escape")
    }
    let buffer = @web.get(bytes, "buffer")
    if mode == "late" {
      fn executor(done : (@js.Value) -> Unit, _reject : @js.Value) {
        data.set_with_string("complete", () => done(buffer))
      }
      return @web.create("Promise", [@web.value(executor)])
    }
    resolve(buffer)
  }
  file.set_with_string("arrayBuffer", read)
  file
}

///|
pub fn increment(data : @js.Value, name : String) -> Unit {
  let previous : Int32 = data.get_with_string(name)
  data.set_with_string(name, previous + 1)
}
