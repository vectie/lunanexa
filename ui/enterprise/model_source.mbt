///|
fn source_choices(state : EnterpriseState) -> Array[String] {
  if state.key_order_id is Some(_) || state.hosted_api_key is Some(_) {
    return []
  }
  api_key_allowed_models(state).filter(name => {
    company_model_alias(state, name) && shared_text_alias(state, name)
  })
}

///|
fn source_for_model(model : String, source : String) -> Map[String, String] {
  let pins = Map([])
  pins[model] = source
  pins
}

///|
pub fn api_key_sources(state : EnterpriseState) -> Map[String, String]? {
  let pins = Map([])
  for name in source_choices(state) {
    if state.api_key_issue_draft.model_sources.get(name) is Some(source) {
      pins[name] = source
    }
  }
  if pins.is_empty() {
    None
  } else {
    Some(pins)
  }
}

///|
fn source_label(state : EnterpriseState, source : String) -> String {
  if source == "company" {
    copy(state.locale, "Company reserved", "企业预留")
  } else {
    copy(state.locale, "Public shared", "公共共享")
  }
}

///|
fn source_picker(
  state : EnterpriseState,
  model : String,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let current = state.api_key_issue_draft.model_sources.get(model)
  @html.div(class="field", [
    @html.label(for_="source-" + model, model),
    @html.select(
      id="source-" + model,
      on_change=text_command(emit, value => SelectModelSource(model, value)),
      [
        @html.option(
          value="",
          selected=current is None,
          copy(state.locale, "Choose service", "选择服务"),
        ),
        ..["company", "shared"].map(value => {
          @html.option(
            value~,
            selected=current == Some(value),
            source_label(state, value),
          )
        }),
      ],
    ),
  ])
}

///|
fn ApiCredentialView::source(
  self : ApiCredentialView,
  model : String,
) -> String? {
  self.model_sources.bind(pins => pins.get(model))
}

///|
fn ApiCredentialView::serves(
  self : ApiCredentialView,
  model : String,
  shared : Bool,
) -> Bool {
  match self.source(model) {
    Some("company") => !shared
    Some("shared") => shared
    None => true
    _ => false
  }
}

///|
fn choose_existing_source(
  state : EnterpriseState,
  key : ApiCredentialView,
  model : String,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  @html.div(
    class="record-actions",
    [
      @html.strong(
        model + copy(state.locale, " · Bind key to", " · 绑定密钥到"),
      ),
      ..["company", "shared"].map(value => {
        @html.button(
          type_="button",
          class="quiet-button",
          disabled=state.loading,
          on_click=command(emit, BindModelSource(key.key_id, model, value)),
          source_label(state, value),
        )
      }),
    ],
  )
}
