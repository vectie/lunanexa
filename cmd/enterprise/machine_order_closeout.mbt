///|
priv enum MachineOrderCloseoutAction {
  CancelOrder
  TerminateOrder
}

///|
priv enum MachineOrderCloseoutResult {
  CloseoutObserved(@machinecommerce.MachineOrder)
  CloseoutUnconfirmed
  CloseoutRejected(String)
}

///|
fn closeout_order_matches(
  model : AppModel,
  expected : @enterprise_ui.SelfServiceOrderView,
  order : @machinecommerce.MachineOrder,
) -> Bool {
  guard model.portal.membership is Some(membership) &&
    membership.active &&
    @enterprise_ui.selected_organization_header(model.portal) ==
    Some(membership.organization_id) else {
    return false
  }
  order.order_id == expected.order_id &&
  order.quote_id == expected.quote_id &&
  order.project_id == expected.project_id &&
  order.organization_id == membership.organization_id &&
  order.tenant_ref == membership.tenant_ref &&
  order.purchaser_subject_ref == membership.subject_ref &&
  (
    order.generation > expected.generation ||
    (
      order.generation == expected.generation &&
      machine_order_status(order.state) == expected.status
    )
  )
}

///|
async fn read_machine_order_closeout(
  model : AppModel,
  expected : @enterprise_ui.SelfServiceOrderView,
) -> MachineOrderCloseoutResult noraise {
  let orders = try read_machine_orders(model, timeout_ms=15000) catch {
    error if error.to_string().contains("HTTP 401") =>
      return CloseoutRejected(error.to_string())
    _ => return CloseoutUnconfirmed
  } noraise {
    value => value
  }
  match orders.iter().find_first(order => order.order_id == expected.order_id) {
    Some(order) if closeout_order_matches(model, expected, order) =>
      CloseoutObserved(order)
    _ => CloseoutUnconfirmed
  }
}

///|
async fn submit_machine_order_closeout(
  model : AppModel,
  expected : @enterprise_ui.SelfServiceOrderView,
  action : MachineOrderCloseoutAction,
) -> MachineOrderCloseoutResult noraise {
  let (operation, reason) = match action {
    CancelOrder =>
      ("cancel", "Customer requested cancellation from enterprise self-service")
    TerminateOrder =>
      (
        "terminate", "Customer requested termination from enterprise self-service",
      )
  }
  // A deliberate retry of the same order generation reuses the same intent.
  let fingerprint = sha256_label(
    Json([
      Json(operation),
      Json(expected.order_id),
      Json(expected.generation.to_string()),
    ]).stringify(),
  )
  let intent : SelfServiceMachineOrderAction = {
    idempotency_key: "order-" + operation + "-" + fingerprint[7:].to_owned(),
    expected_generation: expected.generation,
    reason,
  }
  try {
    let order : @machinecommerce.MachineOrder = @json.from_json(
      @json.parse(
        model.request(
          "POST",
          "/v1/portal/self/machine-orders/" +
          expected.order_id +
          "/" +
          operation,
          body=intent.to_json().stringify(),
          timeout_ms=15000,
        ),
      ),
    )
    let recorded = match (action, order.state) {
      (CancelOrder, CancellationPending | Cancelled)
      | (TerminateOrder, TerminationPending | Terminated) => true
      _ => false
    }
    if recorded &&
      order.generation > expected.generation &&
      closeout_order_matches(model, expected, order) {
      CloseoutObserved(order)
    } else {
      read_machine_order_closeout(model, expected)
    }
  } catch {
    error => {
      let message = error.to_string()
      if [
          "HTTP 400", "HTTP 401", "HTTP 403", "HTTP 404", "HTTP 405", "HTTP 422",
        ].any(status => message.contains(status)) {
        CloseoutRejected(message)
      } else {
        // Recover only by reading the scoped order list. The mutation may
        // already be durable even when its response never reached the browser.
        read_machine_order_closeout(model, expected)
      }
    }
  }
}

