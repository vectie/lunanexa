///|
/// The promoted LunaFlux Responses renderer publishes the terminal stop-prefix
/// tail separately. It is additional text, even when it repeats the last delta.
#derive(FromJson)
priv struct LunaFluxUsage {
  input_tokens : Int32
  cached_input_tokens : Int32
  output_tokens : Int32
  total_tokens : Int32
}

///|
priv struct LunaFluxStream {
  model : String
  limit : Int32
  mut id : String?
  mut completed : (LunaFluxUsage, String)?
  mut done : Bool
  mut deltas : Int32
}

///|
fn LunaFluxStream::new(model : String, limit : Int32) -> Self {
  { model, limit, id: None, completed: None, done: false, deltas: 0, }
}

///|
fn invalid_flux_stream() -> RemoteRuntimeError {
  InvalidUpstreamResponse("invalid LunaFlux stream")
}

///|
fn LunaFluxStream::usage(
  self : Self,
  value : Json,
) -> LunaFluxUsage raise RemoteRuntimeError {
  let usage : LunaFluxUsage = @json.from_json(value) catch {
    _ => raise invalid_flux_stream()
  }
  guard usage.cached_input_tokens >= 0 &&
    usage.input_tokens >= usage.cached_input_tokens &&
    usage.output_tokens >= self.deltas &&
    usage.output_tokens <= self.limit &&
    usage.input_tokens.to_int64() + usage.output_tokens.to_int64() ==
    usage.total_tokens.to_int64() else {
    raise invalid_flux_stream()
  }
  usage
}

///|
fn LunaFluxStream::consume(
  self : Self,
  line : Bytes,
  chat~ : Bool = false,
) -> String? raise RemoteRuntimeError {
  let text = @utf8.decode(line) catch { _ => raise invalid_flux_stream() }
  let trimmed = text.trim()
  if trimmed == "" {
    return None
  }
  guard !self.done && trimmed.has_prefix("data:") else {
    raise invalid_flux_stream()
  }
  let data = trimmed[5:].trim()
  if data == "[DONE]" {
    guard self.completed is Some(_) else { raise invalid_flux_stream() }
    self.done = true
    return None
  }
  guard self.completed is None else { raise invalid_flux_stream() }
  let event = @json.parse(data) catch { _ => raise invalid_flux_stream() }
  if chat {
    return self.consume_chat(event)
  }
  match event {
    {
      "type": "response.created",
      "response": {
        "id": String(id),
        "model": String(model),
        "status": "in_progress",
        ..
      },
      ..
    } if self.id is None && id != "" && model == self.model => {
      self.id = Some(id)
      None
    }
    {
      "type": "response.output_text.delta",
      "response_id": String(id),
      "output_index": 0,
      "content_index": 0,
      "delta": String(delta),
      ..
    } if self.id == Some(id) && self.deltas < self.limit => {
      self.deltas += 1
      Some(delta)
    }
    { "type": "response.usage", "response_id": String(id), "usage": usage, .. } if self.id ==
      Some(id) => {
      ignore(self.usage(usage))
      None
    }
    {
      "type": "response.completed",
      "response": {
        "id": String(id),
        "model": String(model),
        "status": "completed",
        "finish_reason": String(reason),
        "output_text": String(tail),
        "usage": usage,
        ..
      },
      ..
    } if self.id == Some(id) && model == self.model => {
      guard reason == "stop" || reason == "length" else {
        raise UpstreamFailed(code="runtime-incomplete", retryable=false)
      }
      self.completed = Some((self.usage(usage), reason))
      Some(tail)
    }
    {
      "type": "response.failed",
      "response": { "id": String(id), "status": "failed", .. },
      ..
    } if self.id is None || self.id == Some(id) => {
      let (_, retryable) = responses_event_failed(event).unwrap()
      raise UpstreamFailed(code="runtime-failed", retryable~)
    }
    _ => raise invalid_flux_stream()
  }
}

