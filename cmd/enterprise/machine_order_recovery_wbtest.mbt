///|
fn install_machine_order_fetch(
  order_json : String,
  checkout_json : String,
  first_read_fails : Bool,
  replay_checkout_json~ : String = "null",
  submission_error~ : String = "",
) -> (Bool) -> String {
  let restore = @fixture.save(["fetch"])
  let calls : Array[@js.Value] = []
  let order = @web.parse(order_json)
  let checkout = @web.parse(checkout_json)
  let replay = @web.parse(replay_checkout_json)
  let mut failed = false
  let mut count = 0
  fn fetch(url : String, options : @js.Value) -> @js.Value {
    let target = @web.url(url)
    let route = @web.field(target, "pathname")
    let verb = @web.field(options, "method")
    let headers = @web.get(options, "headers")
    let scope = @web.field(headers, "X-LunaNexa-Organization")
    let authority = @web.field(headers, "Authorization")
    calls.push(
      @web.as_array([
        @web.value(verb),
        @web.value(route),
        @web.value(scope),
        @web.value(authority),
      ]),
    )
    if route == "/v1/portal/self/machine-orders" && verb == "POST" {
      calls.push(@fixture.body(options))
      if submission_error != "" {
        return @fixture.reply(
          503,
          @web.stringify(
            @web.obj({
              "error": @web.obj({ "code": @web.value(submission_error) }),
            }),
          ),
        )
      }
      guard @web.exists(replay) else {
        return @fixture.reject("connection reset before receipt")
      }
      count += 1
      if count == 1 {
        return @fixture.reply(
          503, "{\"error\":{\"code\":\"CommercialPersistenceFailed\",\"message\":\"machine order was retained but payment checkout could not be queued\"}}",
        )
      }
      return @fixture.reply(
        202,
        @web.stringify(
          @web.obj({
            "order": order,
            "checkout": replay,
            "entitlement_transaction_ref": @web.value(
              "machine-order:" + @web.field(order, "order_id"),
            ),
          }),
        ),
      )
    }
    if route == "/v1/portal/self/machine-orders" && verb == "GET" {
      if first_read_fails && !failed {
        failed = true
        return @fixture.reply(503, "{}")
      }
      return @fixture.reply(
        200,
        if @web.exists(order) {
          "[" + order_json + "]"
        } else {
          "[]"
        },
      )
    }
    if route == "/v1/portal/self/provider-requests" && verb == "GET" {
      guard @web.exists(checkout) else { return @fixture.reply(403, "{}") }
      let records = if @web.truth(
          @web.call(@web.global("Array"), "isArray", [checkout]),
        ) {
        checkout
      } else {
        @web.as_array([checkout])
      }
      return @fixture.reply(
        200,
        @web.stringify(
          @web.obj({
            "schema_version": @web.value("fixture"),
            "organization_id": @web.opt(order, "organization_id"),
            "records": records,
            "reconciliation_exception_count": @web.value(0),
          }),
        ),
      )
    }
    @fixture.reply(404, "{}")
  }
  @fixture.set("fetch", @web.value(fetch))
  fn read(finished : Bool) -> String {
    if finished {
      restore()
    }
    @web.stringify(@web.as_array(calls))
  }
  read
}

///|
async test "checkout refusal for unavailable SSH clears the busy state without lookup" {
  let (model, intent, _) = machine_order_recovery_fixture()
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (pending, _) = update(
    model,
    Portal(SelfService(CreateMachineOrder)),
    emit,
  )
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  let inspect = install_machine_order_fetch(
    "null",
    "null",
    false,
    submission_error="MachineSshUnavailable",
  )
  defer ignore(inspect(true))
  let result = submit_machine_order(pending, intent)
  assert_true(result is OrderRejected(_))
  let (resolved, _) = update(
    pending,
    scoped_outcome(pending, MachineOrderResolved(intent.quote_id, result)),
    emit,
  )
  let rental = resolved.portal.self_service
  assert_eq(rental.step, Quote)
  assert_eq(rental.order, None)
  assert_eq(rental.order_recovery_quote_id, None)
  assert_false(rental.action_loading)
  assert_true(rental.action_error.unwrap().contains("SSH"))
  assert_false(rental.action_error.unwrap().contains("503"))
  guard @json.parse(inspect(false)) is Array(calls) else {
    fail("unexpected fetch calls")
  }
  assert_eq(calls.length(), 2) // The request plus its payload.
}

