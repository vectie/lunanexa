///|
using @values {type V, v, obj}

///|
fn main {
  let window = @web.global("window")
  let write = (value : V) => {
    window.set_with_string("copiedField", value)
    @web.call(@web.global("Promise"), "resolve", [])
  }
  @web.invoke(@web.global("Object"), "defineProperty", [
    @web.global("navigator"),
    v("clipboard"),
    obj([("value", obj([("writeText", v(write))]))]),
  ])
  window.set_with_string(
    "print",
    v(() => window.set_with_string("__printCalled", v(true))),
  )
}
