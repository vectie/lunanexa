///|
#derive(Eq)
pub(all) struct ModelConnectionImport {
  shared : Bool?
  model : String
  secret : String
  key_id : String?
}

///|
pub extend ModelConnectionImport with Eq::{equal, not_equal}

///|
fn model_connection_import_json(
  base_url : String,
  model : String,
  secret : String,
  max_output_tokens~ : Int32 = 16384,
  window~ : Int32? = None,
  limits~ : ClientLimits? = None,
) -> Json {
  let fields : Map[String, Json] = {
    "version": "openai.connection.v1",
    "api": "chat.completions",
    "base_url": base_url,
    "api_key": secret,
    "model": model,
    "max_output_tokens": max_output_tokens,
  }
  if input_tokens(window, max_output_tokens, limits) is Some(input) {
    fields["max_input_tokens"] = Json(input)
  }
  if limits is Some(profile) {
    fields["max_input_bytes"] = Json(profile.input_bytes)
    fields["image_input"] = Json(profile.image)
    if profile.tools is Some(tools) {
      fields["tool_calling"] = Json(tools)
    }
  }
  Json::object(fields)
}

///|
fn valid_connection_secret(secret : String) -> Bool {
  secret.has_prefix("lnx_") &&
  secret.length() == 68 &&
  secret[4:].all(c => c.is_ascii_hexdigit())
}

///|
fn model_connection_qr(
  state : EnterpriseState,
  model : String,
  secret : String,
  trial : Bool,
  key_id~ : String? = None,
) -> @rabbita.Html {
  guard valid_connection_secret(secret) else { return @html.nothing }
  let locale = state.locale
  let base_url = if trial {
    connection_base_url(state, model)
  } else {
    public_maas_base_url()
  }
  let (window, limits) = if trial {
    (None, None)
  } else {
    connection_settings(state, model, key_id~)
  }
  let max_output_tokens = if trial {
    connection_output_budget(state, model)
  } else {
    suggested_output(window, limits)
  }
  let payload = model_connection_import_json(
    base_url,
    model,
    secret,
    max_output_tokens~,
    window~,
    limits~,
  ).stringify()
  guard payload.length() <= 1000 && payload.all(c => c <= '\u{7f}') else {
    return @html.p(
      copy(
        locale, "Connection details are too large for a QR code.", "连接信息过长，无法生成二维码。",
      ),
    )
  }
  let qr = @qr.encode_medium(payload)
  let size = qr.size()
  let path = StringBuilder()
  for y in 0..<size {
    for x in 0..<size {
      if qr.is_black(x, y) {
        path.write_string("M\{x+4} \{y+4}h1v1h-1z")
      }
    }
  }
  @html.div([
    @html.p(
      copy(
        locale, "Private QR · do not share", "私密二维码 · 请勿分享",
      ),
    ),
    @html.div(
      attrs=@html.Attrs::build()
        .role("img")
        .aria_label(
          copy(
            locale, "Private client connection QR", "私密客户端连接二维码",
          ),
        ),
      [
        @svg.svg(
          width=320,
          height=320,
          view_box="0 0 \{size+8} \{size+8}",
          attrs=@svg.Attrs::build()
            .style("max-width", "100%")
            .style("height", "auto"),
          [
            @svg.rect(x=0, y=0, width=size + 8, height=size + 8, fill="white"),
            @svg.path(
              d=path.to_string(),
              attrs=@svg.Attrs::build().fill("black"),
            ),
          ],
        ),
      ],
    ),
  ])
}

///|
fn model_connection_qr_dialog(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  guard state.model_connection_import is Some(value) else {
    return @html.nothing
  }
  let eligible_keys = state.api_keys.filter(key => value.accepts(state, key))
  let selected_key = eligible_keys
    .iter()
    .find_first(key => value.key_id == Some(key.key_id))
  let trial_connection = selected_key.map_or(
    !owned_connection_model(state, value.model) &&
    personal_trial_model(state, value.model),
    key => trial_connection_key(state, key.key_id),
  )
  let base_url = if trial_connection {
    connection_base_url(state, value.model)
  } else {
    public_maas_base_url()
  }
  @html.div(class="modal-backdrop", [
    @html.section(
      class="confirmation-dialog account-dialog desk-qr",
      attrs=@html.Attrs::build()
        .role("dialog")
        .aria_modal("true")
        .aria_labelledby("model-connection-qr-title"),
      [
        @html.div(class="section-heading", [
          @html.h2(
            id="model-connection-qr-title",
            copy(state.locale, "Connection QR", "连接二维码"),
          ),
          @html.button(
            id="api-key-connection-dismiss",
            type_="button",
            class="quiet-button",
            on_click=command(emit, DismissModelConnectionQr),
            copy(state.locale, "Close", "关闭"),
          ),
        ]),
        @html.label(
          for_="model-connection-key",
          copy(state.locale, "API key", "API 密钥"),
        ),
        @html.select(
          id="model-connection-key",
          on_change=text_command(emit, key_id => {
            UseSavedKeyForConnectionQr(key_id)
          }),
          [
            @html.option(
              value="",
              selected=selected_key is None,
              copy(state.locale, "Select a key", "选择密钥"),
            ),
            ..[
              for key in eligible_keys => {
                @html.option(
                  value=key.key_id,
                  selected=value.key_id == Some(key.key_id),
                  match key.source(value.model) {
                    Some(source) if company_model_alias(state, value.model) &&
                      shared_text_alias(state, value.model) =>
                      key.display_name + " · " + source_label(state, source)
                    _ => key.display_name
                  },
                )
              }
            ],
          ],
        ),
        if eligible_keys.is_empty() {
          @html.p(
            copy(
              state.locale,
              "No compatible API keys",
              "没有适用的 API 密钥",
            ),
          )
        } else if state.api_key_secret_request is Some(key_id) &&
          value.key_id == Some(key_id) &&
          selected_key is Some(_) {
          @html.p(copy(state.locale, "Loading…", "正在加载…"))
        } else {
          @html.nothing
        },
        if value.shared is None {
          @html.div(class="desk-qr-legacy", [
            model_connection_value(state.locale, "API Base URL", base_url, emit),
            model_connection_value(state.locale, "Model ID", value.model, emit),
          ])
        } else {
          @html.nothing
        },
        if selected_key is Some(_) {
          model_connection_qr(
            state,
            value.model,
            value.secret,
            trial_connection,
            key_id=value.key_id,
          )
        } else {
          @html.nothing
        },
      ],
    ),
  ])
}

