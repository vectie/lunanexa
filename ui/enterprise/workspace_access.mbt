///|
/// An unbound workspace launch carries model names, not service identities.
/// Never pick a pool by list order when more than one service owns that name.
priv enum WorkspaceSource {
  Trial(String, Bool)
  Company(String, Bool)
  Ambiguous
}

///|
fn workspace_sources(state : EnterpriseState) -> Map[String, WorkspaceSource] {
  let sources : Map[String, WorkspaceSource] = Map([])
  for slot in state.deliveries.options.shared_trials {
    guard slot.kind == "Text" else { continue }
    let ready = slot.node_online && slot.service_responding
    if sources.get(slot.model_alias) is Some(Trial(_, true)) {
      continue
    }
    sources[slot.model_alias] = Trial(slot.model_name, ready)
  }
  let add = (service : ExternalModelServiceView) => {
    match sources.get(service.model_alias) {
      None =>
        sources[service.model_alias] = Company(
          service.service_id,
          service.ready,
        )
      Some(Company(id, _)) if id == service.service_id => ()
      _ => sources[service.model_alias] = Ambiguous
    }
  }
  for service in state.deliveries.shared_models {
    add(service)
  }
  if state.deliveries.external_model is Some(selected) &&
    !state.deliveries.shared_models.any(service => {
      service.service_id == selected.service_id
    }) {
    add(selected)
  }
  sources
}

///|
fn WorkspaceSource::ready(self : WorkspaceSource) -> Bool {
  match self {
    Trial(_, ready) | Company(_, ready) => ready
    Ambiguous => false
  }
}

///|
fn webide_model_source_status(
  state : EnterpriseState,
  model_name : String,
) -> Bool? {
  match workspace_sources(state).get(model_name) {
    Some(source) => Some(source.ready())
    None if state.model_catalog.any(model => {
        model.alias_name == Some(model_name)
      }) => Some(true)
    _ => None
  }
}

///|
fn webide_model_source_known(
  state : EnterpriseState,
  model_name : String,
) -> Bool {
  webide_model_source_status(state, model_name) is Some(_)
}

///|
fn webide_model_source_ready(
  state : EnterpriseState,
  model_name : String,
) -> Bool {
  webide_model_source_status(state, model_name).unwrap_or(false)
}

///|
fn shared_loopback_desktop(client : EnterpriseDesktopClient) -> Bool {
  client.client_id == "desktop-workspace" &&
  (
    client.launch_uri.contains("127.0.0.1") ||
    client.launch_uri.contains("localhost")
  )
}

///|
/// Resolves the user's explicit model source without silently falling back
/// from a missing, terminated or stale dedicated order to shared inference.
pub fn webide_launch_selection(
  state : EnterpriseState,
) -> (String?, String, Array[String])? {
  guard state.desktop_client is Some(client) &&
    // The hosted ComfyUI gateway has a fixed public base path. Legacy direct
    // GPU pages still require a delivery; they are not personal workspaces.
    !(client.client_id == "comfyui" &&
    !client.launch_uri.has_suffix("/comfyui/connect")) &&
    // A loopback MoonDesk is one machine-wide profile, not a tenant-isolated
    // hosted workspace. Never issue another person's handoff into it.
    !shared_loopback_desktop(client) &&
    client.ready &&
    !client.approved_model_aliases.is_empty() else {
    return None
  }
  match state.webide_order_id {
    None =>
      if state.project_id.is_empty() {
        None
      } else if state.webide_model_alias is Some(model_name) {
        if webide_model_source_ready(state, model_name) &&
          client.approved_model_aliases.contains(model_name) {
          Some((None, state.project_id, [model_name]))
        } else {
          None
        }
      } else if client.models_pending {
        // "All" must not be frozen to whichever route answered first.
        // An explicit model or paid order can still launch independently.
        None
      } else {
        // Client discovery can precede a runtime stop or a delivery refresh.
        // Do not include a model the current service snapshot marks offline.
        let sources = workspace_sources(state)
        let models = client.approved_model_aliases.filter(model => {
          sources.get(model).map_or(true, source => source.ready())
        })
        if models.is_empty() {
          None
        } else {
          Some((None, state.project_id, models))
        }
      }
    Some(order_id) => {
      let orders = webide_orders(state)
      guard orders.iter().find_first(order => order.order_id == order_id)
        is Some(order) &&
        order.dedicated_access_ready() &&
        order.model_selector is Some(model) &&
        client.approved_model_aliases.contains(model) else {
        return None
      }
      Some((Some(order_id), order.project_id, [model]))
    }
  }
}

