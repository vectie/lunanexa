///|
pub const HOSTED_API_REQUEST_METER : String = "hosted-api-request"

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum HostedApiOfferState {
  Draft
  Published
  Paused
}

///|
/// The customer-facing offer. The upstream URL and credential reference are
/// controller configuration and cannot appear in this projection.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct HostedApiOffer {
  offer_id : String
  version : String
  model_alias : String
  display_name : String
  publisher : String
  state : HostedApiOfferState
  price_per_request : FixedMoney
  effective_from_unix_ms : Int64
  effective_until_unix_ms : Int64
  maximum_input_bytes : Int32
  maximum_output_tokens : Int32
  maximum_concurrent_requests : Int32
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct HostedApiGrant {
  offer_id : String
  tenant_ref : String
  organization_id : String
  project_id : String
  expires_unix_ms : Int64
}

///|
pub struct HostedApiCatalog {
  offers : Map[String, HostedApiOffer]
  grants : Array[HostedApiGrant]
}

///|
pub fn HostedApiCatalog::new(
  offers : Array[HostedApiOffer],
  grants : Array[HostedApiGrant],
) -> HostedApiCatalog raise CommercialError {
  let by_alias : Map[String, HostedApiOffer] = Map([])
  let offer_ids : Set[String] = Set([])
  for offer in offers {
    let rate = offer.rate_card()
    validate_rate_card(rate)
    guard safe_identifier(offer.model_alias) &&
      !offer.model_alias.contains_char('@') &&
      safe_display_name(offer.display_name) &&
      safe_display_name(offer.publisher) &&
      offer.price_per_request.minor_units > 0L &&
      offer.maximum_input_bytes > 0 &&
      offer.maximum_input_bytes <= 1048576 &&
      offer.maximum_output_tokens > 0 &&
      offer.maximum_output_tokens <= 131072 &&
      offer.maximum_concurrent_requests > 0 else {
      raise InvalidInput("invalid hosted API offer")
    }
    guard !offer_ids.contains(offer.offer_id) &&
      !by_alias.contains(offer.model_alias) else {
      raise InvalidInput("duplicate hosted API offer or alias")
    }
    offer_ids.insert(offer.offer_id)
    by_alias[offer.model_alias] = offer
  }
  let grant_keys : Set[(String, String, String, String)] = Set([])
  for grant in grants {
    guard offer_ids.contains(grant.offer_id) &&
      safe_identifier(grant.tenant_ref) &&
      safe_identifier(grant.organization_id) &&
      safe_identifier(grant.project_id) &&
      grant.expires_unix_ms > 0L else {
      raise InvalidInput("invalid hosted API project grant")
    }
    let key = (
      grant.offer_id,
      grant.tenant_ref,
      grant.organization_id,
      grant.project_id,
    )
    guard !grant_keys.contains(key) else {
      raise InvalidInput("duplicate hosted API project grant")
    }
    grant_keys.insert(key)
  }
  { offers: by_alias, grants: grants.copy(), }
}

///|
pub fn HostedApiOffer::rate_card(self : HostedApiOffer) -> RateCard {
  {
    rate_card_id: self.offer_id,
    version: self.version,
    meter: HOSTED_API_REQUEST_METER,
    unit: "request",
    unit_price: self.price_per_request,
    effective_from_unix_ms: self.effective_from_unix_ms,
    effective_until_unix_ms: self.effective_until_unix_ms,
  }
}

///|
pub fn HostedApiCatalog::offer(
  self : HostedApiCatalog,
  model_alias : String,
) -> HostedApiOffer? {
  self.offers.get(model_alias)
}

///|
pub fn HostedApiCatalog::offers(
  self : HostedApiCatalog,
) -> Array[HostedApiOffer] {
  let offers = self.offers.values().to_array()
  offers.sort_by((left, right) => left.model_alias.compare(right.model_alias))
  offers
}

///|
pub fn HostedApiCatalog::offer_for_project(
  self : HostedApiCatalog,
  model_alias : String,
  tenant_ref : String,
  organization_id : String,
  project_id : String,
  now_unix_ms : Int64,
) -> HostedApiOffer? {
  guard self.offers.get(model_alias) is Some(offer) &&
    offer.state == Published &&
    offer.effective_from_unix_ms <= now_unix_ms &&
    now_unix_ms < offer.effective_until_unix_ms &&
    self.grants.any(grant => {
      grant.offer_id == offer.offer_id &&
      grant.tenant_ref == tenant_ref &&
      grant.organization_id == organization_id &&
      grant.project_id == project_id &&
      now_unix_ms < grant.expires_unix_ms
    }) else {
    return None
  }
  Some(offer)
}
