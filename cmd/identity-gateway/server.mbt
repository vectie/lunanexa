///|
fn response_reason(status : Int32) -> String {
  match status {
    200 => "OK"
    204 => "No Content"
    302 => "Found"
    303 => "See Other"
    400 => "Bad Request"
    401 => "Unauthorized"
    403 => "Forbidden"
    404 => "Not Found"
    405 => "Method Not Allowed"
    410 => "Gone"
    413 => "Payload Too Large"
    429 => "Too Many Requests"
    502 => "Bad Gateway"
    503 => "Service Unavailable"
    _ => "Response"
  }
}

///|
async fn send_body(
  connection : @http.ServerConnection,
  status : Int32,
  body : String,
  content_type : String,
  headers~ : @http.Headers = Map([]),
  cookies~ : Array[@http.Cookie] = [],
) -> Unit {
  headers["Content-Type"] = content_type
  headers["Content-Length"] = @utf8.encode(body).length().to_string()
  connection.send_response(
    status,
    response_reason(status),
    extra_headers=headers,
    cookies~,
  )
  connection.write_string(body)
  connection.end_response()
}

///|
fn error_body(code : String) -> String {
  "{\"error\":\"\{code}\"}"
}

///|
async fn send_error(
  connection : @http.ServerConnection,
  status : Int32,
  code : String,
) -> Unit {
  send_body(
    connection,
    status,
    error_body(code),
    "application/json; charset=utf-8",
    headers={ "Cache-Control": "no-store", "Pragma": "no-cache" },
  )
}

///|
fn browser_cookie(
  name : String,
  value : String,
  max_age : Int64,
  secure~ : Bool = true,
) -> @http.Cookie {
  Cookie(name, value, path="/", max_age~, secure~, http_only=true, extensions=[
    "SameSite=Lax",
  ])
}

///|
fn expired_cookie(name : String, secure~ : Bool = true) -> @http.Cookie {
  browser_cookie(name, "", 0L, secure~)
}

///|
fn legacy_port_cookie_cleanup(
  config : GatewayConfig,
  audience : BrowserAudience,
) -> Array[@http.Cookie] {
  if config.alternate_https_port {
    [
      expired_cookie(
        "\{config.cookie_name(audience)}_8443",
        secure=config.browser_secure(),
      ),
    ]
  } else {
    []
  }
}

///|
fn host_and_audience(
  config : GatewayConfig,
  request : @http.Request,
) -> (String, BrowserAudience)? {
  guard header(request.headers, "Host") is Some(host) &&
    config.browser_audience(host, header(request.headers, "X-Forwarded-Prefix"))
    is Some(audience) &&
    header(request.headers, "X-Forwarded-Proto") ==
    Some(config.browser_scheme()) else {
    return None
  }
  match header(request.headers, "X-Forwarded-Host") {
    Some(forwarded) if forwarded != host => None
    _ => Some((host, audience))
  }
}

///|
fn exact_origin(
  request : @http.Request,
  host : String,
  secure~ : Bool = true,
) -> Bool {
  let scheme = if secure { "https" } else { "http" }
  let default_port_host = if secure && host.has_suffix(":443") {
    host[:host.length() - 4].to_owned()
  } else {
    host
  }
  (
    header(request.headers, "Origin") == Some("\{scheme}://\{host}") ||
    header(request.headers, "Origin") ==
    Some("\{scheme}://\{default_port_host}")
  ) &&
  (
    header(request.headers, "Sec-Fetch-Site") == Some("same-origin") ||
    (!secure && missing_fetch_metadata(request))
  )
}

///|
fn missing_fetch_metadata(request : @http.Request) -> Bool {
  header(request.headers, "Sec-Fetch-Site") is None &&
  header(request.headers, "Sec-Fetch-Mode") is None &&
  header(request.headers, "Sec-Fetch-Dest") is None
}

///|
fn http_same_origin(request : @http.Request, host : String) -> Bool {
  guard missing_fetch_metadata(request) else { return false }
  match header(request.headers, "Origin") {
    Some(origin) => origin == "http://\{host}"
    None =>
      match header(request.headers, "Referer") {
        Some(referer) => referer.has_prefix("http://\{host}/")
        None => false
      }
  }
}

