///|
async fn request_machine_access(
  model : AppModel,
) -> Array[@nodelease.CustomerExclusiveMachineView] {
  @json.from_json(
    @json.parse(
      model.request(
        "GET",
        "/v1/machine-access/self",
        timeout_ms=delivery_read_timeout_ms,
      ),
    ),
  )
}

///|
fn refresh_machine_access(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard !model.demo_mode &&
    model.token != "" &&
    !model.portal.machine_access.refreshing &&
    !model.portal.machine_access.loading else {
    return (model, @rabbita.none)
  }
  let next = {
    ..model,
    portal: model.portal.update(MachineAccess(RefreshMachines)),
  }
  let cmd = @rabbita.perform(
    result => emit(scoped_outcome(model, MachineAccessRefreshed(result))),
    async fn() noraise {
      try request_machine_access(model) catch {
        error => Err(error.to_string())
      } noraise {
        machines => Ok(machines)
      }
    },
  )
  (next, cmd)
}

///|
fn apply_machine_access_refresh(
  model : AppModel,
  result : Result[Array[@nodelease.CustomerExclusiveMachineView], String],
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let access = model.portal.machine_access
  guard access.refreshing else { return (model, @rabbita.none) }
  if model.token.has_prefix("lnxs_") &&
    result is Err(error) &&
    error.contains("HTTP 401") {
    return update(model, Outcome(Failed(model.portal.locale, error)), emit)
  }
  match result {
    Ok(machines) => {
      let next = {
        ..model,
        machine_clock_generation: model.machine_clock_generation + 1L,
        portal: {
          ..model.portal,
          machine_access: {
            ..access,
            machines,
            now_unix_ms: current_unix_ms(),
            refreshing: false,
            refresh_error: None,
          },
        },
      }
      (next, machine_clock_command(next, emit))
    }
    Err(error) => {
      let locale = model.portal.locale
      let message = @enterprise_ui.friendly_failure(
        locale,
        portal_copy(locale, "Machine access", "机器访问"),
        error,
      )
      let next = {
        ..model,
        portal: {
          ..model.portal,
          machine_access: {
            ..access,
            refreshing: false,
            refresh_error: Some(message),
          },
        },
      }
      (next, @rabbita.none)
    }
  }
}
