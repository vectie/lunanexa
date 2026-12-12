///|
#derive(FromJson)
pub(all) struct HostedApiUpstream {
  model_alias : String
  api_base : String
  provider_model : String
  credential_ref : String
}

///|
#derive(FromJson)
pub(all) struct HostedApiConfig {
  offers : Array[@commercial.HostedApiOffer]
  grants : Array[@commercial.HostedApiGrant]
  upstreams : Array[HostedApiUpstream]
}

///|
struct HostedApiServing {
  mut catalog : @commercial.HostedApiCatalog
  runtimes : Map[String, @runtimes.OpenAiTextRuntime]
  grants : Array[@commercial.HostedApiGrant]
  mut overrides : Map[String, HostedOfferStateOverride]
  pending : Map[String, HostedApiExecution]
}

///|
#derive(ToJson, FromJson)
priv struct HostedOfferStateOverride {
  offer_id : String
  offer_version : String
  state : @commercial.HostedApiOfferState
  published_offer : @commercial.HostedApiOffer?
}

///|
let hosted_offers_snapshot_schema : String = "lunanexa.hosted-api-offers.v1"

///|
pub fn HostedApiUpstream::valid_credential_ref(ref_name : String) -> Bool {
  ref_name.length() > 0 &&
  ref_name.length() <= 128 &&
  ref_name.all(c => {
    c.is_ascii_alphabetic() || c.is_ascii_digit() || c == '-' || c == '_'
  })
}

///|
pub async fn ApiService::with_hosted_api(
  self : ApiService,
  config : HostedApiConfig,
  credentials : Map[String, String],
) -> ApiService {
  guard self.management_database is Some(database) else {
    raise Failure("hosted API requires durable commercial persistence")
  }
  let overrides : Map[String, HostedOfferStateOverride] = match
    database.load_snapshot("hosted_api_offers", hosted_offers_snapshot_schema) {
    None => Map([])
    Some(raw) => @json.from_json(@json.parse(raw))
  }
  let offers = config.offers.map(offer => {
    match overrides.get(offer.model_alias) {
      Some(value) if value.offer_id == offer.offer_id &&
        value.offer_version == offer.version =>
        match value.state {
          Published if !config.upstreams.any(route => {
              route.model_alias == offer.model_alias
            }) ||
            (
              value.published_offer is Some(reviewed) &&
              reviewed != { ..offer, state: Published, }
            ) => offer
          _ => { ..offer, state: value.state, }
        }
      _ => offer
    }
  })
  let catalog = @commercial.HostedApiCatalog::new(offers, config.grants)
  let managed_aliases = match self.registry {
    Some(registry) => registry.snapshot().aliases.map(value => value.name)
    None => []
  }
  let runtimes : Map[String, @runtimes.OpenAiTextRuntime] = Map([])
  for route in config.upstreams {
    guard catalog.offer(route.model_alias) is Some(offer) &&
      HostedApiUpstream::valid_credential_ref(route.credential_ref) &&
      credentials.get(route.credential_ref) is Some(credential) &&
      !runtimes.contains(route.model_alias) else {
      raise Failure("invalid or missing hosted API upstream binding")
    }
    runtimes[route.model_alias] = @runtimes.OpenAiTextRuntime::hosted_chat(
      route.api_base,
      route.provider_model,
      credential,
      offer.version,
    )
  }
  for offer in offers {
    guard !managed_aliases.contains(offer.model_alias) &&
      (offer.state != Published || runtimes.contains(offer.model_alias)) else {
      raise Failure(
        "hosted API offer aliases must be distinct and published offers require a binding",
      )
    }
  }
  {
    ..self,
    hosted_api: Some({
      catalog,
      runtimes,
      grants: config.grants.copy(),
      overrides,
      pending: Map([]),
    }),
  }
}

///|
async fn ApiService::hosted_operator_inventory(self : ApiService) -> Json {
  let serving = self.hosted_api
  let offers = serving.map(value => value.catalog.offers()).unwrap_or([])
  let configured_models = match serving {
    Some(value) =>
      offers
      .iter()
      .filter(offer => value.runtimes.contains(offer.model_alias))
      .map(offer => offer.model_alias)
      .to_array()
    None => []
  }
  let fields : Map[String, Json] = {
    "offers": Json(offers),
    "configured_models": Json(configured_models),
  }
  if self.management_database is Some(_) {
    self.commercial_mutex.acquire()
    let months : Map[Int64, String] = Map([])
    let charges = Some(
      self.commercial_store.hosted_charges(period_of=ms => {
        let day = (ms + 28800000L) / 86400000L
        months.get_or_init(day, () => {
          @contractdoc.format_unix_ms_beijing(ms)[:7].to_owned()
        })
      }),
    ) catch {
      _ => None
    }
    self.commercial_mutex.release()
    if charges is Some(rows) {
      fields["posted_charges"] = Json(rows)
    }
  }
  Json::object(fields)
}

///|
async fn ApiService::handle_hosted_api_operator_offers(
  self : ApiService,
  verb : ApiMethod,
  headers : Map[String, String],
) -> HttpReply {
  guard self.operator_authorized(headers) else {
    return api_error(
      401, "Unauthenticated", "valid operator authority is required", false,
    )
  }
  guard verb == Get else {
    return api_error(
      405, "MethodNotAllowed", "offer inventory requires GET", false,
    )
  }
  json_reply(200, self.hosted_operator_inventory())
}

///|
#derive(FromJson)
priv struct HostedOfferStateChange {
  model_alias : String
  expected_version : String
  expected_state : @commercial.HostedApiOfferState
  expected_offer : @commercial.HostedApiOffer?
  state : @commercial.HostedApiOfferState
}