///|
fn safe_start_fetch(request : @http.Request) -> Bool {
  let site = header(request.headers, "Sec-Fetch-Site")
  (site == Some("same-origin") || site == Some("none")) &&
  header(request.headers, "Sec-Fetch-Mode") == Some("navigate")
}

///|
fn safe_callback_fetch(request : @http.Request) -> Bool {
  let site = header(request.headers, "Sec-Fetch-Site")
  (site == Some("cross-site") || site == Some("same-origin")) &&
  header(request.headers, "Sec-Fetch-Mode") == Some("navigate")
}

///|
fn safe_session_fetch(request : @http.Request) -> Bool {
  header(request.headers, "Sec-Fetch-Site") == Some("same-origin") &&
  header(request.headers, "Sec-Fetch-Dest") == Some("empty")
}

///|
fn valid_cookie_session(
  value : GatewayCookie,
  host : String,
  audience : BrowserAudience,
  config : GatewayConfig,
  now : Int64,
) -> Bool {
  session_host_matches(value, host, audience, config) &&
  value.audience == audience.name() &&
  value.created_unix_ms <= now &&
  value.expires_unix_ms > now &&
  value.created_unix_ms + config.session_absolute_ms >= now &&
  value.last_used_unix_ms + config.session_idle_ms >= now
}

///|
async fn browser_state(
  store : GatewaySessionStore,
  config : GatewayConfig,
  request : @http.Request,
  audience : BrowserAudience,
) -> (String, GatewayCookie)? {
  guard header(request.headers, "Host") is Some(host) &&
    browser_cookie_reference(config, request.headers, audience, host)
    is Some(raw) &&
    decode_cookie_reference(raw, config.cookie_secret(audience)) is Some(id) &&
    store.load(id) is Some(value) else {
    return None
  }
  Some((id, value))
}

///|
fn session_host_matches(
  value : GatewayCookie,
  host : String,
  audience : BrowserAudience,
  config : GatewayConfig,
) -> Bool {
  if value.host == host {
    return true
  }
  // Keep unfinished OIDC flows tied to their redirect origin. Completed login
  // sessions may move between the two HTTPS ingress ports on this one host.
  if value.kind == "flow" || !config.browser_secure() {
    return false
  }
  let expected = match audience {
    Operator => config.operator_host
    Enterprise => config.enterprise_host
  }
  config.matches_browser_host(value.host, expected) &&
  config.matches_browser_host(host, expected)
}

///|
fn browser_cookie_reference(
  config : GatewayConfig,
  headers : @http.Headers,
  audience : BrowserAudience,
  host : String,
) -> String? {
  let name = config.cookie_name_for_host(audience, host)
  match cookie_value(headers, name) {
    Some(value) => Some(value)
    None if config.alternate_https_port => cookie_value(headers, "\{name}_8443")
    None => None
  }
}

///|
async fn handle_oidc_start(
  store : GatewaySessionStore,
  config : GatewayConfig,
  request : @http.Request,
  connection : @http.ServerConnection,
  host : String,
  audience : BrowserAudience,
) -> Unit {
  if !config.browser_oidc_enabled {
    return send_error(connection, 410, "browser-oidc-retired")
  }
  guard request.meth == Get &&
    (
      safe_start_fetch(request) ||
      (!config.browser_secure() && missing_fetch_metadata(request))
    ) else {
    return send_error(connection, 400, "invalid-oidc-start")
  }
  let query = parse_query(request.path) catch {
    _ => return send_error(connection, 400, "invalid-oidc-start")
  }
  guard query.get("audience") == Some(audience.name()) && query.length() == 1 else {
    return send_error(connection, 400, "invalid-oidc-audience")
  }
  let discovery = discover(config) catch {
    _ => return send_error(connection, 503, "oidc-discovery-unavailable")
  }
  let (state, nonce, verifier, challenge) = try {
    let state = random_token(32)
    let nonce = random_token(32)
    let verifier = random_token(48)
    let challenge = base64url(
      Bytes::from_array(@crypto.sha256(@utf8.encode(verifier))).exact_view(),
    )
    (state, nonce, verifier, challenge)
  } catch {
    _ => return send_error(connection, 503, "oidc-flow-entropy-unavailable")
  }
  let now = @async.now()
  let flow : GatewayCookie = {
    kind: "flow",
    audience: audience.name(),
    host,
    state,
    nonce,
    verifier,
    issuer: config.issuer,
    subject: "",
    email: "",
    display_name: "",
    bearer: "",
    csrf: "",
    created_unix_ms: now,
    last_used_unix_ms: now,
    expires_unix_ms: now + FlowLifetimeMs,
  }
  let flow_id = store.create(flow) catch {
    _ => return send_error(connection, 503, "identity-session-unavailable")
  }
  let cookie_reference = encode_cookie_reference(
    flow_id,
    config.cookie_secret(audience),
  )
  let location = "\{discovery.authorization_endpoint}?response_type=code&client_id=\{form_encode(config.client_id(audience))}&redirect_uri=\{form_encode(config.redirect_uri_for_host(audience, host))}&scope=openid%20profile%20email&state=\{form_encode(state)}&nonce=\{form_encode(nonce)}&code_challenge=\{form_encode(challenge)}&code_challenge_method=S256"
  connection.send_response(
    302,
    "Found",
    extra_headers={
      "Location": location,
      "Cache-Control": "no-store",
      "Pragma": "no-cache",
      "Content-Length": "0",
    },
    cookies=[
      browser_cookie(
        config.cookie_name_for_host(audience, host),
        cookie_reference,
        600L,
        secure=config.browser_secure(),
      ),
    ],
  )
  connection.end_response()
}

