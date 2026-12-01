///|
async test "licensed hosted offers serve scoped OpenAI JSON and streams without a node" {
  guard @env.get_env_var("LUNANEXA_TEST_DATABASE_URL") is Some(url) else {
    return
  }
  billing_fixture_database_mutex.acquire()
  defer billing_fixture_database_mutex.release()
  let directory = @fs.tmpdir(prefix="lunanexa-hosted-api-http-")
  defer @fs.rmdir(directory, recursive=true)
  let database = @database.PostgresDatabase::open(url)
  defer database.close()
  let durable = @store.FileStore::open(directory + "/state.json")
  durable.fence_controller(1L)
  let access = @access.AccessStore::open(
    directory + "/access.json",
    "fixture-long-access-hmac-label-001",
  )
  let now = @async.now()
  let commercial = @commercial.CommercialStore::new()
  commercial.add_organization({
    organization_id: "hosted-http-org",
    display_name: "Hosted API HTTP organization",
    state: Active,
    verification_ref: Some("hosted-http-verification"),
    legal_profile: None,
    created_unix_ms: now,
  })
  commercial.add_cost_center({
    cost_center_id: "hosted-http-center",
    organization_id: "hosted-http-org",
    parent_cost_center_id: None,
    display_name: "Hosted API HTTP cost center",
    created_unix_ms: now,
  })
  commercial.add_project({
    project_id: "hosted-http-project",
    organization_id: "hosted-http-org",
    cost_center_id: "hosted-http-center",
    display_name: "Hosted API HTTP project",
    created_unix_ms: now,
  })
  let intent : @access.ApiKeyIssueIntent = {
    key_id: "hosted-http-key",
    tenant_ref: "hosted-http-tenant",
    subject_ref: "hosted-http-subject",
    organization_id: "hosted-http-org",
    project_id: "hosted-http-project",
    display_name: "Hosted API key",
    scopes: [ModelList, Inference],
    allowed_models: ["hosted.fixture"],
    expires_unix_ms: now + 60000L,
    maximum_requests: 2L,
  }
  let foreign = access.issue(
      { ..intent, key_id: "foreign-key", tenant_ref: "another-tenant", },
      now,
    ).secret
  let legacy = access.issue(
      { ..intent, key_id: "legacy-key", allowed_models: [], },
      now,
    ).secret
  let upstream = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  let entrance = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  let fixture_runtime = @runtimes.OpenAiTextRuntime::native(
      "http://\{upstream.addr}/v1/chat/completions",
      "fixture-provider-key",
      "fixture-v1",
      "1".repeat(40),
      "sha256:" + "a".repeat(64),
      allow_http_loopback=true,
    )
    .with_text_chat_completions()
    .with_served_model_name("vendor/model-2")
  let offer : @commercial.HostedApiOffer = {
    offer_id: "hosted-http-offer",
    version: "published-price-v1",
    model_alias: "hosted.fixture",
    display_name: "Fixture product",
    publisher: "Fixture publisher",
    state: Published,
    price_per_request: @commercial.money(13L, "CNY", 2),
    effective_from_unix_ms: now,
    effective_until_unix_ms: now + 60000L,
    maximum_input_bytes: 4096,
    maximum_output_tokens: 32,
    maximum_concurrent_requests: 1,
  }
  let config : HostedApiConfig = {
    offers: [offer],
    grants: [
      {
        offer_id: offer.offer_id,
        tenant_ref: intent.tenant_ref,
        organization_id: intent.organization_id,
        project_id: intent.project_id,
        expires_unix_ms: now + 60000L,
      },
    ],
    upstreams: [
      {
        model_alias: offer.model_alias,
        api_base: "https://partner.invalid/private/v1",
        provider_model: "vendor/model-2",
        credential_ref: "fixture-provider",
      },
    ],
  }
  let provider_credentials = { "fixture-provider": "fixture-provider-key" }
  let portal = @portal_store.FilePortalStore::open(
    directory + "/enterprise.json",
  )
  ignore(
    portal.put_membership({
      membership_id: "hosted-http-membership",
      tenant_ref: intent.tenant_ref,
      organization_id: intent.organization_id,
      subject_ref: intent.subject_ref,
      roles: [OrganizationAdministrator, Developer],
      active: true,
      created_unix_ms: now,
    }),
  )
  let service = ApiService::new(
      durable, fixture_runtime, "fixture-operator", "fixture-static", "node", "test",
    )
    .with_access_store(access)
    .with_portal_store(portal)
    .with_legacy_unbound_access_for_local_testing()
    .with_commercial_persistence(
      commercial,
      @commercial_integrations.IntegrationStore::new(),
      database,
    )
    .with_hosted_api(config, provider_credentials)
  service.persist_commercial_state()
  let enterprise_headers = {
    "Authorization": "Bearer fixture-static",
    "X-LunaNexa-Subject": intent.subject_ref,
    "X-LunaNexa-Organization": intent.organization_id,
  }
  let catalog = service.handle(
    Get,
    "/v1/portal/self/hosted-api/offers",
    enterprise_headers,
    "",
  )
  assert_eq(catalog.status, 200, msg=catalog.body)
  assert_true(
    @json.parse(catalog.body)
    is {
      "offers": [{ "model_alias": "hosted.fixture", .. }],
      "billing_projects": {
        "hosted.fixture": [{ "project_id": "hosted-http-project", .. }],
        ..
      },
      ..
    },
  )
  let key_intent : Json = {
    "key_id": intent.key_id,
    "project_id": intent.project_id,
    "display_name": "Hosted API",
    "scopes": Json(intent.scopes),
    "allowed_models": Json(intent.allowed_models),
    "expires_unix_ms": Json(intent.expires_unix_ms),
    "maximum_requests": Json(intent.maximum_requests),
  }
  let key = service.handle(
    Post,
    "/v1/portal/self/api-keys",
    enterprise_headers,
    key_intent.stringify(),
  )
  assert_eq(key.status, 201, msg=key.body)
  guard @json.parse(key.body) is { "secret": String(token), .. } else {
    fail("hosted key response omitted its secret")
  }
  // The loopback transport here is injected only by this package fixture.
  service.hosted_api.unwrap().runtimes[offer.model_alias] = fixture_runtime
  let listed = service.handle(
    Get,
    "/v1/models",
    { "Authorization": "Bearer " + token },
    "",
  )
  assert_eq(listed.status, 200)
  assert_true(
    @json.parse(listed.body) is { "data": [{ "id": "hosted.fixture", .. }], .. },
  )
  let inventory = service.handle(
    Get,
    "/v1/operator/hosted-api/offers",
    { "Authorization": "Bearer fixture-operator" },
    "",
  )
  assert_eq(inventory.status, 200)
  assert_true(inventory.body.contains("Fixture product"))
  for private in ["fixture-provider", "partner.invalid", "vendor/model-2"] {
    assert_false(inventory.body.contains(private))
  }
  let mut calls = 0
  @async.with_task_group(group => {
    group.spawn_bg(no_wait=true, () => {
      upstream.run_forever((_, body, connection) => {
        let value = @json.parse(body.read_all().text())
        assert_true(
          value is { "model": "vendor/model-2", "max_tokens": 32, .. },
        )
        calls += 1
        connection.send_response(200, "OK", extra_headers={})
        if value is { "stream": true, .. } {
          connection.write_string(
            "data: {\"choices\":[{\"delta\":{\"content\":\"stream-ok\"},\"finish_reason\":null}]}\n\ndata: [DONE]\n\n",
          )
        } else {
          connection.write_string(
            "{\"choices\":[{\"message\":{\"content\":\"json-ok\"},\"finish_reason\":\"stop\"}]}",
          )
        }
        connection.end_response()
      })
    })
    group.spawn_bg(no_wait=true, () => service.serve_on(entrance))
    let call = async fn(secret : String, reply_key : String, stream : Bool) {
      let client = @http.post_stream(
        "http://\{entrance.addr}/v1/chat/completions",
        headers={
          "Authorization": "Bearer " + secret,
          "Idempotency-Key": reply_key,
          "Content-Type": "application/json",
        },
      )
      defer client.close()
      let body : Json = {
        "model": offer.model_alias,
        "messages": [{ "role": "user", "content": "Fixture only" }],
        "stream": stream,
      }
      client.write(body)
      let head = client.end_request()
      (head.code, client.read_all().text())
    }
    for denied in [foreign, legacy, "fixture-static"] {
      let (status, _) = call(denied, "denied", false)
      assert_true(status == 401 || status == 403)
    }
    assert_eq(calls, 0)
    let (status, body) = call(token, "hosted-http-json", false)
    assert_eq(status, 200, msg=body)
    assert_true(body.contains("json-ok"))
    let (status, body) = call(token, "hosted-http-sse", true)
    assert_eq(status, 200, msg=body)
    assert_true(body.contains("stream-ok") && body.contains("data: [DONE]"))
    let (status, body) = call(token, "hosted-http-sse", true)
    assert_eq(status, 200, msg=body)
    assert_true(body.contains("stream-ok"))
    let (status, body) = call(token, "hosted-http-quota", false)
    assert_eq(status, 429, msg=body)
    assert_true(body.contains("QuotaExceeded"))
    assert_eq(calls, 2)
  })
  let result = commercial.snapshot(intent.organization_id)
  assert_eq(result.ledger_entries.length(), 2)
  assert_true(
    result.ledger_entries.all(entry => {
      entry.amount == offer.price_per_request &&
      entry.rate_card_version == offer.version
    }),
  )
  assert_true(result.usage_observations.all(usage => usage.node_id == ""))
  let operator = { "Authorization": "Bearer fixture-operator" }
  let stale = service.handle(
    Post,
    "/v1/operator/hosted-api/offers:state",
    operator,
    "{\"model_alias\":\"hosted.fixture\",\"expected_version\":\"older\",\"expected_state\":\"Published\",\"state\":\"Paused\"}",
  )
  assert_eq(stale.status, 409)
  let pause = service.handle(
    Post,
    "/v1/operator/hosted-api/offers:state",
    operator,
    "{\"model_alias\":\"hosted.fixture\",\"expected_version\":\"published-price-v1\",\"expected_state\":\"Published\",\"state\":\"Paused\"}",
  )
  assert_eq(pause.status, 200, msg=pause.body)
  let reopened = service.with_hosted_api(config, provider_credentials)
  assert_eq(
    reopened.hosted_api.unwrap().catalog.offer(offer.model_alias).unwrap().state,
    Paused,
  )
}
