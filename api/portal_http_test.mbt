///|
async test "enterprise user signs, requests, and operator assigns exactly one node" {
  let directory = @fs.tmpdir(prefix="lunanexa-portal-api-")
  let durable = @store.FileStore::open("\{directory}/state.json")
  durable.put_heartbeat({
    ..schedulable_heartbeat(Active),
    running_deployments: [],
    runtime_endpoints: None,
  })
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "http://127.0.0.1:1/v1/responses",
    "runtime-secret",
    "runtime-v1",
    "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    allow_http_loopback=true,
  )
  let portal_store = @portal_store.FilePortalStore::open(
    "\{directory}/portal.json",
  )
  let exclusive_store = @nodelease_store.FileExclusiveLeaseStore::open(
    "\{directory}/exclusive.json",
    "lease-secret",
  )
  let unverified_service = @api.ApiService::new(
      durable, runtime, "operator-token", "inference-token", "node-token", "0.1.0",
    )
    .with_portal_store(portal_store)
    .with_provider_callback_secrets({
      "provider-a|sandbox": "provider-callback-secret-more-than-32-bytes",
    })
    .with_commercial_provider_adapter(
      "provider-adapter-machine-token-more-than-32-bytes", "provider-a", "sandbox",
      "https://provider.example",
    )
    .with_exclusive_lease_store(exclusive_store)
  let service = unverified_service.with_machine_helper_adapter_evidence(
    verified_lease_helper_for_node_a(),
  )
  let operator = { "Authorization": "Bearer operator-token" }
  let tenant = {
    "Authorization": "Bearer inference-token",
    "X-LunaNexa-Subject": "subject-a",
  }
  let now = @async.now()
  let membership : @portal.EnterpriseMembership = {
    membership_id: "member-a",
    tenant_ref: "tenant-a",
    organization_id: "org-a",
    subject_ref: "subject-a",
    roles: [LegalSigner, LeaseRequester, Developer],
    active: true,
    created_unix_ms: now,
  }
  assert_eq(
    service.handle(
      Post,
      "/v1/portal/operator/memberships",
      operator,
      membership.to_json().stringify(),
    ).status,
    201,
  )
  let agreement : @portal.PortalAgreement = {
    agreement_id: "agreement-a",
    tenant_ref: "tenant-a",
    organization_id: "org-a",
    template_ref: "framework-v1",
    title: "Framework agreement",
    summary: "Required for exclusive capacity.",
    rendered_document_hash: "sha256:document",
    state: ReviewRequired,
    generation: 1L,
    signer_subject_ref: None,
    signature_request_receipt: None,
    executed_artifact_hash: None,
    created_unix_ms: now,
    updated_unix_ms: now,
  }
  assert_eq(
    service.handle(
      Post,
      "/v1/portal/operator/agreements",
      operator,
      agreement.to_json().stringify(),
    ).status,
    201,
  )
  let premature : @portal.LeaseRequestSubmission = {
    request_id: "request-a",
    idempotency_key: "submit-a",
    tenant_ref: "tenant-a",
    organization_id: "org-a",
    project_id: "project-a",
    unix_username: "alice",
    starts_unix_ms: now - 1000L,
    expires_unix_ms: now + 60000L,
    requested_model_ids: ["model-a"],
    justification: "Evaluation work",
  }
  let blocked = service.handle(
    Post,
    "/v1/portal/lease-requests",
    tenant,
    premature.to_json().stringify(),
  )
  assert_eq(blocked.status, 409)
  assert_true(blocked.body.contains("AgreementRequired"))
  let hostile_body = premature
    .to_json()
    .stringify()
    .replace_all(
      old="\"justification\":\"Evaluation work\"",
      new="\"justification\":\"Evaluation work\",\"password\":\"do-not-store\",\"node_id\":\"node-a\"",
    )
  let secret_rejected = service.handle(
    Post,
    "/v1/portal/lease-requests",
    tenant,
    hostile_body,
  )
  assert_eq(secret_rejected.status, 400)
  assert_false(
    @fs.read_file("\{directory}/portal.json").text().contains("do-not-store"),
  )
  let signature = service.handle(
    Post,
    "/v1/portal/signature-requests",
    tenant,
    @portal.SignatureRequest::{
      agreement_id: "agreement-a",
      expected_generation: 1L,
      idempotency_key: "sign-a",
    }
    .to_json()
    .stringify(),
  )
  assert_eq(signature.status, 202)
  let requested_agreement : @portal.PortalAgreement = @json.from_json(
    @json.parse(signature.body),
  )
  ignore(
    portal_store.record_execution(
      {
        agreement_id: "agreement-a",
        expected_generation: requested_agreement.generation,
        signer_subject_ref: "subject-a",
        executed_artifact_hash: "sha256:executed",
        evidence_receipt: "test-fixture:verified:a",
      },
      @async.now(),
    ),
  )
  let submitted = service.handle(
    Post,
    "/v1/portal/lease-requests",
    tenant,
    premature.to_json().stringify(),
  )
  assert_eq(submitted.status, 201)
  let request : @portal.EnterpriseLeaseRequest = @json.from_json(
    @json.parse(submitted.body),
  )
  let review : @portal.LeaseReview = {
    request_id: "request-a",
    expected_generation: request.generation,
    decision: Approve,
    node_id: Some("node-a"),
    evidence_receipt: "operator:approved:a",
  }
  let review_path = "/v1/portal/operator/lease-requests/"
  let pending = service.handle(
    Get,
    review_path + review.request_id,
    operator,
    "",
  )
  assert_eq(pending.status, 200)
  assert_eq(pending.body, submitted.body)
  let unavailable = unverified_service.handle(
    Post,
    "/v1/portal/operator/lease-reviews",
    operator,
    review.to_json().stringify(),
  )
  assert_eq(unavailable.status, 503)
  assert_true(unavailable.body.contains("MachineHelperUnavailable"))
  assert_eq(exclusive_store.leases().length(), 0)
  let invalid = service.handle(
    Post,
    "/v1/portal/operator/lease-reviews",
    operator,
    { ..review, evidence_receipt: "", }.to_json().stringify(),
  )
  assert_eq(invalid.status, 400)
  assert_true(invalid.body.contains("PortalRejected"))
  assert_eq(portal_store.lease_request(review.request_id), Some(request))
  assert_eq(exclusive_store.leases().length(), 0)
  // The two stores still commit separately. A portal write failure leaves the
  // reserved lease available for an exact approval retry, without cordoning.
  let portal_staging_path = "\{directory}/portal.json.next"
  @fs.mkdir(portal_staging_path)
  let incomplete = service.handle(
    Post,
    "/v1/portal/operator/lease-reviews",
    operator,
    review.to_json().stringify(),
  )
  assert_eq(incomplete.status, 400)
  assert_eq(portal_store.lease_request(review.request_id), Some(request))
  assert_true(durable.node_directive("node-a") is None)
  let reserved = exclusive_store.leases()[0]
  assert_eq(reserved.state, Reserved)
  let node_headers = {
    "Authorization": "Node node-token",
    "X-LunaNexa-Node-Id": "node-a",
  }
  let lease_path = "/v1/nodes/node-a/exclusive-lease"
  let before_approval = service.handle(Get, lease_path, node_headers, "")
  assert_eq(before_approval.status, 404)
  assert_eq(exclusive_store.leases()[0], reserved)
  assert_true(durable.node_directive("node-a") is None)
  @fs.rmdir(portal_staging_path)
  let approved = service.handle(
    Post,
    "/v1/portal/operator/lease-reviews",
    operator,
    review.to_json().stringify(),
  )
  assert_eq(approved.status, 200)
  let final_request : @portal.EnterpriseLeaseRequest = @json.from_json(
    @json.parse(approved.body),
  )
  assert_eq(final_request.state, Approved)
  assert_eq(final_request.assigned_node_id, Some("node-a"))
  assert_eq(
    service.handle(Get, review_path + review.request_id, tenant, "").status,
    401,
  )
  assert_eq(
    service.handle(Get, review_path + "not-a-request", operator, "").status,
    404,
  )
  let stale = service.handle(
    Post,
    "/v1/portal/operator/lease-reviews",
    operator,
    {
      ..review,
      decision: Reject,
      node_id: None,
      evidence_receipt: "operator:rejected:a",
    }
    .to_json()
    .stringify(),
  )
  assert_eq(stale.status, 409)
  let observed = service.handle(
    Get,
    review_path + review.request_id,
    operator,
    "",
  )
  assert_eq(observed.status, 200)
  assert_eq(observed.body, approved.body)
  assert_eq(exclusive_store.leases().length(), 1)
  assert_eq(exclusive_store.leases()[0], reserved)
  assert_eq(durable.node_directive("node-a").unwrap().desired_state, Cordoned)
  let after_approval = service.handle(Get, lease_path, node_headers, "")
  assert_eq(after_approval.status, 200)
  let transported : @nodelease.ExclusiveNodeLease = @json.from_json(
    @json.parse(after_approval.body),
  )
  assert_eq(transported.state, Provisioning)
  assert_eq(transported.intent.lease_id, reserved.intent.lease_id)
  assert_eq(transported.generation, reserved.generation + 1L)
  assert_false(approved.body.contains("runtime-secret"))
  assert_false(approved.body.contains("password"))
  @fs.rmdir(directory, recursive=true)
}

