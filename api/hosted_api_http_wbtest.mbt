///|
async test "licensed hosted offers serve scoped OpenAI JSON and streams without a node" {
  guard @env.get_env_var("LUNANEXA_TEST_DATABASE_URL") is Some(url) else {
    return
  }
  exercise_hosted_supplier(url, None)
}

///|
async test "configured HTTPS supplier serves scoped paid JSON and streams" {
  match
    (
      @env.get_env_var("LUNANEXA_FIXTURE_TLS_CERT"),
      @env.get_env_var("LUNANEXA_FIXTURE_TLS_KEY"),
    ) {
    (None, None) => ()
    (Some(certificate), Some(key)) => {
      guard @env.get_env_var("LUNANEXA_TEST_DATABASE_URL") is Some(url) else {
        fail(
          "HTTPS supplier fixture requires its disposable PostgreSQL database",
        )
      }
      @async.with_timeout(30000, () => {
        exercise_hosted_supplier(url, Some((certificate, key)))
      })
    }
    _ => fail("HTTPS supplier fixture requires both its certificate and key")
  }
}

///|
async fn exercise_hosted_supplier(
  url : String,
  certificate_files : (String, String)?,
) -> Unit {
  billing_fixture_database_mutex.acquire()
  defer billing_fixture_database_mutex.release()
  let paid_requests = 4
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
  commercial.add_project({
    project_id: "hosted-ungranted-project",
    organization_id: "hosted-http-org",
    cost_center_id: "hosted-http-center",
    display_name: "Unlicensed project",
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
    maximum_requests: paid_requests.to_int64(),
  }
  let foreign = access.issue(
      { ..intent, key_id: "foreign-key", tenant_ref: "another-tenant", },
      now,
    ).secret
  let legacy = access.issue(
      { ..intent, key_id: "legacy-key", allowed_models: [], },
      now,
    ).secret
  let ungranted = access.issue(
      {
        ..intent,
        key_id: "ungranted-key",
        project_id: "hosted-ungranted-project",
      },
      now,
    ).secret
  let upstream = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  defer upstream.close()
  let supplier_tls = match certificate_files {
    Some((certificate, key)) =>
      Some(
        (
          @socket.TcpServer(@socket.Addr::parse("127.0.0.1:0")),
          certificate,
          key,
        ),
      )
    None => None
  }
  defer (if supplier_tls is Some((listener, _, _)) { listener.close() })
  let entrance = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  defer entrance.close()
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
    version: "published-price-\{now}",
    model_alias: "hosted.fixture",
    display_name: "Fixture product",
    publisher: "Fixture publisher",
    state: Draft,
    price_per_request: @commercial.money(1L, "CNY", 2),
    effective_from_unix_ms: now,
    effective_until_unix_ms: now + 60000L,
    maximum_input_bytes: 4096,
    maximum_output_tokens: 32,
    maximum_concurrent_requests: 2,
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
        api_base: match supplier_tls {
          Some((listener, _, _)) =>
            "https://localhost:\{listener.addr.port()}/private/v1"
          None => "https://partner.invalid/private/v1"
        },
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
  let base = ApiService::new(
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
  let operator = { "Authorization": "Bearer fixture-operator" }
  let publish : Json = {
    "model_alias": offer.model_alias,
    "expected_version": offer.version,
    "expected_state": "Draft",
    "expected_offer": Json(offer),
    "state": "Published",
  }
  let unbound = base.with_hosted_api({ ..config, upstreams: [], }, Map([]))
  let refused = unbound.handle(
    Post,
    "/v1/operator/hosted-api/offers:state",
    operator,
    publish.stringify(),
  )
  assert_eq(refused.status, 409, msg=refused.body)
  assert_true(refused.body.contains("HostedApiOfferStateUnavailable"))
  let service = base.with_hosted_api(config, provider_credentials)
  service.persist_commercial_state()
  let enterprise_headers = {
    "Authorization": "Bearer fixture-static",
    "X-LunaNexa-Subject": intent.subject_ref,
    "X-LunaNexa-Organization": intent.organization_id,
  }
  let draft = service.handle(
    Get,
    "/v1/portal/self/hosted-api/offers",
    enterprise_headers,
    "",
  )
  assert_eq(draft.status, 200, msg=draft.body)
  assert_true(@json.parse(draft.body) is { "offers": [], .. })
  let stale_price = {
    ..offer,
    price_per_request: { ..offer.price_per_request, minor_units: 3L, },
  }
  let stale_publish : Json = {
    "model_alias": offer.model_alias,
    "expected_version": offer.version,
    "expected_state": "Draft",
    "expected_offer": Json(stale_price),
    "state": "Published",
  }
  let rejected = service.handle(
    Post,
    "/v1/operator/hosted-api/offers:state",
    operator,
    stale_publish.stringify(),
  )
  assert_eq(rejected.status, 409, msg=rejected.body)
  assert_true(rejected.body.contains("HostedApiOfferChanged"))
  assert_eq(
    service.hosted_api.unwrap().catalog.offer(offer.model_alias),
    Some(offer),
  )
  let published = service.handle(
    Post,
    "/v1/operator/hosted-api/offers:state",
    operator,
    publish.stringify(),
  )
  assert_eq(published.status, 200, msg=published.body)
  assert_true(
    @json.parse(published.body)
    is {
      "offers": [{ "state": "Published", .. }],
      "configured_models": ["hosted.fixture"],
      ..
    },
  )
  let replay = service.handle(
    Post,
    "/v1/operator/hosted-api/offers:state",
    operator,
    publish.stringify(),
  )
  assert_eq(replay.status, 200, msg=replay.body)
  let restarted = base.with_hosted_api(config, provider_credentials)
  assert_eq(
    restarted.hosted_api.unwrap().catalog.offer(offer.model_alias),
    Some({ ..offer, state: Published, }),
  )
  let revised_config = { ..config, offers: [stale_price], }
  let revised = base.with_hosted_api(revised_config, provider_credentials)
  assert_eq(
    revised.hosted_api.unwrap().catalog.offer(offer.model_alias),
    Some(stale_price),
  )
  let revised_catalog = revised.handle(
    Get,
    "/v1/portal/self/hosted-api/offers",
    enterprise_headers,
    "",
  )
  assert_eq(revised_catalog.status, 200, msg=revised_catalog.body)
  assert_true(@json.parse(revised_catalog.body) is { "offers": [], .. })
  let disconnected = base.with_hosted_api({ ..config, upstreams: [], }, Map([]))
  assert_eq(
    disconnected.hosted_api.unwrap().catalog.offer(offer.model_alias),
    Some(offer),
  )
  let rejected_replay = service.handle(
    Post,
    "/v1/operator/hosted-api/offers:state",
    operator,
    stale_publish.stringify(),
  )
  assert_eq(rejected_replay.status, 409, msg=rejected_replay.body)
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
    "expected_hosted_offer": Json({ ..offer, state: Published, }),
  }
  let published_terms = { ..offer, state: Published, }
  let changed_price = {
    ..published_terms,
    price_per_request: @commercial.money(2L, "CNY", 2),
  }
  guard key_intent is Object(fields) else { fail("expected key intent") }
  for
    expected in [
      { ..published_terms, version: "previous-version", },
      changed_price,
      { ..published_terms, state: Paused, },
      { ..published_terms, maximum_output_tokens: 16, },
    ] {
    let stale_intent = fields.copy()
    stale_intent["expected_hosted_offer"] = Json(expected)
    let rejected = service.handle(
      Post,
      "/v1/portal/self/api-keys",
      enterprise_headers,
      Json::object(stale_intent).stringify(),
    )
    assert_eq(rejected.status, 409, msg=rejected.body)
    assert_true(rejected.body.contains("HostedApiOfferChanged"))
  }
  let denied_issue = service.handle(
    Post,
    "/v1/portal/self/api-keys",
    enterprise_headers,
    key_intent
    .stringify()
    .replace(old=intent.project_id, new="hosted-ungranted-project"),
  )
  assert_eq(denied_issue.status, 409)
  assert_true(denied_issue.body.contains("HostedApiOfferChanged"))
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
  if supplier_tls is None {
    // The regular PostgreSQL test needs no TLS setup or openssl executable.
    service.hosted_api.unwrap().runtimes[offer.model_alias] = fixture_runtime
  }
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
  for
    private in [
      "fixture-provider", "partner.invalid", "localhost:", "vendor/model-2",
    ] {
    assert_false(inventory.body.contains(private))
  }
  let mut calls = 0
  let respond = fn(path : String, authorization : String?, value : Json) raise {
    let expected_path = if supplier_tls is Some(_) {
      "/private/v1/chat/completions"
    } else {
      "/v1/chat/completions"
    }
    assert_eq(path, expected_path)
    assert_eq(authorization, Some("Bearer fixture-provider-key"))
    assert_true(value is { "model": "vendor/model-2", "max_tokens": 32, .. })
    calls += 1
    if value is { "stream": true, .. } {
      (
        "text/event-stream", "data: {\"choices\":[{\"delta\":{\"content\":\"stream-ok\"},\"finish_reason\":null}]}\n\ndata: [DONE]\n\n",
      )
    } else {
      (
        "application/json", "{\"choices\":[{\"message\":{\"content\":\"json-ok\"},\"finish_reason\":\"stop\"}]}",
      )
    }
  }
  @async.with_task_group(group => {
    match supplier_tls {
      Some((listener, certificate, key)) =>
        group.spawn_bg(no_wait=true, () => {
          serve_https_supplier_fixture(listener, certificate, key, respond)
        })
      None =>
        group.spawn_bg(no_wait=true, () => {
          upstream.run_forever((request, body, connection) => {
            let (content_type, response) = respond(
              request.path,
              request.headers.get("authorization"),
              @json.parse(body.read_all().text()),
            )
            connection.send_response(200, "OK", extra_headers={
              "Content-Type": content_type,
            })
            connection.write_string(response)
            connection.end_response()
          })
        })
    }
    group.spawn_bg(no_wait=true, () => service.serve_on(entrance))
    let call = async fn(secret : String, reply_key : String?, stream : Bool) {
      let headers : Map[@http.CaseInsensitiveString, String] = {
        "Authorization": "Bearer " + secret,
        "Content-Type": "application/json",
      }
      if reply_key is Some(key) {
        headers["Idempotency-Key"] = key
      }
      let client = @http.post_stream(
        "http://\{entrance.addr}/v1/chat/completions",
        headers~,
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
    for denied in [foreign, legacy, ungranted, "fixture-static"] {
      let (status, _) = call(denied, Some("denied"), false)
      assert_true(status == 401 || status == 403)
    }
    assert_eq(calls, 0)
    let (status, body) = call(token, Some("hosted-http-json"), false)
    assert_eq(status, 200, msg=body)
    assert_true(body.contains("json-ok"))
    assert_false(
      body.contains("vendor/model-2") || body.contains("fixture-provider"),
    )
    let (status, body) = call(token, Some("hosted-http-sse"), true)
    assert_eq(status, 200, msg=body)
    assert_true(body.contains("stream-ok") && body.contains("data: [DONE]"))
    let independent_first = group.spawn(() => call(token, None, false))
    let independent_second = group.spawn(() => call(token, None, false))
    let (first_status, first_body) = independent_first.wait()
    let (second_status, second_body) = independent_second.wait()
    assert_eq(first_status, 200, msg=first_body)
    assert_eq(second_status, 200, msg=second_body)
    guard @json.parse(first_body) is { "id": String(first_id), .. } &&
      @json.parse(second_body) is { "id": String(second_id), .. } else {
      fail("each independent reply must carry an ID")
    }
    assert_not_eq(first_id, second_id)
    assert_true(
      first_body.contains("json-ok") && second_body.contains("json-ok"),
    )
    assert_eq(calls, paid_requests)
    let (status, body) = call(token, Some("hosted-http-sse"), true)
    assert_eq(status, 200, msg=body)
    assert_true(body.contains("stream-ok"))
    let (status, body) = call(token, Some("hosted-http-json"), false)
    assert_eq(status, 200, msg=body)
    assert_true(body.contains("json-ok"))
    let (status, body) = call(token, Some("hosted-http-quota"), false)
    assert_eq(status, 429, msg=body)
    assert_true(body.contains("QuotaExceeded"))
    assert_eq(calls, paid_requests)
  })
  let result = commercial.snapshot(intent.organization_id)
  assert_eq(result.ledger_entries.length(), paid_requests)
  assert_true(
    result.ledger_entries.all(entry => {
      entry.amount == offer.price_per_request &&
      entry.rate_card_version == offer.version
    }),
  )
  let persisted = database
    .load_snapshot("commercial", @commercial.snapshot_schema_version)
    .unwrap()
  let after_reload = @commercial.CommercialStore::from_durable_snapshot(
    @json.from_json(@json.parse(persisted)),
  )
  assert_eq(after_reload.snapshot(intent.organization_id), result)
  assert_eq(result.usage_observations.length(), paid_requests)
  assert_true(
    result.usage_observations.all(usage => {
      usage.node_id == "" &&
      usage.project_id == intent.project_id &&
      usage.meter == @commercial.HOSTED_API_REQUEST_METER &&
      usage.quantity == 1L &&
      usage.unit == "request"
    }),
  )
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
    (
      {
        "model_alias": offer.model_alias,
        "expected_version": offer.version,
        "expected_state": "Published",
        "state": "Paused",
      } : Json).stringify(),
  )
  assert_eq(pause.status, 200, msg=pause.body)
  guard @json.parse(pause.body) is { "posted_charges": [row], .. } else {
    fail("operator settlement missing")
  }
  let posted : @commercial.HostedCharges = @json.from_json(row)
  assert_eq(posted.calls, paid_requests.to_int64())
  assert_eq(posted.matched, posted.calls)
  assert_eq(posted.statement.unwrap().net, posted.amount)
  assert_eq(posted.statement.unwrap().period.length(), 7)
  assert_eq(posted.amount, @commercial.money(4L, "CNY", 2))
  assert_eq(posted.version, offer.version)
  let old_offer_issue = service.handle(
    Post,
    "/v1/portal/self/api-keys",
    enterprise_headers,
    key_intent.stringify().replace(old=intent.key_id, new="paused-offer-key"),
  )
  assert_eq(old_offer_issue.status, 409, msg=old_offer_issue.body)
  assert_true(old_offer_issue.body.contains("HostedApiOfferChanged"))
  let hidden = service.handle(
    Get,
    "/v1/portal/self/hosted-api/offers",
    enterprise_headers,
    "",
  )
  assert_eq(hidden.status, 200, msg=hidden.body)
  assert_true(@json.parse(hidden.body) is { "offers": [], .. })
  assert_false(hidden.body.contains("posted_charges"))
  let reopened = service.with_hosted_api(config, provider_credentials)
  assert_eq(
    reopened.hosted_api.unwrap().catalog.offer(offer.model_alias).unwrap().state,
    Paused,
  )
  let revised_after_pause = service.with_hosted_api(
    revised_config, provider_credentials,
  )
  assert_eq(
    revised_after_pause.hosted_api.unwrap().catalog.offer(offer.model_alias),
    Some({ ..stale_price, state: Paused, }),
  )
  let paused_key = reopened.handle(
    Get,
    "/v1/models",
    { "Authorization": "Bearer " + token },
    "",
  )
  assert_eq(paused_key.status, 200, msg=paused_key.body)
  assert_true(@json.parse(paused_key.body) is { "data": [], .. })
  let ended = @async.now() + 1L
  @async.with_timeout(1000, () => {
    while @async.now() < ended {
      @async.sleep(1)
    }
  })
  let period : Json = {
    "period_id": "hosted-http-statement",
    "organization_id": intent.organization_id,
    "started_unix_ms": Json(now),
    "ended_unix_ms": Json(ended),
    "billing_timezone": "UTC",
    "currency": "CNY",
    "scale": 2,
    "finalized_by": "fixture-finance",
    "finalized_unix_ms": Json(ended),
  }
  let closed = reopened.handle(
    Post,
    "/v1/commercial/periods:finalize",
    operator,
    period.stringify(),
  )
  assert_eq(closed.status, 201, msg=closed.body)
  let statement : @commercial.FinalizedPeriod = @json.from_json(
    @json.parse(closed.body),
  )
  assert_eq(statement.organization_id, intent.organization_id)
  assert_eq(statement.entry_ids.length(), paid_requests)
  assert_eq(statement.total, @commercial.money(4L, "CNY", 2))
  let restored = @commercial.CommercialStore::from_durable_snapshot(
    @json.from_json(
      @json.parse(
        database
        .load_snapshot("commercial", @commercial.snapshot_schema_version)
        .unwrap(),
      ),
    ),
  )
  assert_eq(restored.snapshot(intent.organization_id).finalized_periods, [
    statement,
  ])
  let republished = revised_after_pause.handle(
    Post,
    "/v1/operator/hosted-api/offers:state",
    operator,
    (
      {
        "model_alias": offer.model_alias,
        "expected_version": offer.version,
        "expected_state": "Paused",
        "expected_offer": Json({ ..stale_price, state: Paused, }),
        "state": "Published",
      } : Json).stringify(),
  )
  assert_eq(republished.status, 200, msg=republished.body)
  let restarted_with_revision = base.with_hosted_api(
    revised_config, provider_credentials,
  )
  assert_eq(
    restarted_with_revision.hosted_api.unwrap().catalog.offer(offer.model_alias),
    Some({ ..stale_price, state: Published, }),
  )
  let legacy_override : Map[String, Json] = Map([])
  legacy_override[offer.model_alias] = {
    "offer_id": offer.offer_id,
    "offer_version": offer.version,
    "state": "Published",
  }
  database.save_opaque_snapshot(
    "hosted_api_offers",
    hosted_offers_snapshot_schema,
    Json(legacy_override).stringify(),
  )
  let legacy_restart = base.with_hosted_api(config, provider_credentials)
  assert_eq(
    legacy_restart.hosted_api.unwrap().catalog.offer(offer.model_alias),
    Some({ ..offer, state: Published, }),
  )
}

///|
#warnings("-alert_internal")
async fn serve_https_supplier_fixture(
  listener : @socket.TcpServer,
  certificate : String,
  key : String,
  respond : (String, String?, Json) -> (String, String) raise,
) -> Unit {
  // The fixed local fixture only accepts the requests made by this test's
  // configured runtime. No proxy or injected runtime stands in for HTTPS.
  listener.run_forever(allow_failure=false, (tcp, _) => {
    let tls = @tls.Tls::server(
      tcp,
      private_key_file=key,
      private_key_type=PEM,
      certificate_file=certificate,
      certificate_type=PEM,
    ) catch {
      @tls.ConnectionClosed => return
      error => fail("fixture TLS handshake failed: \{Repr(error)}")
    }
    defer tls.close()
    let header = tls.read_until("\r\n\r\n") catch {
      @tls.ConnectionClosed => return
      error =>
        fail("fixture could not read HTTPS request headers: \{Repr(error)}")
    }
    guard header is Some(head) && head.length() <= 8192 else {
      fail("the supplier fixture expected HTTP headers")
    }
    let lines = head.split("\r\n")
    guard lines.next() is Some(request_line) &&
      request_line.split(" ").to_array() is ["POST", path, "HTTP/1.1"] else {
      fail("the supplier fixture expected an HTTP POST")
    }
    let mut length = 0
    let mut authorization = None
    for view in lines {
      let line = view.to_owned()
      let lower = line.to_lower()
      if lower.has_prefix("content-length: ") {
        length = @string.parse_int(
          line["content-length: ".length():].to_owned(),
        )
      }
      if lower.has_prefix("authorization: ") {
        authorization = Some(line["authorization: ".length():].to_owned())
      }
    }
    guard length > 0 && length <= 8192 else {
      fail("unexpected fixture body length")
    }
    let bytes = tls.read_exactly(length) catch {
      error => fail("fixture could not read HTTPS request body: \{Repr(error)}")
    }
    let body = @json.parse(@utf8.decode(bytes))
    let (content_type, response) = respond(path.to_owned(), authorization, body)
    tls.write(
      "HTTP/1.1 200 OK\r\nContent-Type: \{content_type}\r\nContent-Length: \{@utf8.encode(response).length()}\r\nConnection: close\r\n\r\n\{response}",
    ) catch {
      error => fail("fixture could not write HTTPS response: \{Repr(error)}")
    }
  })
}