///|
fn owned_connection_model(state : EnterpriseState, model : String) -> Bool {
  company_model_alias(state, model) || shared_text_alias(state, model)
}

///|
fn company_model_alias(state : EnterpriseState, model : String) -> Bool {
  state.deliveries.external_model.map_or(false, service => {
    service.model_alias == model
  }) ||
  state.deliveries.shared_models.any(service => service.model_alias == model)
}

///|
fn shared_text_alias(state : EnterpriseState, model : String) -> Bool {
  state.deliveries.options.shared_trials.any(slot => {
    slot.kind == "Text" && slot.model_alias == model
  })
}

///|
fn trial_connection_key(state : EnterpriseState, key_id : String) -> Bool {
  state.trial.map_or(false, trial => trial.api_key_id == Some(key_id))
}

///|
fn connection_key_active(
  state : EnterpriseState,
  model : String,
  key : ApiCredentialView,
) -> Bool {
  state.membership is Some(membership) &&
  membership.active &&
  key.subject_ref == membership.subject_ref &&
  key.tenant_ref == membership.tenant_ref &&
  key.organization_id.unwrap_or(membership.organization_id) ==
  membership.organization_id &&
  (key.maximum_requests == 0L || key.consumed_requests < key.maximum_requests) &&
  key.scopes.contains(Inference) &&
  !api_key_revocation_unverified(state, key.key_id) &&
  key.revoked_unix_ms is None &&
  key.expires_unix_ms > state.machine_access.now_unix_ms &&
  (key.allowed_models.is_empty() || key.allowed_models.contains(model))
}

///|
fn ModelConnectionImport::accepts(
  self : ModelConnectionImport,
  state : EnterpriseState,
  key : ApiCredentialView,
) -> Bool {
  guard connection_key_eligible(state, self.model, key) else { return false }
  match self.shared {
    None => true
    Some(shared) =>
      company_key_covers(state, self.model, key) &&
      key.serves(self.model, shared) &&
      (!shared || key.maximum_requests == 0L) &&
      (if shared {
        shared_text_alias(state, self.model)
      } else {
        company_model_alias(state, self.model)
      })
  }
}

///|
fn connection_key_eligible(
  state : EnterpriseState,
  model : String,
  key : ApiCredentialView,
) -> Bool {
  guard connection_key_active(state, model, key) &&
    state.membership is Some(membership) else {
    return false
  }
  if state.trial is Some(trial) && trial.api_key_id == Some(key.key_id) {
    return personal_trial_model(state, model) &&
      key.organization_id == Some(trial.organization_id) &&
      key.project_id == Some(trial.project_id)
  }
  (key.serves(model, false) && company_model_alias(state, model)) ||
  (
    key.serves(model, true) &&
    shared_text_alias(state, model) &&
    key.maximum_requests == 0L &&
    key.organization_id == Some(membership.organization_id) &&
    key.project_id is Some(_) &&
    key.allowed_models.contains(model)
  )
}

///|
fn personal_trial_model(state : EnterpriseState, model : String) -> Bool {
  state.trial.map_or(false, trial => {
    trial.revoked_unix_ms is None &&
    trial.starts_unix_ms <= state.machine_access.now_unix_ms &&
    trial.expires_unix_ms > state.machine_access.now_unix_ms &&
    trial.allowed_models.contains(model) &&
    state.membership.map_or(false, membership => {
      membership.organization_id == trial.organization_id &&
      membership.tenant_ref == trial.tenant_ref
    })
  })
}

///|
fn connection_base_url(state : EnterpriseState, model : String) -> String {
  if personal_trial_model(state, model) {
    browser_public_origin() + "/trial/v1"
  } else {
    public_maas_base_url()
  }
}

///|
fn connection_output_budget(state : EnterpriseState, model : String) -> Int32 {
  if personal_trial_model(state, model) {
    state.trial.map_or(1024, trial => trial.max_output_tokens.unwrap_or(1024))
  } else {
    let (window, limits) = connection_settings(state, model)
    suggested_output(window, limits)
  }
}
