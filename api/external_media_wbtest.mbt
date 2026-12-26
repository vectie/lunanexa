///|
async test "external media remains scoped to its approved model tenant node and generation" {
  let root = @fs.tmpdir(prefix="lunanexa-external-media-")
  defer @fs.rmdir(root, recursive=true)
  let listener = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  defer listener.close()
  let present = [true]
  let calls = [0]
  @async.with_task_group <| group => {
    group.spawn_bg(no_wait=true, allow_failure=true, () => {
      listener.run_forever(allow_failure=true, (request, _, connection) => {
        calls[0] += 1
        assert_eq(
          request.headers.get("authorization"),
          Some("Bearer fixture-provider-token"),
        )
        connection.send_response(200, "OK", extra_headers={
          "content-type": "application/json",
        })
        connection.write_string(
          if request.path == "/health" {
            "{}"
          } else if present[0] {
            "{\"data\":[{\"id\":\"served-video\"}]}"
          } else {
            "{\"data\":[]}"
          },
        )
        connection.end_response()
      })
    })
    let store = @store.FileStore::open(root + "/control.json")
    let registry = @registry.FileRegistry::open(root + "/registry.json")
    seed_access_package_model(registry)
    let runtime = @runtimes.OpenAiTextRuntime::new(
      "https://runtime.invalid/v1/responses",
      "",
      "runtime-v1",
      "sha256:" + "b".repeat(64),
      "sha256:" + "a".repeat(64),
    )
    let token_path = root + "/provider-token"
    @fs.write_file(token_path, "fixture-provider-token", create_mode=CreateNew)
    let provider : ExternalMediaProvider = {
      provider_id: "external-media-trial-video",
      generation: 1L,
      active: true,
      tenant_ref: "tenant-a",
      node_id: "trial-node-a",
      artifact_digest: "sha256:" + "a".repeat(64),
      origin: "http://\{listener.addr}",
      bearer_file: Some(token_path),
      profile: {
        model: "qwen.default",
        provider_model: "served-video",
        widths: [512],
        heights: [512],
        maximum_frames: 25,
        maximum_fps: 24,
        maximum_steps: 8,
        sound_supported: false,
        image_reference_supported: None,
        image_reference_required: None,
      },
    }
    let base = ApiService::with_registry(
      store, registry, runtime, "operator", "inference", "node", "test",
    )
    let service = base
      .with_external_media_providers([provider])
      .with_client_model_policies({
        "comfyui": ["qwen.default"],
        "desktop-workspace": ["text.private"],
      })
    let approved = ["qwen.default", "text.private"]
    let desktop = service.catalog_candidates(approved, ["desktop-workspace"])
    assert_eq(desktop, ["text.private"])
    assert_eq(service.catalog_candidates(approved, []), [])
    assert_eq(
      service.catalog_candidates(approved, ["desktop-workspace", "comfyui"]),
      approved,
    )
    assert_eq(service.catalog_candidates(approved, ["unrestricted"]), approved)
    assert_eq(
      service.serving_client_model_aliases(desktop, tenant_ref="tenant-a"),
      [],
    )
    assert_eq(calls[0], 0)
    assert_true(service.external_media_ready(provider))
    assert_eq(calls[0], 2)
    assert_false(
      service.external_media_ready({
        ..provider,
        artifact_digest: "sha256:" + "c".repeat(64),
      }),
    )
    assert_eq(
      service.serving_client_model_aliases(
        ["qwen.default"],
        tenant_ref="tenant-a",
      ),
      ["qwen.default"],
    )
    assert_eq(
      service.serving_client_model_aliases(
        ["qwen.default"],
        tenant_ref="tenant-b",
      ),
      [],
    )
    assert_eq(
      service.client_models("comfyui", ["text.private", "qwen.default"]),
      ["qwen.default"],
    )
    assert_eq(
      service.client_models("desktop-workspace", [
        "text.private", "qwen.default",
      ]),
      ["text.private"],
    )
    let binding = provider.binding()
    let owner : @media_jobs.Owner = {
      tenant_ref: "tenant-a",
      subject_ref: "subject-a",
      organization_id: "org-a",
      project_id: "project-a",
      authority: PrivateWorkspace("lease-a"),
    }
    assert_true(service.media_order_matches(owner, binding.execution_context()))
    assert_false(
      service.media_order_matches(
        { ..owner, tenant_ref: "tenant-b", },
        binding.execution_context(),
      ),
    )
    assert_false(
      service.media_order_matches(
        { ..owner, authority: DedicatedOrder("paid-order"), },
        binding.execution_context(),
      ),
    )
    assert_true(
      service.media_execution_authorized(
        "qwen.default",
        binding.execution_context(),
      ),
    )
    assert_false(
      service.media_execution_authorized("qwen.default", {
        ..binding.execution_context(),
        node_id: "reserved-node",
      }),
    )
    assert_false(
      service.media_execution_authorized("qwen.default", {
        ..binding.execution_context(),
        generation: 2L,
      }),
    )
    present[0] = false
    assert_false(service.external_media_ready(provider))
    assert_eq(
      service.serving_client_model_aliases(
        ["qwen.default"],
        tenant_ref="tenant-a",
      ),
      [],
    )
    // Readiness loss preserves the original cleanup authority and identity.
    assert_true(
      service.media_execution_authorized(
        "qwen.default",
        binding.execution_context(),
      ),
    )
    for
      bad in [
        { ..provider, origin: "http://example.com", },
        { ..provider, provider_id: "managed-deployment", },
      ] {
      try ignore(base.with_external_media_providers([bad])) catch {
        Failure(_) => ()
        error => raise error
      } noraise {
        _ => fail("unsafe provider accepted")
      }
    }
  }
}

