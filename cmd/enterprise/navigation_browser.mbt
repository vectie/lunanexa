///|
/// Let details supply keyboard and disclosure semantics. Collapse a menu
/// after an action, when focus moves away or when the user cancels it.
fn install_portal_menu_handlers() -> Unit {
  let doc = @web.global("document")
  fn close(event : @js.Value) {
    let menu = @web.query(".portal-bar details[open]")
    guard @web.exists(menu) else { return }
    let target = @web.get(event, "target")
    let inside = @web.truth(@web.call(menu, "contains", [target]))
    let kind = @web.field(event, "type")
    let escape = kind == "keydown"
    if escape && @web.field(event, "key") != "Escape" {
      return
    }
    if !escape &&
      inside &&
      kind != "change" &&
      !(kind == "click" &&
      @web.exists(@web.call(target, "closest", [@web.value("a,button")]))) {
      return
    }
    menu.set_with_string("open", false)
    if inside {
      @web.invoke(@web.query("summary", parent=menu), "focus", [])
    }
  }
  for kind in ["click", "focusin", "change", "keydown"] {
    @web.invoke(doc, "addEventListener", [
      @web.value(kind),
      @web.value(close),
      @web.value(true),
    ])
  }
  let mut position = @web.value(0)
  fn navigate(event : @js.Value) {
    let action = @web.attempt(() => {
      @web.call(@web.get(event, "target"), "closest", [
        @web.value(".desk-row,.desk-back"),
      ])
    })
    guard @web.exists(action) &&
      !@web.truth(@web.get(action, "disabled")) &&
      @web.flag(
        @web.call(@js.globalThis, "matchMedia", [
          @web.value("(max-width:820px)"),
        ]),
        "matches",
      ) else {
      return
    }
    let entering = @web.truth(
      @web.call(@web.get(action, "classList"), "contains", [
        @web.value("desk-row"),
      ]),
    )
    let window = @web.global("window")
    if entering {
      position = @web.get(window, "scrollY")
    }
    fn update() {
      let target = @web.query(
        if entering {
          ".desk-main.detail .desk-back"
        } else {
          ".desk-list .desk-row.selected"
        },
      )
      guard @web.exists(target) &&
        @web.truth(@web.get(@web.call(target, "getClientRects", []), "length")) else {
        return
      }
      @web.invoke(target, "focus", [
        @web.obj({ "preventScroll": @web.value(true) }),
      ])
      @web.invoke(window, "scrollTo", [
        @web.obj({
          "top": if entering {
            @web.value(0)
          } else {
            position
          },
          "behavior": @web.value("instant"),
        }),
      ])
      if !entering {
        @web.invoke(target, "scrollIntoView", [
          @web.obj({
            "block": @web.value("nearest"),
            "behavior": @web.value("instant"),
          }),
        ])
      }
    }
    @web.invoke(@js.globalThis, "requestAnimationFrame", [@web.value(update)])
  }
  @web.invoke(doc, "addEventListener", [
    @web.value("click"),
    @web.value(navigate),
    @web.value(true),
  ])
}
