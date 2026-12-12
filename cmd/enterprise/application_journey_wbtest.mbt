///|
test "navigation retains launch choices and refresh cannot switch a removed reservation" {
  let base = gateway_auth_test_model()
  let gpu : @enterprise_ui.DeliveryTemplateOption = {
    template_id: "gpu",
    template_version: "1",
    kind: "GpuContainer",
    label: "Terminal",
    model_selector: "",
    client_id: Some("terminal"),
  }
  let model = {
    ..base,
    token: "test-session",
    demo_mode: false,
    portal: {
      ..@enterprise_ui.demo_state(),
      route: MachineAccess,
      deliveries: {
        ..@enterprise_ui.default_delivery_panel(),
        reservation_id: "selected-reservation",
        template_choice: @enterprise_ui.delivery_template_choice(gpu),
        options: { reservations: [], templates: [gpu], shared_trials: [], },
      },
    },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (moved, _) = update(model, Portal(Navigate(Models)), emit)
  let (returned, _) = update(moved, Portal(Navigate(MachineAccess)), emit)
  assert_eq(
    returned.portal.deliveries.template_choice,
    @enterprise_ui.delivery_template_choice(gpu),
  )
  let options : @enterprise_ui.DeliveryOptions = {
    templates: [gpu],
    shared_trials: [],
    reservations: [
      {
        reservation_id: "other-reservation",
        label: "Other machines",
        node_count: 1,
        expires_at_ms: 999999L,
      },
    ],
  }
  let (refreshed, _) = update(
    returned,
    DeliveriesLoaded(
      returned.session_generation,
      returned.portal.selected_organization_id,
      returned.portal.deliveries.poll_generation,
      Ok((options, Some([]), None, [], None, None)),
    ),
    emit,
  )
  assert_eq(refreshed.portal.deliveries.reservation_id, "selected-reservation")
  assert_false(
    @enterprise_ui.delivery_start_available(refreshed.portal.deliveries),
  )
  let (late, _) = update(
    refreshed,
    DeliveriesLoaded(
      refreshed.session_generation,
      Some("another-company"),
      refreshed.portal.deliveries.poll_generation,
      Ok((options, Some([]), None, [], None, None)),
    ),
    emit,
  )
  assert_true(late.portal == refreshed.portal)
}

///|
test "direct application launch uses selected application and rejects repeat clicks" {
  let base = gateway_auth_test_model()
  let portal = @enterprise_ui.demo_state()
  let client = {
    ..portal.desktop_client.unwrap(),
    client_id: "moonrobo",
    display_name: "MoonRobo",
  }
  let model = {
    ..base,
    token: "test-session",
    demo_mode: false,
    portal: { ..portal, desktop_clients: [client], },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (opening, _) = update(model, Portal(OpenApplication("moonrobo")), emit)
  assert_eq(opening.portal.desktop_client, Some(client))
  assert_true(opening.portal.loading)
  let (duplicate, _) = update(
    opening,
    Portal(OpenApplication("moonrobo")),
    emit,
  )
  assert_true(duplicate.portal == opening.portal)
  let (unknown, _) = update(model, Portal(OpenApplication("unknown")), emit)
  assert_true(unknown.portal == model.portal)
}

///|
#warnings("-alert_unstable")
test "direct application actions cannot issue a handoff for a stopped non-selected MaaS service" {
  let portal = @enterprise_ui.demo_state()
  let stopped_alias = portal.model_catalog[0].alias_name.unwrap()
  let running : @enterprise_ui.ExternalModelServiceView = {
    service_id: "running-service",
    model_alias: "company.running",
    state: "Running",
    can_stop: true,
    ready: true,
    context_window_tokens: None,
    connection: None,
    can_switch: false,
    restore_model_alias: None,
    transition: None,
  }
  let stopped = {
    ..running,
    service_id: "stopped-service",
    model_alias: stopped_alias,
    state: "Stopped",
    ready: false,
  }
  let client = {
    ..portal.desktop_client.unwrap(),
    approved_model_aliases: [running.model_alias, stopped_alias],
  }
  let model = {
    ..gateway_auth_test_model(),
    token: "test-session",
    demo_mode: false,
    portal: {
      ..portal,
      route: DesktopIde,
      desktop_client: Some(client),
      desktop_clients: [client],
      webide_model_alias: Some(stopped_alias),
      deliveries: {
        ..portal.deliveries,
        external_model: Some(running),
        shared_models: [running, stopped],
      },
    },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let actions : Array[@enterprise_ui.EnterpriseMessage] = [
    OpenApplication(client.client_id),
    LaunchDesktopClient,
  ]
  for action in actions {
    let (blocked, cmd) = update(model, Portal(action), emit)
    assert_true(blocked.pending_application_launch is None)
    assert_eq(blocked.portal.webide_model_alias, Some(stopped_alias))
    debug_inspect(cmd, content="[]")
  }
}

///|
#warnings("-alert_unstable")
test "a delayed application reply is ignored after leaving and returning to the application page" {
  let base = gateway_auth_test_model()
  let route = @enterprise_ui.EnterpriseRoute::DesktopIde
  let model = {
    ..base,
    token: "test-session",
    demo_mode: false,
    portal: { ..@enterprise_ui.demo_state(), route, },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (starting, _) = update(model, Portal(LaunchDesktopClient), emit)
  let (old_id, _) = starting.pending_application_launch.unwrap()
  let launch : DesktopClientHandoffLaunch = {
    client_id: "desktop-workspace",
    display_name: "Selected app",
    launch_uri: "https://workspace.example.invalid/connect",
    handoff_code: "test-one-time-code",
    handoff_expires_unix_ms: current_unix_ms() + 60000L,
    one_time: true,
  }
  let old_reply = scoped_outcome(
    starting,
    ApplicationLaunchCompleted(old_id, Ok(launch)),
  )
  let (away, _) = update(starting, Portal(Navigate(Models)), emit)
  assert_true(away.pending_application_launch is None)
  assert_false(away.portal.loading)
  let (late, cmd) = update(away, old_reply, emit)
  assert_true(late == away)
  debug_inspect(cmd, content="[]")
  let (returned, _) = update(away, Portal(Navigate(route)), emit)
  let (retry, _) = update(returned, Portal(LaunchDesktopClient), emit)
  let (new_id, _) = retry.pending_application_launch.unwrap()
  assert_false(old_id == new_id)
  let (late, cmd) = update(retry, old_reply, emit)
  assert_true(late == retry)
  debug_inspect(cmd, content="[]")
  let other_company = {
    ..retry,
    portal: { ..retry.portal, selected_organization_id: Some("new-company"), },
  }
  let reply = scoped_outcome(
    retry,
    ApplicationLaunchCompleted(new_id, Ok(launch)),
  )
  let (other, cmd) = update(other_company, reply, emit)
  assert_true(other == other_company)
  debug_inspect(cmd, content="[]")
  let (done, cmd) = update(retry, reply, emit)
  assert_false(done.portal.loading)
  assert_true(done.pending_application_launch is None)
  assert_eq(done.portal.success_message, Some("Continue in Selected app."))
  debug_inspect(
    cmd,
    content="NavLoad(\"https://workspace.example.invalid/connect#lunanexa_client_id=desktop-workspace&lunanexa_handoff=test-one-time-code&lunanexa_control=0\")",
  )
  let (duplicate, cmd) = update(done, reply, emit)
  assert_true(duplicate == done)
  debug_inspect(cmd, content="[]")
}

///|
test "workspace control launch becomes retryable when a user leaves the page" {
  let base = gateway_auth_test_model()
  let model = {
    ..base,
    token: "test-session",
    demo_mode: false,
    portal: { ..@enterprise_ui.demo_state(), route: DesktopIde, },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let controls = Portal(
    ManageWebIde("https://workspace.example.invalid/workspace-control"),
  )
  let (pending, _) = update(model, controls, emit)
  assert_true(
    pending.pending_application_launch is Some((_, WorkspaceControls)),
  )
  assert_true(pending.portal.loading)
  let (duplicate, _) = update(pending, controls, emit)
  assert_true(duplicate == pending)
  let (away, _) = update(pending, Portal(Navigate(MachineAccess)), emit)
  assert_true(away.pending_application_launch is None)
  assert_false(away.portal.loading)
  assert_true(away.portal.deliveries.loading)
}

///|
#warnings("-alert_unstable")
test "delivered-workspace launch cancellation leaves the new route refresh active" {
  let base = gateway_auth_test_model()
  let portal = @enterprise_ui.demo_state()
  let panel = { ..portal.deliveries, loading: true, poll_generation: 7L, }
  let model = {
    ..base,
    token: "test-session",
    demo_mode: false,
    pending_application_launch: Some(("old-workspace", DeliveredWorkspace(7L))),
    portal: { ..portal, route: MachineAccess, deliveries: panel, },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (away, _) = update(model, Portal(Navigate(Models)), emit)
  assert_true(away.pending_application_launch is None)
  assert_true(away.portal.deliveries.loading)
  let reply = scoped_outcome(
    model,
    ApplicationLaunchCompleted("old-workspace", Err("HTTP 401")),
  )
  let (late, cmd) = update(away, reply, emit)
  assert_true(late == away)
  debug_inspect(cmd, content="[]")
  let client = { ..portal.desktop_client.unwrap(), client_id: "moontown", }
  let apps = {
    ..model,
    portal: { ..model.portal, route: DesktopIde, desktop_clients: [client], },
  }
  let (changed, _) = update(apps, Portal(SelectWebIde(client.client_id)), emit)
  assert_eq(changed.portal.desktop_client, Some(client))
  assert_true(changed.pending_application_launch is None)
  assert_false(changed.portal.deliveries.loading)
}

///|
#warnings("-alert_unstable")
test "delivery actions require a fresh snapshot and a stop decision for its exact generation" {
  let base = gateway_auth_test_model()
  let operation : @enterprise_ui.DeliveryView = {
    operation_id: "delivery",
    project_id: "project",
    kind: "ModelApi",
    template_id: "model",
    template_version: "1",
    node_count: 1,
    stage: "Ready",
    generation: 1L,
    cache_hit: false,
    transferred_bytes: 0L,
    total_bytes: None,
    failure_code: None,
    expires_at_ms: 9999999999999L,
    can_manage: true,
  }
  let portal = @enterprise_ui.demo_state()
  let panel = {
    ..portal.deliveries,
    operations: [operation],
    stop_confirmation: Some(operation.operation_id),
  }
  let model = {
    ..base,
    demo_mode: false,
    portal: { ..portal, route: Models, deliveries: panel, },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let result = Ok((panel.options, Some([operation]), None, [], None, None))
  let (refreshed, _) = update(
    model,
    DeliveriesLoaded(
      model.session_generation,
      model.portal.selected_organization_id,
      panel.poll_generation,
      result,
    ),
    emit,
  )
  assert_eq(
    refreshed.portal.deliveries.stop_confirmation,
    Some(operation.operation_id),
  )
  let load = fn(operations : Array[@enterprise_ui.DeliveryView]?) {
    DeliveriesLoaded(
      model.session_generation,
      model.portal.selected_organization_id,
      panel.poll_generation,
      Ok((panel.options, operations, None, [], None, None)),
    )
  }
  let (stale, _) = update(refreshed, load(None), emit)
  assert_true(stale.portal.deliveries.operations_stale)
  assert_true(stale.portal.deliveries.operations == [operation])
  assert_eq(stale.portal.deliveries.stop_confirmation, None)
  let actions : Array[@enterprise_ui.DeliveryMessage] = [
    RequestStop(operation.operation_id),
    ConfirmStop(operation.operation_id),
    IssueApiAccess(operation.operation_id),
  ]
  for event in actions {
    let (blocked, cmd) = update(stale, Portal(Delivery(event)), emit)
    assert_true(blocked == stale)
    debug_inspect(cmd, content="[]")
  }
  let (recovered, _) = update(stale, load(Some([operation])), emit)
  assert_false(recovered.portal.deliveries.operations_stale)
  let requested = Portal(Delivery(RequestStop(operation.operation_id)))
  let (prompted, _) = update(recovered, requested, emit)
  let (changed, _) = update(
    prompted,
    load(Some([{ ..operation, generation: 2L, }])),
    emit,
  )
  assert_eq(changed.portal.deliveries.stop_confirmation, None)
  let confirmation = Portal(Delivery(ConfirmStop(operation.operation_id)))
  let (ignored, cmd) = update(changed, confirmation, emit)
  assert_true(ignored == changed)
  debug_inspect(cmd, content="[]")
  let (new_prompt, _) = update(changed, requested, emit)
  let (accepted, _) = update(new_prompt, confirmation, emit)
  assert_true(accepted.portal.deliveries.loading)
  let stopped = Ok(
    (
      panel.options,
      Some([{ ..operation, stage: "Stopped", }]),
      None,
      [],
      None,
      None,
    ),
  )
  let (ended, _) = update(
    refreshed,
    DeliveriesLoaded(
      model.session_generation,
      model.portal.selected_organization_id,
      panel.poll_generation,
      stopped,
    ),
    emit,
  )
  assert_eq(ended.portal.deliveries.stop_confirmation, None)
}
