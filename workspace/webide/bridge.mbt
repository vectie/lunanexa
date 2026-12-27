///|
fn random_token() -> String raise BridgeError {
  let bytes = Bytes::make(32, 0)
  if fill_secure_random(bytes) != 0 {
    raise UpstreamUnavailable
  }
  @crypto.bytes_to_hex_string(bytes)
}

///|
#borrow(output)
extern "c" fn fill_secure_random(output : Bytes) -> Int32 = "lunanexa_webide_secure_random"

///|
async fn read_bounded(reader : &@io.Reader, limit : Int32) -> Bytes {
  let output = Buffer()
  let mut size = 0
  while reader.read_some(max_len=8192) is Some(bytes) {
    size += bytes.length()
    if size > limit {
      raise BridgeError::RequestTooLarge
    }
    output.write_bytesview(bytes)
  }
  output.to_bytes()
}

///|
fn response_headers(content_type : String) -> @http.Headers {
  {
    "content-type": content_type,
    "cache-control": "no-store",
    "referrer-policy": "no-referrer",
    "x-content-type-options": "nosniff",
    "x-frame-options": "DENY",
    "cross-origin-resource-policy": "same-origin",
  }
}

///|
/// Only content-named build outputs may be reused without revalidation. In
/// particular a workspace path ending in .js is not necessarily a bundle.
fn fingerprinted_bundle(client_id : String, path : String) -> Bool {
  guard (client_id == "desktop-workspace" || client_id == "moonrobo") &&
    path.has_prefix("/assets/") else {
    return false
  }
  let end = if path.has_suffix(".js") {
    path.length() - 3
  } else if path.has_suffix(".css") {
    path.length() - 4
  } else {
    return false
  }
  end > 17 &&
  path[end - 9] == '-' &&
  path[8:end].all(c => c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '_' | '-'))
}

///|
fn revalidated_bundle(client_id : String, path : String) -> Bool {
  client_id == "moontown" &&
  [
    "/main.js", "/styles.css", "/bootstrap.js", "/landmark-studio/town-map.js", "/landmark-studio/town-map.css",
  ].contains(path.split("?").next().unwrap_or("").to_owned())
}

///|
fn proxied_response_headers(
  client_id : String,
  path : String,
  content_type : String,
) -> @http.Headers {
  let headers = response_headers(content_type)
  // Only the aggregate, read-only counter view may appear in the portal.
  if client_id == "desktop-workspace" &&
    path == "/api/desktop/moongate-stats/view" {
    headers["x-frame-options"] = "SAMEORIGIN"
  }
  headers
}

///|
async fn reply(
  connection : @http.ServerConnection,
  code : Int32,
  message : String,
) -> Unit {
  connection.send_response(
    code,
    "WebIDE",
    extra_headers=response_headers("text/plain; charset=utf-8"),
  )
  connection.write_string(message)
  connection.end_response()
}

///|
async fn reply_unauthorized(
  request : @http.Request,
  connection : @http.ServerConnection,
) -> Unit {
  let message = "Launch this workspace again from your portal."
  if request.path.has_prefix("/api/") {
    connection.send_response(
      401,
      "WebIDE",
      extra_headers=response_headers("application/json; charset=utf-8"),
    )
    connection.write_string(({ "message": message } : Json).stringify())
    connection.end_response()
  } else {
    reply(connection, 401, message)
  }
}

///|
fn Bridge::browser_cookie(
  self : Bridge,
  value : String,
  challenge : Bool,
  age : Int64,
) -> @http.Cookie {
  Cookie(
    self.cookie_name(challenge),
    value,
    path="/",
    max_age=age,
    secure=self.config.public_origin.has_prefix("https://"),
    http_only=true,
    extensions=["SameSite=Strict"],
  )
}