///|
async fn handle_oidc_callback(
  store : GatewaySessionStore,
  config : GatewayConfig,
  request : @http.Request,
  connection : @http.ServerConnection,
  host : String,
  audience : BrowserAudience,
) -> Unit {
  guard request.meth == Get &&
    (
      safe_callback_fetch(request) ||
      (!config.browser_secure() && missing_fetch_metadata(request))
    ) else {
    return send_error(connection, 400, "invalid-oidc-callback")
  }
  let query = parse_query(request.path) catch {
    _ => return send_error(connection, 400, "invalid-oidc-callback")
  }
  let issuer_matches = match query.get("iss") {
    Some(issuer) => issuer == config.issuer
    None => true
  }
  guard query.get("code") is Some(code) &&
    query.get("state") is Some(state) &&
    query.get("error") is None &&
    issuer_matches &&
    browser_state(store, config, request, audience) is Some((flow_id, flow)) else {
    return send_error(connection, 401, "oidc-callback-rejected")
  }
  let now = @async.now()
  guard flow.kind == "flow" &&
    valid_cookie_session(flow, host, audience, config, now) &&
    flow.expires_unix_ms <= flow.created_unix_ms + FlowLifetimeMs &&
    constant_time_equal(state, flow.state) else {
    return send_error(connection, 401, "oidc-state-rejected")
  }
  guard store.delete(flow_id) else {
    return send_error(connection, 401, "oidc-state-replayed")
  }
  let identity = complete_oidc_callback(config, flow, audience, code, now)
  let identity_id = store.create(identity)
  let cookie_reference = encode_cookie_reference(
    identity_id,
    config.cookie_secret(audience),
  )
  connection.send_response(
    303,
    "See Other",
    extra_headers={
      "Location": if config.operator_host == config.enterprise_host {
        config.public_ui_path(audience)
      } else {
        "/"
      },
      "Cache-Control": "no-store",
      "Pragma": "no-cache",
      "Content-Length": "0",
    },
    cookies=[
        browser_cookie(
          config.cookie_name_for_host(audience, host),
          cookie_reference,
          config.session_absolute_ms / 1000L,
          secure=config.browser_secure(),
        ),
      ] +
      legacy_port_cookie_cleanup(config, audience),
  )
  connection.end_response()
}

///|
/// Renders the same-origin browser bootstrap document.
///
/// The browser clients decode this with `Int64::from_json`, which on the JS
/// target requires the number in string representation -- the shape
/// `ToJson for Int64` emits everywhere else in this module. Interpolating the
/// bare `Int64` produced a JSON number instead, so every browser bootstrap
/// failed to decode and both the portal and the console fell back to their
/// login gates.
fn browser_session_body(session : GatewayCookie) -> String {
  "{\"session_token\":\"\{session.bearer}\",\"csrf_token\":\"\{session.csrf}\",\"expires_unix_ms\":\"\{session.expires_unix_ms}\"}"
}

