///|
let operator_hosted_api_offers_path : String = "/v1/operator/hosted-api/offers"

///|
#derive(FromJson)
priv struct HostedApiOffersReply {
  offers : Array[@commercial.HostedApiOffer]
  configured_models : Array[String]
}

///|
#derive(ToJson)
priv struct HostedApiOfferStateChange {
  model_alias : String
  expected_version : String
  expected_state : @commercial.HostedApiOfferState
  state : @commercial.HostedApiOfferState
}

///|
priv enum HostedApiOfferUpdate {
  HostedApiCatalogChecked(HostedApiOffersReply, confirmed~ : Bool)
  HostedApiCatalogUnavailable
  HostedApiSessionExpired
}

///|
async fn load_console_hosted_api_offers(
  endpoint : String,
  token : String,
) -> HostedApiOffersReply {
  @json.from_json(
    parse_console_json(
      request(
        "GET",
        endpoint,
        operator_hosted_api_offers_path,
        token,
        timeout_ms=15000,
      ),
    ),
  )
}

///|
async fn submit_hosted_api_offer_update(
  endpoint : String,
  token : String,
  offer : @commercial.HostedApiOffer,
  state : @commercial.HostedApiOfferState,
) -> HostedApiOfferUpdate noraise {
  let timeout_ms = 15000
  let change : HostedApiOfferStateChange = {
    model_alias: offer.model_alias,
    expected_version: offer.version,
    expected_state: offer.state,
    state,
  }
  let expected = { ..offer, state, }
  try {
    let reply : HostedApiOffersReply = @json.from_json(
      parse_console_json(
        request(
          "POST",
          endpoint,
          operator_hosted_api_offers_path + ":state",
          token,
          body=Json(change).stringify(),
          timeout_ms~,
        ),
      ),
    )
    guard reply.offers.contains(expected) else {
      fail("the catalog did not confirm the offer update")
    }
    HostedApiCatalogChecked(reply, confirmed=true)
  } catch {
    error if http_status_is(error, 401) => HostedApiSessionExpired
    _ =>
      try {
        let reply = load_console_hosted_api_offers(endpoint, token)
        HostedApiCatalogChecked(
          reply,
          confirmed=reply.offers.contains(expected),
        )
      } catch {
        error if http_status_is(error, 401) => HostedApiSessionExpired
        _ => HostedApiCatalogUnavailable
      }
  }
}

///|
fn change_hosted_api_offer_state(
  model : AppModel,
  model_alias : String,
  expected_version : String,
  expected_state : @commercial.HostedApiOfferState,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard !model.demo_mode &&
    model.console.operator_authenticated &&
    model.console.route == HostedApis &&
    !model.console.loading &&
    model.console_read_groups.get(HostedApiReads) == Some(ReadReady) else {
    return (model, @rabbita.none)
  }
  guard model.console.hosted_api_offers
    .iter()
    .find_first(offer => {
      offer.model_alias == model_alias &&
      offer.version == expected_version &&
      offer.state == expected_state
    })
    is Some(offer) &&
    @ui.hosted_api_offer_action(
      offer,
      model.console.hosted_api_configured_models.contains(model_alias),
      current_unix_ms(),
    )
    is Some(state) else {
    return (model, @rabbita.none)
  }
  let read_id = random_identifier("hosted-api-state")
  let groups = model.console_read_groups.copy()
  groups[HostedApiReads] = ReadRefreshing(read_id)
  let next = {
    ..model,
    console_read_groups: groups,
    console: { ..model.console, error_message: None, success_message: None, },
  }
  let cmd = @rabbita.perform(
    result => emit(Outcome(HostedApiOfferStateChanged(read_id, result))),
    async fn() noraise {
      submit_hosted_api_offer_update(
        model.endpoint,
        model.credential,
        offer,
        state,
      )
    },
  )
  (next, cmd)
}

///|
fn apply_hosted_api_offer_state_change(
  model : AppModel,
  read_id : String,
  result : HostedApiOfferUpdate,
) -> (AppModel, @rabbita.Cmd) {
  guard model.console.operator_authenticated &&
    model.console_read_groups.get(HostedApiReads) ==
    Some(ReadRefreshing(read_id)) else {
    return (model, @rabbita.none)
  }
  let groups = model.console_read_groups.copy()
  match result {
    HostedApiCatalogChecked(reply, confirmed~) => {
      groups[HostedApiReads] = ReadReady
      let console = merge_console_group_read(
        model.console,
        GroupHostedApis(reply),
      )
      let console = if !confirmed && console.route == HostedApis {
        {
          ..console,
          error_message: Some(
            console_copy(
              console.locale,
              "Could not confirm the change. The latest API status is shown below.",
              "未能确认变更，下方显示最新 API 状态。",
            ),
          ),
        }
      } else {
        console
      }
      ({ ..model, console_read_groups: groups, console, }, @rabbita.none)
    }
    HostedApiSessionExpired => (console_session_lost(model), @rabbita.none)
    HostedApiCatalogUnavailable => {
      groups.remove(HostedApiReads)
      ({ ..model, console_read_groups: groups, }, @rabbita.none)
    }
  }
}
