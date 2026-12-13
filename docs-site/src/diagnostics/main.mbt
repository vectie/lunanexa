///|
using @values {
  type V,
  absent,
  v,
  obj,
  get,
  truthy,
  string,
  text,
  keys,
  is_array,
  rows,
  array,
  valid,
  safe_number,
  number,
  count,
  bytes,
  json,
}

///|
let max_input = 262144

///|
let max_output = 65536

///|
#export_name("guideDiagnosticsLimits")
pub fn limits() -> V {
  @web.call(@web.global("Object"), "freeze", [
    obj([
      ("maximumUpstreamBytes", v(max_input)),
      ("maximumDiagnosticBytes", v(max_output)),
    ]),
  ])
}

///|
fn now(options : V) -> Double {
  let value = get(options, "now")
  if value.is_undefined() {
    @web.global("Date").apply_with_string("now", ([] : FixedArray[V]))
  } else {
    number(value)
  }
}

///|
#export_name("diagnosticCategory")
pub fn category(value : V) -> V {
  if !truthy(value) {
    return v("overview")
  }
  match string(value) {
    "overview" | "cluster" | "alerts" | "skills" | "knowledge" =>
      v(string(value))
    _ => absent
  }
}

///|
#export_name("safeControllerUrl")
pub fn safe_controller_url(value : V, allow_https : V) -> Bool {
  let url : V = @js.Error_::wrap(() => {
    @web.global("URL").new([string(value).trim().to_owned()])
  }) catch {
    _ => return false
  }
  let protocol = text(url, "protocol")
  let loopback = protocol == "http:" &&
    ["127.0.0.1", "localhost", "[::1]"].contains(text(url, "hostname"))
  let secure = protocol == "https:" &&
    allow_https.is_bool() &&
    (allow_https.cast() : Bool)
  (loopback || secure) &&
  ["username", "password", "search", "hash"].every(key => text(url, key) == "") &&
  ["", "/"].contains(text(url, "pathname"))
}

///|
#export_name("assertGuideSkillManifest")
pub fn validate_manifest(manifest : V, book : V) -> V {
  let skills = get(manifest, "skills")
  guard text(manifest, "contract_version") == "lunanexa.guide-skills.v1" &&
    is_array(skills) else {
    abort("unsupported guide skill manifest")
  }
  let pages = rows(get(book, "pages")).map(page => text(page, "id"))
  let ids : Set[String] = Set([])
  for skill in rows(skills) {
    let id = text(skill, "id")
    guard valid(id, "^[A-Za-z0-9][A-Za-z0-9._-]{0,127}$") else {
      abort("invalid skill id")
    }
    guard !ids.contains(id) else { abort("duplicate guide skill id") }
    ids.insert(id)
    guard valid(text(skill, "version"), "^[A-Za-z0-9][A-Za-z0-9.+_-]{0,63}$") else {
      abort("invalid skill version")
    }
    let name = text(skill, "name")
    guard !name.trim().is_empty() && name.length() <= 120 else {
      abort("invalid guide skill name")
    }
    let audience = rows(get(skill, "audience"))
    guard !audience.is_empty() &&
      audience.every(a => {
        a.is_string() && ["public", "operator"].contains(string(a))
      }) else {
      abort("invalid guide skill audience")
    }
    for field in ["required_evidence", "allowed_tools", "allowed_data"] {
      let source = get(skill, field)
      guard is_array(source) &&
        (get(source, "length").cast() : Int32) <= 32 &&
        rows(source).every(x => {
          x.is_string() && valid(string(x), "^[A-Za-z0-9][A-Za-z0-9._-]{0,79}$")
        }) else {
        abort("invalid guide skill " + field)
      }
    }
    guard pages.contains(text(skill, "runbook_page_id")) else {
      abort("guide skill runbook is missing")
    }
  }
  let runbooks = get(manifest, "diagnostic_runbooks")
  if @web.exists(runbooks) {
    for code in keys(runbooks) {
      guard valid(code, "^[A-Za-z0-9][A-Za-z0-9._-]{0,127}$") else {
        abort("invalid diagnostic code")
      }
      guard pages.contains(string(@web.get(runbooks, code))) else {
        abort("diagnostic runbook is missing")
      }
    }
  }
  manifest
}
