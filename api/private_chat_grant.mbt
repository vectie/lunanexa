///|
/// Only the original key uses the legacy entitlement. Named subjects issue
/// normal company keys for this alias and never inherit it through another key.
#derive(FromJson)
priv struct PrivateChatGrant {
  key_id : String
  subjects : Array[String]?
  tenant_ref : String
  organization_id : String
  entitlement : String
  model : String
  origin : String
  capabilities : PrivateChatCapabilities?
}

///|
/// Pin public capabilities with the deployed model. Listing a model must not
/// wait for the single-sequence engine to finish a long prompt.
#derive(FromJson)
priv struct PrivateChatCapabilities {
  image_input : Bool
  tool_calls : Bool?
  prompt_cache : Bool?
  max_input_tokens : Int32
  max_output_tokens : Int32
}

///|
const PrivateDefaultOutput = 32768

///|
/// The grant is an authorization ceiling. A version rollback can lower the
/// runtime ceiling without a controller restart or another GPU probe.
fn PrivateChatGrant::bounded(
  g : PrivateChatGrant,
  policy : Int32,
  runtime : Int32?,
) -> PrivateChatGrant {
  guard g.capabilities is Some(cap) else { return g }
  let upper = cap.max_output_tokens.min(policy).min(runtime.unwrap_or(policy))
  { ..g, capabilities: Some({ ..cap, max_output_tokens: upper, }), }
}

///|
async fn PrivateChatGrant::serving(
  g : PrivateChatGrant,
  policy : Int32,
) -> PrivateChatGrant {
  let runtime = if @env.get_env_var("LUNANEXA_RELEASE_DIR") is Some(dir) {
    read_release(dir).bind(v => v.max_output_tokens)
  } else {
    None
  }
  g.bounded(policy, runtime)
}

///|
fn PrivateChatGrant::model_description(g : PrivateChatGrant) -> Json {
  let entry : Map[String, Json] = {
    "id": Json(g.model),
    "object": "model",
    "owned_by": "lunanexa",
  }
  if g.capabilities is Some(cap) {
    entry["input_modalities"] = if cap.image_input {
      ["text", "image"]
    } else {
      ["text"]
    }
    if cap.tool_calls is Some(enabled) {
      entry["supports_tool_calls"] = Json(enabled)
    }
    if cap.prompt_cache is Some(true) {
      entry["supports_prompt_cache"] = true
    }
    entry["output_modalities"] = ["text"]
    entry["max_input_tokens"] = Json(cap.max_input_tokens)
    entry["default_output_tokens"] = Json(
      PrivateDefaultOutput.min(cap.max_output_tokens),
    )
    entry["max_output_tokens"] = Json(cap.max_output_tokens)
  }
  Json::object(entry)
}

///|
/// Preserve content arrays verbatim. The runtime owns image parsing, ordering
/// and the combined visual and text token budget.
fn private_chat_payload(
  chat : OpenAiChatRequest,
  cache~ : Bool = false,
  ceiling~ : Int32 = PrivateDefaultOutput,
) -> Json {
  let fields : Map[String, Json] = {
    "model": Json(chat.model),
    "messages": Json::array(chat.messages),
    "stream": Json(chat.stream.unwrap_or(false)),
    "max_tokens": Json(
      chat.max_tokens.unwrap_or(PrivateDefaultOutput.min(ceiling)),
    ),
  }
  // Only the authorized private route can opt in. The handle is opaque
  // and never belongs in reporting, metrics or generic runtime payloads.
  if cache {
    if chat.cache_prompt is Some(save) {
      fields["cache_prompt"] = Json(save)
    }
    if chat.prompt_cache_key is Some(key) {
      fields["prompt_cache_key"] = Json(key)
    }
  }
  if chat.tools is Some(tools) {
    fields["tools"] = Json::array(tools)
  }
  if chat.tool_choice is Some(choice) {
    fields["tool_choice"] = choice
  }
  if chat.parallel_tool_calls is Some(parallel) {
    fields["parallel_tool_calls"] = Json(parallel)
  }
  Json::object(fields)
}

///|
fn PrivateChatGrant::supports_request(
  g : PrivateChatGrant,
  chat : OpenAiChatRequest,
) -> Bool {
  g.capabilities is Some({ tool_calls: Some(true), .. }) ||
  (
    chat.tools.map_or(true, tools => tools.is_empty()) &&
    (chat.tool_choice is None || chat.tool_choice is Some(String("none"))) &&
    !chat.messages.any(m => {
      m is { "role": "tool", .. } || m is { "tool_calls": Array(_), .. }
    })
  )
}

