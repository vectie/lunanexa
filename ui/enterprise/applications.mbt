///|
#derive(Debug, Eq)
pub(all) enum ApplicationCatalogStatus {
  CatalogReady
  CatalogLoading(String)
  CatalogUnavailable
}

///|
/// The signed-in catalog determines which cards exist. The static build
/// can only supply local artwork for an already visible client.
fn app_icon_path(name : String, revision : String) -> String? {
  guard name != "" && name.iter().all(c => c is ('a'..<='z' | '0'..<='9' | '-')) else {
    return None
  }
  if revision.length() == 16 &&
    revision.iter().all(c => c is ('0'..<='9' | 'a'..<='f')) {
    Some("./apps/\{name}.\{revision}.svg")
  } else if ["comfyui", "moondesk", "moonrobo", "moontown"].contains(name) {
    Some("./apps/\{name}.svg")
  } else {
    None
  }
}

///|
fn client_icon(id : String) -> String? {
  let name = if id == "desktop-workspace" { "moondesk" } else { id }
  guard name.iter().all(c => c is ('a'..<='z' | '0'..<='9' | '-')) else {
    return None
  }
  app_icon_path(name, @web.meta("lunanexa-icon-" + name))
}

///|
fn application_choices(state : EnterpriseState) -> Array[(String, String)] {
  let choices : Array[(String, String)] = []
  for client in state.desktop_clients {
    if !choices.any(entry => entry.0 == client.client_id) {
      choices.push((client.client_id, client.display_name))
    }
  }
  // Keep an existing reserved workspace reachable even without a hosted client.
  if !choices.any(entry => entry.0 == "comfyui") &&
    state.deliveries.operations.any(operation => {
      operation.stage == "Ready" &&
      operation.expires_at_ms > state.machine_access.now_unix_ms &&
      delivery_launch_template(state.deliveries, operation.operation_id).map_or(
        false,
        template => template.client_id == Some("comfyui"),
      )
    }) {
    choices.push(("comfyui", "ComfyUI"))
  }
  choices
}

///|
fn encode_workbench_organization(organization_id : String) -> String {
  @web.encode(organization_id)
}

///|
fn company_workbench_action(
  state : EnterpriseState,
  enabled : Bool,
) -> @rabbita.Html {
  guard enabled &&
    !state.loading &&
    has_customer_membership(state) &&
    state.selected_organization_id is Some(organization_id) &&
    state.membership is Some(membership) &&
    membership.organization_id == organization_id &&
    @portal.role_allows(membership.roles, Developer) &&
    state.account is Some(account) &&
    account.state == Active &&
    account.subject_ref == membership.subject_ref &&
    state.organizations.any(item => {
      item.organization.organization_id == organization_id &&
      item.organization.state == Active &&
      item.membership.active &&
      item.membership.membership_id == membership.membership_id &&
      item.membership.tenant_ref == membership.tenant_ref &&
      item.membership.subject_ref == membership.subject_ref
    }) else {
    return @html.nothing
  }
  @html.div(class="section-actions", [
    @html.a(
      class="quiet-button compact-button external-action",
      href="/user/workbench/?organization=" +
        encode_workbench_organization(organization_id),
      copy(state.locale, "Open developer workbench", "打开开发工作台"),
    ),
  ])
}

