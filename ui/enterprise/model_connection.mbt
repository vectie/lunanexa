///|
#derive(Eq, FromJson)
pub(all) struct ClientLimits {
  input_bytes : Int32
  output_tokens : Int32
  context : Int32
  revision : String?
  image : Bool
  tools : Bool?
}

///|
fn suggested_output(window : Int32?, limits : ClientLimits?) -> Int32 {
  let cap = limits.map_or(16384, profile => profile.output_tokens.min(16384))
  match window {
    Some(n) if n > 0 => cap.min((n / 2).max(1))
    _ => cap
  }
}

///|
fn input_tokens(window : Int32?, output : Int32) -> Int32? {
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
    @html.p([@html.strong(label + ": "), @html.code(value)]),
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
fn model_connection_guides(
  locale : @i18n.Locale,
  model : String,
  window : Int32?,
  limits : ClientLimits?,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let base = public_maas_base_url()
  let output = suggested_output(window, limits)
  let image = limits.map_or(false, profile => profile.image)
  let full_url = base + "/chat/completions"
  @html.div([
    @controls.advanced(copy(locale, "WorkBuddy setup", "WorkBuddy 接入"), [
      @html.p(
        copy(
          locale, "OpenAI Chat Completions · custom protocol on", "OpenAI Chat Completions · 开启自定义协议",
        ),
      ),
      model_connection_value(
        locale,
        copy(locale, "Request URL", "请求地址"),
        full_url,
        emit,
      ),
      model_connection_value(locale, "Model ID", model, emit),
      if input_tokens(window, output) is Some(input) {
        model_connection_value(
          locale,
          copy(
            locale, "Input tokens including formatting", "输入 Token（含格式开销）",
          ),
          input.to_string(),
          emit,
        )
      } else {
        @html.nothing
      },
      model_connection_value(
        locale,
        copy(locale, "Output tokens", "输出 Token"),
        output.to_string(),
        emit,
      ),
      @html.p(
        if image {
          copy(locale, "Image input on", "开启图片输入")
        } else {
          copy(locale, "Image input off", "关闭图片输入")
        },
      ),
      if limits is Some({ tools: Some(true), .. }) {
        @html.p(copy(locale, "Tool calling on", "开启工具调用"))
      } else {
        @html.nothing
      },
    ]),
    @controls.advanced(
      copy(
        locale, "MoonDesk and OpenAI clients", "MoonDesk 与 OpenAI 兼容客户端",
      ),
      [
        @html.p(
          copy(
            locale, "MoonDesk · scan your private connection QR.", "MoonDesk · 扫描私密连接二维码。",
          ),
        ),
        model_connection_value(locale, "Base URL", base, emit),
        model_connection_value(locale, "Model ID", model, emit),
        @html.p(
          copy(
            locale, "DeepSeek Harness · choose OpenAI Chat Completions.", "DeepSeek Harness · 选择 OpenAI Chat Completions。",
          ),
        ),
      ],
    ),
    @controls.advanced(copy(locale, "TRAE setup", "TRAE 接入"), [
      @html.p(
        copy(
          locale, "Settings → Models → Add model → Custom model", "设置 → 模型 → 添加模型 → 自定义模型",
        ),
      ),
      @html.p("OpenAI Chat Completions"),
      @html.p(copy(locale, "Full URL: on", "完整 URL：开启")),
      model_connection_value(
        locale,
        copy(locale, "Full request URL", "完整请求地址"),
        full_url,
        emit,
      ),
      model_connection_value(locale, "Model ID", model, emit),
      model_connection_value(
        locale,
        copy(
          locale, "Advanced → Context window → Output", "高级配置 → 上下文窗口 → 输出",
        ),
        output.to_string(),
        emit,
      ),
      @html.p(
        if image {
          copy(
            locale, "Multimodal available · save and start a new conversation.",
            "可开启多模态，保存后新建对话。",
          )
        } else {
          copy(
            locale, "Turn off Multimodal beside Model ID. Save and start a new conversation.",
            "关闭模型 ID 旁的多模态，保存后新建对话。",
          )
        },
      ),
    ]),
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
    @controls.advanced(
      copy(locale, "Advanced · limits and errors", "高级 · 限制与排错"),
      [
        if limits is Some(profile) {
          @html.p(
            copy(
              locale,
              "UTF-8 input ≤ \{profile.input_bytes} bytes · output ≤ \{profile.output_tokens} tokens",
              "UTF-8 输入 ≤ \{profile.input_bytes} 字节 · 输出 ≤ \{profile.output_tokens} Token",
            ),
          )
        } else {
          @html.nothing
        },
        @html.ul([
          @html.li(
            copy(
              locale, "401 Unauthenticated: use the saved lnx_… secret. An api-key-… record ID cannot authenticate requests.",
              "401 Unauthenticated：使用已保存的 lnx_… 密钥；api-key-… 是记录编号。",
            ),
          ),
          @html.li(
            copy(
              locale,
              "InvalidRequest · set output to \{output} and leave room for the prompt.",
              "InvalidRequest · 输出设为 \{output}，为提示词预留空间。",
            ),
          ),
          @html.li(
            copy(
              locale, "RequestBudgetExceeded or WorkspaceLimitExceeded: the input budget counts UTF-8 bytes from history, attachments and tools. Leave room for the requested output within the model’s context window.",
              "RequestBudgetExceeded 或 WorkspaceLimitExceeded：输入预算按 UTF-8 字节计算，包含历史、附件和工具定义。模型上下文还需给生成内容预留 Token。",
            ),
          ),
          @html.li(
            copy(
              locale, "RuntimeUnavailable: check service readiness and retry a new conversation. Contact the operator if it persists.",
              "RuntimeUnavailable：确认服务已就绪后新建对话重试；持续失败请联系管理员。",
            ),
          ),
        ]),
      ],
    ),
    @html.a(
      class="quiet-button external-action",
      href="/docs/?page=client-api",
      copy(locale, "API guide", "API 接入指南"),
    ),
  ])
}
