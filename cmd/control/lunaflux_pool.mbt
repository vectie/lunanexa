///|
/// The four independently approved deployment slots are a fixed fleet input.
/// Paths, keys and origins never come from northbound requests.
async fn load_lunaflux_pool(
  service : @api.ApiService,
  root : String,
  event_limit : Int32,
  response_limit : Int32,
) -> @api.ApiService {
  guard root.has_prefix("/") &&
    @env.get_env_var("LUNANEXA_EVENT_TEXT_POOL_JSON").unwrap_or("") == "" &&
    @env.get_env_var("LUNANEXA_MODEL_POOL_JSON") is None &&
    !strict_boolean_environment("LUNANEXA_ALLOW_HTTP_LOOPBACK") else {
    raise Failure("conflicting LunaFlux pool configuration")
  }
  let replicas = []
  for slot in 1..<=4 {
    let path = "\{root}/\{slot}/"
    let credential = @utf8.decode(read_lunaflux_mount(path + "bearer", 4096))
    let runtime = load_lunaflux_runtime(
      path + "policy.json",
      path + "route.json",
      path + "receipts.json",
      path + "verifier.key",
      credential,
      chat=true,
    )
    replicas.push(runtime.with_response_budgets(event_limit, response_limit))
  }
  service.with_lunaflux_event_pool(replicas)
}
