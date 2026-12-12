///|
test "event heartbeat freshness uses the authenticated intake skew boundary" {
  let timing = @settings.default_global_admin_settings().control_timing
  let now = 1000000L
  // Reproduced .177 failure: its accepted heartbeat leads management by 453ms.
  assert_eq(event_heartbeat_time_blocker(now + 453L, now, timing), None)
  assert_eq(event_heartbeat_time_blocker(now, now, timing), None)
  assert_eq(
    event_heartbeat_time_blocker(now - timing.heartbeat_timeout_ms, now, timing),
    None,
  )
  assert_eq(
    event_heartbeat_time_blocker(
      now - timing.heartbeat_timeout_ms - 1L,
      now,
      timing,
    ),
    Some("heartbeat is stale"),
  )
  assert_eq(
    event_heartbeat_time_blocker(
      now + timing.heartbeat_replay_window_ms,
      now,
      timing,
    ),
    None,
  )
  assert_eq(
    event_heartbeat_time_blocker(
      now + timing.heartbeat_replay_window_ms + 1L,
      now,
      timing,
    ),
    Some("heartbeat clock exceeds accepted skew"),
  )
}

///|
async test "zero execution concurrency disables the extra semaphore without disabling admission" {
  let directory = @fs.tmpdir(prefix="uncapped-runtime-")
  let store = @store.FileStore::open(directory + "/control.json")
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://runtime.invalid/v1/responses",
    "",
    "test-runtime",
    "sha256:" + "b".repeat(64),
    "sha256:" + "a".repeat(64),
  )
  let service = ApiService::new(
    store, runtime, "operator", "inference", "node", "test",
  )
  let uncapped = service.with_runtime_concurrency(0)
  assert_true(uncapped.execution_slots is None)
  assert_eq(uncapped.global_settings.scheduler.admission_capacity, 128)
  assert_true(service.with_runtime_concurrency(4).execution_slots is Some(_))
  @fs.rmdir(directory, recursive=true)
}

///|
async test "a public trial follows its signed deployment without a legacy fallback" {
  let root = @fs.tmpdir(prefix="lunanexa-managed-public-trial-")
  defer @fs.rmdir(root, recursive=true)
  let template = machine_dedicated_template()
  let deployments = @deployment_store.FileDeploymentStore::open(
    root + "/deployments.json",
    "fixture",
  )
  ignore(deployments.register_template(template))
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "http://127.0.0.1:1/v1/responses",
    "",
    template.runtime.version,
    template.runtime.image_digest,
    template.artifact.digest,
    allow_http_loopback=true,
  )
  let service = ApiService::new(
      @store.FileStore::open(root + "/state.json"),
      runtime,
      "operator",
      "inference",
      "node",
      "test",
    )
    .with_deployment_store(deployments)
    .with_company_text_runtime_route({
      network: "10.42.0.0",
      prefix_length: 16,
      port: 8080,
    })
    .with_event_text_pool(
      {
        model_alias: template.model_selector,
        served_model: template.model_selector,
        runtime_version: template.runtime.version,
        image_digest: template.runtime.image_digest,
        artifact_digest: template.artifact.digest,
        replicas: [
          for number in 1..<=4 => {
            {
              node_id: "public-\{number}",
              origin: "http://127.0.0.1:\{19000 + number}",
            }
          }
        ],
      },
      "fixture-credential",
    )
  let intent : @deployment.ModelServiceIntent = {
    version: @contracts.contract_version,
    idempotency_key: "public-event-deployment",
    deployment_id: "public-event-model",
    template: { template_id: template.template_id, version: template.version, },
    replicas: 1,
    data_class: Internal,
    lease_duration_ms: 60000L,
    promote_when_ready: false,
    topology_profile: None,
    target_node_id: Some("public-1"),
  }
  let now = @async.now()
  let policy : @event_trial.Policy = {
    event_id: "public-event",
    title: "Public trial",
    starts_unix_ms: now,
    expires_unix_ms: 0L,
    maximum_users: 10,
    maximum_requests: 100L,
    max_input_bytes: None,
    max_output_tokens: None,
    allowed_models: [template.model_selector],
    node_ids: ["public-1"],
    per_node_concurrency: 1,
    registration_open: false,
  }
  assert_eq(service.event_routes_for_policy(policy).length(), 4)
  ignore(
    deployments.create_operation(
      {
        plan_id: "plan-public-trial",
        intent,
        template: Some(template),
        replicas: [
          {
            replica_id: "public-event-model-r1",
            node_id: "public-1",
            devices: ["gpu"],
            group: None,
          },
        ],
        findings: [],
        executable: true,
        endpoint: None,
      },
      now,
    ),
  )
  assert_eq(service.managed_event_operations(policy).length(), 1)
  assert_eq(service.event_routes_for_policy(policy).length(), 0)
  // Reproduce the stale snapshot a heartbeat can take during publication.
  // It must never attempt another assignment or roll back the winner.
  let pending = deployments.operations()[0]
  assert_eq(pending.state, Planned)
  let published = deployments.transition(
    pending.operation_id,
    Reconciling,
    "signed assignments published",
    now + 1L,
  )
  assert_eq(service.reconcile_deployment_operation(pending), published)
  assert_eq(deployments.operation(pending.operation_id), Some(published))
}
