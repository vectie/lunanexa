///|
/// Application readiness is independent of company access. A slow provider
/// must not gate the session or turn a failed read into an empty catalog.
fn refresh_application_catalog(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard !model.demo_mode &&
    model.portal.membership is Some(membership) &&
    membership.active &&
    @enterprise_ui.selected_organization_header(model.portal) ==
    Some(membership.organization_id) &&
    @portal.role_allows(membership.roles, Developer) else {
    if model.demo_mode {
      return (model, @rabbita.none)
    }
    return (
      {
        ..model,
        portal: {
          ..model.portal,
          catalog_status: CatalogReady,
          desktop_client: None,
          desktop_clients: [],
        },
      },
      @rabbita.none,
    )
  }
  let id = random_identifier("catalog")
  let next = {
    ..model,
    portal: { ..model.portal, catalog_status: CatalogLoading(id), },
  }
  (
    next,
    @rabbita.perform(
      result => emit(scoped_outcome(next, ApplicationCatalogLoaded(id, result))),
      () => {
        load_application_observation(
          next,
          current_unix_ms() + delivery_read_timeout_ms.to_int64(),
        )
      },
    ),
  )
}

///|
fn apply_application_catalog(
  model : AppModel,
  id : String,
  result : Result[Array[DesktopClientResponse], ApplicationObservationFailure],
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.portal.catalog_status == CatalogLoading(id) else {
    return (model, @rabbita.none)
  }
  let clients = match result {
    Err(ApplicationSessionExpired) => {
      let recovering = { ..signed_out_model(model), connecting: true, }
      return (
        recovering,
        bootstrap_command(recovering, emit, rejected_token=model.token),
      )
    }
    Err(ApplicationStatusUnavailable) =>
      return (
        {
          ..model,
          portal: {
            ..model.portal,
            catalog_status: CatalogUnavailable,
            desktop_client: None,
            desktop_clients: [],
          },
        },
        @rabbita.none,
      )
    Ok(responses) => responses.map(DesktopClientResponse::application_view)
  }
  let previous = model.portal.desktop_client.map(c => c.client_id)
  let selected = match model.portal.webide_model_alias {
    Some(name) =>
      clients
      .iter()
      .find_first(client => {
        client.client_id != "comfyui" &&
        client.approved_model_aliases.contains(name)
      })
    None =>
      match clients.iter().find_first(c => Some(c.client_id) == previous) {
        Some(current) => Some(current)
        None => preferred_personal_webide(clients)
      }
  }
  let portal = {
    ..model.portal,
    catalog_status: CatalogReady,
    desktop_clients: clients,
    desktop_client: selected,
  }
  let next = { ..model, portal, }
  if portal.route == DesktopIde {
    // Defer a deep link until its named application has been checked against
    // this exact company's refreshed list. Never auto-launch from a URL.
    let app = portal_parameter("app")
    let company = portal_parameter("organization")
    let next = if app != "" &&
      linked_destination(portal_parameter("view")) == Some(DesktopIde) &&
      (company == "" || portal.selected_organization_id == Some(company)) &&
      portal.webide_order_id is None &&
      portal.webide_model_alias is None {
      { ..next, portal: resolve_entry(portal, Some(DesktopIde), "", "", app), }
    } else {
      next
    }
    start_rental_wait(next, emit)
  } else {
    (next, @rabbita.none)
  }
}
