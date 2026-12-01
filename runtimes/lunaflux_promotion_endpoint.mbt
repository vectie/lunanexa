///|
fn valid_listener_origin(origin : String, port : Int32) -> Bool {
  guard origin.has_prefix("https://") else { return false }
  let authority = origin["https://".length():]
  let port_suffix = ":\{port}"
  authority != "" &&
  authority.length() > port_suffix.length() &&
  authority.has_suffix(port_suffix) &&
  !authority.contains_char('/') &&
  !authority.contains_char('@') &&
  !authority.contains_char(' ') &&
  !authority.contains_char('\n') &&
  !authority.contains_char('\r') &&
  !authority.contains_char('?') &&
  !authority.contains_char('#')
}

///|
fn valid_contract_path(path : String) -> Bool {
  path.length() > 1 &&
  path.length() <= 256 &&
  path.has_prefix("/") &&
  !path.has_prefix("//") &&
  !path.contains_char(' ') &&
  !path.contains_char('\n') &&
  !path.contains_char('\r') &&
  !path.contains_char('?') &&
  !path.contains_char('#')
}
