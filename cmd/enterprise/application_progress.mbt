///|
priv struct ApplicationObservation {
  session_generation : Int64
  generation : Int64
  organization_id : String
  membership_id : String
  deadline_unix_ms : Int64
  pending_model_clients : Array[String]
}

///|
priv enum ApplicationObservationFailure {
  ApplicationSessionExpired
  ApplicationStatusUnavailable
}

///|
fn application_waiting_for_model(
  client : @enterprise_ui.EnterpriseDesktopClient,
) -> Bool {
  client.contract_ready &&
  client.workspace_ready &&
  (client.models_pending || (!client.ready && !client.models_ready)) &&
  client.launch_uri != "" &&
  (
    client.client_id != "comfyui" ||
    client.launch_uri.has_suffix("/comfyui/connect")
  )
}

///|
fn application_observation_membership(
  model : AppModel,
) -> @portal.EnterpriseMembership? {
  guard model.portal.route == DesktopIde &&
    model.portal.catalog_status == CatalogReady &&
    !model.demo_mode &&
    !model.connecting &&
    model.token.has_prefix("lnxs_") &&
    model.portal.membership is Some(membership) &&
    membership.active &&
    @portal.role_allows(membership.roles, Developer) &&
    @enterprise_ui.selected_organization_header(model.portal) ==
    Some(membership.organization_id) &&
    model.portal.organizations.any(entry => {
      entry.organization.organization_id == membership.organization_id &&
      entry.organization.state == Active &&
      entry.membership.active &&
      entry.membership.membership_id == membership.membership_id &&
      entry.membership.tenant_ref == membership.tenant_ref &&
      entry.membership.subject_ref == membership.subject_ref &&
      @portal.role_allows(entry.membership.roles, Developer)
    }) else {
    return None
  }
  Some(membership)
}

///|
fn application_observation_eligible(model : AppModel) -> Bool {
  application_observation_membership(model) is Some(_) &&
  model.portal.desktop_clients.any(application_waiting_for_model)
}

///|
fn application_observation_current(
  model : AppModel,
  observation : ApplicationObservation,
  now : Int64,
) -> Bool {
  now < observation.deadline_unix_ms &&
  model.session_generation == observation.session_generation &&
  model.contract_poll_generation == observation.generation &&
  application_observation_membership(model).map_or(false, membership => {
    membership.organization_id == observation.organization_id &&
    membership.membership_id == observation.membership_id
  })
}

///|
fn schedule_application_observation(
  model : AppModel,
  observation : ApplicationObservation,
  now : Int64,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  guard application_observation_current(model, observation, now) &&
    (
      model.portal.desktop_clients.any(application_waiting_for_model) ||
      application_model_status_needed(model, observation)
    ) else {
    return @rabbita.none
  }
  let interval = if model.portal.desktop_clients.any(client => {
      client.models_pending
    }) {
    800L
  } else {
    10000L
  }
  let delay = (observation.deadline_unix_ms - now).min(interval).to_int()
  @rabbita.perform(_ => emit(ApplicationObservationDue(observation)), async fn() noraise {
    ignore(contract_preview_delay_promise(delay).wait()) catch {
      _ => ()
    }
  })
}

///|
fn start_application_observation(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  guard application_observation_membership(model) is Some(membership) else {
    return @rabbita.none
  }
  let now = current_unix_ms()
  let observation : ApplicationObservation = {
    session_generation: model.session_generation,
    generation: model.contract_poll_generation,
    organization_id: membership.organization_id,
    membership_id: membership.membership_id,
    deadline_unix_ms: now + 600000L,
    pending_model_clients: [],
  }
  schedule_application_observation(model, observation, now, emit)
}

///|
fn read_application_observation(
  model : AppModel,
  observation : ApplicationObservation,
  now : Int64,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  guard application_observation_current(model, observation, now) else {
    return @rabbita.none
  }
  if !onboarding_page_visible() {
    return schedule_application_observation(model, observation, now, emit)
  }
  if !model.portal.desktop_clients.any(application_waiting_for_model) {
    return continue_application_observation(model, observation, now, emit)
  }
  @rabbita.perform(
    result => emit(ApplicationObservationLoaded(observation, result)),
    async fn() noraise {
      load_application_observation(model, observation.deadline_unix_ms)
    },
  )
}

///|
async fn load_application_observation(
  model : AppModel,
  deadline_unix_ms : Int64,
) -> Result[Array[DesktopClientResponse], ApplicationObservationFailure] noraise {
  read_application_status(deadline_unix_ms, timeout_ms => {
    request_application_clients(model, timeout_ms~)
  })
}

///|
async fn[A] read_application_status(
  deadline_unix_ms : Int64,
  read : async (Int32) -> A,
) -> Result[A, ApplicationObservationFailure] noraise {
  Ok(read(delivery_read_remaining(deadline_unix_ms))) catch {
    error if error.to_string().contains("HTTP 401") =>
      Err(ApplicationSessionExpired)
    _ => Err(ApplicationStatusUnavailable)
  }
}

