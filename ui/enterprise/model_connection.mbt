///|
#derive(Eq, FromJson)
pub(all) struct ClientLimits {
  input_bytes : Int32
  independent_input_tokens : Int32?
  output_tokens : Int32
  context : Int32
  revision : String?
  image : Bool
  tools : Bool?
}

///|
fn suggested_output(window : Int32?, limits : ClientLimits?) -> Int32 {
  if limits is Some({ independent_input_tokens: Some(n), output_tokens, .. }) &&
    n > 0 {
    return output_tokens.min(32768)
  }
  let cap = limits.map_or(16384, profile => profile.output_tokens.min(16384))
  match window {
    Some(n) if n > 0 => cap.min((n / 2).max(1))
    _ => cap
  }
}

///|
fn input_tokens(
  window : Int32?,
  output : Int32,
  limits : ClientLimits?,
) -> Int32? {
  if limits is Some({ independent_input_tokens: Some(input), .. }) && input > 0 {
    return Some(input)
  }
  window.filter(total => total > output).map(total => total - output)
}

///|
fn connection_settings(
  state : EnterpriseState,
  model : String,
  key_id~ : String? = None,
) -> (Int32?, ClientLimits?) {
  let source = state.api_keys
    .iter()
    .find_first(key => Some(key.key_id) == key_id)
    .bind(key => key.source(model))
  if source == Some("choose") {
    return (None, None)
  }
  if source != Some("shared") &&
    state.deliveries.external_model is Some(current) &&
    current.model_alias == model {
    return (current.context_window_tokens, current.connection)
  }
  if source != Some("shared") &&
    state.deliveries.shared_models
    .iter()
    .find_first(item => item.model_alias == model)
    is Some(item) {
    return (item.context_window_tokens, item.connection)
  }
  if source == Some("company") {
    return (None, None)
  }
  let limits = state.deliveries.options.shared_trials
    .iter()
    .find_first(slot => slot.kind == "Text" && slot.model_alias == model)
    .bind(slot => slot.connection)
  (limits.map(profile => profile.context).filter(n => n > 0), limits)
}

///|
fn model_connection_value(
  locale : @i18n.Locale,
  label : String,
  value : String,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  @html.div(class="connection-value", [
    @html.span(label),
    @html.code(value),
    @controls.icon_button(
      Copy,
      copy(locale, "Copy ", "复制") + label,
      command(emit, CopyDetail(value)),
    ),
  ])
}

///|
fn model_connection_example(
  locale : @i18n.Locale,
  title : String,
  example : String,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  @html.section([
    @html.div(style=["display:flex", "align-items:center", "gap:.5rem"], [
      @html.h4(title),
      @controls.icon_button(
        Copy,
        copy(locale, "Copy ", "复制") + title,
        command(emit, CopyDetail(example)),
      ),
    ]),
    @html.pre(
      class="mono",
      style=["white-space:pre-wrap", "overflow-wrap:anywhere"],
      example,
    ),
  ])
}

///|
fn client_picker(
  locale : @i18n.Locale,
  client : ConnectionClient,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  @html.label(class="desk-picker", [
    @html.span(copy(locale, "Client", "客户端")),
    @html.select(
      on_change=text_command(emit, value => {
        ModelDesk(
          ChooseClient(
            match value {
              "workbuddy" => WorkBuddy
              "trae" => Trae
              _ => OpenAI
            },
          ),
        )
      }),
      [
        @html.option(value="api", selected=client == OpenAI, "OpenAI API"),
        @html.option(
          value="workbuddy",
          selected=client == WorkBuddy,
          "WorkBuddy",
        ),
        @html.option(value="trae", selected=client == Trae, "TRAE"),
      ],
    ),
  ])
}

///|
fn client_settings(
  locale : @i18n.Locale,
  client : ConnectionClient,
  window : Int32?,
  limits : ClientLimits?,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let output = suggested_output(window, limits)
  let image = limits.map_or(false, profile => profile.image)
  let endpoint = public_maas_base_url() + "/chat/completions"
  @html.div(class="desk-fields", [
    match client {
      OpenAI =>
        model_connection_value(locale, "Base URL", public_maas_base_url(), emit)
      WorkBuddy =>
        model_connection_value(
          locale,
          copy(locale, "Request URL", "请求地址"),
          endpoint,
          emit,
        )
      Trae =>
        model_connection_value(
          locale,
          copy(locale, "Full request URL", "完整请求地址"),
          endpoint,
          emit,
        )
    },
    if client != OpenAI {
      @html.div(class="desk-client-options", [
        @html.span("OpenAI Chat Completions"),
        @html.span(
          if client == WorkBuddy {
            copy(locale, "Custom protocol: on", "自定义协议开启")
          } else {
            copy(locale, "Full URL: on", "完整 URL 开启")
          },
        ),
        @html.span(
          if image {
            if client == Trae {
              copy(locale, "Multimodal: on", "多模态开启")
            } else {
              copy(locale, "Image input on", "图片输入开启")
            }
          } else if client == Trae {
            copy(locale, "Multimodal: off", "多模态关闭")
          } else {
            copy(locale, "Image input off", "图片输入关闭")
          },
        ),
        if limits is Some({ tools: Some(enabled), .. }) {
          @html.span(
            if enabled {
              copy(locale, "Tool calling on", "工具调用开启")
            } else {
              copy(locale, "Tool calling off", "工具调用关闭")
            },
          )
        } else {
          @html.nothing
        },
      ])
    } else {
      @html.nothing
    },
    if client == WorkBuddy &&
      input_tokens(window, output, limits) is Some(input) {
      model_connection_value(
        locale,
        copy(locale, "Input tokens", "输入 Token"),
        input.to_string(),
        emit,
      )
    } else {
      @html.nothing
    },
    if client != OpenAI {
      model_connection_value(
        locale,
        if client == Trae {
          copy(locale, "Context window · output", "上下文窗口 · 输出")
        } else {
          copy(locale, "Output tokens", "输出 Token")
        },
        output.to_string(),
        emit,
      )
    } else {
      @html.nothing
    },
  ])
}

