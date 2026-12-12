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
    )
    .with_commercial_persistence(commercial, integrations, database)
    .with_hosted_api({ offers: [], grants: [], upstreams: [], }, Map([]))
  service.persist_commercial_state()
  let terms : @store.HostedApiChargeTerms = {
    offer_id: "offer-hosted-billing",
    offer_version: "v1",
    model_alias: "hosted.billing",
    organization_id: authority.organization_id,
    project_id: authority.project_id,
    subject_ref: Some(authority.subject_ref),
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
  let not_persisted = {
    ..response,
    workload_id: "hosted-billing-write-failure",
    audit_receipt: "hosted-unrated-receipt",
  }
  let failed_write_audit = service.next_audit(
    authority.subject_ref,
    "workload.complete",
    not_persisted.workload_id,
    "running",
    "succeeded",
    "accepted",
    not_persisted.audit_receipt,
    4500L,
  )
  durable.commit_workload(
    "hosted-unrated-key",
    not_persisted,
    failed_write_audit,
    hosted_terms=terms,
  )
  let pending = service.hosted_api.unwrap().pending
  pending[not_persisted.workload_id] = {
    runtime,
    terms,
    admission: {
      organization_id: terms.organization_id,
      project_id: terms.project_id,
      meter: @commercial.HOSTED_API_REQUEST_METER,
      expected_quantity: 1L,
      expected_cost: entry.amount,
      required_capacity_units: 0L,
      required_agreement_types: [],
      now_unix_ms: not_persisted.timing.accepted_unix_ms,
    },
    billed: false,
  }
  database.close()
  for _ in 0..<2 {
    try
      service.record_hosted_api_charge(not_persisted, authority, terms)
    catch {
      _ => ()
    } noraise {
      _ => fail("hosted billing used a closed database")
    }
    assert_eq(commercial.snapshot(authority.organization_id), first)
    assert_eq(pending.length(), 1)
    assert_false(pending[not_persisted.workload_id].billed)
    assert_true(service.pending_hosted_charges.is_empty())
  }
  service.release_hosted_api(not_persisted.workload_id)
  service.release_hosted_api(not_persisted.workload_id)
  assert_true(pending.is_empty())
  assert_eq(service.pending_hosted_charges.length(), 1)
  assert_true(
    service.pending_hosted_charges.contains(not_persisted.workload_id),
  )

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
  recovered.restore_hosted_billing()
  assert_eq(recovered.pending_hosted_charges.length(), 1)
  assert_true(
    recovered.pending_hosted_charges.contains(not_persisted.workload_id),
  )
  let finalize : Json = {
    "period_id": "hosted-billing-statement",
    "organization_id": authority.organization_id,
    "started_unix_ms": Json(1000L),
    "ended_unix_ms": Json(4000L),
    "billing_timezone": "UTC",
    "currency": "CNY",
    "scale": 2,
    "finalized_by": "finance",
    "finalized_unix_ms": Json(4500L),
  }
  let finalized = recovered.handle(
    Post,
    "/v1/commercial/periods:finalize",
    { "Authorization": "Bearer operator-token" },
    finalize.stringify(),
  )
  assert_eq(finalized.status, 409)
  assert_true(finalized.body.contains("BillingPeriodHasPendingCharges"))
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
  recovered.reconcile_hosted_billing()
  recovered.reconcile_hosted_billing()
  assert_true(recovered.pending_hosted_charges.is_empty())
  let restored = recovered_commercial.snapshot(authority.organization_id)
  assert_eq(restored.ledger_entries.length(), 2)
  let charges = recovered_commercial.hosted_charges()
  assert_eq(charges.length(), 1)
  assert_eq(charges[0].calls, 2L)
  assert_eq(charges[0].matched, 2L)
  assert_true(charges[0].amount == entry.amount.add(entry.amount))
  assert_eq(charges[0].project_id, entry.project_id)
  assert_true(
    restored.ledger_entries.all(charge => charge.amount == entry.amount),
  )
  assert_true(
    restored.usage_observations.all(value => {
      value.actor_ref == authority.subject_ref
    }),
  )
  let finalized = recovered.handle(
    Post,
    "/v1/commercial/periods:finalize",
    { "Authorization": "Bearer operator-token" },
    finalize.stringify(),
  )
  assert_eq(finalized.status, 201, msg=finalized.body)
  let statement : @commercial.FinalizedPeriod = @json.from_json(
    @json.parse(finalized.body),
  )
  assert_eq(statement.entry_ids.length(), 2)
  assert_eq(statement.total, @commercial.money(34L, "CNY", 2))
  verify_hosted_settled_reservation(recovered, authority, response)
}

