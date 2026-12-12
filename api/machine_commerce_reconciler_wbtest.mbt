///|
#derive(ToJson)
priv struct TestMachineTermsAcceptanceRequest {
  idempotency_key : String
  template_version : String
  rendered_document_hash : String
  document_uri : String
  presentation_context_hash : String
  network_context_hash : String
}

///|
#derive(ToJson)
priv struct TestMachineQuoteRequest {
  quote_id : String
  idempotency_key : String
  project_id : String
  offering_id : String
  quantity : Int64
  duration_seconds : Int64
  unix_username : String?
  requested_model_selector : String?
  model_template_ref : String?
}

///|
#derive(ToJson)
priv struct TestMachineOrderRequest {
  order_id : String
  idempotency_key : String
  quote_id : String
}

///|
fn verified_machine_commerce_helper() -> @nodelease.MachineHelperAdapterReadinessEvidence {
  let now = @async.now()
  {
    version: @nodelease.helper_adapter_readiness_contract_version,
    adapter_id: "test-machine-helper",
    node_scope: "test-machine-fleet",
    covered_node_ids: ["physical-node-a"],
    evidence_ref: "test-machine-helper-drill",
    checked_unix_ms: now,
    expires_unix_ms: now + 600000L,
    provision_verified: true,
    revoke_verified: true,
    sanitize_verified: true,
    quarantine_verified: true,
    signature: "0000000000000000000000000000000000000000000000000000000000000000",
  }
}

///|
fn machine_dedicated_template() -> @deployment.ModelServiceTemplate {
  {
    template_id: "text-small",
    version: "v1",
    display_name: "Text small",
    description: "Approved dedicated text service",
    model_selector: "text.default",
    model_id: "model.text",
    model_version: "v1",
    artifact: {
      digest: "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
      uri: "s3://models/model.text/v1",
      size_bytes: 1024L,
      signature_ref: "s3://models/model.text/v1.sig",
    },
    runtime: {
      name: "text-runtime",
      image_digest: "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
      version: "runtime-v1",
      architectures: ["nvidia-gb10"],
      capabilities: [TextGenerate],
      supports_batching: false,
      supports_multi_node: false,
    },
    capability: TextGenerate,
    architecture: "nvidia-gb10",
    resources: {
      accelerator_count: 1,
      accelerator_memory_mib: 1024,
      cpu_millis: 1000,
      memory_mib: 2048,
    },
    network: {
      allow_controller: true,
      allow_artifact_store: true,
      allowed_egress: [],
    },
    health: {
      readiness_path: "/health",
      interval_ms: 1000,
      failure_threshold: 3,
      termination_grace_ms: 30000,
    },
    data_policy: {
      classification: Internal,
      retention: Ephemeral,
      allow_cache: false,
      allow_training_reuse: false,
    },
    secret_refs: ["runtime-token"],
    rollout: {
      canary_replicas: 1,
      automatic_promotion: false,
      automatic_rollback: true,
      readiness_timeout_ms: 60000L,
    },
    approval_receipt: "",
    signature: "",
  }
}

///|
test "paid Spark inventory closes when measured unified memory is busy or stale" {
  let now = 1900000000000L
  let sample : @contracts.TelemetrySample = {
    node_id: "spark-179",
    deployment_id: "",
    metric: "host_memory_available_mib",
    value: 120000.0,
    timestamp_unix_ms: now - 100L,
  }
  assert_true(
    machine_unified_memory_ready(
      "nvidia-sm121",
      "spark-179",
      124608L,
      [sample],
      now,
      1000L,
    ),
  )
  assert_false(
    machine_unified_memory_ready(
      "nvidia-sm121",
      "spark-179",
      124608L,
      [{ ..sample, value: 10240.0, }],
      now,
      1000L,
    ),
  )
  assert_false(
    machine_unified_memory_ready(
      "nvidia-sm121",
      "spark-179",
      124608L,
      [sample],
      now,
      50L,
    ),
  )
  assert_false(
    machine_unified_memory_ready(
      "nvidia-sm121",
      "spark-179",
      124608L,
      [],
      now,
      1000L,
    ),
  )
  assert_true(
    machine_unified_memory_ready(
      "nvidia-rtx-5060-ti",
      "node-a",
      16384L,
      [],
      now,
      1000L,
    ),
  )
}

///|
async fn machine_dedicated_registry(
  path : String,
  template : @deployment.ModelServiceTemplate,
) -> @registry.FileRegistry {
  let registry = @registry.FileRegistry::open(path)
  registry.register_runtime(template.runtime)
  registry.register_model({
    model_id: template.model_id,
    version: template.model_version,
    artifact: template.artifact,
    license_id: "license.text",
    provenance: "upstream",
    compatible_architectures: [template.architecture],
    minimum_memory_mib: 1024,
    state: Candidate,
  })
  registry.record_license({
    license_id: "license.text",
    model_id: template.model_id,
    status: Accepted,
    accepted_by: "operator",
    evidence_ref: "license-review",
    expires_unix_ms: None,
  })
  for digest in [template.artifact.digest, template.runtime.image_digest] {
    registry.record_verification({
      digest,
      signature_verified: true,
      provenance_verified: true,
      verified_unix_ms: 1L,
      verifier: "test",
    })
  }
  registry.record_evaluation({
    evaluation_id: "eval.text.v1",
    model_id: template.model_id,
    model_version: template.model_version,
    suite_version: "suite-v1",
    passed: true,
    score: 1.0,
    benchmark: {
      profile_id: "profile-v1",
      model_id: template.model_id,
      model_version: template.model_version,
      runtime_version: template.runtime.version,
      hardware_profile: template.architecture,
      workload_profile: "smoke",
      p50_ms: 1.0,
      p95_ms: 2.0,
      p99_ms: 3.0,
      throughput_per_second: 1.0,
      peak_memory_mib: 1024,
    },
    evidence_ref: "evaluation-report",
  })
  ignore(registry.approve(template.model_id, template.model_version, 2L))
  ignore(
    registry.promote(
      template.model_selector,
      template.model_id,
      template.model_version,
      Canary,
      "operator",
      3L,
    ),
  )
  registry
}

///|
async fn checkout_fixture_callback(
  service : ApiService,
  callback : @commercial_integrations.ExternalCallback,
) -> HttpReply {
  let body = callback.to_json().stringify()
  let timestamp = callback.provider_event_unix_ms
  service.handle(
    Post,
    "/v1/provider-callbacks/commercial",
    {
      "X-LunaNexa-Provider": callback.provider,
      "X-LunaNexa-Environment": callback.environment,
      "X-LunaNexa-Event-Id": callback.callback_id,
      "X-LunaNexa-Event-Timestamp": timestamp.to_string(),
      "X-LunaNexa-Signature": provider_callback_signature(
        callback.provider,
        callback.environment,
        callback.callback_id,
        timestamp,
        body,
        "provider-callback-secret-more-than-32-bytes",
      ),
    },
    body,
  )
}

