///|
fn main {
  let button = @web.query("[data-print-script]")
  if @web.exists(button) {
    @web.on(button, "click", _ => {
      @web.invoke(@web.global("window"), "print", [])
    })
  }
}
