///|
fn checkout_fixture_record(
  model : AppModel,
  quote : @enterprise_ui.PaymentCheckoutQuote,
) -> @commercial_integrations.ExternalRecordView {
  let original = @enterprise_ui.demo_state().provider_requests[0]
  {
    ..original,
    record_id: "fixture-checkout-\{quote.period_id}",
    organization_id: model.portal.membership.unwrap().organization_id,
    kind: Payment,
    state: Pending,
    expected_amount_minor: Some(quote.expected_amount_minor),
    currency: Some(quote.currency),
    money_scale: Some(quote.money_scale),
    entitlement_transaction_ref_sha256: Some(
      quote.entitlement_transaction_ref_sha256,
    ),
    action_url: None,
    action_expires_unix_ms: None,
  }
}

///|
fn checkout_fixture_model() -> (
  AppModel,
  @enterprise_ui.PaymentCheckoutQuote,
  @enterprise_ui.PaymentCheckoutQuote,
) {
  let demo = @enterprise_ui.demo_state()
  let recent = demo.payment_checkout_quotes[0]
  let old = {
    ..recent,
    period_id: "earlier-period",
    idempotency_key: "earlier-period-key",
    entitlement_transaction_ref_sha256: "sha256:earlier-period",
  }
  (
    {
      ..gateway_auth_test_model(),
      token: "lnxs_fixture",
      portal: {
        ..demo,
        route: Costs,
        provider_requests: [],
        payment_checkout_quotes: [recent, old],
        selected_payment_period: Some(old.period_id),
      },
    },
    recent,
    old,
  )
}

///|
test "billing period actions reject stale clicks and late checkout results" {
  let (model, recent, old) = checkout_fixture_model()
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let wrong_period = Portal(SubmitPaymentCheckout(recent.period_id))
  assert_true(update(model, wrong_period, emit).0 == model)
  let request = Portal(SubmitPaymentCheckout(old.period_id))
  let (pending, _) = update(model, request, emit)
  assert_true(pending.portal.payment_checkout_loading)
  assert_true(pending.portal.selected_payment_period == Some(old.period_id))
  assert_true(update(pending, request, emit).0 == pending)
  assert_true(
    update(pending, Portal(RefreshProviderRequests), emit).0 == pending,
  )
  let old_reply = scoped_outcome(
    pending,
    PaymentCheckoutFinished(
      old.period_id,
      CheckoutConfirmed(checkout_fixture_record(model, old)),
    ),
  )
  let (unrelated, _) = update(
    pending,
    scoped_outcome(
      pending,
      PaymentCheckoutFinished(
        recent.period_id,
        CheckoutConfirmed(checkout_fixture_record(model, recent)),
      ),
    ),
    emit,
  )
  assert_true(unrelated == pending)
  let new_authority = {
    ..pending,
    session_generation: pending.session_generation + 1L,
  }
  assert_true(update(new_authority, old_reply, emit).0 == new_authority)
  let (done, _) = update(pending, old_reply, emit)
  assert_false(done.portal.payment_checkout_loading)
  assert_true(
    done.portal.provider_requests == [checkout_fixture_record(model, old)],
  )
  let (retryable, _) = update(
    pending,
    scoped_outcome(
      pending,
      PaymentCheckoutFinished(old.period_id, CheckoutUnconfirmed),
    ),
    emit,
  )
  assert_false(retryable.portal.payment_checkout_loading)
  assert_true(retryable.portal.error_message is Some(_))
  assert_true(
    update(retryable, request, emit).0.portal.payment_checkout_loading,
  )
}