///|
fn connection_help(
  locale : @i18n.Locale,
  client : ConnectionClient,
  model : String,
  window : Int32?,
  limits : ClientLimits?,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let base = public_maas_base_url()
  let output = suggested_output(window, limits)
  let anchor = match client {
    OpenAI => "connection"
    Trae => "trae"
    WorkBuddy => "workbuddy"
  }
  @html.div(class="desk-help", [
    @controls.advanced(copy(locale, "Call examples", "调用示例"), [
      model_connection_example(
        locale,
        copy(locale, "Call example", "调用示例"),
        model_api_example(base, model, max_tokens=output.min(1024)),
        emit,
      ),
      model_connection_example(
        locale,
        copy(locale, "Streaming example", "流式调用示例"),
        model_api_example(base, model, stream=true, max_tokens=output.min(1024)),
        emit,
      ),
      model_connection_example(
        locale,
        copy(locale, "Model discovery example", "模型列表查询示例"),
        model_discovery_example(base),
        emit,
      ),
    ]),
    if limits is Some(profile) {
      @controls.advanced(copy(locale, "Request limits", "请求限制"), [
        @html.p(
          copy(
            locale,
            "Input ≤ \{profile.input_bytes} UTF-8 bytes · output ≤ \{profile.output_tokens} tokens",
            "输入 ≤ \{profile.input_bytes} UTF-8 字节 · 输出 ≤ \{profile.output_tokens} Token",
          ),
        ),
      ])
    } else {
      @html.nothing
    },
    @html.a(
      class="external-action",
      href="/docs/?page=client-api#" + anchor,
      copy(locale, "Setup guide", "接入指南"),
    ),
  ])
}

///|
fn model_connection_panel(
  state : EnterpriseState,
  model : String,
  shared : Bool,
  ready : Bool,
  status : String,
  window : Int32?,
  limits : ClientLimits?,
  emit : @rabbita.Emit[EnterpriseMessage]?,
  elapsed~ : Int64? = None,
) -> @rabbita.Html {
  let locale = state.locale
  let client = state.model_desk.client
  let keys = reusable_keys(state, model, shared)
  let blocked = !ready ||
    state.deliveries.error is Some(_) ||
    (
      !shared &&
      state.deliveries.company_workspace
      is Some({ status: "NeedsActivation", .. })
    )
  @html.section(class="connection-sheet", [
    @html.div(class="desk-heading", [
      @html.h2(model),
      @html.span(source_label(state, if shared { "shared" } else { "company" })),
      if window is Some(_) {
        @html.span(
          copy(locale, "Context: ", "上下文 ") + model_context_label(window),
        )
      } else {
        @html.nothing
      },
      if elapsed is Some(seconds) {
        @html.div(attrs=@html.Attrs::build().role("status"), [
          @controls.deployment_progress(
            status + " · " + seconds.to_string() + " s",
          ),
        ])
      } else {
        @html.span(
          class=if blocked { "desk-unready" } else { "desk-ready" },
          attrs=@html.Attrs::build().role("status"),
          if state.deliveries.error is Some(_) {
            copy(locale, "Status unknown", "状态待确认")
          } else if !shared &&
            state.deliveries.company_workspace
            is Some({ status: "NeedsActivation", .. }) {
            copy(locale, "Activation required", "待激活")
          } else {
            status
          },
        )
      },
    ]),
    if !blocked {
      @html.div(class="desk-fields", [
        client_picker(locale, client, emit),
        client_settings(locale, client, window, limits, emit),
        model_connection_value(locale, "Model ID", model, emit),
      ])
    } else {
      @html.nothing
    },
    if !blocked {
      connection_key_actions(state, model, shared, keys, emit)
    } else {
      @html.nothing
    },
    if !blocked {
      connection_help(locale, client, model, window, limits, emit)
    } else if keys.any(key => key.source(model) != Some("choose")) {
      @controls.advanced(copy(locale, "Saved settings", "已保存的配置"), [
        model_connection_value(locale, "Base URL", public_maas_base_url(), emit),
        model_connection_value(locale, "Model ID", model, emit),
        @html.button(
          type_="button",
          class="quiet-button",
          on_click=command(emit, ModelDesk(ShowQr(model, shared))),
          copy(locale, "Connection QR", "连接二维码"),
        ),
      ])
    } else {
      @html.nothing
    },
  ])
}