///|
async fn handle_browser_session(
  store : GatewaySessionStore,
  config : GatewayConfig,
  request : @http.Request,
  connection : @http.ServerConnection,
  host : String,
  audience : BrowserAudience,
) -> Unit {
  guard request.meth == Get &&
    request.path == "/auth/session" &&
    (
      safe_session_fetch(request) ||
      (!config.browser_secure() && http_same_origin(request, host))
    ) &&
    browser_state(store, config, request, audience)
    is Some((current_id, current)) else {
    return send_error(connection, 401, "browser-session-required")
  }
  let now = @async.now()
  guard valid_cookie_session(current, host, audience, config, now) &&
    (current.kind == "identity" || current.kind == "session") else {
    return send_error(connection, 401, "browser-session-expired")
  }
  // Keep the state-changing consume outside a boolean expression. In
  // particular, an already-issued session must never evaluate delete().
  if current.kind == "identity" {
    if !store.delete(current_id) {
      return send_error(connection, 409, "browser-session-already-issued")
    }
  }
  let (active_id, active) = if current.kind == "identity" {
    let issued = issue_controller_session(config, current, audience, now)
    (store.create(issued), issued)
  } else {
    (current_id, current)
  }
  let allowed = browser_audience_allowed(config, active, audience) catch {
    _ => return send_error(connection, 503, "identity-session-unavailable")
  }
  if !allowed {
    return send_error(connection, 403, "operator-access-denied")
  }
  let refreshed = { ..active, last_used_unix_ms: now, }
  store.replace(active_id, refreshed)
  let cookie_reference = encode_cookie_reference(
    active_id,
    config.cookie_secret(audience),
  )
  let body = browser_session_body(refreshed)
  send_body(
    connection,
    200,
    body,
    "application/json; charset=utf-8",
    headers={
      "Cache-Control": "no-store",
      "Pragma": "no-cache",
      "Vary": "Cookie",
    },
    cookies=[
        browser_cookie(
          config.cookie_name_for_host(audience, host),
          cookie_reference,
          (refreshed.expires_unix_ms - now) / 1000L,
          secure=config.browser_secure(),
        ),
      ] +
      legacy_port_cookie_cleanup(config, audience),
  )
}

///|
async fn handle_logout(
  store : GatewaySessionStore,
  config : GatewayConfig,
  request : @http.Request,
  reader : &@io.Reader,
  connection : @http.ServerConnection,
  host : String,
  audience : BrowserAudience,
) -> Unit {
  guard request.meth == Post &&
    request.path == "/auth/logout" &&
    exact_origin(request, host, secure=config.browser_secure()) &&
    browser_state(store, config, request, audience)
    is Some((session_id, session)) &&
    session.kind == "session" &&
    valid_cookie_session(session, host, audience, config, @async.now()) &&
    header(request.headers, "X-LunaNexa-CSRF") is Some(csrf) &&
    csrf.length() >= 32 &&
    csrf.length() <= 128 &&
    constant_time_equal(csrf, session.csrf) else {
    return send_error(connection, 403, "csrf-rejected")
  }
  let body = reader.read_all().binary()
  guard body.length() == 0 else {
    return send_error(connection, 400, "logout-body-rejected")
  }
  ignore(store.delete(session_id))
  let status = revoke_controller_session(config, session.bearer) catch {
    _ => 502
  }
  let cookie = expired_cookie(
    config.cookie_name_for_host(audience, host),
    secure=config.browser_secure(),
  )
  if status == 200 || status == 401 {
    connection.send_response(
      204,
      "No Content",
      extra_headers={ "Cache-Control": "no-store", "Content-Length": "0" },
      cookies=[cookie] + legacy_port_cookie_cleanup(config, audience),
    )
    connection.end_response()
  } else {
    send_body(
      connection,
      502,
      "{\"error\":\"logout-upstream-failed\"}",
      "application/json; charset=utf-8",
      headers={ "Cache-Control": "no-store" },
      cookies=[cookie] + legacy_port_cookie_cleanup(config, audience),
    )
  }
}

///|
fn enterprise_path_allowed(path : String) -> Bool {
  path.has_prefix("/v1/auth/") ||
  exact_or_child(path, "/v1/portal/self") ||
  exact_or_child(path, "/v1/portal/payment-checkouts") ||
  exact_or_child(path, "/v1/portal/signature-requests") ||
  exact_or_child(path, "/v1/portal/lease-requests") ||
  exact_or_child(path, "/v1/notifications/self") ||
  exact_or_child(path, "/v1/contract-documents/self") ||
  exact_or_child(path, "/v1/contract-documents/manifest") ||
  exact_or_child(path, "/v1/offline-commerce/self") ||
  exact_or_child(path, "/v1/machine-access/self")
}