///|
fn Bridge::prune(self : Bridge, now : Int64) -> Unit {
  for key, session in self.sessions.copy() {
    if session.grant.expires_unix_ms <= now {
      self.sessions.remove(key)
    }
  }
  for key, expiry in self.challenges.copy() {
    if expiry <= now {
      self.challenges.remove(key)
    }
  }
}

///|
async fn Bridge::connect_page(
  self : Bridge,
  connection : @http.ServerConnection,
) -> Unit {
  self.prune(@async.now())
  if self.challenges.length() >= self.config.maximum_sessions {
    return reply(
      connection, 429, "Too many pending launches. Try again shortly.",
    )
  }
  let nonce = random_token()
  self.challenges[nonce] = @async.now() + 120000L
  let headers = response_headers("text/html; charset=utf-8")
  headers["content-security-policy"] = "default-src 'none'; script-src 'nonce-\{nonce}'; connect-src 'self'; base-uri 'none'; frame-ancestors 'none'; form-action 'none'"
  connection.send_response(200, "OK", extra_headers=headers, cookies=[
    self.browser_cookie(nonce, true, 120L),
  ])
  let app_name = match self.config.client_id {
    "desktop-workspace" => "MoonDesk"
    "moonrobo" => "MoonRobo"
    "moontown" => "MoonTown"
    _ => "ComfyUI"
  }
  let connecting = if self.config.client_id == "comfyui" {
    "Connecting your isolated workspace…"
  } else {
    "正在连接你的独立 \{app_name} 工作空间…"
  }
  let base = self.public_base_path
  // The handoff stays in the fragment until this same-origin POST. Remove it
  // before any network action, never reflect provider diagnostics or secrets.
  let page =
    $|<!doctype html><html lang="zh-CN"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Open \{app_name}</title>
    $|<main><h1>打开 \{app_name}</h1><p role="status" id="status">\{connecting}</p><p>如果连接失败，请返回用户门户重新点击「打开工作台」。</p></main>
    $|<script nonce="\{nonce}" data-connect="\{base}/connect" data-controls="\{base}/workspace-control" data-home="\{base}/">\{workspace_bridge_bundle}</script></html>
  connection.write_string(page)
  connection.end_response()
}

///|
#derive(FromJson)
priv struct ConnectRequest {
  handoff_code : String
}

///|
async fn Bridge::connect(
  self : Bridge,
  request : @http.Request,
  body : &@io.Reader,
  connection : @http.ServerConnection,
) -> Unit {
  guard cookie(request.headers, self.cookie_name(true)) is Some(challenge) &&
    header(request.headers, "x-webide-csrf") == Some(challenge) else {
    raise BridgeError::Unauthorized
  }
  // Log only a fixed stage label. Upstream exceptions may contain credentials,
  // prompts, filesystem paths, or private service addresses.
  let mut stage = "request parsing"
  errdefer eprintln("WebIDE launch failed during " + stage)
  let payload : ConnectRequest = @json.from_json(
    @json.parse(@utf8.decode(read_bounded(body, 2048))),
  )
  if !payload.handoff_code.has_prefix("lnxc_") ||
    payload.handoff_code.length() > 256 ||
    !valid_atom(payload.handoff_code) {
    raise BridgeError::Unauthorized
  }
  let queued = @async.now()
  self.mutex.acquire()
  defer self.mutex.release()
  self.prune(@async.now())
  guard self.challenges.get(challenge) is Some(_) else {
    raise BridgeError::Unauthorized
  }
  self.challenges.remove(challenge)
  if self.sessions.length() >= self.config.maximum_sessions {
    raise BridgeError::CapacityExceeded
  }
  stage = "controller redemption"
  let started = @async.now()
  let grant = (self.redeem)(payload.handoff_code)
  let redeemed = @async.now()
  stage = "grant validation"
  if !self.valid_grant(grant, @async.now()) || !(self.authorize)(grant) {
    raise BridgeError::InvalidGrant
  }
  self.check_browser(grant, request.headers)
  let id = workspace_id(grant)
  stage = "workspace provisioning"
  let validated = @async.now()
  let backend = (self.provision)(id, grant)
  let provisioned = @async.now()
  if !(backend.http_url.has_prefix("http://") ||
    backend.http_url.has_prefix("https://")) ||
    !(backend.websocket_url.has_prefix("ws://") ||
    backend.websocket_url.has_prefix("wss://")) {
    raise BridgeError::InvalidConfiguration
  }
  let session = random_token()
  // A browser has one active identity, just like the portal. Close its old
  // WebSockets through the periodic session check when switching workspaces.
  match cookie(request.headers, self.cookie_name(false)) {
    Some(old) => self.sessions.remove(old)
    None => ()
  }
  self.sessions[session] = { grant, backend, }
  connection.send_response(
    204,
    "Connected",
    extra_headers=response_headers("text/plain"),
    cookies=[
      self.browser_cookie(
        session,
        false,
        (grant.expires_unix_ms - @async.now()) / 1000L,
      ),
      self.browser_cookie("", true, 0L),
    ],
  )
  connection.end_response()
  // Fixed dimensions only. No subject, session, workspace or request data.
  eprintln(
    "WebIDE connect ms wait=\{started - queued} redeem=\{redeemed - started} validate=\{validated - redeemed} provision=\{provisioned - validated} total=\{@async.now() - queued}",
  )
}

