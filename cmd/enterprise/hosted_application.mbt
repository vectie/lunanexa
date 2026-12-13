///|
/// Hosted portal applications reuse the current HTTPS origin. A deployment's
/// catalog can name the alternate ingress port, whose browser session is
/// deliberately separate. External and desktop clients keep their own URI.
fn hosted_application_uri(
  launch_uri : String,
  portal_endpoint : String,
) -> String {
  let target = @web.url(launch_uri)
  let portal = @web.url(portal_endpoint)
  fn standard(url : @js.Value) -> Bool {
    @web.field(url, "protocol") == "https:" &&
    @web.field(url, "port") is ("" | "8443")
  }
  if standard(target) &&
    standard(portal) &&
    @web.field(target, "hostname") == @web.field(portal, "hostname") &&
    @web.field(target, "username") == "" &&
    @web.field(target, "password") == "" &&
    @web.field(target, "pathname").has_prefix("/user/business/") {
    @web.field(portal, "origin") +
    @web.field(target, "pathname") +
    @web.field(target, "search") +
    @web.field(target, "hash")
  } else {
    launch_uri
  }
}
