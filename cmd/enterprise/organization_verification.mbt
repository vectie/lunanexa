///|
async fn submit_organization_verification_retry(
  model : AppModel,
  membership : @portal.EnterpriseMembership,
) -> Result[@enterprise_ui.SelfServiceOrganizationView, String] noraise {
  try {
    let organization : @enterprise_ui.SelfServiceOrganizationView = @json.from_json(
      @json.parse(
        model.request(
          "POST",
          "/v1/portal/self/organizations:retry-verification",
          timeout_ms=10000,
        ),
      ),
    )
    if organization.organization.organization_id != membership.organization_id ||
      organization.membership.organization_id != membership.organization_id ||
      organization.membership.membership_id != membership.membership_id ||
      organization.membership.tenant_ref != membership.tenant_ref ||
      organization.membership.subject_ref != membership.subject_ref ||
      !organization.membership.active ||
      organization.verification is None {
      fail("unexpected company verification receipt")
    }
    Ok(organization)
  } catch {
    error => Err(error.to_string())
  }
}

///|
fn retry_organization_verification(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard !model.demo_mode &&
    !model.connecting &&
    model.portal.route == SelfService &&
    model.portal.self_service.step == Organization &&
    !model.portal.self_service.action_loading &&
    @enterprise_ui.organization_verification_needs_retry(model.portal) &&
    model.portal.membership is Some(membership) else {
    return (model, @rabbita.none)
  }
  let next = {
    ..model,
    portal: model.portal.update(SelfService(RetryOrganizationVerification)),
    contract_poll_generation: model.contract_poll_generation + 1L,
  }
  (
    next,
    @rabbita.perform(
      result => {
        emit(
          scoped_outcome(
            next,
            OrganizationVerificationRetried(membership.organization_id, result),
          ),
        )
      },
      () => submit_organization_verification_retry(next, membership),
    ),
  )
}

///|
fn apply_organization_verification_retry(
  model : AppModel,
  organization_id : String,
  result : Result[@enterprise_ui.SelfServiceOrganizationView, String],
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.portal.selected_organization_id == Some(organization_id) &&
    model.portal.self_service.action_loading else {
    return (model, @rabbita.none)
  }
  if result is Err(error) && error.contains("HTTP 401") {
    return update(model, Outcome(Failed(model.portal.locale, error)), emit)
  }
  let portal = model.portal
  let next = {
    ..model,
    portal: {
      ..portal,
      organizations: match result {
        Ok(company) =>
          portal.organizations.map(value => {
            if value.organization.organization_id == organization_id {
              company
            } else {
              value
            }
          })
        Err(_) => portal.organizations
      },
      self_service: {
        ..portal.self_service,
        action_loading: false,
        action_error: match result {
          Ok(_) => None
          Err(error) if error.contains("HTTP 403") =>
            Some(
              portal_copy(
                portal.locale,
                "Company admins or legal signers can retry verification.",
                "请由企业管理员或签约人重试核验。",
              ),
            )
          Err(_) =>
            Some(
              portal_copy(
                portal.locale,
                "Verification could not be confirmed. Try again.",
                "暂未确认核验是否发起，请重试。",
              ),
            )
        },
      },
    },
  }
  start_rental_wait(next, emit)
}
