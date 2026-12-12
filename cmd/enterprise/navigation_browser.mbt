///|
/// Let details supply keyboard and disclosure semantics. Collapse a menu
/// after an action, when focus moves away or when the user cancels it.
extern "js" fn install_portal_menu_handlers() -> Unit =
  #| () => {
  #|   const close = (event) => {
  #|     const menu = document.querySelector(".portal-bar details[open]");
  #|     if (!menu) return;
  #|     const inside = menu.contains(event.target);
  #|     const escape = event.type === "keydown";
  #|     if (escape && event.key !== "Escape") return;
  #|     if (!escape && inside && !(event.type === "click" && event.target.closest("a,button")) && event.type !== "change") return;
  #|     menu.open = false;
  #|     if (inside) menu.querySelector("summary").focus();
  #|   };
  #|   for (const kind of ["click", "focusin", "change", "keydown"]) document.addEventListener(kind, close, true);
  #|   let listPosition = 0;
  #|   document.addEventListener("click", event => {
  #|     const action = event.target.closest?.(".desk-row,.desk-back");
  #|     if (!action || action.disabled || !matchMedia("(max-width:820px)").matches) return;
  #|     const entering = action.classList.contains("desk-row");
  #|     if (entering) listPosition = window.scrollY;
  #|     requestAnimationFrame(() => {
  #|       const target = document.querySelector(entering ? ".desk-main.detail .desk-back" : ".desk-list .desk-row.selected");
  #|       if (!target?.getClientRects().length) return;
  #|       target.focus({preventScroll:true});
  #|       window.scrollTo({top:entering ? 0 : listPosition,behavior:"instant"});
  #|       if (!entering) target.scrollIntoView({block:"nearest",behavior:"instant"});
  #|     });
  #|   }, true);
  #| }
