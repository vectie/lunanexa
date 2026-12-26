///|
#derive(Eq)
pub(all) struct ServiceAllocation {
  id : String
  model : String
  generation : Int64
  node : String
  company : String
  issue : String
}

///|
fn service_impact(
  state : ConsoleState,
  emit : @rabbita.Emit[ConsoleMessage]?,
) -> @rabbita.Html {
  let locale = state.locale
  let incidents : Array[ServiceAllocation] = []
  let seen : Map[String, Unit] = Map([])
  let offline_nodes : Map[String, Unit] = Map([])
  if !state.cluster_snapshot_stale {
    for node in state.nodes {
      if node.state == Unreachable {
        offline_nodes[node.node_id] = ()
      }
    }
  }
  for service in state.serving {
    let issue = if offline_nodes.contains(service.node) {
      "Unreachable"
    } else {
      service.issue
    }
    if issue == "" {
      continue
    }
    let key = "\{service.id}:\{service.generation}:\{issue}"
    if !seen.contains(key) {
      incidents.push({ ..service, issue, })
      seen[key] = ()
    }
  }
  if incidents.is_empty() {
    return @html.nothing
  }
  @html.section(class="readiness-panel", [
    @html.h2(
      localized(locale, "Services to check", "需检查的服务") +
      " · " +
      incidents.length().to_string(),
    ),
    @html.div(
      class="operation-actions",
      [
        ..incidents[:incidents.length().min(4)].map(item => {
          let reason = match item.issue {
            "Epoch" =>
              localized(
                locale, "Controller generation changed", "控制器代次不一致",
              )
            "Partial" =>
              localized(locale, "Partially running", "仅部分实例运行")
            "Unreachable" =>
              localized(locale, "Node unreachable", "节点不可达")
            _ =>
              localized(locale, "Runtime unconfirmed", "运行状态未确认")
          }
          let owner = if item.company == "" {
            localized(locale, "Public", "公共")
          } else {
            item.company
          }
          @html.button(
            type_="button",
            class="quiet-button",
            on_click=command(emit, InspectService(item)),
            "\{owner} · \{item.model} · \{reason}",
          )
        }),
        if incidents.length() > 4 {
          @html.button(
            type_="button",
            on_click=command(emit, Navigate(Deployments)),
            localized(locale, "All deployments", "全部部署"),
          )
        } else {
          @html.nothing
        },
      ],
    ),
  ])
}

///|
fn request_outcome_label(locale : @i18n.Locale, code : String) -> String {
  match code {
    "failed" => localized(locale, "Failed", "失败")
    "succeeded" => localized(locale, "Succeeded", "成功")
    "rejected" => localized(locale, "Rejected", "已拒绝")
    "WorkspaceLimitExceeded" =>
      localized(
        locale, "Workspace limit · check lease", "工作区超限 · 核对租约",
      )
    "RequestBudgetExceeded" =>
      localized(
        locale, "Request limit · check settings", "请求超限 · 核对平台设置",
      )
    "TrialRequestBudgetExceeded" =>
      localized(
        locale, "Trial limit · check allowance", "体验超限 · 核对体验设置",
      )
    "ContextWindowExceeded" =>
      localized(
        locale, "Context full · reduce output", "上下文不足 · 减少输出",
      )
    "ModelSourceRequired" =>
      localized(
        locale, "Choose a service in API keys", "在密钥中选择服务",
      )
    "CompanyModelReplaced" =>
      localized(locale, "Check current model ID", "核对当前模型 ID")
    "workspace_rejected" =>
      localized(locale, "Check workspace", "核对工作区")
    "service_rejected" =>
      localized(locale, "Check serving model", "核对模型服务")
    "admission_rejected" =>
      localized(locale, "Check admission", "核对准入条件")
    "deadline_exceeded" =>
      localized(
        locale, "Timed out · review limits", "超时 · 核对请求期限",
      )
    "missing_completion_marker" | "upstream_failed_event" =>
      localized(
        locale, "Incomplete stream · check runtime", "断流 · 检查运行时",
      )
    "invalid_tool_call_role"
    | "invalid_function_call"
    | "invalid_tool_result" =>
      localized(locale, "Check tool messages", "检查工具消息格式")
    "invalid_node_routing" | "routing_target_unavailable" =>
      localized(locale, "Check deployment route", "检查部署路由")
    "invalid_chat_content" | "missing_chat_content" =>
      localized(locale, "Check message format", "检查消息格式")
    "runtime_failure" => localized(locale, "Runtime failure", "运行时失败")
    "cancelled" => localized(locale, "Cancelled", "已取消")
    _ => result_label(locale, code)
  }
}

///|
fn overview_work(
  state : ConsoleState,
  emit : @rabbita.Emit[ConsoleMessage]?,
) -> @rabbita.Html {
  let locale = state.locale
  let actions : Array[@rabbita.Html] = []
  let add = (route : OperatorRoute, label : String) => {
    actions.push(
      @html.button(
        type_="button",
        class="quiet-button",
        on_click=command(
          emit,
          if route == Alerts {
            ReviewOpenAlerts("")
          } else {
            Navigate(route)
          },
        ),
        label,
      ),
    )
  }
  if !state.cluster_snapshot_stale &&
    state.overview.active_nodes < state.overview.total_nodes {
    add(
      Nodes,
      localized(locale, "Inspect inactive nodes", "查看非活跃节点"),
    )
  }
  if !state.cluster_snapshot_stale && state.overview.alerts > 0 {
    add(
      Alerts,
      localized(locale, "Review open alerts", "处理未解决告警"),
    )
  }
  if !state.cluster_snapshot_stale && state.overview.queue_depth > 0 {
    add(Requests, localized(locale, "Inspect requests", "查看请求"))
  }
  for (route, label) in review_destinations(state) {
    add(route, label)
  }
  @html.div(class="overview-actions", actions)
}

///|
/// Keep lazy queues discoverable before the first read. A missing count
/// never asserts that a queue is empty.
fn review_destinations(state : ConsoleState) -> Array[(OperatorRoute, String)] {
  let pending = state.enterprise_lease_requests.count_if(row => {
    row.state == "Submitted"
  })
  let registrations = state.pending_organizations.length()
  let suffix = (n : Int32) => if n > 0 { " · " + n.to_string() } else { "" }
  [
    (
      Agreements,
      localized(state.locale, "Enterprise lease requests", "企业租用申请") +
      suffix(pending),
    ),
    (
      Users,
      localized(state.locale, "Company registrations", "企业注册") +
      suffix(registrations),
    ),
  ]
}