///|
// Browser workbench bootstrap is read-only and exact. Do not expose the
// workspace mutation tree or generic workloads through the enterprise proxy.
fn enterprise_request_allowed(request : @http.Request, path : String) -> Bool {
  enterprise_path_allowed(path) ||
  (
    request.meth == Get &&
    (path == "/v1/workspace/self" || path == "/v1/settings/effective")
  )
}

///|
// Desktop clients redeem a 256-bit, single-use code, then use only their
// lease-scoped API key for inference. Keep this path separate from cookie
// sessions and restrict it to the enterprise audience and inference routes.
fn enterprise_machine_request_allowed(
  audience : BrowserAudience,
  method_ : @http.RequestMethod,
  path : String,
  headers : @http.Headers,
) -> Bool {
  if audience != Enterprise {
    return false
  }
  let public_chat = (method_ == Get && path == "/v1/models") ||
    (method_ == Post && path == "/v1/chat/completions")
  let authorization = header(headers, "Authorization")
  // Desktop HTTP stacks can attach browser metadata. These exact routes
  // use an explicit scoped key and forward no browser cookie or identity.
  if public_chat &&
    header(headers, "Cookie") is None &&
    authorization is Some(value) &&
    value.has_prefix("Bearer lnx_") &&
    value.length() == 75 {
    return true
  }
  if header(headers, "Origin") is Some(_) ||
    header(headers, "Referer") is Some(_) ||
    header(headers, "Sec-Fetch-Mode") is Some(_) ||
    header(headers, "Sec-Fetch-Site") is Some(_) ||
    header(headers, "Sec-Fetch-Dest") is Some(_) ||
    header(headers, "Sec-Fetch-User") is Some(_) {
    return false
  }
  if method_ == Post && path == "/v1/client-handoffs:redeem" {
    return true
  }
  guard authorization is Some(value) &&
    value.has_prefix("Bearer ") &&
    value.length() > "Bearer ".length() &&
    value.length() <= 4103 else {
    return false
  }
  if path.has_prefix("/v1/workloads/") {
    let segments = path["/v1/workloads/".length():].split("/").to_array()
    return match segments {
      [workload_id] if workload_id != "" => method_ == Get
      [workload_id, "cancel"] if workload_id != "" => method_ == Post
      _ => false
    }
  }
  public_chat ||
  (
    method_ == Post &&
    ["/v1/responses", "/v1/workloads", "/v1/workloads:stream"].contains(path)
  )
}

///|
fn exact_or_child(path : String, prefix : String) -> Bool {
  path == prefix || path.has_prefix("\{prefix}/")
}

///|
fn forward_request_headers(
  request : @http.Request,
  authorization? : String,
) -> @http.Headers {
  let result : @http.Headers = Map([])
  for
    name in [
      "Accept", "Content-Type", "If-None-Match", "Range", "X-LunaNexa-Organization",
    ] {
    match header(request.headers, name) {
      Some(value) if value.length() <= 1024 => result[name] = value
      _ => ()
    }
  }
  match authorization {
    Some(value) => result["Authorization"] = value
    None => ()
  }
  // Treat the external conversation as a scheduling hint only. Never
  // forward caller-supplied runtime or identity headers.
  if request.meth == Post &&
    canonical_api_path(request.path) == Some("/v1/chat/completions") {
    if header(request.headers, "X-Conversation-ID") is Some(id) &&
      !id.is_empty() &&
      id.length() <= 256 {
      result["X-Conversation-ID"] = id
    }
    if @chatrelay.trace_id(header(request.headers, "X-Moon-Trace-ID"))
      is Some(id) {
      result["X-Moon-Trace-ID"] = id
    }
  }
  result
}

