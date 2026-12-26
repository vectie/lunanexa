///|
/// A client is a presentation choice only. Never persist credentials here.
#derive(Eq)
pub(all) enum ConnectionClient {
  OpenAI
  WorkBuddy
  Trae
}

///|
#derive(Eq)
pub(all) enum ModelSection {
  Reserved
  PublicModel(String)
  Vendor(String)
  TrialAccess
  Discover
}

///|
#derive(Eq)
pub(all) struct ModelDesk {
  section : ModelSection
  client : ConnectionClient
  key_id : String?
  detail : Bool
}

///|
#derive(Eq)
pub(all) enum ModelDeskMessage {
  OpenSection(ModelSection)
  MyModels
  ShowDetail
  BackToList
  ChooseClient(ConnectionClient)
  ChooseKey(String)
  ShowQr(String, Bool)
}

///|
fn initial_desk() -> ModelDesk {
  { section: Reserved, client: OpenAI, key_id: None, detail: false, }
}

///|
fn EnterpriseState::change_connection(
  self : EnterpriseState,
  desk : ModelDesk,
) -> EnterpriseState {
  {
    ..self,
    model_desk: desk,
    revealed_api_key: None,
    api_key_secret_request: None,
    api_key_secret_generation: self.api_key_secret_generation + 1L,
    model_connection_import: None,
    company_probe: None,
    success_message: None,
    error_message: None,
  }
}

///|
fn EnterpriseState::update_desk(
  self : EnterpriseState,
  message : ModelDeskMessage,
) -> EnterpriseState {
  let desk = self.model_desk
  match message {
    ChooseClient(client) => { ..self, model_desk: { ..desk, client, }, }
    ShowQr(model, shared) => {
      let cleared = self.change_connection(desk)
      let next = { ..cleared, company_probe: self.company_probe, }.update(
        OpenModelConnectionQr(model),
      )
      {
        ..next,
        model_connection_import: next.model_connection_import.map(value => {
          ..value,
          shared: Some(shared),
        }),
      }
    }
    ChooseKey(key_id) =>
      self.change_connection({ ..desk, key_id: Some(key_id), })
    MyModels => {
      let next = self.update_desk(OpenSection(Reserved))
      { ..next, model_desk: { ..next.model_desk, detail: false, }, }
    }
    ShowDetail => { ..self, model_desk: { ..desk, detail: true, }, }
    BackToList => {
      let next = self.change_connection({ ..desk, detail: false, })
      {
        ..next,
        company_probe: self.company_probe,
        company_rollout: None,
        deliveries: {
          ..self.deliveries,
          external_stop_confirmation: false,
          external_start_confirmation: false,
        },
      }
    }
    OpenSection(section) => {
      let next = self.change_connection({
        ..desk,
        section,
        key_id: None,
        detail: section != Discover,
      })
      {
        ..next,
        route: Models,
        company_rollout: None,
        deliveries: {
          ..next.deliveries,
          external_stop_confirmation: false,
          external_start_confirmation: false,
        },
      }
    }
  }
}

///|
fn model_tab(
  locale : @i18n.Locale,
  selected : Bool,
  section : ModelSection,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  @html.button(
    type_="button",
    class=if selected { "desk-tab selected" } else { "desk-tab" },
    attrs=@html.Attrs::build().aria_pressed(selected.to_string()),
    on_click=command(
      emit,
      if selected {
        ModelDesk(BackToList)
      } else if section == Reserved {
        ModelDesk(MyModels)
      } else {
        ModelDesk(OpenSection(section))
      },
    ),
    if section == Discover {
      copy(locale, "Discover", "发现模型")
    } else {
      copy(locale, "My models", "我的模型")
    },
  )
}

///|
fn model_row(
  state : EnterpriseState,
  id : String,
  name : String,
  source : String,
  action : EnterpriseMessage,
  status : String,
  ready : Bool,
  selected : Bool,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  @html.button(
    type_="button",
    value=id,
    disabled=state.deliveries.loading || state.loading,
    attrs=@html.Attrs::build().aria_pressed(selected.to_string()),
    class=if selected { "desk-row selected" } else { "desk-row" },
    on_click=command(
      emit,
      if selected {
        ModelDesk(ShowDetail)
      } else {
        action
      },
    ),
    [
      @html.strong(name),
      @html.span([
        @html.span(source),
        @html.span(
          class=if ready { "desk-ready" } else { "desk-unready" },
          status,
        ),
      ]),
    ],
  )
}

