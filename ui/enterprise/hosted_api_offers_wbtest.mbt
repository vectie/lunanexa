///|
#warnings("-alert_unstable")
test "MaaS renders only available third-party offers and keeps limits collapsed" {
  let base = { ..demo_state(), route: Models, }
  assert_false(render(base).contains("Third-party APIs"))
  assert_false(
    render({
      ..base,
      hosted_api_offers: Offers({ offers: [], billing_projects: Map([]), }),
    }).contains("Third-party APIs"),
  )
  let state = hosted_api_key_test_state()
  let catalog = hosted_api_offers_view(state, None).render_to_string()
  assert_true(catalog.contains("<summary>"))
  assert_false(catalog.contains("<details open"))
  assert_true(catalog.contains("<strong>Vendor Text</strong>"))
  assert_true(catalog.contains("<code>vendor.text</code>"))
  assert_true(catalog.contains("CNY 0.005 / successful request"))
  assert_true(catalog.contains("aria-label=\"Copy model ID · vendor.text\""))
  let parts = catalog.split("</summary>").to_array()
  assert_false(parts[0].contains("Concurrent requests"))
  assert_true(parts[1].contains("Concurrent requests"))
  assert_false(catalog.contains("Checkout"))
  assert_false(render({ ..state, route: Overview, }).contains("Vendor Text"))
}

