///|
#warnings("-alert_unstable")
test "the operator hosted API page loads only its own records and retries a failed load" {
  let base = deferred_read_test_model(Overview)
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  assert_false(deferred_read_pending(base, Overview) is Some(HostedApiReads))
  let (opened, _) = update_live(base, Console(Navigate(HostedApis)), emit)
  assert_true(console_page_read_state(opened) is Loading)
  assert_eq(console_read_group_paths(HostedApiReads, ""), [])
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
fn hosted_api_draft_fixture() -> @commercial.HostedApiOffer {
  {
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
}

///|
test "hosted API mutation fences stale actions and reads back a failed update" {
  let base = deferred_read_test_model(HostedApis)
  let offer = hosted_api_draft_fixture()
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
  let publish = Console(ChangeHostedApiOfferState(offer))
  for
    stale_offer in [
      { ..offer, version: "v1", },
      { ..offer, state: Paused, },
      {
        ..offer,
        price_per_request: { ..offer.price_per_request, minor_units: 2L, },
      },
    ] {
    let (ignored, _) = update_live(
      model,
      Console(ChangeHostedApiOfferState(stale_offer)),
      emit,
    )
    assert_true(ignored == model)
  }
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
      Outcome(
        HostedApiOfferStateChanged(
          "prior-session-write",
          HostedApiSessionExpired,
        ),
      ),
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
    posted_charges: None,
  }
  let (published, _) = update_live(
    away,
    Outcome(
      HostedApiOfferStateChanged(
        id,
        HostedApiCatalogChecked(reply, confirmed=true),
      ),
    ),
    emit,
  )
  let (reentered, _) = update_live(
    published,
    Console(Navigate(HostedApis)),
    emit,
  )
  assert_true(console_page_read_state(reentered) is Refreshing)
  let read_back = pending_read_id(reentered, HostedApiReads)
  let (returned, _) = update_live(
    reentered,
    Outcome(
      DeferredReadLoaded(
        English,
        HostedApiReads,
        read_back,
        GroupHostedApis(reply),
      ),
    ),
    emit,
  )
  assert_true(console_page_read_state(returned) is Ready)
  assert_true(returned.console.hosted_api_offers[0].state is Published)
  let (manual, _) = update_live(returned, Console(Refresh), emit)
  assert_true(console_page_read_state(manual) is Refreshing)
  assert_false(manual.console.loading)
  assert_true(
    manual.console_read_groups.get(HostedApiReads) is Some(ReadPending(_)),
  )
  let (pause, _) = update_live(
    returned,
    Console(ChangeHostedApiOfferState(reply.offers[0])),
    emit,
  )
  guard pause.console_read_groups.get(HostedApiReads)
    is Some(ReadRefreshing(pause_id)) else {
    fail("expected an in-flight pause")
  }
  let (unchanged, _) = update_live(
    pause,
    Outcome(
      HostedApiOfferStateChanged(
        pause_id,
        HostedApiCatalogChecked(reply, confirmed=false),
      ),
    ),
    emit,
  )
  assert_true(console_page_read_state(unchanged) is Ready)
  assert_true(unchanged.console.error_message is Some(_))
  assert_true(unchanged.console.hosted_api_offers[0].state is Published)
  let (reload_failed, _) = update_live(
    pause,
    Outcome(HostedApiOfferStateChanged(pause_id, HostedApiCatalogUnavailable)),
    emit,
  )
  assert_true(console_page_read_state(reload_failed) is Failed)
  let (retrying, _) = update_live(reload_failed, Console(RetryPageRead), emit)
  assert_true(console_page_read_state(retrying) is Refreshing)
  let (unauthorized, _) = update_live(
    pause,
    Outcome(HostedApiOfferStateChanged(pause_id, HostedApiSessionExpired)),
    emit,
  )
  assert_false(unauthorized.console.operator_authenticated)
  let wire : HostedApiOfferStateChange = {
    model_alias: offer.model_alias,
    expected_version: offer.version,
    expected_state: Draft,
    expected_offer: offer,
    state: Published,
  }
  assert_eq(Json(wire), {
    "model_alias": "partner.text",
    "expected_version": "v2",
    "expected_state": "Draft",
    "expected_offer": Json(offer),
    "state": "Published",
  })
}

///|
extern "js" fn mock_hosted_api_update(
  post_status : Int32,
  post_body : String,
  get_status : Int32,
  get_body : String,
) -> (Bool) -> String =
  #| (postStatus, postBody, getStatus, getBody) => {
  #|   const previousFetch = globalThis.fetch;
  #|   const previousCache = globalThis.__lunanexaGetCache;
  #|   const url = "https://hosted-api-fixture.invalid/v1/operator/hosted-api/offers";
  #|   globalThis.__lunanexaGetCache = {[url]: Promise.resolve('{"offers":[],"configured_models":[]}')};
  #|   const calls = [];
  #|   globalThis.fetch = async (target, options) => {
  #|     if (target !== url && target !== url + ":state") return previousFetch(target, options);
  #|     const post = options.method === "POST";
  #|     calls.push({
  #|       method: options.method,
  #|       path: new URL(target).pathname,
  #|       bounded: options.signal !== undefined,
  #|       body: post ? JSON.parse(options.body) : null
  #|     });
  #|     const [status, body] = post ? [postStatus, postBody] : [getStatus, getBody];
  #|     if (status === 0) throw new Error("reply lost");
  #|     return {ok: status === 200, status, text: async () => body};
  #|   };
  #|   return (restore) => {
  #|     if (restore) {
  #|       globalThis.fetch = previousFetch;
  #|       globalThis.__lunanexaGetCache = previousCache;
  #|     }
  #|     return JSON.stringify(calls);
  #|   };
  #| }

///|
async test "hosted API edits confirm exact offer terms and reconcile through a fresh bounded read" {
  notification_fetch_mutex.acquire()
  defer notification_fetch_mutex.release()
  let draft = hosted_api_draft_fixture()
  let published = { ..draft, state: Published, }
  let encode = fn(offer : @commercial.HostedApiOffer) -> String {
    Json({
      "offers": Json([offer]),
      "configured_models": Json([offer.model_alias]),
    }).stringify()
  }
  let changed_price = {
    ..published,
    price_per_request: { ..published.price_per_request, minor_units: 3L, },
  }
  for
    (post_status, post_body, get_status, get_body, confirmed, calls) in [
      (200, encode(published), 500, "", true, 1),
      (0, "", 200, encode(published), true, 2),
      (200, encode(draft), 200, encode(published), true, 2),
      (200, encode(changed_price), 200, encode(changed_price), false, 2),
      (200, "invalid", 200, encode(draft), false, 2),
      (409, "", 200, encode(draft), false, 2),
      (401, "", 200, encode(draft), false, 1),
      (0, "", 401, "", false, 2),
      (0, "", 503, "", false, 2),
    ] {
    let probe = mock_hosted_api_update(
      post_status, post_body, get_status, get_body,
    )
    defer ignore(probe(true))
    let reply = submit_hosted_api_offer_update(
      "https://hosted-api-fixture.invalid",
      "fixture",
      draft,
      Published,
    )
    if post_status == 401 || get_status == 401 {
      assert_true(reply is HostedApiSessionExpired)
    } else if get_status == 503 {
      assert_true(reply is HostedApiCatalogUnavailable)
    } else {
      guard reply is HostedApiCatalogChecked(catalog, confirmed=actual) else {
        fail("expected verified offer catalog")
      }
      assert_eq(actual, confirmed)
      assert_eq(catalog.offers.length(), 1)
    }
    guard @json.parse(probe(false)) is Array(requests) else {
      fail("expected network calls")
    }
    assert_eq(requests.length(), calls)
    assert_eq(requests[0], {
      "method": "POST",
      "path": "/v1/operator/hosted-api/offers:state",
      "bounded": true,
      "body": {
        "model_alias": draft.model_alias,
        "expected_version": draft.version,
        "expected_state": "Draft",
        "expected_offer": Json(draft),
        "state": "Published",
      },
    })
    if calls == 2 {
      assert_eq(requests[1], {
        "method": "GET",
        "path": "/v1/operator/hosted-api/offers",
        "bounded": true,
        "body": Json::null(),
      })
    }
  }
}
