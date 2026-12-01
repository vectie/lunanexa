///|
test "fulfilled order opens IaaS, retains the current list and reads ready access" {
  let base = gateway_auth_test_model()
  let portal = @enterprise_ui.demo_state()
  let order = { ..portal.offline_commerce.orders[0], state: Fulfilled, }
  let existing = { ..portal.machine_access.machines[0], state: Provisioning, }
  let model = {
    ..base,
    token: "lnxs_fixture",
    portal: {
      ..portal,
      route: OfflineCommerce,
      offline_commerce: { ..portal.offline_commerce, orders: [order], },
      machine_access: { ..portal.machine_access, machines: [existing], },
    },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  for status in [@offline.OfflineOrderState::UnderReconciliation, Cancelled] {
    let stale = {
      ..model,
      portal: {
        ..model.portal,
        offline_commerce: {
          ..model.portal.offline_commerce,
          orders: [{ ..order, state: status, }],
        },
      },
    }
    let (ignored, _) = update(
      stale,
      Portal(OfflineCommerce(OpenMachineAccess(order.order_id))),
      emit,
    )
    assert_true(ignored == stale)
  }
  let (opening, _) = update(
    model,
    Portal(OfflineCommerce(OpenMachineAccess(order.order_id))),
    emit,
  )
  assert_eq(opening.portal.route, MachineAccess)
  assert_eq(
    opening.portal.offline_commerce.selected_order_id,
    Some(order.order_id),
  )
  assert_true(opening.portal.machine_access.refreshing)
  assert_true(opening.portal.machine_access.machines == [existing])
  let (duplicate, _) = update(
    opening,
    Portal(MachineAccess(RefreshMachines)),
    emit,
  )
  assert_true(duplicate == opening)
  let ready = {
    ..existing,
    state: Active,
    generation: existing.generation + 1L,
  }
  let reply = scoped_outcome(opening, MachineAccessRefreshed(Ok([ready])))
  let switched = {
    ..opening,
    session_generation: opening.session_generation + 1L,
  }
  let (late, _) = update(switched, reply, emit)
  assert_true(late == switched)
  let (updated, _) = update(opening, reply, emit)
  assert_false(updated.portal.machine_access.refreshing)
  assert_true(updated.portal.machine_access.machines == [ready])
  assert_eq(
    updated.portal.offline_commerce.selected_order_id,
    Some(order.order_id),
  )
}

///|
test "machine refresh separates permission refusal and expired login" {
  let portal = @enterprise_ui.demo_state()
  let model = {
    ..gateway_auth_test_model(),
    token: "lnxs_fixture",
    portal: { ..portal, route: MachineAccess, },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (pending, _) = update(model, Portal(MachineAccess(RefreshMachines)), emit)
  let (denied, _) = update(
    pending,
    scoped_outcome(pending, MachineAccessRefreshed(Err("HTTP 403 Forbidden"))),
    emit,
  )
  assert_eq(denied.token, model.token)
  assert_false(denied.portal.machine_access.refreshing)
  assert_true(denied.portal.machine_access.refresh_error is Some(_))
  assert_true(
    denied.portal.machine_access.machines == portal.machine_access.machines,
  )
  let (retry, _) = update(denied, Portal(MachineAccess(RefreshMachines)), emit)
  assert_true(retry.portal.machine_access.refreshing)
  assert_true(retry.portal.machine_access.refresh_error is None)
  let (expired, _) = update(
    retry,
    scoped_outcome(
      retry,
      MachineAccessRefreshed(Err("HTTP 401 Unauthenticated")),
    ),
    emit,
  )
  assert_eq(expired.token, "")
  assert_true(expired.connecting)
  assert_false(expired.portal.machine_access.refreshing)
}
