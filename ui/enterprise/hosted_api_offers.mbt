///|
#derive(Eq)
pub(all) enum HostedApiOffersState {
  NotRequested
  Loading
  Retrying
  Offers(HostedApiOfferCatalog)
  Unavailable
}

///|
#derive(Eq, FromJson)
pub(all) struct HostedApiBillingProject {
  project_id : String
  display_name : String
}

///|
#derive(Eq)
pub(all) struct HostedApiOfferCatalog {
  offers : Array[@commercial.HostedApiOffer]
  billing_projects : Map[String, Array[HostedApiBillingProject]]
}

///|
#derive(Eq)
pub(all) struct HostedApiKeySelection {
  offer : @commercial.HostedApiOffer
  project_id : String
  previous_draft : ApiKeyIssueDraft
}

///|
fn current_hosted_api_offer(
  state : EnterpriseState,
  model_alias : String,
) -> @commercial.HostedApiOffer? {
  guard state.hosted_api_offers is Offers(catalog) else { return None }
  catalog.offers
  .iter()
  .find_first(offer => {
    offer.model_alias == model_alias &&
    hosted_api_offer_effective(offer, state.machine_access.now_unix_ms)
  })
}

///|
fn hosted_api_offer_effective(
  offer : @commercial.HostedApiOffer,
  now : Int64,
) -> Bool {
  offer.state == Published &&
  offer.effective_from_unix_ms <= now &&
  now < offer.effective_until_unix_ms
}

///|
fn hosted_api_billing_projects(
  state : EnterpriseState,
  model_alias : String,
) -> Array[HostedApiBillingProject] {
  guard state.hosted_api_offers is Offers(catalog) &&
    current_hosted_api_offer(state, model_alias) is Some(_) else {
    return []
  }
  catalog.billing_projects.get(model_alias).unwrap_or([])
}

///|
fn can_create_hosted_api_key(state : EnterpriseState) -> Bool {
  state.membership.map_or(false, membership => {
    membership.active && @portal.role_allows(membership.roles, Developer)
  })
}

///|
fn EnterpriseState::open_hosted_api_key(
  self : EnterpriseState,
  model_alias : String,
) -> EnterpriseState {
  let projects = hosted_api_billing_projects(self, model_alias)
  guard current_hosted_api_offer(self, model_alias) is Some(offer) &&
    self.route == Models &&
    !self.loading &&
    can_create_hosted_api_key(self) &&
    !projects.is_empty() else {
    return self
  }
  let project_id = if projects.any(project => {
      project.project_id == self.project_id
    }) {
    self.project_id
  } else if projects.length() == 1 {
    projects[0].project_id
  } else {
    ""
  }
  {
    ..self,
    hosted_api_key: Some({
      offer,
      project_id,
      previous_draft: self.hosted_api_key
      .map(value => value.previous_draft)
      .unwrap_or(self.api_key_issue_draft),
    }),
    api_key_issue_draft: {
      display_name: model_alias,
      model_list_scope: true,
      inference_scope: true,
      allowed_models: model_alias,
      model_sources: {},
      lifetime_days: 30,
      maximum_requests: 100L,
    },
    model_connection_import: None,
    api_key_issue_open: true,
    api_key_revoke_id: None,
    one_time_api_key_secret: None,
    error_message: None,
    success_message: None,
  }
}

///|
fn EnterpriseState::close_hosted_api_key(
  self : EnterpriseState,
) -> EnterpriseState {
  guard self.hosted_api_key is Some(selection) else { return self }
  {
    ..self,
    hosted_api_key: None,
    api_key_issue_draft: selection.previous_draft,
    api_key_issue_open: false,
  }
}

