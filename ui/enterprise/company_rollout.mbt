///|
#derive(Eq, FromJson)
pub(all) struct CompanyRolloutTemplate {
  template_id : String
  version : String
  model_alias : String
}

///|
#derive(Eq, FromJson)
pub(all) struct CompanyCandidate {
  candidate_ref : String
  node_id : String
  model_alias : String
  created_unix_ms : Int64
}

///|
#derive(Eq, FromJson)
pub(all) struct CompanyRolloutStatus {
  occupied : Array[String]
  can_restore : Bool
  retiring : Bool
  service_id : String
  node_ids : Array[String]
  active_model : String
  candidate : CompanyCandidate?
  candidate_state : String
  templates : Array[CompanyRolloutTemplate]
}

///|
#derive(Eq)
pub(all) struct CompanyRolloutPanel {
  service_id : String
  status : CompanyRolloutStatus?
  request_id : String
  request : CompanyRolloutMessage?
  node_id : String
  template : String
  switched : Bool
  error : String?
}

///|
#derive(Eq)
pub(all) enum CompanyRolloutMessage {
  Open(String)
  Close
  SelectNode(String)
  SelectTemplate(String)
  Refresh
  Poll
  Prepare
  Verify
  Promote
  Discard
}

///|
pub fn CompanyRolloutTemplate::selection(
  self : CompanyRolloutTemplate,
) -> String {
  "\{self.template_id}@\{self.version}"
}

