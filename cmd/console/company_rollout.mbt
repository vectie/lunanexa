///|
fn company_rollout_state(
  model : AppModel,
  panel : @ui.CompanyRolloutPanel?,
) -> AppModel {
  { ..model, console: { ..model.console, company_rollout: panel, }, }
}

///|
fn update_company_rollout(
  model : AppModel,
  message : @ui.CompanyRolloutMessage,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.console.operator_authenticated &&
    model.console.route == Deployments else {
    return (model, @rabbita.none)
  }
  if message is Close {
    return (company_rollout_state(model, None), @rabbita.none)
  }
  let panel : @ui.CompanyRolloutPanel = if message is Open(service_id) {
    {
      service_id,
      status: None,
      request_id: "",
      node_id: "",
      template: "",
      error: None,
    }
  } else {
    guard model.console.company_rollout is Some(panel) && panel.request_id == "" else {
      return (model, @rabbita.none)
    }
    panel
  }
  let (action, body) = match message {
    SelectNode(node_id) =>
      return (
        company_rollout_state(model, Some({ ..panel, node_id, })),
        @rabbita.none,
      )
    SelectTemplate(template) =>
      return (
        company_rollout_state(model, Some({ ..panel, template, })),
        @rabbita.none,
      )
    Open(_) | Refresh => ("", "")
    Prepare => {
      guard panel.status is Some(status) &&
        status.node_ids.contains(panel.node_id) &&
        status.templates
        .iter()
        .find_first(item => item.selection() == panel.template)
        is Some(template) else {
        return (model, @rabbita.none)
      }
      let payload : Json = {
        "node_id": Json(panel.node_id),
        "template": {
          "template_id": Json(template.template_id),
          "version": Json(template.version),
        },
      }
      ("prepare", payload.stringify())
    }
    Verify => ("verify", "")
    Promote => ("promote", "")
    Discard => ("discard", "")
    Close => return (model, @rabbita.none)
  }
  let request_id = random_identifier("company-rollout")
  let cmd = @rabbita.perform(
    result => emit(Outcome(CompanyRolloutRead(request_id, result))),
    async fn() noraise {
      let base = "/v1/model-services/" + panel.service_id + "/rollout"
      let status : @ui.CompanyRolloutStatus = try {
        let raw = if action == "" {
          request(
            "GET",
            model.endpoint,
            base,
            model.credential,
            timeout_ms=10000,
          )
        } else {
          request(
            "POST",
            model.endpoint,
            base + ":" + action,
            model.credential,
            body~,
            timeout_ms=40000,
          )
        }
        @json.from_json(parse_console_json(raw))
      } catch {
        error => return Err(http_failure_detail(error))
      }
      Ok(status)
    },
  )
  (
    company_rollout_state(model, Some({ ..panel, request_id, error: None, })),
    cmd,
  )
}

///|
fn apply_company_rollout(
  model : AppModel,
  request_id : String,
  result : Result[@ui.CompanyRolloutStatus, String],
) -> (AppModel, @rabbita.Cmd) {
  guard model.console.route == Deployments &&
    model.console.company_rollout is Some(panel) &&
    panel.request_id == request_id else {
    return (model, @rabbita.none)
  }
  let next = match result {
    Ok(status) => { ..panel, status: Some(status), request_id: "", }
    Err(error) => { ..panel, error: Some(error), request_id: "", }
  }
  (company_rollout_state(model, Some(next)), @rabbita.none)
}