///|
async fn proxy_request(
  request : @http.Request,
  reader : &@io.Reader,
  connection : @http.ServerConnection,
  endpoint : String,
  authorization? : String,
  no_store~ : Bool,
  response_cookie? : @http.Cookie,
  additional_headers~ : @http.Headers = Map([]),
) -> Unit {
  let request_body = reader.read_all().binary()
  guard request_body.length() <= MaximumRequestBytes else {
    return send_error(connection, 413, "request-too-large")
  }
  let (origin, base_path) = endpoint_origin_and_path(endpoint, false)
  guard base_path == "/" else {
    return send_error(connection, 502, "invalid-upstream")
  }
  let client = @http.Client(origin)
  defer client.close()
  let forwarded = forward_request_headers(request, authorization?)
  for name, value in additional_headers {
    forwarded[name] = value
  }
  let chat = request.meth == Post &&
    canonical_api_path(request.path) == Some("/v1/chat/completions")
  async fn forward() {
    forward_proxy_body(
      client, request, forwarded, request_body, connection, no_store, response_cookie,
      chat,
    )
  }
  if chat {
    @chatrelay.until_peer_closes(connection, forward)
  } else {
    forward()
  }
}

///|
async fn forward_proxy_body(
  client : @http.Client,
  request : @http.Request,
  forwarded : @http.Headers,
  request_body : Bytes,
  connection : @http.ServerConnection,
  no_store : Bool,
  response_cookie : @http.Cookie?,
  chat : Bool,
) -> Unit {
  client.request(request.meth, request.path, extra_headers=forwarded)
  client.write(request_body)
  let response = client.end_request()
  let headers : @http.Headers = Map([])
  if chat {
    headers["Connection"] = "close"
    // Only relay an echo of this request, never an upstream-generated ID.
    if forwarded.get("X-Moon-Trace-ID") is Some(id) &&
      header(response.headers, "X-Moon-Trace-ID") == Some(id) {
      headers["X-Moon-Trace-ID"] = id
    }
    if header(response.headers, "X-LunaNexa-Queue-Ms") is Some(ms) &&
      ms.length() <= 10 &&
      ms.length() > 0 &&
      ms.iter().all(c => c >= '0' && c <= '9') {
      headers["X-LunaNexa-Queue-Ms"] = ms
    }
  }
  for name in ["Content-Type", "Cache-Control", "ETag", "Content-Range"] {
    match header(response.headers, name) {
      Some(value) if value.length() <= 1024 => headers[name] = value
      _ => ()
    }
  }
  if no_store {
    headers["Cache-Control"] = "no-store"
    headers["Pragma"] = "no-cache"
  }
  let cookies = match response_cookie {
    Some(value) => [value]
    None => []
  }
  if header(response.headers, "Content-Type")
    .map(value => {
      value.split(";").nth(0).unwrap_or("").trim().to_owned().to_lower() ==
      "text/event-stream"
    })
    .unwrap_or(false) {
    headers["X-Accel-Buffering"] = "no"
    // Once headers start, an interrupted stream must close instead of reaching
    // the outer handler that sends a fresh HTTP error response. The owned
    // upstream still closes deterministically through the enclosing defer.
    try {
      connection.send_response(
        response.code,
        response_reason(response.code),
        extra_headers=headers,
        cookies~,
      )
      connection.flush()
      while client.read_some(max_len=16384) is Some(chunk) {
        connection.write(chunk)
        connection.flush()
      }
      connection.end_response()
    } catch {
      _ => connection.close()
    }
    return
  }
  let response_body = client.read_all().binary()
  headers["Content-Length"] = response_body.length().to_string()
  connection.send_response(
    response.code,
    response_reason(response.code),
    extra_headers=headers,
    cookies~,
  )
  connection.write(response_body)
  connection.end_response()
}

///|
async fn handle_api_proxy(
  store : GatewaySessionStore,
  config : GatewayConfig,
  request : @http.Request,
  reader : &@io.Reader,
  connection : @http.ServerConnection,
  host : String,
  audience : BrowserAudience,
) -> Unit {
  guard canonical_api_path(request.path) is Some(path) &&
    (audience == Operator || enterprise_request_allowed(request, path)) &&
    (
      header(request.headers, "Sec-Fetch-Site") == Some("same-origin") ||
      (!config.browser_secure() && http_same_origin(request, host))
    ) &&
    browser_state(store, config, request, audience)
    is Some((session_id, session)) &&
    session.kind == "session" &&
    valid_cookie_session(session, host, audience, config, @async.now()) &&
    header(request.headers, "Authorization") == Some("Bearer \{session.bearer}") else {
    return send_error(connection, 401, "browser-bearer-rejected")
  }
  let refreshed = { ..session, last_used_unix_ms: @async.now(), }
  let wifi_trial_request = path == "/v1/auth/wifi-trial:redeem"
  if wifi_trial_request &&
    (
      audience != Enterprise ||
      request.meth != Post ||
      !wifi_trial_source_allowed(config, request.headers)
    ) {
    return send_error(connection, 403, "guest-wifi-required")
  }
  store.replace(session_id, refreshed)
  let cookie_reference = encode_cookie_reference(
    session_id,
    config.cookie_secret(audience),
  )
  proxy_request(
    request,
    reader,
    connection,
    config.control_endpoint,
    authorization="Bearer \{session.bearer}",
    no_store=true,
    response_cookie=browser_cookie(
      config.cookie_name_for_host(audience, host),
      cookie_reference,
      (session.expires_unix_ms - @async.now()) / 1000L,
      secure=config.browser_secure(),
    ),
    additional_headers=if wifi_trial_request {
      wifi_trial_assertion_headers(
        config.assertion_secret,
        session.bearer,
        @async.now(),
      )
    } else {
      Map([])
    },
  )
}

