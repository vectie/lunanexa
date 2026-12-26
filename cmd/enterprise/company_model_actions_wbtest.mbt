///|
fn company_model_action_fixture(
  id : String,
  state : String,
) -> @enterprise_ui.ExternalModelServiceView {
  {
    service_id: id,
    model_alias: "fixture." + id,
    state,
    can_stop: true,
    ready: state == "Running",
    context_window_tokens: None,
    connection: None,
    can_switch: false,
    restore: None,
    transition: None,
  }
}

///|
test "a lost or conflicting model action blocks only its service until a fresh observation" {
  let running = company_model_action_fixture("selected", "Running")
  let other = company_model_action_fixture("other", "Running")
  for
    error in [
      "connection reset", "HTTP 503 ServiceUnavailable", "HTTP 409 ServiceConflict",
    ] {
    let failure = Some({
      service_id: running.service_id,
      expected_state: "Stopped",
      expected_model: None,
      kind: company_model_action_failure_kind(error),
    })
    for observed in [false, true] {
      let (services, notice) = company_model_action_observation(
        [running, other],
        failure,
        observed,
        English,
      )
      assert_eq(services[0].state, "Unavailable")
      assert_false(services[0].ready)
      assert_false(services[0].can_stop)
      assert_true(services[1] == other)
      assert_true(
        notice.unwrap().contains("Refresh its status before retrying"),
      )
    }
    let stopped = { ..running, state: "Stopped", ready: false, }
    let (settled, notice) = company_model_action_observation(
      [stopped, other],
      failure,
      true,
      English,
    )
    assert_true(settled == [stopped, other])
    assert_true(notice is None)
  }
  let start = Some({
    service_id: running.service_id,
    expected_state: "Running",
    expected_model: None,
    kind: Unconfirmed,
  })
  let starting = { ..running, ready: false, }
  let (settled, notice) = company_model_action_observation(
    [starting, other],
    start,
    true,
    English,
  )
  assert_true(settled == [starting, other])
  assert_true(notice is None)
  let accepted = {
    ..starting,
    state: "Stopped",
    transition: Some({
      kind: Starting,
      deadline_unix_ms: current_unix_ms() + 60000L,
    }),
  }
  let (observed, notice) = company_model_action_observation(
    [accepted, other],
    start,
    true,
    English,
  )
  assert_true(observed == [accepted, other])
  assert_true(notice is None)
  let expired = {
    ..accepted,
    transition: Some({
      kind: Starting,
      deadline_unix_ms: current_unix_ms() - 1L,
    }),
  }
  let (uncertain, retry) = company_model_action_observation(
    [expired, other],
    start,
    true,
    English,
  )
  assert_true(retry.unwrap().contains("allocated GPUs"))
  assert_false(uncertain[0].can_stop)
  assert_eq(uncertain[0].state, "Unavailable")
  assert_true(uncertain[1] == other)
}

///|
test "a permission denial keeps freshly observed service status without presenting write controls" {
  let running = company_model_action_fixture("selected", "Running")
  let failure = Some({
    service_id: running.service_id,
    expected_state: "Stopped",
    expected_model: None,
    kind: company_model_action_failure_kind(
      "HTTP 403 OrganizationAdministratorRequired",
    ),
  })
  let (services, notice) = company_model_action_observation(
    [running],
    failure,
    true,
    English,
  )
  assert_eq(services[0].state, "Running")
  assert_true(services[0].ready)
  assert_false(services[0].can_stop)
  assert_true(notice.unwrap().contains("Check company permissions"))
}