///|
fn hosted_api_key_test_state() -> EnterpriseState {
  let offer : @commercial.HostedApiOffer = {
    offer_id: "vendor-text",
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
  {
    ..demo_state(),
    route: Models,
    project_id: "project-B",
    hosted_api_offers: Offers({
      offers: [offer],
      billing_projects: {
        "vendor.text": [
          { project_id: "project-A", display_name: "Research", },
          { project_id: "project-B", display_name: "Support", },
        ],
      },
    }),
  }
}

///|
#warnings("-alert_unstable")
test "a hosted key locks the model and selects granted projects without altering the current portal project" {
  let state = hosted_api_key_test_state()
  let catalog = hosted_api_offers_view(state, None).render_to_string()
  assert_true(catalog.contains(">Create key</button>"))
  let opened = state.update(CreateHostedApiKey("vendor.text"))
  assert_true(opened.api_key_issue_open)
  assert_true(api_key_issue_valid(opened))
  assert_eq(api_key_issue_project_id(opened), "project-B")
  assert_eq(api_key_allowed_models(opened), ["vendor.text"])
  assert_eq(opened.api_key_issue_draft.maximum_requests, 100L)
  let dialog = api_key_issue_dialog(opened, None).render_to_string()
  assert_true(dialog.contains("<code>vendor.text</code>"))
  assert_true(dialog.contains("CNY 0.005 / successful request"))
  assert_true(dialog.contains("<details class=\"api-key-advanced\">"))
  assert_true(dialog.contains("Research"))
  assert_true(dialog.contains("Support"))
  assert_false(dialog.contains("api-key-models"))
  let selected = opened.update(HostedApiBillingProjectChanged("project-A"))
  assert_eq(api_key_issue_project_id(selected), "project-A")
  assert_eq(selected.project_id, state.project_id)
  assert_true(
    selected.update(HostedApiBillingProjectChanged("other-company")) == selected,
  )
  assert_false(
    api_key_issue_valid(selected.update(ApiKeyMaximumRequestsChanged(0L))),
  )
  let cancelled = selected.update(CancelApiKeyIssue)
  assert_true(cancelled.hosted_api_key is None)
  assert_true(cancelled.api_key_issue_draft == state.api_key_issue_draft)
  assert_false(cancelled.api_key_issue_open)
}

///|
#warnings("-alert_unstable")
test "permission and project selection govern the hosted key button and form" {
  let state = hosted_api_key_test_state()
  let membership = { ..state.membership.unwrap(), roles: [LegalSigner], }
  let restricted = { ..state, membership: Some(membership), }
  assert_false(
    hosted_api_offers_view(restricted, None)
    .render_to_string()
    .contains(">Create key</button>"),
  )
  assert_true(
    restricted.update(CreateHostedApiKey("vendor.text")) == restricted,
  )
  let unselected = { ..state, project_id: "default-not-granted", }.update(
    CreateHostedApiKey("vendor.text"),
  )
  assert_eq(api_key_issue_project_id(unselected), "")
  assert_false(api_key_issue_valid(unselected))
  assert_true(
    api_key_issue_valid(
      unselected.update(HostedApiBillingProjectChanged("project-B")),
    ),
  )
  let offer = hosted_api_key_test_state().hosted_api_offers
  guard offer is Offers(catalog) else { fail("fixture requires a catalog") }
  let one = {
    ..catalog,
    billing_projects: {
      "vendor.text": [catalog.billing_projects["vendor.text"][0]],
    },
  }
  let unambiguous = { ..state, hosted_api_offers: Offers(one), }.update(
    CreateHostedApiKey("vendor.text"),
  )
  assert_eq(api_key_issue_project_id(unambiguous), "project-A")
  let departed = unambiguous.update(Navigate(AccountAccess))
  assert_true(departed.hosted_api_key is None)
  assert_eq(api_key_issue_project_id(departed), "project-B")
}

///|
#warnings("-alert_unstable")
test "an active hosted offer read failure offers a local Retry" {
  let state = { ..demo_state(), route: Models, hosted_api_offers: Unavailable, }
  let failed = hosted_api_offers_view(state, None).render_to_string()
  assert_true(failed.contains("role=\"alert\""))
  assert_true(failed.contains(">Retry</button>"))
  let pending = hosted_api_offers_view(
    state.update(RefreshHostedApiOffers),
    None,
  ).render_to_string()
  assert_true(pending.contains("Refreshing third-party APIs"))
  assert_true(pending.contains("disabled>Retry</button>"))
}

///|
#warnings("-alert_unstable")
test "the hosted key dialog rejects stale price, expiry and revoked project authority" {
  let state = hosted_api_key_test_state()
  let opened = state.update(CreateHostedApiKey("vendor.text"))
  guard opened.hosted_api_offers is Offers(catalog) else {
    fail("expected hosted catalog")
  }
  let offer = catalog.offers[0]
  let repriced = {
    ..catalog,
    offers: [
      {
        ..offer,
        price_per_request: { ..offer.price_per_request, minor_units: 10L, },
      },
    ],
  }
  let removed_project = { ..catalog, billing_projects: Map([]), }
  for newer in [repriced, removed_project] {
    let stale = { ..opened, hosted_api_offers: Offers(newer), }
    assert_false(api_key_issue_valid(stale))
    assert_true(
      api_key_issue_dialog(stale, None)
      .render_to_string()
      .contains("no longer current"),
    )
  }
  let expired = {
    ..opened,
    machine_access: {
      ..opened.machine_access,
      now_unix_ms: offer.effective_until_unix_ms,
    },
  }
  assert_false(api_key_issue_valid(expired))
  assert_true(
    hosted_api_offers_view(expired, None).render_to_string().contains("Expired"),
  )
  let reopened = { ..state, hosted_api_offers: Offers(repriced), }.update(
    CreateHostedApiKey("vendor.text"),
  )
  assert_true(api_key_issue_valid(reopened))
  assert_true(
    api_key_issue_dialog(reopened, None)
    .render_to_string()
    .contains("CNY 0.010"),
  )
}

///|
#warnings("-alert_unstable")
test "hosted API handoff offers only the matching paid key and does not run an inference probe" {
  let state = hosted_api_key_test_state()
  let membership = state.membership.unwrap()
  let key = {
    ..state.api_keys[0],
    organization_id: Some(membership.organization_id),
    tenant_ref: membership.tenant_ref,
    subject_ref: membership.subject_ref,
    project_id: Some("project-A"),
    allowed_models: ["vendor.text"],
    scopes: [Inference],
    display_name: "Paid research key",
    revoked_unix_ms: None,
    maximum_requests: 10L,
    consumed_requests: 1L,
    expires_unix_ms: 9999999999999L,
  }
  let connected = {
    ..state,
    api_keys: [
      key,
      { ..key, project_id: Some("other"), display_name: "Wrong project", },
      { ..key, maximum_requests: 0L, display_name: "Unmetered", },
      { ..key, consumed_requests: 10L, display_name: "Exhausted", },
    ],
  }
  let html = render(
    connected.update(ModelDesk(OpenSection(Vendor("vendor.text")))),
  )
  assert_false(
    hosted_api_offers_view(connected, None)
    .render_to_string()
    .contains("Paid research key"),
  )
  assert_true(html.contains("CNY 0.005 / successful request"))
  assert_false(html.contains("Test connection"))
  assert_true(html.contains("Paid research key"))
  assert_true(html.contains("/chat/completions"))
  assert_false(
    html.contains("Wrong project") ||
    html.contains("Unmetered") ||
    html.contains("Exhausted"),
  )
  assert_false(html.contains("Test vendor.text"))
}