///|
fn application_cards(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let explicit_source = state.webide_order_id is Some(_) ||
    state.webide_model_alias is Some(_)
  let choices = application_choices(state)
  @html.section(class="application-launcher", [
    @html.style_tag(
      ".application-grid{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:1rem}.application-card{display:flex;flex-direction:column;align-items:center;text-align:center;gap:.85rem;min-width:0;padding:1.15rem;border:1px solid var(--line);border-radius:1rem;background:var(--panel)}.application-card.is-selected{border-color:var(--mint)}.application-card img{display:block;width:64px;height:64px;object-fit:contain;padding:4px;box-sizing:border-box;background:#fff;border-radius:15px}.application-card h3{margin:0;font-size:1.15rem}.application-card p{margin:0;color:var(--muted);font-size:.9rem}.application-card button{overflow-wrap:anywhere;white-space:normal;min-height:44px;margin-top:auto;width:100%}.application-settings>summary{cursor:pointer;min-height:44px;padding:.7rem 0}.application-settings>summary:focus-visible{outline:2px solid var(--mint);outline-offset:3px}.application-settings[open]>summary{margin-bottom:1rem}.application-settings-content{display:grid;gap:1rem}@media(max-width:1250px){.application-grid{grid-template-columns:repeat(2,minmax(0,1fr))}}@media(max-width:540px){.application-grid{grid-template-columns:repeat(2,minmax(0,1fr));gap:.75rem}.application-card{padding:1rem;gap:.75rem}.application-card img,.application-card .application-icon{width:48px;height:48px}.application-card h3{font-size:1rem;overflow-wrap:anywhere}.application-card button{padding:.6rem .4rem;white-space:normal}}@media(max-width:340px){.application-grid{grid-template-columns:minmax(0,1fr)}}.application-icon{display:flex;align-items:center;justify-content:center;width:64px;height:64px;border-radius:15px;background:var(--bg);color:var(--muted);font-size:1rem;font-weight:700;letter-spacing:.08em}",
    ),
    @html.div(class="section-heading", [
      @html.h2(copy(state.locale, "My applications", "我的应用")),
      @controls.icon_button(
        Refresh,
        copy(
          state.locale,
          "Refresh application access",
          "刷新应用访问状态",
        ),
        command(emit, RefreshDesktopStatus),
        busy=state.loading,
      ),
    ]),
    if choices.is_empty() && !explicit_source {
      @html.p(
        copy(
          state.locale,
          "No applications have been enabled for this organization. Contact your administrator to request access.",
          "当前组织尚未开通应用，请联系管理员开通。",
        ),
      )
    } else {
      @html.nothing
    },
    @html.div(
      class="application-grid",
      [
        for (id, name) in choices => {
          let client = state.desktop_clients
            .iter()
            .find_first(client => client.client_id == id)
          let selected = state.desktop_client.map_or(false, current => {
            current.client_id == id
          })
          let direct = client.map_or(false, client => {
            webide_launch_selection(state.select_application_client(client))
            is Some(_)
          })
          // A published shared workspace never falls back to a company's
          // reserved GPU delivery, including while its trial model is down.
          let hosted_comfy = client.map_or(false, current => {
            current.launch_uri.has_suffix("/comfyui/connect")
          })
          let comfy = if id == "comfyui" && !hosted_comfy {
            state.deliveries.operations
            .iter()
            .find_first(operation => {
              operation.stage == "Ready" &&
              operation.expires_at_ms > state.machine_access.now_unix_ms &&
              delivery_launch_template(state.deliveries, operation.operation_id).map_or(
                false,
                template => template.client_id == Some("comfyui"),
              )
            })
          } else {
            None
          }
          let refresh_delivery = comfy is Some(_) &&
            !explicit_source &&
            state.deliveries.operations_stale
          let checking_all = !explicit_source &&
            comfy is None &&
            client.map_or(false, current => {
              current.models_pending &&
              current.workspace_ready &&
              current.contract_ready &&
              current.launch_uri != ""
            })
          let ready = !refresh_delivery &&
            (direct || (comfy is Some(_) && !explicit_source))
          let activation_due = state.deliveries.company_workspace.map_or(
            false,
            workspace => workspace.status == "NeedsActivation",
          )
          let refresh = copy(state.locale, "Refresh status", "刷新状态")
          let launch = copy(state.locale, "Open \{name}", "打开 \{name}")
          let (action, label) : (EnterpriseMessage, String) = match
            (comfy, client) {
            _ if checking_all =>
              (
                RefreshDesktopStatus,
                copy(
                  state.locale,
                  "Checking models…",
                  "正在检查模型…",
                ),
              )
            _ if refresh_delivery => (Delivery(Refresh), refresh)
            (Some(operation), _) if !explicit_source =>
              (Delivery(OpenWorkspace(operation.operation_id)), launch)
            (Some(_), None) =>
              (
                SelectWebIdeOrder(""),
                copy(
                  state.locale,
                  "Use all authorized models",
                  "使用全部授权模型",
                ),
              )
            _ if direct => (OpenApplication(id), launch)
            (_, None) => (RefreshDesktopStatus, refresh)
            (_, Some(current)) if explicit_source && current.ready =>
              (
                Navigate(Models),
                copy(state.locale, "View model source", "查看模型来源"),
              )
            (_, Some(_)) if id == "comfyui" && !hosted_comfy =>
              (
                SelectWebIde(id),
                copy(state.locale, "Set up workspace", "配置工作区"),
              )
            (_, Some(current)) if !current.contract_ready =>
              (
                Navigate(ContractDocuments),
                enterprise_copy(state.locale, CompleteMasterlease),
              )
            (_, Some(current)) if !current.workspace_ready && activation_due =>
              (
                Delivery(ActivateCompanyWorkspace),
                copy(state.locale, "Activate my access", "开通我的权限"),
              )
            (_, Some(current)) if !current.workspace_ready =>
              (
                Navigate(OfflineCommerce),
                copy(state.locale, "View orders", "查看订单"),
              )
            (_, Some(current)) if state.route == DesktopIde &&
              (selected || !current.models_ready) =>
              (RefreshDesktopStatus, refresh)
            _ =>
              (
                SelectWebIde(id),
                copy(
                  state.locale,
                  "View access requirements",
                  "查看开通条件",
                ),
              )
          }
          @html.article(
            class=if selected {
              "application-card is-selected"
            } else {
              "application-card"
            },
            [
              if client_icon(id) is Some(src) {
                @html.img(src~, alt="", width=64, height=64)
              } else {
                @html.span(
                  class="application-icon",
                  String::from_iter(name.trim().to_owned().iter().take(2)),
                )
              },
              if ready {
                @html.nothing
              } else {
                @html.h3(name)
              },
              if ready || checking_all {
                @html.nothing
              } else {
                @html.p(
                  match client {
                    _ if refresh_delivery =>
                      copy(
                        state.locale,
                        "Workspace status unavailable",
                        "工作区状态暂不可用",
                      )
                    _ if explicit_source && comfy is Some(_) =>
                      copy(
                        state.locale,
                        "Different model source",
                        "需要切换模型来源",
                      )
                    None => copy(state.locale, "Not configured", "暂未配置")
                    Some(client) if id == "comfyui" &&
                      !client.launch_uri.has_suffix("/comfyui/connect") =>
                      copy(state.locale, "GPU workspace", "GPU 工作区")
                    Some(client) if !client.contract_ready =>
                      copy(state.locale, "Contract required", "待完成合同")
                    Some(client) if !client.workspace_ready =>
                      copy(
                        state.locale,
                        "Workspace required",
                        "待开通工作区",
                      )
                    Some(client) if client.blocker_codes.contains(
                        "ModelStatusPending",
                      ) =>
                      copy(
                        state.locale,
                        "Checking model status…",
                        "正在检查模型状态…",
                      )
                    Some(client) if !client.models_ready =>
                      copy(
                        state.locale,
                        "Waiting for model",
                        "等待模型就绪",
                      )
                    Some(client) if explicit_source && client.ready =>
                      copy(
                        state.locale,
                        "Different model source",
                        "需要切换模型来源",
                      )
                    _ =>
                      copy(
                        state.locale,
                        "Access unavailable",
                        "访问暂不可用",
                      )
                  },
                )
              },
              @html.button(
                type_="button",
                class=if ready { "primary-button" } else { "quiet-button" },
                disabled=state.loading ||
                  checking_all ||
                  (action is Delivery(_) && state.deliveries.loading),
                on_click=command(emit, action),
                label,
              ),
            ],
          )
        }
      ],
    ),
  ])
}
