///|
fn observed_application_response(
  ready : Bool,
  id~ : String = "moonrobo",
) -> DesktopClientResponse {
  {
    client_id: id,
    display_name: "MoonRobo",
    launch_uri: "https://workspace.example.invalid/moonrobo/connect",
    handoff_lifetime_ms: 120000L,
    contract_ready: true,
    workspace_ready: true,
    models_ready: ready,
    models_pending: None,
    ready,
    blocker_codes: if ready {
      []
    } else {
      ["ApprovedModelRequired"]
    },
    approved_model_aliases: if ready {
      ["fixture.company-model"]
    } else {
      []
    },
    handoffs: [],
  }
}

///|
test "site withdrawal filters exact client IDs without adding or reordering apps" {
  let clients = [
    observed_application_response(true, id="comfyui"),
    observed_application_response(false, id="comfyui-other"),
    observed_application_response(true, id="moonrobo"),
  ]
  assert_eq(published_clients(clients, "").length(), 3)
  let visible = published_clients(clients, "missing, comfyui, missing")
  assert_eq(visible.map(client => client.client_id), [
    "comfyui-other", "moonrobo",
  ])
  assert_false(visible[0].ready)
  assert_eq(
    published_clients(clients, "comfyui,comfyui-other,moonrobo").length(),
    0,
  )
}

///|
fn application_observation_test_model() -> AppModel {
  let portal = @enterprise_ui.demo_state()
  let ready = portal.desktop_client.unwrap()
  let waiting = observed_application_response(false).application_view()
  let unavailable = {
    ..waiting,
    client_id: "moontown",
    display_name: "MoonTown",
    contract_ready: false,
  }
  let service = company_model_action_fixture("company-model", "Running")
  {
    ..gateway_auth_test_model(),
    token: "lnxs_fixture",
    portal: {
      ..portal,
      route: DesktopIde,
      desktop_client: Some(waiting),
      desktop_clients: [ready, waiting, unavailable],
      webide_model_alias: Some("fixture.company-model"),
      deliveries: {
        ..portal.deliveries,
        external_model: Some(service),
        shared_models: [service],
      },
    },
  }
}

///|
fn application_observation_fixture(
  model : AppModel,
  deadline_unix_ms : Int64,
) -> ApplicationObservation {
  let membership = model.portal.membership.unwrap()
  {
    session_generation: model.session_generation,
    generation: model.contract_poll_generation,
    organization_id: membership.organization_id,
    membership_id: membership.membership_id,
    deadline_unix_ms,
    pending_model_clients: [],
  }
}

///|
#warnings("-alert_unstable")
test "PaaS observes a waiting app alongside a ready app and preserves the chosen source" {
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let model = application_observation_test_model()
  assert_true(model.portal.desktop_clients[0].ready)
  assert_true(application_observation_eligible(model))
  assert_false(waiting_for_application(model))
  assert_true(@enterprise_ui.webide_launch_selection(model.portal) is None)
  let (watching, _) = start_rental_wait(model, emit)
  assert_true(
    watching.contract_poll_generation > model.contract_poll_generation,
  )
  let now = current_unix_ms()
  let observation = application_observation_fixture(watching, now + 600000L)
  let ready = observed_application_response(true)
  let previous = {
    ..observed_application_response(true, id="desktop-workspace"),
    display_name: "MoonDesk",
    launch_uri: "https://workspace.example.invalid/moondesk/connect",
  }
  let (refreshed, cmd) = apply_application_observation(
    watching,
    observation,
    now,
    Ok([previous, ready]),
    emit,
  )
  assert_eq(refreshed.portal.desktop_clients, [
    previous.application_view(),
    ready.application_view(),
  ])
  assert_eq(refreshed.portal.desktop_client, Some(ready.application_view()))
  assert_true(refreshed.portal.deliveries == model.portal.deliveries)
  assert_false(refreshed.portal.loading)
  assert_eq(refreshed.portal.webide_order_id, model.portal.webide_order_id)
  assert_eq(
    refreshed.portal.webide_model_alias,
    model.portal.webide_model_alias,
  )
  assert_true(
    @enterprise_ui.webide_launch_selection(refreshed.portal) is Some(_),
  )
  debug_inspect(cmd, content="[]")
}

