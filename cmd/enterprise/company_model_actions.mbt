///|
#derive(Eq)
priv enum CompanyModelActionFailureKind {
  Denied
  Rejected
  StaleRelease
  Unconfirmed
}

///|
priv struct CompanyModelActionFailure {
  service_id : String
  expected_state : String
  expected_model : String?
  kind : CompanyModelActionFailureKind
}

///|
#derive(Eq)
priv struct PendingCompanyModelAction {
  session_generation : Int64
  organization_id : String?
  poll_generation : Int64
  service_id : String
}

///|
fn AppModel::company_model_action_pending(
  self : AppModel,
) -> PendingCompanyModelAction? {
  self.pending_company_model_action.filter(action => {
    action.session_generation == self.session_generation &&
    action.organization_id == self.portal.selected_organization_id
  })
}

///|
fn AppModel::company_model_action_allowed(
  self : AppModel,
  message : @enterprise_ui.DeliveryMessage,
) -> Bool {
  let panel = self.portal.deliveries
  guard self.portal.route == Models &&
    self.token != "" &&
    !self.connecting &&
    self.portal.membership is Some(membership) &&
    membership.active &&
    membership.roles.contains(OrganizationAdministrator) &&
    @enterprise_ui.selected_organization_header(self.portal) ==
    Some(membership.organization_id) &&
    panel.external_model is Some(service) else {
    return false
  }
  let now = current_unix_ms()
  match message {
    RequestStartExternal => service.can_start_runtime(now)
    ConfirmStartExternal =>
      panel.external_start_confirmation && service.can_start_runtime(now)
    RequestStopExternal => service.can_stop_runtime(now)
    ConfirmStopExternal =>
      panel.external_stop_confirmation && service.can_stop_runtime(now)
    _ => false
  }
}

///|
fn company_model_action_failure_kind(
  error : String,
) -> CompanyModelActionFailureKind {
  if error.contains("HTTP 403") || error.contains("HTTP 404") {
    Denied
  } else if error.contains("HTTP 400") || error.contains("HTTP 405") {
    Rejected
  } else {
    // ServiceConflict can follow a persisted intent and uncertain runtime result.
    Unconfirmed
  }
}

///|
async fn request_company_model_action(
  model : AppModel,
  start : Bool,
) -> Result[@enterprise_ui.ExternalModelServiceView, CompanyModelActionFailure] {
  guard model.portal.deliveries.external_model is Some(service) else {
    raise Failure("company model service not selected")
  }
  let restore = if start { service.restore } else { None }
  let (verb, body) = if restore is Some(review) {
    let body : Json = {
      "expected_model": service.model_alias,
      "expected_revision": review.revision,
    }
    ("/rollout:restore", body.stringify())
  } else if start {
    (":start", "{}")
  } else {
    (":stop", "{}")
  }
  try {
    let result : @enterprise_ui.ExternalModelServiceView = @json.from_json(
      @json.parse(
        model.request(
          "POST",
          "/v1/portal/self/model-services/\{service.service_id}\{verb}",
          body~,
        ),
      ),
    )
    guard result.service_id == service.service_id else {
      raise Failure("unexpected company model service")
    }
    Ok(result)
  } catch {
    error if error.to_string().contains("HTTP 401") => raise error
    error =>
      Err({
        service_id: service.service_id,
        expected_model: restore.map(r => r.target),
        expected_state: if start {
          "Running"
        } else {
          "Stopped"
        },
        kind: if restore is Some(_) && error.to_string().contains("HTTP 409") {
          StaleRelease
        } else {
          company_model_action_failure_kind(error.to_string())
        },
      })
  }
}

///|
async fn AppModel::read_company_models(
  self : AppModel,
  timeout_ms~ : Int32 = 0,
) -> Array[@enterprise_ui.ExternalModelServiceView] {
  @json.from_json(
    @json.parse(
      self.request("GET", "/v1/portal/self/model-services", timeout_ms~),
    ),
  )
}

///|
fn selected_company_model(
  previous : @enterprise_ui.ExternalModelServiceView?,
  services : Array[@enterprise_ui.ExternalModelServiceView],
) -> @enterprise_ui.ExternalModelServiceView? {
  let selected = previous.bind(old => {
    services.iter().find_first(s => s.service_id == old.service_id)
  })
  match selected {
    Some(_) => selected
    None =>
      match services.iter().find_first(s => s.ready) {
        Some(service) => Some(service)
        None => services.get(0)
      }
  }
}

