///|
async test "public assignment recovers across controller fences without extending its lease or replaying stops" {
  let root = @fs.tmpdir(prefix="public-fence-")
  defer @fs.rmdir(root, recursive=true)
  let template = machine_dedicated_template()
  let catalog = @deployment_store.FileDeploymentStore::open(
    root + "/deploy",
    "fixture",
  )
  let registry = machine_dedicated_registry(root + "/registry", template)
  let path = root + "/control"
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "http://127.0.0.1:1/v1/responses",
    "",
    template.runtime.version,
    template.runtime.image_digest,
    template.artifact.digest,
    allow_http_loopback=true,
  )
  async fn restart(epoch : Int64) -> ApiService {
    let state = @store.FileStore::open(path)
    state.fence_controller(epoch)
    ApiService::with_registry(
      state, registry, runtime, "operator", "inference", "node", "test",
    )
    .with_assignment_signing_secret("fixture")
    .with_deployment_store(catalog)
  }
  let initial = restart(1L)
  let id = "public-r1"
  let now = @async.now()
  let planned = catalog.create_operation(
    {
      plan_id: "public-plan",
      intent: {
        version: @contracts.contract_version,
        idempotency_key: "public-recovery",
        deployment_id: "public-model",
        template: {
          template_id: template.template_id,
          version: template.version,
        },
        replicas: 1,
        data_class: Internal,
        lease_duration_ms: 60000L,
        promote_when_ready: false,
        topology_profile: None,
        target_node_id: Some("public-1"),
      },
      template: Some(template),
      replicas: [
        { replica_id: id, node_id: "public-1", devices: ["gpu"], group: None, },
      ],
      findings: [],
      executable: true,
      endpoint: None,
    },
    now,
  )
  let reconciling = initial.reconcile_deployment_operation(planned)
  assert_eq(reconciling.state, Reconciling)
  ignore(catalog.transition(planned.operation_id, Ready, "ready", now))
  let original = initial.store.assignment(id).unwrap()
  let second = restart(6L)
  second.reconcile_model_services()
  let renewed = second.store.assignment(id).unwrap()
  assert_eq(renewed.controller_epoch, 6L)
  assert_eq(
    { ..renewed, controller_epoch: 1L, signature: original.signature, },
    original,
  )
  assert_true(
    @node.SharedSecretAssignmentVerifier::new("fixture").verify(renewed),
  )
  let count = second.store.audit_events().length()
  second.reconcile_model_services()
  assert_eq(second.store.audit_events().length(), count)
  let third = restart(7L)
  let altered = { ..renewed, devices: ["other"], }
  third.store.put_assignment(altered)
  third.reconcile_model_services()
  assert_eq(third.store.assignment(id), Some(altered))
  let mismatched = {
    ..altered,
    signature: @node.assignment_signature(altered, "fixture"),
  }
  third.store.put_assignment(mismatched)
  third.reconcile_model_services()
  assert_eq(third.store.assignment(id), Some(mismatched))
  let expired = { ..renewed, lease_expires_unix_ms: now - 1L, }
  let expired = {
    ..expired,
    signature: @node.assignment_signature(expired, "fixture"),
  }
  third.store.put_assignment(expired)
  third.reconcile_model_services()
  assert_eq(third.store.assignment(id), Some(expired))
  third.store.put_assignment(renewed)
  third.reconcile_model_services()
  let live = third.store.assignment(id).unwrap()
  assert_eq(live.controller_epoch, 7L)
  let instance = catalog.service(id).unwrap()
  ignore(
    catalog.set_service_desired(id, instance.generation, false, @async.now()),
  )
  let fourth = restart(8L)
  fourth.reconcile_model_services()
  assert_eq(fourth.store.assignment(id), Some(live))
  assert_false(catalog.service(id).unwrap().desired_running)
}
