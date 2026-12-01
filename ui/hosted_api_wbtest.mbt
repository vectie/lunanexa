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
  }
  let html = hosted_api_offers_view(state, 100L).render_to_string()
  assert_true(html.contains("第三方 API"))
  assert_true(html.contains("已发布"))
  assert_true(html.contains("partner.text"))
  assert_true(html.contains("Partner &lt;public&gt;"))
  assert_true(html.contains("USD 2.501"))
  assert_true(html.contains("输入 1 MiB · 输出 4096 tokens · 并发 2"))
  assert_true(html.contains(">暂停</button>"))
  assert_false(html.contains(">发布</button>"))
  assert_true(
    hosted_api_offers_view(state, 99L).render_to_string().contains("待生效"),
  )
  assert_true(
    hosted_api_offers_view(state, 200L).render_to_string().contains("已到期"),
  )
  let inactive : Array[(@commercial.HostedApiOfferState, String)] = [
    (Draft, "草稿"),
    (Paused, "已暂停"),
  ]
  for (status, label) in inactive {
    let changed = { ..state, hosted_api_offers: [{ ..offer, state: status, }], }
    let missing = hosted_api_offers_view(changed, 150L).render_to_string()
    assert_true(missing.contains(label))
    assert_true(missing.contains("待配置上游"))
    assert_false(missing.contains("<button"))
    let configured = {
      ..changed,
      hosted_api_configured_models: [offer.model_alias],
    }
    let active = hosted_api_offers_view(configured, 150L).render_to_string()
    assert_true(active.contains(">发布</button>"))
    let busy = hosted_api_offers_view(configured, 150L, busy=true).render_to_string()
    assert_true(busy.contains("disabled"))
    let expired = hosted_api_offers_view(configured, 200L).render_to_string()
    assert_false(expired.contains(">发布</button>"))
  }
}
