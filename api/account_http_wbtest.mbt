///|
fn signed_identity_headers(
  secret : String,
  issuer : String,
  subject : String,
  nonce : String,
  issued_unix_ms : Int64,
  expires_unix_ms : Int64,
) -> Map[String, String] {
  let issued = issued_unix_ms.to_string()
  let expires = expires_unix_ms.to_string()
  let canonical = "lunanexa.identity.assertion.v1\n\{issuer}\n\{subject}\n\{issued}\n\{expires}\n\{nonce}"
  let signature = @crypto.bytes_to_hex_string(
    @crypto.hmac(
      @crypto.SHA256::new(),
      @utf8.encode(secret).exact_view(),
      @utf8.encode(canonical).exact_view(),
    ),
  )
  {
    "X-LunaNexa-Identity-Issuer": issuer,
    "X-LunaNexa-Identity-Subject": subject,
    "X-LunaNexa-Identity-Issued-At": issued,
    "X-LunaNexa-Identity-Expires-At": expires,
    "X-LunaNexa-Identity-Nonce": nonce,
    "X-LunaNexa-Identity-Signature": "sha256:\{signature}",
  }
}

///|
fn signed_registration_headers(
  secret : String,
  issuer : String,
  subject : String,
  email : String,
  display_name : String,
  nonce : String,
  issued_unix_ms : Int64,
  expires_unix_ms : Int64,
) -> Map[String, String] {
  let issued = issued_unix_ms.to_string()
  let expires = expires_unix_ms.to_string()
  let canonical = "lunanexa.identity.registration.v1\n\{issuer}\n\{subject}\n\{email}\n\{display_name}\n\{issued}\n\{expires}\n\{nonce}"
  let signature = @crypto.bytes_to_hex_string(
    @crypto.hmac(
      @crypto.SHA256::new(),
      @utf8.encode(secret).exact_view(),
      @utf8.encode(canonical).exact_view(),
    ),
  )
  {
    "X-LunaNexa-Identity-Issuer": issuer,
    "X-LunaNexa-Identity-Subject": subject,
    "X-LunaNexa-Identity-Email": email,
    "X-LunaNexa-Identity-Display-Name": display_name,
    "X-LunaNexa-Identity-Issued-At": issued,
    "X-LunaNexa-Identity-Expires-At": expires,
    "X-LunaNexa-Identity-Nonce": nonce,
    "X-LunaNexa-Identity-Signature": "sha256:\{signature}",
  }
}

///|
priv struct TrialRegistrationResponse {
  account : @account.AccountView
  session : @account.IssuedBrowserSession
  trial : @account.TrialEntitlement?
}

///|
impl FromJson for TrialRegistrationResponse with fn from_json(value, path) {
  guard value is { "account": account, "session": session, "trial": trial, .. } else {
    raise JsonDecodeError((path, "expected registration response"))
  }
  {
    account: @json.from_json(account, path=path.add_key("account")),
    session: @json.from_json(session, path=path.add_key("session")),
    trial: if trial is Null {
      None
    } else {
      Some(@json.from_json(trial, path=path.add_key("trial")))
    },
  }
}