///|
fn private_chat_grant() -> PrivateChatGrant? {
  guard @env.get_env_var("LUNANEXA_PRIVATE_CHAT_GRANT") is Some(raw) &&
    @env.get_env_var("LUNANEXA_PRIVATE_CHAT_TOKEN") is Some(token) &&
    token.length() >= 32 else {
    return None
  }
  let grant : PrivateChatGrant = @json.from_json(@json.parse(raw)) catch {
    _ => return None
  }
  guard grant.model != grant.entitlement &&
    @contracts.valid_identifier(grant.model) &&
    @contracts.valid_identifier(grant.entitlement) &&
    (
      grant.origin.has_prefix("http://127.0.0.1:") ||
      grant.origin.has_prefix("http://192.168.") ||
      grant.origin.has_prefix("https://")
    ) &&
    !grant.origin.contains("@") else {
    return None
  }
  Some(grant)
}

///|
fn PrivateChatGrant::allows_subject(
  g : PrivateChatGrant,
  tenant : String,
  organization : String,
  subject : String,
) -> Bool {
  tenant == g.tenant_ref &&
  organization == g.organization_id &&
  !subject.is_empty() &&
  g.subjects.map_or(false, ids => ids.contains(subject))
}

///|
fn private_chat_allowed(
  tenant : String,
  organization : String,
  subject : String,
  model : String,
) -> Bool {
  private_chat_grant() is Some(g) &&
  model == g.model &&
  g.allows_subject(tenant, organization, subject)
}

///|
fn PrivateChatGrant::scope_model(
  g : PrivateChatGrant,
  a : @access.ApiAuthorization,
) -> String {
  if a.key_id == g.key_id {
    g.entitlement
  } else {
    g.model
  }
}

///|
fn PrivateChatGrant::covers_scope(
  g : PrivateChatGrant,
  a : @access.ApiAuthorization,
  models : Array[String],
  sources : Map[String, String]?,
) -> Bool {
  let model = g.scope_model(a)
  g.matches(a) &&
  models.contains(model) &&
  sources.bind(pins => pins.get(model)).map_or(true, pin => pin == "company")
}

///|
async fn PrivateChatGrant::portal_model(
  g : PrivateChatGrant,
  input_bytes : Int32,
) -> Json {
  let ready = @async.with_timeout(4000, () => {
    let token = @env.get_env_var("LUNANEXA_PRIVATE_CHAT_TOKEN").unwrap()
    let client = @http.Client(g.origin, headers={
      "Authorization": "Bearer " + token,
    })
    defer client.close()
    client.get("/v1/models").code == 200 &&
    @json.parse(key_probe_response(client)) is { "data": Array(items), .. } &&
    items.any(item => item is { "id": String(id), .. } && id == g.model)
  }) catch {
    _ => false
  }
  let fields : Map[String, Json] = {
    "service_id": Json("private-" + g.model),
    "model_alias": Json(g.model),
    "state": if ready {
      "Running"
    } else {
      "Unavailable"
    },
    "can_stop": false,
    "can_switch": false,
    "ready": Json(ready),
  }
  if g.capabilities is Some(cap) {
    fields["context_window_tokens"] = Json(cap.max_input_tokens)
    fields["connection"] = {
      "context": cap.max_input_tokens,
      "input_bytes": input_bytes,
      "independent_input_tokens": cap.max_input_tokens,
      "output_tokens": cap.max_output_tokens,
      "image": cap.image_input,
      "tools": cap.tool_calls.unwrap_or(false),
    }
  }
  Json::object(fields)
}

///|
fn PrivateChatGrant::matches(
  g : PrivateChatGrant,
  a : @access.ApiAuthorization,
) -> Bool {
  (
    a.key_id == g.key_id ||
    g.allows_subject(a.tenant_ref, a.organization_id, a.subject_ref)
  ) &&
  a.tenant_ref == g.tenant_ref &&
  a.organization_id == g.organization_id
}

///|
async fn ApiService::grant_active(
  self : ApiService,
  g : PrivateChatGrant,
  a : @access.ApiAuthorization,
) -> Bool {
  guard self.access_store is Some(store) &&
    store.credential(a.key_id) is Some(key) &&
    g.covers_scope(a, key.allowed_models, key.model_sources) &&
    key.public_view().maximum_requests == 0L &&
    key.scopes.contains(Inference) else {
    return false
  }
  self.private_workspace_key_authorized(
    a.key_id,
    a.tenant_ref,
    a.subject_ref,
    @async.now(),
  )
}

