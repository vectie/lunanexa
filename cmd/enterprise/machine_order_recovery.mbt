///|
priv enum MachineOrderSubmissionResult {
  OrderConfirmed(
    @machinecommerce.MachineOrder,
    Array[@commercial_integrations.ExternalRecordView],
    @enterprise_ui.SelfServiceCheckoutRepair?,
  )
  OrderNotFound
  OrderUnconfirmed(Bool)
  OrderRejected(String)
}

///|
priv enum MachineOrderSubmissionAction {
  OrderSubmit
  OrderRecover
  CheckoutRetry
}

///|
fn machine_order_matches_quote(
  model : AppModel,
  order : @machinecommerce.MachineOrder,
  intent : SelfServiceMachineOrderIntent,
) -> Bool {
  guard model.portal.self_service.quote is Some(quote) &&
    model.portal.membership is Some(membership) &&
    membership.active &&
    @enterprise_ui.selected_organization_header(model.portal) ==
    Some(membership.organization_id) else {
    return false
  }
  order.order_id == intent.order_id &&
  order.idempotency_key == intent.idempotency_key &&
  order.quote_id == quote.quote_id &&
  order.organization_id == membership.organization_id &&
  order.tenant_ref == membership.tenant_ref &&
  order.purchaser_subject_ref == membership.subject_ref &&
  order.project_id == quote.project_id &&
  order.offering_id == quote.offering_id &&
  order.quoted_total.minor_units == quote.expected_amount_minor &&
  order.quoted_total.currency == quote.currency &&
  order.quoted_total.scale == quote.money_scale
}

///|
async fn read_machine_orders(
  model : AppModel,
  timeout_ms~ : Int32 = 0,
) -> Array[@machinecommerce.MachineOrder] {
  @json.from_json(
    @json.parse(
      model.request("GET", "/v1/portal/self/machine-orders", timeout_ms~),
    ),
  )
}

///|
async fn recover_machine_order(
  model : AppModel,
  intent : SelfServiceMachineOrderIntent,
  checkout_enqueue_failed~ : Bool = false,
) -> MachineOrderSubmissionResult noraise {
  let orders = try read_machine_orders(model, timeout_ms=15000) catch {
    error if error.to_string().contains("HTTP 401") =>
      return OrderRejected(error.to_string())
    _ => return OrderUnconfirmed(checkout_enqueue_failed)
  } noraise {
    value => value
  }
  guard orders
    .iter()
    .find_first(order => {
      order.order_id == intent.order_id || order.quote_id == intent.quote_id
    })
    is Some(order) else {
    return OrderNotFound
  }
  guard machine_order_matches_quote(model, order, intent) else {
    return OrderUnconfirmed(checkout_enqueue_failed)
  }
  let records = if order.state == AwaitingPayment {
    try request_provider_requests(model, timeout_ms=15000) catch {
      _ => None
    } noraise {
      value => Some(value)
    }
  } else {
    None
  }
  let can_read_payments = model.portal.membership.map_or(false, membership => {
    @portal.role_allows(membership.roles, BillingViewer)
  })
  let checkout_repair : @enterprise_ui.SelfServiceCheckoutRepair? = if checkout_enqueue_failed &&
    order.state == AwaitingPayment &&
    can_read_payments &&
    !records.map_or(false, values => {
      machine_payment_record(order, values) is Some(_)
    }) {
    Some({
      order_id: order.order_id,
      missing_record_confirmed: records is Some(_),
    })
  } else {
    None
  }
  OrderConfirmed(order, records.unwrap_or([]), checkout_repair)
}

///|
async fn submit_machine_order(
  model : AppModel,
  intent : SelfServiceMachineOrderIntent,
) -> MachineOrderSubmissionResult noraise {
  try {
    let response : SelfServiceMachineOrderResponse = @json.from_json(
      @json.parse(
        model.request(
          "POST",
          "/v1/portal/self/machine-orders",
          body=intent.to_json().stringify(),
          timeout_ms=15000,
        ),
      ),
    )
    guard machine_order_matches_quote(model, response.order, intent) &&
      response.entitlement_transaction_ref == "machine-order:" + intent.order_id else {
      fail("unexpected machine order receipt")
    }
    OrderConfirmed(response.order, [response.checkout], None)
  } catch {
    error => {
      let message = error.to_string()
      if [
          "HTTP 400", "HTTP 401", "HTTP 403", "HTTP 404", "HTTP 405", "HTTP 422",
        ].any(status => message.contains(status)) ||
        message.contains("HTTP 503 MachineSshUnavailable") {
        return OrderRejected(message)
      }
      // If the POST took effect, only resume the existing order. Replaying it
      // here would also run checkout queuing again for an incomplete receipt.
      let checkout_enqueue_failed = message.contains(
        "HTTP 503 CommercialPersistenceFailed:",
      )
      match recover_machine_order(model, intent, checkout_enqueue_failed~) {
        OrderNotFound if message.contains("HTTP 409") => OrderRejected(message)
        result => result
      }
    }
  }
}