///|
async fn exercise_cancelled_checkouts(
  service : ApiService,
  machine_store : @machinecommerce_store.MachineCommerceStore,
  leases : @nodelease_store.FileExclusiveLeaseStore,
  customer_headers : Map[String, String],
  quote_intent : TestMachineQuoteRequest,
) -> Unit {
  let orders = "/v1/portal/self/machine-orders"
  let provider_path = "/internal/v1/commercial-provider/requests"
  let adapter = {
    "Authorization": "Bearer provider-adapter-token-more-than-32-bytes",
  }
  let before_leases = leases.leases()
  for checkout_exists in [false, true] {
    let order_id = if checkout_exists {
      "cancelled-paid-late"
    } else {
      "cancelled-before-checkout"
    }
    let quote_id = order_id + "-quote"
    let intent : TestMachineOrderRequest = {
      order_id,
      idempotency_key: order_id,
      quote_id,
    }
    let quote_body = ToJson::to_json({
      ..quote_intent,
      quote_id,
      idempotency_key: quote_id,
    }).stringify()
    assert_eq(
      service.handle(
        Post,
        "/v1/portal/self/machine-quotes",
        customer_headers,
        quote_body,
      ).status,
      201,
    )
    let order_body = ToJson::to_json(intent).stringify()
    let payment_id = "payment-" +
      provider_request_digest(
        "org-a",
        machine_payment_transaction_ref(order_id),
      )
    let claimed_checkout = if checkout_exists {
      assert_eq(
        service.handle(Post, orders, customer_headers, order_body).status,
        202,
      )
      let response = service.handle(Get, provider_path, adapter, "")
      let intents : Array[@commercial_integrations.ExternalProviderIntent] = @json.from_json(
        @json.parse(response.body),
      )
      let checkout = intents
        .iter()
        .find_first(intent => intent.record_id == payment_id)
        .unwrap()
      assert_eq(checkout.original_checkout_ref, None)
      Some(checkout)
    } else {
      ignore(
        machine_store.create_order(
          {
            order_id,
            quote_id,
            idempotency_key: intent.idempotency_key,
            tenant_ref: "tenant-a",
            organization_id: "org-a",
            project_id: "project-a",
            purchaser_subject_ref: "subject-a",
          },
          @async.now(),
        ),
      )
      None
    }
    let waiting = machine_store.order(order_id).unwrap()
    let cancel_body = @machinecommerce.MachineOrderAction::{
        idempotency_key: order_id + "-cancel",
        expected_generation: waiting.generation,
        reason: "customer closed checkout",
      }
      .to_json()
      .stringify()
    let disabled = { ..service, credential_issuer_adapter_token: None, }
    assert_eq(
      disabled.handle(
        Post,
        "\{orders}/\{order_id}/cancel",
        customer_headers,
        cancel_body,
      ).status,
      200,
    )
    let cancelled = machine_store.order(order_id).unwrap()
    assert_eq(cancelled.state, Cancelled)
    assert_false(
      service.handle(Get, provider_path, adapter, "").body.contains(payment_id),
    )
    let existing = service.commercial_integrations.record_by_id(payment_id)
    let replay = service.handle(Post, orders, customer_headers, order_body)
    assert_eq(replay.status, 409)
    assert_true(replay.body.contains("MachineCheckoutClosed"))
    assert_eq(
      service.commercial_integrations.record_by_id(payment_id),
      existing,
    )
    if !checkout_exists {
      assert_eq(existing, None)
      continue
    }
    let payment = existing.unwrap()
    let accepted = @async.now()
    let receipt : @commercial_integrations.ExternalDispatchReceipt = {
      record_id: payment_id,
      provider: payment.provider,
      environment: payment.environment,
      external_ref: payment.external_ref,
      action_url: "https://provider.example/in-flight-cancelled-checkout",
      action_expires_unix_ms: accepted + 2L,
      accepted_unix_ms: accepted,
    }
    // A provider can finish dispatch it picked up before the cancellation.
    assert_eq(
      service.handle(
        Post,
        "/internal/v1/commercial-provider/dispatch-receipts",
        adapter,
        receipt.to_json().stringify(),
      ).status,
      200,
    )
    let visible = service.handle(
      Get,
      "/v1/portal/self/provider-requests",
      customer_headers,
      "",
    )
    assert_eq(visible.status, 200)
    assert_true(visible.body.contains(payment_id))
    assert_false(visible.body.contains(receipt.action_url))
    while @async.now() < receipt.action_expires_unix_ms {
      @async.sleep(1)
    }
    let replay = service.handle(Post, orders, customer_headers, order_body)
    assert_eq(replay.status, 409)
    assert_true(replay.body.contains("MachineCheckoutClosed"))
    assert_eq(
      service.commercial_integrations.record_by_id(payment_id).unwrap().state,
      Submitted,
    )
    let paid : @commercial_integrations.ExternalCallback = {
      callback_id: "cancelled-checkout-settled",
      record_id: payment_id,
      organization_id: cancelled.organization_id,
      provider: payment.provider,
      environment: payment.environment,
      external_ref: payment.external_ref,
      expected_previous_state: Submitted,
      next_state: Settled,
      amount_minor: Some(cancelled.quoted_total.minor_units),
      currency: Some(cancelled.quoted_total.currency),
      document_hash: None,
      provider_event_unix_ms: accepted,
      received_unix_ms: accepted,
      signature_verified: false,
    }
    assert_eq(
      checkout_fixture_callback(disabled, {
        ..paid,
        callback_id: "cancelled-checkout-underpaid",
        amount_minor: Some(cancelled.quoted_total.minor_units - 1L),
      }).status,
      409,
    )
    let mismatched = {
      ..payment,
      record_id: "wrong-checkout-record",
      external_ref: "wrong-checkout-payment",
    }
    ignore(service.commercial_integrations.register(mismatched))
    assert_eq(
      checkout_fixture_callback(disabled, {
        ..paid,
        callback_id: "wrong-checkout-settlement",
        record_id: mismatched.record_id,
        external_ref: mismatched.external_ref,
        expected_previous_state: Pending,
      }).status,
      409,
    )
    assert_eq(machine_store.order(order_id), Some(cancelled))
    let before_payment = service.commercial_integrations.durable_snapshot()
    assert_eq(checkout_fixture_callback(disabled, paid).status, 200)
    let pending_refund = machine_store.order(order_id).unwrap()
    assert_eq(pending_refund.state, CancellationPending)
    assert_eq(pending_refund.payment_event_id, Some(paid.callback_id))
    assert_false(pending_refund.capacity_reserved)
    assert_eq(pending_refund.target_lease_ref, None)
    assert_eq(pending_refund.target_deployment_ref, None)
    assert_eq(pending_refund.active_started_unix_ms, None)
    assert_true(
      checkout_fixture_callback(disabled, paid).body.contains("Replayed"),
    )
    assert_eq(machine_store.order(order_id), Some(pending_refund))
    let refund_id = "refund-" + machine_order_refund_digest(pending_refund)
    let interrupted = {
      ..disabled,
      commercial_integrations: @commercial_integrations.IntegrationStore::from_durable_snapshot(
        before_payment,
      ),
    }
    interrupted.reconcile_machine_compensation(
      machine_store,
      pending_refund,
      @async.now(),
    )
    assert_eq(interrupted.commercial_integrations.record_by_id(refund_id), None)
    for _ in 0..<2 {
      disabled.reconcile_machine_compensation(
        machine_store,
        pending_refund,
        @async.now(),
      )
    }
    let refund = service.commercial_integrations
      .record_by_id(refund_id)
      .unwrap()
    assert_eq(refund.kind, PaymentRefund)
    assert_eq(refund.state, Pending)
    assert_eq(refund.expected_amount_minor, paid.amount_minor)
    assert_eq(refund.currency, paid.currency)
    assert_eq(refund.money_scale, Some(cancelled.quoted_total.scale))
    let claimed = service.handle(Get, provider_path, adapter, "")
    assert_eq(claimed.status, 200)
    let intents : Array[@commercial_integrations.ExternalProviderIntent] = @json.from_json(
      @json.parse(claimed.body),
    )
    let refund_intent = intents
      .iter()
      .find_first(intent => intent.record_id == refund_id)
      .unwrap()
    let checkout = claimed_checkout.unwrap()
    assert_eq(refund_intent.original_checkout_ref, Some(checkout.external_ref))
    assert_eq(
      refund_intent.expected_amount_minor,
      checkout.expected_amount_minor,
    )
    let provider_payments = Map([(checkout.external_ref, paid)])
    // The mock adapter can resolve the paid transaction using only its outbox.
    let original = provider_payments
      .get(refund_intent.original_checkout_ref.unwrap())
      .unwrap()
    let untrusted = service.handle(
      Get,
      provider_path,
      { "Authorization": "Bearer operator-token" },
      "",
    )
    assert_eq(untrusted.status, 401)
    assert_false(untrusted.body.contains(checkout.external_ref))
    for
      (path, headers) in [
        ("/v1/portal/self/provider-requests", customer_headers),
        (
          "/v1/commercial/organizations/org-a/integrations",
          { "Authorization": "Bearer operator-token" },
        ),
      ] {
      let public = service.handle(Get, path, headers, "")
      assert_eq(public.status, 200)
      assert_true(public.body.contains(refund_id))
      assert_false(public.body.contains("original_checkout_ref"))
      assert_false(public.body.contains(checkout.external_ref))
    }
    for
      (original_payment, settlement_id) in [
        (None, None),
        (Some(payment), None),
        (
          Some({ ..payment, organization_id: "org-other", }),
          Some(paid.callback_id),
        ),
        (
          Some({ ..payment, provider: "provider-other", }),
          Some(paid.callback_id),
        ),
        (
          Some({ ..payment, environment: "other-environment", }),
          Some(paid.callback_id),
        ),
        (Some(payment), Some("other-payment-event")),
      ] {
      let inbox = @commercial_integrations.IntegrationStore::new()
      ignore(inbox.register(refund))
      if original_payment is Some(payment) {
        ignore(inbox.register(payment))
        if settlement_id is Some(event_id) {
          ignore(
            inbox.reconcile_callback({
              ..paid,
              callback_id: event_id,
              organization_id: payment.organization_id,
              provider: payment.provider,
              environment: payment.environment,
              expected_previous_state: Pending,
              signature_verified: true,
            }),
          )
        }
      }
      let wrong = { ..service, commercial_integrations: inbox, }
      let outbox = wrong.handle(Get, provider_path, adapter, "")
      assert_eq(outbox.status, 200)
      assert_false(outbox.body.contains(refund_id))
      assert_eq(inbox.record_by_id(refund_id), Some(refund))
    }
    assert_eq(machine_store.order(order_id), Some(pending_refund))
    let refunded_at = @async.now()
    let dispatched = service.handle(
      Post,
      "/internal/v1/commercial-provider/dispatch-receipts",
      adapter,
      @commercial_integrations.ExternalDispatchReceipt::{
        record_id: refund_intent.record_id,
        provider: refund_intent.provider,
        environment: refund_intent.environment,
        external_ref: refund_intent.external_ref,
        action_url: "https://provider.example/refunds/cancelled-checkout",
        action_expires_unix_ms: refunded_at + 60000L,
        accepted_unix_ms: refunded_at,
      }
      .to_json()
      .stringify(),
    )
    assert_eq(dispatched.status, 200)
    let refund_callback = {
      ..original,
      callback_id: "cancelled-checkout-refunded",
      record_id: refund_intent.record_id,
      external_ref: refund_intent.external_ref,
      expected_previous_state: Submitted,
      next_state: Refunded,
      provider_event_unix_ms: refunded_at,
      received_unix_ms: refunded_at,
    }
    assert_eq(checkout_fixture_callback(disabled, refund_callback).status, 200)
    disabled.reconcile_machine_compensation(
      machine_store,
      pending_refund,
      @async.now(),
    )
    let after = machine_store.order(order_id).unwrap()
    assert_eq(after.state, Cancelled)
    assert_eq(after.compensation_ref, Some("refund:" + refund_id))
    assert_false(after.capacity_reserved)
    assert_eq(leases.leases(), before_leases)
    assert_eq(checkout_fixture_callback(disabled, paid).status, 200)
    assert_eq(checkout_fixture_callback(disabled, refund_callback).status, 200)
    assert_eq(machine_store.order(order_id), Some(after))
  }
}