///|
/// Registry entries identify a complete initial system message and its
/// tool definitions. The grant supplies the tenant, never a client hint.
fn template_scope(
  rules : String,
  org : String,
  model : String,
  messages : Array[Json],
  tools : Array[Json]?,
) -> String? {
  guard messages.length() >= 2 &&
    messages[0] is Object(first) &&
    first.length() == 2 &&
    first.get("role") == Some(Json("system")) &&
    first.get("content") is Some(String(content)) &&
    messages[1] is Object(next) &&
    next.get("role") == Some(Json("user")) else {
    return None
  }
  let template : Json = [model, content, Json::array(tools.unwrap_or([]))]
  let digest = @crypto.bytes_to_hex_string(
    @crypto.sha256(@utf8.encode(template.stringify())),
  )
  let domain = if rules.split(",").any(r => r == "public/" + digest) {
    "public"
  } else if rules.split(",").any(r => r == "company/" + digest) {
    "company/" + org
  } else {
    return None
  }
  Some(
    @crypto.bytes_to_hex_string(
      @crypto.sha256(@utf8.encode(domain + "/" + digest)),
    ),
  )
}

///|
/// An explicit conversation ID wins. Only deployments that have agreed
/// to per-conversation cache keys can use them as a fallback. Neither
/// value selects a principal, a cache namespace or a billing project.
fn private_chat_session(
  headers : Map[String, String],
  cache_key : String?,
  cache_affinity : Bool,
  scope : String,
) -> String? {
  let (source, value) = match header(headers, "X-Conversation-ID") {
    Some(id) => ("conversation", id)
    None if cache_affinity && cache_key is Some(id) => ("cache", id)
    _ => return None
  }
  guard !value.is_empty() && value.length() <= 256 else { return None }
  let session : Json = [scope, source, value]
  Some(
    @crypto.bytes_to_hex_string(
      @crypto.sha256(@utf8.encode(session.stringify())),
    ),
  )
}

