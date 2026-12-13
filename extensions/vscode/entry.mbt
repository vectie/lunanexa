///|
let current : Ref[Host?] = Ref(None)

///|
#export_name("activate")
pub fn activate(context : @js.Value) -> Unit {
  current.val = Some(start(@js.require("vscode"), undef(), context))
}

///|
#export_name("deactivate")
pub fn deactivate() -> Unit {
  if current.val is Some(host) {
    host.deactivate()
  }
  current.val = None
}