///|
fn company_rollout_panel(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  guard state.company_rollout is Some(panel) &&
    state.can_change_model(panel.service_id) else {
    return @html.nothing
  }
  let locale = state.locale
  let busy = !(panel.request is (None | Some(Poll)))
  @html.section(class="record-card page-stack", [
    @html.div(class="section-heading", [
      @html.h3(copy(locale, "Switch company model", "切换企业模型")),
      @html.button(
        type_="button",
        class="quiet-button",
        on_click=command(emit, CompanyRollout(Close)),
        copy(locale, "Close", "关闭"),
      ),
    ]),
    match panel.status {
      Some(status) =>
        @html.div([
          @html.p([
            @html.span(
              copy(locale, "Current MaaS model ", "当前 MaaS 模型 "),
            ),
            @html.strong(status.active_model),
          ]),
          match status.candidate {
            None if panel.switched => @html.nothing
            None =>
              @html.div([
                @html.div(class="page-stack", [
                  @html.label([
                    @html.span(copy(locale, "Model template", "模型模板")),
                    @html.select(
                      disabled=busy,
                      on_change=text_command(emit, value => {
                        CompanyRollout(SelectTemplate(value))
                      }),
                      [
                        @html.option(
                          value="",
                          selected=panel.template == "",
                          copy(
                            locale, "Select a template", "选择模型模板",
                          ),
                        ),
                        ..status.templates.map(template => {
                          let value = template.selection()
                          @html.option(
                            value~,
                            selected=panel.template == value,
                            "\{template.model_alias} · \{template.version}",
                          )
                        }),
                      ],
                    ),
                  ]),
                  @html.label([
                    @html.span(copy(locale, "Company machine", "企业机器")),
                    @html.select(
                      disabled=busy,
                      on_change=text_command(emit, value => {
                        CompanyRollout(SelectNode(value))
                      }),
                      [
                        @html.option(
                          value="",
                          selected=panel.node_id == "",
                          copy(locale, "Select a machine", "选择企业机器"),
                        ),
                        ..status.node_ids.map(id => {
                          @html.option(
                            value=id,
                            selected=panel.node_id == id,
                            disabled=status.occupied.contains(id),
                            if status.occupied.contains(id) {
                              id + copy(locale, " · In use", " · 使用中")
                            } else {
                              id
                            },
                          )
                        }),
                      ],
                    ),
                  ]),
                ]),
                if status.retiring {
                  @html.p(
                    copy(
                      locale, "Waiting for the previous runtime to stop.", "上一版本正在释放资源。",
                    ),
                  )
                } else if status.node_ids.all(id => status.occupied.contains(id)) {
                  @html.p(
                    copy(
                      locale, "No idle machine. Stopping the current service interrupts all company calls. Stop it on the service card, then refresh.",
                      "没有空闲机器。停机会中断企业调用，请先在服务卡确认停机，再刷新。",
                    ),
                  )
                } else {
                  @html.nothing
                },
                if !status.can_restore {
                  @html.p(
                    copy(
                      locale, "No automatic restore to the original service.", "原服务没有自动恢复路径。",
                    ),
                  )
                } else {
                  @html.nothing
                },
                @html.button(
                  type_="button",
                  class="quiet-button",
                  disabled=busy,
                  on_click=command(emit, CompanyRollout(Refresh)),
                  copy(locale, "Refresh", "刷新"),
                ),
                @html.button(
                  type_="button",
                  class="primary-button",
                  disabled=busy ||
                    panel.template == "" ||
                    panel.node_id == "" ||
                    status.retiring ||
                    status.occupied.contains(panel.node_id),
                  on_click=command(emit, CompanyRollout(Prepare)),
                  copy(locale, "Deploy candidate", "部署候选"),
                ),
              ])
            Some(candidate) =>
              @html.div([
                @html.p([
                  @html.strong(candidate.model_alias),
                  @html.span(class="secondary", " · " + candidate.node_id),
                ]),
                if !state.api_keys.any(key => {
                    company_key_covers(state, candidate.model_alias, key)
                  }) {
                  @html.p(
                    copy(
                      locale, "You will need a matching key after the switch.", "当前没有匹配的密钥，切换后需创建。",
                    ),
                  )
                } else {
                  @html.nothing
                },
                @html.div(class="record-actions", [
                  match status.candidate_state {
                    "Verified" =>
                      @html.button(
                        type_="button",
                        class="primary-button",
                        disabled=busy,
                        on_click=command(emit, CompanyRollout(Promote)),
                        copy(
                          locale, "Confirm switch for all members", "确认全企业切换",
                        ),
                      )
                    "ReadyForTest" =>
                      @html.button(
                        type_="button",
                        class="primary-button",
                        disabled=busy,
                        on_click=command(emit, CompanyRollout(Verify)),
                        copy(locale, "Test inference", "验证推理"),
                      )
                    _ =>
                      @html.button(
                        type_="button",
                        class="quiet-button",
                        disabled=busy,
                        on_click=command(emit, CompanyRollout(Refresh)),
                        copy(locale, "Refresh status", "刷新状态"),
                      )
                  },
                  @html.button(
                    type_="button",
                    class="quiet-button",
                    disabled=busy,
                    on_click=command(emit, CompanyRollout(Discard)),
                    copy(locale, "Stop candidate", "停止候选"),
                  ),
                ]),
              ])
          },
        ])
      None =>
        if !busy {
          @html.button(
            type_="button",
            class="quiet-button",
            on_click=command(emit, CompanyRollout(Refresh)),
            copy(locale, "Retry", "重试"),
          )
        } else {
          @html.nothing
        }
    },
    @html.div(attrs=@html.Attrs::build().role("status"), [
      match panel.request {
        Some(Prepare) =>
          @controls.deployment_progress(
            copy(locale, "Preparing…", "准备部署…"),
          )
        Some(Verify) =>
          @controls.deployment_progress(
            copy(locale, "Testing inference…", "正在验证推理…"),
          )
        Some(Promote) =>
          @controls.deployment_progress(
            copy(locale, "Switching MaaS…", "正在切换 MaaS…"),
          )
        Some(Discard) =>
          @controls.deployment_progress(
            copy(locale, "Stopping candidate…", "正在停止候选…"),
          )
        _ =>
          match panel.status {
            Some({ candidate_state: "Starting", .. }) if panel.error is None =>
              @controls.deployment_progress(
                copy(locale, "Starting runtime…", "运行时启动中…"),
              )
            Some({ candidate_state: "Starting", .. }) =>
              @html.p(
                copy(
                  locale, "Startup status unconfirmed", "启动状态待确认",
                ),
              )
            Some({ candidate_state: "ReadyForTest", .. }) =>
              @html.p(
                copy(locale, "Ready for inference test", "可以验证推理"),
              )
            Some({ candidate_state: "Delayed", .. }) =>
              @html.p(
                copy(
                  locale, "Startup unconfirmed. Refresh or stop the candidate.",
                  "启动未确认，可刷新或停止候选。",
                ),
              )
            Some({ candidate_state: "Verified", .. }) =>
              @html.p(copy(locale, "Inference passed", "推理已通过"))
            Some(status) if panel.switched =>
              if state.deliveries.external_model is Some(service) &&
                service.model_alias == status.active_model &&
                service.ready {
                @html.p(
                  copy(
                    locale, "Switched. Test the public connection on the model card.",
                    "已切换，请在模型卡测试公网连接。",
                  ),
                )
              } else {
                @html.button(
                  type_="button",
                  class="quiet-button",
                  disabled=state.deliveries.loading,
                  on_click=command(emit, Delivery(Refresh)),
                  copy(
                    locale, "Refresh connection status", "刷新连接状态",
                  ),
                )
              }
            None if busy =>
              @controls.deployment_progress(
                copy(locale, "Loading…", "加载中…"),
              )
            _ => @html.nothing
          }
      },
    ]),
    match panel.error {
      Some(error) =>
        @html.p(
          class="form-error",
          attrs=@html.Attrs::build().role("alert"),
          error,
        )
      None => @html.nothing
    },
  ])
}

///|
pub fn EnterpriseState::can_change_model(
  self : EnterpriseState,
  service_id : String,
) -> Bool {
  self.route == Models &&
  self.membership is Some(membership) &&
  membership.active &&
  membership.roles.contains(OrganizationAdministrator) &&
  selected_organization_header(self) == Some(membership.organization_id) &&
  self.deliveries.external_model is Some(service) &&
  service.service_id == service_id &&
  service.can_switch
}