///|
async fn Bridge::session(self : Bridge, token : String) -> Session {
  guard self.sessions.get(token) is Some(session) &&
    session.grant.expires_unix_ms > @async.now() else {
    self.sessions.remove(token)
    raise BridgeError::Unauthorized
  }
  if !self.authorize_session(token, session.grant) {
    self.sessions.remove(token)
    raise BridgeError::Unauthorized
  }
  if !self.sessions.contains(token) ||
    session.grant.expires_unix_ms <= @async.now() {
    raise BridgeError::Unauthorized
  }
  session
}

///|
async fn Bridge::moontown_scope_script(
  _self : Bridge,
  session : Session,
  connection : @http.ServerConnection,
) -> Unit {
  let headers = response_headers("text/javascript; charset=utf-8")
  headers["cache-control"] = "no-store"
  connection.send_response(200, "OK", extra_headers=headers)
  connection.write_string(
    workspace_scope_bundle.replace(
      old="\"__ACCOUNT_SCOPE__\"",
      new=Json::string(workspace_id(session.grant)).stringify(),
    ),
  )
  connection.end_response()
}

///|
async fn Bridge::workspace_controls(
  self : Bridge,
  connection : @http.ServerConnection,
) -> Unit {
  let headers = response_headers("text/html; charset=utf-8")
  let nonce = random_token()
  let base = self.public_base_path
  headers["content-security-policy"] = "default-src 'none'; script-src 'nonce-\{nonce}'; connect-src 'self'; form-action 'none'; base-uri 'none'; frame-ancestors 'none'"
  connection.send_response(200, "OK", extra_headers=headers)
  connection.write_string(
    if self.stop is Some(_) {
      let page =
        $|<!doctype html><html lang="zh-CN"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>管理工作台</title>
        $|<main><h1>管理我的工作台</h1><p>停止仅关闭当前账户的运行容器；已保存的工作文件不会删除。重新打开时请从用户门户再次点击「打开工作台」。</p><button type="button" id="stop">确认停止工作台</button><p role="status" id="status"></p><p><a href="\{base}/">返回工作台</a></p></main>
        $|<script nonce="\{nonce}" data-stop="\{base}/workspace-control/stop">\{workspace_bridge_bundle}</script></html>
      page
    } else {
      "<!doctype html><html lang=\"zh-CN\"><meta charset=\"utf-8\"><title>管理工作台</title><main><h1>暂不可停止</h1><p>这个工作台尚未接入受管停止能力，请联系管理员。</p><p><a href=\"\{base}/\">返回工作台</a></p></main></html>"
    },
  )
  connection.end_response()
}

