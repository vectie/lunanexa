///|
/// Only the navigation context. No access grants or cached runtime decisions.
#derive(Eq)
pub(all) enum OperatorFocus {
  Browse
  DeployFromLibrary(ModelRow)
  DeployFromServices
  NodeEvidence(String)
  Incident(ServiceAllocation)
  RequestCase(RequestDetail)
}

///|
pub extend OperatorFocus with Eq::{equal, not_equal}

///|
fn issue_search(
  state : ConsoleState,
  emit : @rabbita.Emit[ConsoleMessage]?,
) -> @rabbita.Html {
  // Requests already has its own searchable receipt list.
  if state.route == Requests {
    return @html.nothing
  }
  let label = localized(state.locale, "Issue reference", "问题编号")
  @html.form(class="issue-search", on_submit=command(emit, FindIssue), [
    @html.input(
      id="issue-lookup",
      attrs=@html.Attrs::build().aria_label(label),
      placeholder=label,
      auto_complete="off",
      maxlength=256,
      required=true,
      value=state.issue_lookup,
      on_input=text_command(emit, value => IssueLookupChanged(value)),
    ),
    @html.button(
      type_="submit",
      disabled=state.issue_lookup.trim() == "",
      localized(state.locale, "Find", "查询"),
    ),
  ])
}

///|
fn request_action(locale : @i18n.Locale, detail : RequestDetail) -> String {
  let action = match detail.action {
    "workload.invoke" => localized(locale, "Inference", "普通推理")
    "workload.invoke.stream" =>
      localized(locale, "Streaming inference", "流式推理")
    other => other
  }
  action + detail.duration_ms.map_or("", ms => " · " + ms.to_string() + " ms")
}

///|
fn request_service(
  locale : @i18n.Locale,
  detail : RequestDetail,
  emit : @rabbita.Emit[ConsoleMessage]?,
) -> @rabbita.Html {
  @html.div(class="request-service", [
    @html.strong(detail.model_selector),
    match detail.revision {
      Some(tag) =>
        @html.button(
          type_="button",
          class="quiet-button mono",
          on_click=command(emit, InspectReceipt(detail)),
          localized(locale, "Deployment · ", "部署 · ") + tag,
        )
      None => @html.nothing
    },
  ])
}

///|
fn task_header(
  state : ConsoleState,
  emit : @rabbita.Emit[ConsoleMessage]?,
) -> @rabbita.Html {
  let (back, subject) : (OperatorRoute, String) = match state.operator_focus {
    Browse => return @html.nothing
    DeployFromServices => (Deployments, "")
    DeployFromLibrary(model) =>
      (Models, model.model_id + " · " + model.version)
    NodeEvidence(node) => (Overview, node)
    Incident(item) => (Overview, item.model + " · " + item.node)
    RequestCase(detail) =>
      (Requests, detail.model_selector + " · " + detail.receipt)
  }
  @html.div(class="task-header", [
    @html.button(
      type_="button",
      class="quiet-button",
      on_click=command(emit, Navigate(back)),
      localized(state.locale, "Back to ", "返回") +
      route_label(state.locale, back),
    ),
    if subject != "" {
      @html.strong(subject)
    } else {
      @html.nothing
    },
  ])
}

///|
fn evidence_node(state : ConsoleState) -> String? {
  match state.operator_focus {
    NodeEvidence(id) => Some(id)
    Incident(item) => Some(item.node)
    _ => None
  }
}

///|
fn incident_first(state : ConsoleState) -> Array[NodeRow] {
  guard evidence_node(state) is Some(id) &&
    state.nodes.iter().find_first(row => row.node_id == id) is Some(target) else {
    return state.nodes
  }
  [target, ..state.nodes.filter(row => row.node_id != id)]
}

///|
fn ConsoleState::quick_machine_available(self : ConsoleState) -> Bool {
  self.quick_node_id == "" ||
  (
    self.quick_topology == SingleMachine &&
    !self.node_ownership.contains(self.quick_node_id) &&
    !self.cluster_snapshot_stale &&
    !self.node_in_use(self.quick_node_id) &&
    self.nodes.any(node => {
      node.node_id == self.quick_node_id && node.state == Active
    })
  )
}

///|
fn placement_summary(state : ConsoleState) -> String {
  let locale = state.locale
  let target = if state.quick_topology == Cx7Pair {
    state.quick_topology.label(locale)
  } else if state.quick_node_id == "" {
    localized(locale, "Automatic", "自动分配")
  } else {
    state.quick_node_id
  }
  let days = state.quick_lease_days
  let lease = if days == 1 {
    localized(locale, "1 day", "1 天")
  } else {
    localized(locale, "\{days} days", "\{days} 天")
  }
  localized(locale, "Placement", "放置设置") +
  " · " +
  target +
  " · " +
  lease
}

///|
pub fn ConsoleState::template_matches_focus(self : ConsoleState) -> Bool {
  guard self.operator_focus is DeployFromLibrary(row) else { return true }
  let draft = self.template_draft
  self.models.contains(row) &&
  row.state == Approved &&
  draft.model_id == row.model_id &&
  draft.model_version == row.version &&
  draft.artifact_digest == row.artifact_digest
}

///|
fn model_matches_template(
  model : ModelRow,
  template : @deployment.ModelServiceTemplate,
) -> Bool {
  model.state == Approved &&
  model.model_id == template.model_id &&
  model.version == template.model_version &&
  model.artifact_digest == template.artifact.digest
}

///|
fn deployment_templates(
  state : ConsoleState,
) -> Array[@deployment.ModelServiceTemplate] {
  match state.operator_focus {
    DeployFromLibrary(model) => {
      guard state.models.contains(model) else { return [] }
      state.catalog_templates.filter(template => {
        model_matches_template(model, template)
      })
    }
    _ => state.catalog_templates
  }
}

///|
pub fn ConsoleState::begin_deployment(
  self : ConsoleState,
  target : ModelRow?,
) -> ConsoleState? {
  guard !self.quick_deployment_check.locks_form() else { return None }
  let focus : OperatorFocus = match target {
    Some(row) if self.route == Models &&
      row.state == Approved &&
      self.models.contains(row) => DeployFromLibrary(row)
    None if self.route == Deployments => DeployFromServices
    _ => return None
  }
  let next = { ..self, operator_focus: focus, }
  let templates = deployment_templates(next)
  Some({
    ..next,
    quick_deployment_id: "",
    quick_deployment_check: QuickDeploymentIdle,
    quick_node_id: "",
    quick_topology: SingleMachine,
    quick_lease_days: 1,
    quick_template: match templates {
      [only] => "\{only.template_id}@\{only.version}"
      _ => ""
    },
  })
}