///|
async fn handle_proxy(
  store : GatewaySessionStore,
  config : GatewayConfig,
  request : @http.Request,
  reader : &@io.Reader,
  connection : @http.ServerConnection,
) -> Unit {
  if request.meth == Get && request.path == "/health" {
    if store.ping() {
      return send_body(connection, 200, "ok\n", "text/plain; charset=utf-8")
    }
    return send_error(connection, 503, "identity-session-store-unavailable")
  }
  guard host_and_audience(config, request) is Some((host, audience)) else {
    return send_error(connection, 400, "untrusted-browser-host")
  }
  let path = request_path(request.path)
  if request.meth == Get && request.path == "/" {
    let location = config.public_ui_path(audience)
    connection.send_response(302, "Found", extra_headers={
      "Location": location,
      "Cache-Control": "no-store",
      "Content-Length": "0",
    })
    return connection.end_response()
  }
  match path {
    "/auth/oidc/start" =>
      handle_oidc_start(store, config, request, connection, host, audience)
    "/auth/oidc/callback" =>
      handle_oidc_callback(store, config, request, connection, host, audience)
    "/auth/password" =>
      handle_password_login(
        store, config, request, reader, connection, host, audience,
      )
    "/auth/register" =>
      handle_registration(
        store, config, request, reader, connection, host, audience,
      )
    "/auth/session" =>
      handle_browser_session(store, config, request, connection, host, audience)
    "/auth/logout" =>
      handle_logout(store, config, request, reader, connection, host, audience)
    _ if path.has_prefix("/auth/") =>
      send_error(connection, 404, "route-not-found")
    _ if path.has_prefix("/v1/") &&
      canonical_api_path(request.path) is Some(canonical) &&
      enterprise_machine_request_allowed(
        audience,
        request.meth,
        canonical,
        request.headers,
      ) =>
      proxy_request(
        request,
        reader,
        connection,
        config.control_endpoint,
        authorization?=header(request.headers, "Authorization"),
        no_store=true,
      )
    _ if path.has_prefix("/v1/") =>
      handle_api_proxy(
        store, config, request, reader, connection, host, audience,
      )
    _ =>
      proxy_request(
        request,
        reader,
        connection,
        config.ui_upstream(audience),
        no_store=false,
      )
  }
}

///|
async fn handle_relay(
  config : GatewayConfig,
  request : @http.Request,
  reader : &@io.Reader,
  connection : @http.ServerConnection,
) -> Unit {
  if request.meth == Get && request.path == "/health" {
    return send_body(connection, 200, "ok\n", "text/plain; charset=utf-8")
  }
  guard request.meth == Post &&
    (
      request.path == "/v1/auth/register" ||
      request.path == "/v1/auth/session:exchange"
    ) &&
    header(request.headers, "Content-Type") is Some(content_type) &&
    content_type.has_prefix("application/json") &&
    relay_identity_headers(request.headers) is Some(headers) else {
    return send_error(connection, 404, "relay-route-rejected")
  }
  let body = reader.read_all().binary()
  guard body.length() <= 256 else {
    return send_error(connection, 413, "relay-body-too-large")
  }
  let (response, response_body) = post_internal(
    config.control_endpoint,
    request.path,
    @utf8.decode(body),
    headers,
  )
  send_body(
    connection,
    response.code,
    response_body,
    "application/json; charset=utf-8",
    headers={ "Cache-Control": "no-store" },
  )
}