///|
async fn Bridge::stop_workspace(
  self : Bridge,
  session : Session,
  connection : @http.ServerConnection,
) -> Unit {
  guard self.stop is Some(stop) else {
    return reply(connection, 503, "Workspace stop is not configured.")
  }
  let id = workspace_id(session.grant)
  stop(id)
  self.mutex.acquire()
  defer self.mutex.release()
  for key, value in self.sessions.copy() {
    if workspace_id(value.grant) == id {
      self.sessions.remove(key)
    }
  }
  let headers = response_headers("text/html; charset=utf-8")
  headers["content-security-policy"] = "default-src 'none'; base-uri 'none'; frame-ancestors 'none'"
  connection.send_response(200, "Stopped", extra_headers=headers, cookies=[
    self.browser_cookie("", false, 0L),
  ])
  connection.write_string(
    "<!doctype html><html lang=\"zh-CN\"><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"><title>工作台已停止</title><main><h1>工作台已停止</h1><p>当前运行容器已停止，保存的工作文件仍在。需要继续时，请返回用户门户重新打开。</p></main></html>",
  )
  connection.end_response()
}

///|
async fn Bridge::proxy_http(
  self : Bridge,
  session : Session,
  request : @http.Request,
  body : &@io.Reader,
  connection : @http.ServerConnection,
  response_started : Ref[Bool],
) -> Unit {
  let headers : @http.Headers = Map([])
  // Never forward browser cookies, Authorization, Host, forwarded identity or
  // hop-by-hop headers. The personal desktop sees only the private gateway's
  // service origin, not the browser's public origin or session secret.
  for name in ["content-type", "accept", "range"] {
    match header(request.headers, name) {
      Some(value) => headers[name] = value
      None => ()
    }
  }
  let asset_get = request.meth == Get && !headers.contains("range")
  let revalidate = asset_get &&
    revalidated_bundle(self.config.client_id, request.path)
  if revalidate {
    // Explicit negotiation keeps the upstream's precompressed representation
    // intact. Otherwise the HTTP client inflates it before ingress compresses it again.
    headers["accept-encoding"] = header(request.headers, "accept-encoding").unwrap_or(
      "identity",
    )
    if header(request.headers, "if-none-match") is Some(tag) {
      headers["if-none-match"] = tag
    }
  }
  let miniapp_request = self.config.client_id == "moontown" &&
    request.path.has_prefix("/miniapp/")
  if miniapp_request {
    for name in ["x-miniapp-session", "x-moondesk-transport-id"] {
      match header(request.headers, name) {
        Some(value) => headers[name] = value
        None => ()
      }
    }
  }
  if self.config.client_id == "desktop-workspace" ||
    self.config.client_id == "moonrobo" ||
    self.config.client_id == "moontown" {
    headers["origin"] = session.backend.http_url
  }
  let payload = read_bounded(body, self.config.maximum_request_bytes)
  if self.config.client_id == "moontown" {
    headers["content-length"] = payload.length().to_string()
  }
  let upstream_origin = if miniapp_request &&
    session.backend.http_url.has_suffix(":8188") {
    session.backend.http_url[:session.backend.http_url.length() - 5].to_owned() +
    ":8189"
  } else {
    session.backend.http_url
  }
  let upstream = @http.Client(upstream_origin)
  defer upstream.close()
  upstream.request(request.meth, request.path, extra_headers=headers)
  upstream.write(payload)
  let response = upstream.end_request()
  // Redirects can expose an internal endpoint or move the browser outside the
  // authenticated gateway. ComfyUI's accepted API/static routes don't need them.
  if response.code >= 300 && response.code < 400 && response.code != 304 {
    raise BridgeError::UpstreamUnavailable
  }
  let outgoing = proxied_response_headers(
    self.config.client_id,
    request.path,
    header(response.headers, "content-type").unwrap_or(
      "application/octet-stream",
    ),
  )
  if revalidate {
    outgoing["vary"] = "Accept-Encoding"
    if header(response.headers, "content-encoding") is Some(encoding) {
      outgoing["content-encoding"] = encoding
    }
    if (response.code == 200 || response.code == 304) &&
      header(response.headers, "etag") is Some(tag) {
      outgoing["etag"] = tag
      outgoing["cache-control"] = "private, no-cache"
    }
  } else if asset_get &&
    response.code == 200 &&
    fingerprinted_bundle(self.config.client_id, request.path) &&
    header(response.headers, "content-type") is Some(mime) &&
    ["application/javascript", "text/javascript", "text/css"].contains(
      mime.split(";").next().unwrap_or("").trim().to_owned(),
    ) {
    outgoing["cache-control"] = "private, max-age=31536000, immutable"
  }
  for name in ["content-range", "accept-ranges"] {
    match header(response.headers, name) {
      Some(value) => outgoing[name] = value
      None => ()
    }
  }
  response_started.val = true
  connection.send_response(response.code, "WebIDE", extra_headers=outgoing)
  if request.meth != Head {
    while upstream.read_some(max_len=65536) is Some(bytes) {
      connection.write(bytes)
    }
  }
  connection.end_response()
}

