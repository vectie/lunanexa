///|
fn mock_machine_order_closeout(
  post_json : String,
  order_json : String,
  first_read_fails~ : Bool = false,
) -> (Bool) -> String {
  let restore = @fixture.save(["fetch"])
  let calls : Array[@js.Value] = []
  let mut first = true
  fn fetch(url : String, options : @js.Value) -> @js.Value {
    let target = @web.url(url)
    let route = @web.field(target, "pathname")
    let verb = @web.field(options, "method")
    let headers = @web.get(options, "headers")
    let signal = @web.opt(options, "signal")
    let scope = @web.field(headers, "X-LunaNexa-Organization")
    let authority = @web.field(headers, "Authorization")
    let post = verb == "POST"
    let bounded = @web.exists(signal)
    guard @web.field(target, "origin") ==
      "https://rental-closeout-fixture.invalid" &&
      bounded else {
      return @fixture.reject("missing request timeout or invalid origin")
    }
    calls.push(
      @web.as_array([
        @web.value(verb),
        @web.value(route),
        @web.value(scope),
        @web.value(authority),
      ]),
    )
    if post {
      calls.push(@fixture.body(options))
      guard post_json != "" else {
        return @fixture.reject("connection reset after the order changed")
      }
      return @fixture.reply(200, post_json)
    }
    if first && first_read_fails {
      first = false
      return @fixture.reply(503, "{}")
    }
    @fixture.reply(200, order_json)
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
fn machine_order_closeout_fixture(
  state : @machinecommerce.MachineOrderState,
) -> (AppModel, @machinecommerce.MachineOrder) {
  let (base, _, original) = machine_order_recovery_fixture()
  let raw = { ..original, state, }
  let order = machine_order_view(raw, base.portal.self_service.offerings)
  let checkout = machine_checkout_recovery_fixture(
    raw,
    current_unix_ms() + 60000L,
  )
  (
    {
      ..base,
      endpoint: "https://rental-closeout-fixture.invalid",
      portal: {
        ..base.portal,
        locale: English,
        self_service: {
          ..base.portal.self_service,
          order: Some(order),
          orders: [order],
          step: if state == AwaitingPayment {
            ContractPayment
          } else {
            Provisioning
          },
          checkout: if state == AwaitingPayment {
            Some(machine_checkout_view(checkout))
          } else {
            None
          },
        },
      },
    },
    raw,
  )
}

///|
async test "lost cancel response holds checkout until a read-only status check finds the exact order" {
  let (model, raw) = machine_order_closeout_fixture(AwaitingPayment)
  let order = model.portal.self_service.order.unwrap()
  let updated = { ..raw, state: Cancelled, generation: raw.generation + 1L, }
  let action : AppMessage = Portal(
    SelfService(CancelMachineOrder(order.order_id, order.generation)),
  )
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let confirm = (staged, result) => {
    update(
      staged,
      scoped_outcome(staged, MachineOrderCloseoutChecked(order, result)),
      emit,
    ).0
  }
  assert_true(
    @enterprise_ui.render(model.portal).contains("Open secure checkout"),
  )
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  let inspect = mock_machine_order_closeout(
    "",
    Json([updated]).stringify(),
    first_read_fails=true,
  )
  defer ignore(inspect(true))
  let pending = update(model, action, emit).0
  assert_true(pending.portal.self_service.order.unwrap().closeout_pending)
  assert_true(pending.portal.self_service.action_loading)
  let pending_html = @enterprise_ui.render(pending.portal)
  assert_false(pending_html.contains("Open secure checkout"))
  assert_false(pending_html.contains("Cancel unpaid order"))
  let unresolved = match
    submit_machine_order_closeout(pending, order, CancelOrder) {
    CloseoutUnconfirmed => confirm(pending, CloseoutUnconfirmed)
    _ =>
      fail(
        "request must remain unresolved until the scoped order read succeeds",
      )
  }
  assert_false(unresolved.portal.self_service.action_loading)
  assert_true(unresolved.portal.self_service.order.unwrap().closeout_pending)
  assert_true(
    @enterprise_ui.render(unresolved.portal).contains("Refresh order"),
  )
  assert_true(update(unresolved, action, emit).0 == unresolved)
  let stale = Outcome(MachineCommerceLoaded([], [raw], None, []))
  let unresolved = update(unresolved, stale, emit).0
  assert_true(unresolved.portal.self_service.order.unwrap().closeout_pending)
  assert_eq(unresolved.portal.self_service.checkout, None)
  let checking = update(
      unresolved,
      Portal(SelfService(RefreshMachineOrders)),
      emit,
    ).0
  assert_true(checking.portal.self_service.action_loading)
  let reply = read_machine_order_closeout(checking, order)
  let message = scoped_outcome(
    checking,
    MachineOrderCloseoutChecked(order, reply),
  )
  let switched = {
    ..checking,
    session_generation: checking.session_generation + 1L,
  }
  assert_true(update(switched, message, emit).0 == switched)
  let resolved = update(checking, message, emit).0
  assert_eq(resolved.portal.self_service.order.unwrap().status, CancelledOrder)
  assert_eq(resolved.portal.self_service.step, Provisioning)
  assert_false(resolved.portal.self_service.action_loading)
  assert_false(resolved.portal.self_service.order.unwrap().closeout_pending)
  let late = update(resolved, stale, emit).0
  assert_eq(late.portal.self_service.order.unwrap().status, CancelledOrder)
  assert_eq(late.portal.self_service.checkout, None)
  guard @json.parse(inspect(false)) is Array(calls) else {
    fail("missing trace")
  }
  assert_eq(calls.length(), 4)
  let headers = [raw.organization_id, "Bearer " + model.token]
  assert_eq(
    calls[0],
    Json(
      [
        "POST",
        "/v1/portal/self/machine-orders/\{raw.order_id}/cancel",
        ..headers,
      ],
    ),
  )
  let read = Json(["GET", "/v1/portal/self/machine-orders", ..headers])
  assert_eq(calls[2], read)
  assert_eq(calls[3], read)
}

///|
async test "termination reads only after an ambiguous response and requires the exact order" {
  let (model, raw) = machine_order_closeout_fixture(Active)
  let order = model.portal.self_service.order.unwrap()
  let updated = {
    ..raw,
    state: TerminationPending,
    generation: raw.generation + 1L,
  }
  let foreign = { ..updated, purchaser_subject_ref: "other-purchaser", }
  let valid_reply = updated.to_json().stringify()
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  let mut submitted_intent = None
  for
    (post, read, expected_reads, confirmed) in [
      (valid_reply, foreign, 0, true),
      ("", updated, 1, true),
      (foreign.to_json().stringify(), foreign, 1, false),
    ] {
    let inspect = mock_machine_order_closeout(post, Json([read]).stringify())
    defer ignore(inspect(true))
    let result = submit_machine_order_closeout(model, order, TerminateOrder)
    if confirmed {
      guard result is CloseoutObserved(value) else {
        fail("valid receipt ignored")
      }
      assert_eq(value.state, TerminationPending)
    } else {
      guard result is CloseoutUnconfirmed else {
        fail("foreign order accepted")
      }
    }
    guard @json.parse(inspect(false)) is Array(calls) else {
      fail("missing trace")
    }
    assert_eq(calls.length(), 2 + expected_reads)
    if submitted_intent is Some(intent) {
      assert_eq(calls[1], intent)
    } else {
      submitted_intent = Some(calls[1])
    }
    assert_eq(
      calls[0],
      Json([
        "POST",
        "/v1/portal/self/machine-orders/\{raw.order_id}/terminate",
        raw.organization_id,
        "Bearer " + model.token,
      ]),
    )
  }
}