///|
async fn ApiService::handle_hosted_api_offer_state(
  self : ApiService,
  verb : ApiMethod,
  headers : Map[String, String],
  body : String,
) -> HttpReply {
  guard self.operator_identity(headers) is Some(actor) else {
    return api_error(
      401, "Unauthenticated", "valid operator authority is required", false,
    )
  }
  guard verb == Post else {
    return api_error(
      405, "MethodNotAllowed", "changing an offer requires POST", false,
    )
  }
  let intent : HostedOfferStateChange = @json.from_json(@json.parse(body)) catch {
    _ =>
      return api_error(
        400, "InvalidRequest", "invalid hosted API offer state", false,
      )
  }
  let changed = self.change_hosted_api_offer_state(intent)
  match changed {
    Err(reply) => reply
    Ok(transitioned) => {
      if transitioned {
        let now = @async.now()
        let requested = if intent.state == Published {
          "published"
        } else {
          "paused"
        }
        self.with_audit_lock(() => {
          self.store.append_audit(
            self.next_audit(
              actor,
              "hosted-api.offer.state",
              intent.model_alias,
              if intent.expected_state == Published {
                "published"
              } else {
                "unpublished"
              },
              requested,
              "accepted",
              "hosted-offer:\{intent.model_alias}:\{now}",
              now,
            ),
          )
        })
      }
      json_reply(200, self.hosted_operator_inventory())
    }
  }
}

///|
async fn ApiService::change_hosted_api_offer_state(
  self : ApiService,
  intent : HostedOfferStateChange,
) -> Result[Bool, HttpReply] {
  self.commercial_mutex.acquire()
  defer self.commercial_mutex.release()
  guard self.hosted_api is Some(serving) &&
    self.management_database is Some(database) &&
    serving.catalog.offer(intent.model_alias) is Some(offer) else {
    return Err(
      api_error(404, "NotFound", "hosted API offer was not found", false),
    )
  }
  if offer.version != intent.expected_version ||
    (
      intent.expected_offer is Some(expected) &&
      (
        expected.state != intent.expected_state ||
        { ..expected, state: offer.state, } != offer
      )
    ) ||
    (offer.state != intent.state && offer.state != intent.expected_state) {
    return Err(
      api_error(
        409, "HostedApiOfferChanged", "reload the current offer before changing it",
        true,
      ),
    )
  }
  if intent.state == offer.state {
    return Ok(false)
  }
  let eligible = match intent.state {
    Published =>
      serving.runtimes.contains(offer.model_alias) &&
      @async.now() < offer.effective_until_unix_ms
    Paused => offer.state == Published
    Draft => false
  }
  if !eligible {
    return Err(
      api_error(
        409, "HostedApiOfferStateUnavailable", "this offer cannot enter that state",
        false,
      ),
    )
  }
  let overrides = serving.overrides.copy()
  overrides[intent.model_alias] = {
    offer_id: offer.offer_id,
    offer_version: offer.version,
    state: intent.state,
    published_offer: if intent.state == Published {
      Some({ ..offer, state: Published, })
    } else {
      None
    },
  }
  let offers = serving.catalog
    .offers()
    .map(value => {
      if value.model_alias == intent.model_alias {
        { ..value, state: intent.state, }
      } else {
        value
      }
    })
  try {
    let catalog = @commercial.HostedApiCatalog::new(offers, serving.grants)
    database.save_opaque_snapshot(
      "hosted_api_offers",
      hosted_offers_snapshot_schema,
      Json(overrides).stringify(),
    )
    serving.overrides = overrides
    serving.catalog = catalog
  } catch {
    _ =>
      return Err(
        api_error(
          503, "HostedApiOfferSaveFailed", "the offer state could not be saved",
          true,
        ),
      )
  }
  Ok(true)
}

///|
async fn ApiService::handle_hosted_api_customer_offers(
  self : ApiService,
  verb : ApiMethod,
  headers : Map[String, String],
  allow_asserted_subject : Bool,
) -> HttpReply {
  guard verb == Get else {
    return api_error(
      405, "MethodNotAllowed", "offer inventory requires GET", false,
    )
  }
  guard self.portal_store is Some(portal) &&
    self.portal_subject(headers, allow_asserted_subject) is Some(subject) else {
    return api_error(
      401, "Unauthenticated", "enterprise sign-in is required", false,
    )
  }
  guard self.hosted_api is Some(serving) else {
    return json_reply(200, { "offers": [] })
  }
  let view = portal_view_for_request(portal, subject, headers) catch {
    error => return portal_error_reply(error)
  }
  let membership = view.membership
  self.commercial_mutex.acquire()
  defer self.commercial_mutex.release()
  let organization_id = membership.organization_id
  guard self.commercial_store
    .organization(organization_id)
    .map_or(false, value => {
      value.state == Active && value.verification_ref is Some(_)
    }) else {
    return json_reply(200, { "offers": [] })
  }
  let projects = self.commercial_store.projects_for_organization(
    organization_id,
  )
  let now = @async.now()
  let billing_projects : Map[String, Json] = Map([])
  let offers = serving.catalog
    .offers()
    .filter(offer => {
      if !serving.runtimes.contains(offer.model_alias) {
        return false
      }
      let eligible = projects.filter(project => {
        serving.catalog.offer_for_project(
          offer.model_alias,
          membership.tenant_ref,
          organization_id,
          project.project_id,
          now,
        )
        is Some(_)
      })
      if eligible.is_empty() {
        return false
      }
      billing_projects[offer.model_alias] = Json(
        eligible.map(project => {
          "project_id": project.project_id,
          "display_name": project.display_name,
        }),
      )
      true
    })
  json_reply(200, {
    "offers": Json(offers),
    "billing_projects": Json(billing_projects),
  })
}