///|
#warnings("-alert_unstable")
test "customer model writes require matching admin scope and cannot repeat from unknown status" {
  let portal = @enterprise_ui.demo_state()
  let running = company_model_action_fixture("selected", "Running")
  let other = company_model_action_fixture("other", "Stopped")
  let panel = {
    ..portal.deliveries,
    external_model: Some(running),
    shared_models: [running, other],
  }
  let model = {
    ..gateway_auth_test_model(),
    token: "test-session",
    demo_mode: false,
    portal: { ..portal, route: Models, deliveries: panel, },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (rejected, cmd) = update(
    model,
    Portal(Delivery(ConfirmStopExternal)),
    emit,
  )
  assert_true(rejected == model)
  debug_inspect(cmd, content="[]")
  let view_only = { ..portal.membership.unwrap(), roles: [Developer], }
  let viewer = {
    ..model,
    portal: { ..model.portal, membership: Some(view_only), },
  }
  assert_false(viewer.company_model_action_allowed(RequestStopExternal))
  let (prompted, _) = update(model, Portal(Delivery(RequestStopExternal)), emit)
  assert_true(prompted.portal.deliveries.external_stop_confirmation)
  for
    replacement in [
      { ..running, can_stop: false, },
      { ..other, state: "Running", },
    ] {
    let (changed, _) = update(
      prompted,
      DeliveriesLoaded(
        prompted.session_generation,
        prompted.portal.selected_organization_id,
        prompted.portal.deliveries.poll_generation,
        Ok(
          (
            panel.options,
            Some(panel.operations),
            Some(replacement),
            [replacement],
            panel.company_workspace,
            None,
          ),
        ),
      ),
      emit,
    )
    assert_false(changed.portal.deliveries.external_stop_confirmation)
  }
  let (posting, _) = update(
    prompted,
    Portal(Delivery(ConfirmStopExternal)),
    emit,
  )
  assert_true(posting.portal.deliveries.loading)
  let action_poll = posting.portal.deliveries.poll_generation
  let (away, _) = update(posting, Portal(Navigate(AccountAccess)), emit)
  let (returned, _) = update(away, Portal(Navigate(Models)), emit)
  assert_eq(returned.portal.route, Models)
  assert_true(returned.portal.deliveries.poll_generation > action_poll)
  assert_eq(
    returned.company_model_action_pending().unwrap().poll_generation,
    action_poll,
  )
  assert_true(returned.portal.deliveries.loading)
  let repeated : Array[@enterprise_ui.DeliveryMessage] = [
    RequestStopExternal,
    ConfirmStopExternal,
  ]
  for message in repeated {
    let (duplicate, cmd) = update(returned, Portal(Delivery(message)), emit)
    assert_true(duplicate == returned)
    debug_inspect(cmd, content="[]")
  }
  let (old_scope, _) = update(
    returned,
    DeliveriesLoaded(
      posting.session_generation,
      Some("previous-company"),
      action_poll,
      Err("HTTP 401 Unauthenticated"),
    ),
    emit,
  )
  assert_true(old_scope == returned)
  let unavailable = company_model_unavailable(running)
  let snapshot = Ok(
    (
      panel.options,
      Some(panel.operations),
      Some(unavailable),
      [unavailable, other],
      panel.company_workspace,
      Some("Refresh status"),
    ),
  )
  let reply = DeliveriesLoaded(
    posting.session_generation,
    posting.portal.selected_organization_id,
    posting.portal.deliveries.poll_generation,
    snapshot,
  )
  let premature = DeliveriesLoaded(
    returned.session_generation,
    returned.portal.selected_organization_id,
    returned.portal.deliveries.poll_generation,
    Ok(
      (
        panel.options,
        Some(panel.operations),
        Some(running),
        [running, other],
        panel.company_workspace,
        None,
      ),
    ),
  )
  let (unchanged, _) = update(returned, premature, emit)
  assert_true(unchanged == returned)
  let (checked, _) = update(returned, reply, emit)
  assert_true(checked.company_model_action_pending() is None)
  assert_false(checked.portal.deliveries.external_stop_confirmation)
  assert_false(checked.portal.deliveries.loading)
  assert_false(checked.company_model_action_allowed(RequestStopExternal))
  assert_false(checked.company_model_action_allowed(RequestStartExternal))
  assert_true(checked.portal.deliveries.shared_models[1] == other)
  let (refresh, _) = update(checked, Portal(Delivery(Refresh)), emit)
  let (observed, _) = update(
    refresh,
    DeliveriesLoaded(
      refresh.session_generation,
      refresh.portal.selected_organization_id,
      refresh.portal.deliveries.poll_generation,
      Ok(
        (
          panel.options,
          Some(panel.operations),
          Some(running),
          [running, other],
          panel.company_workspace,
          None,
        ),
      ),
    ),
    emit,
  )
  assert_true(observed.company_model_action_allowed(RequestStopExternal))
  let (switched, _) = update(
    checked,
    Portal(Delivery(SelectSharedModel(other.service_id))),
    emit,
  )
  assert_true(switched.company_model_action_allowed(RequestStartExternal))
  let (stale, _) = update(switched, reply, emit)
  assert_true(stale == switched)
}

///|
test "a pending company model write does not own PaaS reads or its draft" {
  let portal = @enterprise_ui.demo_state()
  let stopped = company_model_action_fixture("selected", "Stopped")
  let panel = {
    ..portal.deliveries,
    external_model: Some(stopped),
    shared_models: [stopped],
  }
  let model = {
    ..gateway_auth_test_model(),
    token: "lnxs_fixture",
    demo_mode: false,
    portal: { ..portal, route: Models, deliveries: panel, },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (prompted, _) = update(
    model,
    Portal(Delivery(RequestStartExternal)),
    emit,
  )
  let (posting, _) = update(
    prompted,
    Portal(Delivery(ConfirmStartExternal)),
    emit,
  )
  let old_poll = posting.portal.deliveries.poll_generation
  let (workspace, _) = update(posting, Portal(Navigate(DesktopIde)), emit)
  assert_true(workspace.portal.deliveries.loading)
  let (loaded, _) = update(
    workspace,
    DeliveriesLoaded(
      workspace.session_generation,
      workspace.portal.selected_organization_id,
      workspace.portal.deliveries.poll_generation,
      Ok(
        (
          panel.options,
          Some(panel.operations),
          Some(stopped),
          [stopped],
          panel.company_workspace,
          None,
        ),
      ),
    ),
    emit,
  )
  assert_false(loaded.portal.deliveries.loading)
  assert_true(loaded.company_model_action_pending() is Some(_))
  let (draft, _) = update(
    loaded,
    Portal(Delivery(SelectReservation("workspace-reservation"))),
    emit,
  )
  assert_eq(draft.portal.deliveries.reservation_id, "workspace-reservation")
  let (reading, _) = update(draft, Portal(Delivery(Refresh)), emit)
  assert_true(reading.portal.deliveries.loading)
  let (late, _) = update(
    reading,
    DeliveriesLoaded(
      posting.session_generation,
      posting.portal.selected_organization_id,
      old_poll,
      Err("HTTP 401 Unauthenticated"),
    ),
    emit,
  )
  assert_true(late.company_model_action_pending() is None)
  assert_true(late.portal == reading.portal)
  assert_eq(late.token, reading.token)
  let (back, _) = update(late, Portal(Navigate(Models)), emit)
  assert_true(back.portal.deliveries.loading)
  assert_true(back.company_model_action_pending() is None)
}

///|
#warnings("-alert_unstable")
test "company rollout stays with the initiating admin and selection" {
  let portal = @enterprise_ui.demo_state()
  let service = {
    ..company_model_action_fixture("owned", "Stopped"),
    can_switch: true,
  }
  let panel = {
    ..portal.deliveries,
    external_model: Some(service),
    shared_models: [service],
  }
  let admin = {
    ..gateway_auth_test_model(),
    token: "test-session",
    demo_mode: false,
    portal: { ..portal, route: Models, deliveries: panel, },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (foreign, _) = update(admin, Portal(CompanyRollout(Open("other"))), emit)
  assert_true(foreign == admin)
  let viewer = {
    ..admin,
    portal: {
      ..admin.portal,
      membership: Some({ ..portal.membership.unwrap(), roles: [Developer], }),
    },
  }
  let (denied, _) = update(viewer, Portal(CompanyRollout(Open("owned"))), emit)
  assert_true(denied == viewer)
  let (opened, _) = update(admin, Portal(CompanyRollout(Open("owned"))), emit)
  let id = opened.portal.company_rollout.unwrap().request_id
  let (closed, _) = update(opened, Portal(CompanyRollout(Close)), emit)
  let (stale, _) = update(
    closed,
    Outcome(CompanyRolloutRead(id, Err("old"))),
    emit,
  )
  assert_true(stale.portal.company_rollout is None)
}
