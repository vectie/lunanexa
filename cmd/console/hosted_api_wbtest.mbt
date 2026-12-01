///|
#warnings("-alert_unstable")
test "the operator hosted API page loads only its own records and retries a failed load" {
  let base = deferred_read_test_model(Overview)
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  assert_false(deferred_read_pending(base, Overview) is Some(HostedApiReads))
  let (opened, _) = update_live(base, Console(Navigate(HostedApis)), emit)
  assert_true(console_page_read_state(opened) is Loading)
  assert_eq(console_read_group_paths(HostedApiReads, ""), [
    "/v1/operator/hosted-api/offers",
  ])
  let initial_read = pending_read_id(opened, HostedApiReads)
  let (failed, _) = update_live(
    opened,
    Outcome(DeferredReadFailed(HostedApiReads, initial_read, false)),
    emit,
  )
  assert_true(failed.console.operator_authenticated)
  let render = fn(model : AppModel) {
    @ui.interactive_view(
      model.console,
      emit.map(message => Console(message)),
      page_read_state=console_page_read_state(model),
      now_unix_ms=100L,
    ).render_to_string()
  }
  assert_true(render(failed).contains("Retry loading"))
  assert_false(render(failed).contains("No third-party APIs configured"))
  let (retrying, _) = update_live(failed, Console(RetryPageRead), emit)
  let retry_id = pending_read_id(retrying, HostedApiReads)
  let reply : HostedApiOffersReply = @json.from_json({
    "configured_models": ["partner.text"],
    "offers": [
      {
        "offer_id": "text-offer",
        "version": "price-2",
        "model_alias": "partner.text",
        "display_name": "Partner Text",
        "publisher": "Partner",
        "state": "Published",
        "price_per_request": {
          "minor_units": "3",
          "currency": "CNY",
          "scale": 3,
        },
        "effective_from_unix_ms": "1",
        "effective_until_unix_ms": "200",
        "maximum_input_bytes": 65536,
        "maximum_output_tokens": 2048,
        "maximum_concurrent_requests": 4,
      },
    ],
  })
  let content = GroupHostedApis(reply)
  let (late, _) = update_live(
    retrying,
    Outcome(DeferredReadLoaded(English, HostedApiReads, initial_read, content)),
    emit,
  )
  assert_true(late == retrying)
  let (loaded, _) = update_live(
    retrying,
    Outcome(DeferredReadLoaded(English, HostedApiReads, retry_id, content)),
    emit,
  )
  assert_true(console_page_read_state(loaded) is Ready)
  assert_eq(loaded.console.hosted_api_offers, reply.offers)
  assert_eq(loaded.console.hosted_api_configured_models, ["partner.text"])
  let html = render(loaded)
  assert_true(html.contains("Partner Text"))
  assert_true(html.contains("CNY 0.003"))
  assert_true(html.contains("Input 64 KiB"))
  assert_false(html.contains("Retry loading"))
}

