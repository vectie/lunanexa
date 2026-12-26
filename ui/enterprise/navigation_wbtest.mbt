///|
#warnings("-alert_unstable")
test "three permanent destinations and two closed menus retain every route" {
  let routes : Array[EnterpriseRoute] = [
    Overview,
    MachineAccess,
    Models,
    DesktopIde,
    SelfService,
    Agreements,
    OfflineCommerce,
    ContractDocuments,
    LeaseRequests,
    AccountAccess,
    Costs,
    Notifications,
  ]
  for route in routes {
    let state = { ..demo_state(), route, }
    let html = navigation(state, None).render_to_string()
    for destination in routes {
      assert_true(
        html.contains(
          route_label(state.locale, destination).replace(old="&", new="&amp;"),
        ),
      )
    }
    assert_eq(html.split("aria-current=\"page\"").to_array().length(), 2)
    assert_false(html.contains(" open"))
    assert_true(html.contains("Northstar Research"))
    assert_true(html.contains("href=\"/user/services/\""))
    let primary = html.split("<nav ").to_array()[1].split("</nav>").to_array()[0]
    assert_eq(primary.split("<button").to_array().length(), 5)
    assert_true(
      primary.find(">Overview<").unwrap() < primary.find(">Compute<").unwrap(),
    )
    assert_true(
      primary.find(">Compute<").unwrap() < primary.find(">Models<").unwrap(),
    )
    assert_true(
      primary.find(">Models<").unwrap() <
      primary.find(">Applications<").unwrap(),
    )
    assert_false(primary.contains("Account"))
  }
}

///|
test "the overview steers serviced members to work and only expands onboarding for an empty scope" {
  let base = demo_state()
  let portal = {
    ..base,
    route: Overview,
    deliveries: { ..default_delivery_panel(), loaded: true, },
    lease_requests: [],
    agreements: [],
    self_service: default_self_service_state(),
    machine_access: { ..base.machine_access, machines: [], },
    trial: None,
  }
  let html = render(portal)
  assert_true(html.contains(">Open models</button>"))
  assert_false(html.contains("<article class=\"application-card"))
  assert_false(html.contains("class=\"delivery-new-service\" open"))
  let apps = { ..portal, model_catalog: [], api_keys: [], }
  assert_true(render(apps).contains(">Open applications</button>"))
  let empty = render({ ..apps, desktop_clients: [], })
  assert_true(empty.contains("class=\"delivery-new-service\" open"))
}

///|
test "notification handoffs select the scoped packet or order and ignore old alerts" {
  let portal = { ..demo_state(), route: Notifications, }
  let item = portal.notifications[0]
  let action = OpenNotification(item.event.notification_id)
  let packet = portal.contract_documents.packets[1]
  let event = {
    ..item.event,
    code: "ContractExpiring",
    parameters: { "packet_id": packet.packet_id },
  }
  let contract = { ..portal, notifications: [{ ..item, event, }], }.update(
    action,
  )
  assert_eq(contract.route, ContractDocuments)
  assert_eq(
    contract.contract_documents.selected_packet_id,
    Some(packet.packet_id),
  )
  let order = portal.offline_commerce.orders[0]
  let order_notice = {
    ..item.event,
    code: "OfflineDocumentsRequired",
    parameters: { "order_id": order.order_id },
  }
  let orders = { ..portal, notifications: [{ ..item, event: order_notice, }], }.update(
    action,
  )
  assert_eq(orders.route, OfflineCommerce)
  assert_eq(orders.offline_commerce.selected_order_id, Some(order.order_id))
  let stale = { ..portal, selected_organization_id: Some("another-company"), }
  assert_true(stale.update(action) == stale)
  let removed = {
    ..portal,
    machine_access: { ..portal.machine_access, machines: [], },
  }
  assert_true(removed.update(action) == removed)
  assert_false(render(removed).contains(">View machine</button>"))
  assert_true(render(portal).contains(">View machine</button>"))
}

