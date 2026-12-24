///|
let verification_prompt = "What is 2 + 2? Reply with the number 4 only."

///|
fn verified_answer(answer : String) -> Bool {
  answer.trim() == "4"
}

///|
fn verified_candidate_output(value : Json) -> Bool {
  value is { "output_text": String(answer), "finish_reason": "stop", .. } &&
  verified_answer(answer) &&
  !(value is { "error": _, .. })
}

///|
/// Only transport the gateway's opaque reference, never an upstream error.
fn probe_reference(raw : String) -> String? {
  for part in raw.split("runtime-").drop(1) {
    if part.length() >= 16 {
      let suffix = part[:16].to_owned()
      if suffix
        .to_array()
        .all(c => (c >= '0' && c <= '9') || (c >= 'a' && c <= 'f')) &&
        (part.length() == 16 || [34, 32, 10, 13].contains(part[16].to_int())) {
        return Some("runtime-" + suffix)
      }
    }
  }
  None
}

///|
fn company_key_probe_body(model : String, stream : Bool) -> String {
  let body : Json = {
    "model": model,
    "messages": [{ "role": "user", "content": Json(verification_prompt) }],
    "temperature": 0,
    "reasoning_effort": "low",
    "max_tokens": 256,
    "stream": Json(stream),
    "lunanexa_probe": true,
  }
  body.stringify()
}

///|
/// Match the real output instead of treating an HTTP error frame or an empty
/// stream as a successful inference request.
fn company_key_probe_stream_answer(
  raw : String,
  model~ : String = "",
  evidence~ : DispatchEvidence = { revision: None, },
) -> Bool {
  let answer = StringBuilder()
  let mut done = false
  let mut stopped = false
  for line in raw.split("\n") {
    if !line.has_prefix("data:") {
      continue
    }
    let data = line[5:].trim().to_owned()
    if done {
      return false
    }
    if data == "[DONE]" {
      if !stopped {
        return false
      }
      done = true
      continue
    }
    let event = @json.parse(data) catch { _ => return false }
    if model != "" && event is { "model": String(id), .. } && id != model {
      return false
    }
    match event {
      { "error": _, .. } => return false
      { "choices": [{ "finish_reason": "stop", .. }], .. } => {
        if stopped {
          return false
        }
        stopped = true
        evidence.revision = release_fingerprint(event)
      }
      _ => ()
    }
    if event
      is { "choices": [{ "delta": { "content": String(text), .. }, .. }], .. } {
      if stopped &&
        text != "" &&
        !(event is { "choices": [{ "finish_reason": "stop", .. }], .. }) {
        return false
      }
      answer.write_string(text)
    }
  }
  done && stopped && verified_answer(answer.to_string())
}

///|
async fn key_probe_response(client : @http.Client) -> String {
  let buffer = Buffer()
  let mut size = 0
  while client.read_some(max_len=8192) is Some(chunk) {
    size += chunk.length()
    guard size <= 262144 else { fail("probe response limit exceeded") }
    buffer.write_bytesview(chunk[:])
  }
  @utf8.decode(buffer.to_bytes())
}