///|
async fn relay_socket(
  source : @websocket.Conn,
  target : @websocket.Conn,
  limit : Int32,
) -> Unit {
  while true {
    let message = source.recv()
    let data = read_bounded(message, limit)
    match message.kind {
      Text => target.send_text(@utf8.decode(data))
      Binary => target.send_binary(data)
    }
  }
}

///|
async fn Bridge::proxy_socket(
  self : Bridge,
  token : String,
  session : Session,
  request : @http.Request,
  connection : @http.ServerConnection,
) -> Unit {
  let upstream = @async.with_timeout(self.config.request_timeout_ms, () => {
    @websocket.Conn::connect(
      session.backend.websocket_url + request.path,
      headers=if self.config.client_id == "desktop-workspace" ||
        self.config.client_id == "moonrobo" ||
        self.config.client_id == "moontown" {
        { "origin": session.backend.http_url }
      } else {
        Map([])
      },
    )
  })
  defer upstream.close()
  let browser = @websocket.Conn::from_http_server(request, connection)
  defer browser.close()
  @async.any([
    () => {
      relay_socket(browser, upstream, self.config.maximum_socket_message_bytes)
    },
    () => {
      relay_socket(upstream, browser, self.config.maximum_socket_message_bytes)
    },
    () => {
      while true {
        @async.sleep(self.config.authorization_interval_ms)
        ignore(
          @async.with_timeout(self.config.request_timeout_ms, () => {
            let current = self.session(token)
            self.check_bound_browser(token, current.grant, request.headers)
          }),
        )
      }
    },
  ]) catch {
    _ =>
      // HTTP is already upgraded. Do not write an HTTP error into a socket.
      browser.send_close(
        code=PolicyViolation,
        reason="Workspace connection ended",
      ) catch {
        _ => ()
      }
  }
}

