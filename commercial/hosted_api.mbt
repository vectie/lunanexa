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

///|
/// Charges use the acceptance month. Linked adjustments take effect in
/// their own posting month. Later postings never move an accepted call.
#derive(Eq, ToJson, FromJson)
pub(all) struct HostedStatement {
  period : String
  later_postings : Int64
  adjustments : FixedMoney
  net : FixedMoney
}

///|
/// Posted charges before adjustments. Group by the terms on the ledger even
/// when an offer has been repriced or withdrawn from the current catalogue.
#derive(Eq, ToJson, FromJson)
pub(all) struct HostedCharges {
  statement : HostedStatement?
  offer_id : String
  version : String
  organization_id : String
  project_id : String
  calls : Int64
  matched : Int64
  amount : FixedMoney
}

///|
pub fn CommercialStore::hosted_charges(
  self : CommercialStore,
  period_of? : (Int64) -> String,
) -> Array[HostedCharges] raise CommercialError {
  let groups : Map[
    (String, String, String, String, String, String, Int32),
    HostedCharges,
  ] = Map([])
  for entry in self.entries.values() {
    guard entry.meter == HOSTED_API_REQUEST_METER &&
      (entry.kind == Charge || period_of is Some(_)) else {
      continue
    }
    let posted = period_of.map_or("", period => period(entry.recorded_unix_ms))
    let period = if entry.kind == Charge && period_of is Some(month) {
      month(entry.service_started_unix_ms)
    } else {
      posted
    }
    let key = (
      period,
      entry.rate_card_id,
      entry.rate_card_version,
      entry.organization_id,
      entry.project_id,
      entry.amount.currency,
      entry.amount.scale,
    )
    let row = groups.get_or_init(key, () => {
      statement: period_of.map(_ => {
        period,
        later_postings: 0L,
        adjustments: { ..entry.amount, minor_units: 0L, },
        net: { ..entry.amount, minor_units: 0L, },
      }),
      offer_id: entry.rate_card_id,
      version: entry.rate_card_version,
      organization_id: entry.organization_id,
      project_id: entry.project_id,
      calls: 0L,
      matched: 0L,
      amount: { ..entry.amount, minor_units: 0L, },
    })
    let statement = match row.statement {
      None => None
      Some(total) =>
        Some({
          ..total,
          adjustments: if entry.kind == Charge {
            total.adjustments
          } else {
            total.adjustments.add(entry.amount)
          },
          net: total.net.add(entry.amount),
          later_postings: if posted != period {
            total.later_postings + 1L
          } else {
            total.later_postings
          },
        })
    }
    if entry.kind != Charge {
      groups[key] = { ..row, statement, }
      continue
    }
    let matched = self.observations.get(entry.source_event_id) is Some(usage) &&
      usage.organization_id == row.organization_id &&
      usage.project_id == row.project_id &&
      usage.meter == entry.meter &&
      usage.quantity == 1L &&
      entry.quantity == 1L &&
      self.rated_events.get(entry.source_event_id) == Some(entry.entry_id)
    groups[key] = {
      ..row,
      statement,
      calls: checked_add_int64(row.calls, entry.quantity),
      matched: if matched {
        row.matched + 1L
      } else {
        row.matched
      },
      amount: row.amount.add(entry.amount),
    }
  }
  let rows = groups.values().to_array()
  rows.sort_by((a, b) => {
    if a.statement is Some(left) &&
      b.statement is Some(right) &&
      left.period != right.period {
      return right.period.compare(left.period)
    }
    for
      (x, y) in [
        (a.offer_id, b.offer_id),
        (a.version, b.version),
        (a.organization_id, b.organization_id),
        (a.project_id, b.project_id),
        (a.amount.currency, b.amount.currency),
      ] {
      if x != y {
        return x.compare(y)
      }
    }
    a.amount.scale.compare(b.amount.scale)
  })
  rows
}
