///|
/// Install once for both portals. Only an explicit cancel control dismisses a
/// dialog; Escape and the backdrop never submit or confirm an operation.
pub fn install_dialog_interactions() -> Unit {
  if @web.truth(@web.global("__lunanexaDialogInteractions")) {
    return
  }
  @js.globalThis.set_with_string("__lunanexaDialogInteractions", true)
  let doc = @web.global("document")
  let mut active = @web.undef()
  let mut previous = @web.undef()
  fn modal() -> Bool {
    @web.exists(active) &&
    @web.string_or(
      @web.call(active, "getAttribute", [@web.value("aria-modal")]),
    ) ==
    "true"
  }
  fn focusables() -> Array[@js.Value] {
    @web.list(
      "button:not([disabled]),a[href],input:not([disabled]),select:not([disabled]),textarea:not([disabled]),summary,[tabindex=\"0\"]",
      parent=active,
    ).filter(el => {
      let rects = @web.call(el, "getClientRects", [])
      rects.get_with_string("length") > 0 && el.get_with_string("tabIndex") >= 0
    })
  }
  fn dismiss() -> Bool {
    let cancel = @web.query(
      "#api-key-issue-cancel,#api-key-revoke-cancel,#api-key-secret-dismiss,#api-key-connection-dismiss,#contract-confirmation-dismiss,#operator-confirmation-dismiss,#commerce-confirmation-dismiss",
      parent=active,
    )
    guard @web.exists(cancel) && !@web.truth(@web.opt(cancel, "disabled")) else {
      return false
    }
    @web.invoke(cancel, "click", [])
    true
  }
  fn focus() {
    let items = focusables()
    @web.invoke(if items.is_empty() { active } else { items[0] }, "focus", [])
  }
  fn sync() {
    let dialogs = @web.list("[aria-modal=\"true\"],[role=\"alertdialog\"]")
    let next = if dialogs.is_empty() {
      @web.undef()
    } else {
      dialogs[dialogs.length() - 1]
    }
    if @web.same(next, active) {
      return
    }
    if !@web.exists(active) && @web.exists(next) {
      previous = @web.get(doc, "activeElement")
    }
    active = next
    if @web.exists(active) {
      active.set_with_string("tabIndex", -1)
      focus()
    } else if @web.truth(@web.opt(previous, "isConnected")) {
      @web.invoke(previous, "focus", [])
      previous = @web.undef()
    }
  }
  let observer = @web.create("MutationObserver", [@web.value(sync)])
  @web.invoke(observer, "observe", [
    @web.get(doc, "documentElement"),
    @web.obj({ "childList": @web.value(true), "subtree": @web.value(true) }),
  ])
  @web.on(doc, "keydown", event => {
    guard @web.exists(active) else { return }
    let key = @web.field(event, "key")
    if key == "Escape" && dismiss() {
      @web.invoke(event, "preventDefault", [])
    } else if key == "Tab" && modal() {
      let items = focusables()
      let first = if items.is_empty() { active } else { items[0] }
      let last = if items.is_empty() {
        active
      } else {
        items[items.length() - 1]
      }
      let reverse = @web.truth(@web.get(event, "shiftKey"))
      let current = @web.get(doc, "activeElement")
      if @web.same(current, if reverse { first } else { last }) ||
        !@web.truth(@web.call(active, "contains", [current])) {
        @web.invoke(event, "preventDefault", [])
        @web.invoke(if reverse { last } else { first }, "focus", [])
      }
    }
  })
  @web.on(doc, "click", event => {
    if @web.exists(active) &&
      @web.same(
        @web.get(event, "target"),
        @web.call(active, "closest", [@web.value(".modal-backdrop")]),
      ) {
      dismiss() |> ignore
    }
  })
  @web.on(doc, "focusin", event => {
    if modal() &&
      !@web.truth(@web.call(active, "contains", [@web.get(event, "target")])) {
      focus()
    }
  })
  sync()
}