///|
fn hosted_api_key_fields(
  state : EnterpriseState,
  selection : HostedApiKeySelection,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let locale = state.locale
  let offer = selection.offer
  let projects = hosted_api_billing_projects(state, offer.model_alias)
  @html.div(class="account-form", [
    @html.div(class="field", [
      @html.strong(offer.display_name),
      @html.code(offer.model_alias),
      @html.span(hosted_api_request_price(locale, offer)),
    ]),
    if current_hosted_api_offer(state, offer.model_alias) != Some(offer) ||
      (
        selection.project_id != "" &&
        !projects.any(project => project.project_id == selection.project_id)
      ) {
      @html.p(
        class="notice is-error",
        attrs=@html.Attrs::build().role("status"),
        copy(
          locale, "This offer or billing project is no longer current. Close this form to review the latest offers.",
          "报价或计费项目已变更，请关闭表单后查看最新报价。",
        ),
      )
    } else {
      @html.nothing
    },
    @html.div(class="field", [
      @html.label(
        for_="api-key-project-id",
        enterprise_copy(locale, BillingProject),
      ),
      @html.select(
        id="api-key-project-id",
        required=true,
        disabled=state.loading,
        on_change=text_command(emit, value => {
          HostedApiBillingProjectChanged(value)
        }),
        [
          if !projects.any(project => project.project_id == selection.project_id) {
            @html.option(
              value="",
              selected=true,
              disabled=true,
              copy(locale, "Select a billing project", "选择计费项目"),
            )
          } else {
            @html.nothing
          },
          ..projects.map(project => {
            @html.option(
              value=project.project_id,
              selected=selection.project_id == project.project_id,
              if project.display_name == "" {
                project.project_id
              } else {
                project.display_name
              },
            )
          }),
        ],
      ),
    ]),
    @html.details(class="api-key-advanced", [
      @html.summary(enterprise_copy(locale, AdvancedSettings)),
      api_key_quota_field(state, emit),
    ]),
  ])
}

///|
fn hosted_api_request_price(
  locale : @i18n.Locale,
  offer : @commercial.HostedApiOffer,
) -> String {
  offer.price_per_request.format() +
  copy(locale, " / successful request", " / 成功请求")
}

///|
fn hosted_active_keys(
  state : EnterpriseState,
  offer : @commercial.HostedApiOffer,
) -> Array[ApiCredentialView] {
  let projects = hosted_api_billing_projects(state, offer.model_alias)
  guard !projects.is_empty() &&
    hosted_api_offer_effective(offer, state.machine_access.now_unix_ms) &&
    state.membership is Some(membership) &&
    selected_organization_header(state) == Some(membership.organization_id) else {
    return []
  }
  state.api_keys.filter(key => {
    key.organization_id == Some(membership.organization_id) &&
    key.allowed_models.contains(offer.model_alias) &&
    key.maximum_requests > 0L &&
    projects.any(project => key.project_id == Some(project.project_id)) &&
    connection_key_active(state, offer.model_alias, key)
  })
}

///|
/// Only users with a live, funded project key enter here. The provider's
/// published terms do not establish a context window or a free test.
fn hosted_model_detail(
  state : EnterpriseState,
  offer : @commercial.HostedApiOffer,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let locale = state.locale
  let client = state.model_desk.client
  let limits : ClientLimits = {
    input_bytes: offer.maximum_input_bytes,
    independent_input_tokens: None,
    output_tokens: offer.maximum_output_tokens,
    context: 0,
    tools: None,
    revision: None,
    image: false,
  }
  @html.section(class="connection-sheet", [
    @html.div(class="desk-heading", [
      @html.h2(offer.display_name),
      @html.span(offer.publisher),
      @html.strong(hosted_api_request_price(locale, offer)),
    ]),
    client_picker(locale, client, emit),
    client_settings(locale, client, None, Some(limits), emit),
    model_connection_value(locale, "Model ID", offer.model_alias, emit),
    connection_key_actions(
      state,
      offer.model_alias,
      false,
      hosted_active_keys(state, offer),
      emit,
      hosted=true,
    ),
    connection_help(locale, client, offer.model_alias, None, Some(limits), emit),
    @html.p(
      copy(locale, "Concurrent requests", "并发请求") +
      " · " +
      offer.maximum_concurrent_requests.to_string(),
    ),
    if billing_membership(state) is Some(_) {
      @html.button(
        type_="button",
        class="quiet-button",
        on_click=command(emit, Navigate(Costs)),
        enterprise_copy(locale, UsageCosts),
      )
    } else {
      @html.nothing
    },
  ])
}

