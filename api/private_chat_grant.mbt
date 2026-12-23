///|
/// Per-deployment grant layered on a live, independently revocable enterprise
/// credential. Never persist a wider key scope or send the client key upstream.
#derive(FromJson)
priv struct PrivateChatGrant {
  key_id : String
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
) -> Json {
  let fields : Map[String, Json] = {
    "model": Json(chat.model),
    "messages": Json::array(chat.messages),
    "stream": Json(chat.stream.unwrap_or(false)),
    "max_tokens": Json(chat.max_tokens.unwrap_or(128)),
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
fn PrivateChatGrant::matches(
  g : PrivateChatGrant,
  a : @access.ApiAuthorization,
) -> Bool {
  a.key_id == g.key_id &&
  a.tenant_ref == g.tenant_ref &&
  a.organization_id == g.organization_id
}

///|
async fn ApiService::grant_active(
  self : ApiService,
  g : PrivateChatGrant,
  a : @access.ApiAuthorization,
) -> Bool {
  guard g.matches(a) &&
    self.access_store is Some(store) &&
    store.credential(a.key_id) is Some(key) &&
    key.allowed_models.contains(g.entitlement) &&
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
  let entitlement = Some(grant.entitlement)
  let tenant = Some(grant.tenant_ref)
  guard chat.model == grant.model &&
    self.api_key_check(headers, Inference, tenant, entitlement, false)
    is KeyAuthorized(candidate) &&
    self.grant_active(grant, candidate) else {
    send_listener_reply(connection, denied)
    return
  }
  if !grant.supports_request(chat) {
    send_listener_reply(
      connection,
      api_error(
        400, "InvalidRequest", "this model does not accept tools", false,
      ),
    )
    return
  }
  let cache = grant.capabilities is Some({ prompt_cache: Some(true), .. })
  let payload = private_chat_payload(chat, cache~)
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
    if cache {
      let owner : Json = [candidate, grant.model]
      upstream["X-LunaFlux-Cache-Scope"] = @crypto.bytes_to_hex_string(
        @crypto.sha256(@utf8.encode(owner.stringify())),
      )
    }
    let client = @http.Client(grant.origin, headers=upstream)
    defer client.close()
    guard self.api_key_check(headers, Inference, tenant, entitlement, true)
      is KeyAuthorized(used) &&
      used == candidate else {
      send_listener_reply(connection, denied)
      return
    }
    @chatrelay.until_peer_closes(connection, () => {
      let result = @async.with_timeout(idle_ms, () => {
        client.post("/v1/chat/completions", payload.stringify())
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
      @async.with_timeout(idle_ms, () => {
        connection.send_response(code, reason(code), extra_headers={
          "Content-Type": content_type,
          "Cache-Control": "no-store",
          "X-Accel-Buffering": "no",
          "Connection": "close",
        })
        connection.flush()
      })
      while true {
        let more = @async.with_timeout(idle_ms, () => {
          guard client.read_some(max_len=8192) is Some(part) else {
            return false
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