///|
async test "identity exchange requires trusted transport and stored roles" {
  let directory = @fs.tmpdir(prefix="lunanexa-account-http-")
  let assertion_secret = "identity-assertion-test-secret-more-than-32-bytes"
  let accounts = @account.AccountStore::open(
    "\{directory}/accounts.json",
    "browser-session-test-secret-more-than-32-bytes",
  )
  let now = @async.now()
  ignore(
    accounts.create({
      version: @account.contract_version,
      account_id: "account-enterprise",
      subject_ref: "subject-enterprise",
      identity_issuer: "https://identity.example/realms/lunanexa",
      identity_subject_sha256: @account.identity_subject_digest(
        "https://identity.example/realms/lunanexa", "provider-subject-enterprise",
      ),
      display_name: "Enterprise User",
      email: "enterprise@example.invalid",
      identity_receipt: "identity-proof:enterprise",
      roles: [EnterpriseUser],
      state: Active,
      created_unix_ms: now - 1L,
      updated_unix_ms: now - 1L,
    }),
  )
  let durable = @store.FileStore::open("\{directory}/state.json")
  durable.fence_controller(1L)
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
  ).with_account_store(accounts, assertion_secret)
  let assertion_headers = signed_identity_headers(
    assertion_secret,
    "https://identity.example/realms/lunanexa",
    "provider-subject-enterprise",
    "assertion-nonce-one",
    now,
    now + 30000L,
  )
  assert_true(
    service.trusted_identity_assertion(assertion_headers, now) is Some(_),
  )
  let overlong_assertion = signed_identity_headers(
    assertion_secret,
    "https://identity.example/realms/lunanexa",
    "provider-subject-enterprise",
    "assertion-nonce-overlong",
    now,
    now + 30001L,
  )
  assert_true(
    service.trusted_identity_assertion(overlong_assertion, now) is None,
  )
  // A valid signature is not enough: only the transport-proved gateway may
  // exchange it for a browser session.
  let untrusted = service.handle_with_transport(
    Post,
    "/v1/auth/session:exchange",
    assertion_headers,
    "{\"lifetime_ms\":\"60000\"}",
    false,
  )
  assert_eq(untrusted.status, 401)
  assert_true(
    service.trusted_identity_assertion(assertion_headers, @async.now())
    is Some(_),
  )
  let exchanged = service.handle_with_transport(
    Post,
    "/v1/auth/session:exchange",
    assertion_headers,
    "{\"lifetime_ms\":\"60000\"}",
    true,
  )
  assert_eq(exchanged.status, 201)
  let issued : @account.IssuedBrowserSession = @json.from_json(
    @json.parse(exchanged.body),
  )
  let session_headers = {
    "Authorization": "Bearer \{issued.secret}",
    // These values are attacker-controlled and must never grant authority.
    "X-LunaNexa-Roles": "PlatformOperator",
    "X-LunaNexa-Tenant": "attacker-tenant",
  }
  let self = service.handle_with_transport(
    Get,
    "/v1/auth/self",
    session_headers,
    "",
    false,
  )
  assert_eq(self.status, 200)
  assert_true(self.body.contains("EnterpriseUser"))
  let sessions = service.handle_with_transport(
    Get,
    "/v1/auth/sessions",
    session_headers,
    "",
    false,
  )
  assert_eq(sessions.status, 200)
  assert_false(sessions.body.contains("lnxs_"))
  assert_false(sessions.body.contains("sha256:"))
  let operator_list = service.handle_with_transport(
    Get,
    "/v1/accounts",
    session_headers,
    "",
    false,
  )
  assert_eq(operator_list.status, 401)
  let replay = service.handle_with_transport(
    Post,
    "/v1/auth/session:exchange",
    assertion_headers,
    "{\"lifetime_ms\":\"60000\"}",
    true,
  )
  assert_eq(replay.status, 409)
  let changed_timestamp_replay = signed_identity_headers(
    assertion_secret,
    "https://identity.example/realms/lunanexa",
    "provider-subject-enterprise",
    "assertion-nonce-one",
    now + 1L,
    now + 29999L,
  )
  let changed_timestamp_reply = service.handle_with_transport(
    Post,
    "/v1/auth/session:exchange",
    changed_timestamp_replay,
    "{\"lifetime_ms\":\"60000\"}",
    true,
  )
  assert_eq(changed_timestamp_reply.status, 409)
  let suspended = service.handle_with_transport(
    Post,
    "/v1/accounts/account-enterprise:suspend",
    { "Authorization": "Bearer operator-token" },
    "",
    false,
  )
  assert_eq(suspended.status, 200)
  let after_suspend = service.handle_with_transport(
    Get,
    "/v1/auth/self",
    session_headers,
    "",
    false,
  )
  assert_eq(after_suspend.status, 401)
  @fs.rmdir(directory, recursive=true)
}

///|
async test "operator invitation enables one-time OIDC self-registration" {
  let directory = @fs.tmpdir(prefix="lunanexa-account-registration-http-")
  let assertion_secret = "registration-assertion-secret-more-than-32-bytes"
  let accounts = @account.AccountStore::open(
    "\{directory}/accounts.json",
    "registration-session-secret-more-than-32-bytes",
  )
  let portal = @portal_store.FilePortalStore::open("\{directory}/portal.json")
  let durable = @store.FileStore::open("\{directory}/state.json")
  durable.fence_controller(1L)
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "http://127.0.0.1:1/v1/responses",
    "runtime-secret",
    "runtime-v1",
    "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    allow_http_loopback=true,
  )
  let service = ApiService::new(
      durable, runtime, "operator-token", "inference-token", "node-token", "test",
    )
    .with_account_store(accounts, assertion_secret)
    .with_portal_store(portal)
  let now = @async.now()
  let invitation_reply = service.handle(
    Post,
    "/v1/account-invitations",
    { "Authorization": "Bearer operator-token" },
    (
      {
        "invitation_id": "invitation-http-one",
        "email": "invited-http@example.invalid",
        "organization_id": "organization-http-one",
        "tenant_ref": "tenant-http-one",
        "project_id": "project-http-one",
        "expires_unix_ms": Json(now + 86400000L),
      } : Json).stringify(),
  )
  assert_eq(invitation_reply.status, 201)
  let issued : @account.IssuedAccountInvitation = @json.from_json(
    @json.parse(invitation_reply.body),
  )
  assert_false(
    @fs.read_file("\{directory}/accounts.json").text().contains(issued.secret),
  )
  let headers = signed_registration_headers(
    assertion_secret,
    "https://identity.example/realms/lunanexa",
    "provider-subject-registration",
    "invited-http@example.invalid",
    "Registered User",
    "registration-nonce-one",
    now,
    now + 30000L,
  )
  let registration_body = (
    { "invitation_secret": issued.secret, "lifetime_ms": Json(60000L) } : Json).stringify()
  assert_eq(
    service.handle_with_transport(
      Post,
      "/v1/auth/register",
      headers,
      registration_body,
      false,
    ).status,
    401,
  )
  let registered_reply = service.handle_with_transport(
    Post,
    "/v1/auth/register",
    headers,
    registration_body,
    true,
  )
  assert_eq(registered_reply.status, 201)
  let registered : @account.RegisteredAccount = @json.from_json(
    @json.parse(registered_reply.body),
  )
  assert_eq(registered.account.roles, [EnterpriseUser])
  let membership = portal.self_view(registered.account.subject_ref).membership
  assert_eq(membership.organization_id, "organization-http-one")
  assert_eq(membership.tenant_ref, "tenant-http-one")
  assert_eq(membership.roles, [Developer])
  assert_eq(
    service.handle(
      Get,
      "/v1/auth/self",
      { "Authorization": "Bearer \{registered.session.secret}" },
      "",
    ).status,
    200,
  )
  @fs.rmdir(directory, recursive=true)
}

