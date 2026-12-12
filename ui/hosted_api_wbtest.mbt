///|
#warnings("-alert_unstable")
test "hosted API offers distinguish lifecycle windows and show exact public prices and limits" {
  let offer : @commercial.HostedApiOffer = {
    offer_id: "partner-api",
    version: "v1",
    model_alias: "partner.text",
    display_name: "Partner Text",
    publisher: "Partner <public>",
    state: Published,
    price_per_request: { minor_units: 2501L, currency: "USD", scale: 3, },
    effective_from_unix_ms: 100L,
    effective_until_unix_ms: 200L,
    maximum_input_bytes: 1048576,
    maximum_output_tokens: 4096,
    maximum_concurrent_requests: 2,
  }
  let state = {
    ..default_state(),
    locale: ChineseSimplified,
    route: HostedApis,
    hosted_api_offers: [offer],
    hosted_api_configured_models: [offer.model_alias],
  }
  let html = hosted_api_offers_view(state, 100L).render_to_string()
  assert_true(html.contains("第三方 API"))
  assert_true(html.contains("已发布"))
  assert_true(html.contains("partner.text"))
  assert_true(html.contains("Partner &lt;public&gt;"))
  assert_true(html.contains("USD 2.501"))
  assert_true(html.contains("每次成功请求价格"))
  assert_true(html.contains("<details><summary>详情</summary>"))
  assert_true(html.contains("输入 1 MiB · 输出 4096 tokens · 并发 2"))
  assert_true(html.contains(">暂停</button>"))
  assert_false(html.contains(">发布</button>"))
  assert_true(
    hosted_api_offers_view(state, 99L).render_to_string().contains("待生效"),
  )
  assert_true(
    hosted_api_offers_view(state, 200L).render_to_string().contains("已到期"),
  )
  let unconfigured = { ..state, hosted_api_configured_models: [], }
  let blocked = hosted_api_offers_view(unconfigured, 150L).render_to_string()
  assert_true(blocked.contains("上游未配置"))
  assert_true(blocked.contains(">上游配置指南</a>"))
  assert_true(blocked.contains(">暂停</button>"))
  assert_false(blocked.contains("已发布"))
  let inactive : Array[(@commercial.HostedApiOfferState, String)] = [
    (Draft, "草稿"),
    (Paused, "已暂停"),
  ]
  for (status, label) in inactive {
    let changed = {
      ..unconfigured,
      hosted_api_offers: [{ ..offer, state: status, }],
    }
    let missing = hosted_api_offers_view(changed, 150L).render_to_string()
    assert_true(missing.contains(label))
    assert_true(missing.contains("href=\"/docs/?page=hosted-api\""))
    assert_true(missing.contains(">上游配置指南</a>"))
    assert_false(missing.contains("<button"))
    let configured = {
      ..changed,
      hosted_api_configured_models: [offer.model_alias],
    }
    let active = hosted_api_offers_view(configured, 150L).render_to_string()
    assert_true(active.contains(">发布</button>"))
    assert_false(active.contains("/docs/?page=hosted-api"))
    let busy = hosted_api_offers_view(configured, 150L, busy=true).render_to_string()
    assert_true(busy.contains("disabled"))
    let expired = hosted_api_offers_view(configured, 200L).render_to_string()
    assert_false(expired.contains(">发布</button>"))
    assert_false(expired.contains("/docs/?page=hosted-api"))
    assert_true(expired.contains("已到期"))
    assert_false(expired.contains(label))
  }
}

///|
#warnings("-alert_unstable")
test "the empty hosted API catalog links to setup only after the read succeeds" {
  let state = { ..default_state(), route: HostedApis, locale: English, }
  let emit : @rabbita.Emit[ConsoleMessage] = Emit(_ => @rabbita.none)
  let ready = interactive_view(state, emit, page_read_state=Ready).render_to_string()
  assert_true(ready.contains("href=\"/docs/?page=hosted-api\""))
  assert_true(ready.contains(">Provider setup guide</a>"))
  let loading = interactive_view(state, emit, page_read_state=Loading).render_to_string()
  assert_false(loading.contains("/docs/?page=hosted-api"))
  let failed = interactive_view(state, emit, page_read_state=Failed).render_to_string()
  assert_true(failed.contains("Retry loading"))
  assert_false(failed.contains("/docs/?page=hosted-api"))
}

///|
test "supplier totals use exact decimals and reject missing or rounded costs" {
  let amount : @commercial.FixedMoney = {
    minor_units: 2501L,
    currency: "USD",
    scale: 3,
  }
  assert_eq(hosted_difference(amount, "2.400"), Some("USD 0.101"))
  assert_eq(hosted_difference(amount, "3"), Some("USD -0.499"))
  for value in ["", "-1", "1.2345", "1e4", "0.01.6", "9999999999999999999999"] {
    assert_true(hosted_difference(amount, value) is None)
  }
}

///|
#warnings("-alert_unstable")
test "settlement estimates stay on the matching posted version and project" {
  let row : @commercial.HostedCharges = {
    statement: Some({
      period: "2026-12",
      later_postings: 1L,
      adjustments: { minor_units: -100L, currency: "USD", scale: 2, },
      net: { minor_units: 700L, currency: "USD", scale: 2, },
    }),
    offer_id: "archived",
    version: "v1",
    organization_id: "example",
    project_id: "test",
    calls: 2L,
    matched: 2L,
    amount: { minor_units: 800L, currency: "USD", scale: 2, },
  }
  let base = default_state()
  let state = {
    ..base,
    locale: English,
    hosted_charges: Some([row, { ..row, project_id: "other", matched: 1L, }]),
    supplier_cost: Some((row, "5.20")),
  }
  let page = hosted_api_offers_view(state, 100L).render_to_string()
  assert_true(page.contains("archived / v1"))
  assert_true(page.contains("USD 1.80"))
  assert_true(page.contains("2026-12"))
  assert_true(page.contains("USD -1.00"))
  assert_true(page.contains("Posted later"))
  assert_true(page.contains("Check usage"))
  assert_false(
    hosted_api_offers_view({ ..state, hosted_charges: None, }, 100L)
    .render_to_string()
    .contains("USD 1.80"),
  )
}
