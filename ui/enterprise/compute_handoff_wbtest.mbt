///|
test "compute resumes only outstanding machine orders and retains payment intent" {
  let base = demo_state()
  let order = {
    ..base.self_service.order.unwrap(),
    kind: BareGpu,
    status: AwaitingPayment,
    payment_confirmed: false,
  }
  let state = {
    ..base,
    route: MachineAccess,
    machine_access: { ..base.machine_access, machines: [], },
    self_service: { ..base.self_service, orders: [order], order: None, },
    offline_commerce: { ..base.offline_commerce, orders: [], },
    deliveries: { ..default_delivery_panel(), loaded: true, },
  }
  let page = render(state)
  assert_true(page.contains("Orders in progress"))
  assert_true(page.contains("Continue payment"))
  assert_false(page.contains("Rent machines"))
  assert_false(page.contains("No exclusive machine access"))
  let payment = state.update(SelfService(ResumeMachineOrder(order.order_id)))
  assert_eq(payment.route, SelfService)
  assert_eq(payment.self_service.step, ContractPayment)
  assert_eq(payment.self_service.order, Some(order))
  assert_true(state.update(SelfService(ResumeMachineOrder("unknown"))) == state)
  let allocated = {
    ..state,
    machine_access: base.machine_access,
    self_service: {
      ..state.self_service,
      orders: [
        {
          ..order,
          status: ActiveOrder,
          payment_confirmed: true,
          lease_ref: Some(base.machine_access.machines[0].lease_ref),
        },
      ],
    },
  }
  assert_false(render(allocated).contains("Orders in progress"))
  let complete = allocated.update(
    SelfService(ResumeMachineOrder(order.order_id)),
  )
  assert_true(render(complete).contains("Manage order"))
  assert_false(render(complete).contains("Recent machine orders"))
}

///|
test "compute only offers rental documents for the selected company and tenant" {
  let base = demo_state()
  let membership = base.membership.unwrap()
  let order = {
    ..base.offline_commerce.orders[0],
    order_id: "rental-visible",
    organization_id: membership.organization_id,
    tenant_ref: membership.tenant_ref,
    requested_undertaking_term: Some("day"),
    state: PendingEvidenceUpload,
  }
  let state = {
    ..base,
    route: MachineAccess,
    offline_commerce: {
      ..base.offline_commerce,
      orders: [
        order,
        { ..order, order_id: "foreign-org", organization_id: "other-company", },
        { ..order, order_id: "foreign-tenant", tenant_ref: "other-tenant", },
      ],
    },
  }
  let page = render(state)
  assert_true(page.contains("Open rental document"))
  assert_true(page.contains(order.order_id))
  assert_false(page.contains("foreign-org"))
  assert_false(page.contains("foreign-tenant"))
  let documents = state.update(
    OfflineCommerce(OpenContractDocuments(order.order_id)),
  )
  assert_eq(documents.route, ContractDocuments)
  assert_eq(documents.contract_documents.order_context, Some(order.order_id))
  let waiting = {
    ..state,
    offline_commerce: {
      ..state.offline_commerce,
      orders: [{ ..order, state: FulfillmentPending, }],
    },
  }
  assert_true(render(waiting).contains("Awaiting allocation"))
  assert_false(render(waiting).contains("Open rental document"))
  let selected = waiting.update(ContractDocuments(OpenOrder(order.order_id)))
  assert_eq(selected.route, OfflineCommerce)
  assert_eq(selected.offline_commerce.selected_order_id, Some(order.order_id))
  assert_false(render(selected).contains("<nav class=\"offline-order-list\""))
}

///|
test "billing remains company and role scoped, with allocation details below checkout" {
  let base = demo_state()
  let state = { ..base, route: Costs, }
  let page = render(state)
  assert_true(page.contains("Export costs CSV"))
  assert_true(page.contains("Cost centers · 2"))
  let membership = base.membership.unwrap()
  for
    denied in [
      { ..state, membership: Some({ ..membership, roles: [Developer], }), },
      { ..state, selected_organization_id: Some("foreign-org"), },
    ] {
    let blocked = render(denied)
    assert_false(blocked.contains("Export costs CSV"))
    assert_false(blocked.contains(state.provisional_spend))
    assert_false(blocked.contains(state.cost_centers[0].cost_center_id))
  }
}

///|
#warnings("-alert_unstable")
test "only an order-bound application handoff may select a same-name model service" {
  let base = demo_state()
  let model = base.desktop_client.unwrap().approved_model_aliases[0]
  let desktop = {
    ..base.desktop_client.unwrap(),
    approved_model_aliases: [model],
  }
  let trial : SharedTrialSlotOption = {
    node_id: "shared",
    node_label: "Shared pool",
    model_alias: model,
    model_name: model,
    kind: "Text",
    node_online: true,
    service_responding: true,
    public_url: "",
    shared: true,
    connection: None,
    request_limit: "none",
  }
  let company : ExternalModelServiceView = {
    service_id: "company-model",
    model_alias: model,
    state: "Running",
    can_stop: true,
    ready: true,
    context_window_tokens: None,
    connection: None,
    can_switch: false,
    restore: None,
    transition: None,
  }
  let state = {
    ..base,
    route: DesktopIde,
    desktop_client: Some(desktop),
    desktop_clients: [desktop],
    deliveries: {
      ..base.deliveries,
      options: { ..base.deliveries.options, shared_trials: [trial], },
      external_model: Some(company),
      shared_models: [company],
    },
  }
  assert_eq(webide_launch_selection(state), None)
  let selected = state.update(SelectWebIdeOrder("model:" + model))
  assert_eq(webide_launch_selection(selected), None)
  let page = render(selected)
  assert_true(page.contains("Multiple services use this model ID"))
  assert_eq(page.split("value=\"model:" + model + "\"").to_array().length(), 2)
  let order = {
    ..base.self_service.order.unwrap(),
    status: ActiveOrder,
    model_selector: Some(model),
  }
  let bound = {
    ..state,
    self_service: { ..state.self_service, orders: [order], order: Some(order), },
  }.update(SelectWebIdeOrder(order.order_id))
  assert_eq(
    webide_launch_selection(bound),
    Some((Some(order.order_id), order.project_id, [model])),
  )
  let restored = {
    ..state,
    deliveries: {
      ..state.deliveries,
      options: { ..state.deliveries.options, shared_trials: [], },
    },
  }
  assert_eq(
    webide_launch_selection(restored),
    Some((None, base.project_id, [model])),
  )
  let opened = render({ ..restored, desktop_connect_phase: IssuingHandoff, })
  assert_true(opened.contains("Opening " + desktop.display_name))
  assert_eq(
    opened
    .split("Open " + desktop.display_name + "</button>")
    .to_array()
    .length(),
    2,
  )
}
