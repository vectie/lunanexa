///|
async test "credential API issue and redeem is one-time tenant-safe and secret-free" {
  let directory = @fs.tmpdir(prefix="lunanexa-credential-api-")
  let now = @async.now()
  let (service, leases, _, _) = customer_machine_test_service(directory, now)
  let lease = leases.lease("lease-customer-a").unwrap()
  let issue : @credential.CredentialHandoffIssueIntent = {
    request_id: "credential-api-request-a",
    lease_id: lease.intent.lease_id,
    expected_generation: lease.generation,
    host_alias: "customer-a.cluster.example",
    ssh_port: 2222,
    host_key_fingerprint: "SHA256:abcdefghijklmnopqrstuvwxyzABCDEFG1234567890_-",
    issuer_redirect_url: "https://issuer.example/redeem/credential-api-request-a",
  }
  let unverified_store = @credential_store.CredentialHandoffStore::open(
    "\{directory}/unverified-handoffs.json",
    "unverified-credential-store-secret-more-than-32-bytes",
  )
  let unverified = service.with_credential_handoff_store(unverified_store)
  let blocked = unverified.handle(
    Post,
    "/v1/machine-credentials/lease-customer-a:issue",
    { "Authorization": "Bearer operator-token" },
    issue.to_json().stringify(),
  )
  assert_eq(blocked.status, 503)
  assert_true(blocked.body.contains("CredentialIssuerNotReady"))
  let issued = service.handle(
    Post,
    "/v1/machine-credentials/lease-customer-a:issue",
    { "Authorization": "Bearer operator-token" },
    issue.to_json().stringify(),
  )
  assert_eq(issued.status, 201)
  assert_false(issued.body.contains("customer-node-a"))
  assert_false(issued.body.contains("internal-customer-a"))
  assert_false(issued.body.contains("raw_secret"))
  // Older controllers could reach Active before the portal approval was
  // durable. Preserve cleanup of that state without issuing fresh access.
  let legacy = leases.issue(
    {
      ..lease.intent,
      idempotency_key: "portal-approval-unconfirmed",
      lease_id: "exclusive-unconfirmed",
      node_id: "unconfirmed-node",
      access_credential_ref: "ssh-cert:exclusive-unconfirmed",
      expires_unix_ms: now + 30000L,
    },
    now,
  )
  let provisioning = leases.transition(
    legacy.intent.lease_id,
    {
      expected_generation: legacy.generation,
      state: Provisioning,
      evidence_receipt: "historical:provisioning",
    },
    now,
  )
  let active = leases.transition(
    legacy.intent.lease_id,
    {
      expected_generation: provisioning.generation,
      state: Active,
      evidence_receipt: "historical:active",
    },
    now,
  )
  let unapproved = service.handle(
    Post,
    "/v1/machine-credentials/exclusive-unconfirmed:issue",
    { "Authorization": "Bearer operator-token" },
    {
      ..issue,
      request_id: "credential-api-unconfirmed",
      lease_id: legacy.intent.lease_id,
      expected_generation: active.generation,
    }
    .to_json()
    .stringify(),
  )
  assert_eq(unapproved.status, 404)
  let node_headers = {
    "Authorization": "Node node-token",
    "X-LunaNexa-Node-Id": "unconfirmed-node",
  }
  let node_path = "/v1/nodes/unconfirmed-node/exclusive-lease"
  assert_eq(service.handle(Get, node_path, node_headers, "").status, 404)
  service.reconcile_exclusive_leases_at(legacy.intent.expires_unix_ms, true)
  let cleanup = service.handle(Get, node_path, node_headers, "")
  assert_eq(cleanup.status, 200)
  let cleanup_lease : @nodelease.ExclusiveNodeLease = @json.from_json(
    @json.parse(cleanup.body),
  )
  assert_eq(cleanup_lease.state, Expiring)
  let mismatched_issuer = service.handle(
    Post,
    "/v1/machine-credentials/lease-customer-a:issue",
    { "Authorization": "Bearer operator-token" },
    {
      ..issue,
      request_id: "credential-api-other-origin",
      issuer_redirect_url: "https://attacker.example/redeem/credential-api-request-a",
    }
    .to_json()
    .stringify(),
  )
  assert_eq(mismatched_issuer.status, 400)
  assert_true(mismatched_issuer.body.contains("CredentialIssuerMismatch"))
  let cross_tenant = service.handle(
    Get,
    "/v1/machine-access/self/lease-customer-a/credential",
    customer_headers("subject-b"),
    "",
  )
  assert_eq(cross_tenant.status, 404)
  let view_reply = service.handle(
    Get,
    "/v1/machine-access/self/lease-customer-a/credential",
    customer_headers("subject-a"),
    "",
  )
  assert_eq(view_reply.status, 200)
  let view : @credential.CustomerCredentialHandoffView = @json.from_json(
    @json.parse(view_reply.body),
  )
  assert_eq(view.host_alias, "customer-a.cluster.example")
  assert_false(view_reply.body.contains("customer-node-a"))
  let confirm = "/v1/machine-access/self/lease-customer-a/credential:confirm"
  let body = ({ "expected_generation": lease.generation } : Json).stringify()
  assert_eq(
    service.handle(Post, confirm, customer_headers("subject-a"), body).status,
    409,
  )
  let redeemed = service.handle(
    Post,
    "/v1/machine-access/self/lease-customer-a/credential:redeem",
    customer_headers("subject-a"),
    ({ "expected_generation": lease.generation } : Json).stringify(),
  )
  assert_eq(redeemed.status, 200)
  let result : @credential.CredentialHandoffRedemption = @json.from_json(
    @json.parse(redeemed.body),
  )
  assert_true(result.one_time)
  assert_false(result.raw_secret_included)
  assert_false(redeemed.body.contains("customer-node-a"))
  assert_false(redeemed.body.contains("internal-customer-a"))
  let replay = service.handle(
    Post,
    "/v1/machine-access/self/lease-customer-a/credential:redeem",
    customer_headers("subject-a"),
    ({ "expected_generation": lease.generation } : Json).stringify(),
  )
  assert_eq(replay.status, 200)
  assert_eq(replay.body, redeemed.body)
  assert_true(result.redemption_receipt.has_prefix("lnxr_"))
  let recovered_view_reply = service.handle(
    Get,
    "/v1/machine-access/self/lease-customer-a/credential",
    customer_headers("subject-a"),
    "",
  )
  let recovered_view : @credential.CustomerCredentialHandoffView = @json.from_json(
    @json.parse(recovered_view_reply.body),
  )
  assert_false(recovered_view.can_redeem)
  assert_true(recovered_view.can_recover)
  let recovered_machines : Array[@nodelease.CustomerExclusiveMachineView] = @json.from_json(
    @json.parse(
      service.handle(
        Get,
        "/v1/machine-access/self",
        customer_headers("subject-a"),
        "",
      ).body,
    ),
  )
  assert_eq(recovered_machines[0].credential_handoff.state, Recoverable)
  assert_eq(recovered_machines[0].credential_handoff.waiting_reason, None)
  assert_eq(recovered_machines[0].credential_handoff.confirmed_unix_ms, None)
  assert_eq(
    service.handle(Post, confirm, customer_headers("subject-b"), body).status,
    404,
  )
  assert_eq(
    service.handle(
      Post,
      confirm,
      customer_headers("subject-a"),
      ({ "expected_generation": lease.generation + 1L } : Json).stringify(),
    ).status,
    409,
  )
  let confirmation = service.handle(
    Post,
    confirm,
    customer_headers("subject-a"),
    body,
  )
  assert_eq(confirmation.status, 200)
  assert_eq(
    service.handle(Post, confirm, customer_headers("subject-a"), body).body,
    confirmation.body,
  )
  assert_true(listed_ssh_handoff(service).confirmed_unix_ms is Some(_))
  @fs.rmdir(directory, recursive=true)
}