///|
fn hosted_api_offer_row(
  offer : @commercial.HostedApiOffer,
  state : EnterpriseState,
  can_issue : Bool,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let locale = state.locale
  @html.article(class="hosted-api-offer", [
    @html.details([
      @html.summary([
        @html.span(class="hosted-api-offer-line", [
          @html.strong(offer.display_name),
          @html.code(offer.model_alias),
          @html.span(hosted_api_request_price(locale, offer)),
          if offer.effective_until_unix_ms <= state.machine_access.now_unix_ms {
            @html.span(enterprise_copy(locale, Expired))
          } else {
            @html.nothing
          },
        ]),
      ]),
      @html.dl(class="hosted-api-offer-limits", [
        @html.div([
          @html.dt(copy(locale, "Provider", "提供商")),
          @html.dd(offer.publisher),
        ]),
        @html.div([
          @html.dt(copy(locale, "Maximum input", "输入上限")),
          @html.dd(
            offer.maximum_input_bytes.to_string() +
            copy(locale, " bytes", " 字节"),
          ),
        ]),
        @html.div([
          @html.dt(copy(locale, "Maximum output", "输出上限")),
          @html.dd(offer.maximum_output_tokens.to_string() + " tokens"),
        ]),
        @html.div([
          @html.dt(copy(locale, "Concurrent requests", "并发请求")),
          @html.dd(offer.maximum_concurrent_requests.to_string()),
        ]),
      ]),
    ]),
    @html.div(class="hosted-api-offer-actions", [
      @controls.icon_button(
        Copy,
        copy(locale, "Copy model ID", "复制模型 ID") +
        " · " +
        offer.model_alias,
        command(emit, CopyDetail(offer.model_alias)),
      ),
      if can_issue {
        @html.button(
          type_="button",
          class="quiet-button",
          disabled=state.loading ||
            !hosted_api_offer_effective(offer, state.machine_access.now_unix_ms),
          on_click=command(emit, CreateHostedApiKey(offer.model_alias)),
          enterprise_copy(locale, CreateKey),
        )
      } else {
        @html.nothing
      },
    ]),
  ])
}

///|
fn hosted_api_offers_view(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let locale = state.locale
  let can_issue = can_create_hosted_api_key(state)
  match state.hosted_api_offers {
    Offers(catalog) => {
      let available = catalog.offers.filter(offer => {
        hosted_active_keys(state, offer).is_empty()
      })
      guard !available.is_empty() else { return @html.nothing }
      @html.section(
        class="request-history hosted-api-catalog",
        [
          @html.h2(copy(locale, "Third-party APIs", "第三方 API")),
          @html.style_tag(
            ".hosted-api-catalog h2{margin:0 0 .6rem}.hosted-api-offer{display:grid;grid-template-columns:minmax(0,1fr) auto;align-items:start;gap:.5rem;padding:.35rem 0;border-top:1px solid var(--line)}.hosted-api-offer summary{min-height:44px;padding:.65rem .3rem;cursor:pointer}.hosted-api-offer-line{display:inline-flex;align-items:baseline;flex-wrap:wrap;gap:.35rem 1rem;padding-left:.25rem;max-width:calc(100% - 1.5rem)}.hosted-api-offer-line code{overflow-wrap:anywhere}.hosted-api-offer-limits{display:flex;flex-wrap:wrap;gap:.75rem 1.5rem;margin:0 0 .6rem 1.25rem}.hosted-api-offer-limits dt{color:var(--muted)}.hosted-api-offer-limits dd{margin:0}.hosted-api-offer-actions{display:flex;align-items:center;gap:.25rem}@media(max-width:440px){.hosted-api-offer{grid-template-columns:minmax(0,1fr);gap:.15rem}.hosted-api-offer-actions{justify-content:flex-end}}",
          ),
          ..available.map(offer => {
            let authorized = can_issue &&
              catalog.billing_projects
              .get(offer.model_alias)
              .map_or(false, projects => !projects.is_empty())
            hosted_api_offer_row(offer, state, authorized, emit)
          }),
        ],
      )
    }
    Unavailable | Retrying =>
      @html.section(class="request-history hosted-api-catalog", [
        @html.div(class="section-heading", [
          if state.hosted_api_offers is Retrying {
            @html.p(
              attrs=@html.Attrs::build().role("status"),
              copy(
                locale, "Refreshing third-party APIs…", "正在刷新第三方 API…",
              ),
            )
          } else {
            @html.p(
              attrs=@html.Attrs::build().role("alert"),
              copy(
                locale, "Third-party APIs could not be loaded.", "暂时无法加载第三方 API。",
              ),
            )
          },
          @html.button(
            type_="button",
            class="quiet-button",
            disabled=state.hosted_api_offers is Retrying,
            on_click=command(emit, RefreshHostedApiOffers),
            copy(locale, "Retry", "重试"),
          ),
        ]),
      ])
    _ => @html.nothing
  }
}
