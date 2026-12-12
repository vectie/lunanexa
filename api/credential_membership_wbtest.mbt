///|
async fn credential_membership_sign_in(
  service : ApiService,
  assertion_key : String,
  nonce : String,
) -> @account.IssuedBrowserSession {
  let now = @async.now()
  let reply = service.handle_with_transport(
    Post,
    "/v1/auth/session:exchange",
    signed_identity_headers(
      assertion_key,
      "https://identity.example/realms/credential-membership",
      "credential-membership-provider-user",
      nonce,
      now,
      now + 30000L,
    ),
    "{\"lifetime_ms\":\"600000\"}",
    true,
  )
  assert_eq(reply.status, 201, msg=reply.body)
  @json.from_json(@json.parse(reply.body))
}

///|
fn assert_membership_credential_redacted(reply : HttpReply) -> Unit raise {
  for
    field in [
      "membership_id", "secret_sha256", "credential-membership-a-original", "credential-membership-a-rejoined",
      "credential-membership-b",
    ] {
    assert_false(
      reply.body.contains(field),
      msg="credential response exposed \{field}",
    )
  }
}

///|
async fn issue_membership_fixture_key(
  service : ApiService,
  headers : Map[String, String],
  key_id : String,
  project_id : String,
  spoofed_membership_id? : String,
) -> @access.IssuedApiKeyView {
  let intent : Json = {
    "key_id": key_id,
    "project_id": project_id,
    "display_name": key_id,
    "scopes": ["ModelList", "Inference"],
    "allowed_models": ["qwen.default"],
    "lifetime_days": 1,
    "expires_unix_ms": Json(@async.now() + 60000L),
    "maximum_requests": Json(8L),
  }
  if spoofed_membership_id is Some(id) && intent is Object(fields) {
    fields["membership_id"] = Json(id)
  }
  let reply = service.handle(
    Post,
    "/v1/portal/self/api-keys",
    headers,
    intent.stringify(),
  )
  assert_eq(reply.status, 201, msg=reply.body)
  assert_membership_credential_redacted(reply)
  @json.from_json(@json.parse(reply.body))
}

///|
async fn assert_membership_key_list(
  service : ApiService,
  headers : Map[String, String],
  expected_ids : Array[String],
) -> Unit {
  let listed = service.handle(Get, "/v1/portal/self/api-keys", headers, "")
  assert_eq(listed.status, 200, msg=listed.body)
  assert_membership_credential_redacted(listed)
  assert_false(listed.body.contains("\"secret\""))
  let keys : Array[@access.ApiCredentialView] = @json.from_json(
    @json.parse(listed.body),
  )
  let ids = keys.map(key => key.key_id)
  ids.sort()
  expected_ids.sort()
  assert_eq(ids, expected_ids)
}

