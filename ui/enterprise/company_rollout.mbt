///|
#derive(Eq, FromJson)
pub(all) struct CompanyTarget {
  node_id : String
  peer_node_id : String?
  fit : String
  cached : Bool
  previous_seconds : Int32?
}

///|
#derive(Eq, FromJson)
pub(all) struct CompanyRolloutTemplate {
  targets : Array[CompanyTarget]?
  memory_mib : Int32?
  artifact_bytes : Int64?
  template_id : String
  version : String
  model_alias : String
}

///|
#derive(Eq, FromJson)
pub(all) struct CompanyCandidate {
  candidate_ref : String
  node_id : String
  peer_node_id : String?
  model_alias : String
  created_unix_ms : Int64
}

///|
#derive(Eq, FromJson)
pub(all) struct ImpactProject {
  project : String
  covered : Int32
  missing : Int32
  unknown : Int32
}

///|
#derive(Eq, FromJson)
pub(all) struct ImpactSummary {
  covered : Int32
  missing : Int32
  unknown : Int32
  projects : Array[ImpactProject]
}

///|
#derive(Eq, FromJson)
pub(all) struct CompanyRecovery {
  previous_model : String
  restored : Int32
  failed : Int32
  idle : Int32
  unknown : Int32
  mean_ms : Int32
  complete : Bool
}

