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
fn service_impact(state : ConsoleState, emit : @rabbita.Emit[ConsoleMessage]?) -> @rabbita.Html {
  let locale = state.locale
  let incidents : Array[ServiceAllocation] = []
  let seen : Map[String, Unit] = Map([])
  let offline_nodes : Map[String, Unit] = Map([])
  if !state.cluster_snapshot_stale {
    for node in state.nodes {
      if node.state == Unreachable { offline_nodes[node.node_id] = () }
    }
  }
  for service in state.serving {
    let issue = if offline_nodes.contains(service.node) { "Unreachable" } else { service.issue }
    if issue == "" { continue }
    let key = "\{service.id}:\{service.generation}:\{issue}"
    if !seen.contains(key) {
      incidents.push({ ..service, issue, })
      seen[key] = ()
    }
  }
  if incidents.is_empty() { return @html.nothing }
  @html.section(class="readiness-panel", [
    @html.h2(localized(locale, "Services to check", "需检查的服务") + " · " + incidents.length().to_string()),
    @html.div(class="operation-actions", [
      ..incidents[:incidents.length().min(4)].map(item => {
        let reason = match item.issue {
          "Epoch" => localized(locale, "Controller generation changed", "控制器代次不一致")
          "Partial" => localized(locale, "Partially running", "仅部分实例运行")
          "Unreachable" => localized(locale, "Node unreachable", "节点不可达")
          _ => localized(locale, "Runtime unconfirmed", "运行状态未确认")
        }
        let owner = if item.company == "" { localized(locale, "Public", "公共") } else { item.company }
        @html.button(type_="button", class="quiet-button",
          on_click=command(emit, Navigate(if item.issue == "Unreachable" { Nodes } else { Deployments })),
          "\{owner} · \{item.model} · \{reason}")
      }),
      if incidents.length() > 4 {
        @html.button(type_="button", on_click=command(emit, Navigate(Deployments)), localized(locale, "All deployments", "全部部署"))
      } else { @html.nothing },
    ]),
  ])
}
