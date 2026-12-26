///|
/// Select only an unambiguous initial choice. An unavailable prior selection
/// stays unavailable until the user chooses again.
pub fn DeliveryPanel::for_route(
  self : DeliveryPanel,
  route : EnterpriseRoute,
) -> DeliveryPanel {
  let kind = match route {
    MachineAccess => "GpuContainer"
    Models => "ModelApi"
    DesktopIde => "Workspace"
    _ => return self
  }
  let choices = self.options.templates.filter(option => option.kind == kind)
  let selected = self.template_selections
    .get(kind)
    .unwrap_or(
      if selected_delivery_template(self).map_or(false, option => {
          option.kind == kind
        }) {
        self.template_choice
      } else if choices.length() == 1 {
        delivery_template_choice(choices[0])
      } else {
        ""
      },
    )
  let selections = self.template_selections.copy()
  if selected != "" {
    selections[kind] = selected
  }
  {
    ..self,
    template_choice: selected,
    template_selections: selections,
    idempotency_key: if selected == self.template_choice {
      self.idempotency_key
    } else {
      ""
    },
  }
}

///|
fn EnterpriseState::select_application_client(
  self : EnterpriseState,
  client : EnterpriseDesktopClient,
) -> EnterpriseState {
  {
    ..self,
    desktop_client: Some(client),
    desktop_connect_phase: NotStarted,
    success_message: None,
    error_message: None,
  }
}

///|
fn application_model_available(
  state : EnterpriseState,
  model_name : String,
) -> Bool {
  state.model_catalog.any(model => model.alias_name == Some(model_name))
}

///|
/// A catalog alias can exist without a usable workspace. Resolve the same
/// explicit source as the application card, including project and service state.
fn model_application_target(
  state : EnterpriseState,
  model_name : String,
) -> EnterpriseDesktopClient? {
  guard state.catalog_status == CatalogReady else { return None }
  let preferred = state.desktop_client.map(client => client.client_id)
  let mut first = None
  for client in state.desktop_clients {
    guard client.client_id != "comfyui" &&
      client.approved_model_aliases.contains(model_name) &&
      webide_launch_selection({
        ..state,
        desktop_client: Some(client),
        webide_order_id: None,
        webide_model_alias: Some(model_name),
      })
      is Some(_) else {
      continue
    }
    if preferred == Some(client.client_id) {
      return Some(client)
    }
    if first is None {
      first = Some(client)
    }
  }
  first
}

///|
fn EnterpriseState::open_model_application(
  self : EnterpriseState,
  model_name : String,
) -> EnterpriseState {
  if !application_model_available(self, model_name) || self.loading {
    return self
  }
  let client = match model_application_target(self, model_name) {
    Some(target) => Some(target)
    None =>
      // A stale action still shows the reason and preserves the model.
      self.desktop_clients
      .iter()
      .find_first(client => {
        client.client_id != "comfyui" &&
        client.approved_model_aliases.contains(model_name)
      })
  }
  {
    ..self,
    route: DesktopIde,
    desktop_client: client,
    webide_order_id: None,
    webide_model_alias: Some(model_name),
    desktop_connect_phase: NotStarted,
    success_message: None,
    error_message: None,
  }
}

///|
fn application_model_context(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let (label, blocker) = match
    (state.webide_order_id, state.webide_model_alias) {
    (Some(order_id), _) =>
      (
        webide_orders(state)
        .iter()
        .find_first(order => order.order_id == order_id)
        .bind(order => order.model_selector)
        .map(model => {
          copy(state.locale, "Dedicated · ", "企业专属 · ") + model
        })
        .unwrap_or(
          copy(
            state.locale,
            "Selected dedicated endpoint",
            "所选专属端点",
          ),
        ),
        enterprise_copy(state.locale, TheSelectedPaidEndpointIsUnavailable),
      )
    (None, Some(model)) =>
      (
        copy(state.locale, "Model: ", "模型：") + model,
        if !webide_model_source_known(state, model) {
          copy(
            state.locale,
            "This model is no longer available. Choose another model.",
            "此模型已不可用，请重新选择。",
          )
        } else if workspace_sources(state).get(model) is Some(Ambiguous) {
          copy(
            state.locale,
            "Multiple services use this model ID. Return to Models to connect to the intended service.",
            "多个服务共用此模型 ID，请返回模型页按服务接入。",
          )
        } else if !webide_model_source_ready(state, model) {
          copy(
            state.locale,
            "The selected model is registered but its service is not responding yet.",
            "所选模型已登记，但模型服务尚未响应。",
          )
        } else {
          copy(
            state.locale,
            "This application cannot use the selected model.",
            "此应用无法使用所选模型。",
          )
        },
      )
    (None, None) => return @html.nothing
  }
  let blocked = webide_launch_selection(state) is None
  @html.section(class="workflow-panel", [
    @html.div(class="section-heading", [
      @html.strong(label),
      @html.div(class="record-actions", [
        @html.button(
          type_="button",
          class="quiet-button",
          on_click=command(emit, Navigate(Models)),
          copy(state.locale, "Back to models", "返回模型"),
        ),
        if blocked {
          @html.button(
            type_="button",
            class="primary-button",
            disabled=state.loading,
            on_click=command(emit, SelectWebIdeOrder("")),
            copy(
              state.locale,
              "Use all authorized models",
              "使用全部授权模型",
            ),
          )
        } else {
          @html.nothing
        },
      ]),
    ]),
    if blocked {
      @html.p(attrs=@html.Attrs::build().role("status"), blocker)
    } else {
      @html.nothing
    },
  ])
}