///|
pub fn personal_webide_control_uri(client : EnterpriseDesktopClient) -> String? {
  if (
      client.client_id != "desktop-workspace" &&
      client.client_id != "moonrobo" &&
      client.client_id != "moontown" &&
      !(client.client_id == "comfyui" &&
      client.launch_uri.has_suffix("/comfyui/connect"))
    ) ||
    !client.launch_uri.has_suffix("/connect") {
    return None
  }
  Some(
    client.launch_uri[0:client.launch_uri.length() - "/connect".length()].to_owned() +
    "/workspace-control",
  )
}

///|
fn personal_moongate_stats_uri(client : EnterpriseDesktopClient) -> String? {
  if client.client_id != "desktop-workspace" ||
    !client.launch_uri.has_suffix("/moondesk/connect") {
    return None
  }
  Some(
    client.launch_uri[0:client.launch_uri.length() - "/connect".length()].to_owned() +
    "/api/desktop/moongate-stats/view",
  )
}

///|
fn webide_orders(state : EnterpriseState) -> Array[SelfServiceOrderView] {
  let values : Map[String, SelfServiceOrderView] = Map([])
  for order in state.self_service.orders {
    values[order.order_id] = order
  }
  if state.self_service.order is Some(order) {
    if values
      .get(order.order_id)
      .map_or(true, previous => previous.updated_unix_ms < order.updated_unix_ms) {
      values[order.order_id] = order
    }
  }
  let result = values.values().to_array()
  result.sort_by_key(order => order.order_id)
  result
}

///|
fn desktop_connect_progress_view(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let name = state.desktop_client.map_or("", client => client.display_name)
  let status = match state.desktop_connect_phase {
    IssuingHandoff =>
      copy(state.locale, "Opening \{name}…", "正在打开 \{name}…")
    ClientOpened =>
      copy(state.locale, "Continue in \{name}.", "请在 \{name} 中继续。")
    ConnectFailed =>
      copy(
        state.locale,
        "Could not open the application. Retry when ready.",
        "无法打开应用，就绪后可重试。",
      )
    NotStarted =>
      if webide_launch_selection(state) is Some(_) {
        copy(state.locale, "Ready", "已就绪")
      } else if state.desktop_client is None {
        copy(
          state.locale,
          "Choose an application or model.",
          "请选择应用或模型。",
        )
      } else if !state.desktop_client.map_or(false, client => {
          client.workspace_ready
        }) {
        copy(
          state.locale,
          "Workspace access is not active: not enabled, expired, or revoked.",
          "工作区权限无效：未开通、已到期或已撤销。",
        )
      } else {
        copy(
          state.locale,
          "Waiting for a serving model compatible with this application.",
          "等待此应用支持的可调用模型。",
        )
      }
  }
  @html.section(class="workflow-panel", [
    @html.div(class="section-heading", [
      @html.p(
        attrs=@html.Attrs::build().role("status").aria_live("polite"),
        status,
      ),
      @controls.icon_button(
        Refresh,
        if state.loading {
          copy(
            state.locale,
            "Checking model and access…",
            "正在检查模型与权限…",
          )
        } else {
          copy(
            state.locale,
            "Refresh model and access",
            "刷新模型与权限状态",
          )
        },
        command(emit, RefreshDesktopStatus),
        busy=state.loading,
      ),
    ]),
  ])
}

///|
fn workspace_options(state : EnterpriseState) -> Array[@rabbita.Html] {
  let sources = workspace_sources(state)
  let options = []
  if state.webide_model_alias is Some(model) && !sources.contains(model) {
    options.push(
      @html.option(
        value="model:" + model,
        selected=true,
        disabled=!webide_model_source_known(state, model),
        model,
      ),
    )
  }
  for model_id, source in sources {
    let label = match source {
      Trial(name, _) => copy(state.locale, "Trial · ", "试用 · ") + name
      Company(_, _) =>
        copy(state.locale, "Dedicated · ", "企业专属 · ") + model_id
      Ambiguous => model_id
    }
    let status = if source is Ambiguous {
      copy(state.locale, " · multiple services", " · 匹配多个服务")
    } else if source.ready() {
      copy(state.locale, " · ready", " · 可用")
    } else {
      copy(state.locale, " · unavailable", " · 暂不可用")
    }
    options.push(
      @html.option(
        value="model:" + model_id,
        selected=state.webide_model_alias == Some(model_id),
        disabled=source is Ambiguous,
        label + status,
      ),
    )
  }
  options
}

