///|
#derive(ToJson)
priv struct PaymentCheckoutIntent {
  idempotency_key : String
  period_id : String
}

///|
priv enum PaymentCheckoutResult {
  CheckoutConfirmed(@commercial_integrations.ExternalRecordView)
  CheckoutRejected(String)
  CheckoutUnconfirmed
  CheckoutSessionExpired
}

///|
fn derive_payment_checkout_quotes(
  commercial : @commercial.CommercialSnapshot?,
) -> Array[@enterprise_ui.PaymentCheckoutQuote] {
  guard commercial is Some(snapshot) else { return [] }
  let periods = snapshot.finalized_periods.filter(period => {
    period.total.minor_units > 0L &&
    period.total.scale >= 0 &&
    period.total.scale <= 9
  })
  periods.sort_by((left, right) => {
    let by_date = right.finalized_unix_ms.compare(left.finalized_unix_ms)
    if by_date == 0 {
      left.period_id.compare(right.period_id)
    } else {
      by_date
    }
  })
  periods.map(period => {
    let total = period.total
    let start = @contractdoc.format_unix_ms_beijing(period.started_unix_ms)
    let end = @contractdoc.format_unix_ms_beijing(period.ended_unix_ms)
    let start_date = start.split(" ").next().unwrap()
    let end_date = end.split(" ").next().unwrap()
    let digest = @crypto.bytes_to_hex_string(
      @crypto.sha256(@utf8.encode("billing-period:\{period.period_id}")),
    )
    {
      period_id: period.period_id,
      display_period: "\{start_date} – \{end_date}",
      expected_amount_minor: total.minor_units,
      currency: total.currency,
      money_scale: total.scale,
      display_amount: if total.currency == "CNY" && total.scale == 2 {
        "CNY \{@contractdoc.format_cny_minor_units(total.minor_units)}"
      } else {
        total.format()
      },
      idempotency_key: "checkout-\{digest}",
      entitlement_transaction_ref_sha256: "sha256:\{digest}",
      ledger_entry_count: period.entry_ids.length(),
      ledger_revision_unix_ms: period.finalized_unix_ms,
    }
  })
}

///|
async fn submit_period_checkout(
  model : AppModel,
  quote : @enterprise_ui.PaymentCheckoutQuote,
) -> PaymentCheckoutResult noraise {
  guard model.portal.membership is Some(membership) else {
    return CheckoutUnconfirmed
  }
  let matches = fn(record : @commercial_integrations.ExternalRecordView) {
    record.organization_id == membership.organization_id &&
    @enterprise_ui.payment_request_matches_quote(record, quote)
  }
  let intent : PaymentCheckoutIntent = {
    idempotency_key: quote.idempotency_key,
    period_id: quote.period_id,
  }
  let timeout_ms = 10000
  try {
    let response = model.request(
      "POST",
      "/v1/portal/payment-checkouts",
      body=Json(intent).stringify(),
      timeout_ms~,
    )
    let record = @json.from_json(@json.parse(response))
    guard matches(record) else {
      fail("checkout receipt does not match the requested period")
    }
    CheckoutConfirmed(record)
  } catch {
    error if error.to_string().contains("HTTP 401") => CheckoutSessionExpired
    error if ["HTTP 400", "HTTP 403", "CommercialProviderUnavailable"].any(code => {
        error.to_string().contains(code)
      }) => CheckoutRejected(error.to_string())
    _ =>
      try {
        let records = request_provider_requests(model, timeout_ms~)
        let now = current_unix_ms()
        match
          records
          .iter()
          .filter(record => {
            matches(record) &&
            !(record.state == Submitted &&
            record.action_expires_unix_ms.map_or(false, expiry => expiry <= now))
          })
          .last() {
          Some(record) => CheckoutConfirmed(record)
          None => CheckoutUnconfirmed
        }
      } catch {
        error if error.to_string().contains("HTTP 401") =>
          CheckoutSessionExpired
        error if error.to_string().contains("HTTP 403") =>
          CheckoutRejected(error.to_string())
        _ => CheckoutUnconfirmed
      }
  }
}

