///|
async test "hosted API billing pins one successful receipt across price changes and restart" {
  guard @env.get_env_var("LUNANEXA_TEST_DATABASE_URL") is Some(url) else {
    return
  }
  billing_fixture_database_mutex.acquire()
  defer billing_fixture_database_mutex.release()
  let directory = @fs.tmpdir(prefix="lunanexa-hosted-api-billing-")
  defer @fs.rmdir(directory, recursive=true)
  let path = directory + "/control.json"
  let durable = @store.FileStore::open(path)
  durable.fence_controller(1L)
  let database = @database.PostgresDatabase::open(url)
  let commercial = @commercial.CommercialStore::new()
  let authority : @access.ApiAuthorization = {
    key_id: "hosted-billing-key",
    tenant_ref: "tenant-hosted-billing",
    subject_ref: "subject-hosted-billing",
    organization_id: "org-hosted-billing",
    project_id: "project-hosted-billing",
  }
  commercial.add_organization({
    organization_id: authority.organization_id,
    display_name: "Hosted API billing organization",
    state: Active,
    verification_ref: Some("verification-hosted-billing"),
    legal_profile: None,
    created_unix_ms: 1000L,
  })
  commercial.add_cost_center({
    cost_center_id: "cost-center-hosted-billing",
    organization_id: authority.organization_id,
    parent_cost_center_id: None,
    display_name: "Hosted API billing cost center",
    created_unix_ms: 1000L,
  })
  commercial.add_project({
    project_id: authority.project_id,
    organization_id: authority.organization_id,
    cost_center_id: "cost-center-hosted-billing",
    display_name: "Hosted API billing project",
    created_unix_ms: 1000L,
  })
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://runtime.invalid/v1/responses", "test-runtime-token", "runtime-v1", "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
  )
  let integrations = @commercial_integrations.IntegrationStore::new()
  let service = ApiService::new(
    durable, runtime, "operator-token", "inference-token", "node-token", "test",
  ).with_commercial_persistence(commercial, integrations, database)
  service.persist_commercial_state()
  let terms : @store.HostedApiChargeTerms = {
    offer_id: "offer-hosted-billing",
    offer_version: "v1",
    model_alias: "hosted.billing",
    organization_id: authority.organization_id,
    project_id: authority.project_id,
    price_minor_units: 17L,
    currency: "CNY",
    scale: 2,
    effective_from_unix_ms: 1000L,
    effective_until_unix_ms: 2001L,
  }
  let response : @contracts.WorkloadResponse = {
    version: @contracts.contract_version,
    workload_id: "hosted-billing-original-workload",
    state: Succeeded,
    output: None,
    error: None,
    usage: {
      input_units: 40,
      output_units: 3,
      accelerator_ms: 0L,
      queue_ms: 1L,
    },
    artifact_digest: "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    runtime_version: "hosted-v1",
    execution_node_id: None,
    timing: {
      accepted_unix_ms: 2000L,
      started_unix_ms: 2001L,
      first_output_unix_ms: 2300L,
      completed_unix_ms: 4500L,
    },
    retryable: false,
    audit_receipt: "hosted-billing-receipt",
  }
  for state in [@contracts.WorkloadState::Failed, Cancelled] {
    service.record_hosted_api_charge({ ..response, state, }, authority, terms)
  }
  let empty = commercial.snapshot(authority.organization_id)
  assert_true(empty.usage_observations.is_empty())
  assert_true(empty.ledger_entries.is_empty())
  let audit = service.next_audit(
    authority.subject_ref,
    "workload.complete",
    response.workload_id,
    "running",
    "succeeded",
    "accepted",
    response.audit_receipt,
    response.timing.completed_unix_ms,
  )
  durable.commit_workload(
    "hosted-billing-receipt-key",
    response,
    audit,
    hosted_terms=terms,
  )
  service.record_hosted_api_charge(response, authority, terms)
  service.record_hosted_api_charge(response, authority, terms)
  let first = commercial.snapshot(authority.organization_id)
  assert_eq(first.usage_observations.length(), 1)
  let usage = first.usage_observations[0]
  assert_eq(usage.workload_id, response.workload_id)
  assert_eq(usage.node_id, "")
  assert_eq(usage.lease_epoch, 0L)
  assert_eq(usage.quantity, 1L)
  assert_eq(usage.meter, @commercial.HOSTED_API_REQUEST_METER)
  assert_eq(usage.started_unix_ms, 2000L)
  assert_eq(usage.ended_unix_ms, 2001L)
  assert_eq(usage.observed_unix_ms, 4500L)
  assert_eq(first.ledger_entries.length(), 1)
  let entry = first.ledger_entries[0]
  assert_eq(entry.source_event_id, usage.event_id)
  assert_eq(entry.rate_card_id, terms.offer_id)
  assert_eq(entry.rate_card_version, terms.offer_version)
  assert_eq(entry.amount, @commercial.money(17L, "CNY", 2))
  database.close()

  let not_persisted = {
    ..response,
    workload_id: "hosted-billing-write-failure",
  }
  for _ in 0..<2 {
    try
      service.record_hosted_api_charge(not_persisted, authority, terms)
    catch {
      _ => ()
    } noraise {
      _ => fail("hosted billing used a closed database")
    }
    assert_eq(commercial.snapshot(authority.organization_id), first)
  }

  let recovered_database = @database.PostgresDatabase::open(url)
  defer recovered_database.close()
  let payload = recovered_database
    .load_snapshot("commercial", @commercial.snapshot_schema_version)
    .unwrap()
  let recovered_commercial = @commercial.CommercialStore::from_durable_snapshot(
    @json.from_json(@json.parse(payload)),
  )
  let reopened = @store.FileStore::open(path)
  let recovered = ApiService::new(
    reopened, runtime, "operator-token", "inference-token", "node-token", "test",
  ).with_commercial_persistence(
    recovered_commercial, integrations, recovered_database,
  )
  let receipt = reopened
    .idempotent_record("hosted-billing-receipt-key")
    .unwrap()
  recovered.record_hosted_api_charge(
    receipt.response,
    authority,
    receipt.hosted_terms.unwrap(),
  )
  let changed = { ..terms, price_minor_units: 70L, offer_version: "v2", }
  let wrong_project = { ..terms, project_id: "another-project", }
  for rejected in [changed, wrong_project] {
    try
      recovered.record_hosted_api_charge(receipt.response, authority, rejected)
    catch {
      _ => ()
    } noraise {
      _ => fail("replay changed its commercial scope or price")
    }
  }
  assert_eq(recovered_commercial.snapshot(authority.organization_id), first)
  let statement = recovered_commercial.finalize_period(
    "hosted-billing-statement",
    authority.organization_id,
    1000L,
    4000L,
    "UTC",
    "CNY",
    2,
    "finance",
    4500L,
  )
  assert_eq(statement.entry_ids, [entry.entry_id])
  assert_eq(statement.total, entry.amount)
}
