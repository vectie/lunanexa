///|
async test "company workbench binds session, key, model and accounting to its selected company" {
  let root = @fs.tmpdir(prefix="lunanexa-company-workbench-")
  defer @fs.rmdir(root, recursive=true)
  let adapter = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  defer adapter.close()
  let runtime_calls = [0]
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, allow_failure=true, () => {
      adapter.run_forever(allow_failure=true, (request, payload, connection) => {
        let body = match request.path {
          "/v1/models" => "{\"data\":[{\"id\":\"fixture-pinned-model\"}]}"
          "/v1/chat/completions" => {
            ignore(payload.read_all())
            runtime_calls[0] += 1
            "{\"choices\":[{\"message\":{\"content\":\"workbench fixture result\"}}],\"usage\":{\"prompt_tokens\":8,\"completion_tokens\":4}}"
          }
          _ => "{}"
        }
        connection.send_response(200, "OK", extra_headers={
          "Content-Type": "application/json",
        })
        connection.write_string(body)
        connection.end_response()
      })
    })
    let now = @async.now()
    let accounts = @account.AccountStore::open(
      root + "/accounts.json",
      "workbench-fixture-account-secret",
    )
    let registered = accounts.register_open(
      "https://accounts.example/workbench", "workbench-local-subject", "workbench-register",
      "Workspace Developer", "workbench@example.invalid", 60000L, now,
    )
    let subject = registered.account.subject_ref
    let tenant = "shared-workbench-tenant"
    let portal = @portal_store.FilePortalStore::open(root + "/portal.json")
    let access = @access.AccessStore::open(
      root + "/access.json",
      "workbench-fixture-key-issuer-more-than-32-bytes",
    )
    let directory = @directory.FileWorkspaceDirectory::open(
      root + "/workspace.json",
    )
    let durable = @store.FileStore::open(root + "/state.json")
    durable.fence_controller(1L)
    let registry = @registry.FileRegistry::open(root + "/registry.json")
    seed_access_package_model(registry)
    let image = "sha256:" + "b".repeat(64)
    let artifact = "sha256:" + "a".repeat(64)
    let runtime = @runtimes.OpenAiTextRuntime::new(
      "https://runtime.invalid/v1/responses", "", "runtime-v1", image, artifact,
    )
    let base = ApiService::with_registry(
      durable, registry, runtime, "fixture-operator", "fixture-inference", "", "test",
    )
    let service = {
        ..base,
        scheduler: Some(
          @scheduler.FileScheduler::open(root + "/scheduler.json", 2),
        ),
      }
      .with_account_store(accounts, "workbench-fixture-identity-secret")
      .with_portal_store(portal)
      .with_access_store(access)
      .with_workspace_directory(directory, true)
      .with_private_cloud_workspace_access(true)
      .with_external_text_route(
        "qwen.default",
        tenant,
        "workbench-model-node",
        "http://\{adapter.addr}",
        "fixture-pinned-model",
        "runtime-v1",
        image,
        artifact,
        text_chat_completions=true,
      )
    let user_id = "workbench-user"
    ignore(
      directory.create_user({
        version: @workspace.contract_version,
        user_id,
        subject_ref: subject,
        display_name: "Workspace Developer",
        email: "workbench@example.invalid",
        state: UserActive,
        created_unix_ms: now,
        last_active_unix_ms: None,
        identity_receipt: "workbench-user-fixture",
      }),
    )
    for
      (org, org_tenant, membership_id) in [
        ("company-a", tenant, "workbench-member-a"),
        ("company-b", tenant, "workbench-member-b"),
        ("company-c", "other-workbench-tenant", "workbench-member-c"),
        ("company-billing", tenant, "workbench-member-billing"),
        (
          "trial-org-example", "trial-tenant-example", "trial-membership-example",
        ),
      ] {
      ignore(
        portal.put_membership({
          membership_id,
          tenant_ref: org_tenant,
          organization_id: org,
          subject_ref: subject,
          roles: if org == "company-billing" {
            [BillingViewer]
          } else {
            [Developer]
          },
          active: true,
          created_unix_ms: now,
        }),
      )
      service.commercial_store.add_organization({
        organization_id: org,
        display_name: org,
        state: Active,
        verification_ref: None,
        legal_profile: None,
        created_unix_ms: now,
      })
      service.commercial_store.add_cost_center({
        cost_center_id: org + "-cost",
        organization_id: org,
        parent_cost_center_id: None,
        display_name: "Default",
        created_unix_ms: now,
      })
      service.commercial_store.add_project({
        project_id: org + "-project",
        organization_id: org,
        cost_center_id: org + "-cost",
        display_name: "Project " + org,
        created_unix_ms: now,
      })
    }
    for
      (scope, capability) in [
        (tenant, @workspace.TextGenerate),
        ("other-workbench-tenant", @workspace.VideoGenerate),
        ("trial-tenant-example", @workspace.TextGenerate),
      ] {
      ignore(
        directory.issue_access_grant(
          {
            version: @workspace.contract_version,
            grant_id: "grant-" + scope,
            user_id,
            tenant_ref: scope,
            access: Developer,
            state: GrantActive,
            starts_unix_ms: now - 1000L,
            expires_unix_ms: now + 60000L,
            policy_receipt: "workbench-grant-fixture",
          },
          now,
        ),
      )
      ignore(
        directory.issue_lease(
          {
            version: @workspace.contract_version,
            lease_id: "lease-" + scope,
            tenant_ref: scope,
            subject_ref: subject,
            access: Developer,
            state: Active,
            starts_unix_ms: now - 1000L,
            expires_unix_ms: now + 60000L,
            policy_receipt: "workbench-lease-fixture",
            limits: {
              max_active_sessions: 2,
              max_session_duration_ms: 60000L,
              capabilities: [
                {
                  capability,
                  max_concurrent_requests: 2,
                  max_requests_per_hour: 15,
                  max_input_units_per_request: 1024,
                  max_output_units_per_request: 128,
                },
              ],
            },
          },
          now,
        ),
      )
    }
    for
      (org, membership_id) in [
        ("company-a", "workbench-member-a"),
        ("company-b", "workbench-member-b"),
      ] {
      ignore(
        access.issue(
          {
            key_id: org + "-key",
            tenant_ref: tenant,
            subject_ref: subject,
            organization_id: org,
            project_id: org + "-project",
            display_name: "Personal text key",
            scopes: [Inference],
            allowed_models: ["qwen.default", "unregistered-model"],
            expires_unix_ms: now + 45000L,
            maximum_requests: 1L,
          },
          now,
          membership_id~,
        ),
      )
    }
    ignore(
      access.issue(
        {
          key_id: "wrong-project-key",
          tenant_ref: tenant,
          subject_ref: subject,
          organization_id: "company-a",
          project_id: "company-b-project",
          display_name: "Foreign project key",
          scopes: [Inference],
          allowed_models: ["qwen.default"],
          expires_unix_ms: now + 45000L,
          maximum_requests: 1L,
        },
        now,
        membership_id="workbench-member-a",
      ),
    )
    let call = async fn(
      verb : ApiMethod,
      path : String,
      org : String,
      body : String,
    ) {
      service.handle_with_transport(
        verb,
        "/v1/portal/self/workbench" + path,
        {
          "Authorization": "Bearer " + registered.session.secret,
          "X-LunaNexa-Organization": org,
          "X-LunaNexa-Subject": "caller-asserted-subject",
        },
        body,
        false,
      )
    }
    assert_eq(
      service.handle(
        Get,
        "/v1/portal/self/workbench",
        {
          "Authorization": "Bearer fixture-inference",
          "X-LunaNexa-Subject": subject,
        },
        "",
      ).status,
      401,
    )
    assert_eq(
      service.handle(
        Get,
        "/v1/portal/self/workbench",
        { "Authorization": "Bearer " + registered.session.secret },
        "",
      ).status,
      409,
    )
    assert_eq(call(Get, "", "trial-org-example", "").status, 403)
    assert_eq(call(Get, "", "company-billing", "").status, 403)
    assert_eq(call(Get, "/workloads", "company-a", "").status, 405)
    for org in ["company-a", "company-b"] {
      let reply = call(Get, "", org, "")
      assert_eq(reply.status, 200, msg=reply.body)
      let value = @json.parse(reply.body)
      let view : @workspace.WorkspaceSelfContract = @json.from_json(value)
      assert_eq(view.subject_ref, subject)
      assert_eq(view.active_lease.unwrap().tenant_ref, tenant)
      assert_true(view.access_grants.all(grant => grant.tenant_ref == tenant))
      assert_true(view.leases.all(lease => lease.tenant_ref == tenant))
      guard value is { "keys": [actual], .. } else {
        fail("expected exact company key")
      }
      assert_eq(actual, {
        "key_id": org + "-key",
        "display_name": "Personal text key",
        "project_id": org + "-project",
        "project_name": "Project " + org,
        "allowed_models": ["qwen.default"],
        "model_memory_mib": { "qwen.default": 1 },
      })
      assert_false(reply.body.contains("secret_sha256"))
      assert_false(reply.body.contains("lnx_"))
    }
    let no_text = call(Get, "", "company-c", "")
    assert_true(
      @json.parse(no_text.body) is { "authorized": False, "keys": [], .. },
    )
    let registry_only = { ..service, external_text_route: None, }
    assert_eq(
      registry_only.company_workbench_model_memory(
        portal.membership("workbench-member-a").unwrap(),
        "company-a-key",
        "qwen.default",
      ),
      Some(1000),
    )
    let workload : @contracts.WorkloadEnvelope = {
      version: @contracts.contract_version,
      workload_id: "workbench-invoke-a",
      idempotency_key: "same-replay-id",
      tenant_ref: tenant,
      credential_scope: "caller-provided",
      capability: TextGenerate,
      model_selector: "qwen.default",
      payload: { "input": "check scope" },
      data_policy: {
        classification: Internal,
        retention: Ephemeral,
        allow_cache: false,
        allow_training_reuse: false,
      },
      deadline_unix_ms: now + 20000L,
      priority: Interactive,
      latency_class: Realtime,
      resource_ceiling: {
        max_input_units: 64,
        max_output_units: 32,
        max_runtime_ms: 10000L,
        max_accelerator_memory_mib: 1,
      },
      stream: false,
      output_format: "text",
      trace_token: "workbench-trace",
    }
    let body = fn(key_id : String, workload : @contracts.WorkloadEnvelope) {
      ({ "key_id": key_id, "workload": workload.to_json() } : Json).stringify()
    }
    let paused = service
      .with_reconciliation_only(true)
      .handle(
        Post,
        "/v1/portal/self/workbench/workloads",
        {
          "Authorization": "Bearer " + registered.session.secret,
          "X-LunaNexa-Organization": "company-a",
        },
        body("company-a-key", workload),
      )
    assert_eq(paused.status, 503)
    assert_true(paused.body.contains("ReconciliationOnly"))
    assert_eq(
      call(Post, "/workloads", "company-a", body("wrong-project-key", workload)).status,
      403,
    )
    assert_eq(
      call(Post, "/workloads", "company-a", body("company-b-key", workload)).status,
      403,
    )
    assert_eq(
      call(
        Post,
        "/workloads",
        "company-a",
        body("company-a-key", {
          ..workload,
          tenant_ref: "other-workbench-tenant",
        }),
      ).status,
      403,
    )
    for (org, suffix) in [("company-a", "a"), ("company-b", "b")] {
      let response = call(
        Post,
        "/workloads",
        org,
        body(org + "-key", {
          ..workload,
          workload_id: "workbench-invoke-" + suffix,
        }),
      )
      assert_eq(response.status, 200, msg=response.body)
      assert_true(
        response.body.contains("workbench fixture result"),
        msg=response.body,
      )
      assert_eq(access.credential(org + "-key").unwrap().consumed_requests, 1L)
    }
    assert_eq(
      call(Post, "/workloads", "company-a", body("company-a-key", workload)).status,
      200,
    )
    let exhausted = call(
      Post,
      "/workloads",
      "company-a",
      body("company-a-key", {
        ..workload,
        workload_id: "workbench-exhausted",
        idempotency_key: "workbench-exhausted",
      }),
    )
    assert_eq(exhausted.status, 429, msg=exhausted.body)
    assert_true(exhausted.body.contains("QuotaExceeded"))
    assert_true(
      @json.parse(call(Get, "", "company-a", "").body)
      is { "authorized": True, "keys": [], .. },
    )
    assert_eq(runtime_calls[0], 2)
    let ledger = @fs.read_file(root + "/workspace.json.admissions").text()
    guard @json.parse(ledger) is { "reservations": Array(reservations), .. } else {
      fail("expected recorded workspace reservations")
    }
    assert_eq(reservations.length(), 3)
    assert_true(
      reservations.all(entry => entry is { "state": "ReservationReleased", .. }),
    )
    ignore(portal.revoke_membership("workbench-member-a"))
    assert_eq(call(Get, "", "company-a", "").status, 403)
    assert_eq(
      call(Post, "/workloads", "company-a", body("company-a-key", workload)).status,
      403,
    )
    assert_eq(call(Get, "", "company-b", "").status, 200)
    ignore(directory.revoke_lease("lease-" + tenant, @async.now()))
    assert_true(
      @json.parse(call(Get, "", "company-b", "").body)
      is { "authorized": False, "keys": [], .. },
    )
    let denied = call(
      Post,
      "/workloads",
      "company-b",
      body("company-b-key", {
        ..workload,
        workload_id: "workbench-after-revoke",
        idempotency_key: "workbench-after-revoke",
      }),
    )
    assert_eq(denied.status, 403)
    assert_true(denied.body.contains("WorkspaceAccessDenied"))
  })
}
