///|
async fn seed_access_package_model(registry : @registry.FileRegistry) -> Unit {
  registry.register_runtime({
    name: "onboarding-runtime",
    image_digest: "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    version: "runtime-v1",
    architectures: ["nvidia-test"],
    capabilities: [TextGenerate],
    supports_batching: false,
    supports_multi_node: false,
  })
  registry.register_model({
    model_id: "model.onboarding",
    version: "v1",
    artifact: {
      digest: "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
      uri: "s3://models/model.onboarding/v1",
      size_bytes: 1024L,
      signature_ref: "cosign:model",
    },
    license_id: "license-onboarding",
    provenance: "test:verified",
    compatible_architectures: ["nvidia-test"],
    minimum_memory_mib: 1000,
    state: Candidate,
  })
  registry.record_license({
    license_id: "license-onboarding",
    model_id: "model.onboarding",
    status: Accepted,
    accepted_by: "operator",
    evidence_ref: "evidence:license",
    expires_unix_ms: None,
  })
  for
    digest in [
      "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
      "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    ] {
    registry.record_verification({
      digest,
      signature_verified: true,
      provenance_verified: true,
      verified_unix_ms: @async.now(),
      verifier: "test-verifier",
    })
  }
  registry.record_evaluation({
    evaluation_id: "evaluation-onboarding",
    model_id: "model.onboarding",
    model_version: "v1",
    suite_version: "suite-v1",
    passed: true,
    score: 1.0,
    benchmark: {
      profile_id: "benchmark-onboarding",
      model_id: "model.onboarding",
      model_version: "v1",
      runtime_version: "runtime-v1",
      hardware_profile: "nvidia-test",
      workload_profile: "short-text",
      p50_ms: 1.0,
      p95_ms: 2.0,
      p99_ms: 3.0,
      throughput_per_second: 10.0,
      peak_memory_mib: 1000,
    },
    evidence_ref: "evidence:evaluation",
  })
  ignore(registry.approve("model.onboarding", "v1", @async.now()))
  ignore(
    registry.promote(
      "qwen.default",
      "model.onboarding",
      "v1",
      Canary,
      "operator",
      @async.now(),
    ),
  )
}