///|
fn company_models_update(
  panel : @enterprise_ui.DeliveryPanel,
  selected : @enterprise_ui.ExternalModelServiceView?,
  services : Array[@enterprise_ui.ExternalModelServiceView],
) -> @enterprise_ui.DeliveryPanel {
  let now = current_unix_ms()
  let same_selection = selected.map(service => service.service_id) ==
    panel.external_model.map(service => service.service_id)
  {
    ..panel,
    external_model: selected,
    shared_models: services,
    external_stop_confirmation: panel.external_stop_confirmation &&
    same_selection &&
    selected.map_or(false, service => service.can_stop_runtime(now)),
    external_start_confirmation: panel.external_start_confirmation &&
    same_selection &&
    selected.bind(s => s.restore) == panel.external_model.bind(s => s.restore) &&
    selected.map_or(false, service => service.can_start_runtime(now)),
  }
}

///|
async fn observe_company_model_action(
  model : AppModel,
  start : Bool,
) -> (Array[@enterprise_ui.ExternalModelServiceView], String?) {
  let panel = model.portal.deliveries
  match request_company_model_action(model, start) {
    Ok(service) => {
      let services = if panel.shared_models.any(s => {
          s.service_id == service.service_id
        }) {
        panel.shared_models.map(s => {
          if s.service_id == service.service_id {
            service
          } else {
            s
          }
        })
      } else {
        [..panel.shared_models, service]
      }
      (services, None)
    }
    Err(failure) => {
      let (services, observed) = (model.read_company_models(), true) catch {
        error if error.to_string().contains("HTTP 401") => raise error
        _ => {
          let services = if panel.shared_models.is_empty() &&
            panel.external_model is Some(service) {
            [service]
          } else {
            panel.shared_models
          }
          (services, false)
        }
      }
      company_model_action_observation(
        services,
        Some(failure),
        observed,
        model.portal.locale,
      )
    }
  }
}

///|
fn company_model_unavailable(
  service : @enterprise_ui.ExternalModelServiceView,
) -> @enterprise_ui.ExternalModelServiceView {
  {
    ..service,
    state: "Unavailable",
    ready: false,
    can_stop: false,
    connection: None,
    can_switch: false,
    restore: None,
  }
}

///|
fn company_model_action_observation(
  services : Array[@enterprise_ui.ExternalModelServiceView],
  failure : CompanyModelActionFailure?,
  observed : Bool,
  locale : @i18n.Locale,
) -> (Array[@enterprise_ui.ExternalModelServiceView], String?) {
  guard failure is Some(failure) else { return (services, None) }
  if observed &&
    failure.kind == Unconfirmed &&
    services.any(service => {
      service.service_id == failure.service_id &&
      failure.expected_model.map_or(true, expected => {
        service.model_alias == expected
      }) &&
      (match service.transition {
        Some(transition) if transition.is_active(current_unix_ms()) =>
          if failure.expected_state == "Running" {
            transition.kind == Starting
          } else {
            transition.kind == Stopping
          }
        _ => service.state == failure.expected_state
      })
    }) {
    return (services, None)
  }
  let updated = services.map(service => {
    if service.service_id != failure.service_id {
      service
    } else if !observed || failure.kind == Unconfirmed {
      company_model_unavailable(service)
    } else if failure.kind == Denied {
      { ..service, can_stop: false, restore: None, }
    } else {
      service
    }
  })
  let message = if failure.kind == StaleRelease && observed {
    portal_copy(
      locale, "The service changed. Review the current model before restoring.",
      "服务已更新，请核对当前模型后重新确认。",
    )
  } else if observed &&
    failure.kind == Unconfirmed &&
    failure.expected_state == "Running" &&
    failure.expected_model is None &&
    services.any(s => s.service_id == failure.service_id && s.state == "Stopped") {
    portal_copy(
      locale, "Startup is unconfirmed. Refresh the status and check that the allocated GPUs are free before retrying.",
      "暂未确认启动成功。请刷新状态，确认已分配的 GPU 空闲后再试。",
    )
  } else if failure.kind == Unconfirmed || !observed {
    portal_copy(
      locale, "The model service action could not be confirmed. Refresh its status before retrying.",
      "暂无法确认模型服务启停结果，请刷新状态后再重试。",
    )
  } else if failure.kind == Denied {
    portal_copy(
      locale, "The selected model service is unavailable to this account. Check company permissions.",
      "当前账户无法操作所选模型服务，请检查企业权限。",
    )
  } else {
    portal_copy(
      locale, "The model service action was rejected.", "模型服务启停请求已被拒绝。",
    )
  }
  (updated, Some(message))
}