///|
test "provider refresh arms the billing link expiry and exposes renewal once expired" {
  let (base, _, old) = checkout_fixture_model()
  let model = {
    ..base,
    session_expires_unix_ms: None,
    portal: {
      ..base.portal,
      machine_access: { ..base.portal.machine_access, machines: [], },
      self_service: { ..base.portal.self_service, quote: None, checkout: None, },
    },
  }
  let expiry = model.portal.machine_access.now_unix_ms + 2000L
  let record = {
    ..checkout_fixture_record(model, old),
    state: Submitted,
    action_url: Some("https://pay.example.invalid/fixture"),
    action_expires_unix_ms: Some(expiry),
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  assert_eq(machine_clock_deadline(model), None)
  let (visible, _) = update(
    model,
    scoped_outcome(model, ProviderRequestsLoaded([record])),
    emit,
  )
  assert_eq(machine_clock_deadline(visible), Some(expiry))
  assert_eq(
    visible.machine_clock_generation,
    model.machine_clock_generation + 1L,
  )
  assert_false(@enterprise_ui.payment_checkout_available(visible.portal))
  let (expired, _) = update(
    visible,
    Outcome(MachineClockAdvanced(expiry, visible.machine_clock_generation)),
    emit,
  )
  assert_eq(machine_clock_deadline(expired), None)
  assert_true(@enterprise_ui.payment_checkout_available(expired.portal))
}

///|
fn install_checkout_period_fixture(
  company : String,
  post_status : Int32,
  post_body : String,
  get_body : String,
) -> (Bool) -> String {
  let restore = @fixture.save(["fetch"])
  let calls : Array[@js.Value] = []

  fn fetch(url : String, options : @js.Value) -> @js.Value {
    let target = @web.url(url)
    let route = @web.field(target, "pathname")
    let verb = @web.field(options, "method")
    let headers = @web.get(options, "headers")
    let signal = @web.opt(options, "signal")
    let scope = @web.field(headers, "X-LunaNexa-Organization")
    let post = verb == "POST"
    let bounded = @web.exists(signal)
    guard scope == company && bounded else {
      return @fixture.reject("checkout scope or timeout missing")
    }
    calls.push(
      @web.obj({
        "method": @web.value(verb),
        "path": @web.value(route),
        "body": @fixture.body(options),
      }),
    )
    if post && post_status == 0 {
      return @fixture.reject("checkout response lost")
    }
    if post {
      @fixture.reply(post_status, post_body)
    } else {
      @fixture.reply(200, get_body)
    }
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
async test "checkout transport verifies or reconciles the selected company's exact period" {
  let (model, recent, old) = checkout_fixture_model()
  let old_record = checkout_fixture_record(model, old)
  let unrelated = checkout_fixture_record(model, recent)
  let wrong_company = { ..old_record, organization_id: "other-company", }
  let expired = {
    ..old_record,
    state: Submitted,
    action_expires_unix_ms: Some(1L),
  }
  let org = model.portal.selected_organization_id.unwrap()
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  for
    (post_status, returned, read_records, confirmed, reads) in [
      (202, old_record, [], true, 0),
      (0, old_record, [unrelated, old_record, wrong_company], true, 1),
      (202, unrelated, [expired, unrelated, wrong_company], false, 1),
      (401, old_record, [], false, 0),
      (403, old_record, [], false, 0),
    ] {
    let snapshot : @commercial_integrations.IntegrationSnapshot = {
      schema_version: "fixture",
      organization_id: org,
      records: read_records,
      reconciliation_exception_count: 0,
    }
    let inspect = install_checkout_period_fixture(
      org,
      post_status,
      returned.to_json().stringify(),
      snapshot.to_json().stringify(),
    )
    defer ignore(inspect(true))
    let resolved = submit_period_checkout(model, old)
    match resolved {
      CheckoutConfirmed(record) => {
        assert_true(confirmed)
        assert_true(record == old_record)
      }
      CheckoutSessionExpired => assert_eq(post_status, 401)
      CheckoutRejected(error) => {
        assert_eq(post_status, 403)
        assert_true(error.contains("HTTP 403"))
      }
      CheckoutUnconfirmed => {
        assert_false(confirmed)
        assert_eq(post_status, 202)
      }
    }
    guard @json.parse(inspect(false)) is Array(requests) &&
      requests[0]
      is {
        "method": "POST",
        "path": "/v1/portal/payment-checkouts",
        "body": {
          "period_id": String(period),
          "idempotency_key": String(key),
          ..
        },
        ..
      } else {
      fail("missing checkout write")
    }
    assert_eq(period, old.period_id)
    assert_eq(key, old.idempotency_key)
    assert_eq(requests.length(), reads + 1)
    if reads == 1 {
      assert_true(
        requests[1]
        is { "method": "GET", "path": "/v1/portal/self/provider-requests", .. },
      )
    }
  }
}
