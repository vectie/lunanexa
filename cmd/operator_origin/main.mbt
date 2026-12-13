///|
/// Only opt in on the exact reviewed origin. Installation can happen before
/// WebKit creates the document head, so retry once it appears.
fn main {
  let origin = @web.text(@web.global("location"), "origin")
  if origin == "__OPERATOR_ORIGIN__" {
    let doc = @web.global("document")
    fn install() -> Bool {
      let head = @web.get(doc, "head")
      guard @web.exists(head) else { return false }
      let meta = @web.call(doc, "createElement", [@web.value("meta")])
      meta.set_with_string("name", "lunanexa-public-http-origin")
      meta.set_with_string("content", origin)
      @web.invoke(head, "prepend", [meta])
      true
    }
    if !install() {
      fn update(_records : @js.Value, observer : @js.Value) {
        if install() {
          @web.invoke(observer, "disconnect", [])
        }
      }
      let observer : @js.Value = @web.global("MutationObserver").new([update])
      let options = @js.Object::new()
      options["childList"] = true
      options["subtree"] = true
      @web.invoke(observer, "observe", [doc, options.to_value()])
    }
  }
}
