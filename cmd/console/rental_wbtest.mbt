///|
test "management rental handoffs select the same order and clear stale node confirmation" {
  let base = deferred_read_test_model(OfflineCommerce)
  let commerce = @offline_commerce.demo_state(English, OperatorCommerce)
  let order = commerce.orders[0]
  let model = {
    ..base,
    console: { ..base.console, offline_commerce: commerce, },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (documents, _) = update(
    model,
    Console(OfflineCommerce(OpenContractDocuments(order.order_id))),
    emit,
  )
  assert_eq(documents.console.route, ContractDocuments)
  assert_eq(
    documents.console.contract_documents.order_context,
    Some(order.order_id),
  )
  assert_eq(
    documents.console.contract_documents.selected_tenant_ref,
    Some(order.tenant_ref),
  )
  assert_true(documents.console_read_groups.contains(ContractReads))
  assert_true(documents.console_read_groups.contains(CommerceReads))
  let (returned, _) = update(
    documents,
    Console(ContractDocuments(OpenOrder(order.order_id))),
    emit,
  )
  assert_eq(
    returned.console.offline_commerce.selected_order_id,
    Some(order.order_id),
  )
  let stale = {
    ..returned,
    console: {
      ..returned.console,
      resource_delivery: {
        ..returned.console.resource_delivery,
        undertaking_selected_nodes: ["old-node"],
        undertaking_confirmed_idle: true,
      },
    },
  }
  let (allocation, _) = update(
    stale,
    Console(OfflineCommerce(OpenAllocation(order.order_id))),
    emit,
  )
  assert_eq(allocation.console.route, Leases)
  assert_eq(
    allocation.console.resource_delivery.selected_undertaking_order,
    order.order_id,
  )
  assert_eq(allocation.console.resource_delivery.undertaking_selected_nodes, [])
  assert_false(allocation.console.resource_delivery.undertaking_confirmed_idle)
  let (loaded, _) = update(
    allocation,
    ResourcesLoaded(
      allocation.credential,
      Ok({
        ..@ui.default_resource_delivery_panel(),
        loaded: true,
        undertaking_orders: [
          {
            order_id: order.order_id,
            organization_id: order.organization_id,
            purchaser_subject_ref: order.purchaser_subject_ref,
            node_count: 1L,
            expires_unix_ms: Some(order.expires_unix_ms),
            status: "ReadyForAllocation",
            node_ids: [],
          },
        ],
      }),
    ),
    emit,
  )
  assert_eq(
    loaded.console.resource_delivery.selected_undertaking_order,
    order.order_id,
  )
}

///|
test "failed reservation refresh disables cached submission until a fresh read" {
  let base = deferred_read_test_model(Leases)
  let panel = {
    ..base.console.resource_delivery,
    loaded: true,
    leases: [
      {
        key: "lease-a:org-a",
        label: "User A",
        tenant_ref: "tenant-a",
        organization_id: "org-a",
        authority_ref: "grant-a",
        lease_id: "lease-a",
        expires_unix_ms: 1940000000000L,
      },
    ],
    selected_lease: "lease-a:org-a",
    selected_nodes: ["spark-a"],
    confirmed_idle: true,
    reservation_id: "reservation-attempt",
    reservation_starts_ms: 1796100000000L,
  }
  let model = {
    ..base,
    console: { ..base.console, resource_delivery: panel, },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let refresh = Console(ResourceDelivery(RefreshResources))
  let reserve = Console(ResourceDelivery(ReserveResources))
  let (refreshing, _) = update_live(model, refresh, emit)
  let (unavailable, _) = update_live(
    refreshing,
    ResourcesLoaded(
      model.credential,
      Err(ResourceSnapshotUnavailable("Refresh failed")),
    ),
    emit,
  )
  assert_true(unavailable.console.resource_delivery.snapshot_stale)
  assert_eq(unavailable.console.resource_delivery.selected_nodes, ["spark-a"])
  let (ignored, _) = update_live(unavailable, reserve, emit)
  assert_true(ignored == unavailable)
  let (retry, _) = update_live(unavailable, refresh, emit)
  assert_true(retry.console.resource_delivery.loading)
  let (fresh, _) = update_live(
    retry,
    ResourcesLoaded(model.credential, Ok(panel)),
    emit,
  )
  assert_false(fresh.console.resource_delivery.snapshot_stale)
  let (submitting, _) = update_live(fresh, reserve, emit)
  assert_true(submitting.console.resource_delivery.loading)
  let conflict = resource_reservation_failure(
    English,
    Failure("HTTP 409 ResourceUnavailable"),
  )
  assert_true(conflict is ResourceReservationRejected(_))
  let (rejected, _) = update_live(
    submitting,
    ResourcesLoaded(model.credential, Err(conflict)),
    emit,
  )
  assert_false(rejected.console.resource_delivery.snapshot_stale)
  let (resubmitting, _) = update_live(rejected, reserve, emit)
  assert_true(resubmitting.console.resource_delivery.loading)
  assert_eq(
    resubmitting.console.resource_delivery.reservation_id,
    panel.reservation_id,
  )
  let timeout = resource_reservation_failure(
    English,
    Failure("request timeout"),
  )
  assert_true(timeout is ResourceSnapshotUnavailable(_))
  let (ambiguous, _) = update_live(
    resubmitting,
    ResourcesLoaded(model.credential, Err(timeout)),
    emit,
  )
  assert_true(ambiguous.console.resource_delivery.snapshot_stale)
  let (blocked, _) = update_live(ambiguous, reserve, emit)
  assert_true(blocked == ambiguous)
  let (reconciling, _) = update_live(ambiguous, refresh, emit)
  let accepted : @ui.ResourceReservationRow = {
    request: {
      reservation_id: panel.reservation_id,
      idempotency_key: panel.reservation_id,
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      authority_ref: "grant-a",
      lease_id: "lease-a",
      node_ids: panel.selected_nodes,
      starts_unix_ms: panel.reservation_starts_ms,
      expires_unix_ms: panel.leases[0].expires_unix_ms,
      memory_mib_per_node: 8192,
      gpu_memory_mib_per_node: 8192,
      max_concurrency_per_node: 4,
    },
    state: "Reserved",
    generation: 1L,
  }
  let (reconciled, _) = update_live(
    reconciling,
    ResourcesLoaded(
      model.credential,
      Ok({ ..panel, reservations: [accepted], }),
    ),
    emit,
  )
  let delivered = reconciled.console.resource_delivery
  assert_true(delivered.reservations == [accepted])
  assert_eq(delivered.selected_lease, panel.selected_lease)
  assert_true(delivered.selected_nodes.is_empty())
  assert_false(delivered.confirmed_idle)
  assert_eq(delivered.reservation_id, "")
  let (already_recorded, _) = update_live(reconciled, reserve, emit)
  assert_true(already_recorded == reconciled)
}

///|
async test "undertaking allocation reads while activation is in flight and writes only when the same order is ready" {
  let history = []
  let other : @ui.UndertakingAllocationRow = {
    order_id: "other-order",
    organization_id: "other-company",
    purchaser_subject_ref: "purchaser",
    node_count: 1L,
    expires_unix_ms: None,
    status: "ReadyForNodes",
    node_ids: [],
  }
  let order = {
    ..other,
    order_id: "current-order",
    organization_id: "current-company",
  }
  let states = ["ActivatingAccess", "ReadyForNodes", "Allocated"]
  let mut reads = 0
  let mut writes = 0
  let result = finish_undertaking_allocation(
    order.order_id,
    () => {
      history.push("POST")
      writes += 1
      writes == 1
    },
    () => {
      history.push("GET")
      let status = states[reads]
      reads += 1
      [other, { ..order, status, }]
    },
    () => history.push("wait"),
  )
  assert_eq(history, ["POST", "wait", "GET", "wait", "GET", "POST", "GET"])
  assert_eq(result[1].status, "Allocated")
}

///|
async test "undertaking allocation stops writing when activation remains pending or the order closes" {
  for status in ["ActivatingAccess", "OrderClosed"] {
    let mut writes = 0
    let mut reads = 0
    let rows : Array[@ui.UndertakingAllocationRow] = [
      {
        order_id: "current-order",
        organization_id: "current-company",
        purchaser_subject_ref: "purchaser",
        node_count: 1L,
        expires_unix_ms: None,
        status,
        node_ids: [],
      },
    ]
    let result = finish_undertaking_allocation(
      "current-order",
      () => {
        writes += 1
        true
      },
      () => {
        reads += 1
        rows
      },
      () => (),
    )
    assert_true(result == rows)
    assert_eq(writes, 1)
    assert_eq(reads, if status == "ActivatingAccess" { 20 } else { 1 })
  }
}