///|
async test "signed phone contacts survive registration without trusting changed browser headers" {
  let directory = @fs.tmpdir(prefix="signed-phone-contact-")
  defer @fs.rmdir(directory, recursive=true)
  let secret = "signed-phone-contact-secret-more-than-32-bytes"
  let accounts = @account.AccountStore::open(
    directory + "/accounts.json",
    secret,
  )
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "http://127.0.0.1:1/v1/responses",
    "",
    "fixture",
    "sha256:" + "b".repeat(64),
    "sha256:" + "a".repeat(64),
    allow_http_loopback=true,
  )
  let service = ApiService::new(
    @store.FileStore::open(directory + "/state.json"),
    runtime,
    "operator",
    "inference",
    "node",
    "test",
  ).with_account_store(accounts, secret)
  let now = @async.now()
  let headers = signed_registration_headers(
    secret,
    "https://identity.example/realms/lunanexa",
    "phone-subject",
    "+8613912345678",
    "Phone user",
    "phone-nonce",
    now,
    now + 30000L,
  )
  assert_true(service.trusted_registration_assertion(headers, now) is Some(_))
  let changed = headers.copy()
  changed["X-LunaNexa-Identity-Email"] = "+8613912345679"
  assert_true(service.trusted_registration_assertion(changed, now) is None)
  assert_true(
    service.trusted_registration_assertion(headers, now + 30001L) is None,
  )
  let invalid = signed_registration_headers(
    secret,
    "https://identity.example/realms/lunanexa",
    "phone-subject",
    "+861391234567x",
    "Phone user",
    "phone-nonce",
    now,
    now + 30000L,
  )
  assert_true(service.trusted_registration_assertion(invalid, now) is None)
}

///|
async test "verified OIDC identity can register freely without machine authority" {
  let directory = @fs.tmpdir(prefix="lunanexa-open-registration-http-")
  let assertion_secret = "open-registration-assertion-secret-more-than-32-bytes"
  let accounts = @account.AccountStore::open(
    "\{directory}/accounts.json",
    "open-registration-session-secret-more-than-32-bytes",
  )
  let durable = @store.FileStore::open("\{directory}/state.json")
  durable.fence_controller(1L)
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "http://127.0.0.1:1/v1/responses",
    "runtime-secret",
    "runtime-v1",
    "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    allow_http_loopback=true,
  )
  let service = ApiService::new(
    durable, runtime, "operator-token", "inference-token", "node-token", "test",
  ).with_account_store(accounts, assertion_secret)
  let now = @async.now()
  let headers = signed_registration_headers(
    assertion_secret,
    "https://identity.example/realms/lunanexa",
    "provider-subject-open-registration",
    "open-registration@example.invalid",
    "Open Registration",
    "open-registration-nonce-one",
    now,
    now + 30000L,
  )
  let forged = headers.copy()
  forged["X-LunaNexa-Identity-Email"] = "attacker@example.invalid"
  assert_eq(
    service.handle_with_transport(
      Post,
      "/v1/auth/register",
      forged,
      "{\"lifetime_ms\":\"60000\"}",
      true,
    ).status,
    401,
  )
  let registered_reply = service.handle_with_transport(
    Post,
    "/v1/auth/register",
    headers,
    "{\"lifetime_ms\":\"60000\"}",
    true,
  )
  assert_eq(registered_reply.status, 201)
  let registered : @account.OpenRegisteredAccount = @json.from_json(
    @json.parse(registered_reply.body),
  )
  assert_eq(registered.account.roles, [EnterpriseUser])
  assert_eq(registered.account.email, "open-registration@example.invalid")
  let session_headers = {
    "Authorization": "Bearer \{registered.session.secret}",
  }
  assert_eq(
    service.handle(Get, "/v1/auth/self", session_headers, "").status,
    200,
  )
  // Registration never converts the browser session into operator or machine
  // authority. Those capabilities remain behind separate durable grants.
  assert_eq(
    service.handle(Get, "/v1/accounts", session_headers, "").status,
    401,
  )
  assert_eq(
    service.handle(Get, "/v1/portal/self", session_headers, "").status,
    503,
  )
  @fs.rmdir(directory, recursive=true)
}