///|
fn payment_checkout_command(
  model : AppModel,
  quote : @enterprise_ui.PaymentCheckoutQuote,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  @rabbita.perform(
    result => {
      emit(
        scoped_outcome(model, PaymentCheckoutFinished(quote.period_id, result)),
      )
    },
    async fn() noraise { submit_period_checkout(model, quote) },
  )
}

///|
fn begin_period_checkout(
  model : AppModel,
  period_id : String,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let portal = if model.demo_mode {
    model.portal
  } else {
    {
      ..model.portal,
      machine_access: {
        ..model.portal.machine_access,
        now_unix_ms: current_unix_ms(),
      },
    }
  }
  guard model.portal.route == Costs &&
    !model.connecting &&
    !model.portal.loading &&
    !model.portal.provider_requests_loading &&
    (model.demo_mode || model.token != "") &&
    @enterprise_ui.payment_checkout_available(portal) &&
    @enterprise_ui.payment_checkout_quote(portal) is Some(quote) &&
    quote.period_id == period_id &&
    portal.membership is Some(membership) else {
    return (model, @rabbita.none)
  }
  let portal = portal.update(SubmitPaymentCheckout(period_id))
  let next = { ..model, portal, }
  if !model.demo_mode {
    return (next, payment_checkout_command(next, quote, emit))
  }
  let record : @commercial_integrations.ExternalRecordView = {
    record_id: "payment-demo-checkout-\{period_id}",
    organization_id: membership.organization_id,
    kind: Payment,
    provider: "qualified-services-demo",
    environment: "test",
    external_ref_sha256: "sha256:payment-demo-checkout",
    state: Submitted,
    expected_amount_minor: Some(quote.expected_amount_minor),
    currency: Some(quote.currency),
    money_scale: Some(quote.money_scale),
    expected_document_hash: None,
    entitlement_transaction_ref_sha256: Some(
      quote.entitlement_transaction_ref_sha256,
    ),
    action_url: Some("https://pay.example.invalid/checkout/demo"),
    action_expires_unix_ms: Some(portal.machine_access.now_unix_ms + 900000L),
    updated_unix_ms: portal.machine_access.now_unix_ms,
  }
  apply_period_checkout(next, period_id, CheckoutConfirmed(record), emit)
}

///|
fn apply_period_checkout(
  model : AppModel,
  period_id : String,
  result : PaymentCheckoutResult,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.portal.payment_checkout_loading &&
    model.portal.selected_payment_period == Some(period_id) else {
    return (model, @rabbita.none)
  }
  let portal = { ..model.portal, payment_checkout_loading: false, }
  let portal = match result {
    CheckoutConfirmed(record) =>
      {
        ..portal,
        provider_requests: upsert_provider_request(
          portal.provider_requests,
          record,
        ),
      }
    CheckoutRejected(error) =>
      {
        ..portal,
        error_message: Some(portal_failure_message(portal.locale, error)),
      }
    CheckoutSessionExpired if model.token.has_prefix("lnxs_") =>
      return update(model, Outcome(Failed(portal.locale, "HTTP 401")), emit)
    CheckoutUnconfirmed | CheckoutSessionExpired =>
      {
        ..portal,
        error_message: Some(
          portal_copy(
            portal.locale,
            "Could not confirm the payment request. Retry this billing period.",
            "未能确认支付请求，请重试此账期。",
          ),
        ),
      }
  }
  reschedule_payment_clock(model, { ..model, portal, }, emit)
}

///|
fn reschedule_payment_clock(
  previous : AppModel,
  next : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  if machine_clock_deadline(previous) == machine_clock_deadline(next) {
    return (next, @rabbita.none)
  }
  let next = {
    ..next,
    machine_clock_generation: next.machine_clock_generation + 1L,
  }
  (next, machine_clock_command(next, emit))
}