///|
test "purchase progress advances only after confirmed results" {
  let base = demo_state()
  let pending_quote = base.update(SelfService(RequestQuote))
  assert_eq(pending_quote.self_service.step, Capacity)
  assert_true(pending_quote.self_service.action_loading)
  let quote = { ..base, self_service: { ..base.self_service, step: Quote, }, }
  let pending_order = quote.update(SelfService(CreateMachineOrder))
  assert_eq(pending_order.self_service.step, Quote)
  assert_true(pending_order.self_service.action_loading)
}

///|
test "expired rental quote offers a new quote in place of an order" {
  let base = demo_state()
  let expiration = base.machine_access.now_unix_ms + 1L
  let quote = {
    ..base.self_service.quote.unwrap(),
    quote_id: "real-quote",
    valid_until_unix_ms: expiration,
  }
  let ready = {
    ..base,
    route: SelfService,
    agreements: [],
    self_service: { ..base.self_service, step: Quote, quote: Some(quote), },
  }
  assert_true(render(ready).contains("Create order"))
  assert_false(render(ready).contains("Request a new quote"))
  let expired = {
    ..ready,
    machine_access: { ..ready.machine_access, now_unix_ms: expiration, },
  }
  let view = render(expired)
  assert_true(view.contains("This quote has expired."))
  assert_false(view.contains("Create order"))
  assert_true(view.contains("Request a new quote"))
  assert_false(view.contains("disabled>Request a new quote"))
  assert_true(view.contains("Terms accepted."))
  let chinese = render({ ..expired, locale: ChineseSimplified, })
  assert_true(chinese.contains("重新获取报价"))
  assert_true(chinese.contains("报价已过期。"))
}

///|
test "uncertain order retains the status check when its quote expires" {
  let base = demo_state()
  let quote = {
    ..base.self_service.quote.unwrap(),
    quote_id: "real-quote",
    valid_until_unix_ms: base.machine_access.now_unix_ms,
  }
  let recovering = {
    ..base,
    route: SelfService,
    self_service: {
      ..base.self_service,
      step: Quote,
      quote: Some(quote),
      order: None,
      order_recovery_quote_id: Some(quote.quote_id),
    },
  }
  let html = render(recovering)
  assert_true(html.contains(">Check order status</button>"))
  assert_false(html.contains(">Create order</button>"))
  assert_false(html.contains(">Request a new quote</button>"))
  let known = {
    ..recovering,
    self_service: {
      ..recovering.self_service,
      order_recovery_quote_id: None,
      order: base.self_service.order.map(order => {
        ..order,
        quote_id: quote.quote_id,
      }),
    },
  }
  assert_true(render(known).contains(">View order</button>"))
}

///|
test "purchase back follows the steps actually visited" {
  let base = demo_state()
  let selected = base.update(SelfService(SelectProduct(BareGpu)))
  assert_eq(selected.self_service.step, Capacity)
  assert_eq(
    selected.update(SelfService(PreviousSelfServiceStep)).self_service.step,
    ChooseService,
  )
  let onboarded = {
    ..base,
    self_service: { ..default_self_service_state(), step: Organization, },
  }
  assert_eq(
    onboarded.update(SelfService(ContinueWithOrganization)).self_service.step,
    ChooseService,
  )
}

///|
test "another purchase retains the catalog and existing orders can be resumed" {
  let base = demo_state()
  let restarted = base.update(SelfService(RestartSelfService))
  assert_eq(restarted.self_service.step, ChooseService)
  assert_eq(restarted.self_service.order, None)
  assert_eq(restarted.self_service.offerings, base.self_service.offerings)
  assert_eq(restarted.self_service.terms, base.self_service.terms)
  assert_eq(restarted.self_service.project_id, base.self_service.project_id)
  let order = { ..base.self_service.order.unwrap(), status: AwaitingPayment, }
  let orders = {
    ..restarted,
    self_service: { ..restarted.self_service, orders: [order], },
  }
  let resumed = orders.update(SelfService(ResumeMachineOrder(order.order_id)))
  assert_eq(resumed.self_service.step, ContractPayment)
  assert_eq(resumed.self_service.order, Some(order))
  let agreement_page = resumed.update(Navigate(Agreements))
  assert_true(render(agreement_page).contains("Continue order"))
  let returned = agreement_page.update(Navigate(SelfService))
  assert_eq(returned.self_service.step, ContractPayment)
  assert_eq(returned.self_service.order, Some(order))
}