///|
#derive(Eq, FromJson)
pub(all) struct CompanyRolloutStatus {
  recovery : CompanyRecovery?
  impact : Map[String, ImpactSummary]?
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
/// The controller emits explicit null when there is no staged candidate.
/// Derived optional object fields in MoonBit require omission in this case.
pub fn decode_company_rollout(value : Json) -> CompanyRolloutStatus raise {
  if value is Object(fields) && fields.get("candidate") is Some(Null) {
    fields.remove("candidate")
  }
  @json.from_json(value)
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
pub fn CompanyRolloutPanel::choice(
  self : CompanyRolloutPanel,
) -> CompanyRolloutTemplate? {
  self.status.bind(status => {
    status.templates
    .iter()
    .find_first(item => item.selection() == self.template)
  })
}

///|
fn placement_name(head : String, peer : String?) -> String {
  peer.map_or(head, other => head + " + " + other)
}

///|
pub fn CompanyRolloutPanel::available(
  self : CompanyRolloutPanel,
) -> Array[CompanyTarget] {
  guard self.status is Some(status) &&
    !status.retiring &&
    status.candidate is None &&
    self.choice() is Some(choice) else {
    return []
  }
  choice.targets
  .unwrap_or([])
  .filter(target => {
    target.fit == "Available" &&
    status.node_ids.contains(target.node_id) &&
    target.peer_node_id.map_or(true, peer => {
      peer != target.node_id &&
      status.node_ids.contains(peer) &&
      !status.occupied.contains(peer)
    }) &&
    !status.occupied.contains(target.node_id)
  })
}

///|
pub fn CompanyRolloutPanel::select_target(
  self : CompanyRolloutPanel,
) -> CompanyRolloutPanel {
  let options = self.available()
  let node_id = if options is [only] {
    only.node_id
  } else if options.any(item => item.node_id == self.node_id) {
    self.node_id
  } else {
    ""
  }
  { ..self, node_id, }
}

///|
fn recovery_view(
  locale : @i18n.Locale,
  value : CompanyRecovery,
) -> @rabbita.Html {
  let total = value.restored + value.failed + value.idle + value.unknown
  @controls.advanced(
    copy(
      locale,
      "Previous users back · \{value.restored}/\{total}",
      "原使用者已恢复 \{value.restored}/\{total}",
    ),
    [
      @html.p(
        value.previous_model +
        " · " +
        (if value.complete {
          copy(
            locale, "First 24 h · per project", "切换后 24 小时 · 项目内去重",
          )
        } else {
          copy(
            locale, "First 24 h so far · per project", "切换后未满 24 小时 · 项目内去重",
          )
        }),
      ),
      @html.p(
        copy(
          locale,
          "Failed only \{value.failed} · No calls \{value.idle} · Unknown \{value.unknown}",
          "仅失败 \{value.failed} · 未调用 \{value.idle} · 证据不足 \{value.unknown}",
        ),
      ),
      if value.restored > 0 {
        @html.p(
          copy(
            locale, "Mean time to first success", "首次尝试到成功平均耗时",
          ) +
          " · " +
          ((value.mean_ms + 999) / 1000).to_string() +
          " s",
        )
      } else {
        @html.nothing
      },
    ],
  )
}

///|
fn impact_view(
  locale : @i18n.Locale,
  status : CompanyRolloutStatus,
  target : String,
) -> @rabbita.Html {
  let summary = status.impact.bind(values => values.get(target))
  let counts = (covered : Int32, missing : Int32, unknown : Int32) => {
    copy(
      locale,
      "\{covered} covered · \{missing} need a key · \{unknown} unknown",
      "密钥覆盖 \{covered} · 需授权 \{missing} · 未确认 \{unknown}",
    )
  }
  @html.div([
    if status.active_model != target {
      @html.p(
        copy(locale, "Update client model ID", "客户端需更新模型 ID") +
        " · " +
        status.active_model +
        " → " +
        target,
      )
    } else {
      @html.nothing
    },
    match summary {
      None =>
        @html.p(
          copy(
            locale, "No recent usage confirmed. Impact unknown.", "暂无可核对的近期用量，影响范围未知。",
          ),
        )
      Some(s) =>
        @controls.advanced(
          counts(s.covered, s.missing, s.unknown),
          [
            @html.small(
              copy(
                locale, "Current model · Members per project · 7 days", "近 7 天调用过当前模型的成员，项目内去重",
              ),
            ),
            ..s.projects.map(p => {
              @html.p(
                p.project + " · " + counts(p.covered, p.missing, p.unknown),
              )
            }),
          ],
        )
    },
  ])
}

///|
fn company_placement_view(
  panel : CompanyRolloutPanel,
  locale : @i18n.Locale,
) -> @rabbita.Html {
  guard panel.choice() is Some(template) else { return @html.nothing }
  let options = template.targets.unwrap_or([])
  if options.is_empty() {
    return @html.p(
      copy(
        locale, "Placement not confirmed. Refresh the service.", "暂无预检结果，请刷新服务。",
      ),
    )
  }
  @html.div(
    [
      ..options.map(target => {
        let label = match target.fit {
          "Available" => copy(locale, "Available", "可部署")
          "Interrupt" =>
            copy(
              locale, "Requires stopping the current service. Recheck memory after stopping.",
              "需中断当前服务，停机后须复核可用内存",
            )
          "Claimed" =>
            copy(locale, "In use by another allocation", "其他任务占用")
          "Offline" => copy(locale, "No current heartbeat", "心跳不可用")
          "PairRequired" =>
            copy(
              locale, "Check both machines and their CX7 link", "检查两台预留机器和 CX7 互联配置",
            )
          "MemoryUnknown" =>
            copy(locale, "Memory measurement unavailable", "缺少内存实测")
          "Memory" => copy(locale, "Insufficient memory", "可用内存不足")
          _ =>
            copy(
              locale, "Template unavailable on this machine", "配方与机器不兼容或未获批准",
            )
        }
        @html.p(
          placement_name(target.node_id, target.peer_node_id) + " · " + label,
        )
      }),
      @controls.advanced(
        copy(locale, "Placement details", "部署详情"),
        [
          @html.p(
            template.memory_mib.map_or("—", m => m.to_string() + " MiB") +
            " · " +
            copy(locale, "Model size ", "模型大小 ") +
            template.artifact_bytes.map_or("—", n => {
              (n / 1048576L).to_string() + " MiB"
            }),
          ),
          ..options.map(t => {
            @html.p(
              placement_name(t.node_id, t.peer_node_id) +
              " · " +
              (if t.cached {
                copy(locale, "Verified cache", "已验证缓存")
              } else {
                copy(locale, "Cache unconfirmed", "缓存待确认")
              }) +
              " · " +
              copy(locale, "Last deployment ", "上次部署 ") +
              t.previous_seconds.map_or("—", n => n.to_string() + " s"),
            )
          }),
        ],
      ),
    ],
  )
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
          match status.recovery {
            Some(value) => recovery_view(locale, value)
            None => @html.nothing
          },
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
                  if panel.available().length() > 1 {
                    @html.label([
                      @html.span(
                        copy(locale, "Company machine", "企业机器"),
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
                            copy(
                              locale, "Select a machine", "选择企业机器",
                            ),
                          ),
                          ..panel
                          .available()
                          .map(item => {
                            @html.option(
                              value=item.node_id,
                              selected=panel.node_id == item.node_id,
                              placement_name(item.node_id, item.peer_node_id),
                            )
                          }),
                        ],
                      ),
                    ])
                  } else {
                    @html.nothing
                  },
                  company_placement_view(panel, locale),
                  if panel.choice() is Some(choice) {
                    impact_view(locale, status, choice.model_alias)
                  } else {
                    @html.nothing
                  },
                ]),
                if status.retiring {
                  @html.p(
                    copy(
                      locale, "Waiting for the previous runtime to stop.", "上一版本正在释放资源。",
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
                    !panel
                    .available()
                    .any(target => target.node_id == panel.node_id),
                  on_click=command(emit, CompanyRollout(Prepare)),
                  copy(locale, "Deploy candidate", "部署候选"),
                ),
              ])
            Some(candidate) =>
              @html.div([
                @html.p([
                  @html.strong(candidate.model_alias),
                  @html.span(
                    class="secondary",
                    " · " +
                    placement_name(candidate.node_id, candidate.peer_node_id),
                  ),
                ]),
                if status.candidate_state == "Verified" {
                  impact_view(locale, status, candidate.model_alias)
                } else {
                  @html.nothing
                },
                if !state.api_keys.any(key => {
                    company_key_covers(state, candidate.model_alias, key)
                  }) {
                  @html.p(
                    copy(
                      locale, "You will need a matching key for your test.", "你的测试需要一把匹配的密钥。",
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
                rollout_connection(state, status.active_model, emit)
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
