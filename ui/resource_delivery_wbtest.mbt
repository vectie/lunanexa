///|
test "missing focused user does not expose another user's resource choices" {
  let base = demo_state()
  let page = render({
    ..base,
    route: Leases,
    access_package_context: Some(("removed-user", "removed-org")),
  })
  assert_true(page.contains("Access package unavailable"))
  for lease in base.resource_delivery.leases {
    assert_false(page.contains(lease.label))
  }
}

///|
test "resource chooser hides memory-pressured and unmeasured Sparks" {
  let ready = {
    ..demo_state().nodes[0],
    memory_measured: true,
    total_memory_mib: 122880,
    free_memory_mib: 100000,
    workloads: 0,
  }
  assert_true(resource_node_selectable(ready, [], true))
  assert_true(resource_node_selectable(ready, [], false))
  assert_false(
    resource_node_selectable({ ..ready, usage_pool: "trial", }, [], true),
  )
  assert_true(
    resource_node_selectable({ ..ready, usage_pool: "trial", }, [], false),
  )
  assert_false(
    resource_node_selectable({ ..ready, free_memory_mib: 20000, }, [], true),
  )
  assert_false(
    resource_node_selectable({ ..ready, memory_measured: false, }, [], false),
  )
  assert_false(
    resource_node_selectable({ ..ready, free_memory_mib: 60000, }, [], true),
  )
  assert_true(
    resource_node_selectable({ ..ready, free_memory_mib: 60000, }, [], false),
  )
  assert_eq(
    undertaking_node_unavailable_reason(ChineseSimplified, {
      ..ready,
      usage_pool: "trial",
    }),
    "非企业专属池",
  )
  assert_eq(
    undertaking_allocation_status(ChineseSimplified, "OrderClosed"),
    "订单已关闭，需重新下单",
  )
  assert_eq(
    undertaking_allocation_status(ChineseSimplified, "OrderTermMismatch"),
    "订单授权截止早于已签租期结束；需重新下单",
  )
}

///|
test "unsigned undertaking shows a pending signed term rather than a missing order deadline" {
  let base = demo_state()
  let order : UndertakingAllocationRow = {
    order_id: "order-unsigned",
    organization_id: "organization-test",
    purchaser_subject_ref: "subject-test",
    node_count: 1L,
    expires_unix_ms: None,
    status: "AwaitingApprovalOrEvidence",
    node_ids: [],
  }
  let html = render({
    ..base,
    locale: ChineseSimplified,
    route: Leases,
    resource_delivery: {
      ..base.resource_delivery,
      loaded: true,
      undertaking_orders: [order],
      selected_undertaking_order: order.order_id,
    },
  })
  assert_true(html.contains("已签租期结束：尚未签署"))
  assert_false(html.contains("订单授权截止：—"))
  assert_false(html.contains("确认所选节点空闲"))
  assert_false(html.contains("下发所选整机"))
}

///|
test "operator can find the exact delivery referenced in a customer's failure receipt" {
  let base = demo_state()
  let failure : ResourceDeliveryRow = {
    operation_id: "delivery-customer-1",
    template_id: "requested-model",
    template_version: "1",
    kind: "ModelApi",
    node_count: 1,
    stage: "Failed",
    failure_code: Some("ModelPreparationFailed"),
    cache_hit: false,
    transferred_bytes: 0L,
    expires_at_ms: 1786557600000L,
  }
  let other = {
    ..failure,
    operation_id: "delivery-customer-10",
    template_id: "another-model",
  }
  let state = {
    ..base,
    route: Leases,
    resource_delivery: {
      ..base.resource_delivery,
      loaded: true,
      deliveries: [other, failure],
    },
  }
  for
    reference in [
      "delivery-customer-1", "Delivery: delivery-customer-1\nCode: ModelPreparationFailed",
      "Delivery: delivery-customer-1Code: ModelPreparationFailed",
    ] {
    let panel = state.resource_delivery.update(
      DeliveryReferenceChanged(reference),
    )
    let page = render({ ..state, resource_delivery: panel, })
    assert_true(page.contains("requested-model"))
    assert_false(page.contains("another-model"))
    assert_true(page.contains("ModelPreparationFailed"))
    assert_true(page.contains("company can retry this delivery"))
    assert_false(page.contains("Inspect deployments"))
  }
  let not_found = state.resource_delivery.update(
    DeliveryReferenceChanged("delivery-customer"),
  )
  assert_true(
    render({ ..state, resource_delivery: not_found, }).contains(
      "No delivery matches this reference",
    ),
  )
  assert_false(
    render({ ..state, resource_delivery: { ..not_found, loading: true, }, }).contains(
      "No delivery matches this reference",
    ),
  )
}