///|
fn public_slot_status(
  slot : SharedTrialSlotOption,
  locale : @i18n.Locale,
) -> String {
  if !slot.node_online {
    copy(locale, "Unavailable", "暂不可用")
  } else if !slot.service_responding {
    copy(locale, "Not responding", "服务未响应")
  } else {
    copy(locale, "Ready", "就绪")
  }
}

///|
fn models_view(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let panel = state.deliveries
  let locale = state.locale
  let desk = state.model_desk
  let selected = panel.external_model
  let services = if panel.shared_models.is_empty() && selected is Some(service) {
    [service]
  } else {
    panel.shared_models
  }
  let public = panel.options.shared_trials.filter(s => s.kind == "Text")
  let vendors = match state.hosted_api_offers {
    Offers(catalog) =>
      catalog.offers.filter(offer => {
        !hosted_active_keys(state, offer).is_empty()
      })
    _ => []
  }
  let trial = state
    .company_trial()
    .filter(t => t.allowed_models.any(name => personal_trial_model(state, name)))
  let section = match desk.section {
    Reserved if selected is None =>
      if public.get(0) is Some(slot) {
        PublicModel(slot.model_alias)
      } else if vendors.get(0) is Some(offer) {
        Vendor(offer.model_alias)
      } else if trial is Some(_) {
        TrialAccess
      } else {
        Discover
      }
    other => other
  }
  let count = services.length() +
    public.length() +
    vendors.length() +
    (if trial is Some(_) { 1 } else { 0 })
  if count == 0 && panel.loading && !panel.loaded && desk.section != Discover {
    return @html.p(
      attrs=@html.Attrs::build().role("status"),
      copy(locale, "Checking model status…", "正在检查模型状态…"),
    )
  }
  let discover = section == Discover
  let detail = desk.detail ||
    panel.external_start_confirmation ||
    panel.external_stop_confirmation ||
    state.company_rollout is Some(_)
  let now = model_service_browser_time()
  let delivery = (count == 0 && panel.error is Some(_)) ||
    panel.company_workspace.map_or(false, w => w.status == "NeedsActivation") ||
    panel.api_access is Some(_) ||
    panel.operations.any(o => o.kind == "ModelApi") ||
    (
      !panel.options.reservations.is_empty() &&
      panel.options.templates.any(t => t.kind == "ModelApi")
    )
  @html.div(class="page-stack model-desk", [
    @html.style_tag(model_desk_css),
    if count > 0 {
      @html.div(class="desk-tabs", [
        model_tab(locale, !discover, Reserved, emit),
        model_tab(locale, discover, Discover, emit),
        @controls.icon_button(
          Refresh,
          copy(locale, "Refresh status", "刷新状态"),
          command(emit, Delivery(Refresh)),
          busy=panel.loading,
        ),
      ])
    } else {
      @html.h2(copy(locale, "Discover", "发现模型"))
    },
    if !delivery && panel.error is Some(error) {
      @html.div(class="desk-notice", attrs=@html.Attrs::build().role("alert"), [
        @html.span(error),
        if count == 0 {
          @html.button(
            type_="button",
            class="quiet-button",
            on_click=command(emit, Delivery(Refresh)),
            copy(locale, "Retry", "重试"),
          )
        } else {
          @html.nothing
        },
      ])
    } else {
      @html.nothing
    },
    if discover {
      @html.div(class="page-stack", [
        if trial is None {
          personal_trial_panel(state, emit)
        } else {
          @html.nothing
        },
        shared_trial_panel(state, emit, video_only=true),
        hosted_api_offers_view(state, emit),
        model_catalog_view(state, emit),
      ])
    } else {
      @html.div(
        class=if count < 2 {
          "desk-main single"
        } else if detail {
          "desk-main detail"
        } else {
          "desk-main"
        },
        [
          if count > 1 {
            @html.div(
              class="desk-list",
              [
                ..services.map(s => {
                  model_row(
                    state,
                    s.service_id,
                    s.model_alias,
                    source_label(state, "company"),
                    Delivery(SelectSharedModel(s.service_id)),
                    model_service_status_label(s, now, locale),
                    s.ready && s.transition is None && panel.error is None,
                    section == Reserved &&
                    selected.map_or(false, item => {
                      item.service_id == s.service_id
                    }),
                    emit,
                  )
                }),
                ..public.map(s => {
                  model_row(
                    state,
                    s.model_alias,
                    s.model_name,
                    source_label(state, "shared"),
                    ModelDesk(OpenSection(PublicModel(s.model_alias))),
                    public_slot_status(s, locale),
                    s.node_online && s.service_responding && panel.error is None,
                    section == PublicModel(s.model_alias),
                    emit,
                  )
                }),
                ..vendors.map(offer => {
                  model_row(
                    state,
                    offer.model_alias,
                    offer.display_name,
                    offer.publisher,
                    ModelDesk(OpenSection(Vendor(offer.model_alias))),
                    hosted_api_request_price(locale, offer),
                    true,
                    section == Vendor(offer.model_alias),
                    emit,
                  )
                }),
                if trial is Some(t) {
                  model_row(
                    state,
                    "trial",
                    t.allowed_models.join(", "),
                    copy(locale, "Trial", "体验"),
                    ModelDesk(OpenSection(TrialAccess)),
                    copy(locale, "Active", "可用"),
                    true,
                    section == TrialAccess,
                    emit,
                  )
                } else {
                  @html.nothing
                },
              ],
            )
          } else {
            @html.nothing
          },
          @html.section(class="desk-detail", [
            if count > 1 {
              @html.button(
                type_="button",
                class="quiet-button desk-back",
                on_click=command(emit, ModelDesk(BackToList)),
                copy(locale, "Back to models", "返回模型列表"),
              )
            } else {
              @html.nothing
            },
            match section {
              PublicModel(name) if public
                .iter()
                .find_first(s => s.model_alias == name)
                is Some(slot) => {
                let ready = slot.node_online && slot.service_responding
                model_connection_panel(
                  state,
                  slot.model_alias,
                  true,
                  ready,
                  public_slot_status(slot, locale),
                  slot.connection.map(p => p.context).filter(n => n > 0),
                  slot.connection,
                  emit,
                )
              }
              Reserved if selected is Some(service) =>
                company_service_detail(state, service, now, emit)
              Vendor(name) if vendors
                .iter()
                .find_first(o => o.model_alias == name)
                is Some(offer) => hosted_model_detail(state, offer, emit)
              TrialAccess if trial is Some(_) =>
                personal_trial_panel(state, emit)
              _ =>
                @html.div(class="desk-notice", [
                  @html.p(
                    copy(
                      locale, "Service no longer available. Choose a model.", "服务已下架，请重新选择模型。",
                    ),
                  ),
                  @html.button(
                    type_="button",
                    class="quiet-button",
                    on_click=command(emit, ModelDesk(OpenSection(Reserved))),
                    copy(locale, "My models", "我的模型"),
                  ),
                ])
            },
          ]),
        ],
      )
    },
    if delivery &&
      count > 0 &&
      !discover &&
      panel.api_access is None &&
      panel.error is None &&
      panel.stop_confirmation is None &&
      !panel.operations.any(o => o.kind == "ModelApi" && o.in_progress()) &&
      !(panel.company_workspace is Some({ status: "NeedsActivation", .. })) {
      @controls.advanced(
        copy(locale, "Dedicated model APIs", "专属模型 API"),
        [delivery_panel_view(state, emit, "ModelApi")],
      )
    } else if delivery {
      delivery_panel_view(state, emit, "ModelApi")
    } else {
      @html.nothing
    },
    api_key_issue_dialog(state, emit),
    one_time_secret_dialog(state, emit),
    model_connection_qr_dialog(state, emit),
  ])
}

///|
fn model_catalog_view(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  @html.section([
    if state.model_catalog.is_empty() {
      if state.deliveries.loaded &&
        state.deliveries.error is None &&
        (
          state.hosted_api_offers is NotRequested ||
          state.hosted_api_offers is Offers({ offers: [], .. })
        ) &&
        state.trial is None &&
        !state.deliveries.options.shared_trials.any(s => s.kind == "Video") {
        @html.button(
          type_="button",
          class="primary-button",
          on_click=command(emit, SelfService(SelectProduct(SharedMaaS))),
          copy(state.locale, "Request access", "申请访问"),
        )
      } else {
        @html.nothing
      }
    } else {
      @html.div(class="page-stack", [
        @html.h2(enterprise_copy(state.locale, SharedModelCatalog)),
        @html.div(
          class="model-grid",
          [
            for model in state.model_catalog => {
              model_card(
                state,
                emit,
                model.model_id,
                model.alias_name.unwrap_or(model.version),
                model.alias_name is Some(_),
              )
            }
          ],
        ),
      ])
    },
  ])
}
