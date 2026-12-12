///|
test "hosted settlement keeps the accepted month and posts a later credit once" {
  let store = base_store()
  let meter = @commercial.HOSTED_API_REQUEST_METER
  let item = {
    ..usage("hosted", 1L),
    meter,
    unit: "request",
    node_id: "",
    lease_epoch: 0L,
  }
  let price = { ..rate(10L), meter, unit: "request", }
  ignore(store.ingest_usage(item))
  ignore(store.rate_usage("hosted", "charge", price, 4200L))
  ignore(store.rate_usage("hosted", "charge", price, 4200L))
  ignore(
    store.finalize_period(
      "first", "org-a", 1500L, 4000L, "UTC", "CNY", 2, "finance-a", 4500L,
    ),
  )
  ignore(
    store.append_adjustment(
      "credit",
      "org-a",
      "charge",
      Credit,
      @commercial.money(4L, "CNY", 2),
      "Supplier refund",
      4600L,
    ),
  )
  let second = {
    ..item,
    event_id: "next",
    workload_id: "second",
    started_unix_ms: 4000L,
    ended_unix_ms: 4001L,
    observed_unix_ms: 4002L,
  }
  ignore(store.ingest_usage(second))
  ignore(store.rate_usage("next", "second-charge", price, 4800L))
  let usd = { ..second, event_id: "usd", workload_id: "usd", }
  ignore(store.ingest_usage(usd))
  ignore(
    store.rate_usage(
      "usd",
      "usd-charge",
      { ..price, unit_price: @commercial.money(2L, "USD", 2), },
      4900L,
    ),
  )
  let rows = store.hosted_charges(period_of=ms => {
    if ms < 4000L {
      "2026-11"
    } else {
      "2026-12"
    }
  })
  assert_eq(rows.length(), 3)
  let before = rows[2].statement.unwrap()
  assert_eq(before.period, "2026-11")
  assert_eq(before.later_postings, 1L)
  assert_eq(before.net.minor_units, 10L)
  let after = rows[0].statement.unwrap()
  assert_eq(after.period, "2026-12")
  assert_eq(rows[0].calls, 1L)
  assert_eq(rows[0].matched, 1L)
  assert_eq(after.adjustments.minor_units, -4L)
  assert_eq(after.net.minor_units, 6L)
  assert_eq(rows[1].amount.currency, "USD")
  assert_eq(rows[1].statement.unwrap().net.minor_units, 2L)
  assert_eq(store.hosted_charges()[0].amount.minor_units, 20L)
}
