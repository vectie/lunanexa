///|
let billing_fixture_database_mutex : @async.Mutex = Mutex()

///|
async test "durable inference receipt is rated exactly once" {
  guard @env.get_env_var("LUNANEXA_TEST_DATABASE_URL") is Some(url) else {
    return
  }
  billing_fixture_database_mutex.acquire()
  defer billing_fixture_database_mutex.release()
  let directory = @fs.tmpdir(prefix="lunanexa-inference-billing-")
  defer @fs.rmdir(directory, recursive=true)
  let durable = @store.FileStore::open("\{directory}/control.json")
  durable.fence_controller(1L)
  let database = @database.PostgresDatabase::open(url)
  let commercial = @commercial.CommercialStore::new()
  commercial.add_organization({
    organization_id: "organization-inference-billing",
    display_name: "Inference billing organization",
    state: Active,
    verification_ref: Some("verification-inference-billing"),
    legal_profile: None,
    created_unix_ms: 1000L,
  })
  commercial.add_cost_center({
    cost_center_id: "cost-center-inference-billing",
    organization_id: "organization-inference-billing",
    parent_cost_center_id: None,
    display_name: "Inference billing cost center",
    created_unix_ms: 1000L,
  })
  commercial.add_project({
    project_id: "project-inference-billing",
    organization_id: "organization-inference-billing",
    cost_center_id: "cost-center-inference-billing",
    display_name: "Inference billing project",
    created_unix_ms: 1000L,
  })
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://runtime.invalid/v1/responses", "test-runtime-token", "runtime-v1", "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
  )
  let rate : @commercial.RateCard = {
    rate_card_id: "inference-accelerator-second",
    version: "test-v1",
    meter: "accelerator-second",
    unit: "second",
    unit_price: @commercial.money(25L, "CNY", 2),
    effective_from_unix_ms: 1L,
    effective_until_unix_ms: @async.now() + 3600000L,
  }
  let service = ApiService::new(
      durable, runtime, "operator-token", "inference-token", "node-token", "test",
    )
    .with_commercial_persistence(
      commercial,
      @commercial_integrations.IntegrationStore::new(),
      database,
    )
    .with_inference_rate_card(rate)
  // Production creates durable organization/project metadata before issuing a
  // billable key. Seed that existing snapshot for the incremental write path.
  service.persist_commercial_state()
  let request : @contracts.WorkloadEnvelope = {
    version: @contracts.contract_version,
    idempotency_key: "billing-idempotency",
    workload_id: "billing-workload",
    tenant_ref: "tenant-inference-billing",
    credential_scope: "api-key:billing-key",
    capability: TextGenerate,
    model_selector: "text-default",
    payload: { "input": "hello" },
    data_policy: {
      classification: Confidential,
      retention: Ephemeral,
      allow_cache: false,
      allow_training_reuse: false,
    },
    deadline_unix_ms: 100000L,
    priority: Interactive,
    latency_class: Realtime,
    resource_ceiling: {
      max_input_units: 10,
      max_output_units: 10,
      max_runtime_ms: 10000L,
      max_accelerator_memory_mib: 1024,
    },
    stream: false,
    output_format: "text",
    trace_token: "billing-trace",
  }
  let response : @contracts.WorkloadResponse = {
    version: @contracts.contract_version,
    workload_id: request.workload_id,
    state: Succeeded,
    output: None,
    error: None,
    usage: {
      input_units: 3,
      output_units: 2,
      accelerator_ms: 1501L,
      queue_ms: 1L,
    },
    artifact_digest: "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    runtime_version: "runtime-v1",
    execution_node_id: Some("node-billing"),
    timing: {
      accepted_unix_ms: 2000L,
      started_unix_ms: 2001L,
      first_output_unix_ms: 2100L,
      completed_unix_ms: 3502L,
    },
    retryable: false,
    audit_receipt: "billing-receipt",
  }
  let authority : @access.ApiAuthorization = {
    key_id: "billing-key",
    tenant_ref: request.tenant_ref,
    subject_ref: "subject-inference-billing",
    organization_id: "organization-inference-billing",
    project_id: "project-inference-billing",
  }
  // A new OpenAI HTTP attempt receives a new workload ID even when it reuses
  // the original idempotency key. Only the persisted receipt identifies work
  // that actually ran.
  let retry_request = {
    ..request,
    workload_id: "billing-workload-new-attempt",
  }
  durable.put_workload_result(idempotency_scope(request), response)
  service.record_inference_charge(request, response, authority)
  let replay = service.invoke_workload(retry_request, authority)
  assert_eq(replay.status, 200, msg=replay.body)
  let returned : @contracts.WorkloadResponse = @json.from_json(
    @json.parse(replay.body),
  )
  assert_eq(returned.workload_id, response.workload_id)
  assert_eq(returned.audit_receipt, response.audit_receipt)
  let snapshot = commercial.snapshot("organization-inference-billing")
  assert_eq(snapshot.usage_observations.length(), 1)
  assert_eq(snapshot.usage_observations[0].workload_id, response.workload_id)
  assert_eq(snapshot.usage_observations[0].quantity, 2L)
  assert_eq(snapshot.ledger_entries.length(), 1)
  assert_eq(snapshot.ledger_entries[0].amount.minor_units, 50L)
  database.close()

  // A disconnected persistence handle must not publish a new observation or
  // charge in memory, and repeated failures must not strand the mutex.
  let before_failure = commercial.durable_snapshot().to_json().stringify()
  let failed_request = {
    ..request,
    workload_id: "billing-write-failure",
    idempotency_key: "billing-write-failure",
  }
  let failed_response = { ..response, workload_id: failed_request.workload_id, }
  for _ in 0..<2 {
    try
      service.record_inference_charge(
        failed_request, failed_response, authority,
      )
    catch {
      _ => ()
    } noraise {
      _ => fail("closed database must reject charge persistence")
    }
    assert_eq(
      commercial.durable_snapshot().to_json().stringify(),
      before_failure,
    )
  }

  // Reconstruct the service from a new database connection, as startup does.
  // Reusing the original in-memory commercial store would not test recovery.
  let recovered_database = @database.PostgresDatabase::open(url)
  defer recovered_database.close()
  let payload = recovered_database
    .load_snapshot("commercial", @commercial.snapshot_schema_version)
    .unwrap()
  let recovered_commercial = @commercial.CommercialStore::from_durable_snapshot(
    @json.from_json(@json.parse(payload)),
  )
  let integrations_payload = recovered_database
    .load_snapshot(
      "commercial_integrations", @commercial_integrations.integration_schema_version,
    )
    .unwrap()
  let recovered_integrations = @commercial_integrations.IntegrationStore::from_durable_snapshot(
    @json.from_json(@json.parse(integrations_payload)),
  )
  let recovered_service = ApiService::new(
      durable, runtime, "operator-token", "inference-token", "node-token", "test",
    )
    .with_commercial_persistence(
      recovered_commercial, recovered_integrations, recovered_database,
    )
    .with_inference_rate_card(rate)
  let replay = recovered_service.invoke_workload(retry_request, authority)
  assert_eq(replay.status, 200, msg=replay.body)
  assert_eq(
    @json.parse(replay.body),
    topology_free_workload_response(response).to_json(),
  )
  recovered_service.record_inference_charge(request, response, authority)
  let conflicting_response = {
    ..response,
    usage: { ..response.usage, accelerator_ms: 3501L, },
  }
  try
    recovered_service.record_inference_charge(
      request, conflicting_response, authority,
    )
  catch {
    @commercial.CommercialError::IdempotencyConflict(_) => ()
    error => raise error
  } noraise {
    _ => fail("changed replay must not replace a recovered charge")
  }
  recovered_service.record_inference_charge(request, response, authority)
  let after_recovery = recovered_commercial.snapshot(authority.organization_id)
  assert_eq(after_recovery.usage_observations.length(), 1)
  assert_eq(after_recovery.ledger_entries.length(), 1)
  assert_eq(after_recovery.usage_observations[0].quantity, 2L)
  assert_eq(after_recovery.ledger_entries[0].amount.minor_units, 50L)
  // Verify the persisted bytes, not just the reconstructed process state.
  assert_eq(
    recovered_database
    .load_snapshot("commercial", @commercial.snapshot_schema_version)
    .unwrap(),
    payload,
  )
}