///|
async test "settled bare order provisions internally without leaking its node" {
  let directory = @fs.tmpdir(prefix="lunanexa-machine-order-reconcile-")
  let now = @async.now()
  let durable = @store.FileStore::open("\{directory}/state.json")
  durable.fence_controller(1L)
  let heartbeat : @contracts.NodeHeartbeat = {
    node_id: "physical-node-a",
    state: Active,
    observed_generation: 1L,
    controller_epoch: 1L,
    inventory: {
      node_id: "physical-node-a",
      agent_version: "0.1.0",
      os_release: "test",
      runtime_names: ["text-runtime"],
      accelerators: [
        {
          device_id: "gpu-private-0",
          architecture: "nvidia-rtx-5060-ti",
          memory_total_mib: 16384,
          memory_free_mib: 16384,
          healthy: true,
        },
      ],
      labels: {
        "lunanexa.io/region": "cn-north-1",
        "lunanexa.io/usage-pool": "enterprise-dedicated",
        "lunanexa.io/host-cpu-count": "16",
        "lunanexa.io/host-memory-mib": "16384",
      },
      taints: [],
    },
    running_deployments: [],
    runtime_endpoints: None,
    timestamp_unix_ms: now,
    signature: "test",
  }
  durable.put_heartbeat(heartbeat)
  durable.put_heartbeat({
    node_id: "aaa-wrong-region-node",
    state: Active,
    observed_generation: 1L,
    controller_epoch: 1L,
    inventory: {
      node_id: "aaa-wrong-region-node",
      agent_version: "0.1.0",
      os_release: "test",
      runtime_names: ["text-runtime"],
      accelerators: [
        {
          device_id: "gpu-wrong-region",
          architecture: "nvidia-rtx-5060-ti",
          memory_total_mib: 16384,
          memory_free_mib: 16384,
          healthy: true,
        },
      ],
      labels: {
        "lunanexa.io/region": "cn-south-1",
        "lunanexa.io/usage-pool": "enterprise-dedicated",
        "lunanexa.io/host-cpu-count": "16",
        "lunanexa.io/host-memory-mib": "16384",
      },
      taints: [],
    },
    running_deployments: [],
    runtime_endpoints: None,
    timestamp_unix_ms: now,
    signature: "test",
  })
  let machine_store = @machinecommerce_store.MachineCommerceStore::open(
    "\{directory}/machine-commerce.json",
    "machine-commerce-reconciler-test-secret-more-than-32-bytes",
  )
  ignore(
    machine_store.put_offering({
      offering_id: "bare-self-service",
      sku: "rtx-5060ti-machine",
      display_name: "RTX 5060 Ti machine",
      kind: BareMachine,
      region: "cn-north-1",
      accelerator_class: "nvidia-rtx-5060-ti",
      accelerator_count: 1L,
      memory_mib: 16384L,
      cpu_count: 16L,
      meter: "exclusive-node-second",
      unit_price: { minor_units: 2L, currency: "CNY", scale: 2, },
      billing_quantum_seconds: 60L,
      price_unit_seconds: None,
      minimum_duration_seconds: 60L,
      maximum_duration_seconds: 86400L,
      capacity_total: 1L,
      allowed_model_template_refs: [],
      state: OfferingActive,
      generation: 1L,
      created_unix_ms: now - 10L,
      updated_unix_ms: now - 10L,
    }),
  )
  let (quote, _) = machine_store.create_quote(
    {
      quote_id: "bare-quote-a",
      idempotency_key: "bare-quote-a",
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      project_id: "project-a",
      purchaser_subject_ref: "subject-a",
      offering_id: "bare-self-service",
      quantity: 1L,
      duration_seconds: 3600L,
      unix_username: Some("developer"),
      requested_model_selector: None,
      model_template_ref: None,
      valid_for_ms: 60000L,
    },
    now,
  )
  let (created, _) = machine_store.create_order(
    {
      order_id: "bare-order-a",
      idempotency_key: "bare-order-a",
      quote_id: quote.quote_id,
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      project_id: "project-a",
      purchaser_subject_ref: "subject-a",
    },
    now,
  )
  ignore(
    machine_store.activate_settled_payment(
      created.order_id,
      {
        provider_event_id: "provider-event-a",
        payment_ref: "provider:payment-a",
        settled_amount: quote.total,
      },
      now,
    ),
  )
  let (refund_quote, _) = machine_store.create_quote(
    {
      quote_id: "refund-quote-a",
      idempotency_key: "refund-quote-a",
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      project_id: "project-a",
      purchaser_subject_ref: "subject-a",
      offering_id: "bare-self-service",
      quantity: 1L,
      duration_seconds: 3600L,
      unix_username: Some("developer"),
      requested_model_selector: None,
      model_template_ref: None,
      valid_for_ms: 60000L,
    },
    now,
  )
  let (refund_order, _) = machine_store.create_order(
    {
      order_id: "refund-order-a",
      idempotency_key: "refund-order-a",
      quote_id: refund_quote.quote_id,
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      project_id: "project-a",
      purchaser_subject_ref: "subject-a",
    },
    now,
  )
  let (compensating, _) = machine_store.activate_settled_payment(
    refund_order.order_id,
    {
      provider_event_id: "provider-event-refund-a",
      payment_ref: "provider:payment-refund-a",
      settled_amount: refund_quote.total,
    },
    now,
  )
  assert_eq(compensating.state, CompensationPending)
  let leases = @nodelease_store.FileExclusiveLeaseStore::open(
    "\{directory}/exclusive-leases.json",
    "machine-order-exclusive-lease-test-secret",
  )
  let portal = @portal_store.FilePortalStore::open("\{directory}/portal.json")
  ignore(
    portal.put_membership({
      membership_id: "member-a",
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      subject_ref: "subject-a",
      roles: [LegalSigner, LeaseRequester, BillingViewer],
      active: true,
      created_unix_ms: now,
    }),
  )
  let commercial = @commercial.CommercialStore::new()
  commercial.add_organization({
    organization_id: "org-a",
    display_name: "Self-service organization",
    state: Active,
    verification_ref: Some("provider:verified-org-a"),
    legal_profile: None,
    created_unix_ms: now,
  })
  commercial.add_cost_center({
    cost_center_id: "cost-a",
    organization_id: "org-a",
    parent_cost_center_id: None,
    display_name: "Default",
    created_unix_ms: now,
  })
  commercial.add_project({
    project_id: "project-a",
    organization_id: "org-a",
    cost_center_id: "cost-a",
    display_name: "Default project",
    created_unix_ms: now,
  })
  commercial.grant_role({
    grant_id: "grant-a",
    organization_id: "org-a",
    user_id: "subject-a",
    role: OrganizationOwner,
    granted_by: "subject-a",
    granted_unix_ms: now,
    expires_unix_ms: None,
  })
  let terms_hash = "sha256:cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc"
  commercial.register_agreement_template({
    template_id: "machine-public-terms",
    agreement_type: "machine-self-service",
    version: "v1",
    locale: "en-US",
    effective_unix_ms: now - 1L,
    rendered_document_hash: terms_hash,
    document_uri: Some("/docs/machine-self-service/v1"),
    state: DraftTemplate,
    created_unix_ms: now - 1L,
  })
  ignore(
    commercial.set_template_state("machine-public-terms", "v1", ReadyTemplate),
  )
  let base_offering = machine_store.snapshot().offerings[0]
  ignore(
    machine_store.put_offering({
      ..base_offering,
      offering_id: "bare-self-checkout",
      sku: "rtx-5060ti-checkout",
    }),
  )
  ignore(
    machine_store.put_offering({
      ..base_offering,
      offering_id: "bare-wrong-region",
      sku: "rtx-5060ti-wrong-region",
      region: "eu-west-1",
    }),
  )
  ignore(
    machine_store.put_offering({
      ..base_offering,
      offering_id: "dedicated-self-checkout",
      sku: "rtx-5060ti-endpoint",
      kind: DedicatedEndpoint,
      allowed_model_template_refs: ["text-small:v1"],
    }),
  )
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "http://127.0.0.1:1/v1/responses",
    "runtime-secret",
    "runtime-v1",
    "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    allow_http_loopback=true,
  )
  let configured = ApiService::new(
      durable, runtime, "operator-token", "inference-token", "node-token", "0.1.0",
    )
    .with_exclusive_lease_store(leases)
    .with_machine_helper_adapter_evidence(verified_machine_commerce_helper())
    .with_lease_helper_receipt_secret(
      "machine-test-helper-receipt-key-more-than-32-bytes",
    )
    .with_portal_store(portal)
    .with_machine_commerce_store(machine_store)
    .with_provider_callback_secrets({
      "provider-a|sandbox": "provider-callback-secret-more-than-32-bytes",
    })
    .with_commercial_provider_adapter(
      "provider-adapter-token-more-than-32-bytes", "provider-a", "sandbox", "https://provider.example",
    )
  let without_evidence = { ..configured, commercial_store: commercial, }.with_credential_issuer_adapter_token(
    "paid-machine-test-issuer-adapter-token",
  )
  let service = without_evidence.with_credential_handoff_store(
    customer_machine_test_credentials(directory, now),
  )
  let issuer_unavailable = { ..service, credential_issuer_adapter_token: None, }
  let unverified_service = { ..service, machine_helper_adapter_evidence: None, }
  assert_eq(
    unverified_service.machine_bare_node(base_offering, @async.now()),
    None,
  )
  let customer_headers = {
    "Authorization": "Bearer inference-token",
    "X-LunaNexa-Subject": "subject-a",
    "X-LunaNexa-Organization": "org-a",
  }
  let terms = service.handle(
    Get,
    "/v1/portal/self/machine-terms",
    customer_headers,
    "",
  )
  assert_eq(terms.status, 200)
  assert_true(terms.body.contains(terms_hash))
  assert_true(terms.body.contains("/docs/machine-self-service/v1"))
  let terms_intent : TestMachineTermsAcceptanceRequest = {
    idempotency_key: "accept-machine-terms-a",
    template_version: "v1",
    rendered_document_hash: terms_hash,
    document_uri: "/docs/machine-self-service/v1",
    presentation_context_hash: "sha256:dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd",
    network_context_hash: "sha256:eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee",
  }
  let accepted_terms = service.handle(
    Post,
    "/v1/portal/self/machine-terms/accept",
    customer_headers,
    ToJson::to_json(terms_intent).stringify(),
  )
  assert_eq(accepted_terms.status, 201)
  let advanced_clock = @async.now()
  while @async.now() == advanced_clock {
    @async.sleep(1)
  }
  let reloaded = {
    ..service,
    commercial_store: @commercial.CommercialStore::from_durable_snapshot(
      service.commercial_store.durable_snapshot(),
    ),
  }
  let replayed_terms = reloaded.handle(
    Post,
    "/v1/portal/self/machine-terms/accept",
    customer_headers,
    ToJson::to_json(terms_intent).stringify(),
  )
  assert_eq(replayed_terms.status, 200)
  assert_eq(replayed_terms.body, accepted_terms.body)
  let changed_terms = reloaded.handle(
    Post,
    "/v1/portal/self/machine-terms/accept",
    customer_headers,
    ToJson::to_json({
      ..terms_intent,
      network_context_hash: terms_intent.presentation_context_hash,
    }).stringify(),
  )
  assert_eq(changed_terms.status, 409)
  let paid_offering = machine_store
    .active_offerings()
    .iter()
    .find_first(value => value.offering_id == "bare-self-checkout")
    .unwrap()
  for pool in ["trial", ""] {
    let labels = heartbeat.inventory.labels.copy()
    labels["lunanexa.io/usage-pool"] = pool
    durable.put_heartbeat({
      ..heartbeat,
      inventory: { ..heartbeat.inventory, labels, },
    })
    assert_eq(service.machine_offering_nodes(paid_offering, now).length(), 0)
  }
  durable.put_heartbeat(heartbeat)
  for
    limits in [
      ("15", "16384"),
      ("16", "16383"),
      ("", "16384"),
      ("16", "invalid"),
    ] {
    let labels = heartbeat.inventory.labels.copy()
    labels["lunanexa.io/host-cpu-count"] = limits.0
    labels["lunanexa.io/host-memory-mib"] = limits.1
    durable.put_heartbeat({
      ..heartbeat,
      inventory: { ..heartbeat.inventory, labels, },
    })
    let offering = machine_store
      .active_offerings()
      .iter()
      .find_first(value => value.offering_id == "bare-self-checkout")
      .unwrap()
    assert_eq(service.machine_offering_nodes(offering, now).length(), 0)
  }
  durable.put_heartbeat({
    ..heartbeat,
    inventory: {
      ..heartbeat.inventory,
      taints: ["node.kubernetes.io/disk-pressure:NoSchedule"],
    },
  })
  let tainted_quote = service.handle(
    Post,
    "/v1/portal/self/machine-quotes",
    customer_headers,
    ToJson::to_json(TestMachineQuoteRequest::{
      quote_id: "tainted-node-quote",
      idempotency_key: "tainted-node-quote",
      project_id: "project-a",
      offering_id: "bare-self-checkout",
      quantity: 1L,
      duration_seconds: 3600L,
      unix_username: Some("developer"),
      requested_model_selector: None,
      model_template_ref: None,
    }).stringify(),
  )
  assert_eq(tainted_quote.status, 409)
  assert_true(tainted_quote.body.contains("CapacityUnavailable"))
  durable.put_heartbeat(heartbeat)
  let quote_path = "/v1/portal/self/machine-quotes"
  let order_path = "/v1/portal/self/machine-orders"
  let self_quote_intent : TestMachineQuoteRequest = {
    quote_id: "self-quote-b",
    idempotency_key: "self-quote-b",
    project_id: "project-a",
    offering_id: "bare-self-checkout",
    quantity: 1L,
    duration_seconds: 3600L,
    unix_username: Some("developer"),
    requested_model_selector: None,
    model_template_ref: None,
  }
  let self_quote_body = ToJson::to_json(self_quote_intent).stringify()
  for unavailable in [without_evidence, issuer_unavailable] {
    let blocked_quote = unavailable.handle(
      Post,
      quote_path,
      customer_headers,
      self_quote_body,
    )
    assert_eq(blocked_quote.status, 503)
    assert_true(blocked_quote.body.contains("MachineSshUnavailable"))
    assert_eq(machine_store.quote(self_quote_intent.quote_id), None)
  }
  let dedicated_quote = issuer_unavailable.handle(
    Post,
    quote_path,
    customer_headers,
    ToJson::to_json({
      ..self_quote_intent,
      quote_id: "dedicated-quote",
      idempotency_key: "dedicated-quote",
      offering_id: "dedicated-self-checkout",
      unix_username: None,
      requested_model_selector: Some("text-small"),
      model_template_ref: Some("text-small:v1"),
    }).stringify(),
  )
  assert_eq(dedicated_quote.status, 201)
  let dedicated_checkout = issuer_unavailable.handle(
    Post,
    order_path,
    customer_headers,
    ToJson::to_json(TestMachineOrderRequest::{
      order_id: "dedicated-order",
      idempotency_key: "dedicated-order",
      quote_id: "dedicated-quote",
    }).stringify(),
  )
  assert_eq(dedicated_checkout.status, 202)
  let dedicated_payment_id = "payment-" +
    provider_request_digest(
      "org-a",
      machine_payment_transaction_ref("dedicated-order"),
    )
  let dedicated_payment = service.commercial_integrations
    .record_by_id(dedicated_payment_id)
    .unwrap()
  let paid_at = @async.now()
  assert_eq(
    checkout_fixture_callback(issuer_unavailable, {
      callback_id: "dedicated-order-paid",
      record_id: dedicated_payment_id,
      organization_id: "org-a",
      provider: dedicated_payment.provider,
      environment: dedicated_payment.environment,
      external_ref: dedicated_payment.external_ref,
      expected_previous_state: Pending,
      next_state: Settled,
      amount_minor: dedicated_payment.expected_amount_minor,
      currency: dedicated_payment.currency,
      document_hash: None,
      provider_event_unix_ms: paid_at,
      received_unix_ms: paid_at,
      signature_verified: false,
    }).status,
    200,
  )
  let dedicated_paid = machine_store.order("dedicated-order").unwrap()
  assert_eq(dedicated_paid.state, PaymentSettled)
  assert_eq(
    issuer_unavailable.handle(
      Post,
      order_path + "/dedicated-order/cancel",
      customer_headers,
      @machinecommerce.MachineOrderAction::{
        idempotency_key: "cancel-dedicated-paid-order",
        expected_generation: dedicated_paid.generation,
        reason: "customer cancelled before provisioning",
      }
      .to_json()
      .stringify(),
    ).status,
    200,
  )
  let dedicated_cancelled = machine_store.order("dedicated-order").unwrap()
  assert_eq(dedicated_cancelled.state, CancellationPending)
  assert_eq(dedicated_cancelled.failure_code, Some("CustomerCancellation"))
  assert_eq(dedicated_cancelled.payment_event_id, Some("dedicated-order-paid"))
  issuer_unavailable.reconcile_machine_compensation(
    machine_store,
    dedicated_cancelled,
    @async.now(),
  )
  let refund_id = "refund-" + machine_order_refund_digest(dedicated_cancelled)
  let refund = service.commercial_integrations.record_by_id(refund_id).unwrap()
  assert_eq(refund.kind, PaymentRefund)
  assert_eq(
    refund.expected_amount_minor,
    dedicated_payment.expected_amount_minor,
  )
  let self_quote = service.handle(
    Post,
    quote_path,
    customer_headers,
    self_quote_body,
  )
  assert_eq(self_quote.status, 201)
  let retained_quote = issuer_unavailable.handle(
    Post,
    quote_path,
    customer_headers,
    self_quote_body,
  )
  assert_eq(retained_quote.status, 200)
  assert_eq(retained_quote.body, self_quote.body)
  exercise_cancelled_checkouts(
    service, machine_store, leases, customer_headers, self_quote_intent,
  )
  let unavailable_quote = service.handle(
    Post,
    "/v1/portal/self/machine-quotes",
    customer_headers,
    ToJson::to_json(TestMachineQuoteRequest::{
      quote_id: "wrong-region-quote",
      idempotency_key: "wrong-region-quote",
      project_id: "project-a",
      offering_id: "bare-wrong-region",
      quantity: 1L,
      duration_seconds: 3600L,
      unix_username: Some("developer"),
      requested_model_selector: None,
      model_template_ref: None,
    }).stringify(),
  )
  assert_eq(unavailable_quote.status, 409)
  assert_true(unavailable_quote.body.contains("CapacityUnavailable"))
  let self_order_intent = ToJson::to_json(TestMachineOrderRequest::{
    order_id: "self-order-b",
    idempotency_key: "self-order-b",
    quote_id: "self-quote-b",
  }).stringify()
  let payment_id = "payment-" +
    provider_request_digest("org-a", "machine-order:self-order-b")
  let rejected_checkout = issuer_unavailable.handle(
    Post,
    order_path,
    customer_headers,
    self_order_intent,
  )
  assert_eq(rejected_checkout.status, 503)
  assert_true(rejected_checkout.body.contains("MachineSshUnavailable"))
  assert_eq(machine_store.order("self-order-b"), None)
  assert_eq(service.commercial_integrations.record_by_id(payment_id), None)
  // A previous request can have saved an order before its checkout write failed.
  let (retained_order, _) = machine_store.create_order(
    {
      order_id: "self-order-b",
      idempotency_key: "self-order-b",
      quote_id: "self-quote-b",
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      project_id: "project-a",
      purchaser_subject_ref: "subject-a",
    },
    @async.now(),
  )
  let retry_without_checkout = issuer_unavailable.handle(
    Post,
    order_path,
    customer_headers,
    self_order_intent,
  )
  assert_eq(retry_without_checkout.status, 503)
  assert_true(retry_without_checkout.body.contains("MachineSshUnavailable"))
  assert_eq(machine_store.order("self-order-b"), Some(retained_order))
  assert_eq(service.commercial_integrations.record_by_id(payment_id), None)
  let self_order = service.handle(
    Post,
    "/v1/portal/self/machine-orders",
    customer_headers,
    self_order_intent,
  )
  assert_eq(self_order.status, 202)
  assert_true(self_order.body.contains("checkout"))
  assert_false(self_order.body.contains("physical-node-a"))
  let payment_record = service.commercial_integrations
    .record_by_id(payment_id)
    .unwrap()
  assert_eq(payment_record.state, Pending)
  let pending_checkout = issuer_unavailable.handle(
    Post,
    order_path,
    customer_headers,
    self_order_intent,
  )
  assert_eq(pending_checkout.status, 202)
  assert_eq(pending_checkout.body, self_order.body)
  assert_eq(
    service.commercial_integrations.record_by_id(payment_id),
    Some(payment_record),
  )
  for (lifetime, expires_now) in [(60000L, false), (2L, true)] {
    let integrations = @commercial_integrations.IntegrationStore::from_durable_snapshot(
      service.commercial_integrations.durable_snapshot(),
    )
    let with_issuer = { ..service, commercial_integrations: integrations, }
    let without_issuer = {
      ..issuer_unavailable,
      commercial_integrations: integrations,
    }
    let accepted = @async.now()
    let receipt : @commercial_integrations.ExternalDispatchReceipt = {
      record_id: payment_id,
      provider: payment_record.provider,
      environment: payment_record.environment,
      external_ref: payment_record.external_ref,
      action_url: "https://provider.example/existing-machine-checkout",
      action_expires_unix_ms: accepted + lifetime,
      accepted_unix_ms: accepted,
    }
    assert_eq(
      without_issuer.handle(
        Post,
        "/internal/v1/commercial-provider/dispatch-receipts",
        { "Authorization": "Bearer provider-adapter-token-more-than-32-bytes" },
        receipt.to_json().stringify(),
      ).status,
      200,
    )
    if expires_now {
      while @async.now() < receipt.action_expires_unix_ms {
        @async.sleep(1)
      }
    }
    let prior = integrations.durable_snapshot()
    let replay = without_issuer.handle(
      Post,
      order_path,
      customer_headers,
      self_order_intent,
    )
    assert_eq(integrations.durable_snapshot(), prior)
    if expires_now {
      assert_eq(replay.status, 503)
      assert_true(replay.body.contains("MachineSshUnavailable"))
      let renewed = with_issuer.handle(
        Post,
        order_path,
        customer_headers,
        self_order_intent,
      )
      assert_eq(renewed.status, 202)
      assert_false(renewed.body.contains(receipt.action_url))
      assert_eq(integrations.record_by_id(payment_id).unwrap().state, Pending)
    } else {
      assert_eq(replay.status, 200)
      assert_true(replay.body.contains(receipt.action_url))
    }
  }
  let cross_time = @async.now()
  let cross_callback : @commercial_integrations.ExternalCallback = {
    callback_id: "machine-payment-cross-org",
    record_id: payment_record.record_id,
    organization_id: "org-b",
    provider: "provider-a",
    environment: "sandbox",
    external_ref: payment_record.external_ref,
    expected_previous_state: Pending,
    next_state: Settled,
    amount_minor: payment_record.expected_amount_minor,
    currency: payment_record.currency,
    document_hash: None,
    provider_event_unix_ms: cross_time,
    received_unix_ms: cross_time,
    signature_verified: false,
  }
  let cross_body = cross_callback.to_json().stringify()
  let cross_result = service.handle(
    Post,
    "/v1/provider-callbacks/commercial",
    {
      "X-LunaNexa-Provider": "provider-a",
      "X-LunaNexa-Environment": "sandbox",
      "X-LunaNexa-Event-Id": "machine-payment-cross-org",
      "X-LunaNexa-Event-Timestamp": cross_time.to_string(),
      "X-LunaNexa-Signature": provider_callback_signature(
        "provider-a", "sandbox", "machine-payment-cross-org", cross_time, cross_body,
        "provider-callback-secret-more-than-32-bytes",
      ),
    },
    cross_body,
  )
  assert_eq(cross_result.status, 409)
  let underpaid_time = @async.now()
  let underpaid_callback : @commercial_integrations.ExternalCallback = {
    ..cross_callback,
    callback_id: "machine-payment-underpaid",
    organization_id: "org-a",
    amount_minor: Some(payment_record.expected_amount_minor.unwrap() - 1L),
    provider_event_unix_ms: underpaid_time,
    received_unix_ms: underpaid_time,
  }
  let underpaid_body = underpaid_callback.to_json().stringify()
  let underpaid = service.handle(
    Post,
    "/v1/provider-callbacks/commercial",
    {
      "X-LunaNexa-Provider": "provider-a",
      "X-LunaNexa-Environment": "sandbox",
      "X-LunaNexa-Event-Id": "machine-payment-underpaid",
      "X-LunaNexa-Event-Timestamp": underpaid_time.to_string(),
      "X-LunaNexa-Signature": provider_callback_signature(
        "provider-a", "sandbox", "machine-payment-underpaid", underpaid_time, underpaid_body,
        "provider-callback-secret-more-than-32-bytes",
      ),
    },
    underpaid_body,
  )
  assert_eq(underpaid.status, 409)
  let settled_time = @async.now()
  let settled_callback : @commercial_integrations.ExternalCallback = {
    ..cross_callback,
    callback_id: "machine-payment-settled",
    organization_id: "org-a",
    provider_event_unix_ms: settled_time,
    received_unix_ms: settled_time,
  }
  let settled_body = settled_callback.to_json().stringify()
  let settled_headers = {
    "X-LunaNexa-Provider": "provider-a",
    "X-LunaNexa-Environment": "sandbox",
    "X-LunaNexa-Event-Id": "machine-payment-settled",
    "X-LunaNexa-Event-Timestamp": settled_time.to_string(),
    "X-LunaNexa-Signature": provider_callback_signature(
      "provider-a", "sandbox", "machine-payment-settled", settled_time, settled_body,
      "provider-callback-secret-more-than-32-bytes",
    ),
  }
  assert_eq(
    issuer_unavailable.handle(
      Post,
      "/v1/provider-callbacks/commercial",
      settled_headers,
      settled_body,
    ).status,
    200,
  )
  let callback_order = machine_store.order("self-order-b").unwrap()
  assert_eq(callback_order.state, PaymentSettled)
  let callback_replay = service.handle(
    Post,
    "/v1/provider-callbacks/commercial",
    settled_headers,
    settled_body,
  )
  assert_eq(callback_replay.status, 200)
  assert_true(callback_replay.body.contains("Replayed"))
  assert_eq(
    service.live_machine_availability(
      machine_store,
      paid_offering,
      @async.now(),
    ).capacity_available,
    0L,
  )
  let order_replay = issuer_unavailable.handle(
    Post,
    "/v1/portal/self/machine-orders",
    customer_headers,
    self_order_intent,
  )
  assert_eq(order_replay.status, 200)
  assert_true(order_replay.body.contains("\"result\":\"Replayed\""))
  assert_true(order_replay.body.contains("\"state\":\"PaymentSettled\""))
  let changed_order = service.handle(
    Post,
    "/v1/portal/self/machine-orders",
    customer_headers,
    self_order_intent.replace(
      old="\"idempotency_key\":\"self-order-b\"",
      new="\"idempotency_key\":\"new-order-key\"",
    ),
  )
  assert_eq(changed_order.status, 409)
  assert_true(changed_order.body.contains("CapacityUnavailable"))
  // The paid checkout fixture intentionally waits for expiry. Report current
  // inventory before reconciliation, just as an active node would.
  durable.put_heartbeat({ ..heartbeat, timestamp_unix_ms: @async.now(), })
  service.reconcile_machine_commerce()
  let refund_record = service.commercial_integrations.durable_snapshot().records
    .iter()
    .find_first(record => {
      record.kind == PaymentRefund &&
      record.entitlement_transaction_ref == Some("machine-order:refund-order-a")
    })
    .unwrap()
  assert_eq(
    refund_record.expected_amount_minor,
    Some(refund_quote.total.minor_units),
  )
  let refund_event_time = @async.now()
  let refund_callback : @commercial_integrations.ExternalCallback = {
    callback_id: "refund-callback-a",
    record_id: refund_record.record_id,
    organization_id: "org-a",
    provider: "provider-a",
    environment: "sandbox",
    external_ref: refund_record.external_ref,
    expected_previous_state: Pending,
    next_state: Refunded,
    amount_minor: Some(refund_quote.total.minor_units),
    currency: Some(refund_quote.total.currency),
    document_hash: None,
    provider_event_unix_ms: refund_event_time,
    received_unix_ms: refund_event_time,
    signature_verified: false,
  }
  let refund_body = refund_callback.to_json().stringify()
  let refund_signature = provider_callback_signature(
    "provider-a", "sandbox", "refund-callback-a", refund_event_time, refund_body,
    "provider-callback-secret-more-than-32-bytes",
  )
  let refunded = service.handle(
    Post,
    "/v1/provider-callbacks/commercial",
    {
      "X-LunaNexa-Provider": "provider-a",
      "X-LunaNexa-Environment": "sandbox",
      "X-LunaNexa-Event-Id": "refund-callback-a",
      "X-LunaNexa-Event-Timestamp": refund_event_time.to_string(),
      "X-LunaNexa-Signature": refund_signature,
    },
    refund_body,
  )
  assert_eq(refunded.status, 200)
  service.reconcile_machine_commerce()
  let compensated = machine_store.order(refund_order.order_id).unwrap()
  assert_eq(compensated.state, Failed)
  assert_true(compensated.compensation_ref.unwrap_or("").has_prefix("refund:"))
  let reconciled = machine_store.order(created.order_id).unwrap()
  assert_eq(reconciled.state, Provisioning)
  assert_eq(
    reconciled.target_lease_ref,
    Some("machine-order-lease-bare-order-a"),
  )
  let internal_lease = leases
    .lease(reconciled.target_lease_ref.unwrap())
    .unwrap()
  assert_eq(internal_lease.intent.node_id, "physical-node-a")
  let activated_at = @async.now()
  let action = @nodelease.LeaseAgentAction::ProvisionAccess(
    lease_id=internal_lease.intent.lease_id,
    username=internal_lease.intent.unix_username,
    credential_ref=internal_lease.intent.access_credential_ref,
    expires_unix_ms=internal_lease.intent.expires_unix_ms,
    generation=internal_lease.generation,
  )
  let activation = service.handle(
    Post,
    "/v1/nodes/physical-node-a/exclusive-lease:observe",
    {
      "Authorization": "Node node-token",
      "X-LunaNexa-Node-Id": "physical-node-a",
    },
    (
      {
        "lease_id": internal_lease.intent.lease_id,
        "observed_generation": internal_lease.generation.to_string(),
        "action": "provision",
        "receipt": @nodelease.signed_helper_receipt(
          action,
          activated_at,
          service.lease_helper_receipt_secret,
        ),
        "observed_unix_ms": activated_at.to_string(),
      } : Json).stringify(),
  )
  guard activation.status == 200 else {
    fail("Activation rejected: " + activation.body)
  }
  let active_lease = leases.lease(internal_lease.intent.lease_id).unwrap()
  assert_eq(active_lease.intent.starts_unix_ms, activated_at)
  assert_eq(
    active_lease.intent.expires_unix_ms,
    activated_at + reconciled.duration_seconds * 1000L,
  )
  service.reconcile_machine_commerce()
  let active_order = machine_store.order(created.order_id).unwrap()
  assert_eq(active_order.state, Active)
  assert_eq(active_order.active_started_unix_ms, Some(activated_at))
  let usage_end = active_order.active_started_unix_ms.unwrap() + 60000L
  ignore(
    machine_store.record_usage(
      active_order.order_id,
      {
        idempotency_key: "machine-usage-no-second-charge",
        expected_generation: active_order.generation,
        ended_unix_ms: usage_end,
      },
      usage_end,
    ),
  )
  let usage_snapshot = machine_store.snapshot()
  let no_additional_usage = {
    ..usage_snapshot.usage_receipts[0],
    receipt_id: "zero-terminal-usage",
    event_id: "zero-terminal-usage",
    quantity: 0L,
    started_unix_ms: usage_end,
    ended_unix_ms: usage_end,
  }
  service.ingest_machine_usage({
    ..usage_snapshot,
    usage_receipts: [no_additional_usage, ..usage_snapshot.usage_receipts],
  })
  let commercial_usage = service.commercial_store.snapshot("org-a")
  assert_eq(commercial_usage.usage_observations.length(), 1)
  assert_eq(commercial_usage.ledger_entries.length(), 0)
  let after_usage = machine_store.order(active_order.order_id).unwrap()
  let (fractional, first_fraction, _) = machine_store.record_usage(
    active_order.order_id,
    {
      idempotency_key: "fraction-positive",
      expected_generation: after_usage.generation,
      ended_unix_ms: usage_end + 1L,
    },
    usage_end + 1L,
  )
  assert_eq(first_fraction.quantity, 1L)
  let (_, second_fraction, _) = machine_store.record_usage(
    active_order.order_id,
    {
      idempotency_key: "fraction-zero",
      expected_generation: fractional.generation,
      ended_unix_ms: usage_end + 2L,
    },
    usage_end + 2L,
  )
  assert_eq(second_fraction.quantity, 0L)
  for _ in 0..<2 {
    service.ingest_machine_usage(machine_store.snapshot())
    let ingested = service.commercial_store.snapshot("org-a")
    assert_eq(ingested.usage_observations.length(), 2)
    assert_eq(ingested.ledger_entries.length(), 0)
  }
  let customer = issuer_unavailable.handle(
    Get,
    "/v1/portal/self/machine-orders",
    customer_headers,
    "",
  )
  assert_eq(customer.status, 200)
  assert_false(customer.body.contains("physical-node-a"))
  assert_false(customer.body.contains("gpu-private-0"))
  let machine_access = service.handle(
    Get,
    "/v1/machine-access/self",
    customer_headers,
    "",
  )
  assert_eq(machine_access.status, 200)
  assert_true(
    machine_access.body.contains(active_order.target_lease_ref.unwrap()),
  )
  assert_false(machine_access.body.contains("physical-node-a"))
  let order_access = service.handle(
    Get,
    "/v1/portal/self/machine-orders/\{active_order.order_id}/access",
    customer_headers,
    "",
  )
  assert_eq(order_access.status, 200)
  assert_true(order_access.body.contains("/v1/machine-access/self"))
  assert_false(order_access.body.contains("physical-node-a"))
  let accounts = @account.AccountStore::open(
    "\{directory}/machine-accounts.json",
    "paid-bare-machine-browser-session-fixture",
  )
  let issuer = "https://identity.example.invalid"
  let identity = "paid-bare-machine-purchaser"
  let browser_now = @async.now()
  ignore(
    accounts.create({
      version: @account.contract_version,
      account_id: identity,
      subject_ref: "subject-a",
      identity_issuer: issuer,
      identity_subject_sha256: @account.identity_subject_digest(
        issuer, identity,
      ),
      display_name: "Paid machine purchaser",
      email: "bare-machine@example.invalid",
      identity_receipt: "fixture:paid-bare-machine-purchaser",
      roles: [EnterpriseUser],
      state: Active,
      created_unix_ms: browser_now,
      updated_unix_ms: browser_now,
    }),
  )
  let browser = accounts.issue_session(
    issuer, identity, "paid-machine-test-assertion", 60000L, browser_now,
  )
  let credentials = customer_machine_test_credentials(directory, @async.now())
  let issuer_token = "paid-machine-test-issuer-adapter-token"
  let service = service
    .with_account_store(accounts, "paid-machine-test-identity-assertion")
    .with_credential_handoff_store(credentials)
    .with_credential_issuer_adapter_token(issuer_token)
  let lease_ref = active_lease.intent.lease_id
  assert_true(portal.snapshot().lease_requests.is_empty())
  let request : @credential.CredentialIssuerRequestIntent = {
    request_id: "paid-bare-machine-handoff",
    lease_id: lease_ref,
    expected_generation: active_lease.generation,
    host_alias: "paid-machine.example.invalid",
    ssh_port: 2222,
    host_key_fingerprint: "SHA256:abcdefghijklmnopqrstuvwxyzABCDEFG1234567890_-",
  }
  let queued = service.handle(
    Post,
    "/v1/machine-credentials/\{lease_ref}:request",
    { "Authorization": "Bearer operator-token" },
    request.to_json().stringify(),
  )
  assert_eq(queued.status, 202)
  let issuer_headers = { "Authorization": "Bearer \{issuer_token}" }
  let work = service.handle(
    Get,
    "/internal/v1/credential-issuer/requests",
    issuer_headers,
    "",
  )
  assert_eq(work.status, 200)
  assert_true(work.body.contains(request.request_id))
  assert_false(work.body.contains(active_lease.intent.node_id))
  assert_false(work.body.contains(active_lease.intent.access_credential_ref))
  let dispatched = service.handle(
    Post,
    "/internal/v1/credential-issuer/dispatch-receipts",
    issuer_headers,
    @credential.CredentialIssuerDispatchReceipt::{
      request_id: request.request_id,
      issuer_redirect_url: "https://issuer.example/redeem/paid-bare-machine-handoff",
      accepted_unix_ms: @async.now(),
    }
    .to_json()
    .stringify(),
  )
  assert_eq(dispatched.status, 200)
  let access_path = "/v1/machine-access/self"
  let credential_path = "\{access_path}/\{lease_ref}/credential"
  let redeem_path = credential_path + ":redeem"
  assert_eq(
    service.handle_with_transport(
      Get,
      credential_path,
      customer_headers,
      "",
      false,
    ).status,
    401,
  )
  let customer_headers = {
    "Authorization": "Bearer \{browser.secret}",
    "X-LunaNexa-Organization": "org-a",
  }
  let redeem_intent = ({ "expected_generation": active_lease.generation } : Json).stringify()
  let ready : Array[@nodelease.CustomerExclusiveMachineView] = @json.from_json(
    @json.parse(service.handle(Get, access_path, customer_headers, "").body),
  )
  assert_eq(ready[0].credential_handoff.state, Available)
  let visible = service.handle_with_transport(
    Get,
    credential_path,
    customer_headers,
    "",
    false,
  )
  assert_eq(visible.status, 200)
  let details : @credential.CustomerCredentialHandoffView = @json.from_json(
    @json.parse(visible.body),
  )
  assert_eq(details.lease_ref, lease_ref)
  assert_true(details.can_redeem)
  assert_false(visible.body.contains("issuer_redirect_url"))
  let mismatched_leases = @nodelease_store.FileExclusiveLeaseStore::open(
    "\{directory}/mismatched-exclusive.json",
    "mismatched-machine-lease-test-secret",
  )
  let staged_at = @async.now()
  let reserved = mismatched_leases.issue(
    {
      ..active_lease.intent,
      idempotency_key: "portal-approval-mismatched-order",
    },
    staged_at,
  )
  let provisioning = mismatched_leases.transition(
    lease_ref,
    {
      expected_generation: reserved.generation,
      state: Provisioning,
      evidence_receipt: "fixture:provisioning",
    },
    staged_at + 1L,
  )
  let mismatched = mismatched_leases.transition(
    lease_ref,
    {
      expected_generation: provisioning.generation,
      state: Active,
      evidence_receipt: "fixture:active",
    },
    staged_at + 2L,
  )
  assert_eq(mismatched.generation, active_lease.generation)
  let mismatched_service = service.with_exclusive_lease_store(mismatched_leases)
  let unavailable : Array[@nodelease.CustomerExclusiveMachineView] = @json.from_json(
    @json.parse(
      mismatched_service.handle(Get, access_path, customer_headers, "").body,
    ),
  )
  assert_eq(unavailable[0].credential_handoff.state, Closed)
  assert_eq(
    mismatched_service.handle(Get, credential_path, customer_headers, "").status,
    404,
  )
  assert_eq(
    mismatched_service.handle(
      Post,
      redeem_path,
      customer_headers,
      redeem_intent,
    ).status,
    404,
  )
  for
    (subject, organization, membership_id) in [
      ("subject-a", "another-company", "other-company-membership"),
      ("another-purchaser", "org-a", "other-purchaser-membership"),
    ] {
    ignore(
      portal.put_membership({
        membership_id,
        tenant_ref: "tenant-a",
        organization_id: organization,
        subject_ref: subject,
        roles: [OrganizationAdministrator],
        active: true,
        created_unix_ms: @async.now(),
      }),
    )
    let other_headers = {
      "Authorization": "Bearer inference-token",
      "X-LunaNexa-Subject": subject,
      "X-LunaNexa-Organization": organization,
    }
    assert_eq(
      service.handle(Get, credential_path, other_headers, "").status,
      404,
    )
    assert_eq(
      service.handle(Post, redeem_path, other_headers, redeem_intent).status,
      404,
    )
  }
  let valid_orders = machine_store.snapshot()
  let wrong_binding = {
    ..valid_orders,
    orders: valid_orders.orders.map(order => {
      if order.order_id == active_order.order_id {
        { ..order, target_lease_ref: Some("another-exclusive-lease"), }
      } else {
        order
      }
    }),
  }
  machine_store.replace_from_snapshot(wrong_binding)
  assert_eq(
    service.handle(Get, credential_path, customer_headers, "").status,
    404,
  )
  assert_eq(
    service.handle(Post, redeem_path, customer_headers, redeem_intent).status,
    404,
  )
  machine_store.replace_from_snapshot(valid_orders)
  let old_generation = service.handle(
    Post,
    redeem_path,
    customer_headers,
    ({ "expected_generation": active_lease.generation - 1L } : Json).stringify(),
  )
  assert_eq(old_generation.status, 409)
  assert_true(old_generation.body.contains("StaleGeneration"))
  let redeemed = service.handle_with_transport(
    Post,
    redeem_path,
    customer_headers,
    redeem_intent,
    false,
  )
  assert_eq(redeemed.status, 200)
  let receipt : @credential.CredentialHandoffRedemption = @json.from_json(
    @json.parse(redeemed.body),
  )
  assert_eq(receipt.lease_ref, lease_ref)
  assert_true(receipt.one_time)
  assert_false(receipt.raw_secret_included)
  assert_false(redeemed.body.contains(active_lease.intent.node_id))
  assert_false(
    redeemed.body.contains(active_lease.intent.access_credential_ref),
  )
  let recovered = service.handle(
    Post,
    redeem_path,
    customer_headers,
    redeem_intent,
  )
  assert_eq(recovered.status, 200)
  assert_eq(recovered.body, redeemed.body)
  assert_true(credentials.revoke_for_lease(lease_ref, @async.now()))
  let revoked = service.handle(Get, credential_path, customer_headers, "")
  assert_eq(revoked.status, 200)
  let view : @credential.CustomerCredentialHandoffView = @json.from_json(
    @json.parse(revoked.body),
  )
  assert_false(view.can_redeem)
  assert_false(view.can_recover)
  assert_false(revoked.body.contains("issuer_redirect_url"))
  let denied = service.handle(
    Post,
    redeem_path,
    customer_headers,
    redeem_intent,
  )
  assert_eq(denied.status, 409)
  assert_true(denied.body.contains("CredentialRevoked"))
  let current_order = machine_store.order(active_order.order_id).unwrap()
  let issuer_disabled = { ..service, credential_issuer_adapter_token: None, }
  let terminated = issuer_disabled.handle_with_transport(
    Post,
    "/v1/portal/self/machine-orders/\{current_order.order_id}/terminate",
    customer_headers,
    @machinecommerce.MachineOrderAction::{
      idempotency_key: "paid-bare-machine-terminate",
      expected_generation: current_order.generation,
      reason: "customer requested termination",
    }
    .to_json()
    .stringify(),
    false,
  )
  assert_eq(terminated.status, 200)
  assert_true(terminated.body.contains("TerminationPending"))
  assert_eq(leases.lease(lease_ref).unwrap().state, Active)
  assert_eq(
    service.handle(Get, credential_path, customer_headers, "").status,
    404,
  )
  assert_eq(
    service.handle(Post, redeem_path, customer_headers, redeem_intent).status,
    404,
  )
  let closing : Array[@nodelease.CustomerExclusiveMachineView] = @json.from_json(
    @json.parse(service.handle(Get, access_path, customer_headers, "").body),
  )
  assert_eq(closing[0].credential_handoff.state, Closed)
  @fs.rmdir(directory, recursive=true)
}