///|
fn application_models_need_refresh(
  portal : @enterprise_ui.EnterpriseState,
  client : @enterprise_ui.EnterpriseDesktopClient,
) -> Bool {
  let panel = portal.deliveries
  client.ready &&
  portal.webide_order_id is None &&
  client.approved_model_aliases.any(model_alias => {
    if portal.webide_model_alias.map_or(false, selected => {
        selected != model_alias
      }) ||
      panel.options.shared_trials.any(slot => {
        slot.kind == "Text" && slot.model_alias == model_alias
      }) {
      return false
    }
    let services = panel.shared_models.filter(service => {
      service.model_alias == model_alias
    })
    if services.is_empty() {
      panel.external_model.map_or(false, service => {
        service.model_alias == model_alias && !service.ready
      })
    } else {
      !services.any(service => service.ready)
    }
  })
}

///|
fn application_model_status_needed(
  model : AppModel,
  observation : ApplicationObservation,
) -> Bool {
  model.portal.desktop_clients.any(client => {
    observation.pending_model_clients.contains(client.client_id) &&
    application_models_need_refresh(model.portal, client)
  })
}

///|
fn continue_application_observation(
  model : AppModel,
  observation : ApplicationObservation,
  now : Int64,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  // Settle the shared model read before scheduling another application check.
  // An existing delivery refresh can supply that evidence first.
  guard application_observation_current(model, observation, now) &&
    !model.portal.deliveries.loading &&
    onboarding_page_visible() &&
    application_model_status_needed(model, observation) else {
    return schedule_application_observation(model, observation, now, emit)
  }
  let generation = model.portal.deliveries.poll_generation
  @rabbita.perform(
    result => {
      emit(ApplicationModelStatusLoaded(observation, generation, result))
    },
    async fn() noraise {
      load_application_model_status(model, observation.deadline_unix_ms)
    },
  )
}

///|
async fn load_application_model_status(
  model : AppModel,
  deadline_unix_ms : Int64,
) -> Result[
  Array[@enterprise_ui.ExternalModelServiceView],
  ApplicationObservationFailure,
] noraise {
  read_application_status(deadline_unix_ms, timeout_ms => {
    model.read_company_models(timeout_ms~)
  })
}

///|
fn apply_application_observation(
  model : AppModel,
  observation : ApplicationObservation,
  now : Int64,
  result : Result[Array[DesktopClientResponse], ApplicationObservationFailure],
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard application_observation_current(model, observation, now) else {
    return (model, @rabbita.none)
  }
  match result {
    Err(ApplicationSessionExpired) => {
      let recovering = { ..signed_out_model(model), connecting: true, }
      (
        recovering,
        bootstrap_command(recovering, emit, rejected_token=model.token),
      )
    }
    Err(ApplicationStatusUnavailable) =>
      (model, continue_application_observation(model, observation, now, emit))
    Ok(responses) => {
      let portal = model.portal
      let clients = responses.map(DesktopClientResponse::application_view)
      let pending_model_clients = [
        for client in clients if application_models_need_refresh(portal, client) &&
        (
          observation.pending_model_clients.contains(client.client_id) ||
          portal.desktop_clients.any(previous => {
            previous.client_id == client.client_id &&
            application_waiting_for_model(previous)
          })
        ) => client.client_id
      ]
      let next = {
        ..model,
        portal: {
          ..portal,
          desktop_clients: clients,
          desktop_client: match portal.desktop_client {
            Some(selected) =>
              clients
              .iter()
              .find_first(client => client.client_id == selected.client_id)
            None =>
              portal.webide_model_alias.bind(name => {
                clients
                .iter()
                .find_first(client => {
                  client.client_id != "comfyui" &&
                  client.approved_model_aliases.contains(name)
                })
              })
          },
        },
      }
      let observation = { ..observation, pending_model_clients, }
      (next, continue_application_observation(next, observation, now, emit))
    }
  }
}

///|
fn apply_application_model_status(
  model : AppModel,
  observation : ApplicationObservation,
  delivery_generation : Int64,
  result : Result[
    Array[@enterprise_ui.ExternalModelServiceView],
    ApplicationObservationFailure,
  ],
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let now = current_unix_ms()
  guard application_observation_current(model, observation, now) else {
    return (model, @rabbita.none)
  }
  if model.portal.deliveries.poll_generation != delivery_generation {
    return (
      model,
      schedule_application_observation(model, observation, now, emit),
    )
  }
  let services = match result {
    Ok(services) => services
    Err(ApplicationSessionExpired) => {
      let recovering = { ..signed_out_model(model), connecting: true, }
      return (
        recovering,
        bootstrap_command(recovering, emit, rejected_token=model.token),
      )
    }
    Err(ApplicationStatusUnavailable) =>
      return (
        model,
        schedule_application_observation(model, observation, now, emit),
      )
  }
  let panel = model.portal.deliveries
  let next = {
    ..model,
    portal: {
      ..model.portal,
      deliveries: company_models_update(
        panel,
        selected_company_model(panel.external_model, services),
        services,
      ),
    },
  }
  (next, schedule_application_observation(next, observation, now, emit))
}