///|
async test "enterprise portal denies cross-tenant and non-signer actions" {
  let directory = @fs.tmpdir(prefix="lunanexa-portal-deny-")
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "http://127.0.0.1:1/v1/responses",
    "runtime-secret",
    "runtime-v1",
    "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    allow_http_loopback=true,
  )
  let portal_store = @portal_store.FilePortalStore::open(
    "\{directory}/portal.json",
  )
  let service = @api.ApiService::new(
      @store.FileStore::open("\{directory}/state.json"),
      runtime,
      "operator-token",
      "inference-token",
      "node-token",
      "0.1.0",
    )
    .with_portal_store(portal_store)
    .with_provider_callback_secrets({
      "provider-a|sandbox": "provider-callback-secret-more-than-32-bytes",
    })
    .with_commercial_provider_adapter(
      "provider-adapter-machine-token-more-than-32-bytes", "provider-a", "sandbox",
      "https://provider.example",
    )
  let operator = { "Authorization": "Bearer operator-token" }
  let now = @async.now()
  let observed : @portal.EnterpriseMembership = {
    membership_id: "member-observer",
    tenant_ref: "tenant-a",
    organization_id: "org-a",
    subject_ref: "subject-observer",
    roles: [BillingViewer],
    active: true,
    created_unix_ms: now,
  }
  ignore(
    service.handle(
      Post,
      "/v1/portal/operator/memberships",
      operator,
      observed.to_json().stringify(),
    ),
  )
  ignore(
    service.handle(
      Post,
      "/v1/portal/operator/agreements",
      operator,
      @portal.PortalAgreement::{
        agreement_id: "agreement-a",
        tenant_ref: "tenant-a",
        organization_id: "org-a",
        template_ref: "framework-v1",
        title: "Framework agreement",
        summary: "Required for exclusive capacity.",
        rendered_document_hash: "sha256:document",
        state: ReviewRequired,
        generation: 1L,
        signer_subject_ref: None,
        signature_request_receipt: None,
        executed_artifact_hash: None,
        created_unix_ms: now,
        updated_unix_ms: now,
      }
      .to_json()
      .stringify(),
    ),
  )
  let observer = {
    "Authorization": "Bearer inference-token",
    "X-LunaNexa-Subject": "subject-observer",
  }
  assert_eq(
    service.handle(
      Post,
      "/v1/portal/signature-requests",
      observer,
      @portal.SignatureRequest::{
        agreement_id: "agreement-a",
        expected_generation: 1L,
        idempotency_key: "sign-denied",
      }
      .to_json()
      .stringify(),
    ).status,
    403,
  )
  assert_eq(
    service.handle(
      Get,
      "/v1/portal/self",
      { "Authorization": "Bearer inference-token" },
      "",
    ).status,
    401,
  )
  let revoke_path = "/v1/portal/operator/memberships:revoke"
  let exact_path = "/v1/portal/operator/memberships/member-observer"
  let revoke_body = "{\"membership_id\":\"member-observer\"}"
  assert_eq(
    service.handle(Post, revoke_path, observer, revoke_body).status,
    401,
  )
  assert_eq(service.handle(Post, revoke_path, operator, "{}").status, 400)
  assert_eq(service.handle(Get, exact_path, observer, "").status, 401)
  assert_eq(
    service.handle(Get, exact_path, operator, "").body,
    observed.to_json().stringify(),
  )
  assert_eq(
    service.handle(Get, "/v1/portal/operator/memberships/missing", operator, "").status,
    404,
  )
  let second = portal_store.put_membership({
    ..observed,
    membership_id: "member-observer-second",
    tenant_ref: "tenant-b",
    organization_id: "org-b",
    roles: [Developer],
  })
  let compare_body = fn(expected : @portal.EnterpriseMembership) -> String {
    (
      {
        "membership_id": observed.membership_id,
        "expected_membership": expected.to_json(),
      } : Json).stringify()
  }
  for
    reviewed in [
      { ..observed, roles: [Developer], },
      { ..observed, active: false, },
      { ..observed, created_unix_ms: now - 1L, },
      second,
    ] {
    let changed = service.handle(
      Post,
      revoke_path,
      operator,
      compare_body(reviewed),
    )
    assert_eq(changed.status, 409)
    assert_true(changed.body.contains("MembershipChanged"))
  }
  assert_eq(portal_store.membership(observed.membership_id), Some(observed))
  assert_eq(portal_store.membership(second.membership_id), Some(second))
  let invalid = service.handle(
    Post,
    revoke_path,
    operator,
    "{\"membership_id\":\"member-observer\",\"expected_membership\":{}}",
  )
  assert_eq(invalid.status, 400)
  let revoked = { ..observed, active: false, }
  for
    command in [
      compare_body(observed),
      compare_body(observed),
      compare_body(revoked),
      revoke_body,
    ] {
    let result = service.handle(Post, revoke_path, operator, command)
    assert_eq(result.status, 200)
    assert_eq(result.body, revoked.to_json().stringify())
  }
  let wrong_replay = service.handle(
    Post,
    revoke_path,
    operator,
    compare_body(second),
  )
  assert_eq(wrong_replay.status, 409)
  assert_true(wrong_replay.body.contains("MembershipChanged"))
  assert_eq(
    service.handle(Get, exact_path, operator, "").body,
    revoked.to_json().stringify(),
  )
  assert_eq(
    service.handle(
      Post,
      revoke_path,
      operator,
      "{\"membership_id\":\"missing\"}",
    ).status,
    404,
  )
  let removed_scope = observer.copy()
  removed_scope["X-LunaNexa-Organization"] = "org-a"
  assert_eq(
    service.handle(Get, "/v1/portal/self", removed_scope, "").status,
    403,
  )
  let retained_scope = observer.copy()
  retained_scope["X-LunaNexa-Organization"] = "org-b"
  assert_eq(
    service.handle(Get, "/v1/portal/self", retained_scope, "").status,
    200,
  )
  let restored = @portal_store.FilePortalStore::open("\{directory}/portal.json")
  assert_eq(restored.membership(observed.membership_id), Some(revoked))
  assert_eq(restored.membership(second.membership_id), Some(second))
  assert_eq(restored.snapshot().agreements.length(), 1)
  @fs.rmdir(directory, recursive=true)
}