///|
async test "loopback identity listener admits signed registration and nothing else" {
  let directory = @fs.tmpdir(prefix="lunanexa-identity-listener-")
  let assertion_secret = "identity-listener-assertion-secret-more-than-32-bytes"
  let accounts = @account.AccountStore::open(
    "\{directory}/accounts.json",
    "identity-listener-session-secret-more-than-32-bytes",
  )
  let durable = @store.FileStore::open("\{directory}/state.json")
  durable.fence_controller(1L)
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "http://127.0.0.1:1/v1/responses",
    "runtime-secret",
    "runtime-v1",
    "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    allow_http_loopback=true,
  )
  let service = ApiService::new(
    durable, runtime, "operator-token", "inference-token", "node-token", "test",
  ).with_account_store(accounts, assertion_secret)
  let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  @async.with_task_group <| group => {
    group.spawn_bg(no_wait=true, allow_failure=true) <| () => {
      service.serve_identity_on(server)
    }
    let now = @async.now()
    let (registered, _) = @http.post(
      "http://\{server.addr}/v1/auth/register",
      "{\"lifetime_ms\":\"60000\"}",
      headers=Map(
        signed_registration_headers(
          assertion_secret,
          "https://identity.example/realms/lunanexa",
          "provider-subject-listener",
          "listener@example.invalid",
          "Listener User",
          "listener-registration-nonce",
          now,
          now + 30000L,
        )
        .iter()
        .map(entry => (@http.CaseInsensitiveString(entry.0), entry.1))
        .to_array(),
      ),
    )
    assert_eq(registered.code, 201)
    let (blocked, _) = @http.get("http://\{server.addr}/health")
    assert_eq(blocked.code, 404)
    server.close()
  }
  @fs.rmdir(directory, recursive=true)
}

