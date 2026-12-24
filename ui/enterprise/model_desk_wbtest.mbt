///|
fn desk_fixture() -> EnterpriseState {
  let base = demo_state()
  let profile : ClientLimits = {
    input_bytes: 4194304,
    independent_input_tokens: None,
    output_tokens: 32768,
    context: 524288,
    revision: Some("1111111111111111"),
    image: false,
    tools: Some(true),
  }
  let model : ExternalModelServiceView = {
    model_alias: "example.chat",
    service_id: "reserved",
    state: "Running",
    ready: true,
    context_window_tokens: Some(profile.context),
    connection: Some(profile),
    can_stop: true,
    can_switch: true,
    transition: None,
    restore: None,
  }
  let other : SharedTrialSlotOption = {
    node_id: "shared",
    node_label: "shared",
    model_alias: model.model_alias,
    model_name: "Example Chat",
    kind: "Text",
    node_online: true,
    service_responding: true,
    public_url: "",
    shared: true,
    request_limit: "none",
    connection: Some({
      ..profile,
      revision: Some("2222222222222222"),
      image: true,
      context: 131072,
    }),
  }
  let key = {
    ..base.api_keys[0],
    standard_rate: Some({
      price: "CNY 0.005",
      valid_until_unix_ms: 9999999999999L,
    }),
    display_name: "Research",
    allowed_models: [model.model_alias],
    model_sources: Some(source_for_model(model.model_alias, "company")),
    maximum_requests: 0L,
  }
  let shared = {
    ..key,
    key_id: "shared-key",
    display_name: "Public project",
    model_sources: Some(source_for_model(model.model_alias, "shared")),
  }
  {
    ..base,
    route: Models,
    api_keys: [key, shared],
    trial: None,
    membership: base.membership.map(membership => {
      ..membership,
      roles: [Developer],
    }),
    deliveries: {
      ..base.deliveries,
      loaded: true,
      external_model: Some(model),
      shared_models: [model],
      options: { reservations: [], templates: [], shared_trials: [other], },
    },
  }
}

///|
test "one selected service, one client configuration and only compatible keys" {
  let state = desk_fixture().update(ModelDesk(ChooseClient(WorkBuddy)))
  let html = render(state)
  assert_eq(html.split("class=\"connection-sheet\"").to_array().length(), 2)
  for
    field in [
      "507904", "16384", "Image input off", "Research", "Test connection", "#workbuddy",
      "CNY 0.005",
    ] {
    assert_true(html.contains(field), msg=field)
  }
  for
    field in [
      "Manage deployment", "Select a key", "Public project", "Image input on", "Multimodal:",
    ] {
    assert_false(html.contains(field), msg=field)
  }
  assert_false(
    html
    .split("lnx_")
    .drop(1)
    .any(t => t.length() >= 64 && t[:64].all(c => c.is_ascii_hexdigit())),
  )
  let shared = state.update(ModelDesk(OpenSection(PublicModel("example.chat"))))
  let public_html = render(shared)
  assert_true(
    public_html.contains("Image input on") && public_html.contains("114688"),
  )
  assert_true(public_html.contains("Public project"))
  assert_false(public_html.contains("507904"))
  let qr = shared.update(ModelDesk(ShowQr("example.chat", true)))
  let foreign = qr.update(UseSavedKeyForConnectionQr(state.api_keys[0].key_id))
  assert_true(foreign.api_key_secret_request is None)
  let pending = qr.update(UseSavedKeyForConnectionQr("shared-key"))
  assert_eq(pending.api_key_secret_request, Some("shared-key"))
  let back = pending.update(ModelDesk(BackToList))
  assert_false(back.model_desk.detail)
  assert_true(
    back.model_connection_import is None && back.api_key_secret_request is None,
  )
  assert_true(
    back.api_key_secret_generation > pending.api_key_secret_generation,
  )
  let reserved = back.update(Delivery(SelectSharedModel("reserved")))
  assert_true(reserved.model_desk.detail)
  assert_true(render(reserved).contains("507904"))
  let catalog = reserved.update(ModelDesk(OpenSection(Discover)))
  assert_false(catalog.update(ModelDesk(MyModels)).model_desk.detail)
  let trae = render(reserved.update(ModelDesk(ChooseClient(Trae))))
  assert_true(trae.contains("Multimodal: off") && trae.contains("#trae"))
  assert_false(trae.contains("507904"))
}

///|
test "several projects require a choice and real client receipts are release specific" {
  let state = desk_fixture()
  let key = {
    ..state.api_keys[0],
    recent_calls: Some({
      "example.chat": {
        revision: "1111111111111111",
        completed_unix_ms: 1700000000000L,
      },
    }),
  }
  let second = {
    ..key,
    key_id: "second",
    project_id: Some("different"),
    recent_calls: None,
  }
  let choose = { ..state, api_keys: [key, second], }
  let html = render(choose)
  assert_true(html.contains("Select a key") && html.contains("different"))
  assert_false(html.contains("Test connection"))
  let selected = choose.update(ModelDesk(ChooseKey(key.key_id)))
  assert_true(render(selected).contains("Last successful client call"))
  let other = selected.update(ModelDesk(ChooseKey("second")))
  assert_false(render(other).contains("Last successful client call"))
  let model = selected.deliveries.external_model.unwrap()
  let changed = {
    ..model,
    connection: model.connection.map(p => {
      ..p,
      revision: Some("3333333333333333"),
    }),
  }
  let after = {
    ..selected,
    deliveries: {
      ..selected.deliveries,
      external_model: Some(changed),
      shared_models: [changed],
    },
  }
  assert_false(render(after).contains("Last successful client call"))
  let platform = {
    ..other,
    company_probe: Some({
      key_id: "second",
      model: "example.chat",
      revision: "1111111111111111",
      passed: true,
      retry_stream: false,
      summary: "Chat ✓ · SSE ✓",
      case_ref: "",
    }),
  }
  let result = render(platform)
  assert_true(result.contains("Platform test passed"))
  assert_false(result.contains("Last successful client call"))
  let legacy = { ..model, connection: None, }
  let unversioned = {
    ..platform,
    deliveries: {
      ..platform.deliveries,
      external_model: Some(legacy),
      shared_models: [legacy],
    },
    company_probe: platform.company_probe.map(p => {
      ..p,
      revision: "",
      summary: "Chat and stream passed · release unknown",
    }),
  }
  let direct = render(unversioned)
  assert_true(direct.contains("release unknown"))
  assert_false(direct.contains("Platform test passed"))
  assert_false(direct.contains("Last successful client call"))
  assert_false(
    render({ ..platform, company_probe: unversioned.company_probe, }).contains(
      "release unknown",
    ),
  )
  assert_false(
    render(platform.update(ModelDesk(ChooseKey(key.key_id)))).contains(
      "Platform test passed",
    ),
  )
  let revoked = {
    ..selected,
    api_keys: [{ ..key, revoked_unix_ms: Some(1L), }, second],
  }
  assert_false(render(revoked).contains("Test connection"))
  assert_true(render(revoked).contains("Select a key"))
  let cleared = clear_organization_data(platform)
  assert_true(
    cleared.company_probe is None && cleared.model_desk.key_id is None,
  )
}
