///|
const UNBOUND = "lunanexa.inferenceBearerToken"

///|
fn Host::configuration(self : Host) -> @js.Value {
  call(self.workspace, "getConfiguration", [v("lunanexa")])
}

///|
fn Host::setting(self : Host, key : String, fallback : @js.Value) -> @js.Value {
  call(self.configuration(), "get", [v(key), fallback])
}

///|
fn Host::protected_setting(
  self : Host,
  key : String,
  label : String,
) -> @js.Value raise {
  let config = self.configuration()
  if override_exists(call(config, "inspect", [v(key)])) {
    raise ClientError(
      label +
      " must be configured in user or machine settings, not workspace settings.",
    )
  }
  call(config, "get", [v(key), v("")])
}

///|
fn Host::base(self : Host) -> @js.Value raise {
  secure_url(
    self.protected_setting("apiBaseUrl", "API base URL"),
    "API base URL",
  )
}

///|
fn Host::subject(self : Host) -> String raise {
  let label = "Workspace subject reference"
  identifier(self.protected_setting("subjectRef", label), label)
}

///|
fn identifier(value : @js.Value, label : String) -> String raise {
  guard matches(str(value), "^[A-Za-z0-9_.:-]{1,256}$") else {
    raise ClientError(
      label +
      " must be a non-empty opaque identifier using only letters, digits, '.', '_', ':', or '-'.",
    )
  }
  str(value)
}

///|
fn bounded(
  value : @js.Value,
  min : Int32,
  max : Int32,
  label : String,
) -> Int32 raise {
  guard int(value) && n(value) >= min.to_double() && n(value) <= max.to_double() else {
    raise ClientError("\{label} must be an integer from \{min} to \{max}.")
  }
  value.cast()
}

///|
async fn Host::configure(self : Host, base : @js.Value) -> Bool {
  let bound = token_binding(base)
  let secrets = g(self.context, "secrets")
  let key = g(bound, "secretKey")
  let origin = s(bound, "origin")
  let existing = str(host_call(secrets, "get", [key]))
  fn validate(text : String) -> @js.Value {
    if text.trim().is_empty() {
      v("Enter a non-empty scoped token.")
    } else {
      undef()
    }
  }
  let token = host_call(self.window, "showInputBox", [
    obj({
      "title": v("Configure LunaNexa access token"),
      "prompt": v("Store a scoped token only for " + origin + "."),
      "password": v(true),
      "ignoreFocusOut": v(true),
      "validateInput": v(validate),
    }),
  ])
  guard token.is_string() && !str(token).trim().is_empty() else { return false }
  let action = if existing != "" { "Replace token" } else { "Store token" }
  guard self.confirm(
    action + " for " + origin + "?",
    "Confirm the exact API origin. The token will not be available to a different scheme, host, or port.",
    action,
  ) else {
    return false
  }
  host_call(secrets, "store", [key, v(str(token).trim().to_owned())]) |> ignore
  host_call(secrets, "delete", [v(UNBOUND)]) |> ignore
  self.notify(
    "showInformationMessage",
    "LunaNexa access token stored for " + origin + ".",
  )
  true
}

///|
async fn Host::token(self : Host, base : @js.Value) -> String {
  let bound = token_binding(base)
  let secrets = g(self.context, "secrets")
  let key = g(bound, "secretKey")
  let origin = s(bound, "origin")
  let token = str(host_call(secrets, "get", [key]))
  if token != "" {
    return token
  }
  let unbound = str(host_call(secrets, "get", [v(UNBOUND)]))
  if unbound != "" {
    guard self.confirm(
      "Bind the existing LunaNexa token to " + origin + "?",
      "This one-time migration replaces the legacy unbound token. Confirm the scheme, host, and port before continuing.",
      "Bind token and continue",
    ) else {
      return ""
    }
    host_call(secrets, "store", [key, v(unbound)]) |> ignore
    host_call(secrets, "delete", [v(UNBOUND)]) |> ignore
    return unbound
  }
  let choice = host_call(self.window, "showWarningMessage", [
    v("No LunaNexa access token is stored for " + origin + "."),
    v("Configure token"),
  ])
  if str(choice) == "Configure token" && self.configure(base) {
    str(host_call(secrets, "get", [key]))
  } else {
    ""
  }
}