///|
async fn ApiService::serve_private_chat(
  self : ApiService,
  grant : PrivateChatGrant,
  headers : Map[String, String],
  chat : OpenAiChatRequest,
  connection : @http.ServerConnection,
) -> Unit {
  let denied = api_error(
    401, "Unauthenticated", "active enterprise model grant required", false,
  )
  let tenant = Some(grant.tenant_ref)
  guard chat.model == grant.model &&
    self.api_key_check(headers, Inference, tenant, None, false)
    is KeyAuthorized(candidate) &&
    self.grant_active(grant, candidate) else {
    send_listener_reply(connection, denied)
    return
  }
  let entitlement = Some(grant.scope_model(candidate))
  if !grant.supports_request(chat) {
    send_listener_reply(
      connection,
      api_error(
        400, "InvalidRequest", "this model does not accept tools", false,
      ),
    )
    return
  }
  let policy = self.global_settings.request_budgets.openai_max_output_units
  let grant = grant.serving(policy)
  let ceiling = grant.capabilities.map_or(policy, cap => cap.max_output_tokens)
  if chat.max_tokens is Some(n) && n > ceiling {
    send_listener_reply(
      connection,
      api_error(
        400,
        "InvalidRequest",
        "max_tokens must be between 1 and \{ceiling} for this model",
        false,
      ),
    )
    return
  }
  let cache = grant.capabilities is Some({ prompt_cache: Some(true), .. })
  let payload = private_chat_payload(chat, cache~, ceiling~).stringify()
  let mut started = false
  // Limit stalled I/O, including a stalled downstream reader. The engine
  // sends SSE comments while prefilling, before any content is available.
  let idle_ms = 240000
  try {
    let token = @env.get_env_var("LUNANEXA_PRIVATE_CHAT_TOKEN").unwrap()
    let upstream : @http.Headers = {
      "Content-Type": "application/json",
      "Authorization": "Bearer " + token,
    }
    // Construct the namespace from the verified principal, never from a
    // caller-supplied header, chat field or the shared worker credential.
    let owner : Json = [candidate, grant.model]
    let scope = @crypto.bytes_to_hex_string(
      @crypto.sha256(@utf8.encode(owner.stringify())),
    )
    let affinity = @env.get_env_var("LUNANEXA_PRIVATE_CHAT_SESSION_HINT") ==
      Some("prompt_cache_key")
    let session = private_chat_session(
      headers,
      chat.prompt_cache_key,
      affinity,
      scope,
    )
    if cache {
      upstream["X-LunaFlux-Cache-Scope"] = scope
      if chat.cache_prompt != Some(false) &&
        @env.get_env_var("LUNANEXA_SHARED_PREFIXES") is Some(rules) &&
        template_scope(
          rules,
          grant.organization_id,
          grant.model,
          chat.messages,
          chat.tools,
        )
        is Some(id) {
        upstream["X-LunaFlux-Template"] = id
      }
      if session is Some(id) {
        upstream["X-LunaFlux-Session"] = id
      }
    }
    let queue = self.chat_queue
    if queue.draining() {
      send_listener_reply(
        connection,
        api_error(
          503, "ReleaseInProgress", "inference runtime is switching versions", true,
        ),
      )
      return
    }
    guard queue.join(
        candidate.key_id,
        session,
        @utf8.encode(payload).length(),
        @async.now(),
      )
      is Some(turn) else {
      send_listener_reply(
        connection,
        api_error(429, "QueueFull", "inference queue full", true),
      )
      return
    }
    defer queue.leave(turn)
    @chatrelay.until_peer_closes(connection, () => {
      guard @async.with_timeout_opt(210000, () => {
          queue.wait(turn, grant.origin, upstream, payload)
        })
        is Some(_) else {
        send_listener_reply(
          connection,
          api_error(503, "QueueTimeout", "inference queue timeout", true),
        )
        return
      }
      let wait_ms = @async.now() - turn.arrived
      // A grant or workspace may have expired while waiting. Recheck
      // immediately before consuming a request. Never charge estimates.
      guard self.grant_active(grant, candidate) &&
        self.api_key_check(headers, Inference, tenant, entitlement, true)
        is KeyAuthorized(used) &&
        used == candidate else {
        send_listener_reply(connection, denied)
        return
      }
      upstream["X-LunaFlux-Admission"] = "immediate"
      let client = @http.Client(grant.origin, headers=upstream)
      defer client.close()
      // An ordinary completion has no stream heartbeats before its headers.
      let first_response_ms = if chat.stream.unwrap_or(false) {
        idle_ms
      } else {
        idle_ms +
        100 * chat.max_tokens.unwrap_or(PrivateDefaultOutput.min(ceiling))
      }
      let result = @async.with_timeout(first_response_ms, () => {
        client.post("/v1/chat/completions", payload)
      })
      let code = result.code
      if code != 200 && code != 400 && code != 413 && code != 503 {
        fail("backend unavailable")
      }
      let content_type = if code == 200 && chat.stream.unwrap_or(false) {
        "text/event-stream"
      } else {
        "application/json"
      }
      started = true
      let resp_headers : @http.Headers = {
        "Content-Type": content_type,
        "X-LunaNexa-Queue-Ms": wait_ms.to_string(),
        "Cache-Control": "no-store",
        "X-Accel-Buffering": "no",
        "Connection": "close",
      }
      match sanitized_moon_trace_id(headers) {
        Some(trace_id) => resp_headers["X-Moon-Trace-ID"] = trace_id
        None => ()
      }
      @async.with_timeout(idle_ms, () => {
        connection.send_response(code, reason(code), extra_headers=resp_headers)
        connection.flush()
      })
      while true {
        let more = @async.with_timeout(idle_ms, () => {
          guard client.read_some(max_len=8192) is Some(part) else {
            return false
          }
          // Only real SSE data releases prefill credit. A heartbeat can
          // precede the first generated token by minutes.
          if !turn.decoding &&
            code == 200 &&
            chat.stream == Some(true) &&
            part[:].find(b"data:") is Some(_) {
            turn.decoding = true
            queue.last_first_ms = Some(@async.now() - turn.arrived)
            turn.pending_prefix = None
            queue.changed.broadcast()
          }
          connection.write(part)
          connection.flush()
          true
        })
        if !more {
          break
        }
      }
      @async.with_timeout(idle_ms, () => connection.end_response())
    })
  } catch {
    _ =>
      if started {
        connection.close()
      } else {
        send_listener_reply(
          connection,
          api_error(
            503, "RuntimeUnavailable", "private model unavailable", true,
          ),
        )
      }
  }
}

///|
fn sanitized_moon_trace_id(headers : Map[String, String]) -> String? {
  let raw = match headers.get("x-moon-trace-id") {
    Some(value) => value.trim().to_owned()
    None => ""
  }
  if raw == "" || raw.length() > 128 {
    return None
  }
  if raw.all(c => {
      c.is_ascii_alphabetic() ||
      c.is_ascii_digit() ||
      c == '-' ||
      c == '_' ||
      c == ':' ||
      c == '.'
    }) {
    Some(raw)
  } else {
    None
  }
}
