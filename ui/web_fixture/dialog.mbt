///|
/// Simulate document mutations and dispatch through the real portal handlers.
pub fn dialog(install : () -> Unit, keyboard : Bool) -> String {
  let restore = save([
    "document", "MutationObserver", "__lunanexaDialogInteractions",
  ])
  defer restore()
  let handlers = @js.Object::new().to_value()
  let results : Array[@js.Value] = []
  let doc = @js.Object::new().to_value()
  let mut observer = @web.undef()
  let mut shown = true
  let mut modal = true
  let mut cancelled = 0
  let mut restored = 0
  let mut prevented = 0
  fn check(ok : Bool) {
    results.push(@web.value(ok))
  }
  fn focus(element : @js.Value) {
    doc.set_with_string("activeElement", element)
  }
  fn focused(element : @js.Value) -> Bool {
    @web.same(element, @web.get(doc, "activeElement"))
  }
  fn sync() {
    let _ : @js.Value = observer.apply(FixedArray::make(0, doc))
  }
  let trigger = @web.obj({ "isConnected": @web.value(true) })
  trigger.set_with_string("focus", () => {
    restored += 1
    focus(trigger)
  })
  let backdrop = @js.Object::new().to_value()
  fn button() -> @js.Value {
    let element = @web.obj({
      "disabled": @web.value(false),
      "tabIndex": @web.value(0),
      "getClientRects": @web.value(() => @web.as_array([backdrop])),
    })
    element.set_with_string("focus", () => focus(element))
    element
  }
  let first = button()
  let last = button()
  first.set_with_string("click", () => {
    cancelled += 1
    shown = false
    sync()
  })
  let selector = if keyboard {
    "#contract-confirmation-dismiss"
  } else {
    "#api-key-connection-dismiss"
  }
  let panel = @web.obj({
    "getAttribute": @web.value(() => {
      if modal {
        @web.value("true")
      } else {
        @web.undef()
      }
    }),
    "querySelector": @web.value((query : String) => {
      if query.contains(selector) {
        first
      } else {
        @web.undef()
      }
    }),
    "querySelectorAll": @web.value(() => @web.as_array([first, last])),
    "closest": @web.value(() => backdrop),
    "contains": @web.value((item : @js.Value) => {
      @web.same(item, first) || @web.same(item, last)
    }),
  })
  set("__lunanexaDialogInteractions", @web.value(false))
  focus(trigger)
  doc.set_with_string("documentElement", backdrop)
  doc.set_with_string("querySelectorAll", () => {
    if shown {
      @web.as_array([panel])
    } else {
      @web.as_array([])
    }
  })
  doc.set_with_string("addEventListener", (name : String, handler : @js.Value) => {
    handlers.set_with_string(name, handler)
  })
  set("document", doc)
  fn construct(_target : @js.Value, args : @js.Value) -> @js.Value {
    observer = @web.first(args)
    @web.obj({ "observe": @web.value(() => ()) })
  }
  set(
    "MutationObserver",
    @web.create("Proxy", [
      @web.global("Object"),
      @web.obj({ "construct": @web.value(construct) }),
    ]),
  )
  fn click(target : @js.Value) {
    @web.invoke(handlers, "click", [@web.obj({ "target": target })])
  }
  fn key(name : String, shift : Bool) {
    @web.invoke(handlers, "keydown", [
      @web.obj({
        "key": @web.value(name),
        "shiftKey": @web.value(shift),
        "preventDefault": @web.value(() => prevented += 1),
      }),
    ])
  }
  fn outside() {
    focus(trigger)
    @web.invoke(handlers, "focusin", [@web.obj({ "target": trigger })])
  }
  install()
  if keyboard {
    check(focused(first))
    key("Tab", true)
    check(focused(last) && prevented == 1)
    key("Tab", false)
    check(focused(first) && prevented == 2)
    outside()
    check(focused(first))
    click(last)
    check(cancelled == 0)
    key("Escape", false)
    check(cancelled == 1 && restored == 1 && prevented == 3)
    shown = true
    modal = false
    sync()
    outside()
    key("Tab", false)
    check(focused(trigger) && prevented == 3)
    first.set_with_string("disabled", true)
    key("Escape", false)
    check(cancelled == 1 && prevented == 3)
    first.set_with_string("disabled", false)
    click(backdrop)
    check(cancelled == 2 && restored == 2)
  } else {
    click(last)
    check(cancelled == 0)
    click(backdrop)
    check(cancelled == 1 && restored == 1)
    shown = true
    sync()
    key("Escape", false)
    check(cancelled == 2 && prevented == 1 && restored == 2)
    shown = true
    sync()
    first.set_with_string("disabled", true)
    click(backdrop)
    key("Escape", false)
    check(cancelled == 2)
  }
  @web.stringify(@web.as_array(results))
}
