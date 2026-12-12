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
    (p.revision != "" || !p.retry_stream) &&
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
  let latest = key.recent_calls
    .bind(calls => calls.get(model))
    .filter(call => {
      call.revision != "" &&
      call.revision ==
      company_probe_revision(state, model, key_id=Some(key.key_id))
    })
  let on_sheet = state.route == Models && state.company_rollout is None
  let retry = probe is Some({ retry_stream: true, .. })
  let needed = if retry { 1L } else { 2L }
  let insufficient = key.maximum_requests > 0L &&
    key.maximum_requests - key.consumed_requests < needed
  @html.div(class="desk-verification", [
    @html.div(class="desk-probe", [
      @html.span(
        if insufficient {
          copy(
            state.locale,
            "Test needs \{needed} remaining calls",
            "测试需要 \{needed} 次剩余额度",
          )
        } else {
          let calls = if retry {
            copy(state.locale, "1 call", "1 次")
          } else {
            copy(state.locale, "Up to 2 calls", "最多 2 次")
          }
          let pricing = match key.standard_rate {
            Some(rate) if rate.valid_until_unix_ms >
              state.machine_access.now_unix_ms =>
              copy(
                state.locale,
                "If metered, \{rate.price} per accelerator second",
                "按量计费单价 \{rate.price} / 加速卡秒",
              )
            _ =>
              copy(
                state.locale,
                "Check rates with your project admin",
                "单价请向项目管理员确认",
              )
          }
          calls + " · " + pricing
        },
      ),
      @html.button(
        type_="button",
        class=if on_sheet && !(probe is Some({ passed: true, .. })) {
          "primary-button"
        } else {
          "quiet-button"
        },
        on_click=command(
          emit,
          if retry {
            RetryCompanyStream(key.key_id, model)
          } else {
            TestSavedCompanyApiKey(key.key_id, model)
          },
        ),
        disabled=state.loading || insufficient,
        if retry {
          copy(state.locale, "Retry stream", "重试流式推理")
        } else if on_sheet {
          copy(state.locale, "Test connection", "测试连接")
        } else {
          copy(state.locale, "Test \{model}", "测试 \{model}")
        },
      ),
    ]),
    if probe is Some(result) {
      @html.div(attrs=@html.Attrs::build().role("status"), [
        @html.p(
          class=if result.passed { "success-message" } else { "error-message" },
          if result.passed && on_sheet && result.revision != "" {
            copy(state.locale, "Platform test passed", "平台测试通过")
          } else {
            result.summary
          },
        ),
        if result.passed && on_sheet && result.revision != "" {
          @controls.advanced(
            copy(state.locale, "Test details", "测试详情"),
            [@html.p(result.summary)],
          )
        } else {
          @html.nothing
        },
        if result.case_ref != "" {
          copy_detail(state, emit, result.case_ref)
        } else {
          @html.nothing
        },
      ])
    } else {
      @html.nothing
    },
    if latest is Some(call) {
      @html.p(
        class="desk-last-call",
        copy(
          state.locale,
          "Last successful client call · ",
          "最近客户端调用成功 · ",
        ) +
        @contractdoc.format_unix_ms_beijing(call.completed_unix_ms),
      )
    } else if on_sheet && probe is Some({ passed: true, .. }) {
      @html.p(
        copy(
          state.locale,
          "Send a message in your client to confirm setup.",
          "请在客户端发一条消息，确认能收到回复。",
        ),
      )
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
fn connection_key_actions(
  state : EnterpriseState,
  model : String,
  shared : Bool,
  keys : Array[ApiCredentialView],
  emit : @rabbita.Emit[EnterpriseMessage]?,
  hosted~ : Bool = false,
) -> @rabbita.Html {
  let locale = state.locale
  let active = match state.model_desk.key_id {
    Some(id) => keys.iter().find_first(key => key.key_id == id)
    None if keys.length() == 1 => keys.get(0)
    None => None
  }
  let may_create = if hosted {
    can_create_hosted_api_key(state)
  } else {
    state.membership is Some(membership) &&
    membership.active &&
    @portal.role_allows(membership.roles, Developer)
  }
  let create = if may_create {
    @html.button(
      type_="button",
      class=if keys.is_empty() { "primary-button" } else { "quiet-button" },
      disabled=state.deliveries.loading || state.loading,
      on_click=command(
        emit,
        if hosted {
          CreateHostedApiKey(model)
        } else if shared {
          OpenSharedTrialApiKey(model)
        } else {
          CreateModelApiKey(model)
        },
      ),
      copy(locale, "Create API key", "创建 API 密钥"),
    )
  } else {
    @html.nothing
  }
  let manage = @html.button(
    type_="button",
    class="quiet-button",
    on_click=command(emit, Navigate(AccountAccess)),
    copy(locale, "Manage API keys", "管理 API 密钥"),
  )
  @html.div(class="desk-keys", [
    if keys.is_empty() {
      if may_create {
        @html.div(class="record-actions", [create, manage])
      } else {
        @html.p(
          copy(
            locale, "Ask your company administrator for developer access.", "请联系企业管理员开通开发者权限。",
          ),
        )
      }
    } else {
      @html.div(class="desk-fields", [
        if keys.length() > 1 || active is None {
          @html.label(class="desk-picker", [
            @html.span(copy(locale, "API key", "API 密钥")),
            @html.select(
              disabled=state.loading,
              on_change=text_command(emit, id => ModelDesk(ChooseKey(id))),
              [
                @html.option(
                  value="",
                  selected=active is None,
                  copy(locale, "Select a key", "选择密钥"),
                ),
                ..keys.map(key => {
                  @html.option(
                    value=key.key_id,
                    selected=active.map_or(false, x => x.key_id == key.key_id),
                    key.display_name +
                    key.project_id.map_or("", p => " · " + p),
                  )
                }),
              ],
            ),
          ])
        } else {
          @html.nothing
        },
        match active {
          Some(key) if !hosted && key.source(model) == Some("choose") =>
            @html.div(class="record-actions", [
              @html.strong(key.display_name),
              bind_from_card(state, model, key, shared, emit),
            ])
          Some(key) =>
            @html.div(class="desk-fields", [
              @html.div(class="desk-secret", [
                @html.span(
                  if keys.length() == 1 {
                    copy(locale, "API key", "API 密钥") +
                    " · " +
                    key.display_name
                  } else {
                    copy(locale, "Secret", "密钥值")
                  },
                ),
                saved_api_key_controls(state, key, emit),
              ]),
              if key.project_id is Some(project) {
                @html.div(class="desk-project", [
                  @html.span(copy(locale, "Project", "项目")),
                  @html.span(project),
                ])
              } else {
                @html.nothing
              },
              if hosted {
                @html.nothing
              } else {
                company_probe_button(state, model, key, emit)
              },
            ])
          None => @html.nothing
        },
        @html.div(class="desk-more", [
          if !hosted && keys.any(key => key.source(model) != Some("choose")) {
            @html.button(
              type_="button",
              class="quiet-button",
              on_click=command(emit, ModelDesk(ShowQr(model, shared))),
              copy(locale, "Connection QR", "连接二维码"),
            )
          } else {
            @html.nothing
          },
          @controls.advanced(
            copy(locale, "More key actions", "更多密钥操作"),
            [create, manage],
          ),
        ]),
      ])
    },
  ])
}