///|
fn machine_order_recovery_fixture() -> (
  AppModel,
  SelfServiceMachineOrderIntent,
  @machinecommerce.MachineOrder,
) {
  let demo = @enterprise_ui.demo_state()
  let membership = demo.membership.unwrap()
  let raw = mock_machine_order(AwaitingPayment)
  let quote = {
    ..demo.self_service.quote.unwrap(),
    quote_id: "signed-machine-quote",
    offering_id: raw.offering_id,
    project_id: raw.project_id,
    expected_amount_minor: raw.quoted_total.minor_units,
    valid_until_unix_ms: current_unix_ms() + 300000L,
  }
  let intent = machine_order_creation_intent(quote.quote_id)
  let order = {
    ..raw,
    order_id: intent.order_id,
    idempotency_key: intent.idempotency_key,
    quote_id: quote.quote_id,
    organization_id: membership.organization_id,
    tenant_ref: membership.tenant_ref,
    purchaser_subject_ref: membership.subject_ref,
    payment_ref: None,
    payment_event_id: None,
  }
  let model = {
    ..gateway_auth_test_model(),
    token: "lnxs_order_fixture",
    portal: {
      ..demo,
      route: SelfService,
      machine_access: {
        ..demo.machine_access,
        machines: [],
        now_unix_ms: current_unix_ms(),
      },
      self_service: {
        ..demo.self_service,
        step: Quote,
        quote: Some(quote),
        order: None,
        checkout: None,
      },
    },
  }
  (model, intent, order)
}

///|
fn machine_checkout_recovery_fixture(
  order : @machinecommerce.MachineOrder,
  expiry : Int64,
) -> @commercial_integrations.ExternalRecordView {
  {
    record_id: "payment-fixture",
    organization_id: order.organization_id,
    kind: Payment,
    provider: "fixture",
    environment: "test",
    external_ref_sha256: sha256_label("checkout-fixture"),
    state: Submitted,
    expected_amount_minor: Some(order.quoted_total.minor_units),
    currency: Some(order.quoted_total.currency),
    money_scale: Some(order.quoted_total.scale),
    expected_document_hash: None,
    entitlement_transaction_ref_sha256: Some(
      sha256_label("machine-order:" + order.order_id),
    ),
    action_url: Some("https://pay.example.test/order"),
    action_expires_unix_ms: Some(expiry),
    updated_unix_ms: 1000L,
  }
}

///|
async test "machine order lost receipt recovers the exact order and checkout by GET" {
  let (model, intent, order) = machine_order_recovery_fixture()
  let expiry = current_unix_ms() + 60000L
  let checkout = machine_checkout_recovery_fixture(order, expiry)
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  let inspect = install_machine_order_fetch(
    order.to_json().stringify(),
    checkout.to_json().stringify(),
    false,
  )
  defer ignore(inspect(true))
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (pending, _) = update(
    model,
    Portal(SelfService(CreateMachineOrder)),
    emit,
  )
  let result = submit_machine_order(pending, intent)
  let receipt = scoped_outcome(
    pending,
    MachineOrderResolved(intent.quote_id, result),
  )
  let (restored, _) = update(pending, receipt, emit)
  guard restored.portal.self_service.order is Some(restored_order) &&
    restored.portal.self_service.checkout is Some(restored_checkout) else {
    fail("read did not restore the exact order and current checkout")
  }
  assert_eq(restored_order.order_id, order.order_id)
  assert_eq(restored.portal.self_service.step, ContractPayment)
  assert_eq(restored_checkout.action_url, checkout.action_url)
  assert_eq(machine_clock_deadline(restored), Some(expiry))
  let check = (verb, path) => {
    Json([
      Json(verb),
      Json(path),
      Json(order.organization_id),
      Json("Bearer " + model.token),
    ])
  }
  let orders_path = "/v1/portal/self/machine-orders"
  let expected : Json = Json([
    check("POST", orders_path),
    intent.to_json(),
    check("GET", orders_path),
    check("GET", "/v1/portal/self/provider-requests"),
  ])
  assert_eq(@json.parse(inspect(false)), expected)
  let (changed_session, _) = update(
    { ..pending, session_generation: pending.session_generation + 1L, },
    receipt,
    emit,
  )
  assert_eq(changed_session.portal.self_service.order, None)
  let (changed_organization, _) = update(
    {
      ..pending,
      portal: {
        ..pending.portal,
        selected_organization_id: Some("another-organization"),
      },
    },
    receipt,
    emit,
  )
  assert_eq(changed_organization.portal.self_service.order, None)
  let (replaced_quote, _) = update(
    {
      ..pending,
      portal: {
        ..pending.portal,
        self_service: { ..pending.portal.self_service, quote: None, },
      },
    },
    receipt,
    emit,
  )
  assert_eq(replaced_quote.portal.self_service.order, None)
}