///|
fn machine_order_closeout_command(
  model : AppModel,
  order : @enterprise_ui.SelfServiceOrderView,
  action : MachineOrderCloseoutAction?,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  @rabbita.perform(
    result => {
      emit(scoped_outcome(model, MachineOrderCloseoutChecked(order, result)))
    },
    async fn() noraise {
      match action {
        Some(value) => submit_machine_order_closeout(model, order, value)
        None => read_machine_order_closeout(model, order)
      }
    },
  )
}

///|
fn put_machine_closeout_order(
  orders : Array[@enterprise_ui.SelfServiceOrderView],
  order : @enterprise_ui.SelfServiceOrderView,
) -> Array[@enterprise_ui.SelfServiceOrderView] {
  if orders.any(value => value.order_id == order.order_id) {
    orders.map(value => {
      if value.order_id == order.order_id {
        order
      } else {
        value
      }
    })
  } else {
    [order, ..orders]
  }
}

///|
fn refresh_machine_order_history(
  previous : Array[@enterprise_ui.SelfServiceOrderView],
  refreshed : Array[@machinecommerce.MachineOrder],
  offerings : Array[@enterprise_ui.SelfServiceOfferingView],
) -> Array[@enterprise_ui.SelfServiceOrderView] {
  let previous_by_id = Map::from_array(
    previous.map(order => (order.order_id, order)),
  )
  let orders = refreshed.map(raw => {
    let previous_order = previous_by_id.get(raw.order_id)
    previous_by_id.remove(raw.order_id)
    match previous_order {
      Some(order) if order.closeout_pending || order.generation > raw.generation =>
        order
      _ => machine_order_view(raw, offerings)
    }
  })
  // A bulk refresh dispatched before a closeout must not remove its recovery action.
  for order in previous {
    if order.closeout_pending && previous_by_id.contains(order.order_id) {
      orders.push(order)
    }
  }
  orders
}

///|
fn start_machine_order_closeout(
  model : AppModel,
  order : @enterprise_ui.SelfServiceOrderView,
  action : MachineOrderCloseoutAction,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let rental = model.portal.self_service
  let order = { ..order, closeout_pending: true, }
  let next = {
    ..model,
    portal: {
      ..model.portal,
      self_service: {
        ..rental,
        order: Some(order),
        orders: put_machine_closeout_order(rental.orders, order),
      },
      success_message: None,
      error_message: None,
    },
  }
  (next, machine_order_closeout_command(next, order, Some(action), emit))
}

///|
fn apply_machine_order_closeout(
  model : AppModel,
  expected : @enterprise_ui.SelfServiceOrderView,
  result : MachineOrderCloseoutResult,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let rental = model.portal.self_service
  guard rental.order is Some(current) &&
    current.closeout_pending &&
    current.order_id == expected.order_id &&
    current.generation == expected.generation else {
    return (model, @rabbita.none)
  }
  let (order, message, rejected) = match result {
    CloseoutObserved(raw) if closeout_order_matches(model, expected, raw) => {
      let order = machine_order_view(raw, rental.offerings)
      let message = if order.generation == expected.generation {
        Some(
          portal_copy(
            model.portal.locale,
            "The order is unchanged. Review its status before retrying.",
            "订单状态未变，请确认后再重试。",
          ),
        )
      } else {
        None
      }
      (order, message, false)
    }
    CloseoutObserved(_) | CloseoutUnconfirmed => (current, None, false)
    CloseoutRejected(error) => {
      if error.contains("HTTP 401") {
        return update(model, Outcome(Failed(model.portal.locale, error)), emit)
      }
      (
        { ..current, closeout_pending: false, },
        Some(portal_failure_message(model.portal.locale, error)),
        true,
      )
    }
  }
  let next = {
    ..model,
    machine_clock_generation: model.machine_clock_generation + 1L,
    portal: {
      ..model.portal,
      self_service: {
        ..rental,
        order: Some(order),
        orders: put_machine_closeout_order(rental.orders, order),
        step: if order.status == AwaitingPayment {
          ContractPayment
        } else {
          Provisioning
        },
        checkout: if rejected {
          rental.checkout
        } else {
          None
        },
        checkout_repair: if rejected {
          rental.checkout_repair
        } else {
          None
        },
        action_loading: false,
        action_error: message,
      },
    },
  }
  (next, machine_clock_command(next, emit))
}
