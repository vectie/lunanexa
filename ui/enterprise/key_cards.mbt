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
      saved_api_key_controls(state, key, emit)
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
                key.allowed_models.join(", ")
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
    company_model_alias(state, model) ||
    (shared_text_alias(state, model) && key.maximum_requests == 0L)
  )
}

///|
fn company_probe_button(
  state : EnterpriseState,
  model : String,
  key : ApiCredentialView,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  @html.button(
    type_="button",
    class="quiet-button",
    on_click=command(emit, TestSavedCompanyApiKey(key.key_id, model)),
    disabled=state.loading ||
      (
        key.maximum_requests > 0L &&
        key.maximum_requests - key.consumed_requests < 2L
      ),
    copy(
      state.locale,
      "Test \{model} · up to 2 calls at normal rates",
      "测试 \{model} · 最多 2 次，按正常规则计费",
    ),
  )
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
  let keys = state.api_keys.filter(key => {
    company_probe_eligible(state, model, key)
  })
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
    if keys.is_empty() {
      create
    } else {
      @controls.advanced(
        copy(locale, "Connect", "连接"),
        [
          ..keys.map(key => {
            @html.div(class="page-stack", [
              @html.strong(key.display_name),
              saved_api_key_controls(state, key, emit),
              if ready {
                company_probe_button(state, model, key, emit)
              } else {
                @html.nothing
              },
            ])
          }),
          create,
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
