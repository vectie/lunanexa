///|
fn api_key_card(
  state : EnterpriseState,
  key : ApiCredentialView,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let (status, status_class) = match state.api_key_revocation {
    RevokeChecking(id, _) if id == key.key_id =>
      (enterprise_copy(state.locale, Revoking), "pending")
    RevokeUnconfirmed(id) if id == key.key_id =>
      (
        copy(state.locale, "Revocation unconfirmed", "撤销未确认"),
        "pending",
      )
    _ => api_key_state(state.locale, key, state.machine_access.now_unix_ms)
  }
  let checking = api_key_revocation_unverified(state, key.key_id)
  @html.article(class="api-key-card", [
    @html.div(class="api-key-card-heading", [
      @html.div([@html.h3(key.display_name)]),
      @html.span(
        class="state-pill api-key-state-\{status_class}",
        attrs=@html.Attrs::build().aria_live("polite"),
        status,
      ),
    ]),
    if !checking &&
      key.revoked_unix_ms is None &&
      key.expires_unix_ms > state.machine_access.now_unix_ms {
      @html.div(
        [
          saved_api_key_controls(state, key, emit),
          ..key.allowed_models
          .filter(name => key.source(name) == Some("choose"))
          .map(name => choose_existing_source(state, key, name, emit)),
        ],
      )
    } else {
      @html.nothing
    },
    @controls.advanced(
      enterprise_copy(state.locale, AdvancedSettings),
      [
        ..key.allowed_models
        .filter(model => company_probe_eligible(state, model, key))
        .map(model => company_probe_button(state, model, key, emit)),
        copy_detail(state, emit, key.key_id),
        @html.dl(class="account-facts", [
          @html.div([
            @html.dt(enterprise_copy(state.locale, Scopes)),
            @html.dd(
              key.scopes
              .map(scope => api_key_scope_label(state.locale, scope))
              .join(", "),
            ),
          ]),
          @html.div([
            @html.dt(enterprise_copy(state.locale, Models)),
            @html.dd(
              if key.allowed_models.length() == 0 {
                enterprise_copy(state.locale, AllEntitledModels)
              } else {
                key.allowed_models
                .map(name => {
                  match key.source(name) {
                    Some("company" | "shared" as source) =>
                      name + " · " + source_label(state, source)
                    _ => name
                  }
                })
                .join(", ")
              },
            ),
          ]),
        ]),
      ],
    ),
    @html.dl(class="account-facts api-key-facts", [
      @html.div([
        @html.dt(enterprise_copy(state.locale, Expires)),
        @html.dd(
          expiry_label(
            state.locale,
            key.expires_unix_ms,
            state.machine_access.now_unix_ms,
          ),
        ),
      ]),
      if key.maximum_requests == 0L {
        @html.nothing
      } else {
        @html.div([
          @html.dt(enterprise_copy(state.locale, Requests)),
          @html.dd("\{key.consumed_requests} / \{key.maximum_requests}"),
          @html.dd(
            if key.maximum_requests <= 0L ||
              key.consumed_requests >= key.maximum_requests {
              enterprise_copy(state.locale, QuotaExhausted148)
            } else if key.consumed_requests >=
              key.maximum_requests - key.maximum_requests / 5L {
              enterprise_copy(state.locale, WarningLessThanRemaining)
            } else {
              enterprise_copy(state.locale, QuotaAvailable)
            },
          ),
          @html.dd([quota_indicator(state.locale, key)]),
        ])
      },
    ]),
    if state.api_key_revocation is RevokeUnconfirmed(id) && id == key.key_id {
      @html.div(class="api-key-actions", [
        @html.button(
          type_="button",
          class="quiet-button",
          on_click=command(emit, CheckApiKeyRevocation(key.key_id)),
          copy(state.locale, "Check status", "核对状态"),
        ),
      ])
    } else if !checking &&
      key.revoked_unix_ms is None &&
      key.expires_unix_ms > state.machine_access.now_unix_ms {
      @html.div(class="api-key-actions", [
        @html.button(
          type_="button",
          class="quiet-button",
          disabled=!can_revoke_api_key(state, key),
          on_click=command(emit, BeginRevokeApiKey(key.key_id)),
          enterprise_copy(state.locale, Revoke),
        ),
      ])
    } else {
      @html.nothing
    },
  ])
}

///|
fn company_key_covers(
  state : EnterpriseState,
  model : String,
  key : ApiCredentialView,
) -> Bool {
  !trial_connection_key(state, key.key_id) &&
  key.allowed_models.contains(model) &&
  key.project_id is Some(_) &&
  key.organization_id is Some(_) &&
  connection_key_active(state, model, key)
}

///|
pub fn company_probe_eligible(
  state : EnterpriseState,
  model : String,
  key : ApiCredentialView,
) -> Bool {
  company_key_covers(state, model, key) &&
  (
    (key.serves(model, false) && company_model_alias(state, model)) ||
    (
      key.serves(model, true) &&
      shared_text_alias(state, model) &&
      key.maximum_requests == 0L
    )
  )
}

///|
#derive(Eq)
pub(all) struct CompanyProbe {
  key_id : String
  model : String
  revision : String
  retry_stream : Bool
  passed : Bool
  summary : String
  case_ref : String
}

///|
pub fn company_probe_revision(
  state : EnterpriseState,
  model : String,
  key_id~ : String? = None,
) -> String {
  connection_settings(state, model, key_id~).1
  .bind(p => p.revision)
  .unwrap_or("")
}

///|
fn matching_probe(
  state : EnterpriseState,
  key : String,
  model : String,
) -> CompanyProbe? {
  state.company_probe.filter(p => {
    p.key_id == key &&
    p.model == model &&
    (p.revision != "" || (!p.retry_stream && !p.passed)) &&
    p.revision == company_probe_revision(state, model, key_id=Some(key))
  })
}

