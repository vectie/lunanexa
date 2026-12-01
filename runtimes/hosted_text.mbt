///|
/// Builds a controller-side adapter from deployment configuration. Hosted
/// providers do not assert an OCI image or a managed model artifact.
pub fn OpenAiTextRuntime::hosted_chat(
  api_base : String,
  upstream_model : String,
  credential : String,
  offer_version : String,
) -> OpenAiTextRuntime raise RemoteRuntimeError {
  guard valid_endpoint(api_base, false) &&
    api_base.length() <= 2048 &&
    !api_base.contains_char('\\') &&
    !api_base.has_suffix("/") &&
    api_base.all(c => c >= '!' && c <= '~') else {
    raise InvalidUpstreamResponse(
      "hosted API requires a canonical HTTPS base URL",
    )
  }
  guard credential.length() > 0 &&
    credential.length() <= 4096 &&
    credential.all(c => c >= '!' && c <= '~') &&
    upstream_model.length() <= 256 &&
    upstream_model
    .split("/")
    .all(part => @contracts.valid_identifier(part.to_owned())) &&
    @contracts.valid_identifier(offer_version, maximum_length=128) else {
    raise InvalidUpstreamResponse("invalid hosted API binding")
  }
  let runtime = text_runtime(
    api_base + "/chat/completions",
    credential,
    offer_version,
    "",
    "",
    false,
  )
  {
    ..runtime,
    hosted_chat: true,
    text_chat_completions: true,
    served_model_name: Some(upstream_model),
  }
}

///|
fn OpenAiTextRuntime::hosted_request_id(
  self : OpenAiTextRuntime,
  request : @contracts.WorkloadEnvelope,
) -> String {
  let scope : Json = [
    "lunanexa.hosted-request.v1",
    request.tenant_ref,
    request.credential_scope,
    request.idempotency_key,
    request.model_selector,
  ]
  @crypto.bytes_to_hex_string(
    @crypto.hmac(
      @crypto.SHA256::new(),
      @utf8.encode(self.credential_value),
      @utf8.encode(scope.stringify()),
    ),
  )
}

///|
priv struct HostedSseReader {
  stream : @http.Client
  mut tail : BytesView
  mut remaining_bytes : Int32
}

///|
async fn HostedSseReader::next_line(
  self : HostedSseReader,
  maximum_line_bytes : Int32,
) -> String? {
  let line = @buffer.Buffer(capacity=256)
  for line_bytes = 0 {
    if self.tail.length() == 0 {
      match
        self.stream.read_some(max_len=(self.remaining_bytes + 1).min(8192)) {
        Some(chunk) => {
          self.remaining_bytes -= chunk.length()
          guard self.remaining_bytes >= 0 else {
            raise InvalidUpstreamResponse("hosted SSE response too large")
          }
          self.tail = chunk[:]
        }
        None => {
          if line_bytes == 0 {
            return None
          }
          return Some(@utf8.decode(line.to_bytes()))
        }
      }
    }
    let chunk = self.tail
    let mut end = 0
    while end < chunk.length() && chunk[end] != b'\n' {
      end += 1
    }
    guard line_bytes + end <= maximum_line_bytes else {
      raise InvalidUpstreamResponse("hosted SSE event too large")
    }
    line.write_bytesview(chunk[:end])
    if end < chunk.length() {
      self.tail = chunk[end + 1:]
      return Some(@utf8.decode(line.to_bytes()))
    }
    self.tail = chunk[end:]
    continue line_bytes + end
  }
}

///|
async fn read_hosted_chat_body(
  stream : @http.Client,
  maximum_bytes : Int32,
) -> String {
  let body = @buffer.Buffer(capacity=8192)
  for total = 0 {
    match stream.read_some(max_len=(maximum_bytes - total + 1).min(8192)) {
      None => return @utf8.decode(body.to_bytes())
      Some(chunk) => {
        let next = total + chunk.length()
        guard next <= maximum_bytes else {
          raise InvalidUpstreamResponse("hosted chat response too large")
        }
        body.write_bytesview(chunk[:])
        continue next
      }
    }
  }
}
