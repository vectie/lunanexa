///|
fn progress_test_model(
  service : @enterprise_ui.ExternalModelServiceView,
) -> AppModel {
  let portal = @enterprise_ui.demo_state()
  {
    ..gateway_auth_test_model(),
    token: "lnxs_fixture",
    demo_mode: false,
    portal: {
      ..portal,
      route: Models,
      deliveries: {
        ..portal.deliveries,
        external_model: Some(service),
        shared_models: [service],
      },
    },
  }
}

///|
#warnings("-alert_unstable")
test "MaaS transition polls preserve delivery state and discard obsolete scope and timers" {
  let now = current_unix_ms()
  let starting = {
    ..company_model_action_fixture("company-model", "Stopped"),
    transition: Some({ kind: Starting, deadline_unix_ms: now + 60000L, }),
  }
  let model = progress_test_model(starting)
  let org = model.portal.selected_organization_id
  let poll = model.portal.deliveries.poll_generation
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  assert_true(model.company_model_action_allowed(RequestStopExternal))
  assert_false(model.company_model_action_allowed(RequestStartExternal))
  let due = CompanyModelPollDue(model.session_generation, org, poll)
  let (reading, _) = update(model, due, emit)
  assert_eq(reading.portal.deliveries.poll_generation, poll + 1L)
  assert_false(reading.portal.deliveries.loading)
  let (duplicate, cmd) = update(reading, due, emit)
  assert_true(duplicate == reading)
  debug_inspect(cmd, content="[]")

  let stopping = {
    ..starting,
    state: "Running",
    ready: false,
    transition: Some({ kind: Stopping, deadline_unix_ms: now + 60000L, }),
  }
  let stopped = { ..starting, transition: None, }
  let result = CompanyModelsObserved(
    model.session_generation,
    org,
    poll + 1L,
    Ok([stopping]),
  )
  for
    invalid in [
      { ..reading, session_generation: reading.session_generation + 1L, },
      {
        ..reading,
        portal: {
          ..reading.portal,
          selected_organization_id: Some("other-company"),
        },
      },
      { ..reading, portal: { ..reading.portal, route: DesktopIde, }, },
    ] {
    let (ignored, cmd) = update(invalid, result, emit)
    assert_true(ignored == invalid)
    debug_inspect(cmd, content="[]")
  }
  let (updated, _) = update(reading, result, emit)
  assert_true(updated.portal.deliveries.external_model == Some(stopping))
  assert_true(
    updated.portal.deliveries.options == reading.portal.deliveries.options,
  )
  assert_true(
    updated.portal.deliveries.operations == reading.portal.deliveries.operations,
  )
  assert_false(updated.company_model_action_allowed(RequestStopExternal))

  let (settling, _) = update(
    updated,
    CompanyModelPollDue(model.session_generation, org, poll + 2L),
    emit,
  )
  let (settled, cmd) = update(
    settling,
    CompanyModelsObserved(
      model.session_generation,
      org,
      poll + 3L,
      Ok([stopped]),
    ),
    emit,
  )
  assert_true(settled.company_model_action_allowed(RequestStartExternal))
  debug_inspect(cmd, content="[]")

  let expired = progress_test_model({
    ..starting,
    transition: Some({ kind: Starting, deadline_unix_ms: now - 1L, }),
  })
  let (displayed, cmd) = handle_company_model_poll_due(expired, now, emit)
  assert_eq(displayed.portal.deliveries.poll_generation, poll + 1L)
  assert_true(displayed.company_model_action_allowed(RequestStartExternal))
  debug_inspect(cmd, content="[]")
}

///|
fn install_company_model_fetch(representation : String) -> (Bool) -> String {
  let restore = @fixture.save(["fetch"])
  let calls : Array[@js.Value] = []

  fn fetch(url : String, options : @js.Value) -> @js.Value {
    let target = @web.url(url)
    let route = @web.field(target, "pathname")
    let verb = @web.field(options, "method")
    let headers = @web.get(options, "headers")
    let scope = @web.field(headers, "X-LunaNexa-Organization")
    calls.push(@web.value(verb + " " + route + " " + scope))
    @fixture.reply(
      200,
      if verb == "GET" {
        "[" + representation + "]"
      } else {
        representation
      },
    )
  }
  @fixture.set("fetch", @web.value(fetch))
  fn read(finished : Bool) -> String {
    if finished {
      restore()
    }
    calls.map(item => @web.string_or(item)).join("\n")
  }
  read
}

///|
async test "MaaS consumes the accepted receipt and observes only the initiating company's model list" {
  let model = progress_test_model(
    company_model_action_fixture("company-model", "Stopped"),
  )
  let org = @enterprise_ui.selected_organization_header(model.portal).unwrap()
  let deadline = current_unix_ms() + 60000L
  let payload : Json = {
    "service_id": "company-model",
    "model_alias": "fixture.company-model",
    "state": "Stopped",
    "ready": false,
    "can_stop": true,
    "transition": {
      "kind": "Starting",
      "deadline_unix_ms": deadline.to_string(),
    },
  }
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  let calls = install_company_model_fetch(payload.stringify())
  defer ignore(calls(true))
  let (services, error) = observe_company_model_action(model, true)
  assert_true(error is None)
  assert_eq(services.length(), 1)
  assert_true(
    services[0].transition ==
    Some({ kind: Starting, deadline_unix_ms: deadline, }),
  )
  let mutation = "POST /v1/portal/self/model-services/company-model:start \{org}"
  assert_eq(calls(false), mutation)
  assert_true(model.read_company_models() == services)
  assert_eq(
    calls(false),
    mutation + "\nGET /v1/portal/self/model-services \{org}",
  )
}