///|
pub fn retry_stream_available(
  state : EnterpriseState,
  key : String,
  model : String,
) -> Bool {
  matching_probe(state, key, model) is Some({ retry_stream: true, .. })
}

///|
fn company_probe_button(
  state : EnterpriseState,
  model : String,
  key : ApiCredentialView,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let probe = matching_probe(state, key.key_id, model)
  let retry = probe is Some({ retry_stream: true, .. })
  let needed = if retry { 1L } else { 2L }
  let insufficient = key.maximum_requests > 0L &&
    key.maximum_requests - key.consumed_requests < needed
  @html.div(class="page-stack", [
    @html.button(
      type_="button",
      class="quiet-button",
      on_click=command(
        emit,
        if retry {
          RetryCompanyStream(key.key_id, model)
        } else {
          TestSavedCompanyApiKey(key.key_id, model)
        },
      ),
      disabled=state.loading || insufficient,
      if insufficient {
        copy(
          state.locale,
          "Test needs \{needed} remaining calls",
          "测试需要 \{needed} 次剩余额度",
        )
      } else if retry {
        copy(
          state.locale,
          "Retry stream · 1 call at normal rates",
          "重试流式推理 · 1 次，按正常规则计费",
        )
      } else {
        copy(
          state.locale,
          "Test \{model} · up to 2 calls at normal rates",
          "测试 \{model} · 最多 2 次，按正常规则计费",
        )
      },
    ),
    if probe is Some(result) {
      @html.div(attrs=@html.Attrs::build().role("status"), [
        @html.p(
          class=if result.passed { "success-message" } else { "error-message" },
          result.summary,
        ),
        if result.case_ref != "" {
          copy_detail(state, emit, result.case_ref)
        } else {
          @html.nothing
        },
      ])
    } else {
      @html.nothing
    },
  ])
}

///|
fn reusable_keys(
  state : EnterpriseState,
  model : String,
  shared : Bool,
) -> Array[ApiCredentialView] {
  state.api_keys.filter(key => {
    if key.source(model) == Some("choose") {
      company_key_covers(state, model, key)
    } else {
      key.serves(model, shared) && company_probe_eligible(state, model, key)
    }
  })
}

///|
fn bind_from_card(
  state : EnterpriseState,
  model : String,
  key : ApiCredentialView,
  shared : Bool,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let source = if shared { "shared" } else { "company" }
  @html.button(
    type_="button",
    class="quiet-button",
    disabled=state.loading,
    on_click=command(emit, BindModelSource(key.key_id, model, source)),
    copy(state.locale, "Bind key to ", "绑定密钥到") +
    source_label(state, source),
  )
}

///|
fn rollout_connection(
  state : EnterpriseState,
  model : String,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let keys = reusable_keys(state, model, false)
  if keys.is_empty() {
    @html.button(
      type_="button",
      class="primary-button",
      disabled=state.loading,
      on_click=command(emit, CreateModelApiKey(model)),
      copy(state.locale, "Create API key", "创建 API 密钥"),
    )
  } else {
    @html.div(
      class="record-actions",
      keys.map(key => {
        @html.div(class="page-stack", [
          @html.strong(key.display_name),
          if key.source(model) == Some("choose") {
            bind_from_card(state, model, key, false, emit)
          } else {
            company_probe_button(state, model, key, emit)
          },
        ])
      }),
    )
  }
}

///|
fn company_connection_actions(
  state : EnterpriseState,
  model : String,
  ready : Bool,
  emit : @rabbita.Emit[EnterpriseMessage]?,
  shared~ : Bool = false,
) -> @rabbita.Html {
  let locale = state.locale
  let keys = reusable_keys(state, model, shared)
  let create = @html.button(
    type_="button",
    class=if keys.is_empty() { "primary-button" } else { "quiet-button" },
    disabled=state.deliveries.loading || !ready,
    on_click=command(
      emit,
      if shared {
        OpenSharedTrialApiKey(model)
      } else {
        CreateModelApiKey(model)
      },
    ),
    if shared {
      copy(locale, "Create trial API key", "创建试用 API 密钥")
    } else {
      copy(locale, "Create API key", "创建 API 密钥")
    },
  )
  let manage = @html.button(
    type_="button",
    class="quiet-button",
    on_click=command(emit, Navigate(AccountAccess)),
    copy(locale, "Manage API keys", "管理 API 密钥"),
  )
  @html.div(class="record-actions", [
    if shared && ready {
      model_connection_value(locale, "Model ID", model, emit)
    } else {
      @html.nothing
    },
    if !ready && keys.is_empty() {
      @html.nothing
    } else if keys.is_empty() {
      create
    } else {
      @controls.advanced(
        copy(locale, "Connect", "连接"),
        [
          ..keys.map(key => {
            @html.div(class="page-stack", [
              @html.strong(key.display_name),
              if key.source(model) == Some("choose") {
                if ready {
                  bind_from_card(state, model, key, shared, emit)
                } else {
                  @html.nothing
                }
              } else {
                saved_api_key_controls(state, key, emit)
              },
              if ready && key.source(model) != Some("choose") {
                company_probe_button(state, model, key, emit)
              } else {
                @html.nothing
              },
            ])
          }),
          if ready {
            create
          } else {
            @html.nothing
          },
        ],
      )
    },
    @html.button(
      type_="button",
      class="quiet-button",
      on_click=command(emit, OpenModelConnectionQr(model)),
      copy(locale, "Connection QR", "连接二维码"),
    ),
    manage,
  ])
}