///|
async test "enterprise API keys stay with their issuing membership through revocation and rejoin" {
  let directory = @fs.tmpdir(prefix="lunanexa-credential-membership-")
  defer @fs.rmdir(directory, recursive=true)
  let adapter = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  defer adapter.close()
  @async.with_task_group <| group => {
    let runtime_calls = [0]
    group.spawn_bg(no_wait=true, allow_failure=true) <| () => {
      adapter.run_forever(allow_failure=true) <| ((request, payload, connection) => {
        let body = match request.path {
          "/v1/models" =>
            "{\"data\":[{\"id\":\"served-test\",\"max_model_len\":65536}]}"
          "/v1/chat/completions" => {
            ignore(payload.read_all())
            runtime_calls[0] += 1
            "{\"choices\":[{\"message\":{\"content\":\"membership fixture reply\"}}],\"usage\":{\"prompt_tokens\":8,\"completion_tokens\":4}}"
          }
          _ => "{}"
        }
        connection.send_response(200, "OK", extra_headers={
          "Content-Type": "application/json",
        })
        connection.write_string(body)
        connection.end_response()
      })
    }
    let now = @async.now()
    let issuer = "https://identity.example/realms/credential-membership"
    let provider_user = "credential-membership-provider-user"
    let assertion_key = "credential-membership-fixture-identity-signing"
    let subject = "credential-member-subject"
    let tenant = "credential-shared-tenant"
    let org_a = "credential-company-a"
    let org_b = "credential-company-b"
    let project_a = "credential-project-a"
    let project_b = "credential-project-b"
    let account_id = "credential-member-account"
    let accounts = @account.AccountStore::open(
      directory + "/accounts.json",
      "credential-membership-fixture-account-signing",
    )
    ignore(
      accounts.create({
        version: @account.contract_version,
        account_id,
        subject_ref: subject,
        identity_issuer: issuer,
        identity_subject_sha256: @account.identity_subject_digest(
          issuer, provider_user,
        ),
        display_name: "Credential member",
        email: "credential-member@example.invalid",
        identity_receipt: "fixture:credential-member",
        roles: [EnterpriseUser],
        state: Active,
        created_unix_ms: now,
        updated_unix_ms: now,
      }),
    )
    let portal = @portal_store.FilePortalStore::open(directory + "/portal.json")
    let access = @access.AccessStore::open(
      directory + "/access.json",
      "credential-membership-fixture-access-signing",
    )
    let documents = @contractdoc_store.ContractDocumentStore::open(
      directory + "/contracts.json",
    )
    for organization in [org_a, org_b] {
      ignore(
        documents.create_packet(
          {
            ..@contractdoc.new_packet(
              @contractdoc.youthpolicy_remote_lease_manifest(),
              organization + "-lease",
              organization + "-contract-intent",
              tenant,
              organization,
              subject,
              organization + "-order",
              None,
              [MasterLease],
              now,
            ),
            state: Effective,
          },
          subject,
        ),
      )
    }
    let durable = @store.FileStore::open(directory + "/state.json")
    durable.fence_controller(1L)
    let registry = @registry.FileRegistry::open(directory + "/registry.json")
    seed_access_package_model(registry)
    let artifact = "sha256:" + "a".repeat(64)
    let image = "sha256:" + "b".repeat(64)
    let runtime = @runtimes.OpenAiTextRuntime::new(
      "https://runtime.invalid/v1/responses", "", "runtime-v1", image, artifact,
    )
    let service = ApiService::with_registry(
        durable, registry, runtime, "operator-token", "inference-token", "node-token",
        "0.2.0",
      )
      .with_account_store(accounts, assertion_key)
      .with_portal_store(portal)
      .with_access_store(access)
      .with_contract_document_store(documents)
      .with_external_text_route(
        "qwen.default",
        tenant,
        "credential-fixture-node",
        "http://\{adapter.addr}",
        "served-test",
        "runtime-v1",
        image,
        artifact,
        text_chat_completions=true,
      )
    let operator = { "Authorization": "Bearer operator-token" }
    let membership_path = "/v1/portal/operator/memberships"
    let original : @portal.EnterpriseMembership = {
      membership_id: "credential-membership-a-original",
      tenant_ref: tenant,
      organization_id: org_a,
      subject_ref: subject,
      roles: [Developer],
      active: true,
      created_unix_ms: now,
    }
    let other = {
      ..original,
      membership_id: "credential-membership-b",
      organization_id: org_b,
    }
    for membership in [original, other] {
      let granted = service.handle(
        Post,
        membership_path,
        operator,
        membership.to_json().stringify(),
      )
      assert_eq(granted.status, 201, msg=granted.body)
    }
    let session = credential_membership_sign_in(
      service, assertion_key, "credential-before",
    )
    let browser_a = {
      "Authorization": "Bearer " + session.secret,
      "X-LunaNexa-Organization": org_a,
    }
    let browser_b = {
      "Authorization": "Bearer " + session.secret,
      "X-LunaNexa-Organization": org_b,
    }
    let first = issue_membership_fixture_key(
      service, browser_a, "lineage-key-a", project_a,
    )
    let second = issue_membership_fixture_key(
      service, browser_b, "lineage-key-b", project_b,
    )
    assert_eq(
      access.credential(first.credential.key_id).unwrap().membership_id,
      Some(original.membership_id),
    )
    assert_eq(
      access.credential(second.credential.key_id).unwrap().membership_id,
      Some(other.membership_id),
    )
    let legacy_intent : @access.ApiKeyIssueIntent = {
      key_id: "lineage-key-legacy",
      tenant_ref: tenant,
      subject_ref: subject,
      organization_id: org_a,
      project_id: project_a,
      display_name: "Legacy credential",
      scopes: [ModelList, Inference],
      allowed_models: ["qwen.default"],
      expires_unix_ms: now + 3600000L,
      maximum_requests: 8L,
    }
    let legacy = access.issue(legacy_intent, now)
    assert_eq(legacy.credential.membership_id, None)
    let first_id = first.credential.key_id
    let second_id = second.credential.key_id
    let legacy_id = legacy.credential.key_id
    let keys = "/v1/portal/self/api-keys/"
    assert_membership_key_list(service, browser_a, [first_id, legacy_id])
    assert_membership_key_list(service, browser_b, [second_id])
    for
      (headers, id, secret) in [
        (browser_a, first_id, first.secret),
        (browser_a, legacy_id, legacy.secret),
        (browser_b, second_id, second.secret),
      ] {
      let revealed = service.handle(Post, keys + id + ":secret", headers, "{}")
      assert_eq(revealed.status, 200)
      assert_eq(
        @json.parse(revealed.body),
        ({ "key_id": id, "secret": secret } : Json),
      )
    }
    for (headers, foreign_id) in [(browser_a, second_id), (browser_b, first_id)] {
      for operation in [":secret", ":revoke"] {
        let denied = service.handle(
          Post,
          keys + foreign_id + operation,
          headers,
          "{}",
        )
        assert_eq(denied.status, 404, msg=denied.body)
        assert_membership_credential_redacted(denied)
        assert_false(denied.body.contains("lnx_"))
      }
    }
    let request : Json = {
      "model": "qwen.default",
      "messages": [{ "role": "user", "content": "membership test" }],
      "max_tokens": 16,
    }
    for secret in [first.secret, legacy.secret, second.secret] {
      let reply = service.handle(
        Post,
        "/v1/chat/completions",
        { "Authorization": "Bearer " + secret },
        request.stringify(),
      )
      assert_eq(reply.status, 200, msg=reply.body)
      assert_true(reply.body.contains("membership fixture reply"))
    }
    assert_eq(runtime_calls[0], 3)

    let b_before_revocation = access.credential(second_id).unwrap()
    let access_locked = @async.Semaphore(1, initial_value=0)
    let release_access = @async.Semaphore(1, initial_value=0)
    let blocker = group.spawn(() => {
      access.issue(
        {
          ..legacy_intent,
          key_id: "lineage-fixture-lock",
          organization_id: "lineage-fixture-unrelated-company",
        },
        @async.now(),
        reserve_binding=() => {
          access_locked.release()
          release_access.acquire()
        },
      )
    })
    @async.with_timeout(3000, () => access_locked.acquire())
    let interrupted_intent = {
      ..legacy_intent,
      key_id: "lineage-key-interrupted",
    }
    let interrupted_issue = group.spawn(() => {
      // The trusted in-process subject avoids a browser session checkpoint.
      // Its uncontended entitlement reads finish before it waits on access.
      service.handle(
        Post,
        "/v1/portal/self/api-keys",
        {
          "Authorization": "Bearer inference-token",
          "X-LunaNexa-Subject": subject,
          "X-LunaNexa-Organization": org_a,
        },
        interrupted_intent.to_json().stringify(),
      )
    })
    @async.pause()
    assert_true(interrupted_issue.try_wait() is None)

    let revocation : Json = { "membership_id": original.membership_id }
    let revoked = service.handle(
      Post,
      membership_path + ":revoke",
      operator,
      revocation.stringify(),
    )
    assert_eq(revoked.status, 200)
    assert_true(@json.parse(revoked.body) is { "active": false, .. })
    assert_eq(service.handle(Get, "/v1/auth/self", browser_a, "").status, 200)
    let new_session = credential_membership_sign_in(
      service, assertion_key, "credential-while-a-revoked",
    )
    assert_eq(new_session.session.account_id, account_id)
    let operator_intent = { ..legacy_intent, key_id: "lineage-key-operator", }
    let operator_issue_path = "/v1/access/api-keys"
    let refused_issue = @async.with_timeout(3000, () => {
      service.handle(
        Post,
        operator_issue_path,
        operator,
        operator_intent.to_json().stringify(),
      )
    })
    assert_eq(refused_issue.status, 403, msg=refused_issue.body)
    let rejoined = {
      ..original,
      membership_id: "credential-membership-a-rejoined",
      created_unix_ms: @async.now(),
    }
    let granted = service.handle(
      Post,
      membership_path,
      operator,
      rejoined.to_json().stringify(),
    )
    assert_eq(granted.status, 201, msg=granted.body)
    release_access.release()
    ignore(blocker.wait())
    let interrupted = interrupted_issue.wait()
    assert_eq(interrupted.status, 409, msg=interrupted.body)
    assert_true(interrupted.body.contains("MembershipChanged"))
    assert_false(interrupted.body.contains("\"secret\""))
    assert_membership_credential_redacted(interrupted)
    let interrupted_id = interrupted_intent.key_id
    let persisted = access.credential(interrupted_id).unwrap()
    assert_eq(persisted.membership_id, Some(original.membership_id))
    let interrupted_secret = access.secret_for_subject(
      interrupted_id,
      tenant,
      subject,
      @async.now(),
      organization_id=org_a,
    )
    assert_false(interrupted.body.contains(interrupted_secret))
    assert_eq(access.credential(second_id), Some(b_before_revocation))
    assert_membership_key_list(service, browser_a, [])
    for
      (id, secret, consumed_before) in [
        (first_id, first.secret, 1L),
        (legacy_id, legacy.secret, 1L),
        (interrupted_id, interrupted_secret, 0L),
      ] {
      let saved = access.credential(id).unwrap()
      let before = saved.consumed_requests
      assert_eq(before, consumed_before)
      // Leave the bearer itself intact so the check exercises lineage denial.
      assert_eq(saved.revoked_unix_ms, None)
      let concealed = service.handle(
        Post,
        keys + id + ":secret",
        browser_a,
        "{}",
      )
      assert_eq(concealed.status, 404, msg=concealed.body)
      assert_membership_credential_redacted(concealed)
      assert_false(concealed.body.contains(secret))
      let bearer = { "Authorization": "Bearer " + secret }
      let listed = service.handle(Get, "/v1/models", bearer, "")
      let denied = service.handle(
        Post,
        "/v1/chat/completions",
        bearer,
        request.stringify(),
      )
      assert_eq(listed.status, 401, msg=listed.body)
      assert_eq(denied.status, 401, msg=denied.body)
      assert_membership_credential_redacted(listed)
      assert_membership_credential_redacted(denied)
      assert_eq(access.credential(id).unwrap().consumed_requests, before)
    }
    assert_eq(runtime_calls[0], 3)

    let rejoined_browser = browser_a.copy()
    rejoined_browser["Authorization"] = "Bearer " + new_session.secret
    let old_form : Json = {
      "key_id": "lineage-key-stale-form",
      "project_id": project_a,
      "display_name": "Stale form",
      "scopes": ["ModelList", "Inference"],
      "allowed_models": ["qwen.default"],
      "lifetime_days": 1,
      "expires_unix_ms": Json(@async.now() + 60000L),
      "maximum_requests": Json(8L),
      "expected_membership_id": original.membership_id,
    }
    let stale = service.handle(
      Post,
      "/v1/portal/self/api-keys",
      rejoined_browser,
      old_form.stringify(),
    )
    assert_eq(stale.status, 409, msg=stale.body)
    assert_true(stale.body.contains("MembershipChanged"))
    assert_true(access.credential("lineage-key-stale-form") is None)
    let new_a = issue_membership_fixture_key(
      service,
      rejoined_browser,
      "lineage-key-a-new",
      project_a,
      spoofed_membership_id=original.membership_id,
    )
    assert_eq(
      access.credential(new_a.credential.key_id).unwrap().membership_id,
      Some(rejoined.membership_id),
    )
    let operator_issued = service.handle(
      Post,
      operator_issue_path,
      operator,
      operator_intent.to_json().stringify(),
    )
    assert_eq(operator_issued.status, 201, msg=operator_issued.body)
    assert_membership_credential_redacted(operator_issued)
    let operator_key : @access.IssuedApiKeyView = @json.from_json(
      @json.parse(operator_issued.body),
    )
    assert_eq(
      access.credential(operator_key.credential.key_id).unwrap().membership_id,
      Some(rejoined.membership_id),
    )
    assert_membership_key_list(service, rejoined_browser, [
      new_a.credential.key_id,
      operator_key.credential.key_id,
    ])
    assert_membership_key_list(service, browser_b, [second_id])
    for secret in [new_a.secret, operator_key.secret, second.secret] {
      let bearer = { "Authorization": "Bearer " + secret }
      let listed = service.handle(Get, "/v1/models", bearer, "")
      assert_eq(listed.status, 200, msg=listed.body)
      assert_true(
        @json.parse(listed.body)
        is { "data": [{ "id": "qwen.default", .. }], .. },
      )
      let reply = service.handle(
        Post,
        "/v1/chat/completions",
        bearer,
        request.stringify(),
      )
      assert_eq(reply.status, 200, msg=reply.body)
      assert_true(reply.body.contains("membership fixture reply"))
    }
    assert_eq(runtime_calls[0], 6)
    let final_revoke = service.handle(
      Post,
      keys + new_a.credential.key_id + ":revoke",
      rejoined_browser,
      "{}",
    )
    assert_eq(final_revoke.status, 200)
    assert_membership_credential_redacted(final_revoke)
    assert_true(
      access.credential(new_a.credential.key_id).unwrap().revoked_unix_ms
      is Some(_),
    )
    assert_eq(access.credential(second_id).unwrap().revoked_unix_ms, None)
  }
}