///|
fn machine_order_submission_command(
  model : AppModel,
  quote_id : String,
  action : MachineOrderSubmissionAction,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  let intent = machine_order_creation_intent(quote_id)
  @rabbita.perform(result => emit(scoped_outcome(model, result)), async fn() noraise {
    let result = match action {
      OrderSubmit => submit_machine_order(model, intent)
      OrderRecover =>
        recover_machine_order(
          model,
          intent,
          checkout_enqueue_failed=model.portal.self_service.order_checkout_enqueue_failed,
        )
      CheckoutRetry => retry_machine_checkout(model, intent)
    }
    MachineOrderResolved(quote_id, result)
  })
}

///|
async fn retry_machine_checkout(
  model : AppModel,
  intent : SelfServiceMachineOrderIntent,
) -> MachineOrderSubmissionResult noraise {
  // The payment record can appear between the previous status read and click.
  match recover_machine_order(model, intent, checkout_enqueue_failed=true) {
    OrderConfirmed(_, _, Some(repair)) if repair.missing_record_confirmed =>
      submit_machine_order(model, intent)
    result => result
  }
}

///|
fn apply_machine_order_submission(
  model : AppModel,
  quote_id : String,
  result : MachineOrderSubmissionResult,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let state = model.portal.self_service
  let retrying_checkout = state.step == ContractPayment &&
    state.order.map(order => order.quote_id) == Some(quote_id)
  guard state.action_loading &&
    state.order_recovery_quote_id == Some(quote_id) &&
    (state.step == Quote || retrying_checkout) &&
    state.quote.map(quote => quote.quote_id) == Some(quote_id) else {
    return (model, @rabbita.none)
  }
  let locale = model.portal.locale
  let next = match result {
    OrderConfirmed(raw, records, checkout_repair) => {
      let order = machine_order_view(raw, state.offerings)
      let checkout = checkout_for_order(Some(raw), records, current_unix_ms())
      {
        ..state,
        selected_product: Some(order.kind),
        order: Some(order),
        orders: [
          order,
          ..state.orders.filter(value => value.order_id != order.order_id),
        ],
        checkout,
        checkout_repair,
        step: if order.status == AwaitingPayment {
          ContractPayment
        } else {
          Provisioning
        },
        order_recovery_quote_id: None,
        order_checkout_enqueue_failed: false,
        action_error: None,
        action_loading: false,
      }
    }
    OrderNotFound =>
      {
        ..state,
        order_recovery_quote_id: None,
        order_checkout_enqueue_failed: false,
        checkout_repair: None,
        action_error: Some(
          portal_copy(
            locale, "No order was found for this quote.", "未找到此报价对应的订单。",
          ),
        ),
        action_loading: false,
      }
    OrderUnconfirmed(checkout_enqueue_failed) if retrying_checkout =>
      {
        ..state,
        order_recovery_quote_id: None,
        order_checkout_enqueue_failed: false,
        checkout_repair: if checkout_enqueue_failed {
          state.checkout_repair.map(repair => {
            ..repair,
            missing_record_confirmed: false,
          })
        } else {
          None
        },
        action_error: Some(
          portal_copy(
            locale, "Could not confirm checkout setup. Refresh payment status.",
            "暂时无法确认支付链接，请刷新付款状态。",
          ),
        ),
        action_loading: false,
      }
    OrderUnconfirmed(checkout_enqueue_failed) =>
      {
        ..state,
        order_checkout_enqueue_failed: checkout_enqueue_failed,
        action_error: Some(
          portal_copy(
            locale, "Could not confirm the order. Check its status again.", "暂时无法确认订单，请再次查询订单状态。",
          ),
        ),
        action_loading: false,
      }
    OrderRejected(error) if error.contains("HTTP 401") =>
      return update(model, Outcome(Failed(locale, error)), emit)
    OrderRejected(error) =>
      {
        ..state,
        order_recovery_quote_id: None,
        order_checkout_enqueue_failed: false,
        action_error: Some(portal_failure_message(locale, error)),
        action_loading: false,
      }
  }
  let next = {
    ..model,
    machine_clock_generation: model.machine_clock_generation + 1L,
    portal: {
      ..model.portal,
      self_service: next,
      success_message: None,
      error_message: None,
    },
  }
  (next, machine_clock_command(next, emit))
}