///|
async test "free registration provisions one bounded shared-inference trial" {
  let directory = @fs.tmpdir(prefix="lunanexa-registration-trial-http-")
  let assertion_secret = "trial-registration-assertion-secret-more-than-32-bytes"
  let accounts = @account.AccountStore::open(
    "\{directory}/accounts.json",
    "trial-registration-session-secret-more-than-32-bytes",
  )
  let portal = @portal_store.FilePortalStore::open("\{directory}/portal.json")
  let workspace = @directory.FileWorkspaceDirectory::open(
    "\{directory}/workspace.json",
  )
  let access = @access.AccessStore::open(
    "\{directory}/access.json",
    "trial-registration-api-key-secret-more-than-32-bytes",
  )
  let notices = @notification_store.NotificationStore::open(
    "\{directory}/notifications.json",
  )
  let durable = @store.FileStore::open("\{directory}/state.json")
  durable.fence_controller(1L)
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "http://127.0.0.1:1/v1/responses",
    "runtime-secret",
    "runtime-v1",
    "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    allow_http_loopback=true,
  )
  let service = ApiService::new(
      durable, runtime, "operator-token", "inference-token", "node-token", "test",
    )
    .with_account_store(accounts, assertion_secret)
    .with_portal_store(portal)
    .with_workspace_directory(workspace, true)
    .with_access_store(access)
    .with_notification_store(notices)
    .with_open_registration_trial(86400000L, 100L, ["text.qwen"])
    .with_private_cloud_workspace_access(true)
  let now = @async.now()
  let response = service.handle_with_transport(
    Post,
    "/v1/auth/register",
    signed_registration_headers(
      assertion_secret,
      "https://identity.example",
      "trial-provider-subject",
      "trial-user@example.invalid",
      "Trial User",
      "trial-registration-nonce",
      now,
      now + 30000L,
    ),
    "{\"lifetime_ms\":\"60000\"}",
    true,
  )
  assert_eq(response.status, 201)
  let registered : TrialRegistrationResponse = @json.from_json(
    @json.parse(response.body),
  )
  guard registered.trial is Some(trial) else { fail("trial missing") }
  assert_eq(registered.account.roles, [EnterpriseUser])
  assert_eq(trial.maximum_requests, 100L)
  assert_eq(trial.allowed_models, ["text.qwen"])
  assert_eq(
    service.handle(Get, "/v1/accounts/trial-summary", Map([]), "").status,
    401,
  )
  let summary = service.handle(
    Get,
    "/v1/accounts/trial-summary",
    { "Authorization": "Bearer operator-token" },
    "",
  )
  assert_eq(summary.status, 200)
  assert_true(
    @json.parse(summary.body)
    is {
      "registered_trials": Number(1, ..),
      "active_trials": Number(1, ..),
      "converted_trials": Number(0, ..),
      ..
    },
  )
  assert_false(summary.body.contains("trial-user@example.invalid"))
  ignore(service.reconcile_notifications(trial.expires_unix_ms - 3600001L))
  assert_eq(
    notices
    .records_for_subject(trial.tenant_ref, registered.account.subject_ref, now)
    .length(),
    0,
  )
  ignore(service.reconcile_notifications(trial.expires_unix_ms - 3600000L))
  ignore(service.reconcile_notifications(trial.expires_unix_ms - 1L))
  assert_eq(
    notices
    .records_for_subject(trial.tenant_ref, registered.account.subject_ref, now)
    .filter(record => record.event.code == "TrialExpiring")
    .length(),
    1,
  )
  let session_headers = {
    "Authorization": "Bearer \{registered.session.secret}",
  }
  let workspace_reply = service.handle(
    Get,
    "/v1/workspace/self",
    session_headers,
    "",
  )
  assert_true(
    @json.parse(workspace_reply.body)
    is { "allowed_models": [String("text.qwen")], .. },
  )
  assert_eq(
    service.handle(Post, "/v1/portal/self/trial/workloads", Map([]), "{}").status,
    403,
  )
  assert_eq(
    service.handle(
      Post,
      "/v1/portal/self/trial/workloads",
      session_headers,
      "{}",
    ).status,
    403,
  )
  let trial_request : @contracts.WorkloadEnvelope = {
    version: @contracts.contract_version,
    idempotency_key: "trial-session-request",
    workload_id: "trial-session-workload",
    tenant_ref: trial.tenant_ref,
    credential_scope: "workspace-inference",
    capability: TextGenerate,
    model_selector: "text.qwen",
    payload: { "prompt": "test only" },
    data_policy: {
      classification: Confidential,
      retention: Ephemeral,
      allow_cache: false,
      allow_training_reuse: false,
    },
    deadline_unix_ms: now + 30000L,
    priority: Interactive,
    latency_class: Realtime,
    resource_ceiling: {
      max_input_units: 128,
      max_output_units: 16,
      max_runtime_ms: 2000L,
      max_accelerator_memory_mib: 1024,
    },
    stream: false,
    output_format: "text",
    trace_token: "trial-session-trace",
  }
  assert_eq(
    service.handle(
      Post,
      "/v1/portal/self/trial/workloads",
      session_headers,
      { ..trial_request, tenant_ref: "another-tenant", }.to_json().stringify(),
    ).status,
    403,
  )
  let invocation = service.handle(
    Post,
    "/v1/portal/self/trial/workloads",
    session_headers,
    trial_request.to_json().stringify(),
  )
  assert_true(invocation.status != 401 && invocation.status != 403)
  assert_eq(
    accounts.trial_for_account(registered.account.account_id).unwrap().consumed_requests,
    Some(1L),
  )
  assert_eq(
    accounts.trial_for_account(registered.account.account_id).unwrap().api_key_id,
    None,
  )
  assert_eq(
    service.handle(Get, "/v1/auth/trial", session_headers, "").status,
    200,
  )
  let workspace_state = workspace.snapshot(now + 1L)
  assert_eq(workspace_state.leases.length(), 1)
  assert_eq(workspace_state.leases[0].state, Active)
  assert_eq(workspace_state.leases[0].limits.max_active_sessions, 1)
  let key_body = (
    {
      "key_id": "trial-api-key",
      "lifetime_days": 1,
      "project_id": trial.project_id,
      "display_name": "Trial key",
      "scopes": ["ModelList", "Inference"],
      "allowed_models": ["text.qwen"],
      "expires_unix_ms": Json(trial.expires_unix_ms),
      "maximum_requests": Json(100L),
    } : Json).stringify()
  let key_reply = service.handle(
    Post,
    "/v1/portal/self/api-keys",
    session_headers,
    key_body,
  )
  assert_eq(key_reply.status, 201)
  assert_eq(
    accounts.trial_for_account(registered.account.account_id).unwrap().api_key_id,
    Some("trial-api-key"),
  )
  assert_true(
    @json.parse(key_reply.body)
    is { "api_base_url": Null, "allowed_models": [String("text.qwen")], .. },
  )
  let issued : @access.IssuedApiKeyView = @json.from_json(
    @json.parse(key_reply.body),
  )
  assert_true(
    service.api_key_check(
      { "Authorization": "Bearer \{issued.secret}" },
      Inference,
      Some(trial.tenant_ref),
      Some("text.qwen"),
      true,
    )
    is KeyAuthorized(_),
  )
  assert_eq(
    accounts.trial_for_account(registered.account.account_id).unwrap().consumed_requests,
    Some(2L),
  )
  // Seed an explicitly synthetic completed response for the already-owned
  // reservation, then exercise canonical replay without runtime invocation.
  service.cache_result(idempotency_scope(trial_request), {
    version: @contracts.contract_version,
    workload_id: trial_request.workload_id,
    state: Succeeded,
    output: Some({ "output_text": "test-only replay" }),
    error: None,
    usage: {
      input_units: 1,
      output_units: 1,
      accelerator_ms: 0L,
      queue_ms: 0L,
    },
    artifact_digest: "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    runtime_version: "test-only",
    execution_node_id: None,
    timing: {
      accepted_unix_ms: now,
      started_unix_ms: now,
      first_output_unix_ms: now,
      completed_unix_ms: now,
    },
    retryable: false,
    audit_receipt: "test-only-trial-replay",
  })
  let replay_headers = {
    "Authorization": "Bearer \{issued.secret}",
    "X-LunaNexa-Subject": registered.account.subject_ref,
  }
  assert_eq(
    service.handle(
      Post,
      "/v1/workloads",
      replay_headers,
      trial_request.to_json().stringify(),
    ).status,
    200,
  )
  assert_eq(
    accounts.trial_for_account(registered.account.account_id).unwrap().consumed_requests,
    Some(2L),
  )
  assert_eq(
    access.views_for_subject(trial.tenant_ref, registered.account.subject_ref)[0].consumed_requests,
    1L,
  )
  assert_eq(
    service.handle(
      Get,
      "/v1/models",
      { "Authorization": "Bearer \{issued.secret}" },
      "",
    ).status,
    200,
  )
  let second_body = key_body.replace(
    old="trial-api-key",
    new="trial-api-key-two",
  )
  assert_eq(
    service.handle(
      Post,
      "/v1/portal/self/api-keys",
      session_headers,
      second_body,
    ).status,
    409,
  )
  // Shared trial access is represented only by a topology-free workspace
  // lease; no exclusive machine store or credential handoff is installed.
  assert_eq(
    service.handle(Get, "/v1/machine-access/self", session_headers, "").status,
    503,
  )
  let invitation_reply = service.handle(
    Post,
    "/v1/account-invitations",
    { "Authorization": "Bearer operator-token" },
    (
      {
        "invitation_id": "trial-upgrade-invitation",
        "email": "trial-user@example.invalid",
        "organization_id": "enterprise-org",
        "tenant_ref": "enterprise-tenant",
        "project_id": "enterprise-project",
        "expires_unix_ms": Json(now + 86400000L),
      } : Json).stringify(),
  )
  assert_eq(invitation_reply.status, 201)
  let invitation : @account.IssuedAccountInvitation = @json.from_json(
    @json.parse(invitation_reply.body),
  )
  let upgraded = service.handle_with_transport(
    Post,
    "/v1/auth/register",
    signed_registration_headers(
      assertion_secret,
      "https://identity.example",
      "trial-provider-subject",
      "trial-user@example.invalid",
      "Trial User",
      "trial-upgrade-nonce",
      now + 1L,
      now + 30000L,
    ),
    (
      { "invitation_secret": invitation.secret, "lifetime_ms": Json(60000L) } :
      Json).stringify(),
    true,
  )
  assert_eq(upgraded.status, 201)
  let converted_summary = service.handle(
    Get,
    "/v1/accounts/trial-summary",
    { "Authorization": "Bearer operator-token" },
    "",
  )
  assert_true(
    @json.parse(converted_summary.body)
    is { "converted_trials": Number(1, ..), "active_trials": Number(0, ..), .. },
  )
  assert_eq(
    portal.self_view(registered.account.subject_ref).membership.organization_id,
    "enterprise-org",
  )
  assert_true(
    accounts.trial_for_account(registered.account.account_id).unwrap().revoked_unix_ms
    is Some(_),
  )
  assert_eq(workspace.snapshot(now + 2L).leases[0].state, Revoked)
  assert_eq(
    service.handle(
      Get,
      "/v1/models",
      { "Authorization": "Bearer \{issued.secret}" },
      "",
    ).status,
    401,
  )
  @fs.rmdir(directory, recursive=true)
}

