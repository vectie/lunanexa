///|
fn exercise_dialog_dismissal(install : () -> Unit) -> String {
  @fixture.dialog(install, false)
}

///|
test "outside click and Escape dismiss the dialog, retain inside clicks, and respect pending operations" {
  assert_eq(
    exercise_dialog_dismissal(install_dialog_focus),
    "[true,true,true,true]",
  )
}
