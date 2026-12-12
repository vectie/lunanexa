///|
fn company_rollout_state(
  model : AppModel,
  panel : @enterprise_ui.CompanyRolloutPanel?,
) -> AppModel {
  { ..model, portal: { ..model.portal, company_rollout: panel, }, }
}

///|
fn update_company_rollout(
  model : AppModel,
  message : @enterprise_ui.CompanyRolloutMessage,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.token != "" &&
    !model.demo_mode &&
    !model.connecting &&
    model.company_model_action_pending() is None &&
    model.portal.route == Models else {
    return (model, @rabbita.none)
  }
  if message is Close {
    return (company_rollout_state(model, None), @rabbita.none)
  }
  let panel : @enterprise_ui.CompanyRolloutPanel = if message
    is Open(service_id) {
    {
      service_id,
      status: None,
      request_id: "",
      request: None,
      node_id: "",
      template: "",
      switched: false,
      error: None,
    }
  } else {
    guard model.portal.company_rollout is Some(panel) &&
      (
        panel.request is None ||
        (panel.request is Some(Poll) && !(message is Poll))
      ) else {
      return (model, @rabbita.none)
    }
    panel
  }
  guard model.portal.can_change_model(panel.service_id) else {
    return (model, @rabbita.none)
  }
  let (action, body) = match message {
    SelectNode(node_id) if !panel
      .available()
      .any(option => option.node_id == node_id) => return (model, @rabbita.none)
    SelectNode(node_id) =>
      return (
        company_rollout_state(model, Some({ ..panel, node_id, })),
        @rabbita.none,
      )
    SelectTemplate(template) =>
      return (
        company_rollout_state(
          model,
          Some({ ..panel, template, }.select_target()),
        ),
        @rabbita.none,
      )
    Open(_) | Refresh | Poll => ("", "")
    Prepare => {
      guard panel
        .available()
        .iter()
        .find_first(target => target.node_id == panel.node_id)
        is Some(selected) &&
        panel.choice() is Some(template) else {
        return (model, @rabbita.none)
      }
      let payload : Json = {
        "node_id": Json(panel.node_id),
        "template": {
          "template_id": Json(template.template_id),
          "version": Json(template.version),
        },
      }
      if payload is Object(fields) && selected.peer_node_id is Some(peer) {
        fields["peer_node_id"] = Json(peer)
      }
      ("prepare", payload.stringify())
    }
    Verify | Promote | Discard => {
      guard panel.status is Some(status) &&
        status.candidate is Some(candidate) &&
        (
          message is Discard ||
          (message is Verify && status.candidate_state == "ReadyForTest") ||
          (message is Promote && status.candidate_state == "Verified")
        ) else {
        return (model, @rabbita.none)
      }
      let payload : Json = { "candidate_ref": candidate.candidate_ref }
      (
        if message is Verify {
          "verify"
        } else if message is Promote {
          "promote"
        } else {
          "discard"
        },
        payload.stringify(),
      )
    }
    Close => return (model, @rabbita.none)
  }
  let request_id = random_identifier("company-rollout")
  let cmd = @rabbita.perform(
    result => {
      emit(scoped_outcome(model, CompanyRolloutRead(request_id, result)))
    },
    async fn() noraise {
      let base = "/v1/portal/self/model-services/" +
        panel.service_id +
        "/rollout"
      let status : @enterprise_ui.CompanyRolloutStatus = try {
        let raw = if action == "" {
          model.request("GET", base, timeout_ms=10000)
        } else {
          model.request("POST", base + ":" + action, body~, timeout_ms=40000)
        }
        let value : @enterprise_ui.CompanyRolloutStatus = @enterprise_ui.decode_company_rollout(
          @json.parse(raw),
        )
        guard value.service_id == panel.service_id else {
          fail("unexpected service")
        }
        value
      } catch {
        _ => {
          let locale = model.portal.locale
          return Err(
            match message {
              Prepare =>
                portal_copy(
                  locale, "Check available memory and machine occupancy, then refresh.",
                  "请核对可用内存和机器占用，刷新后重试。",
                )
              Verify =>
                portal_copy(
                  locale, "Inference not confirmed. Refresh before retesting.", "推理未通过，请刷新后再验证。",
                )
              Promote | Discard =>
                portal_copy(
                  locale, "Result unconfirmed. Refresh before continuing.", "操作结果未确认，请先刷新。",
                )
              _ =>
                portal_copy(
                  locale, "Could not read the candidate. Check administrator access.",
                  "无法读取候选，请核对企业管理员权限。",
                )
            },
          )
        }
      }
      Ok(status)
    },
  )
  (
    company_rollout_state(
      model,
      Some({ ..panel, request_id, request: Some(message), error: None, }),
    ),
    cmd,
  )
}

///|
fn apply_company_rollout(
  model : AppModel,
  request_id : String,
  result : Result[@enterprise_ui.CompanyRolloutStatus, String],
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.portal.company_rollout is Some(panel) &&
    model.portal.can_change_model(panel.service_id) &&
    panel.request_id == request_id &&
    panel.request is Some(_) else {
    return (model, @rabbita.none)
  }
  let next = match result {
    Ok(status) =>
      {
        ..panel,
        status: Some(status),
        node_id: if status.occupied.contains(panel.node_id) {
          ""
        } else {
          panel.node_id
        },
        template: if panel.request is Some(Promote | Discard) {
          ""
        } else {
          panel.template
        },
        request: None,
        switched: panel.request is Some(Promote) ||
        (panel.switched && status.candidate is None),
      }
    Err(error) => { ..panel, error: Some(error), request: None, status: None, }
  }
  let next_model = company_rollout_state(model, Some(next.select_target()))
  if next.error is None &&
    next.status is Some({ candidate_state: "Starting", .. }) {
    (
      next_model,
      @rabbita.perform(_ => emit(CompanyRolloutPollDue(request_id)), async fn() noraise {
        ignore(contract_preview_delay_promise(5000).wait()) catch {
          _ => ()
        }
      }),
    )
  } else if result is Ok(_) && panel.request is Some(Promote) {
    (next_model, delivery_command(next_model, None, emit))
  } else {
    (next_model, @rabbita.none)
  }
}
