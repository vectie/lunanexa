///|
/// Keep deployment-owned verifier policy and raw HMAC key separate from
/// candidate material. No operator request can select a path or an origin.
async fn read_lunaflux_mount(path : String, limit : Int32) -> Bytes {
  guard path.has_prefix("/") && @fs.kind(path, follow_symlink=true) == Regular else {
    raise Failure("invalid LunaFlux deployment mount")
  }
  let file = @fs.open(path, mode=ReadOnly)
  defer file.close()
  let contents = @buffer.Buffer(capacity=limit.min(8192))
  while file.read_some(max_len=(limit + 1 - contents.length()).min(8192))
        is Some(chunk) {
    guard contents.length() + chunk.length() <= limit else {
      raise Failure("LunaFlux deployment input too large")
    }
    contents.write_bytesview(chunk[:])
  }
  contents.to_bytes()
}

///|
async fn load_lunaflux_runtime(
  policy_path : String,
  route_path : String,
  receipts_path : String,
  key_path : String,
  credential : String,
  chat~ : Bool,
) -> @runtimes.OpenAiTextRuntime {
  let policy : @runtimes.LunaFluxPromotionVerifierPolicy = @json.from_json(
    @json.parse(@utf8.decode(read_lunaflux_mount(policy_path, 16384))),
  )
  let route : @runtimes.LunaFluxRouteManifest = @json.from_json(
    @json.parse(@utf8.decode(read_lunaflux_mount(route_path, 65536))),
  )
  let receipts : Array[@runtimes.LunaFluxSignedEvidenceApproval] = @json.from_json(
    @json.parse(@utf8.decode(read_lunaflux_mount(receipts_path, 32768))),
  )
  guard chat ==
    (route.request.serving.invocation_protocol == OpenAiChatNoCacheV1) else {
    raise Failure("LunaFlux route protocol mismatch")
  }
  let key = read_lunaflux_mount(key_path, 64)
  guard key != @utf8.encode(credential) else {
    raise Failure("LunaFlux requires independent authentication keys")
  }
  let verifier = @runtimes.LunaFluxPromotionVerifier::new(policy, key[:])
  defer verifier.close()
  verifier.bind_route(route, receipts, credential)
}

///|
fn text_runtime_protocol(value : String?) -> String raise {
  match value {
    None | Some("") => "lunaflux-promoted-chat-v1"
    Some(protocol) if [
        "lunaflux-promoted-chat-v1", "lunaflux-promoted-responses-v1",
      ].contains(protocol) => protocol
    _ => raise Failure("unsupported LUNANEXA_RUNTIME_PROTOCOL")
  }
}

///|
async fn configured_text_runtime(
  lookup~ : (String) -> String? = @env.get_env_var,
) -> @runtimes.OpenAiTextRuntime {
  fn required(name : String) -> String raise {
    guard lookup(name) is Some(value) && value != "" else {
      raise Failure("missing runtime setting: \{name}")
    }
    value
  }
  let protocol = text_runtime_protocol(lookup("LUNANEXA_RUNTIME_PROTOCOL"))
  let chat = protocol == "lunaflux-promoted-chat-v1"

  for
    name in [
      "LUNANEXA_RUNTIME_ENDPOINT", "LUNANEXA_RUNTIME_ENDPOINTS_PATH", "LUNANEXA_RUNTIME_VERSION",
      "LUNANEXA_RUNTIME_IMAGE_DIGEST", "LUNANEXA_MODEL_ARTIFACT_DIGEST", "LUNANEXA_EXTERNAL_TEXT_ROUTE_JSON",
      "LUNANEXA_SHARED_TRIAL_TEXT_ROUTE_JSON", "LUNANEXA_EVENT_TEXT_POOL_JSON", "LUNANEXA_MODEL_POOL_JSON",
      "LUNANEXA_MODEL_BENCHMARK_JSON", "LUNANEXA_EXTERNAL_TEXT_CREDENTIAL", "LUNANEXA_SHARED_TRIAL_TEXT_CREDENTIAL",
      "LUNANEXA_EVENT_TEXT_CREDENTIAL",
    ] {
    guard lookup(name).unwrap_or("") == "" else {
      raise Failure("remove \{name} when using a signed LunaFlux route")
    }
  }
  guard ["", "0"].contains(lookup("LUNANEXA_ALLOW_HTTP_LOOPBACK").unwrap_or("")) else {
    raise Failure("signed LunaFlux routes require HTTPS")
  }
  load_lunaflux_runtime(
    required("LUNANEXA_LUNAFLUX_POLICY_FILE"),
    required("LUNANEXA_LUNAFLUX_ROUTE_FILE"),
    required("LUNANEXA_LUNAFLUX_RECEIPTS_FILE"),
    required("LUNANEXA_LUNAFLUX_VERIFIER_KEY_FILE"),
    required("LUNANEXA_RUNTIME_CREDENTIAL"),
    chat~,
  ) catch {
    _ =>
      raise Failure("LunaFlux deployment inputs or signed approvals rejected")
  }
}