///|
#warnings("-alert_unstable")
test "PaaS observation does not request or apply changes after deadline, navigation or company/session change" {
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let model = application_observation_test_model()
  let now = current_unix_ms()
  let observation = application_observation_fixture(model, now + 10000L)
  let (away, _) = update(model, Portal(Navigate(Models)), emit)
  let (returned, _) = update(away, Portal(Navigate(DesktopIde)), emit)
  let membership = model.portal.membership.unwrap()
  let result = Ok([observed_application_response(true)])
  for
    (current, time) in [
      (model, observation.deadline_unix_ms),
      (away, now),
      (returned, now),
      ({ ..model, session_generation: model.session_generation + 1L, }, now),
      (
        {
          ..model,
          portal: {
            ..model.portal,
            selected_organization_id: Some("org-other"),
          },
        },
        now,
      ),
      (
        {
          ..model,
          portal: {
            ..model.portal,
            membership: Some({
              ..membership,
              membership_id: "membership-rejoined",
            }),
          },
        },
        now,
      ),
    ] {
    debug_inspect(
      read_application_observation(current, observation, time, emit),
      content="[]",
    )
    let (unchanged, cmd) = apply_application_observation(
      current, observation, time, result, emit,
    )
    assert_true(unchanged == current)
    debug_inspect(cmd, content="[]")
  }
}

///|
test "PaaS observes only published cards whose contracts and workspaces are ready" {
  let waiting = observed_application_response(false).application_view()
  assert_true(application_waiting_for_model(waiting))
  for
    ineligible in [
      { ..waiting, launch_uri: "", },
      { ..waiting, contract_ready: false, },
      { ..waiting, workspace_ready: false, },
      { ..waiting, models_ready: true, },
      {
        ..waiting,
        client_id: "comfyui",
        launch_uri: "https://workspace.example.invalid/direct/gpu",
      },
    ] {
    assert_false(application_waiting_for_model(ineligible))
  }
}

///|
#warnings("-alert_unstable")
async test "PaaS automatically retries model status after an app becomes ready and the first read fails" {
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let base = application_observation_test_model()
  let stopped = company_model_action_fixture("company-model", "Stopped")
  let healthy = company_model_action_fixture("other-model", "Running")
  let model = {
    ..base,
    portal: {
      ..base.portal,
      deliveries: {
        ..base.portal.deliveries,
        external_model: Some(healthy),
        shared_models: [stopped, healthy],
      },
    },
  }
  let now = current_unix_ms()
  let observation = application_observation_fixture(model, now + 600000L)
  let ready = observed_application_response(true)
  assert_true(
    application_models_need_refresh(model.portal, ready.application_view()),
  )
  let (app_ready, first_read) = apply_application_observation(
    model,
    observation,
    now,
    Ok([ready]),
    emit,
  )
  assert_true(@enterprise_ui.webide_launch_selection(app_ready.portal) is None)
  assert_false(
    app_ready.portal.desktop_clients.any(application_waiting_for_model),
  )
  assert_false(application_command_is_none(first_read, @rabbita.none))
  let observation = { ..observation, pending_model_clients: [ready.client_id], }
  let running = company_model_action_fixture("company-model", "Running")
  let generation = app_ready.portal.deliveries.poll_generation
  let (late, _) = apply_application_model_status(
    app_ready,
    observation,
    generation - 1L,
    Ok([running, healthy]),
    emit,
  )
  assert_true(late == app_ready)

  let services : Json = [
    {
      "service_id": running.service_id,
      "model_alias": running.model_alias,
      "state": "Running",
      "can_stop": true,
      "ready": true,
    },
    {
      "service_id": healthy.service_id,
      "model_alias": healthy.model_alias,
      "state": "Running",
      "can_stop": true,
      "ready": true,
    },
  ]
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  let calls = install_application_observation_fetch(services.stringify())
  defer ignore(calls(true))
  let first = load_application_model_status(
    app_ready,
    observation.deadline_unix_ms,
  )
  assert_true(first is Err(ApplicationStatusUnavailable))
  let (waiting, retry_timer) = apply_application_model_status(
    app_ready, observation, generation, first, emit,
  )
  assert_true(waiting == app_ready)
  assert_false(application_command_is_none(retry_timer, @rabbita.none))
  // A successful but still-offline company projection also needs another
  // observation. The two endpoints may see the model transition at different times.
  let (unready, retry_timer) = apply_application_model_status(
    waiting,
    observation,
    generation,
    Ok([stopped, healthy]),
    emit,
  )
  assert_true(@enterprise_ui.webide_launch_selection(unready.portal) is None)
  assert_false(application_command_is_none(retry_timer, @rabbita.none))
  let due = read_application_observation(
    waiting,
    observation,
    now + 10000L,
    emit,
  )
  assert_false(application_command_is_none(due, @rabbita.none))
  debug_inspect(
    read_application_observation(
      waiting,
      observation,
      observation.deadline_unix_ms,
      emit,
    ),
    content="[]",
  )
  assert_true(
    load_application_model_status(waiting, now)
    is Err(ApplicationStatusUnavailable),
  )
  let confirmed_status = load_application_model_status(
    waiting,
    observation.deadline_unix_ms,
  )
  let (confirmed, cmd) = apply_application_model_status(
    waiting, observation, generation, confirmed_status, emit,
  )
  assert_true(
    @enterprise_ui.webide_launch_selection(confirmed.portal) is Some(_),
  )
  assert_true(confirmed.portal.deliveries.external_model == Some(healthy))
  assert_true(
    confirmed.portal.deliveries.operations == model.portal.deliveries.operations,
  )
  debug_inspect(cmd, content="[]")
  let org = @enterprise_ui.selected_organization_header(model.portal).unwrap()
  let get = "GET /v1/portal/self/model-services \{org} abortable=true"
  assert_eq(calls(false), get + "\n" + get)
}

