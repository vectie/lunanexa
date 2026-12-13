///|
fn site_api_endpoint(origin : String, path : String) -> String {
  origin + (if path.has_prefix("/user/") { "/user" } else { "" })
}

///|
fn browser_origin() -> String {
  @web.location("origin")
}

///|
fn browser_path() -> String {
  @web.location("pathname")
}

///|
fn browser_trial_requested() -> Bool {
  @web.param(@web.url(@web.location("href")), "trial") == "1"
}

///|
fn browser_company_parameter() -> String {
  let url = @web.url(@web.location("href"))
  if @web.field(url, "pathname") == "/user/workbench/" {
    @web.param(url, "organization", unique=true)
  } else {
    ""
  }
}

///|
fn browser_company_organization() -> String? {
  let value = browser_company_parameter()
  if @workspace.valid_identifier(value) {
    Some(value)
  } else {
    None
  }
}

///|
fn configured_api_override() -> String {
  @web.string_or(@web.global("LUNANEXA_API_ENDPOINT"))
}
