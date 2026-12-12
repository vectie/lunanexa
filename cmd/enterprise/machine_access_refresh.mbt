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

///|
#derive(FromJson)
priv struct ConnectionConfirmation {
  confirmed_unix_ms : Int64
}

///|
fn confirm_machine_connection(
  model : AppModel,
  lease : String,
  generation : Int64,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let access = model.portal.machine_access
  guard !model.demo_mode &&
    model.token != "" &&
    !access.loading &&
    !access.refreshing &&
    access.machines.any(m => {
      m.lease_ref == lease &&
      m.generation == generation &&
      m.state == Active &&
      m.credential_handoff.confirmed_unix_ms is None &&
      m.expires_unix_ms > current_unix_ms()
    }) else {
    return (model, @rabbita.none)
  }
  let portal = model.portal.update(
    MachineAccess(ConfirmConnection(lease, generation)),
  )
  let cmd = @rabbita.perform(result => emit(scoped_outcome(model, result)), async fn() noraise {
    try {
      let response = model.request(
        "POST",
        "/v1/machine-access/self/\{lease}/credential:confirm",
        body=({ "expected_generation": generation } : Json).stringify(),
      )
      let result : ConnectionConfirmation = @json.from_json(
        @json.parse(response),
      )
      MachineConnected(lease, generation, result.confirmed_unix_ms)
    } catch {
      error => MachineAccessFailed(error.to_string())
    }
  })
  ({ ..model, portal, }, cmd)
}
