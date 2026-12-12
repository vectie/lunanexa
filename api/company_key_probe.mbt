///|
fn company_key_probe_body(model : String, stream : Bool) -> String {
  let body : Json = {
    "model": model,
    "messages": [
      {
        "role": "user",
        "content": "What is 2 + 2? Reply with the number 4 only.",
      },
    ],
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
fn company_key_probe_stream_answer(raw : String, model~ : String = "") -> Bool {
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
      { "choices": [{ "finish_reason": "stop", .. }], .. } => stopped = true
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
  done && stopped && answer.to_string().trim() == "4"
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
    ) else {
    return api_error(
      403, "PublicModelProbeScope", "model access is unavailable for this key", false,
    )
  }
  let now = @async.now()
  let base = config.public_api_base_url
  let origin = base[:base.length() - "/user/v1".length()].to_owned()
  let discover = credential.scopes.contains(ModelList)
  let passed : Array[String] = []
  let mut stage = if discover { "models" } else { "completion" }
  let mut status = 0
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
      for stream in [false, true] {
        stage = if stream { "stream" } else { "completion" }
        status = 0
        status = client.post(
            "/user/v1/chat/completions",
            company_key_probe_body(model, stream),
            extra_headers=headers,
          ).code
        guard status == 200 else { fail("public request rejected") }
        let raw = key_probe_response(client)
        guard (if stream {
          company_key_probe_stream_answer(raw, model~)
        } else {
          company_key_probe_answer(raw, model)
        }) else {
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
    "discovery": Json(discover),
    "elapsed_ms": Json((@async.now() - now).max(0L)),
  })
}

///|
fn company_key_probe_answer(raw : String, model : String) -> Bool {
  let event = @json.parse(raw) catch { _ => return false }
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
  answer.trim() == "4" &&
  !(event is { "error": _, .. })
}
