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
async fn load_console_hosted_api_offers(
  endpoint : String,
  token : String,
) -> HostedApiOffersReply {
  @json.from_json(
    parse_console_json(
      request("GET", endpoint, operator_hosted_api_offers_path, token),
    ),
  )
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
  let change : HostedApiOfferStateChange = {
    model_alias,
    expected_version,
    expected_state,
    state,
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
      try {
        let reply : HostedApiOffersReply = @json.from_json(
          parse_console_json(
            request(
              "POST",
              model.endpoint,
              operator_hosted_api_offers_path + ":state",
              model.credential,
              body=Json(change).stringify(),
            ),
          ),
        )
        Ok(reply)
      } catch {
        error => Err(http_status_is(error, 401))
      }
    },
  )
  (next, cmd)
}

///|
fn apply_hosted_api_offer_state_change(
  model : AppModel,
  read_id : String,
  result : Result[HostedApiOffersReply, Bool],
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.console.operator_authenticated &&
    model.console_read_groups.get(HostedApiReads) ==
    Some(ReadRefreshing(read_id)) else {
    return (model, @rabbita.none)
  }
  let groups = model.console_read_groups.copy()
  match result {
    Ok(reply) => {
      groups[HostedApiReads] = ReadReady
      (
        {
          ..model,
          console_read_groups: groups,
          console: merge_console_group_read(
            model.console,
            GroupHostedApis(reply),
          ),
        },
        @rabbita.none,
      )
    }
    Err(true) => (console_session_lost(model), @rabbita.none)
    Err(false) => {
      // A timeout can follow a committed write. Reconcile the catalog before
      // offering another state change.
      groups.remove(HostedApiReads)
      let next = { ..model, console_read_groups: groups, }
      if next.console.route == HostedApis {
        let console = {
          ..next.console,
          error_message: Some(
            console_copy(
              next.console.locale,
              "Could not confirm the update. Check the latest API status.",
              "未能确认更新，请核对最新 API 状态。",
            ),
          ),
        }
        schedule_deferred_reads({ ..next, console, }, HostedApis, emit)
      } else {
        (next, @rabbita.none)
      }
    }
  }
}