///|
async test "bootstrap operator token retires after durable operator creation" {
  let directory = @fs.tmpdir(prefix="lunanexa-bootstrap-retirement-")
  let assertion_secret = "bootstrap-assertion-secret-more-than-32-bytes"
  let accounts = @account.AccountStore::open(
    "\{directory}/accounts.json",
    "bootstrap-session-secret-more-than-32-bytes",
  )
  let now = @async.now()
  ignore(
    accounts.create({
      version: @account.contract_version,
      account_id: "account-platform-operator",
      subject_ref: "subject-platform-operator",
      identity_issuer: "https://identity.example/realms/lunanexa",
      identity_subject_sha256: @account.identity_subject_digest(
        "https://identity.example/realms/lunanexa", "provider-platform-operator",
      ),
      display_name: "Platform Operator",
      email: "operator@example.invalid",
      identity_receipt: "identity-proof:platform-operator",
      roles: [PlatformOperator],
      state: Active,
      created_unix_ms: now,
      updated_unix_ms: now,
    }),
  )
  let session = accounts.issue_session(
    "https://identity.example/realms/lunanexa",
    "provider-platform-operator",
    "bootstrap-session-assertion",
    60000L,
    now + 1L,
  )
  let durable = @store.FileStore::open("\{directory}/state.json")
  durable.fence_controller(1L)
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "http://127.0.0.1:1/v1/responses",
    "runtime-secret",
    "runtime-v1",
    "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    allow_http_loopback=true,
  )
  let service = ApiService::new(
      durable, runtime, "operator-token", "inference-token", "node-token", "test",
    )
    .with_account_store(accounts, assertion_secret)
    .with_retired_bootstrap_operator_token(true)
  assert_eq(
    service.handle(
      Get,
      "/v1/accounts",
      { "Authorization": "Bearer operator-token" },
      "",
    ).status,
    401,
  )
  assert_eq(
    service.handle(
      Get,
      "/v1/accounts",
      { "Authorization": "Bearer \{session.secret}" },
      "",
    ).status,
    200,
  )
  @fs.rmdir(directory, recursive=true)
}

