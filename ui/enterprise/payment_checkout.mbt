///|
fn payment_record_status(
  state : EnterpriseState,
  record : @commercial_integrations.ExternalRecordView,
) -> @rabbita.Html {
  let expired = record.state == Submitted &&
    provider_action_expired(record, state.machine_access.now_unix_ms)
  let unavailable = record.state == Submitted &&
    !expired &&
    usable_provider_action(record, state.machine_access.now_unix_ms) is None
  @html.span(
    class=provider_state_class(
      if expired || unavailable {
        Expired
      } else {
        record.state
      },
    ),
    if expired {
      enterprise_copy(state.locale, CheckoutLinkExpired)
    } else if unavailable {
      copy(state.locale, "Payment link unavailable", "支付链接暂不可用")
    } else {
      provider_state_label(state.locale, record.state)
    },
  )
}

///|
fn selected_payment_action(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
  quote : PaymentCheckoutQuote,
  checkout : @commercial_integrations.ExternalRecordView?,
) -> @rabbita.Html {
  if state.payment_checkout_loading || state.provider_requests_loading {
    return @html.p(
      class="provider-loading",
      attrs=@html.Attrs::build().role("status").aria_live("polite"),
      enterprise_copy(
        state.locale,
        if state.payment_checkout_loading {
          CreatingSecureCheckout
        } else {
          LoadingProviderStatus
        },
      ),
    )
  }
  let active_url = checkout.bind(record => {
    if record.state == Submitted {
      usable_provider_action(record, state.machine_access.now_unix_ms)
    } else {
      None
    }
  })
  let action = match active_url {
    Some(url) =>
      @html.a(
        class="primary-action external-action",
        href=url,
        target=Blank,
        rel="noopener noreferrer",
        escape=true,
        enterprise_copy(state.locale, ContinueWithPaymentProvider),
      )
    None if payment_checkout_available_for_period(state, quote, checkout) =>
      @html.button(
        type_="button",
        class="primary-action",
        on_click=command(emit, SubmitPaymentCheckout(quote.period_id)),
        enterprise_copy(
          state.locale,
          if checkout is Some(_) {
            RenewSecureCheckout
          } else {
            CreateSecureCheckout
          },
        ),
      )
    None if checkout is Some(record) &&
      record.state == Submitted &&
      record.action_url is Some(_) =>
      @html.p(
        class="notice is-warning",
        enterprise_copy(state.locale, TheProviderLinkWasBlockedBecause),
      )
    None => @html.nothing
  }
  @html.div(class="checkout-action", [
    @html.div(attrs=@html.Attrs::build().role("status").aria_live("polite"), [
      match checkout {
        Some(record) => payment_record_status(state, record)
        None =>
          @html.span(
            class="state-pill",
            copy(state.locale, "Awaiting payment", "待付款"),
          )
      },
    ]),
    action,
  ])
}

///|
fn payment_ledger_details(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
  quote : PaymentCheckoutQuote,
) -> @rabbita.Html {
  @controls.advanced(enterprise_copy(state.locale, AdvancedSettings), [
    @html.dl(class="record-meta", [
      @html.div([
        @html.dt(enterprise_copy(state.locale, BillingPeriod)),
        @html.dd([copy_detail(state, emit, quote.period_id)]),
      ]),
      @html.div([
        @html.dt(enterprise_copy(state.locale, AuthoritativeAmount)),
        @html.dd(
          class="mono",
          "\{quote.expected_amount_minor} \{enterprise_copy(state.locale, MinorUnits)}",
        ),
      ]),
      @html.div([
        @html.dt(enterprise_copy(state.locale, CurrencyScale)),
        @html.dd(class="mono", "\{quote.currency} / \{quote.money_scale}"),
      ]),
      @html.div([
        @html.dt(enterprise_copy(state.locale, LedgerRevision)),
        @html.dd(
          "\{quote.ledger_entry_count} \{enterprise_copy(state.locale, Entries)} · \{@contractdoc.format_unix_ms_beijing(quote.ledger_revision_unix_ms)}",
        ),
      ]),
    ]),
  ])
}

