///|
test "only MaaS reads hosted offers, retries locally and rejects replies from prior companies" {
  let portal = @enterprise_ui.demo_state()
  let first = portal.organizations[0]
  let second = {
    ..first,
    organization: { ..first.organization, organization_id: "company-b", },
    membership: {
      ..first.membership,
      organization_id: "company-b",
      tenant_ref: "tenant-b",
    },
  }
  let base = {
    ..gateway_auth_test_model(),
    token: "lnxs_fixture",
    demo_mode: false,
    portal: { ..portal, route: Overview, organizations: [first, second], },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (ignored, _) = update(base, Portal(RefreshHostedApiOffers), emit)
  assert_true(ignored == base)
  let (loading, _) = update(base, Portal(Navigate(Models)), emit)
  assert_true(loading.portal.hosted_api_offers is Loading)
  let (failed, _) = update(
    loading,
    scoped_outcome(loading, HostedApiOffersLoaded(Err("HTTP 503 unavailable"))),
    emit,
  )
  assert_true(failed.portal.hosted_api_offers is Unavailable)
  assert_true(failed.portal.deliveries == loading.portal.deliveries)
  let (pending, _) = update(failed, Portal(RefreshHostedApiOffers), emit)
  assert_true(pending.portal.hosted_api_offers is Retrying)
  let (duplicate, _) = update(pending, Portal(RefreshHostedApiOffers), emit)
  assert_true(duplicate == pending)
  let empty : @enterprise_ui.HostedApiOfferCatalog = {
    offers: [],
    billing_projects: Map([]),
  }
  let old = scoped_outcome(pending, HostedApiOffersLoaded(Ok(empty)))
  let (switched, _) = update(
    pending,
    Portal(SelfService(SelectOrganization("company-b"))),
    emit,
  )
  assert_true(switched.portal.hosted_api_offers is NotRequested)
  assert_true(switched.connecting)
  let (ignored, _) = update(switched, old, emit)
  assert_true(ignored == switched)
  let (ready, _) = update(pending, old, emit)
  assert_true(ready.portal.hosted_api_offers == Offers(empty))
}

///|
fn hosted_api_test_offer() -> @commercial.HostedApiOffer {
  {
    offer_id: "vendor",
    version: "v1",
    model_alias: "vendor.text",
    display_name: "Vendor Text",
    publisher: "Vendor",
    state: Published,
    price_per_request: { minor_units: 5L, currency: "CNY", scale: 3, },
    effective_from_unix_ms: 1L,
    effective_until_unix_ms: 9999999999999L,
    maximum_input_bytes: 65536,
    maximum_output_tokens: 4096,
    maximum_concurrent_requests: 2,
  }
}

///|
test "hosted customer API decoding preserves exact prices and authorized billing projects" {
  let published = hosted_api_test_offer()
  let paused = {
    ..published,
    offer_id: "paused",
    model_alias: "paused.text",
    state: Paused,
  }
  let projects : Array[Json] = [
    { "project_id": "project-B", "display_name": "Research" },
  ]
  let response : Json = {
    "offers": Json([published, paused]),
    "billing_projects": { "vendor.text": Json(projects) },
  }
  let catalog = decode_hosted_api_offers(response.stringify())
  assert_eq(catalog.offers.map(offer => offer.model_alias), ["vendor.text"])
  assert_eq(catalog.offers[0].price_per_request.minor_units, 5L)
  assert_eq(catalog.billing_projects["vendor.text"][0].project_id, "project-B")
  let older : Json = { "offers": Json([published]) }
  assert_true(
    decode_hosted_api_offers(older.stringify()).billing_projects.is_empty(),
  )
}

///|
#warnings("-alert_unstable")
test "a hosted key uses its granted project and offers a copyable OpenAI first call" {
  let portal = {
    ..@enterprise_ui.demo_state(),
    route: Models,
    hosted_api_offers: Offers({
      offers: [{ ..hosted_api_test_offer(), maximum_output_tokens: 16, }],
      billing_projects: {
        "vendor.text": [
          { project_id: "project-hosted", display_name: "Hosted", },
        ],
      },
    }),
  }
  let model = { ..gateway_auth_test_model(), token: "lnxs_fixture", portal, }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (opened, cmd) = update(
    model,
    Portal(CreateHostedApiKey("vendor.text")),
    emit,
  )
  debug_inspect(cmd, content="[]")
  assert_true(opened.portal.api_key_issue_open)
  assert_false(opened.portal.loading)
  assert_eq(opened.portal.project_id, portal.project_id)
  let intent = portal_api_key_issue_intent(opened.portal, "fixture-key", 1000L)
  assert_eq(intent.project_id, "project-hosted")
  assert_eq(intent.allowed_models, ["vendor.text"])
  assert_eq(intent.scopes, [ModelList, Inference])
  assert_eq(intent.maximum_requests, 100L)
  assert_eq(
    intent.expected_hosted_offer.map(offer => offer.maximum_output_tokens),
    Some(16),
  )
  let (submitting, _) = update(opened, Portal(SubmitApiKeyIssue), emit)
  assert_true(submitting.portal.loading)
  let attempt = submitting.pending_api_key_issue.unwrap()
  let (quote_changed, _) = update(
    submitting,
    scoped_outcome(
      submitting,
      ApiKeyIssueCompleted(attempt.intent.key_id, KeyIssueOfferChanged),
    ),
    emit,
  )
  assert_false(quote_changed.portal.api_key_issue_open)
  assert_false(quote_changed.portal.loading)
  assert_true(quote_changed.portal.hosted_api_offers is Retrying)
  assert_true(
    quote_changed.portal.error_message
    .unwrap()
    .contains("billing project has changed"),
  )
  let issued : @enterprise_ui.IssuedApiKeyView = {
    credential: { ..portal.api_keys[0], allowed_models: intent.allowed_models, },
    secret: "fixture-only-secret",
    api_base_url: None,
    trial_id: None,
  }
  let (completed, _) = update(
    {
      ..submitting,
      portal: { ..submitting.portal, hosted_api_offers: Unavailable, },
    },
    scoped_outcome(
      opened,
      ApiKeyIssueCompleted(attempt.intent.key_id, KeyIssueAccepted(issued)),
    ),
    emit,
  )
  assert_false(completed.portal.api_key_issue_open)
  let value = completed.portal.one_time_api_key_secret.unwrap()
  let example = @enterprise_ui.api_key_first_call_example(
    completed.portal,
    value,
  )
  assert_true(example.contains("/user/v1/chat/completions"))
  assert_true(example.contains("\"model\":\"vendor.text\""))
  assert_true(example.contains("\"max_tokens\":16"))
  assert_false(example.contains("fixture-only-secret"))
  assert_false(example.contains("/v1/workloads"))
  assert_false(example.contains("memory_mib"))
  let html = @enterprise_ui.render(completed.portal)
  assert_true(html.contains("/user/v1/chat/completions"))
  assert_true(html.contains("Set API_KEY in your terminal"))
  assert_false(html.contains("jq"))
}