///|
async fn listed_ssh_handoff(
  service : ApiService,
) -> @nodelease.CustomerCredentialHandoff {
  let listed = service.handle(
    Get,
    "/v1/machine-access/self",
    customer_headers("subject-a"),
    "",
  )
  assert_eq(listed.status, 200)
  assert_false(listed.body.contains("credential-issuer-request-a"))
  assert_false(listed.body.contains("customer-a.cluster.example"))
  assert_false(listed.body.contains("issuer.example/redeem"))
  let views : Array[@nodelease.CustomerExclusiveMachineView] = @json.from_json(
    @json.parse(listed.body),
  )
  views[0].credential_handoff
}

///|
async test "customer handoff requires the current verified issuer origin" {
  let directory = @fs.tmpdir(prefix="lunanexa-credential-origin-")
  defer @fs.rmdir(directory, recursive=true)
  let now = @async.now()
  let (service, leases, _, credentials) = customer_machine_test_service(
    directory, now,
  )
  let lease = leases.lease("lease-customer-a").unwrap()
  let issue : @credential.CredentialHandoffIssueIntent = {
    request_id: "credential-origin-request",
    lease_id: lease.intent.lease_id,
    expected_generation: lease.generation,
    host_alias: "customer-a.cluster.example",
    ssh_port: 2222,
    host_key_fingerprint: "SHA256:abcdefghijklmnopqrstuvwxyzABCDEFG1234567890_-",
    issuer_redirect_url: "https://issuer.example/redeem/credential-origin-request",
  }
  ignore(credentials.issue(issue, lease, now))
  let path = "/v1/machine-access/self/lease-customer-a/credential"
  let headers = customer_headers("subject-a")
  let body = ({ "expected_generation": lease.generation } : Json).stringify()
  let mut original_redemption = None
  for
    state in [@nodelease.CustomerCredentialHandoffState::Available, Recoverable] {
    for
      health_endpoint in [
        "https://other-issuer.example/healthz", "https://issuer.example:444/healthz",
      ] {
      let changed = service.with_credential_handoff_store(
        customer_machine_test_credentials(
          directory,
          @async.now(),
          health_endpoint~,
        ),
      )
      let status = listed_ssh_handoff(changed)
      assert_eq(status.state, Pending)
      assert_eq(status.waiting_reason, Some(IssuerUnavailable))
      let detail = changed.handle(Get, path, headers, "")
      assert_eq(detail.status, 200)
      let view : @credential.CustomerCredentialHandoffView = @json.from_json(
        @json.parse(detail.body),
      )
      assert_false(view.can_redeem)
      assert_false(view.can_recover)
      assert_false(detail.body.contains(issue.issuer_redirect_url))
      let rejected = changed.handle(Post, path + ":redeem", headers, body)
      assert_eq(rejected.status, 503)
      assert_true(
        @json.parse(rejected.body)
        is {
          "error": { "code": "CredentialIssuerNotReady", "retryable": true, .. },
          ..
        },
      )
      assert_false(rejected.body.contains(issue.issuer_redirect_url))
    }
    let matching = service.with_credential_handoff_store(
      customer_machine_test_credentials(
        directory,
        @async.now(),
        health_endpoint="https://issuer.example/rechecked",
      ),
    )
    assert_eq(listed_ssh_handoff(matching).state, state)
    let detail = matching.handle(Get, path, headers, "")
    assert_eq(detail.status, 200)
    let view : @credential.CustomerCredentialHandoffView = @json.from_json(
      @json.parse(detail.body),
    )
    assert_eq(view.can_redeem, state == Available)
    assert_eq(view.can_recover, state == Recoverable)
    let redeemed = matching.handle(Post, path + ":redeem", headers, body)
    assert_eq(redeemed.status, 200)
    if original_redemption is Some(previous) {
      assert_true(redeemed.body == previous)
    } else {
      original_redemption = Some(redeemed.body)
    }
  }
}