///|
async test "dedicated endpoint uses pinned managed deployment and never exclusive lease" {
  exercise_dedicated_endpoint(TextGenerate)
}

///|
async test "paid video order connects native media API with isolated lifecycle and usage" {
  exercise_dedicated_endpoint(VideoGenerate)
}

///|
async fn exercise_dedicated_endpoint(
  capability : @contracts.Capability,
) -> Unit {
  let directory = @fs.tmpdir(prefix="lunanexa-machine-dedicated-")
  defer @fs.rmdir(directory, recursive=true)
  let now = @async.now()
  let base = machine_dedicated_template()
  let template = {
    ..base,
    capability,
    runtime: { ..base.runtime, capabilities: [capability], },
  }
  let durable = @store.FileStore::open("\{directory}/state.json")
  durable.fence_controller(1L)
  let heartbeat : @contracts.NodeHeartbeat = {
    node_id: "managed-node-a",
    state: Active,
    observed_generation: 1L,
    controller_epoch: 1L,
    inventory: {
      node_id: "managed-node-a",
      agent_version: "0.1.0",
      os_release: "test",
      runtime_names: ["text-runtime"],
      accelerators: [
        {
          device_id: "gpu-managed-0",
          architecture: "nvidia-gb10",
          memory_total_mib: 8192,
          memory_free_mib: 8192,
          healthy: true,
        },
      ],
      labels: {
        "lunanexa.data-classes": "Internal",
        "lunanexa.io/region": "cn-north-1",
        "lunanexa.io/usage-pool": "enterprise-dedicated",
        "lunanexa.io/host-cpu-count": "16",
        "lunanexa.io/host-memory-mib": "16384",
      },
      taints: [],
    },
    running_deployments: [],
    runtime_endpoints: None,
    timestamp_unix_ms: now,
    signature: "test",
  }
  durable.put_heartbeat(heartbeat)
  let registry = machine_dedicated_registry(
    "\{directory}/registry.json",
    template,
  )
  ignore(
    registry.promote(
      "internal.other",
      template.model_id,
      template.model_version,
      Canary,
      "operator",
      now,
    ),
  )
  let deployments = @deployment_store.FileDeploymentStore::open(
    "\{directory}/deployments.json",
    "assignment-secret",
  )
  ignore(deployments.register_template(template))
  let leases = @nodelease_store.FileExclusiveLeaseStore::open(
    "\{directory}/exclusive.json",
    "dedicated-exclusive-lease-secret-more-than-32-bytes",
  )
  let machine_store = @machinecommerce_store.MachineCommerceStore::open(
    "\{directory}/machine-commerce.json",
    "dedicated-machine-commerce-secret-more-than-32-bytes",
  )
  let portal = @portal_store.FilePortalStore::open("\{directory}/portal.json")
  ignore(
    portal.put_membership({
      membership_id: "dedicated-member-a",
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      subject_ref: "subject-a",
      roles: [Developer, LeaseRequester],
      active: true,
      created_unix_ms: now,
    }),
  )
  let access_store = @access.AccessStore::open(
    "\{directory}/access.json",
    "dedicated-api-key-issuer-secret-more-than-32-bytes",
  )
  ignore(
    machine_store.put_offering({
      offering_id: "dedicated-text",
      sku: "dedicated-text-gb10",
      display_name: "Dedicated text endpoint",
      kind: DedicatedEndpoint,
      region: "cn-north-1",
      accelerator_class: "nvidia-gb10",
      accelerator_count: 1L,
      memory_mib: 2048L,
      cpu_count: 1L,
      meter: "dedicated-endpoint-second",
      unit_price: { minor_units: 3L, currency: "CNY", scale: 2, },
      billing_quantum_seconds: 60L,
      price_unit_seconds: None,
      minimum_duration_seconds: 60L,
      maximum_duration_seconds: 86400L,
      capacity_total: 2L,
      allowed_model_template_refs: ["text-small:v1"],
      state: OfferingActive,
      generation: 1L,
      created_unix_ms: now,
      updated_unix_ms: now,
    }),
  )
  for suffix in ["a", "b"] {
    let (quote, _) = machine_store.create_quote(
      {
        quote_id: "dedicated-quote-\{suffix}",
        idempotency_key: "dedicated-quote-\{suffix}",
        tenant_ref: "tenant-a",
        organization_id: "org-a",
        project_id: "project-a",
        purchaser_subject_ref: "subject-a",
        offering_id: "dedicated-text",
        quantity: 1L,
        duration_seconds: 3600L,
        unix_username: None,
        requested_model_selector: Some("text.default"),
        model_template_ref: Some("text-small:v1"),
        valid_for_ms: 60000L,
      },
      now,
    )
    let (order, _) = machine_store.create_order(
      {
        order_id: "dedicated-order-\{suffix}",
        idempotency_key: "dedicated-order-\{suffix}",
        quote_id: quote.quote_id,
        tenant_ref: "tenant-a",
        organization_id: "org-a",
        project_id: "project-a",
        purchaser_subject_ref: "subject-a",
      },
      now,
    )
    ignore(
      machine_store.activate_settled_payment(
        order.order_id,
        {
          provider_event_id: "dedicated-payment-\{suffix}",
          payment_ref: "provider:dedicated-\{suffix}",
          settled_amount: quote.total,
        },
        now,
      ),
    )
  }
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "http://127.0.0.1:1/v1/responses",
    "runtime-secret",
    template.runtime.version,
    template.runtime.image_digest,
    template.artifact.digest,
    allow_http_loopback=true,
  )
  let telemetry = @telemetry.FileTelemetry::open("\{directory}/telemetry.json")
  telemetry.record_sample({
    node_id: "managed-node-a",
    deployment_id: "",
    metric: "host_memory_available_mib",
    value: 15800.0,
    timestamp_unix_ms: now,
  })
  let base_service = ApiService::with_registry(
      durable, registry, runtime, "operator-token", "inference-token", "node-token",
      "0.1.0",
    )
    .with_assignment_signing_secret("assignment-secret")
    .with_deployment_store(deployments, available_secret_refs=["runtime-token"])
    .with_exclusive_lease_store(leases)
    .with_machine_commerce_store(machine_store)
    .with_portal_store(portal)
    .with_access_store(access_store)
  let service = { ..base_service, telemetry: Some(telemetry), }
  service.reconcile_machine_commerce()
  let first = machine_store.order("dedicated-order-a").unwrap()
  let second = machine_store.order("dedicated-order-b").unwrap()
  assert_eq(first.state, Provisioning)
  assert_eq(first.target_lease_ref, None)
  assert_eq(
    first.target_deployment_ref,
    Some("machine-order-deployment-dedicated-order-a"),
  )
  assert_eq(second.state, PaymentSettled)
  assert_eq(leases.leases().length(), 0)
  assert_eq(deployments.operations().length(), 1)
  assert_eq(durable.assignments().length(), 1)
  durable.put_heartbeat({
    ..heartbeat,
    observed_generation: 2L,
    running_deployments: [first.target_deployment_ref.unwrap()],
    runtime_endpoints: None,
    timestamp_unix_ms: now + 1000L,
  })
  service.reconcile_machine_commerce()
  let active = machine_store.order(first.order_id).unwrap()
  assert_eq(active.state, Active)
  let customer_headers = {
    "Authorization": "Bearer inference-token",
    "X-LunaNexa-Subject": "subject-a",
    "X-LunaNexa-Organization": "org-a",
  }
  let access_view = service.handle(
    Get,
    "/v1/portal/self/machine-orders/\{active.order_id}/access",
    customer_headers,
    "",
  )
  assert_eq(access_view.status, 200)
  assert_true(access_view.body.contains("/v1/workloads"))
  assert_true(access_view.body.contains("text.default"))
  assert_false(access_view.body.contains("managed-node-a"))
  let issued = service.handle(
    Post,
    "/v1/portal/self/machine-orders/\{active.order_id}/access-key",
    customer_headers,
    "{\"key_id\":\"dedicated-key-a\",\"display_name\":\"Dedicated endpoint\",\"maximum_requests\":\"1000\"}",
  )
  assert_eq(issued.status, 201)
  assert_true(issued.body.contains("lnx_"))
  assert_true(issued.body.contains("/v1/workloads"))
  assert_false(issued.body.contains("managed-node-a"))
  assert_eq(
    machine_store.order_for_access_key("dedicated-key-a").unwrap().order_id,
    active.order_id,
  )
  let account_store = @account.AccountStore::open(
    "\{directory}/accounts.json",
    "dedicated-account-session-secret-at-least-32-bytes",
  )
  let account_record : @account.HumanAccount = {
    version: @account.contract_version,
    account_id: "dedicated-purchaser",
    subject_ref: "subject-a",
    identity_issuer: "https://identity.example.invalid",
    identity_subject_sha256: @account.identity_subject_digest(
      "https://identity.example.invalid", "dedicated-purchaser",
    ),
    display_name: "Dedicated purchaser",
    email: "purchaser@example.invalid",
    identity_receipt: "fixture:dedicated-purchaser",
    roles: [EnterpriseUser],
    state: Active,
    created_unix_ms: now,
    updated_unix_ms: now,
  }
  let account = account_store.create(account_record)
  let foreign_trial = account_store.ensure_trial(
    {
      trial_id: "dedicated-purchaser-trial",
      account_id: account.account_id,
      organization_id: "trial-org",
      tenant_ref: "trial-tenant",
      project_id: "trial-project",
      allowed_models: ["text.default"],
      maximum_requests: 100L,
      expires_unix_ms: now + 120000L,
    },
    now,
  )
  let foreign_trial = account_store.bind_trial_api_key(
    foreign_trial.trial_id,
    "existing-trial-key",
    now,
  )
  let paid_service = service.with_account_store(
    account_store, "fixture-identity-assertion-secret",
  )
  let existing = access_store.issue(
    {
      key_id: "existing-unbound-key",
      tenant_ref: "tenant-a",
      subject_ref: "subject-a",
      organization_id: "org-a",
      project_id: "project-a",
      display_name: "Existing unbound key",
      scopes: [ModelList, Inference],
      allowed_models: ["text.default"],
      expires_unix_ms: now + 120000L,
      maximum_requests: 100L,
    },
    now,
  )
  let duplicate_intent : Json = {
    "key_id": existing.credential.key_id,
    "project_id": "project-a",
    "display_name": "Dedicated account key",
    "scopes": ["ModelList", "Inference"],
    "allowed_models": ["text.default"],
    "expires_unix_ms": Json(now + 120000L),
    "maximum_requests": Json(100L),
  }
  assert_eq(
    paid_service.handle(
      Post,
      "/v1/portal/self/api-keys",
      customer_headers,
      duplicate_intent.stringify(),
    ).status,
    409,
  )
  assert_eq(
    machine_store.order_for_access_key(existing.credential.key_id),
    None,
  )
  assert_eq(
    paid_service.handle(
      Get,
      "/v1/models",
      { "Authorization": "Bearer \{existing.secret}" },
      "",
    ).status,
    401,
  )
  let request_for = (id : String) => {
    (
      {
        "expected_order_id": Json(id),
        "key_id": "dedicated-key-via-account",
        "project_id": "project-a",
        "display_name": "Dedicated account key",
        "scopes": ["ModelList", "Inference"],
        "allowed_models": ["text.default"],
        "expires_unix_ms": Json(@async.now() + 60000L),
        "lifetime_days": 1,
        "maximum_requests": Json(1000L),
      } : Json).stringify()
  }
  let wrong_order = paid_service.handle(
    Post,
    "/v1/portal/self/api-keys",
    customer_headers,
    request_for("not-selected"),
  )
  assert_eq(wrong_order.status, 409)
  assert_true(wrong_order.body.contains("DedicatedEndpointUnavailable"))
  let portal_key = paid_service.handle(
    Post,
    "/v1/portal/self/api-keys",
    customer_headers,
    request_for(active.order_id),
  )
  assert_eq(portal_key.status, 201)
  let paid_key_body = @json.parse(portal_key.body)
  assert_true(paid_key_body is { "trial_id": Null, .. })
  let paid_key : @access.IssuedApiKeyView = @json.from_json(paid_key_body)
  assert_eq(
    paid_key.credential.expires_unix_ms,
    active.active_started_unix_ms.unwrap() + active.duration_seconds * 1000L,
  )
  assert_eq(
    account_store.trial_for_account(account.account_id),
    Some(foreign_trial),
  )
  assert_eq(
    machine_store.order_for_access_key("dedicated-key-via-account").unwrap().order_id,
    active.order_id,
  )
  let paid_key_headers = { "Authorization": "Bearer \{paid_key.secret}" }
  let discovery = paid_service.handle(Get, "/v1/models", paid_key_headers, "")
  assert_eq(discovery.status, 200)
  assert_true(
    @json.parse(discovery.body)
    is { "data": [{ "id": "text.default", .. }], .. },
  )
  ignore(access_store.revoke(existing.credential.key_id, @async.now()))
  let overlapping_accounts = @account.AccountStore::open(
    "\{directory}/overlapping-accounts.json",
    "dedicated-account-session-secret-at-least-32-bytes",
  )
  ignore(overlapping_accounts.create(account_record))
  let overlapping_trial = overlapping_accounts.ensure_trial(
    {
      trial_id: "dedicated-overlapping-trial",
      account_id: account.account_id,
      organization_id: active.organization_id,
      tenant_ref: active.tenant_ref,
      project_id: active.project_id,
      allowed_models: ["text.default"],
      maximum_requests: 1L,
      expires_unix_ms: now + 60000L,
    },
    now,
  )
  let overlapping_service = service.with_account_store(
    overlapping_accounts, "fixture-identity-assertion-secret",
  )
  assert_eq(
    overlapping_service.reconcile_trial_api_keys(@async.now()),
    (0, 0, 0),
  )
  assert_eq(
    overlapping_accounts.trial_for_account(account.account_id),
    Some(overlapping_trial),
  )
  let restored_key = access_store
    .views()
    .iter()
    .find_first(key => key.key_id == paid_key.credential.key_id)
    .unwrap()
  assert_eq(restored_key.expires_unix_ms, paid_key.credential.expires_unix_ms)
  // A historical dual binding must neither consume the trial's quota nor
  // fall back to the trial after termination of the paid order.
  ignore(
    overlapping_accounts.bind_trial_api_key(
      overlapping_trial.trial_id,
      paid_key.credential.key_id,
      @async.now(),
    ),
  )
  assert_true(
    overlapping_accounts.consume_trial_request(
      overlapping_trial.trial_id,
      0L,
      @async.now(),
    ),
  )
  assert_true(
    overlapping_service.api_key_check(
      paid_key_headers,
      Inference,
      Some(active.tenant_ref),
      Some("text.default"),
      true,
    )
    is KeyAuthorized(_),
  )
  assert_eq(
    overlapping_accounts.trial_for_account(account.account_id).unwrap().consumed_requests,
    Some(1L),
  )
  let webide_service = machine_webide_fixture(
    service,
    directory,
    now,
    video=capability == VideoGenerate,
  )
  let launch_intent : Json = {
    "request_id": "paid-webide-launch",
    "client_id": "comfyui",
    "project_id": "project-a",
    "allowed_models": ["text.default"],
    "order_id": active.order_id,
  }
  let launch = webide_service.handle(
    Post,
    "/v1/portal/self/client-handoffs",
    customer_headers,
    launch_intent.stringify(),
  )
  assert_eq(launch.status, 201)
  guard @json.parse(launch.body) is { "handoff_code": String(code), .. } else {
    fail("missing paid launch")
  }
  let redeem = webide_service.handle(
    Post,
    "/v1/client-handoffs:redeem",
    Map([]),
    ({ "client_id": "comfyui", "handoff_code": code } : Json).stringify(),
  )
  assert_eq(redeem.status, 200)
  guard @json.parse(redeem.body)
    is { "api_secret": String(secret), "api_key_id": String(key_id), .. } else {
    fail("missing paid credential")
  }
  assert_eq(
    machine_store.order_for_access_key(key_id).unwrap().order_id,
    active.order_id,
  )
  assert_eq(
    webide_service.handle(
      Get,
      "/v1/models",
      { "Authorization": "Bearer \{secret}" },
      "",
    ).status,
    200,
  )
  let wrong_project : Json = {
    "request_id": "paid-webide-cross-project",
    "client_id": "comfyui",
    "project_id": "project-other",
    "allowed_models": ["text.default"],
    "order_id": active.order_id,
  }
  if capability == VideoGenerate {
    exercise_media_api(webide_service, directory, secret, active, now)
    exercise_media_api(
      webide_service,
      directory,
      secret,
      active,
      now,
      private_cloud=true,
    )
  }
  assert_eq(
    webide_service.handle(
      Post,
      "/v1/portal/self/client-handoffs",
      customer_headers,
      wrong_project.stringify(),
    ).status,
    404,
  )
  ignore(
    machine_store.request_termination(
      "subject-a",
      active.order_id,
      {
        idempotency_key: "end-paid-webide",
        expected_generation: active.generation,
        reason: "fixture termination",
      },
      @async.now(),
    ),
  )
  assert_eq(
    webide_service.handle(
      Get,
      "/v1/models",
      { "Authorization": "Bearer \{secret}" },
      "",
    ).status,
    401,
  )
  assert_eq(
    paid_service.handle(Get, "/v1/models", paid_key_headers, "").status,
    401,
  )
  assert_eq(
    overlapping_service.handle(Get, "/v1/models", paid_key_headers, "").status,
    401,
  )
  assert_eq(
    webide_service.handle(
      Post,
      "/v1/portal/self/client-handoffs",
      customer_headers,
      launch_intent.stringify(),
    ).status,
    409,
  )
}