///|
/// Attach to the deployment's private HTTP listener. Long-lived WebSockets
/// renew authority independently; every HTTP request checks live authority.
pub async fn Bridge::handle(
  self : Bridge,
  request : @http.Request,
  body : &@io.Reader,
  connection : @http.ServerConnection,
) -> Unit {
  let response_started = Ref(false)
  let origin = self.config.public_origin
  let authority = origin[if origin.has_prefix("https://") { 8 } else { 7 }:].to_owned()
  if header(request.headers, "host") != Some(authority) ||
    header(request.headers, "origin").map_or(false, value => value != origin) ||
    (
      header(request.headers, "sec-fetch-site") == Some("cross-site") &&
      !(request.path == "/connect" && request.meth == Get)
    ) ||
    (
      request.meth != Get &&
      request.meth != Head &&
      header(request.headers, "origin") != Some(origin)
    ) {
    return reply(connection, 403, "Request origin rejected.")
  }
  try {
    if request.path == "/connect" && request.meth == Get {
      return @async.with_timeout(self.config.request_timeout_ms, () => {
        self.connect_page(connection)
      })
    }
    if request.path == "/connect" && request.meth == Post {
      return @async.with_timeout(self.config.request_timeout_ms, () => {
        self.connect(request, body, connection)
      })
    }
    guard cookie(request.headers, self.cookie_name(false)) is Some(token) else {
      raise BridgeError::Unauthorized
    }
    let session = @async.with_timeout(self.config.request_timeout_ms, () => {
      let current = self.session(token)
      self.check_bound_browser(token, current.grant, request.headers)
      current
    })
    if self.config.client_id == "moontown" &&
      request.path == "/platform-scope.js" &&
      request.meth == Get {
      return self.moontown_scope_script(session, connection)
    }
    if request.path == "/workspace-control" && request.meth == Get {
      return self.workspace_controls(connection)
    }
    if request.path == "/workspace-control/stop" && request.meth == Post {
      return self.stop_workspace(session, connection)
    }
    if request.path == "/logout" && request.meth == Post {
      self.sessions.remove(token)
      connection.send_response(
        204,
        "Logged out",
        extra_headers=response_headers("text/plain"),
        cookies=[self.browser_cookie("", false, 0L)],
      )
      return connection.end_response()
    }
    if !allowed_path(
        request.meth,
        request.path,
        client_id=self.config.client_id,
      ) {
      return reply(
        connection, 403, "Route is not available in managed workspaces.",
      )
    }
    if self.handle_authorized is Some(handle) &&
      @async.with_timeout(self.config.request_timeout_ms, () => {
        handle(session.grant, request, connection)
      }) {
      return
    }
    if request.path.split("?").next() == Some("/ws") ||
      (
        (
          self.config.client_id == "desktop-workspace" ||
          self.config.client_id == "moonrobo" ||
          self.config.client_id == "moontown"
        ) &&
        header(request.headers, "upgrade") == Some("websocket")
      ) {
      if request.meth != Get ||
        header(request.headers, "origin") != Some(origin) {
        raise BridgeError::Unauthorized
      }
      self.proxy_socket(token, session, request, connection)
    } else {
      @async.with_timeout(self.config.request_timeout_ms, () => {
        self.proxy_http(session, request, body, connection, response_started)
      })
    }
  } catch {
    BridgeError::Unauthorized | BridgeError::InvalidGrant =>
      reply_unauthorized(request, connection)
    BridgeError::RequestTooLarge =>
      reply(connection, 413, "Workspace request exceeds its size limit.")
    BridgeError::CapacityExceeded =>
      reply(connection, 429, "Workspace capacity is temporarily full.")
    BridgeError::StorageBusy =>
      reply(
        connection, 409, "Your saved workspace is open in another delivery. Stop that workspace before opening this one.",
      )
    BridgeError::StorageMigrationRequired =>
      reply(
        connection, 409, "Your saved workspace requires a storage migration before it can open on this node or storage profile. Ask your administrator to migrate it; your files have not been replaced.",
      )
    BridgeError::StorageNotConfigured =>
      reply(
        connection, 503, "Shared workspace storage is not installed for this deployment. Ask your administrator to configure the shared storage profile before retrying.",
      )
    BridgeError::AuthorityUnavailable =>
      reply(
        connection, 503, "Workspace authorization is temporarily unavailable. Retry shortly.",
      )
    _ => {
      // Never log or return upstream errors: they may contain credentials,
      // prompts, filesystem paths or infrastructure addresses.
      // An interrupted video stream already has headers. A second HTTP response
      // would panic the sender and terminate every user's gateway connection.
      if !response_started.val {
        reply(
          connection, 502, "Workspace is not ready. Retry from your portal.",
        ) catch {
          _ => ()
        }
      }
      connection.close()
    }
  }
}