///|
fn lunaflux_request_body(
  request : @contracts.WorkloadEnvelope,
  model : String,
  chat~ : Bool = false,
) -> Bytes raise RemoteRuntimeError {
  guard request.capability == TextGenerate &&
    request.resource_ceiling.max_output_units > 0 else {
    raise UnsupportedCapability
  }
  let input = if chat && request.payload is { "messages": messages, .. } {
    messages
  } else {
    responses_input(request.payload)
  }
  let fields : Map[String, Json] = {
    "model": Json::string(model),
    "stream": true,
  }
  if chat {
    fields["messages"] = lunaflux_chat_messages(input)
    fields["max_tokens"] = Json(request.resource_ceiling.max_output_units)
  } else {
    let text = match input {
      Array([{ "role": "user", "content": value, .. }]) => chat_content(value)
      _ => input
    }
    fields["input"] = lunaflux_responses_input(text)
    fields["max_output_tokens"] = Json(
      request.resource_ceiling.max_output_units,
    )
  }
  if request.payload is Object(payload) {
    match payload.get("tools") {
      None | Some(Null) | Some(Array([])) => ()
      _ => raise UnsupportedCapability
    }
    if payload.get("runtime_prefix_cache") is Some(True) ||
      payload.contains("tool_choice") ||
      payload.contains("parallel_tool_calls") {
      raise UnsupportedCapability
    }
    for
      key in ["temperature", "top_p", "top_k", "seed", "stop", "stop_token_ids"] {
      if payload.get(key) is Some(value) {
        fields[key] = value
      }
    }
  }
  @utf8.encode(Json::object(fields).stringify())
}

///|
/// Read bounded byte slices so a missing newline cannot bypass either budget.
/// The controller owns deadlines and closes the transport on cancellation.
async fn OpenAiTextRuntime::invoke_lunaflux(
  self : Self,
  route : LunaFluxRoute,
  request : @contracts.WorkloadEnvelope,
  node_id : String,
  on_chunk : async (Json) -> Unit,
) -> RuntimeInvocationResult {
  guard node_id == route.node_id &&
    request.model_selector == route.model_alias &&
    !self.text_chat_completions &&
    !self.hosted_chat &&
    !self.prefix_cache_isolation &&
    !self.disable_thinking &&
    self.served_model_name is None else {
    raise InvalidNodeRouting("LunaFlux request differs from signed route")
  }
  let body = lunaflux_request_body(request, route.served_model, chat=route.chat)
  let headers : @http.Headers = {
    "Content-Type": "application/json",
    "Content-Length": body.length().to_string(),
    "Accept": "text/event-stream",
    "Authorization": "Bearer \{self.credential_value}",
  }
  let stream = @http.post_stream(self.endpoint, headers~)
  defer stream.close()
  stream.write(body)
  let response = stream.end_request()
  guard response.code == 200 else {
    raise UpstreamRejected(
      status=response.code,
      body="LunaFlux request rejected",
    )
  }
  guard response.headers.get("Content-Type") is Some(content_type) &&
    content_type.split(";").next() == Some("text/event-stream") else {
    raise invalid_flux_stream()
  }
  let state = LunaFluxStream::new(
    route.served_model,
    request.resource_ceiling.max_output_units,
  )
  let chunks : Array[Json] = []
  let output_text : Array[String] = []
  let line = @buffer.Buffer(capacity=512)
  let mut total = 0
  while stream.read_some(max_len=8192) is Some(bytes) {
    total += bytes.length()
    guard total <= self.maximum_response_bytes else {
      raise invalid_flux_stream()
    }
    let mut start = 0
    for index in 0..<bytes.length() {
      if bytes[index] != b'\n' {
        continue
      }
      guard line.length() + index - start <= self.maximum_event_bytes else {
        raise invalid_flux_stream()
      }
      line.write_bytesview(bytes[start:index])
      let delta = state.consume(line.to_bytes(), chat=route.chat)
      line.reset()
      start = index + 1
      if delta is Some(value) && value != "" {
        let chunk : Json = { "text_delta": value }
        chunks.push(chunk)
        output_text.push(value)
        on_chunk(chunk)
      }
    }
    guard line.length() + bytes.length() - start <= self.maximum_event_bytes else {
      raise invalid_flux_stream()
    }
    line.write_bytesview(bytes[start:])
  }
  guard state.done &&
    line.is_empty() &&
    state.completed is Some((usage, reason)) &&
    (request.data_policy.allow_cache || usage.cached_input_tokens == 0) else {
    raise invalid_flux_stream()
  }
  {
    output: {
      "output_text": output_text.join(""),
      "finish_reason": reason,
      "chunks": chunks,
      "cached_input_tokens": usage.cached_input_tokens,
    },
    artifact_digest: self.artifact_digest,
    runtime_version: self.runtime_version,
    input_units: usage.input_tokens,
    output_units: usage.output_tokens,
  }
}