///|
async test "one access package intent is resumable and enables only after contract and model gates" {
  let temp = @fs.tmpdir(prefix="lunanexa-access-onboarding-")
  let durable = @store.FileStore::open("\{temp}/state.json")
  let accounts = @account.AccountStore::open(
    "\{temp}/accounts.json",
    "account-session-issuer-secret-more-than-thirty-two-bytes",
  )
  let portal = @portal_store.FilePortalStore::open("\{temp}/portal.json")
  let directory = @directory.FileWorkspaceDirectory::open(
    "\{temp}/workspace.json",
  )
  let onboarding = @onboarding.AccessOnboardingStore::open(
    "\{temp}/onboarding.json",
  )
  let contracts = @contractdoc_store.ContractDocumentStore::open(
    "\{temp}/contracts.json",
  )
  let registry = @registry.FileRegistry::open("\{temp}/registry.json")
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "http://127.0.0.1:1/v1/responses",
    "runtime-secret",
    "runtime-v1",
    "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    allow_http_loopback=true,
  )
  let service = ApiService::with_registry(
      durable, registry, runtime, "operator-token", "inference-token", "node-token",
      "0.1.0",
    )
    .with_account_store(
      accounts, "identity-assertion-secret-more-than-thirty-two-bytes",
    )
    .with_portal_store(portal)
    .with_workspace_directory(directory, true)
    .with_access_onboarding_store(onboarding)
    .with_contract_document_store(contracts)
  let body = "{\"identity_issuer\":\"https://identity.example\",\"identity_subject\":\"provider-user-42\",\"display_name\":\"Friendly Developer\",\"email\":\"friendly@example.com\",\"organization_id\":\"org-friendly\",\"tenant_ref\":\"tenant-friendly\",\"template_id\":\"webide-developer\",\"lifetime_days\":30,\"identity_verified\":true}"
  assert_eq(
    service.handle(Post, "/v1/onboarding/access-packages", Map([]), body).status,
    401,
  )
  let headers = { "Authorization": "Bearer operator-token" }
  let existing_member : @portal.EnterpriseMembership = {
    membership_id: "self-service-owner-membership",
    tenant_ref: "tenant-friendly",
    organization_id: "org-friendly",
    subject_ref: "subject-" +
    webide_access_package_fingerprint(
      "https://identity.example", "provider-user-42",
    ),
    roles: [Developer],
    active: true,
    created_unix_ms: @async.now(),
  }
  ignore(portal.put_membership(existing_member))
  let existing_user : @workspace.WorkspaceUser = {
    version: @workspace.contract_version,
    user_id: "trial-user-existing",
    subject_ref: existing_member.subject_ref,
    display_name: "Friendly Developer",
    email: "friendly@example.com",
    state: UserActive,
    created_unix_ms: @async.now(),
    last_active_unix_ms: None,
    identity_receipt: "trial-existing-identity",
  }
  ignore(directory.create_user(existing_user))
  let created = service.handle(
    Post,
    "/v1/onboarding/access-packages",
    headers,
    body,
  )
  assert_eq(created.status, 201)
  assert_true(created.body.contains("ContractRequired"))
  assert_false(created.body.contains("provider-user-42"))
  assert_eq(accounts.views().length(), 1)
  assert_eq(portal.snapshot().memberships.length(), 1)
  assert_eq(portal.snapshot().memberships[0], existing_member)
  assert_eq(directory.snapshot(@async.now()).users.length(), 1)
  assert_eq(directory.snapshot(@async.now()).users[0], existing_user)
  assert_eq(
    directory.snapshot(@async.now()).access_grants[0].user_id,
    existing_user.user_id,
  )
  assert_eq(directory.snapshot(@async.now()).access_grants.length(), 1)
  assert_eq(directory.snapshot(@async.now()).leases.length(), 1)
  let replay = service.handle(
    Post,
    "/v1/onboarding/access-packages",
    headers,
    body,
  )
  assert_eq(replay.status, 201)
  assert_eq(accounts.views().length(), 1)
  assert_eq(directory.snapshot(@async.now()).leases.length(), 1)
  let account = accounts.views()[0]
  assert_eq(
    service.handle(
      Post,
      "/v1/onboarding/access-packages/\{account.account_id}:enable",
      headers,
      "",
    ).status,
    409,
  )
  let manifest = @contractdoc.youthpolicy_remote_lease_manifest()
  let private_service = service.with_private_cloud_workspace_access(true)
  let private_without_models = private_service.handle(
    Post,
    "/v1/onboarding/access-packages/\{account.account_id}:enable",
    headers,
    "",
  )
  assert_eq(private_without_models.status, 409)
  assert_true(private_without_models.body.contains("ApprovedModelRequired"))
  seed_access_package_model(registry)
  // Both companies have the prerequisites portrayed by an access card.
  // Only the company whose prepared journal owns the lease may enable it.
  let workspace = directory.snapshot(@async.now())
  ignore(
    portal.put_membership({
      ..existing_member,
      membership_id: "second-company-membership",
      organization_id: "second-company",
      tenant_ref: "second-tenant",
    }),
  )
  ignore(
    directory.issue_access_grant(
      {
        ..workspace.access_grants[0],
        grant_id: "second-grant",
        tenant_ref: "second-tenant",
      },
      @async.now(),
    ),
  )
  ignore(
    directory.issue_lease(
      {
        ..workspace.leases[0],
        lease_id: "second-lease",
        tenant_ref: "second-tenant",
      },
      @async.now(),
    ),
  )
  let choices = private_service.handle(
    Get,
    "/v1/onboarding/access-packages",
    headers,
    "",
  )
  assert_eq(choices.status, 200)
  guard @json.parse(choices.body) is Array(rows) else {
    fail("expected membership access cards")
  }
  assert_true(
    rows.any(row => {
      row is { "organization_id": "org-friendly", "can_enable": True, .. }
    }),
  )
  assert_true(
    rows.any(row => {
      row is { "organization_id": "second-company", "can_enable": False, .. }
    }),
  )
  let wrong_scope = private_service.handle(
    Post,
    "/v1/onboarding/access-packages/\{account.account_id}:enable",
    headers,
    "{\"organization_id\":\"second-company\"}",
  )
  assert_eq(wrong_scope.status, 409)
  assert_true(wrong_scope.body.contains("AccessPackageScopeChanged"))
  assert_true(
    directory.snapshot(@async.now()).leases.all(lease => {
      lease.state == Requested
    }),
  )
  assert_eq(
    private_service.handle(
      Post,
      "/v1/onboarding/access-packages/\{account.account_id}:enable",
      headers,
      "{\"organization_id\":null}",
    ).status,
    400,
  )
  assert_false(
    private_service.private_workspace_authorized(
      "tenant-friendly",
      account.subject_ref,
      @async.now(),
    ),
  )
  assert_eq(
    private_service.handle(
      Post,
      "/v1/onboarding/access-packages/\{account.account_id}:enable",
      Map([]),
      "",
    ).status,
    401,
  )
  let enable_path = "/v1/onboarding/access-packages/\{account.account_id}:enable"
  let enable_body = "{\"organization_id\":\"org-friendly\"}"
  let read_only = private_service.with_reconciliation_only(true)
  let blocked = read_only.handle(Post, enable_path, headers, enable_body)
  assert_eq(blocked.status, 503)
  assert_true(blocked.body.contains("ReconciliationOnly"))
  let prepared = onboarding.snapshot().operations[0]
  assert_eq(prepared.status, PreparedForEnablement)
  assert_eq(read_only.reconcile_access_onboarding(@async.now()), 0)
  assert_eq(onboarding.snapshot().operations[0], prepared)
  assert_eq(
    directory.observe_lease(prepared.intent.lease_id).unwrap().state,
    Requested,
  )

  // The lease commits independently. Failing the journal write reproduces a
  // controller crash between activation and the Enabled checkpoint.
  @fs.mkdir("\{temp}/onboarding.json.next")
  let interrupted = private_service.handle(
    Post,
    enable_path,
    headers,
    enable_body,
  )
  assert_eq(interrupted.status, 503)
  assert_true(interrupted.body.contains("AccessOnboardingJournalUnavailable"))
  @fs.rmdir("\{temp}/onboarding.json.next")
  let active = directory.observe_lease(prepared.intent.lease_id).unwrap()
  assert_eq(active.state, Active)
  let workspace_before = @fs.read_file("\{temp}/workspace.json").text()
  let audit_before = service.handle(Get, "/v1/audit", headers, "").body
  let reopened = @onboarding.AccessOnboardingStore::open(
    "\{temp}/onboarding.json",
  )
  assert_eq(reopened.snapshot().operations[0], prepared)
  let repairing = read_only.with_access_onboarding_store(reopened)
  let without_membership = repairing.with_portal_store(
    @portal_store.FilePortalStore::open("\{temp}/unrelated-portal.json"),
  )
  assert_eq(without_membership.reconcile_access_onboarding(@async.now()), 0)
  assert_eq(reopened.snapshot().operations[0], prepared)
  assert_eq(
    repairing.reconcile_access_onboarding(prepared.intent.expires_unix_ms),
    0,
  )
  assert_eq(reopened.snapshot().operations[0], prepared)
  assert_eq(repairing.reconcile_access_onboarding(@async.now()), 1)
  let repaired = reopened.snapshot().operations[0]
  assert_eq(repaired.status, Completed)
  assert_eq(repaired.step, Enabled)
  assert_eq(repaired.intent, prepared.intent)
  assert_eq(repaired.attempts, prepared.attempts)
  assert_eq(repairing.reconcile_access_onboarding(@async.now()), 0)
  assert_eq(reopened.snapshot().operations[0], repaired)
  assert_eq(directory.observe_lease(prepared.intent.lease_id), Some(active))
  assert_eq(@fs.read_file("\{temp}/workspace.json").text(), workspace_before)
  assert_eq(service.handle(Get, "/v1/audit", headers, "").body, audit_before)
  let private_service = private_service.with_access_onboarding_store(reopened)
  let private_enabled = private_service.handle(
    Post,
    enable_path,
    headers,
    enable_body,
  )
  assert_eq(private_enabled.status, 200)
  assert_true(private_enabled.body.contains("\"ready\":true"))
  let after_enable = directory.snapshot(@async.now())
  assert_true(
    after_enable.leases.any(lease => {
      lease.tenant_ref == "tenant-friendly" && lease.state == Active
    }),
  )
  assert_true(
    after_enable.leases.any(lease => {
      lease.lease_id == "second-lease" && lease.state == Requested
    }),
  )
  assert_true(
    private_service.private_workspace_authorized(
      "tenant-friendly",
      account.subject_ref,
      @async.now(),
    ),
  )
  let access = @access.AccessStore::open(
    "\{temp}/private-keys.json",
    "private-key-test-issuer-more-than-thirty-two-bytes",
  )
  let model_service = private_service
    .with_access_store(access)
    .with_external_text_route(
      "private.model",
      "tenant-friendly",
      "private-node",
      "http://127.0.0.1:19091",
      "served-private",
      "runtime-v1",
      "sha256:" + "b".repeat(64),
      "sha256:" + "a".repeat(64),
    )
  let key_headers = {
    "Authorization": "Bearer inference-token",
    "X-LunaNexa-Subject": account.subject_ref,
    "X-LunaNexa-Organization": "org-friendly",
  }
  let key_intent : Json = {
    "key_id": "private-key",
    "project_id": "private-project",
    "display_name": "Private key",
    "scopes": ["ModelList", "Inference"],
    "allowed_models": ["private.model"],
    "expires_unix_ms": Json(@async.now() + 3600000L),
    "maximum_requests": Json(10000L),
  }
  let key_reply = model_service.handle(
    Post,
    "/v1/portal/self/api-keys",
    key_headers,
    key_intent.stringify(),
  )
  assert_eq(key_reply.status, 201)
  let payload = @json.parse(key_reply.body)
  assert_true(payload is { "api_base_url": Null, .. })
  let issued : @access.IssuedApiKeyView = @json.from_json(payload)
  // A full-year company key must not fail because a client's clock is ahead.
  // Relative lifetime is resolved by the server; the old absolute field stays
  // accepted for older clients.
  let clock_start = @async.now()
  let clock_intent : Json = {
    "key_id": "company-key-skewed-clock",
    "project_id": "private-project",
    "display_name": "Company annual key",
    "scopes": ["ModelList", "Inference"],
    "allowed_models": ["private.model"],
    "expires_unix_ms": Json(clock_start + 31622400000L),
    "lifetime_days": 365,
    "maximum_requests": Json(0L),
  }
  let clock_reply = model_service.handle(
    Post,
    "/v1/portal/self/api-keys",
    key_headers,
    clock_intent.stringify(),
  )
  assert_eq(clock_reply.status, 201)
  let clock_key : @access.IssuedApiKeyView = @json.from_json(
    @json.parse(clock_reply.body),
  )
  assert_eq(
    clock_key.credential.expires_unix_ms - clock_key.credential.issued_unix_ms,
    31536000000L,
  )
  assert_eq(clock_key.credential.subject_ref, account.subject_ref)
  assert_eq(clock_key.credential.maximum_requests, 0L)
  let mixed_service = model_service.with_shared_trial_offerings([
    {
      organization_id: "org-friendly",
      tenant_ref: "tenant-friendly",
      node_id: "shared-node",
      node_label: "Shared node",
      model_alias: "shared.model",
      model_name: "Shared model",
      kind: "Text",
      health_url: "http://service.internal/health",
      public_url: "https://example.test/user/",
    },
  ])
  guard clock_intent is Object(clock_fields) else { fail("missing intent") }
  let overlap = model_service
    .with_shared_trial_offerings([
      {
        ..mixed_service.shared_trial_offerings[0],
        model_alias: "private.model",
      },
    ])
    .with_shared_trial_text_route(
      "private.model",
      "tenant-friendly",
      "shared-node",
      "http://127.0.0.1:19092",
      "shared",
      "runtime-v1",
      "sha256:" + "b".repeat(64),
      "sha256:" + "a".repeat(64),
      "fixture-only",
    )
  let legacy = access.issue(
    {
      key_id: "legacy-overlap",
      tenant_ref: "tenant-friendly",
      subject_ref: account.subject_ref,
      organization_id: "org-friendly",
      project_id: "private-project",
      display_name: "Legacy",
      scopes: [ModelList, Inference],
      allowed_models: ["private.model"],
      expires_unix_ms: @async.now() + 3600000L,
      maximum_requests: 0L,
    },
    @async.now(),
    membership_id=access.credential(clock_key.credential.key_id).unwrap().membership_id.unwrap(),
  )
  let list = overlap.handle(Get, "/v1/portal/self/api-keys", key_headers, "")
  assert_true(list.body.contains("choose"))
  assert_false(list.body.contains(legacy.secret))
  let rejected = overlap.handle(
    Post,
    "/v1/chat/completions",
    { "Authorization": "Bearer " + legacy.secret },
    (
      {
        "model": "private.model",
        "messages": [{ "role": "user", "content": "private-fixture" }],
      } : Json).stringify(),
  )
  assert_eq(rejected.status, 409)
  let reference = probe_reference(rejected.body).unwrap()
  let (matches, _, _) = operator_audit_window(
    page_query("request-receipts", query=reference),
    overlap.store.audit_events(),
  ).unwrap()
  assert_eq(matches.length(), 1)
  assert_eq(matches[0].result, "ModelSourceRequired")
  assert_eq(matches[0].target, "private.model")
  assert_false(Json(matches).stringify().contains("private-fixture"))
  assert_false(Json(matches).stringify().contains(legacy.secret))
  let path = "/v1/portal/self/api-keys/legacy-overlap:source"
  for
    (source, expected) in [("company", 200), ("company", 200), ("shared", 409)] {
    let body : Json = { "source": source, "model": "private.model" }
    let result = overlap.handle(Post, path, key_headers, body.stringify())
    assert_eq(result.status, expected)
    assert_false(result.body.contains(legacy.secret))
  }
  let original_headers = { "Authorization": "Bearer " + legacy.secret }
  guard overlap.api_key_check(
      original_headers,
      Inference,
      None,
      Some("private.model"),
      false,
    )
    is KeyAuthorized(legacy_authority) else {
    fail("binding must keep the original secret valid")
  }
  assert_true(
    overlap.text_source(legacy_authority, "private.model") is Company(Original),
  )
  let pinned = clock_fields.copy()
  pinned["key_id"] = Json("overlap-key")
  assert_eq(
    overlap.handle(
      Post,
      "/v1/portal/self/api-keys",
      key_headers,
      Json::object(pinned).stringify(),
    ).status,
    409,
  )
  pinned["model_sources"] = { "private.model": "shared" }
  let chosen = overlap.handle(
    Post,
    "/v1/portal/self/api-keys",
    key_headers,
    Json::object(pinned).stringify(),
  )
  assert_eq(chosen.status, 201)
  let shared_key : @access.IssuedApiKeyView = @json.from_json(
    @json.parse(chosen.body),
  )
  for (issued_key, is_public) in [(clock_key, false), (shared_key, true)] {
    let bearer = { "Authorization": "Bearer " + issued_key.secret }
    guard overlap.api_key_check(
        bearer,
        Inference,
        None,
        Some("private.model"),
        false,
      )
      is KeyAuthorized(owner) else {
      fail("expected authorized model")
    }
    let (resolved, err) = overlap.company_inference_service(
      owner, "private.model",
    )
    assert_true(err is None)
    assert_eq(
      resolved.shared_trial_authorized_key(owner, "private.model") is Some(_),
      is_public,
    )
    assert_eq(resolved.shared_trial_text_route is Some(_), is_public)
    assert_eq(resolved.external_text_route is Some(_), !is_public)
    if is_public {
      assert_false(model_service.listed_text_source(owner, "private.model"))
      assert_true(
        model_service.company_inference_service(owner, "private.model").1
        is Some(_),
      )
    } else {
      assert_true(model_service.listed_text_source(owner, "private.model"))
    }
  }
  let mixed_fields = clock_fields.copy()
  mixed_fields["key_id"] = Json("mixed-annual-key")
  mixed_fields["allowed_models"] = Json(["private.model", "shared.model"])
  let mixed_reply = mixed_service.handle(
    Post,
    "/v1/portal/self/api-keys",
    key_headers,
    Json::object(mixed_fields).stringify(),
  )
  assert_eq(mixed_reply.status, 201)
  let mixed : @access.IssuedApiKeyView = @json.from_json(
    @json.parse(mixed_reply.body),
  )
  assert_eq(mixed.credential.maximum_requests, 0L)
  assert_eq(
    mixed.credential.expires_unix_ms - mixed.credential.issued_unix_ms,
    31536000000L,
  )
  let mixed_headers = { "Authorization": "Bearer " + mixed.secret }
  guard mixed_service.api_key_details(
      mixed_headers,
      ModelList,
      None,
      None,
      false,
    )
    is KeyAuthorized(
      { allowed_models: Some(["private.model", "shared.model"]), .. },
    ) else {
    fail("mixed key should list exactly its two authorized models")
  }
  for model_name in ["private.model", "shared.model"] {
    guard mixed_service.api_key_check(
        mixed_headers,
        Inference,
        None,
        Some(model_name),
        true,
      )
      is KeyAuthorized(authority) else {
      fail("mixed key should authorize " + model_name)
    }
    assert_eq(
      mixed_service.shared_trial_authorized_key(authority, model_name)
      is Some(_),
      model_name == "shared.model",
    )
  }
  assert_true(
    mixed_service.api_key_check(
      mixed_headers,
      Inference,
      None,
      Some("foreign.model"),
      false,
    )
    is KeyDenied,
  )
  assert_true(
    mixed_service
    .with_private_cloud_workspace_access(false)
    .api_key_check(mixed_headers, Inference, None, Some("private.model"), false)
    is KeyDenied,
  )
  let probe_path = "/v1/portal/self/api-keys/" +
    mixed.credential.key_id +
    ":test"
  assert_eq(mixed_service.handle(Post, probe_path, Map([]), "{}").status, 401)
  let unconfigured_probe = mixed_service.handle(
    Post,
    probe_path,
    key_headers,
    "{}",
  )
  assert_eq(unconfigured_probe.status, 503)
  assert_true(unconfigured_probe.body.contains("PublicModelProbeUnavailable"))
  assert_false(unconfigured_probe.body.contains(mixed.secret))
  mixed_fields["key_id"] = Json("invalid-mixed-annual-key")
  mixed_fields["allowed_models"] = Json([
    "private.model", "shared.model", "foreign.model",
  ])
  let invalid_mixed_reply = mixed_service.handle(
    Post,
    "/v1/portal/self/api-keys",
    key_headers,
    Json::object(mixed_fields).stringify(),
  )
  assert_eq(invalid_mixed_reply.status, 403)
  let invalid_lifetime_fields = clock_fields.copy()
  invalid_lifetime_fields["lifetime_days"] = Json::number(366.0)
  let invalid_lifetime = model_service.handle(
    Post,
    "/v1/portal/self/api-keys",
    key_headers,
    Json::object(invalid_lifetime_fields).stringify(),
  )
  assert_eq(invalid_lifetime.status, 400)
  assert_true(invalid_lifetime.body.contains("ApiKeyLifetimeInvalid"))
  for _ in 0..<2 {
    let reveal = model_service.handle(
      Post,
      "/v1/portal/self/api-keys/" + issued.credential.key_id + ":secret",
      key_headers,
      "{}",
    )
    assert_eq(reveal.status, 200)
    assert_eq(
      @json.parse(reveal.body),
      ({ "key_id": issued.credential.key_id, "secret": issued.secret } : Json),
    )
  }
  let unauthorized = model_service.handle(
    Post,
    "/v1/portal/self/api-keys/" + issued.credential.key_id + ":secret",
    Map([]),
    "{}",
  )
  assert_eq(unauthorized.status, 401)
  assert_false(unauthorized.body.contains(issued.secret))
  assert_eq(issued.credential.maximum_requests, 0L)
  assert_true(
    model_service.api_key_check(
      { "Authorization": "Bearer " + issued.secret },
      Inference,
      Some("tenant-friendly"),
      Some("private.model"),
      true,
    )
    is KeyAuthorized(_),
  )
  assert_true(
    model_service
    .with_private_cloud_workspace_access(false)
    .api_key_check(
      { "Authorization": "Bearer " + issued.secret },
      Inference,
      None,
      None,
      false,
    )
    is KeyDenied,
  )
  assert_true(
    model_service.private_model_key_scope("tenant-friendly", ["private.model"]),
  )
  let old_key = access.issue(
    {
      key_id: "older-private-key",
      tenant_ref: "tenant-friendly",
      subject_ref: account.subject_ref,
      organization_id: "org-friendly",
      project_id: "private-project",
      display_name: "Old private key",
      scopes: [Inference],
      allowed_models: ["private.model"],
      expires_unix_ms: @async.now() + 3600000L,
      maximum_requests: 1L,
    },
    @async.now(),
  )
  ignore(access.authorize(old_key.secret, Inference, @async.now(), true))
  assert_true(
    model_service.api_key_check(
      { "Authorization": "Bearer " + old_key.secret },
      Inference,
      Some("tenant-friendly"),
      Some("private.model"),
      true,
    )
    is KeyAuthorized(_),
  )
  let upgraded = access
    .views_for_subject("tenant-friendly", account.subject_ref)
    .iter()
    .find_first(key => key.key_id == old_key.credential.key_id)
    .unwrap()
  assert_eq(upgraded.maximum_requests, 0L)
  assert_eq(upgraded.consumed_requests, 2L)
  assert_false(
    model_service.private_model_key_scope("another-tenant", ["private.model"]),
  )
  for
    models in [
      ([] : Array[String]),
      ["shared.model"],
      ["private.model", "shared.model"],
    ] {
    guard key_intent is Object(fields) else { fail("missing key intent") }
    let changed = fields.copy()
    changed["key_id"] = "rejected-key"
    changed["maximum_requests"] = Json(0L)
    changed["allowed_models"] = Json(models)
    assert_eq(
      model_service.handle(
        Post,
        "/v1/portal/self/api-keys",
        key_headers,
        Json::object(changed).stringify(),
      ).status,
      403,
    )
  }
  assert_false(
    private_service.private_workspace_authorized(
      "second-tenant",
      account.subject_ref,
      @async.now(),
    ),
  )
  assert_false(
    private_service.private_workspace_authorized(
      "tenant-friendly",
      "another-subject",
      @async.now(),
    ),
  )
  assert_false(
    service.private_workspace_authorized(
      "tenant-friendly",
      account.subject_ref,
      @async.now(),
    ),
  )
  // Selecting private-cloud mode does not change the commercial/default service.
  assert_eq(
    service.handle(
      Post,
      "/v1/onboarding/access-packages/\{account.account_id}:enable",
      headers,
      "",
    ).status,
    409,
  )
  ignore(
    contracts.create_packet(
      {
        ..@contractdoc.new_packet(
          manifest,
          "packet-access-onboarding",
          "packet-access-onboarding-key",
          "tenant-friendly",
          "org-friendly",
          account.subject_ref,
          "order-access-onboarding",
          None,
          [MasterLease],
          @async.now(),
        ),
        state: Effective,
      },
      "operator",
    ),
  )
  let enabled = service.handle(
    Post,
    "/v1/onboarding/access-packages/\{account.account_id}:enable",
    headers,
    "",
  )
  assert_eq(enabled.status, 200)
  assert_true(enabled.body.contains("\"state\":\"Ready\""))
  assert_true(enabled.body.contains("qwen.default"))
  let workspace = directory.snapshot(@async.now())
  assert_true(
    workspace.leases.any(lease => {
      lease.tenant_ref == "tenant-friendly" && lease.state == Active
    }),
  )
  let listed = service.handle(
    Get,
    "/v1/onboarding/access-packages",
    headers,
    "",
  )
  assert_eq(listed.status, 200)
  assert_true(listed.body.contains("Friendly Developer"))
  assert_true(listed.body.contains("\"ready\":true"))
  // The optional fields must serialise as a scalar or null. A bare Option value
  // renders Some(x) as the one-element array [x], which the console cannot
  // decode as String?/Int64? -- and because only one decode in its access-read
  // block is guarded, that single throw blanked the whole view.
  assert_false(listed.body.contains("\"grant_id\":["))
  assert_false(listed.body.contains("\"lease_id\":["))
  assert_false(listed.body.contains("\"lease_state\":["))
  assert_false(listed.body.contains("\"expires_unix_ms\":["))
  assert_true(
    listed.body.contains("\"grant_id\":\"") ||
    listed.body.contains("\"grant_id\":null"),
  )
  let audit = service.handle(Get, "/v1/audit", headers, "")
  assert_true(audit.body.contains("access-package.prepared"))
  assert_true(audit.body.contains("access-package.enabled"))
  // Authorization reconciles expiry durably, so advance time only after the
  // live-lease assertions above.
  assert_false(
    private_service.private_workspace_authorized(
      "tenant-friendly",
      account.subject_ref,
      @async.now() + 31L * 86400000L,
    ),
  )
}