///|
async test "machine order status retry is read-only after an uncertain submission" {
  let (model, intent, order) = machine_order_recovery_fixture()
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (pending, _) = update(
    model,
    Portal(SelfService(CreateMachineOrder)),
    emit,
  )
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  let cases : Array[
    (@machinecommerce.MachineOrder?, Bool, @enterprise_ui.SelfServiceStep, Bool),
  ] = [
    (Some(order), true, ContractPayment, true),
    (Some({ ..order, state: PaymentSettled, }), true, Provisioning, false),
    (None, false, Quote, false),
  ]
  for (record, found, next_step, read_checkout) in cases {
    let inspect = install_machine_order_fetch(
      record.map(order => order.to_json().stringify()).unwrap_or("null"),
      "null",
      true,
    )
    defer ignore(inspect(true))
    let first = submit_machine_order(pending, intent)
    assert_true(first is OrderUnconfirmed(false))
    let (uncertain, _) = update(
      pending,
      scoped_outcome(pending, MachineOrderResolved(intent.quote_id, first)),
      emit,
    )
    let (duplicate, _) = update(
      uncertain,
      Portal(SelfService(CreateMachineOrder)),
      emit,
    )
    assert_true(physical_equal(duplicate, uncertain))
    let (requoted, _) = update(
      uncertain,
      Portal(SelfService(RequestQuote)),
      emit,
    )
    assert_true(physical_equal(requoted, uncertain))
    let (checking, _) = update(
      uncertain,
      Portal(SelfService(RecoverMachineOrder)),
      emit,
    )
    assert_true(checking.portal.self_service.action_loading)
    let result = recover_machine_order(checking, intent)
    let (resolved, _) = update(
      checking,
      scoped_outcome(checking, MachineOrderResolved(intent.quote_id, result)),
      emit,
    )
    let rental = resolved.portal.self_service
    assert_eq(rental.order is Some(_), found)
    assert_eq(rental.step, next_step)
    assert_eq(rental.checkout, None)
    assert_eq(rental.order_recovery_quote_id, None)
    assert_false(rental.action_loading)
    guard @json.parse(inspect(false)) is Array(calls) else {
      fail("missing requests")
    }
    assert_eq(calls.length(), if read_checkout { 5 } else { 4 })
    assert_eq(calls[1], intent.to_json())
    assert_true(
      calls[3]
      .stringify()
      .has_prefix("[\"GET\",\"/v1/portal/self/machine-orders\""),
    )
    if !found {
      let (retry, _) = update(
        resolved,
        Portal(SelfService(CreateMachineOrder)),
        emit,
      )
      assert_true(retry.portal.self_service.action_loading)
      assert_eq(
        machine_order_creation_intent(
          retry.portal.self_service.quote.unwrap().quote_id,
        ).to_json(),
        intent.to_json(),
      )
    }
  }
}

///|
test "machine order recovery requires the exact purchaser and signed quote" {
  let (model, intent, order) = machine_order_recovery_fixture()
  assert_true(machine_order_matches_quote(model, order, intent))
  for
    unrelated in [
      { ..order, order_id: "another-order", },
      { ..order, idempotency_key: "another-request", },
      { ..order, quote_id: "another-quote", },
      { ..order, organization_id: "another-company", },
      { ..order, tenant_ref: "another-tenant", },
      { ..order, purchaser_subject_ref: "another-purchaser", },
      { ..order, project_id: "another-project", },
      { ..order, offering_id: "another-offering", },
    ] {
    assert_false(machine_order_matches_quote(model, unrelated, intent))
  }
}

///|
async test "a retained order can explicitly retry only a confirmed missing checkout" {
  let (model, intent, order) = machine_order_recovery_fixture()
  let checkout = machine_checkout_recovery_fixture(
    order,
    current_unix_ms() + 60000L,
  )
  let known_payment = {
    ..checkout,
    state: Pending,
    action_url: None,
    action_expires_unix_ms: None,
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (pending, _) = update(
    model,
    Portal(SelfService(CreateMachineOrder)),
    emit,
  )
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  for
    (records, can_retry) in [
      ("[]", true),
      ("null", false),
      (known_payment.to_json().stringify(), false),
    ] {
    let inspect = install_machine_order_fetch(
      order.to_json().stringify(),
      records,
      false,
      replay_checkout_json=checkout.to_json().stringify(),
    )
    defer ignore(inspect(true))
    let result = submit_machine_order(pending, intent)
    let (retained, _) = update(
      pending,
      scoped_outcome(pending, MachineOrderResolved(intent.quote_id, result)),
      emit,
    )
    let rental = retained.portal.self_service
    assert_eq(rental.order.map(order => order.order_id), Some(order.order_id))
    assert_eq(rental.step, ContractPayment)
    assert_eq(rental.checkout, None)
    assert_eq(
      rental.checkout_repair.map_or(false, repair => {
        repair.missing_record_confirmed
      }),
      can_retry,
    )
    assert_eq(
      @enterprise_ui.render(retained.portal).contains(
        ">Retry checkout setup</button>",
      ),
      can_retry,
    )
    guard @json.parse(inspect(false)) is Array(before) else {
      fail("missing requests")
    }
    assert_eq(before.length(), 4)
    let (retrying, _) = update(
      retained,
      Portal(SelfService(RetryMachineCheckout(order.order_id))),
      emit,
    )
    if !can_retry {
      assert_true(physical_equal(retrying, retained))
      continue
    }
    assert_true(retrying.portal.self_service.action_loading)
    let result = retry_machine_checkout(retrying, intent)
    let (resolved, _) = update(
      retrying,
      scoped_outcome(retrying, MachineOrderResolved(intent.quote_id, result)),
      emit,
    )
    assert_eq(
      resolved.portal.self_service.checkout.map(checkout => checkout.action_url),
      Some(checkout.action_url),
    )
    assert_true(resolved.portal.self_service.checkout_repair is None)
    guard @json.parse(inspect(false)) is Array(after) else {
      fail("missing replay requests")
    }
    assert_eq(after.length(), 8)
    assert_eq(after[7], before[1])
    assert_eq(after[7], intent.to_json())
  }
}