///|
async fn ApiService::test_company_api_key(
  self : ApiService,
  secret : String,
  credential : @access.ApiCredential,
  body : String,
  stream_only~ : Bool = false,
) -> HttpReply {
  guard self.client_launch_config is Some(config) &&
    config.public_api_base_url.has_prefix("https://") &&
    config.public_api_base_url.has_suffix("/user/v1") else {
    return api_error(
      503, "PublicModelProbeUnavailable", "the HTTPS company API address is not configured",
      true,
    )
  }
  let requested = @json.parse(body) catch { _ => Json::null() }
  guard requested is { "model": String(model), .. } &&
    credential.scopes.contains(Inference) &&
    credential.allowed_models.contains(model) &&
    !self.is_hosted_model(model) else {
    return api_error(
      400, "PublicModelProbeScope", "select one explicitly authorized company model",
      false,
    )
  }
  let headers : @http.Headers = {
    "Authorization": "Bearer " + secret,
    "Content-Type": "application/json",
  }
  // Preview without spending quota. The public requests still pass normal
  // admission and accounting. Never probe a hosted or personal trial offer.
  guard self.api_key_check(
      { "Authorization": "Bearer " + secret },
      Inference,
      None,
      Some(model),
      false,
    )
    is KeyAuthorized(authority) &&
    (
      self.shared_trial_authorized_key(authority, model) is Some(_) ||
      (
        self.private_workspace_key_authorized(
          credential.key_id,
          credential.tenant_ref,
          credential.subject_ref,
          @async.now(),
        ) &&
        (
          private_chat_allowed(
            credential.tenant_ref,
            authority.organization_id,
            credential.subject_ref,
            model,
          ) ||
          self.private_model_key_scope(
            credential.tenant_ref,
            [model],
            company_models=self
              .company_active_models(
                authority.tenant_ref,
                authority.organization_id,
              )
              .map(item => item.1.model_alias),
          )
        )
      )
    ) else {
    return api_error(
      403, "PublicModelProbeScope", "model access is unavailable for this key", false,
    )
  }
  let now = @async.now()
  let base = config.public_api_base_url
  let origin = base[:base.length() - "/user/v1".length()].to_owned()
  let discover = !stream_only && credential.scopes.contains(ModelList)
  let mut failure_ref : String? = None
  let passed : Array[String] = []
  let mut stage = if discover {
    "models"
  } else if stream_only {
    "stream"
  } else {
    "completion"
  }
  let mut status = 0
  let completion : DispatchEvidence = { revision: None, }
  let stream_result : DispatchEvidence = { revision: None, }
  let ok = try {
    @async.with_timeout(45000, () => {
      let client = @http.Client(origin)
      defer client.close()
      if discover {
        status = client.get("/user/v1/models", extra_headers=headers).code
        guard status == 200 &&
          @json.parse(key_probe_response(client))
          is { "data": Array(models), .. } &&
          models.any(item => item is { "id": String(id), .. } && id == model) else {
          fail("selected model is missing")
        }
        passed.push(stage)
      }
      for stream in (if stream_only { [true] } else { [false, true] }) {
        stage = if stream { "stream" } else { "completion" }
        status = 0
        status = client.post(
            "/user/v1/chat/completions",
            company_key_probe_body(model, stream),
            extra_headers=headers,
          ).code
        let raw = key_probe_response(client)
        guard status == 200 else {
          failure_ref = probe_reference(raw)
          fail("public request rejected")
        }
        guard (if stream {
          company_key_probe_stream_answer(raw, model~, evidence=stream_result)
        } else {
          company_key_probe_answer(raw, model, evidence=completion)
        }) else {
          failure_ref = probe_reference(raw)
          fail("incomplete answer")
        }
        passed.push(stage)
      }
    })
    true
  } catch {
    _ => false
  }
  json_reply(200, {
    "ok": Json(ok),
    "stage": if ok {
      Json("complete")
    } else {
      Json(stage)
    },
    "status": Json(status),
    "model": Json(model),
    "passed": Json(passed),
    "completion_revision": Json(completion.revision.unwrap_or("")),
    "stream_revision": Json(stream_result.revision.unwrap_or("")),
    "discovery": Json(discover),
    "stream_only": Json(stream_only),
    "case_ref": Json(failure_ref.unwrap_or("")),
    "elapsed_ms": Json((@async.now() - now).max(0L)),
  })
}

///|
fn release_fingerprint(event : Json) -> String? {
  guard event is { "system_fingerprint": String(tag), .. } &&
    tag.length() == 16 &&
    tag.to_array().all(c => c is ('0'..<='9' | 'a'..<='f')) else {
    return None
  }
  Some(tag)
}

///|
fn company_key_probe_answer(
  raw : String,
  model : String,
  evidence~ : DispatchEvidence = { revision: None, },
) -> Bool {
  let event = @json.parse(raw) catch { _ => return false }
  evidence.revision = release_fingerprint(event)
  event
  is {
    "model": String(id),
    "choices": [
      {
        "message": { "content": String(answer), .. },
        "finish_reason": "stop",
        ..
      },
    ],
    ..
  } &&
  id == model &&
  verified_answer(answer) &&
  !(event is { "error": _, .. })
}
