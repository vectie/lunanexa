///|
async test "generic approval and an SSE codec cannot admit a LunaFlux deployment" {
  let directory = @fs.tmpdir(prefix="lunanexa-lunaflux-api-")
  let base = management_template()
  let template = {
    ..base,
    runtime: { ..base.runtime, name: "lunaflux", },
    health: { ..base.health, readiness_path: "/readyz", },
  }
  let state = @store.FileStore::open(directory + "/state.json")
  state.fence_controller(1L)
  let beat = management_heartbeat([])
  state.put_heartbeat({
    ..beat,
    inventory: { ..beat.inventory, runtime_names: ["lunaflux"], },
  })
  let registry = management_registry(directory + "/registry.json", template)
  let deployments = @deployment_store.FileDeploymentStore::open(
    directory + "/deployments.json",
    "test-assignment-secret",
  )
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "http://127.0.0.1:1/v1/responses",
    "test-credential",
    template.runtime.version,
    template.runtime.image_digest,
    template.artifact.digest,
    allow_http_loopback=true,
  ).with_lunaflux_streaming_responses()
  let service = @api.ApiService::with_registry(
      state, registry, runtime, "operator-token", "inference-token", "node-token",
      "0.1.0",
    )
    .with_assignment_signing_secret("test-assignment-secret")
    .with_deployment_store(deployments, available_secret_refs=["runtime-token"])
  let headers = { "Authorization": "Bearer operator-token" }
  try
    service.with_lunaflux_event_pool([runtime, runtime, runtime, runtime])
  catch {
    @runtimes.RemoteRuntimeError::InvalidNodeRouting(_) => ()
    e => raise e
  } noraise {
    _ => fail("generic runtime accepted as signed event pool")
  }
  assert_eq(
    service.handle(
      Post,
      "/v1/catalog/templates",
      headers,
      template.to_json().stringify(),
    ).status,
    201,
  )
  let intent : @deployment.ModelServiceIntent = {
    version: @contracts.contract_version,
    idempotency_key: "flux-refusal",
    deployment_id: "flux-refusal",
    template: { template_id: template.template_id, version: template.version, },
    replicas: 1,
    data_class: Internal,
    lease_duration_ms: 60000L,
    promote_when_ready: false,
    topology_profile: None,
    target_node_id: None,
  }
  let reply = service.handle(
    Post,
    "/v1/deployment-plans",
    headers,
    intent.to_json().stringify(),
  )
  assert_eq(reply.status, 200)
  let plan : @deployment.DeploymentPlan = @json.from_json(
    @json.parse(reply.body),
  )
  assert_false(plan.executable)
  let assignment = {
    ..api_assignment(),
    node_id: beat.node_id,
    signature: "",
    artifact: template.artifact,
    runtime: template.runtime,
    health: template.health,
  }
  let direct = service.handle(
    Put,
    "/v1/assignments",
    headers,
    assignment.to_json().stringify(),
  )
  assert_eq(direct.status, 409)
  assert_true(direct.body.contains("NoPlacement"))
  assert_true(state.assignments().is_empty())
  @fs.rmdir(directory, recursive=true)
}