///|
async fn machine_webide_fixture(
  service : ApiService,
  root : String,
  now : Int64,
  video~ : Bool = false,
) -> ApiService {
  let contracts = @contractdoc_store.ContractDocumentStore::open(
    root + "/webide-contracts.json",
  )
  ignore(
    contracts.create_packet(
      {
        ..@contractdoc.new_packet(
          @contractdoc.youthpolicy_remote_lease_manifest(),
          "paid-webide-master",
          "paid-webide-master-key",
          "tenant-a",
          "org-a",
          "subject-a",
          "order-a",
          None,
          [MasterLease],
          now,
        ),
        state: Effective,
      },
      "operator",
    ),
  )
  let directory = @directory.FileWorkspaceDirectory::open(
    root + "/webide-workspace.json",
    now_unix_ms=now,
  )
  ignore(
    directory.create_user({
      version: @workspace.contract_version,
      user_id: "webide-user-a",
      subject_ref: "subject-a",
      display_name: "Fixture user",
      email: "fixture@example.invalid",
      state: UserActive,
      created_unix_ms: now,
      last_active_unix_ms: None,
      identity_receipt: "fixture-identity",
    }),
  )
  ignore(
    directory.issue_access_grant(
      {
        version: @workspace.contract_version,
        grant_id: "webide-grant-a",
        user_id: "webide-user-a",
        tenant_ref: "tenant-a",
        access: Developer,
        starts_unix_ms: now - 1L,
        expires_unix_ms: now + 7200000L,
        state: GrantActive,
        policy_receipt: "fixture-policy",
      },
      now,
    ),
  )
  ignore(
    directory.issue_lease(
      {
        version: @workspace.contract_version,
        lease_id: "webide-lease-a",
        tenant_ref: "tenant-a",
        subject_ref: "subject-a",
        access: Developer,
        limits: {
          max_active_sessions: 1,
          max_session_duration_ms: 7200000L,
          capabilities: [
            {
              capability: if video {
                VideoGenerate
              } else {
                TextGenerate
              },
              max_concurrent_requests: 1,
              max_requests_per_hour: 100,
              max_input_units_per_request: 4096,
              max_output_units_per_request: 1024,
            },
          ],
        },
        starts_unix_ms: now - 1L,
        expires_unix_ms: now + 7200000L,
        state: Active,
        policy_receipt: "fixture-lease",
      },
      now,
    ),
  )
  let handoffs = @client_handoff_store.ClientHandoffStore::open(
    root + "/webide-handoffs.json",
    "paid-webide-fixture-secret-longer-than-32-bytes",
  )
  service
  .with_legacy_unbound_access_for_local_testing()
  .with_contract_document_store(contracts)
  .with_workspace_directory(directory, true)
  .with_client_handoff_store(handoffs, {
    client_id: "comfyui",
    display_name: "ComfyUI",
    launch_uri: "https://creative.example.invalid/connect",
    public_api_base_url: "https://moongate.example.invalid/v1",
    handoff_lifetime_ms: 120000L,
    maximum_requests: 1000L,
    allowed_organization_ids: None,
  })
}