///|
fn desktop_ide_view(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
  company_workbench_enabled : Bool,
) -> @rabbita.Html {
  if state.catalog_status != CatalogReady {
    return @html.div(class="page-stack", [
      if state.catalog_status is CatalogLoading(_) {
        @html.p(
          attrs=@html.Attrs::build().role("status"),
          copy(state.locale, "Loading applications…", "正在加载应用…"),
        )
      } else {
        @html.div(class="section-heading", [
          @html.p(
            attrs=@html.Attrs::build().role("alert"),
            copy(
              state.locale,
              "Could not load applications.",
              "应用列表加载失败。",
            ),
          ),
          @html.button(
            type_="button",
            class="quiet-button",
            on_click=command(emit, RefreshDesktopStatus),
            copy(state.locale, "Retry", "重试"),
          ),
        ])
      },
      company_workbench_action(state, company_workbench_enabled),
    ])
  }
  let is_comfyui = state.desktop_client.map_or(false, client => {
    client.client_id == "comfyui" &&
    !client.launch_uri.has_suffix("/comfyui/connect")
  })
  let (name, contract_ready, workspace_ready, models_ready, ready) = match
    state.desktop_client {
    Some(client) =>
      (
        client.display_name,
        client.contract_ready,
        client.workspace_ready,
        client.models_ready,
        client.ready,
      )
    None =>
      (enterprise_copy(state.locale, DesktopClient), false, false, false, false)
  }
  let available = ready &&
    !state.loading &&
    webide_launch_selection(state) is Some(_)
  let on_card = state.desktop_client.map_or(false, current => {
    state.desktop_clients.contains(current)
  })
  let explicit_source = state.webide_order_id is Some(_) ||
    state.webide_model_alias is Some(_)
  let opening = !is_comfyui && state.desktop_connect_phase != NotStarted
  let needs_setup = !on_card ||
    is_comfyui ||
    state.desktop_client.map_or(false, shared_loopback_desktop) ||
    (ready && !explicit_source && !available)
  let next_action = if state.desktop_client is None &&
    state.webide_model_alias is Some(_) {
    copy(
      state.locale,
      "No application supports this model. Choose another model.",
      "暂无应用支持此模型，请选择其他模型。",
    )
  } else if state.desktop_client is None {
    enterprise_copy(state.locale, YourOperatorMustFinishDesktopIntegration)
  } else if state.desktop_client.map_or(false, shared_loopback_desktop) {
    copy(
      state.locale,
      "MoonDesk access is paused. Contact your administrator to restore your workspace; your saved files are preserved.",
      "MoonDesk 访问已暂停。请联系管理员恢复工作区；已保存的文件仍保留。",
    )
  } else if is_comfyui {
    copy(
      state.locale,
      "Set up a GPU workspace below, then open ComfyUI from that workspace.",
      "请先在下方配置 GPU 工作区，再从该工作区打开 ComfyUI。",
    )
  } else if !contract_ready {
    enterprise_copy(state.locale, CompleteTheMasterleaseEverythingElseStays)
  } else if !workspace_ready {
    enterprise_copy(state.locale, YourOperatorNeedsToEnableThe)
  } else if !models_ready {
    copy(
      state.locale,
      "A model must be deployed and serving before \{name} can open.",
      "请先部署并验证至少一个可调用模型，然后再打开 \{name}。",
    )
  } else if explicit_source || state.loading {
    ""
  } else if !available {
    copy(
      state.locale,
      "Choose an available service in Models.",
      "请在模型页选择可用服务。",
    )
  } else {
    enterprise_copy(state.locale, YourAccessIsReadyOpenThe)
  }
  @html.div(class="page-stack", [
    application_model_context(state, emit),
    application_cards(state, emit),
    if opening {
      desktop_connect_progress_view(state, emit)
    } else {
      @html.nothing
    },
    company_workbench_action(state, company_workbench_enabled),
    @html.details(
      class="application-settings",
      open=needs_setup && !available && !state.loading && !opening,
      [
        @html.summary(
          copy(state.locale, "Workspace settings", "工作区设置"),
        ),
        @html.div(class="application-settings-content", [
          if !is_comfyui {
            @html.section(class="workflow-panel", [
              @html.label(
                for_="webide-model-source",
                enterprise_copy(state.locale, ModelSource),
              ),
              @html.select(
                id="webide-model-source",
                disabled=state.loading,
                on_change=text_command(emit, value => SelectWebIdeOrder(value)),
                [
                  @html.option(
                    value="",
                    selected=state.webide_order_id is None &&
                      state.webide_model_alias is None,
                    copy(
                      state.locale,
                      "All authorized models",
                      "全部已授权模型",
                    ),
                  ),
                  ..workspace_options(state),
                  ..match state.webide_order_id {
                    Some(id) if !webide_orders(state).any(order => {
                        order.order_id == id && order.kind == DedicatedMaaS
                      }) =>
                      [
                        @html.option(
                          value=id,
                          disabled=true,
                          selected=true,
                          enterprise_copy(
                            state.locale,
                            SelectedOrderIsUnavailable,
                          ),
                        ),
                      ]
                    _ => []
                  },
                  ..[
                    for order in webide_orders(state) if order.kind ==
                    DedicatedMaaS => {
                      @html.option(
                        value=order.order_id,
                        disabled=!order.dedicated_access_ready(),
                        selected=state.webide_order_id == Some(order.order_id),
                        order.gpu_sku +
                        " · " +
                        order.model_selector.unwrap_or("") +
                        " · " +
                        order.order_id,
                      )
                    }
                  ],
                ],
              ),
            ])
          } else {
            @html.nothing
          },
          @html.section(class="welcome-panel", [
            @html.div([
              @html.h2(
                if state.desktop_client is None {
                  enterprise_copy(state.locale, Webide)
                } else {
                  copy(
                    state.locale,
                    "Continue working in \{name}",
                    "在 \{name} 中继续工作",
                  )
                },
              ),
              if !available && next_action != "" {
                @html.p(next_action)
              } else {
                @html.nothing
              },
            ]),
            if is_comfyui ||
              (
                on_card &&
                (
                  available ||
                  !workspace_ready ||
                  !contract_ready ||
                  !models_ready
                )
              ) {
              @html.nothing
            } else if state.desktop_client is None &&
              state.webide_model_alias is Some(_) {
              @html.button(
                type_="button",
                class="primary-action",
                on_click=command(emit, Navigate(Models)),
                copy(state.locale, "Choose another model", "选择其他模型"),
              )
            } else if !contract_ready && state.desktop_client is Some(_) {
              @html.button(
                type_="button",
                class="primary-action",
                on_click=command(emit, Navigate(ContractDocuments)),
                enterprise_copy(state.locale, CompleteMasterlease),
              )
            } else if !workspace_ready && state.desktop_client is Some(_) {
              @html.button(
                type_="button",
                class="primary-action",
                on_click=command(emit, Navigate(OfflineCommerce)),
                copy(state.locale, "View orders", "查看订单"),
              )
            } else if !available &&
              !explicit_source &&
              on_card &&
              !state.desktop_client.map_or(false, shared_loopback_desktop) {
              @html.button(
                type_="button",
                class="quiet-button",
                on_click=command(emit, Navigate(Models)),
                copy(state.locale, "Choose another model", "选择其他模型"),
              )
            } else {
              @html.button(
                type_="button",
                class="primary-action",
                disabled=!available,
                on_click=command(emit, LaunchDesktopClient),
                if state.loading {
                  enterprise_copy(state.locale, Connecting)
                } else {
                  copy(state.locale, "Open \{name}", "打开 \{name}")
                },
              )
            },
            match state.desktop_client {
              Some(client) if personal_webide_control_uri(client) is Some(url) =>
                @html.button(
                  type_="button",
                  class="quiet-button external-action",
                  disabled=state.loading,
                  on_click=command(emit, ManageWebIde(url)),
                  copy(
                    state.locale,
                    "Manage / stop my WebIDE",
                    "管理／停止我的 WebIDE",
                  ),
                )
              _ => @html.nothing
            },
          ]),
          if !is_comfyui && !opening {
            desktop_connect_progress_view(state, emit)
          } else {
            @html.nothing
          },
          match state.desktop_client {
            Some(client) if personal_moongate_stats_uri(client) is Some(uri) =>
              @html.details(class="workflow-panel", [
                @html.summary(
                  copy(
                    state.locale,
                    "MoonGate usage for my MoonDesk",
                    "我的 MoonDesk · MoonGate 用量",
                  ),
                ),
                @html.p(
                  copy(
                    state.locale,
                    "Open live counters from your personal MoonGate. They reset when this workspace restarts and are not the company's shared-model total.",
                    "查看个人 MoonGate 的实时统计；工作区重启后计数会归零，也不代表企业共享模型的总用量。",
                  ),
                ),
                @html.a(
                  class="quiet-button external-action",
                  href=uri,
                  target=Blank,
                  rel="noopener noreferrer",
                  escape=true,
                  copy(
                    state.locale,
                    "Open live MoonGate statistics",
                    "打开 MoonGate 实时统计",
                  ),
                ),
              ])
            _ => @html.nothing
          },
          if is_comfyui ||
            state.deliveries.company_workspace.map_or(false, value => {
              value.status != "NoCompanyMachines"
            }) ||
            state.deliveries.operations.any(value => value.kind == "Workspace") ||
            (
              !state.deliveries.options.reservations.is_empty() &&
              state.deliveries.options.templates.any(value => {
                value.kind == "Workspace"
              })
            ) {
            delivery_panel_view(state, emit, "Workspace")
          } else {
            @html.nothing
          },
        ]),
      ],
    ),
  ])
}
