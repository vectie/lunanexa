///|
#derive(Eq, FromJson)
pub(all) struct CompanyRolloutTemplate {
  template_id : String
  version : String
  model_alias : String
}

///|
#derive(Eq, FromJson)
pub(all) struct CompanyRolloutStatus {
  service_id : String
  node_ids : Array[String]
  active_model : String
  candidate : @deployment.CompanyModelRevision?
  candidate_state : String
  templates : Array[CompanyRolloutTemplate]
}

///|
#derive(Eq)
pub(all) struct CompanyRolloutPanel {
  service_id : String
  status : CompanyRolloutStatus?
  request_id : String
  node_id : String
  template : String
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
  state : ConsoleState,
  emit : @rabbita.Emit[ConsoleMessage]?,
) -> @rabbita.Html {
  guard state.company_rollout is Some(panel) else { return @html.nothing }
  let locale = state.locale
  let busy = panel.request_id != ""
  @html.section(class="operation-panel", [
    @html.div(class="section-heading", [
      @html.h3(localized(locale, "Switch company model", "切换企业模型")),
      @html.button(
        type_="button",
        class="quiet-button",
        on_click=command(emit, CompanyRollout(Close)),
        localized(locale, "Close", "关闭"),
      ),
    ]),
    match panel.status {
      Some(status) =>
        @html.div([
          @html.p([
            @html.span(
              localized(locale, "Current MaaS model ", "当前 MaaS 模型 "),
            ),
            @html.strong(status.active_model),
          ]),
          match status.candidate {
            None =>
              @html.div([
                @html.div(class="operation-fields", [
                  @html.label([
                    @html.span(
                      localized(locale, "Model template", "模型模板"),
                    ),
                    @html.select(
                      disabled=busy,
                      on_change=text_command(emit, value => {
                        CompanyRollout(SelectTemplate(value))
                      }),
                      [
                        @html.option(
                          value="",
                          selected=panel.template == "",
                          localized(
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
                    @html.span(
                      localized(locale, "Company machine", "企业机器"),
                    ),
                    @html.select(
                      disabled=busy,
                      on_change=text_command(emit, value => {
                        CompanyRollout(SelectNode(value))
                      }),
                      [
                        @html.option(
                          value="",
                          selected=panel.node_id == "",
                          localized(
                            locale, "Select a machine", "选择企业机器",
                          ),
                        ),
                        ..status.node_ids.map(id => {
                          @html.option(
                            value=id,
                            selected=panel.node_id == id,
                            id,
                          )
                        }),
                      ],
                    ),
                  ]),
                ]),
                @html.button(
                  type_="button",
                  class="primary-button",
                  disabled=busy || panel.template == "" || panel.node_id == "",
                  on_click=command(emit, CompanyRollout(Prepare)),
                  localized(locale, "Deploy candidate", "部署候选"),
                ),
              ])
            Some(candidate) =>
              @html.div([
                @html.p([
                  @html.strong(candidate.model_alias),
                  @html.span(class="secondary", " · " + candidate.node_id),
                ]),
                @html.p(
                  match status.candidate_state {
                    "Verified" =>
                      localized(locale, "Inference passed", "推理已通过")
                    "ReadyForTest" =>
                      localized(
                        locale, "Ready for inference test", "可以验证推理",
                      )
                    _ => localized(locale, "Starting", "启动中")
                  },
                ),
                @html.div(class="operation-actions", [
                  match status.candidate_state {
                    "Verified" =>
                      @html.button(
                        type_="button",
                        class="primary-button",
                        disabled=busy,
                        on_click=command(emit, CompanyRollout(Promote)),
                        localized(
                          locale, "Switch company MaaS", "切换企业 MaaS",
                        ),
                      )
                    "ReadyForTest" =>
                      @html.button(
                        type_="button",
                        class="primary-button",
                        disabled=busy,
                        on_click=command(emit, CompanyRollout(Verify)),
                        localized(locale, "Test inference", "验证推理"),
                      )
                    _ =>
                      @html.button(
                        type_="button",
                        class="quiet-button",
                        disabled=busy,
                        on_click=command(emit, CompanyRollout(Refresh)),
                        localized(locale, "Refresh status", "刷新状态"),
                      )
                  },
                  @html.button(
                    type_="button",
                    class="quiet-button",
                    disabled=busy,
                    on_click=command(emit, CompanyRollout(Discard)),
                    localized(locale, "Stop candidate", "停止候选"),
                  ),
                ]),
              ])
          },
        ])
      None =>
        if busy {
          @html.p(localized(locale, "Loading…", "加载中…"))
        } else {
          @html.button(
            type_="button",
            class="quiet-button",
            on_click=command(emit, CompanyRollout(Refresh)),
            localized(locale, "Retry", "重试"),
          )
        }
    },
    if busy && panel.status is Some(_) {
      @html.p(
        attrs=@html.Attrs::build().role("status"),
        localized(locale, "Updating…", "正在处理…"),
      )
    } else {
      @html.nothing
    },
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