///|
test "hosted API mutation fences stale actions and reads back a failed update" {
  let base = deferred_read_test_model(HostedApis)
  let offer : @commercial.HostedApiOffer = {
    offer_id: "partner-api",
    version: "v2",
    model_alias: "partner.text",
    display_name: "Partner Text",
    publisher: "Partner",
    state: Draft,
    price_per_request: { minor_units: 1L, currency: "USD", scale: 3, },
    effective_from_unix_ms: 1L,
    effective_until_unix_ms: 32503680000000L,
    maximum_input_bytes: 1048576,
    maximum_output_tokens: 4096,
    maximum_concurrent_requests: 2,
  }
  let model = {
    ..base,
    console: {
      ..base.console,
      hosted_api_offers: [offer],
      hosted_api_configured_models: [offer.model_alias],
    },
    console_read_groups: Map([(HostedApiReads, ReadReady)]),
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let publish = Console(
    ChangeHostedApiOfferState(offer.model_alias, offer.version, Draft),
  )
  let (wrong_version, _) = update_live(
    model,
    Console(ChangeHostedApiOfferState(offer.model_alias, "v1", Draft)),
    emit,
  )
  assert_true(wrong_version == model)
  let (wrong_state, _) = update_live(
    model,
    Console(ChangeHostedApiOfferState(offer.model_alias, offer.version, Paused)),
    emit,
  )
  assert_true(wrong_state == model)
  let unconfigured = {
    ..model,
    console: { ..model.console, hosted_api_configured_models: [], },
  }
  let (rejected, _) = update_live(unconfigured, publish, emit)
  assert_true(rejected == unconfigured)
  let expired = {
    ..model,
    console: {
      ..model.console,
      hosted_api_offers: [{ ..offer, effective_until_unix_ms: 2L, }],
    },
  }
  let (expired_action, _) = update_live(expired, publish, emit)
  assert_true(expired_action == expired)
  let (pending, _) = update_live(model, publish, emit)
  assert_true(console_page_read_state(pending) is Refreshing)
  guard pending.console_read_groups.get(HostedApiReads)
    is Some(ReadRefreshing(id)) else {
    fail("expected an in-flight hosted API write")
  }
  for
    message in [
      publish,
      Console(Refresh),
      Outcome(HostedApiOfferStateChanged("prior-session-write", Err(true))),
    ] {
    let (ignored, _) = update_live(pending, message, emit)
    assert_true(ignored == pending)
  }
  let (back_from_reload, _) = update_live(
    pending,
    Outcome(Loaded(@ui.default_state())),
    emit,
  )
  assert_true(
    back_from_reload.console_read_groups.get(HostedApiReads) ==
    Some(ReadRefreshing(id)),
  )
  let (away, _) = update_live(pending, Console(Navigate(Nodes)), emit)
  let reply : HostedApiOffersReply = {
    offers: [{ ..offer, state: Published, }],
    configured_models: [offer.model_alias],
  }
  let (published, _) = update_live(
    away,
    Outcome(HostedApiOfferStateChanged(id, Ok(reply))),
    emit,
  )
  let (returned, _) = update_live(
    published,
    Console(Navigate(HostedApis)),
    emit,
  )
  assert_true(console_page_read_state(returned) is Ready)
  assert_true(returned.console.hosted_api_offers[0].state is Published)
  let (pause, _) = update_live(
    returned,
    Console(
      ChangeHostedApiOfferState(offer.model_alias, offer.version, Published),
    ),
    emit,
  )
  guard pause.console_read_groups.get(HostedApiReads)
    is Some(ReadRefreshing(pause_id)) else {
    fail("expected an in-flight pause")
  }
  let (rechecking, _) = update_live(
    pause,
    Outcome(HostedApiOfferStateChanged(pause_id, Err(false))),
    emit,
  )
  assert_true(console_page_read_state(rechecking) is Loading)
  assert_true(rechecking.console.error_message is Some(_))
  let retry_id = pending_read_id(rechecking, HostedApiReads)
  let (reload_failed, _) = update_live(
    rechecking,
    Outcome(DeferredReadFailed(HostedApiReads, retry_id, false)),
    emit,
  )
  assert_true(console_page_read_state(reload_failed) is Failed)
  let (retrying, _) = update_live(reload_failed, Console(RetryPageRead), emit)
  assert_true(console_page_read_state(retrying) is Loading)
  let (unauthorized, _) = update_live(
    pause,
    Outcome(HostedApiOfferStateChanged(pause_id, Err(true))),
    emit,
  )
  assert_false(unauthorized.console.operator_authenticated)
  let wire : HostedApiOfferStateChange = {
    model_alias: offer.model_alias,
    expected_version: offer.version,
    expected_state: Draft,
    state: Published,
  }
  assert_eq(Json(wire), {
    "model_alias": "partner.text",
    "expected_version": "v2",
    "expected_state": "Draft",
    "state": "Published",
  })
}
