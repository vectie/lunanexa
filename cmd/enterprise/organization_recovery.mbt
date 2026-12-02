///|
priv suberror CompanySelfReadError {
  SelectedOrganizationDenied(String)
}

///|
async fn load_company_self(model : AppModel) -> @portal.EnterpriseSelfView {
  let body = model.request("GET", "/v1/portal/self") catch {
    error if model.token.has_prefix("lnxs_") &&
      @enterprise_ui.selected_organization_header(model.portal)
      is Some(organization_id) &&
      error.to_string().contains("HTTP 403 PortalAccessDenied:") =>
      raise CompanySelfReadError::SelectedOrganizationDenied(organization_id)
    error => raise error
  }
  @json.from_json(@json.parse(body))
}

///|
fn recover_denied_organization(
  model : AppModel,
  organization_id : String,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.token.has_prefix("lnxs_") &&
    @enterprise_ui.selected_organization_header(model.portal) ==
    Some(organization_id) else {
    return (model, @rabbita.none)
  }
  let cleared = model.portal.update(SelfService(SelectOrganization("")))
  let next = {
    ..model,
    session_generation: model.session_generation + 1L,
    contract_poll_generation: model.contract_poll_generation + 1L,
    connecting: true,
    portal: {
      ..cleared,
      route: SelfService,
      organizations: model.portal.organizations.filter(entry => {
        entry.organization.organization_id != organization_id
      }),
      // Preserve the failed selection as a retry target. Its organization was
      // removed, so the transport cannot attach it or default to another company.
      selected_organization_id: Some(organization_id),
      self_service: {
        ..cleared.self_service,
        step: Organization,
        action_loading: true,
        action_error: None,
      },
      success_message: None,
      error_message: None,
    },
  }
  (
    next,
    organization_bootstrap_command(
      next,
      emit,
      denied_organization=Some(organization_id),
    ),
  )
}
