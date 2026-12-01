///|
fn hosted_api_key_output_limit(
  portal : @enterprise_ui.EnterpriseState,
) -> Int32? {
  guard portal.hosted_api_key is Some(selection) &&
    portal.hosted_api_offers is Offers(catalog) else {
    return None
  }
  catalog.offers
  .iter()
  .find_first(offer => offer.model_alias == selection.model_alias)
  .map(offer => offer.maximum_output_tokens)
}

///|
#derive(FromJson)
priv struct HostedApiOffersResponse {
  offers : Array[@commercial.HostedApiOffer]
}

///|
fn AppModel::can_read_hosted_api_offers(self : AppModel) -> Bool {
  !self.demo_mode &&
  !self.connecting &&
  self.token != "" &&
  self.portal.route == Models &&
  self.portal.membership.map_or(false, membership => membership.active) &&
  @enterprise_ui.selected_organization_header(self.portal) is Some(_)
}

///|
async fn request_hosted_api_offers(
  model : AppModel,
) -> @enterprise_ui.HostedApiOfferCatalog {
  decode_hosted_api_offers(
    model.request("GET", "/v1/portal/self/hosted-api/offers"),
  )
}

///|
fn decode_hosted_api_offers(
  body : String,
) -> @enterprise_ui.HostedApiOfferCatalog raise {
  let value = @json.parse(body)
  let response : HostedApiOffersResponse = @json.from_json(value)
  let billing_projects = match value {
    { "billing_projects": projects, .. } => @json.from_json(projects)
    _ => Map([])
  }
  {
    offers: response.offers.filter(offer => offer.state == Published),
    billing_projects,
  }
}

///|
fn refresh_hosted_api_offers(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.can_read_hosted_api_offers() &&
    !(model.portal.hosted_api_offers is (Loading | Retrying)) else {
    return (model, @rabbita.none)
  }
  let next = { ..model, portal: model.portal.update(RefreshHostedApiOffers), }
  let cmd = @rabbita.perform(
    result => emit(scoped_outcome(model, HostedApiOffersLoaded(result))),
    async fn() noraise {
      try request_hosted_api_offers(model) catch {
        error => Err(error.to_string())
      } noraise {
        offers => Ok(offers)
      }
    },
  )
  (next, cmd)
}

///|
fn apply_hosted_api_offers(
  model : AppModel,
  result : Result[@enterprise_ui.HostedApiOfferCatalog, String],
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.portal.hosted_api_offers is (Loading | Retrying) else {
    return (model, @rabbita.none)
  }
  let offers : @enterprise_ui.HostedApiOffersState = match result {
    Ok(offers) => Offers(offers)
    Err(error) if model.token.has_prefix("lnxs_") && error.contains("HTTP 401") =>
      return update(model, Outcome(Failed(model.portal.locale, error)), emit)
    Err(_) => Unavailable
  }
  (
    { ..model, portal: { ..model.portal, hosted_api_offers: offers, }, },
    @rabbita.none,
  )
}
