///|
/// The authenticated bridge supplies a JSON-quoted, opaque workspace reference.
fn main {
  @js.globalThis.set_with_string(
    "__MOONTOWN_ACCOUNT_SCOPE", "__ACCOUNT_SCOPE__",
  )
}