///|
async test "access onboarding recovers after a cross-store crash boundary and restart" {
  let temp = @fs.tmpdir(prefix="lunanexa-access-onboarding-restart-")
  let state_path = "\{temp}/state.json"
  let account_path = "\{temp}/accounts.json"
  let portal_path = "\{temp}/portal.json"
  let workspace_path = "\{temp}/workspace.json"
  let onboarding_path = "\{temp}/onboarding.json"
  let registry_path = "\{temp}/registry.json"
  let session_secret = "account-session-issuer-secret-more-than-thirty-two-bytes"
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "http://127.0.0.1:1/v1/responses",
    "runtime-secret",
    "runtime-v1",
    "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    allow_http_loopback=true,
  )
  let first_accounts = @account.AccountStore::open(account_path, session_secret)
  let first_portal = @portal_store.FilePortalStore::open(portal_path)
  let first_directory = @directory.FileWorkspaceDirectory::open(workspace_path)
  let first_journal = @onboarding.AccessOnboardingStore::open(onboarding_path)
  let first_base = ApiService::with_registry(
      @store.FileStore::open(state_path),
      @registry.FileRegistry::open(registry_path),
      runtime,
      "operator-token",
      "inference-token",
      "node-token",
      "0.1.0",
    )
    .with_account_store(
      first_accounts, "identity-assertion-secret-more-than-thirty-two-bytes",
    )
    .with_portal_store(first_portal)
    .with_workspace_directory(first_directory, true)
    .with_access_onboarding_store(first_journal)
  let first = {
    ..first_base,
    access_onboarding_fail_after_step: Some(MembershipReady),
  }
  let body = "{\"identity_issuer\":\"https://identity.example\",\"identity_subject\":\"restart-user\",\"display_name\":\"Restart User\",\"email\":\"restart@example.com\",\"organization_id\":\"org-restart\",\"tenant_ref\":\"tenant-restart\",\"template_id\":\"webide-developer\",\"lifetime_days\":30,\"identity_verified\":true}"
  let headers = { "Authorization": "Bearer operator-token" }
  let interrupted = first.handle(
    Post,
    "/v1/onboarding/access-packages",
    headers,
    body,
  )
  assert_eq(interrupted.status, 503)
  assert_eq(first_accounts.views().length(), 1)
  assert_eq(first_portal.snapshot().memberships.length(), 1)
  let interrupted_record = first_journal.snapshot().operations[0]
  assert_eq(interrupted_record.step, AccountReady)
  assert_eq(interrupted_record.status, RecoverableFailure)

  let reopened_accounts = @account.AccountStore::open(
    account_path, session_secret,
  )
  let reopened_portal = @portal_store.FilePortalStore::open(portal_path)
  let reopened_directory = @directory.FileWorkspaceDirectory::open(
    workspace_path,
  )
  let reopened_journal = @onboarding.AccessOnboardingStore::open(
    onboarding_path,
  )
  let restarted = ApiService::with_registry(
      @store.FileStore::open(state_path),
      @registry.FileRegistry::open(registry_path),
      runtime,
      "operator-token",
      "inference-token",
      "node-token",
      "0.1.0",
    )
    .with_account_store(
      reopened_accounts, "identity-assertion-secret-more-than-thirty-two-bytes",
    )
    .with_portal_store(reopened_portal)
    .with_workspace_directory(reopened_directory, true)
    .with_access_onboarding_store(reopened_journal)
  assert_eq(restarted.reconcile_access_onboarding(@async.now()), 1)
  let recovered = reopened_journal.snapshot().operations[0]
  assert_eq(recovered.step, Prepared)
  assert_eq(recovered.status, PreparedForEnablement)
  assert_eq(recovered.attempts, 2)
  assert_eq(reopened_accounts.views().length(), 1)
  assert_eq(reopened_portal.snapshot().memberships.length(), 1)
  let workspace = reopened_directory.snapshot(@async.now())
  assert_eq(workspace.users.length(), 1)
  assert_eq(workspace.access_grants.length(), 1)
  assert_eq(workspace.leases.length(), 1)
  let operations = restarted.handle(
    Get,
    "/v1/onboarding/access-packages/operations",
    headers,
    "",
  )
  assert_eq(operations.status, 200)
  assert_true(operations.body.contains("PreparedForEnablement"))
  assert_false(operations.body.contains("restart-user"))
}

///|
test "one-hour onboarding lifetime must be explicit and cannot silently widen to days" {
  let baseline : WebIdeAccessPackageIntent = {
    identity_issuer: "https://identity.example",
    identity_subject: "hour-user",
    display_name: "Hour Test",
    email: "hour@example.test",
    organization_id: "org-hour",
    tenant_ref: "tenant-hour",
    template_id: "webide-developer",
    lifetime_days: 0,
    lifetime_minutes: Some(60),
    identity_verified: true,
  }
  assert_true(valid_access_onboarding_request(baseline))
  assert_eq(baseline.duration_ms(), 3600000L)
  let prepared = access_onboarding_intent("operator", baseline, 1000L)
  assert_eq(prepared.expires_unix_ms, 3601000L)
  for
    bad in [
      { ..baseline, lifetime_minutes: None, },
      { ..baseline, lifetime_minutes: Some(0), },
      { ..baseline, lifetime_minutes: Some(61), },
      { ..baseline, lifetime_days: 30, },
    ] {
    assert_false(valid_access_onboarding_request(bad))
  }
  assert_eq(
    { ..baseline, lifetime_days: 30, lifetime_minutes: None, }.duration_ms(),
    2592000000L,
  )
}
