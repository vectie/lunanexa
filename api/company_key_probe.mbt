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
  }
  body.stringify()
}

///|
/// Match the real output instead of treating an HTTP error frame or an empty
/// stream as a successful inference request.
fn company_key_probe_stream_answer(raw : String) -> Bool {
  let answer = StringBuilder()
  let mut done = false
  let mut stopped = false
  for line in raw.split("\n") {
    if !line.has_prefix("data:") {
      continue
    }
    let data = line[5:].trim().to_owned()
    if data == "[DONE]" {
      done = true
      continue
    }
    let event = @json.parse(data) catch { _ => return false }
    match event {
      { "error": _, .. } => return false
      { "choices": [{ "finish_reason": "stop", .. }], .. } => stopped = true
      _ => ()
    }
    if event
      is { "choices": [{ "delta": { "content": String(text), .. }, .. }], .. } {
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
) -> HttpReply {
  guard self.client_launch_config is Some(config) &&
    config.public_api_base_url.has_prefix("https://") &&
    config.public_api_base_url.has_suffix("/user/v1") else {
    return api_error(
      503, "PublicModelProbeUnavailable", "the HTTPS company API address is not configured",
      true,
    )
  }
  if credential.allowed_models.length() != 2 ||
    !credential.scopes.contains(ModelList) ||
    !credential.scopes.contains(Inference) {
    return api_error(
      400, "PublicModelProbeScope", "select a key with two models and both model-list and inference scopes",
      false,
    )
  }
  let now = @async.now()
  let base = config.public_api_base_url
  let origin = base[:base.length() - "/user/v1".length()].to_owned()
  let mut stage = "models"
  let mut status = 0
  let mut model = ""
  @async.with_timeout(45000, () => {
    let client = @http.Client(origin)
    defer client.close()
    // This uses the machine API path and never forwards portal cookies
    // or browser fetch headers along with the selected credential.
    let headers : @http.Headers = {
      "Authorization": "Bearer " + secret,
      "Content-Type": "application/json",
    }
    let list = client.get("/user/v1/models", extra_headers=headers)
    status = list.code
    guard status == 200 &&
      @json.parse(key_probe_response(client)) is { "data": Array(models), .. } &&
      models.length() == 2 &&
      credential.allowed_models.all(alias_name => {
        models.any(item => item is { "id": String(id), .. } && id == alias_name)
      }) else {
      fail("public model scope differs")
    }
    for alias_name in credential.allowed_models {
      model = alias_name
      stage = "completion"
      status = 0
      let chat = client.post(
        "/user/v1/chat/completions",
        company_key_probe_body(model, false),
        extra_headers=headers,
      )
      status = chat.code
      guard status == 200 &&
        @json.parse(key_probe_response(client))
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
        answer.trim() == "4" else {
        fail("public completion failed")
      }
      stage = "stream"
      status = 0
      let sse = client.post(
        "/user/v1/chat/completions",
        company_key_probe_body(model, true),
        extra_headers=headers,
      )
      status = sse.code
      guard status == 200 &&
        company_key_probe_stream_answer(key_probe_response(client)) else {
        fail("public stream failed")
      }
    }
  }) catch {
    _ =>
      return json_reply(200, {
        "ok": false,
        "stage": stage,
        "status": Json(status),
        "model": model,
      })
  }
  json_reply(200, {
    "ok": true,
    "stage": "complete",
    "status": 200,
    "models": Json(credential.allowed_models),
    "elapsed_ms": Json((@async.now() - now).max(0L)),
  })
}
