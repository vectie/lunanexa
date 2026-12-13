///|
fn exercise_dialog_keyboard(install : () -> Unit) -> String {
  @fixture.dialog(install, true)
}

///|
test "dialogs trap modal focus restore trigger cancel on Escape and preserve nonmodal navigation" {
  assert_eq(
    exercise_dialog_keyboard(install_dialog_interactions),
    "[true,true,true,true,true,true,true,true,true]",
  )
}