///|
async test "catalog probes are nonblocking, coalesced and never authorize a handoff" {
  let root = @fs.tmpdir(prefix="lunanexa-client-health-")
  defer @fs.rmdir(root, recursive=true)
  let store = @store.FileStore::open(root + "/control.json")
  let registry = @registry.FileRegistry::open(root + "/registry.json")
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://runtime.invalid/v1/responses",
    "",
    "runtime-v1",
    "sha256:" + "b".repeat(64),
    "sha256:" + "a".repeat(64),
  )
  let base = ApiService::with_registry(
    store, registry, runtime, "operator", "inference", "node", "test",
  )
  @async.with_task_group(group => {
    let health : CatalogHealth = { group, observations: Map([]), }
    let service = { ..base, catalog_health: Some(health), }
    let calls = [0]
    let probe = async fn() {
      @async.sleep(1)
      calls[0] += 1
      true
    }
    let pending = []
    for _ in 0..<2 {
      assert_false(
        service.client_probe(Some(pending), ExternalText, "one", probe),
      )
    }
    assert_eq(pending, ["one", "one"])
    @async.with_timeout(1000, () => {
      while health.observations[ExternalText].running {
        @async.sleep(1)
      }
    })
    assert_eq(calls[0], 1)
    assert_true(service.client_probe(Some([]), ExternalText, "one", probe))
    assert_false(service.client_probe(None, ExternalText, "one", () => false))
    assert_eq(calls[0], 1)
    health.observations[ExternalText].checked_at = @async.now() - 30001L
    assert_false(service.client_probe(Some([]), ExternalText, "one", probe))
    assert_false(
      service.client_probe(Some([]), Media("video", 1L), "two", probe),
    )
    assert_false(
      service.client_probe(Some([]), Media("video", 2L), "two", probe),
    )
    assert_eq(health.observations.length(), 3)
  })
}

///|
async test "private client models require current grant membership, application policy and a matching live credential" {
  let root = @fs.tmpdir(prefix="lunanexa-private-client-")
  defer @fs.rmdir(root, recursive=true)
  let store = @store.FileStore::open(root + "/control.json")
  let registry = @registry.FileRegistry::open(root + "/registry.json")
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://runtime.invalid/v1/responses",
    "",
    "runtime-v1",
    "sha256:" + "b".repeat(64),
    "sha256:" + "a".repeat(64),
  )
  let service = ApiService::with_registry(
    store, registry, runtime, "operator", "inference", "node", "test",
  ).with_client_model_policies({ "desktop": ["text.private", "text.shared"] })
  let grant : PrivateChatGrant = {
    key_id: "legacy",
    subjects: Some(["alice"]),
    tenant_ref: "tenant",
    organization_id: "org",
    entitlement: "legacy.scope",
    model: "text.private",
    origin: "https://runtime.invalid",
    capabilities: None,
  }
  let a : @access.ApiAuthorization = {
    key_id: "client-one",
    tenant_ref: "tenant",
    organization_id: "org",
    subject_ref: "alice",
    project_id: "project",
  }
  let key : @client_handoff.ClientCredential = {
    key_id: a.key_id,
    client_id: "desktop",
    delivery_id: None,
    handoff_id: "handoff",
    tenant_ref: a.tenant_ref,
    subject_ref: a.subject_ref,
    organization_id: Some(a.organization_id),
    project_id: Some(a.project_id),
    secret_sha256: "a".repeat(64),
    allowed_models: ["text.private", "text.shared"],
    issued_unix_ms: 1L,
    expires_unix_ms: 100L,
    maximum_requests: 0L,
    consumed_requests: 0L,
    revoked_unix_ms: None,
  }
  assert_true(service.client_grant_matches(grant, a, key, 2L))
  assert_false(service.client_grant_matches(grant, a, key, 100L))
  assert_false(
    service.client_grant_matches({ ..grant, subjects: None, }, a, key, 2L),
  )
  assert_false(
    service.client_grant_matches(
      { ..grant, organization_id: "other", },
      a,
      key,
      2L,
    ),
  )
  for
    other in [
      { ..key, client_id: "unrestricted", },
      { ..key, revoked_unix_ms: Some(2L), },
      { ..key, maximum_requests: 5L, },
      { ..key, project_id: Some("other"), },
      { ..key, allowed_models: ["text.shared"], },
      { ..key, delivery_id: Some("paid"), },
      { ..key, subject_ref: "bob", },
      { ..key, organization_id: Some("other"), },
      { ..key, tenant_ref: "other", },
    ] {
    assert_false(service.client_grant_matches(grant, a, other, 2L))
  }
  assert_false(
    service.client_private_ready(
      grant,
      a.tenant_ref,
      a.organization_id,
      a.subject_ref,
      None,
    ),
  )
}
