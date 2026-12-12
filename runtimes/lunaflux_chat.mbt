///|
/// Keep roles separate. The approved LunaFlux launch policy owns the model's
/// template, including its assistant cue and token accounting.
fn lunaflux_chat_messages(input : Json) -> Json raise RemoteRuntimeError {
  if input is String(text) && text != "" {
    return [{ "role": "user", "content": text }]
  }
  guard input is Array(messages) &&
    !messages.is_empty() &&
    messages.length() <= 64 else {
    raise UnsupportedCapability
  }
  let result : Array[Json] = []
  let mut next = "user"
  for index, item in messages {
    guard item is Object(fields) &&
      fields.length() == 2 &&
      item is { "role": String(role), "content": content, .. } &&
      (role == next || (index == 0 && role == "system")) &&
      chat_content(content) is String(text) &&
      text != "" else {
      raise UnsupportedCapability
    }
    result.push({ "role": role, "content": text })
    next = if role == "user" { "assistant" } else { "user" }
  }
  guard next == "assistant" else { raise UnsupportedCapability }
  Json::array(result)
}

///|
fn LunaFluxStream::chat_usage(
  self : Self,
  raw : Json,
) -> LunaFluxUsage raise RemoteRuntimeError {
  // The producer has a fixed launch-time scope. A shared chat route must
  // have reuse disabled. No tenant salt or tenant identifier crosses the wire.
  guard raw
    is {
      "prompt_tokens": input,
      "cached_tokens": 0,
      "completion_tokens": output,
      "total_tokens": total,
      ..
    } else {
    raise invalid_flux_stream()
  }
  self.usage({
    "input_tokens": input,
    "cached_input_tokens": 0,
    "output_tokens": output,
    "total_tokens": total,
  })
}

///|
fn LunaFluxStream::consume_chat(
  self : Self,
  event : Json,
) -> String? raise RemoteRuntimeError {
  guard event
    is {
      "id": String(id),
      "object": "chat.completion.chunk",
      "model": String(model),
      ..
    } &&
    model == self.model &&
    id != "" &&
    (self.id is None || self.id == Some(id)) else {
    raise invalid_flux_stream()
  }
  match event {
    { "error": { "type": "lunaflux_error", "retryable": retryable, .. }, .. } =>
      raise UpstreamFailed(code="runtime-failed", retryable=retryable is True)
    { "choices": [{ "delta": Object(delta), .. }], .. } if delta.length() != 1 =>
      raise invalid_flux_stream()
    {
      "choices": [
        {
          "index": 0,
          "delta": { "role": "assistant", .. },
          "finish_reason": Null,
          ..
        },
      ],
      ..
    } if self.id is None => {
      self.id = Some(id)
      None
    }
    {
      "choices": [
        {
          "index": 0,
          "delta": { "content": String(delta), .. },
          "finish_reason": Null,
          ..
        },
      ],
      ..
    } if self.id == Some(id) && self.deltas < self.limit => {
      self.deltas += 1
      Some(delta)
    }
    { "choices": [], "usage": usage, .. } if self.id == Some(id) => {
      ignore(self.chat_usage(usage))
      None
    }
    {
      "choices": [
        {
          "index": 0,
          "delta": { "content": String(tail), .. },
          "finish_reason": String(reason),
          ..
        },
      ],
      "usage": usage,
      ..
    } if self.id == Some(id) => {
      guard reason == "length" || reason == "stop" else {
        raise UpstreamFailed(code="runtime-incomplete", retryable=false)
      }
      self.completed = Some((self.chat_usage(usage), reason))
      Some(tail)
    }
    _ => raise invalid_flux_stream()
  }
}

///|
/// A verified chat binding for the scheduler. No credentials or verifier
/// material leave the runtime.
pub fn OpenAiTextRuntime::lunaflux_chat_replica(
  self : Self,
) -> (String, String, String, String)? {
  guard self.lunaflux_route is Some(route) &&
    route.chat &&
    !self.text_chat_completions &&
    !self.hosted_chat &&
    !self.prefix_cache_isolation &&
    !self.disable_thinking &&
    self.served_model_name is None else {
    return None
  }
  Some((route.node_id, route.origin, route.model_alias, route.served_model))
}