///|
async fn verify_hosted_settled_reservation(
  service : ApiService,
  authority : @access.ApiAuthorization,
  response : @contracts.WorkloadResponse,
) -> Unit {
  let now = @async.now()
  let offer : @commercial.HostedApiOffer = {
    offer_id: "hosted-reservation",
    version: "v1",
    model_alias: "hosted.reservation",
    display_name: "Hosted reservation",
    publisher: "Fixture provider",
    state: Published,
    price_per_request: @commercial.money(17L, "CNY", 2),
    effective_from_unix_ms: now,
    effective_until_unix_ms: now + 3600000L,
    maximum_input_bytes: 4096,
    maximum_output_tokens: 32,
    maximum_concurrent_requests: 2,
  }
  let service = service.with_hosted_api(
    {
      offers: [offer],
      grants: [
        {
          offer_id: offer.offer_id,
          tenant_ref: authority.tenant_ref,
          organization_id: authority.organization_id,
          project_id: authority.project_id,
          expires_unix_ms: offer.effective_until_unix_ms,
        },
      ],
      upstreams: [
        {
          model_alias: offer.model_alias,
          api_base: "https://provider.invalid/v1",
          provider_model: "chat.fixture",
          credential_ref: "fixture",
        },
      ],
    },
    { "fixture": "fixture-token" },
  )
  service.commercial_store.add_quota({
    quota_id: "hosted-exact-two",
    organization_id: authority.organization_id,
    project_id: Some(authority.project_id),
    meter: @commercial.HOSTED_API_REQUEST_METER,
    maximum_quantity: 2L,
    period_started_unix_ms: now,
    period_ended_unix_ms: offer.effective_until_unix_ms,
  })
  service.persist_commercial_state()
  let chat = decode_openai_chat(
    "{\"model\":\"hosted.reservation\",\"messages\":[{\"role\":\"user\",\"content\":\"test\"}],\"max_tokens\":16}",
  ).unwrap()
  let (request, _) = openai_workload(
    chat,
    authority,
    Map([]),
    true,
    now,
    service.global_settings.request_budgets,
  )
  guard service.reserve_hosted_api(request, authority) is Ok(first) else {
    fail("first request was not admitted")
  }
  let accepted = first.admission.now_unix_ms
  let completed = accepted + 1L
  let response = {
    ..response,
    workload_id: request.workload_id,
    timing: {
      accepted_unix_ms: accepted,
      started_unix_ms: accepted,
      first_output_unix_ms: completed,
      completed_unix_ms: completed,
    },
    audit_receipt: "hosted-reservation-receipt",
  }
  service.store.commit_workload(
    service.workload_result_key(request),
    response,
    service.next_audit(
      authority.subject_ref,
      "workload.complete",
      response.workload_id,
      "running",
      "succeeded",
      "accepted",
      response.audit_receipt,
      completed,
    ),
    hosted_terms=first.terms,
  )
  service.record_hosted_api_charge(response, authority, first.terms)
  assert_true(service.hosted_api.unwrap().pending[request.workload_id].billed)
  // The first response has yet to flush. Retain its identity, but its
  // contribution to the commercial quota is now the durable ledger.
  guard service.reserve_hosted_api(request, authority) is Err(duplicate) else {
    fail("a duplicate reused the first request's reservation")
  }
  assert_true(duplicate.body.contains("HostedApiBusy"))
  let second = { ..request, workload_id: "hosted-reservation-second", }
  match service.reserve_hosted_api(second, authority) {
    Ok(_) => ()
    Err(reply) => fail("second request was not admitted: \{reply.body}")
  }
  let third = { ..request, workload_id: "hosted-reservation-third", }
  guard service.reserve_hosted_api(third, authority) is Err(limited) else {
    fail("request exceeded the quota of two")
  }
  assert_true(limited.body.contains("HostedApiCommercialLimit"))
  service.release_hosted_api(second.workload_id)
  let finalize = async fn(period_id : String, started : Int64, ended : Int64) {
    let body : Json = {
      "period_id": period_id,
      "organization_id": authority.organization_id,
      "started_unix_ms": Json(started),
      "ended_unix_ms": Json(ended),
      "billing_timezone": "UTC",
      "currency": "CNY",
      "scale": 2,
      "finalized_by": "finance",
      "finalized_unix_ms": Json(ended + 1L),
    }
    service.handle(
      Post,
      "/v1/commercial/periods:finalize",
      { "Authorization": "Bearer operator-token" },
      body.stringify(),
    )
  }
  @async.with_timeout(1000, () => {
    while @async.now() < completed {
      @async.sleep(1)
    }
  })
  let finalized = finalize("hosted-reservation-statement", accepted, completed)
  assert_eq(finalized.status, 201, msg=finalized.body)
  service.release_hosted_api(request.workload_id)

  let current = @async.now()
  let future = current + 60000L
  let premature = finalize("hosted-current-period", current, future)
  assert_eq(premature.status, 409, msg=premature.body)
  assert_true(premature.body.contains("BillingPeriodNotClosed"))

  // A period imported from an earlier controller may already cover today's
  // requests. Reject admission before producing another unrated receipt.
  ignore(
    service.commercial_store.finalize_period(
      "hosted-current-period",
      authority.organization_id,
      current,
      future,
      "UTC",
      "CNY",
      2,
      "finance",
      future + 1L,
    ),
  )
  service.persist_commercial_state()
  let new_request = { ..third, idempotency_key: "hosted-closed-period-test", }
  let blocked = service.invoke_workload(
    new_request,
    authority,
    openai_replay=true,
  )
  assert_eq(blocked.status, 409, msg=blocked.body)
  assert_true(blocked.body.contains("HostedApiBillingUnavailable"))
  assert_true(
    blocked.body.contains(
      "the current billing period has already been finalized",
    ),
  )
  assert_true(service.hosted_api.unwrap().pending.is_empty())
  assert_true(service.pending_hosted_charges.is_empty())
  assert_eq(
    service.store.idempotent_result(service.workload_result_key(new_request)),
    None,
  )
}
