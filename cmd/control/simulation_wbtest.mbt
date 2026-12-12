///|
/// Local recovery harness only. This entry point and its loopback transport
/// are excluded from every controller build.
async test "drive isolated controller simulation" {
  guard @env.get_env_var("LUNANEXA_SIMULATION_CONTROLLER") == Some("1") else {
    return
  }
  guard required_environment("LUNANEXA_LISTEN_ADDRESS").has_prefix("127.0.0.1:") &&
    @env.get_env_var("LUNANEXA_DATABASE_URL") is None &&
    @env.get_env_var("LUNANEXA_PERSISTENCE_BACKEND").unwrap_or("file") == "file" else {
    fail("simulation requires loopback and file storage")
  }
  let mut runtime = @runtimes.OpenAiTextRuntime::new(
    "http://127.0.0.1:1/v1/responses",
    required_environment("LUNANEXA_RUNTIME_CREDENTIAL"),
    required_environment("LUNANEXA_RUNTIME_VERSION"),
    required_environment("LUNANEXA_RUNTIME_IMAGE_DIGEST"),
    required_environment("LUNANEXA_MODEL_ARTIFACT_DIGEST"),
    allow_http_loopback=true,
  )
  if @env.get_env_var("LUNANEXA_RUNTIME_ENDPOINTS_PATH") is Some(path) {
    let entries : Array[@runtimes.NodeRuntimeEndpoint] = @json.from_json(
      @json.parse(@fs.read_file(path).text()),
    )
    guard entries.length() == 4 &&
      entries.all(item => {
        item.endpoint.has_prefix("http://127.0.0.1:") &&
        item.endpoint.has_suffix("/v1/responses")
      }) else {
      fail("expected four loopback fixtures")
    }
    runtime = runtime.with_node_endpoints(entries)
  }
  run_controller(runtime)
}
