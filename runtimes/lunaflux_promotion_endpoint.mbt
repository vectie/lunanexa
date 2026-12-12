///|
fn valid_listener_origin(origin : String, port : Int32) -> Bool {
  guard origin.has_prefix("https://") else { return false }
  let authority = origin["https://".length():]
  let port_suffix = ":\{port}"
  authority.length() <= 260 &&
  authority.all(c => {
    c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '-' | '.' | ':' | '[' | ']')
  }) &&
  authority != "" &&
  authority.length() > port_suffix.length() &&
  authority.has_suffix(port_suffix) &&
  valid_lunaflux_listener_host(
    authority[:authority.length() - port_suffix.length()].to_owned(),
  ) &&
  !authority.contains_char('/') &&
  !authority.contains_char('@') &&
  !authority.contains_char(' ') &&
  !authority.contains_char('\n') &&
  !authority.contains_char('\r') &&
  !authority.contains_char('?') &&
  !authority.contains_char('#')
}

///|
fn valid_lunaflux_listener_host(host : String) -> Bool {
  if host.has_prefix("[") && host.has_suffix("]") {
    return try @socket.Addr::parse(host + ":1") catch {
      _ => false
    } noraise {
      _ => true
    }
  }
  host.length() <= 253 &&
  host
  .split(".")
  .all(label => {
    label.length() > 0 &&
    label.length() <= 63 &&
    !label.has_prefix("-") &&
    !label.has_suffix("-") &&
    label.all(c => c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '-'))
  })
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