///|
fn payment_history_row(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
  quote : PaymentCheckoutQuote?,
  record : @commercial_integrations.ExternalRecordView,
) -> @rabbita.Html {
  let amount = match quote {
    Some(quote) => quote.display_amount
    None =>
      if record.expected_amount_minor is Some(minor_units) &&
        record.currency is Some(currency) &&
        record.money_scale is Some(scale) {
        let total : @commercial.FixedMoney = { minor_units, currency, scale, }
        total.format()
      } else {
        ""
      }
  }
  @html.article(class="provider-request-row", [
    @html.div(class="provider-request-heading", [
      @html.div([
        @html.strong(
          quote.map_or(copy(state.locale, "Payment", "付款"), quote => {
            quote.display_period
          }),
        ),
        if amount == "" {
          @html.nothing
        } else {
          @html.span(amount)
        },
      ]),
      payment_record_status(state, record),
    ]),
    @controls.advanced(enterprise_copy(state.locale, AdvancedSettings), [
      copy_detail(state, emit, record.record_id),
      @html.p(
        "\{record.provider} · \{record.environment} · \{enterprise_copy(state.locale, Updated)} \{@contractdoc.format_unix_ms_beijing(record.updated_unix_ms)}",
      ),
    ]),
  ])
}

///|
fn finalized_period_payment_view(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  guard billing_membership(state) is Some(membership) else {
    return @html.nothing
  }
  let records = payment_requests_by_period(state)
  let selected = selected_checkout_quote(state, records)
  let quotes : Map[String, PaymentCheckoutQuote] = Map([])
  for quote in state.payment_checkout_quotes {
    if records.get(quote.period_id) is Some(record) {
      quotes[record.record_id] = quote
    }
  }
  let history = [
    for record in state.provider_requests if record.kind == Payment &&
    record.organization_id == membership.organization_id => {
      payment_history_row(state, emit, quotes.get(record.record_id), record)
    }
  ]
  @html.div(class="page-stack", [
    @html.section(class="checkout-panel", [
      @html.div(class="section-heading", [
        @html.h3(enterprise_copy(state.locale, OnlinePayment)),
        @controls.icon_button(
          Refresh,
          enterprise_copy(state.locale, RefreshPaymentStatus),
          command(emit, RefreshProviderRequests),
          busy=state.provider_requests_loading || state.payment_checkout_loading,
        ),
      ]),
      match selected {
        Some(quote) =>
          @html.div([
            @html.div(class="checkout-summary", [
              @html.dl(class="checkout-facts", [
                @html.div(class="contract-field", [
                  @html.dt([
                    if state.payment_checkout_quotes.length() > 1 {
                      @html.label(
                        for_="payment-period",
                        enterprise_copy(state.locale, BillingPeriod),
                      )
                    } else {
                      @html.text(enterprise_copy(state.locale, BillingPeriod))
                    },
                  ]),
                  @html.dd([
                    if state.payment_checkout_quotes.length() > 1 {
                      @html.select(
                        id="payment-period",
                        disabled=state.payment_checkout_loading,
                        on_change=text_command(emit, period_id => {
                          SelectPaymentPeriod(period_id)
                        }),
                        [
                          for option in state.payment_checkout_quotes => {
                            @html.option(
                              value=option.period_id,
                              selected=option.period_id == quote.period_id,
                              option.display_period,
                            )
                          }
                        ],
                      )
                    } else {
                      @html.strong(quote.display_period)
                    },
                  ]),
                ]),
                @html.div([
                  @html.dt(enterprise_copy(state.locale, CheckoutTotal)),
                  @html.dd(class="checkout-total", quote.display_amount),
                ]),
              ]),
              selected_payment_action(
                state,
                emit,
                quote,
                records.get(quote.period_id),
              ),
            ]),
            payment_ledger_details(state, emit, quote),
          ])
        None =>
          @html.p(
            class="empty",
            enterprise_copy(state.locale, NoPositiveFinalizedBillingPeriodIs),
          )
      },
    ]),
    @html.details(class="provider-history", [
      @html.summary(enterprise_copy(state.locale, OnlinePaymentActivity)),
      if history.is_empty() {
        @html.p(
          class="empty",
          enterprise_copy(state.locale, NoOnlinePaymentRequestsYet),
        )
      } else {
        @html.div(class="provider-request-list", history)
      },
    ]),
  ])
}