///|
async test "operator account creation returns only the safe public view" {
  let directory = @fs.tmpdir(prefix="lunanexa-account-create-http-")
  let accounts = @account.AccountStore::open(
    "\{directory}/accounts.json",
    "browser-session-create-secret-more-than-32-bytes",
  )
  let access = @access.AccessStore::open(
    "\{directory}/access.json",
    "personal-api-key-test-secret-more-than-32-bytes",
  )
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "http://127.0.0.1:1/v1/responses",
    "runtime-secret",
    "runtime-v1",
    "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    allow_http_loopback=true,
  )
  let durable = @store.FileStore::open("\{directory}/state.json")
  let service = ApiService::new(
      durable, runtime, "operator-token", "inference-token", "node-token", "0.1.0",
    )
    .with_account_store(
      accounts, "identity-assertion-create-secret-more-than-32-bytes",
    )
    .with_access_store(access)
  let created = service.handle(
    Post,
    "/v1/accounts",
    { "Authorization": "Bearer operator-token" },
    "{\"account_id\":\"account-created\",\"subject_ref\":\"subject-created\",\"identity_issuer\":\"https://identity.example\",\"identity_subject\":\"raw-provider-subject\",\"display_name\":\"Created User\",\"email\":\"created@example.invalid\",\"identity_receipt\":\"identity-proof:created\",\"roles\":[\"AuditReader\"],\"state\":\"Active\"}",
  )
  assert_eq(created.status, 201)
  assert_true(created.body.contains("account-created"))
  assert_false(created.body.contains("raw-provider-subject"))
  assert_false(created.body.contains("identity_subject_sha256"))
  let account_path = "/v1/accounts/account-created"
  let account_view_path = account_path + "/view"
  let administrator = { "Authorization": "Bearer operator-token" }
  let read = service.handle(Get, account_view_path, administrator, "")
  assert_eq(read.status, 200)
  assert_eq(read.body, created.body)
  assert_eq(
    service.handle(Get, "/v1/accounts/account-missing/view", administrator, "").status,
    404,
  )
  let named = service.handle(
    Post,
    "/v1/accounts",
    administrator,
    "{\"account_id\":\"trial-summary\",\"subject_ref\":\"named-subject\",\"identity_issuer\":\"https://identity.example\",\"identity_subject\":\"named-provider-subject\",\"display_name\":\"Reserved label\",\"email\":\"named@example.invalid\",\"identity_receipt\":\"identity-proof:named\",\"roles\":[\"AuditReader\"],\"state\":\"Active\"}",
  )
  assert_eq(named.status, 201)
  assert_eq(
    service.handle(Get, "/v1/accounts/trial-summary/view", administrator, "").body,
    named.body,
  )
  assert_false(
    @fs.read_file("\{directory}/accounts.json")
    .text()
    .contains("raw-provider-subject"),
  )
  let audit_session = accounts.issue_session(
    "https://identity.example",
    "raw-provider-subject",
    "created-account-audit-session",
    60000L,
    @async.now(),
  )
  let audit_headers = { "Authorization": "Bearer \{audit_session.secret}" }
  assert_eq(service.handle(Get, "/v1/audit", audit_headers, "").status, 200)
  assert_eq(service.handle(Get, "/v1/accounts", audit_headers, "").status, 401)
  assert_eq(
    service.handle(Get, account_view_path, audit_headers, "").status,
    401,
  )
  let promoted = service.handle(
    Post,
    "/v1/accounts/account-created:set-roles",
    { "Authorization": "Bearer operator-token" },
    "{\"roles\":[\"PlatformOperator\"]}",
  )
  assert_eq(promoted.status, 200)
  // A role change revokes existing sessions, even when it increases authority.
  assert_eq(service.handle(Get, "/v1/audit", audit_headers, "").status, 401)
  let operator_session = accounts.issue_session(
    "https://identity.example",
    "raw-provider-subject",
    "created-account-operator-session",
    60000L,
    @async.now(),
  )
  let operator_headers = {
    "Authorization": "Bearer \{operator_session.secret}",
  }
  assert_eq(
    service.handle(Get, "/v1/accounts", operator_headers, "").status,
    200,
  )
  assert_eq(service.handle(Get, "/v1/audit", operator_headers, "").status, 200)
  let attribution_key = access.issue(
    {
      key_id: "key-operator-attribution",
      tenant_ref: "tenant-created",
      subject_ref: "subject-created",
      organization_id: "organization-created",
      project_id: "project-created",
      display_name: "Operator attribution proof",
      scopes: [Inference],
      allowed_models: [],
      expires_unix_ms: @async.now() + 60000L,
      maximum_requests: 10L,
    },
    @async.now(),
  )
  let attributed_revoke = service.handle(
    Post,
    "/v1/access/api-keys/key-operator-attribution:revoke",
    operator_headers,
    "",
  )
  assert_eq(attributed_revoke.status, 200)
  assert_true(
    durable
    .audit_events()
    .iter()
    .any(event => {
      event.actor == "subject-created" &&
      event.action == "operator.http.post" &&
      event.target == "/v1/access/api-keys/key-operator-attribution:revoke"
    }),
  )
  try
    access.authorize(
      attribution_key.secret,
      Inference,
      tenant_ref="tenant-created",
      @async.now(),
      false,
    )
  catch {
    @access.AccessError::Unauthorized => ()
    _ => fail("unexpected attributed API-key revocation error")
  } noraise {
    _ => fail("attributed operator revoke left the API key active")
  }
  let key_intent : @access.ApiKeyIssueIntent = {
    key_id: "key-created-account",
    tenant_ref: "tenant-created",
    subject_ref: "subject-created",
    organization_id: "organization-created",
    project_id: "project-created",
    display_name: "Created account key",
    scopes: [Inference],
    allowed_models: [],
    expires_unix_ms: @async.now() + 60000L,
    maximum_requests: 10L,
  }
  let issued_key = access.issue(key_intent, @async.now())
  let original = @json.parse(created.body)
  let stale_state : Json = { "expected_account": original }
  let stale_roles : Json = {
    "roles": ["AuditReader"],
    "expected_account": original,
  }
  for
    (action, command) in [
      (":suspend", stale_state),
      (":set-roles", stale_roles),
    ] {
    let stale = service.handle(
      Post,
      account_path + action,
      administrator,
      command.stringify(),
    )
    assert_eq(stale.status, 409)
    assert_true(stale.body.contains("AccountChanged"))
  }
  assert_eq(
    service.handle(Get, account_view_path, operator_headers, "").body,
    promoted.body,
  )
  let malformed = service.handle(
    Post,
    account_path + ":suspend",
    administrator,
    "{\"expected_account\":{}}",
  )
  assert_eq(malformed.status, 400)
  let invalid_roles = service.handle(
    Post,
    "/v1/accounts/account-created:set-roles",
    { "Authorization": "Bearer operator-token" },
    "{\"roles\":[\"AuditReader\",\"AuditReader\"]}",
  )
  assert_eq(invalid_roles.status, 400)
  ignore(
    access.authorize(
      issued_key.secret,
      Inference,
      tenant_ref="tenant-created",
      @async.now(),
      false,
    ),
  )
  let current : Json = { "expected_account": @json.parse(promoted.body) }
  let revoke_staging_path = "\{directory}/access.json.next"
  @fs.mkdir(revoke_staging_path)
  let unavailable = service.handle(
    Post,
    account_path + ":suspend",
    administrator,
    current.stringify(),
  )
  assert_eq(unavailable.status, 500)
  assert_true(unavailable.body.contains("AccountCredentialRevocationFailed"))
  assert_eq(
    service.handle(Get, account_view_path, operator_headers, "").body,
    promoted.body,
  )
  @fs.rmdir(revoke_staging_path)
  let suspended = service.handle(
    Post,
    account_path + ":suspend",
    administrator,
    current.stringify(),
  )
  assert_eq(suspended.status, 200)
  try
    access.authorize(
      issued_key.secret,
      Inference,
      tenant_ref="tenant-created",
      @async.now(),
      false,
    )
  catch {
    @access.AccessError::Unauthorized => ()
    _ => fail("unexpected suspended-account key error")
  } noraise {
    _ => fail("suspending an account did not revoke its personal API key")
  }
  // A legacy credential record can coexist with an already suspended account.
  // Rejecting another suspend must leave that separate store untouched.
  let legacy = access.issue(
    { ..key_intent, key_id: "key-created-legacy", },
    @async.now(),
  )
  let duplicate = service.handle(
    Post,
    account_path + ":suspend",
    administrator,
    "",
  )
  assert_eq(duplicate.status, 409)
  assert_true(duplicate.body.contains("InvalidTransition"))
  let intact = access
    .views()
    .iter()
    .find_first(key => key.key_id == legacy.credential.key_id)
    .unwrap()
  assert_true(intact.revoked_unix_ms is None)
  @fs.rmdir(directory, recursive=true)
}

///|
test "trial budget projection follows policy in both optional wire encodings" {
  let plain : Json = { "trial_id": "current", "consumed_requests": 15 }
  assert_true(
    trial_budget_projection(plain, 65536, 16384)
    is {
      "trial_id": "current",
      "consumed_requests": 15,
      "max_input_bytes": 65536,
      "max_output_tokens": 16384,
      ..
    },
  )
  let legacy : Json = [{ "trial_id": "legacy" }]
  assert_true(
    trial_budget_projection(legacy, 32768, 8192)
    is [
      {
        "trial_id": "legacy",
        "max_input_bytes": 32768,
        "max_output_tokens": 8192,
        ..
      },
    ],
  )
  let absent : Json = @json.parse("null")
  assert_eq(trial_budget_projection(absent, 65536, 16384), absent)
  let empty = Json::array([])
  assert_eq(trial_budget_projection(empty, 65536, 16384), empty)
}
