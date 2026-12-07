///|
async test "fixed company candidate stages on the selected node and cannot switch before inference" {
  let root = @fs.tmpdir(prefix="company-model-rollout-")
  defer @fs.rmdir(root, recursive=true)
  let deployments_path = root + "/deployments.json"
  let deployments = @deployment_store.FileDeploymentStore::open(
    deployments_path, "fixture",
  )
  let template = machine_dedicated_template()
  ignore(deployments.register_template(template))
  let registry = machine_dedicated_registry(root + "/registry.json", template)
  let state = @store.FileStore::open(root + "/state.json")
  state.fence_controller(1L)
  let now = @async.now()
  let heartbeat = customer_machine_test_heartbeat(now)
  state.put_heartbeat({
    ..heartbeat,
    observed_generation: 8L,
    inventory: {
      ..heartbeat.inventory,
      runtime_names: [template.runtime.name],
      accelerators: [
        {
          device_id: "gpu",
          architecture: template.architecture,
          memory_total_mib: 8192,
          memory_free_mib: 8192,
          healthy: true,
        },
      ],
      labels: { "lunanexa.data-classes": "Internal" },
    },
  })
  let old : @deployment.ModelServiceInstance = {
    service_id: "company-text",
    model_alias: "text.previous",
    artifact_digest: template.artifact.digest,
    owner: {
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      reservation_id: None,
    },
    node_ids: [heartbeat.node_id, "customer-node-b"],
    runtime_kind: ProcessGroup,
    binding_ref: "previous",
    exclusive: true,
    generation: 1L,
    desired_running: false,
    observed: Stopped,
    updated_unix_ms: now,
  }
  deployments.adopt_service(old)
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://fixture.invalid/v1/responses",
    "",
    "v1",
    template.runtime.image_digest,
    template.artifact.digest,
  )
  let service = ApiService::with_registry(
      state, registry, runtime, "operator", "inference", "node", "test",
    )
    .with_deployment_store(
      deployments,
      available_secret_refs=template.secret_refs,
    )
    .with_company_text_runtime_route({
      network: "10.42.0.0",
      prefix_length: 16,
      port: 8080,
    })
  let path = "/v1/model-services/company-text/rollout"
  let operator : Map[String, String] = { "Authorization": "Bearer operator" }
  let template_ref : @deployment.TemplateRef = {
    template_id: template.template_id,
    version: template.version,
  }
  let payload : Json = {
    "node_id": Json(heartbeat.node_id),
    "template": Json(template_ref),
  }
  let outside : Json = {
    "node_id": "another-company-node",
    "template": Json(template_ref),
  }
  assert_eq(
    service.handle(Post, path + ":prepare", Map([]), payload.stringify()).status,
    401,
  )
  assert_eq(
    service.handle(Post, path + ":prepare", operator, outside.stringify()).status,
    409,
  )
  let prepared = service.handle(
    Post,
    path + ":prepare",
    operator,
    payload.stringify(),
  )
  inspect(prepared.status, content="200")
  let staged = deployments.company_model_rollout(old.service_id).unwrap()
  let candidate = staged.candidate.unwrap()
  guard @json.parse(prepared.body)
    is {
      "candidate": Object(_) as projected_candidate,
      "candidate_state": "Starting",
      ..
    } else {
    fail("expected a candidate object in the rollout response")
  }
  let projected : @deployment.CompanyModelRevision = @json.from_json(
    projected_candidate,
  )
  assert_eq(projected, candidate)
  assert_eq(staged.active, None)
  assert_eq(candidate.node_id, heartbeat.node_id)
  assert_eq(
    deployments.service(candidate.assignment_id).unwrap().owner,
    old.owner,
  )
  assert_true(
    state.assignment(candidate.assignment_id).unwrap().signature != "",
  )
  assert_eq(state.assignment(candidate.assignment_id).unwrap().generation, 9L)
  assert_eq(
    service.handle(Post, path + ":prepare", operator, payload.stringify()).status,
    200,
  )
  assert_eq(state.assignments().length(), 1)
  let observed = state.heartbeats()[0]
  state.put_heartbeat({ ..observed, observed_generation: 11L, })
  service.reconcile_company_model_assignment(old, candidate, false)
  assert_eq(state.assignment(candidate.assignment_id).unwrap().generation, 12L)
  assert_eq(deployments.company_model_rollout(old.service_id), Some(staged))
  assert_eq(service.handle(Post, path + ":verify", operator, "").status, 409)
  assert_eq(service.handle(Post, path + ":promote", operator, "").status, 409)
  let recovered = @deployment_store.FileDeploymentStore::open(
    deployments_path, "fixture",
  )
  assert_eq(recovered.company_model_rollout(old.service_id), Some(staged))
  let recovered_service = { ..service, deployment_store: Some(recovered), }
  let discarded = recovered_service.handle(
    Post,
    path + ":discard",
    operator,
    "",
  )
  assert_eq(discarded.status, 200)
  assert_true(
    @json.parse(discarded.body)
    is { "candidate": Null, "candidate_state": "Empty", .. },
  )
  assert_eq(state.assignments(), [])
  assert_eq(recovered.service(old.service_id), Some(old))
  assert_true(recovered_service.node_has_service_allocation(heartbeat.node_id))
  assert_true(recovered_service.node_has_service_allocation("customer-node-b"))
}