///|
fn application_command_is_none(cmd : @rabbita.Cmd, none : @rabbita.Cmd) -> Bool {
  @web.same(@web.value(cmd), @web.value(none))
}

///|
fn install_application_observation_fetch(models : String) -> (Bool) -> String {
  let restore = @fixture.save(["fetch"])
  let calls : Array[@js.Value] = []
  let mut count = 0
  fn fetch(url : String, options : @js.Value) -> @js.Value {
    let target = @web.url(url)
    let route = @web.field(target, "pathname")
    let verb = @web.field(options, "method")
    let headers = @web.get(options, "headers")
    let signal = @web.opt(options, "signal")
    let scope = @web.field(headers, "X-LunaNexa-Organization")
    let bounded = @web.exists(signal)
    calls.push(
      @web.value(
        verb + " " + route + " " + scope + " abortable=" + bounded.to_string(),
      ),
    )
    if route.has_suffix("/model-services") {
      count += 1
      if count == 1 {
        return @fixture.reply(503, "{}")
      }
      return @fixture.reply(200, models)
    }
    @fixture.reply(
      200, "[{\"client_id\":\"moonrobo\",\"display_name\":\"MoonRobo\",\"launch_uri\":\"https://workspace.example.invalid/moonrobo/connect\",\"handoff_lifetime_ms\":\"120000\",\"contract_ready\":true,\"workspace_ready\":true,\"models_ready\":true,\"ready\":true,\"blocker_codes\":[],\"approved_model_aliases\":[\"fixture.company-model\"],\"handoffs\":[]}]",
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
async test "PaaS observation reads the exact company client list without a request after expiry" {
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  let calls = install_application_observation_fetch("")
  defer ignore(calls(true))
  let model = application_observation_test_model()
  let now = current_unix_ms()
  let observed = load_application_observation(model, now + 60000L)
  guard observed is Ok([ready]) else { fail("Expected one ready application") }
  assert_eq(
    ready.application_view(),
    observed_application_response(true).application_view(),
  )
  assert_true(
    load_application_observation(model, now)
    is Err(ApplicationStatusUnavailable),
  )
  let org = @enterprise_ui.selected_organization_header(model.portal).unwrap()
  assert_eq(calls(false), "GET /v1/portal/self/clients \{org} abortable=true")
}

///|
test "a usable public model stays available while a private route is checked" {
  let first = {
    ..observed_application_response(true),
    models_pending: Some(true),
  }
  let client = first.application_view()
  assert_true(client.ready)
  assert_true(application_waiting_for_model(client))
  assert_false(
    application_waiting_for_model({ ..client, models_pending: false, }),
  )
  assert_false(
    application_waiting_for_model({ ..client, workspace_ready: false, }),
  )
}
