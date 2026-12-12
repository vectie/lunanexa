///|
/// A live model listing, not a static route declaration, unlocks handoff.
async test "external text route requires an approved alias and observed model" {
  let directory = @fs.tmpdir(prefix="lunanexa-external-text-")
  let adapter = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  let model_present = [true]
  let saw_credential = [false]
  @async.with_task_group <| group => {
    group.spawn_bg(no_wait=true, allow_failure=true) <| () => {
      adapter.run_forever(allow_failure=true) <| ((request, payload, connection) => {
        let body = match request.path {
          "/v1/chat/completions" => {
            assert_eq(
              request.headers.get("authorization"),
              Some("Bearer native-backend-secret"),
            )
            let input = @json.parse(payload.read_all().text())
            if input is { "stream": true, .. } {
              connection.send_response(200, "OK", extra_headers={
                "Content-Type": "text/event-stream",
              })
              connection.write_string(
                "data: {\"choices\":[{\"delta\":{\"content\":\"4\"}}]}\n\ndata: {\"choices\":[{\"delta\":{},\"finish_reason\":\"stop\"}],\"usage\":{\"prompt_tokens\":12,\"completion_tokens\":1}}\n\ndata: [DONE]\n\n",
              )
              connection.end_response()
              return
            }
            assert_true(
              input
              is {
                "messages": Array(_),
                "max_tokens": 32,
                "model": "served-test",
                ..
              },
            )
            "{\"choices\":[{\"message\":{\"content\":\"323\"}}],\"usage\":{\"prompt_tokens\":12,\"completion_tokens\":2}}"
          }
          "/health" => "ok"
          "/v1/models" =>
            if model_present[0] {
              saw_credential[0] = request.headers.get("authorization") ==
                Some("Bearer native-backend-secret")
              "{\"data\":[{\"id\":\"other\",\"max_model_len\":8192},{\"id\":\"served-test\",\"max_model_len\":65536}]}"
            } else {
              "{\"data\":[]}"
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
    let store = @store.FileStore::open("\{directory}/state.json")
    store.fence_controller(1L)
    let registry = @registry.FileRegistry::open("\{directory}/registry.json")
    seed_access_package_model(registry)
    let runtime = @runtimes.OpenAiTextRuntime::new(
      "https://runtime.invalid/v1/responses",
      "",
      "runtime-v1",
      "sha256:" + "b".repeat(64),
      "sha256:" + "a".repeat(64),
    )
    let service = ApiService::with_registry(
      store, registry, runtime, "operator-token", "inference-token", "node-token",
      "0.2.0",
    ).with_external_text_route(
      "qwen.default",
      "enterprise-tenant",
      "enterprise-node",
      "http://\{adapter.addr}",
      "served-test",
      "external-v1",
      "",
      "sha256:" + "a".repeat(64),
      credential="native-backend-secret",
      native_revision="1".repeat(40),
      text_chat_completions=true,
    )
    assert_true(service.external_text_ready())
    assert_true(saw_credential[0])
    // A catalogue slot alone must not steal the reserved model's execution
    // or its billing identity. Exercise both paths before the HTTP tests.
    let audience = @access.AccessStore::open(
      directory + "/keys.json",
      "fixture-issuer-more-than-thirty-two-bytes",
    )
    let now = @async.now()
    let authority : @access.ApiAuthorization = {
      key_id: "same-alias",
      tenant_ref: "enterprise-tenant",
      subject_ref: "company-user",
      organization_id: "company",
      project_id: "project",
    }
    ignore(
      audience.issue(
        {
          key_id: authority.key_id,
          tenant_ref: authority.tenant_ref,
          subject_ref: authority.subject_ref,
          organization_id: authority.organization_id,
          project_id: authority.project_id,
          display_name: "Same model",
          scopes: [Inference],
          allowed_models: ["qwen.default"],
          expires_unix_ms: now + 60000L,
          maximum_requests: 0L,
        },
        now,
      ),
    )
    let membership : @portal.EnterpriseMembership = {
      membership_id: "membership",
      subject_ref: authority.subject_ref,
      tenant_ref: authority.tenant_ref,
      organization_id: authority.organization_id,
      roles: [Developer],
      active: true,
      created_unix_ms: now,
    }
    let company = service.with_access_store(audience)
    let mixed = company.with_shared_trial_offerings([
      {
        organization_id: authority.organization_id,
        tenant_ref: authority.tenant_ref,
        node_id: "other-machine",
        node_label: "Shared",
        model_alias: "qwen.default",
        model_name: "Same model",
        kind: "Text",
        health_url: "http://127.0.0.1:1/health",
        public_url: "https://example.invalid/user/",
      },
    ])
    let planner = @scheduler.FileScheduler::open(
      directory + "/scheduler.json",
      10,
    )
    let samples = []
    let probe = decode_openai_chat(
      company_key_probe_body("qwen.default", false),
    ).unwrap()
    let (envelope, _) = openai_workload(
      probe,
      authority,
      {},
      false,
      now,
      service.global_settings.request_budgets,
    )
    let fixture = { ..mixed, scheduler: Some(planner), }
    for _ in 0..<25 {
      let start = @async.now()
      let (selected, denial) = fixture.company_inference_service(
        authority, "qwen.default",
      )
      assert_true(denial is None)
      assert_eq(selected.schedule_and_admit(envelope, None, authority~).1, [
        "enterprise-node",
      ])
      samples.push(@async.now() - start)
    }
    println(
      "Source + admission P95 (25 loopback readiness checks, no generation): \{timing_p95(samples)} ms",
    )
    for configured in [company, mixed] {
      assert_eq(
        configured.company_workbench_model_memory(
          membership,
          authority.key_id,
          "qwen.default",
        ),
        Some(1),
      )
      let (resolved, failure) = { ..configured, scheduler: Some(planner), }.company_inference_service(
        authority, "qwen.default",
      )
      assert_true(failure is None)
      assert_true(
        resolved.shared_trial_authorized_key(authority, "qwen.default") is None,
      )
      for stream in [false, true] {
        let input = decode_openai_chat(
          company_key_probe_body("qwen.default", stream),
        ).unwrap()
        let (request, _) = openai_workload(
          input,
          authority,
          {},
          stream,
          now,
          service.global_settings.request_budgets,
        )
        let (denial, nodes) = resolved.schedule_and_admit(
          request,
          None,
          authority~,
        )
        assert_true(denial is None)
        assert_eq(nodes, ["enterprise-node"])
      }
    }
    let route = service.external_text_route.unwrap()
    assert_eq(route.runtime.native_revision(), Some("1".repeat(40)))
    assert_eq(route.runtime.image_digest(), "")
    let first = company_release("company-first")
    let second = company_release("company-replacement")
    let initial = {
      ..service,
      external_text_route: Some({ ..route, revision: Some(first), }),
    }
    let reply = initial.handle(
      Post,
      "/v1/chat/completions",
      {
        "Authorization": "Bearer inference-token",
        "X-LunaNexa-Tenant": "enterprise-tenant",
      },
      (
        {
          "model": "qwen.default",
          "messages": [{ "role": "user", "content": "17 times 19" }],
          "max_tokens": 32,
        } : Json).stringify(),
    )
    assert_eq(reply.status, 200)
    assert_eq(release_fingerprint(@json.parse(reply.body)), Some(first))
    let next = {
      ..service,
      external_text_route: Some({ ..route, revision: Some(second), }),
    }
    let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
    group.spawn_bg(no_wait=true, allow_failure=true, () => next.serve_on(server))
    let client = @http.post_stream(
      "http://\{server.addr}/v1/chat/completions",
      headers={
        "Authorization": "Bearer inference-token",
        "X-LunaNexa-Tenant": "enterprise-tenant",
        "Content-Type": "application/json",
      },
    )
    defer client.close()
    client.write(@json.parse(company_key_probe_body("qwen.default", true)))
    assert_eq(client.end_request().code, 200)
    let streamed : DispatchEvidence = { revision: None, }
    let stream = client.read_all().text()
    assert_true(
      company_key_probe_stream_answer(
        stream,
        model="qwen.default",
        evidence=streamed,
      ),
    )
    assert_eq(streamed.revision, Some(second))
    assert_false(stream.contains("enterprise-node"))
    assert_false(stream.contains("company-replacement"))
    assert_false(stream.contains(first))
    assert_true(
      @json.parse(reply.body)
      is { "choices": Array([{ "message": { "content": "323", .. }, .. }]), .. },
    )
    assert_eq(service.external_text_observation(), (true, Some(65536)))
    assert_eq(
      service.serving_client_model_aliases(
        ["qwen.default"],
        tenant_ref="enterprise-tenant",
      ),
      ["qwen.default"],
    )
    assert_eq(
      service.serving_client_model_aliases(
        ["qwen.default"],
        tenant_ref="trial-tenant",
      ),
      [],
    )
    model_present[0] = false
    assert_true(!service.external_text_ready())
    assert_eq(service.external_text_observation(), (false, None))
    assert_eq(
      service.serving_client_model_aliases(
        ["qwen.default"],
        tenant_ref="enterprise-tenant",
      ),
      [],
    )
  }
}

///|
test "external context metadata rejects malformed and unbounded limits" {
  for value in [0.0, -1.0, 65536.5, 10485761.0] {
    assert_eq(external_model_context({ "max_model_len": value }), None)
  }
  assert_eq(external_model_context({ "max_model_len": "65536" }), None)
  assert_eq(external_model_context({ "id": "model" }), None)
  assert_eq(external_model_context({ "max_model_len": 65536 }), Some(65536))
}

///|
async test "shared Qwen handoff is listed only for its live trial organization" {
  let directory = @fs.tmpdir(prefix="lunanexa-shared-text-route-")
  let adapter = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  let model_present = [true]
  @async.with_task_group <| group => {
    group.spawn_bg(no_wait=true, allow_failure=true) <| () => {
      adapter.run_forever(allow_failure=true) <| ((request, _, connection) => {
        let body = match request.path {
          "/health" => "ok"
          "/v1/models" =>
            if model_present[0] &&
              request.headers.get("authorization") ==
              Some("Bearer trial-secret") {
              "{\"data\":[{\"id\":\"served-qwen\",\"max_model_len\":65536}]}"
            } else {
              "{\"data\":[]}"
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
    let store = @store.FileStore::open("\{directory}/state.json")
    store.fence_controller(1L)
    store.put_heartbeat({
      node_id: "trial-node",
      state: Active,
      observed_generation: 1L,
      controller_epoch: 1L,
      inventory: {
        node_id: "trial-node",
        agent_version: "test",
        os_release: "test",
        runtime_names: ["vllm"],
        accelerators: [],
        labels: { "lunanexa.io/usage-pool": "trial" },
        taints: [],
      },
      running_deployments: [],
      runtime_endpoints: None,
      timestamp_unix_ms: @async.now(),
      signature: "",
    })
    let registry = @registry.FileRegistry::open("\{directory}/registry.json")
    seed_access_package_model(registry)
    let runtime = @runtimes.OpenAiTextRuntime::new(
      "https://runtime.invalid/v1/responses",
      "",
      "runtime-v1",
      "sha256:" + "b".repeat(64),
      "sha256:" + "a".repeat(64),
    )
    let service = ApiService::with_registry(
        store, registry, runtime, "operator-token", "inference-token", "node-token",
        "0.2.0",
      )
      .with_shared_trial_offerings([
        {
          organization_id: "org-energy",
          tenant_ref: "tenant-energy",
          node_id: "trial-node",
          node_label: "Shared trial node",
          model_alias: "qwen.default",
          model_name: "Qwen",
          kind: "Text",
          health_url: "http://\{adapter.addr}/health",
          public_url: "https://example.test/user/",
        },
      ])
      .with_shared_trial_text_route(
        "qwen.default",
        "tenant-energy",
        "trial-node",
        "http://\{adapter.addr}",
        "served-qwen",
        "vllm-v1",
        "sha256:" + "b".repeat(64),
        "sha256:" + "a".repeat(64),
        "trial-secret",
      )
    assert_eq(
      service.serving_client_model_aliases(
        ["qwen.default"],
        tenant_ref="tenant-energy",
        organization_id="org-energy",
      ),
      ["qwen.default"],
    )
    assert_eq(
      service.serving_client_model_aliases(
        ["qwen.default"],
        tenant_ref="tenant-energy",
        organization_id="org-other",
      ),
      [],
    )
    model_present[0] = false
    assert_eq(
      service.serving_client_model_aliases(
        ["qwen.default"],
        tenant_ref="tenant-energy",
        organization_id="org-energy",
      ),
      [],
    )
  }
}

///|
/// An operator cannot turn arbitrary public HTTP into a model route.
async test "external text route rejects non-loopback origins" {
  let directory = @fs.tmpdir(prefix="lunanexa-external-text-invalid-")
  let store = @store.FileStore::open("\{directory}/state.json")
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://runtime.invalid/v1/responses",
    "",
    "runtime-v1",
    "sha256:" + "b".repeat(64),
    "sha256:" + "a".repeat(64),
  )
  let service = ApiService::new(
    store, runtime, "operator-token", "inference-token", "node-token", "0.2.0",
  )
  let rejected = try {
    ignore(
      service.with_external_text_route(
        "qwen.default",
        "enterprise-tenant",
        "enterprise-node",
        "http://example.com",
        "served-test",
        "external-v1",
        "sha256:" + "b".repeat(64),
        "sha256:" + "a".repeat(64),
      ),
    )
    false
  } catch {
    _ => true
  }
  assert_true(rejected)
}

///|
async test "only the owning company administrator can start and stop its shared external model" {
  let root = @fs.tmpdir(prefix="lunanexa-external-control-")
  let durable = @store.FileStore::open("\{root}/state.json")
  durable.fence_controller(1L)
  let portal = @portal_store.FilePortalStore::open("\{root}/portal.json")
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://runtime.invalid/v1/responses",
    "",
    "runtime-v1",
    "sha256:" + "b".repeat(64),
    "sha256:" + "a".repeat(64),
  )
  let calls : Array[String] = []
  let states = ["Running"]
  let service = ApiService::new(
      durable, runtime, "operator-token", "inference-token", "node-token", "0.2.0",
    )
    .with_portal_store(portal)
    .with_external_text_route(
      "glm-5.3.flash",
      "tenant-a",
      "spark-a",
      "http://127.0.0.1:19091",
      "GLM-5.3-Flash-EXL3",
      "runtime-v1",
      "sha256:" + "b".repeat(64),
      "sha256:" + "a".repeat(64),
    )
    .with_deployment_store(
      @deployment_store.FileDeploymentStore::open(
        root + "/deployments.json",
        "fixture-signing-authority",
      ),
    )
    .with_runtime_controls({
      "fixture-runtime": action => {
        calls.push(action)
        if action == "stop" {
          states[0] = "Stopped"
        } else if action == "start" {
          states[0] = "Running"
        }
        states[0]
      },
    })
  let operator = { "Authorization": "Bearer operator-token" }
  for
    membership in [
      @portal.EnterpriseMembership::{
        membership_id: "member-admin",
        tenant_ref: "tenant-a",
        organization_id: "org-a",
        subject_ref: "admin",
        roles: [OrganizationAdministrator, Developer],
        active: true,
        created_unix_ms: @async.now(),
      },
      {
        membership_id: "member-user",
        tenant_ref: "tenant-a",
        organization_id: "org-a",
        subject_ref: "user",
        roles: [Developer],
        active: true,
        created_unix_ms: @async.now(),
      },
      {
        membership_id: "member-other",
        tenant_ref: "tenant-b",
        organization_id: "org-b",
        subject_ref: "other",
        roles: [OrganizationAdministrator, Developer],
        active: true,
        created_unix_ms: @async.now(),
      },
    ] {
    assert_eq(
      service.handle(
        Post,
        "/v1/portal/operator/memberships",
        operator,
        membership.to_json().stringify(),
      ).status,
      201,
    )
  }
  let service = service.adopt_model_services_json(
    Some(
      (
        [
          {
            "service_id": "company-model",
            "model_alias": "glm-5.3.flash",
            "artifact_digest": "sha256:" + "a".repeat(64),
            "owner": { "tenant_ref": "tenant-a", "organization_id": "org-a" },
            "node_ids": ["spark-a"],
            "runtime_kind": "ProcessGroup",
            "binding_ref": "fixture-runtime",
          },
        ] : Json).stringify(),
    ),
  )
  calls.clear()
  let path = "/v1/portal/self/external-model-service"
  let admin = {
    "Authorization": "Bearer inference-token",
    "X-LunaNexa-Subject": "admin",
  }
  let user = {
    "Authorization": "Bearer inference-token",
    "X-LunaNexa-Subject": "user",
  }
  let other = {
    "Authorization": "Bearer inference-token",
    "X-LunaNexa-Subject": "other",
  }
  let listed = service.handle(Get, path, admin, "")
  assert_eq(listed.status, 200)
  assert_true(listed.body.contains("\"can_stop\":true"))
  assert_eq(service.handle(Get, path, other, "").status, 404)
  assert_eq(service.handle(Post, path + ":start", other, "").status, 404)
  assert_eq(service.handle(Post, path + ":stop", user, "").status, 403)
  assert_eq(service.handle(Post, path + ":start", user, "").status, 403)
  assert_eq(calls, ["status"])
  let stopped = service.handle(Post, path + ":stop", admin, "")
  assert_eq(stopped.status, 200)
  assert_true(stopped.body.contains("\"state\":\"Stopped\""))
  let started = service.handle(Post, path + ":start", admin, "")
  assert_eq(started.status, 200)
  assert_true(started.body.contains("\"state\":\"Running\""))
  assert_eq(calls, ["status", "status", "stop", "status", "start"])
}
