///|
/// Opaque client correlation for chat only. Never use it for authorization,
/// admission, cache scope or worker routing.
pub fn trace_id(value : String?) -> String? {
  guard value is Some(raw) else { return None }
  let id = raw.trim()
  guard !id.is_empty() && id.length() <= 128 else { return None }
  guard id
    .iter()
    .all(c => {
      c.is_ascii_alphabetic() ||
      c.is_ascii_digit() ||
      c == '-' ||
      c == '_' ||
      c == ':' ||
      c == '.'
    }) else {
    return None
  }
  Some(id.to_owned())
}