///|
async test "paid order without eligible capacity times out into compensation" {
  let directory = @fs.tmpdir(prefix="lunanexa-machine-timeout-")
  let current = @async.now()
  let payment_time = current - 901000L
  let machine_store = @machinecommerce_store.MachineCommerceStore::open(
    "\{directory}/machine-commerce.json",
    "machine-timeout-store-secret-more-than-32-bytes",
  )
  ignore(
    machine_store.put_offering({
      offering_id: "timeout-bare",
      sku: "timeout-bare",
      display_name: "Timeout bare machine",
      kind: BareMachine,
      region: "cn-north-1",
      accelerator_class: "nvidia-rtx-5060-ti",
      accelerator_count: 1L,
      memory_mib: 16384L,
      cpu_count: 16L,
      meter: "exclusive-node-second",
      unit_price: { minor_units: 1L, currency: "CNY", scale: 2, },
      billing_quantum_seconds: 60L,
      price_unit_seconds: None,
      minimum_duration_seconds: 60L,
      maximum_duration_seconds: 3600L,
      capacity_total: 1L,
      allowed_model_template_refs: [],
      state: OfferingActive,
      generation: 1L,
      created_unix_ms: payment_time - 10L,
      updated_unix_ms: payment_time - 10L,
    }),
  )
  let (quote, _) = machine_store.create_quote(
    {
      quote_id: "timeout-quote",
      idempotency_key: "timeout-quote",
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      project_id: "project-a",
      purchaser_subject_ref: "subject-a",
      offering_id: "timeout-bare",
      quantity: 1L,
      duration_seconds: 3600L,
      unix_username: Some("developer"),
      requested_model_selector: None,
      model_template_ref: None,
      valid_for_ms: 60000L,
    },
    payment_time - 2L,
  )
  let (order, _) = machine_store.create_order(
    {
      order_id: "timeout-order",
      idempotency_key: "timeout-order",
      quote_id: quote.quote_id,
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      project_id: "project-a",
      purchaser_subject_ref: "subject-a",
    },
    payment_time - 1L,
  )
  ignore(
    machine_store.activate_settled_payment(
      order.order_id,
      {
        provider_event_id: "timeout-payment",
        payment_ref: "provider:timeout-payment",
        settled_amount: quote.total,
      },
      payment_time,
    ),
  )
  let durable = @store.FileStore::open("\{directory}/state.json")
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "http://127.0.0.1:1/v1/responses",
    "runtime-secret",
    "runtime-v1",
    "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    allow_http_loopback=true,
  )
  let service = ApiService::new(
    durable, runtime, "operator-token", "inference-token", "node-token", "0.1.0",
  ).with_machine_commerce_store(machine_store)
  service.reconcile_machine_commerce()
  let timed_out = machine_store.order(order.order_id).unwrap()
  assert_eq(timed_out.state, CompensationPending)
  assert_eq(timed_out.failure_code, Some("ProvisioningCapacityUnavailable"))
  @fs.rmdir(directory, recursive=true)
}