///|
async test "credential issuer adapter pulls minimal intent and atomically dispatches" {
  let directory = @fs.tmpdir(prefix="lunanexa-credential-issuer-api-")
  let now = @async.now()
  let (base, leases, _, credentials) = customer_machine_test_service(
    directory, now,
  )
  let service = base.with_credential_issuer_adapter_token(
    "credential-issuer-adapter-machine-token-more-than-32-bytes",
  )
  let lease = leases.lease("lease-customer-a").unwrap()
  let unavailable = listed_ssh_handoff({
    ..service,
    credential_handoff_store: None,
  })
  assert_eq(unavailable.state, Pending)
  assert_eq(unavailable.waiting_reason, Some(IssuerUnavailable))
  let without_evidence = @credential_store.CredentialHandoffStore::open(
    "\{directory}/credential-handoffs.json",
    "customer-machine-credential-secret-more-than-32-bytes",
  )
  let unverified = listed_ssh_handoff(
    service.with_credential_handoff_store(without_evidence),
  )
  assert_eq(unverified.state, Pending)
  assert_eq(unverified.waiting_reason, Some(IssuerUnavailable))
  let scheduled_lease = {
    ..lease,
    intent: { ..lease.intent, starts_unix_ms: now + 10000L, },
  }
  let scheduled = service.customer_machine_view(scheduled_lease, now)
  assert_eq(scheduled.credential_handoff.state, Pending)
  assert_eq(scheduled.credential_handoff.waiting_reason, None)
  let waiting = listed_ssh_handoff(service)
  assert_eq(waiting.state, Pending)
  assert_eq(waiting.waiting_reason, Some(AwaitingOperator))
  let intent : @credential.CredentialIssuerRequestIntent = {
    request_id: "credential-issuer-request-a",
    lease_id: lease.intent.lease_id,
    expected_generation: lease.generation,
    host_alias: "customer-a.cluster.example",
    ssh_port: 2222,
    host_key_fingerprint: "SHA256:abcdefghijklmnopqrstuvwxyzABCDEFG1234567890_-",
  }
  assert_eq(
    service.handle(
      Post,
      "/v1/machine-credentials/lease-customer-a:request",
      { "Authorization": "Bearer operator-token" },
      intent.to_json().stringify(),
    ).status,
    202,
  )
  let queued = listed_ssh_handoff(service)
  assert_eq(queued.state, Pending)
  assert_eq(queued.waiting_reason, Some(IssuerQueued))
  assert_eq(
    credentials.handoff_progress_for_lease(
      { ..lease, generation: lease.generation + 1L, },
      @async.now(),
      issuer_requests_enabled=true,
    ),
    (Pending, Some(AwaitingOperator)),
  )
  assert_eq(
    credentials.handoff_progress_for_lease(
      lease,
      lease.intent.expires_unix_ms,
      issuer_requests_enabled=true,
    ),
    (Pending, Some(AwaitingOperator)),
  )
  assert_eq(
    service.handle(
      Get,
      "/internal/v1/credential-issuer/requests",
      { "Authorization": "Bearer wrong" },
      "",
    ).status,
    401,
  )
  let adapter = {
    "Authorization": "Bearer credential-issuer-adapter-machine-token-more-than-32-bytes",
  }
  let pending = service.handle(
    Get,
    "/internal/v1/credential-issuer/requests",
    adapter,
    "",
  )
  assert_eq(pending.status, 200)
  assert_true(pending.body.contains(intent.request_id))
  assert_false(pending.body.contains("customer-node-a"))
  assert_false(pending.body.contains("subject-a"))
  assert_false(pending.body.contains("access_credential_ref"))
  let accepted = @async.now()
  let receipt : @credential.CredentialIssuerDispatchReceipt = {
    request_id: intent.request_id,
    issuer_redirect_url: "https://issuer.example/redeem/credential-issuer-request-a",
    accepted_unix_ms: accepted,
  }
  let dispatched = service.handle(
    Post,
    "/internal/v1/credential-issuer/dispatch-receipts",
    adapter,
    receipt.to_json().stringify(),
  )
  assert_eq(dispatched.status, 200)
  assert_false(dispatched.body.contains("customer-node-a"))
  let available = listed_ssh_handoff(service)
  assert_eq(available.state, Available)
  assert_eq(available.waiting_reason, None)
  assert_eq(
    service.handle(
      Post,
      "/internal/v1/credential-issuer/dispatch-receipts",
      adapter,
      receipt.to_json().stringify(),
    ).body,
    dispatched.body,
  )
  assert_eq(
    service.handle(
      Get,
      "/v1/machine-access/self/lease-customer-a/credential",
      customer_headers("subject-a"),
      "",
    ).status,
    200,
  )
  assert_eq(
    service.handle(Get, "/internal/v1/credential-issuer/requests", adapter, "").body,
    "[]",
  )
  @fs.rmdir(directory, recursive=true)
}

///|
test "pending SSH handoffs accept old machine list JSON" {
  let handoff : @nodelease.CustomerCredentialHandoff = @json.from_json({
    "state": "Pending",
    "credential_kind": "short-lived-ssh-certificate",
    "valid_until_unix_ms": "10000",
    "raw_secret_included": false,
  })
  assert_eq(handoff.state, Pending)
  assert_eq(handoff.waiting_reason, None)
}
