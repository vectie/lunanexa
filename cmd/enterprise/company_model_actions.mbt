///|
#derive(Eq)
priv enum CompanyModelActionFailureKind {
  Denied
  Rejected
  Unconfirmed
}

///|
priv struct CompanyModelActionFailure {
  service_id : String
  expected_state : String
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
    panel.external_model is Some(service) &&
    service.can_stop else {
    return false
  }
  match message {
    RequestStartExternal => service.state == "Stopped"
    ConfirmStartExternal =>
      panel.external_start_confirmation && service.state == "Stopped"
    RequestStopExternal =>
      service.state == "Running" || service.state == "Partial"
    ConfirmStopExternal =>
      panel.external_stop_confirmation &&
      (service.state == "Running" || service.state == "Partial")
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
) -> CompanyModelActionFailure? {
  guard model.portal.deliveries.external_model is Some(service) else {
    raise Failure("company model service not selected")
  }
  let verb = if start { "start" } else { "stop" }
  try {
    ignore(
      model.request(
        "POST",
        "/v1/portal/self/model-services/\{service.service_id}:\{verb}",
        body="{}",
      ),
    )
    None
  } catch {
    error if error.to_string().contains("HTTP 401") => raise error
    error =>
      Some({
        service_id: service.service_id,
        expected_state: if start {
          "Running"
        } else {
          "Stopped"
        },
        kind: company_model_action_failure_kind(error.to_string()),
      })
  }
}

///|
fn company_model_unavailable(
  service : @enterprise_ui.ExternalModelServiceView,
) -> @enterprise_ui.ExternalModelServiceView {
  { ..service, state: "Unavailable", ready: false, can_stop: false, }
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
      service.state == failure.expected_state
    }) {
    return (services, None)
  }
  let updated = services.map(service => {
    if service.service_id != failure.service_id {
      service
    } else if !observed || failure.kind == Unconfirmed {
      company_model_unavailable(service)
    } else if failure.kind == Denied {
      { ..service, can_stop: false, }
    } else {
      service
    }
  })
  let message = if failure.kind == Unconfirmed {
    portal_copy(
      locale, "The model service action could not be confirmed. Refresh its status before retrying.",
      "暂无法确认模型服务启停结果，请刷新状态后再重试。",
    )
  } else if failure.kind == Denied {
    portal_copy(
      locale, "The selected model service is unavailable to this account. Check company permissions.",
      "当前账户无法操作所选模型服务，请检查企业权限。",
    )
  } else if !observed {
    portal_copy(
      locale, "The model service action was rejected. Refresh to check its status.",
      "模型服务启停请求已被拒绝，请刷新查看状态。",
    )
  } else {
    portal_copy(
      locale, "The model service action was rejected.", "模型服务启停请求已被拒绝。",
    )
  }
  (updated, Some(message))
}
