///|
const SERVICE_DEPLOYMENTS_PATH = "/v1/service-deployments"

///|
priv enum QuickDeploymentResult {
  DeploymentObserved(@deployment.DeploymentOperation)
  DeploymentNotFound
  DeploymentNameInUse
  DeploymentRejected(access_denied~ : Bool)
  DeploymentUnverified
  DeploymentSessionExpired
}

///|
async fn check_quick_deployment(
  model : AppModel,
  intent : @deployment.ModelServiceIntent,
  submit~ : Bool,
) -> QuickDeploymentResult noraise {
  if submit {
    try {
      let operation : @deployment.DeploymentOperation = @json.from_json(
        parse_console_json(
          request(
            "POST",
            model.endpoint,
            SERVICE_DEPLOYMENTS_PATH,
            model.credential,
            body=intent.to_json().stringify(),
            timeout_ms=15000,
          ),
        ),
      )
      if operation.deployment_id == intent.deployment_id &&
        operation.plan.intent == intent {
        return DeploymentObserved(operation)
      }
    } catch {
      error if http_status_is(error, 401) => return DeploymentSessionExpired
      error if http_status_is(error, 403) =>
        return DeploymentRejected(access_denied=true)
      error if http_status_is(error, 400) || http_status_is(error, 422) =>
        return DeploymentRejected(access_denied=false)
      _ => ()
    }
  }
  try {
    let operation : @deployment.DeploymentOperation = @json.from_json(
      parse_console_json(
        request(
          "GET",
          model.endpoint,
          SERVICE_DEPLOYMENTS_PATH + "/" + intent.deployment_id,
          model.credential,
          timeout_ms=8000,
        ),
      ),
    )
    if operation.deployment_id != intent.deployment_id {
      DeploymentUnverified
    } else if operation.plan.intent == intent {
      DeploymentObserved(operation)
    } else {
      DeploymentNameInUse
    }
  } catch {
    error if http_status_is(error, 401) => DeploymentSessionExpired
    error if http_status_is(error, 404) => DeploymentNotFound
    _ => DeploymentUnverified
  }
}

///|
fn begin_quick_deployment_check(
  model : AppModel,
  intent : @deployment.ModelServiceIntent,
  submit~ : Bool,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let id = random_identifier("quick-deployment")
  let credential = model.credential
  (
    {
      ..model,
      console: {
        ..model.console,
        quick_deployment_check: QuickDeploymentChecking(intent, id),
        error_message: None,
        success_message: None,
      },
    },
    @rabbita.perform(
      result => emit(Outcome(QuickDeploymentChecked(id, credential, result))),
      async fn() noraise { check_quick_deployment(model, intent, submit~) },
    ),
  )
}

///|
fn submit_quick_deployment(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.console.route == Catalog &&
    model.console_read_groups.get(DeploymentReads) == Some(ReadReady) &&
    @ui.quick_deployment_can_submit(model.console) else {
    return (model, @rabbita.none)
  }
  let prepared = quick_deployment_named(
    model.console,
    random_identifier("service"),
  )
  guard quick_deployment_intent(prepared, current_unix_ms()) is Some(intent) else {
    return (model, @rabbita.none)
  }
  begin_quick_deployment_check(
    { ..model, console: prepared, },
    intent,
    submit=true,
    emit,
  )
}

///|
fn retry_quick_deployment_read(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.console.route == Catalog &&
    model.console.operator_authenticated &&
    model.console.quick_deployment_check is QuickDeploymentUnconfirmed(intent) else {
    return (model, @rabbita.none)
  }
  begin_quick_deployment_check(model, intent, submit=false, emit)
}

///|
fn poll_quick_deployment(
  model : AppModel,
  timer_id : String,
  credential : String,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.console.route == Catalog &&
    model.console.operator_authenticated &&
    model.credential == credential &&
    model.console.quick_deployment_check
    is QuickDeploymentWaiting(operation_id, active_timer) &&
    timer_id == active_timer &&
    model.console.service_deployments
    .iter()
    .find_first(row => {
      row.operation_id == operation_id &&
      row.deployment_id == model.console.quick_deployment_id &&
      row.state is (Planned | Reconciling)
    })
    is Some(operation) else {
    return (model, @rabbita.none)
  }
  begin_quick_deployment_check(model, operation.plan.intent, submit=false, emit)
}

///|
fn apply_quick_deployment_result(
  model : AppModel,
  id : String,
  credential : String,
  result : QuickDeploymentResult,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let state = model.console
  guard state.operator_authenticated &&
    model.credential == credential &&
    state.quick_deployment_check is QuickDeploymentChecking(intent, pending) &&
    id == pending else {
    return (model, @rabbita.none)
  }
  if result is DeploymentSessionExpired {
    return (console_session_lost(model), @rabbita.none)
  }
  let status : @ui.QuickDeploymentCheck = match result {
    DeploymentObserved(_) => QuickDeploymentResolved
    DeploymentNotFound => QuickDeploymentMissing(intent.deployment_id)
    DeploymentNameInUse => QuickDeploymentNameTaken(intent.deployment_id)
    DeploymentRejected(access_denied~) =>
      QuickDeploymentRejected(intent.deployment_id, access_denied~)
    DeploymentUnverified | DeploymentSessionExpired =>
      QuickDeploymentUnconfirmed(intent)
  }
  let next = { ..model, console: { ..state, quick_deployment_check: status, }, }
  guard result is DeploymentObserved(operation) else {
    return (next, @rabbita.none)
  }
  let rows = state.service_deployments
  let existing = rows
    .iter()
    .find_first(row => row.operation_id == operation.operation_id)
  let service_deployments = match existing {
    Some(row) if row.updated_unix_ms > operation.updated_unix_ms => rows
    Some(_) =>
      rows.map(row => {
        if row.operation_id == operation.operation_id {
          operation
        } else {
          row
        }
      })
    None => [operation, ..rows]
  }
  // A timer belongs to one observed response. Re-entering the catalog
  // checks that response immediately and invalidates its older timer.
  let waiting = operation.state is (Planned | Reconciling) &&
    operation.plan.template.map_or(false, template => {
      current_unix_ms() <
      operation.created_unix_ms + template.rollout.readiness_timeout_ms + 30000L
    })
  let check : @ui.QuickDeploymentCheck = if waiting {
    QuickDeploymentWaiting(operation.operation_id, id)
  } else {
    QuickDeploymentResolved
  }
  let next = {
    ..next,
    console: {
      ..next.console,
      service_deployments,
      quick_deployment_check: check,
    },
  }
  let poll = if waiting && state.route == Catalog {
    @rabbita.perform(_ => emit(QuickDeploymentPollDue(id, credential)), async fn() noraise {
      @async.sleep(5000)
    })
  } else {
    @rabbita.none
  }
  // An older catalog response must not overwrite this operation or reopen the
  // form. Only replace a read which was already in flight before the receipt.
  let base = if model.endpoint.has_suffix("/") {
    model.endpoint[:-1].to_owned()
  } else {
    model.endpoint
  }
  discard_prefetched_get(base + SERVICE_DEPLOYMENTS_PATH)
  if model.console_read_groups.get(DeploymentReads) is Some(ReadPending(_)) {
    let groups = model.console_read_groups.copy()
    groups.remove(DeploymentReads)
    let next = { ..next, console_read_groups: groups, }
    match state.route {
      Catalog | Deployments => {
        let (next, reads) = schedule_deferred_reads(next, state.route, emit)
        (next, @rabbita.batch([reads, poll]))
      }
      _ => (next, @rabbita.none)
    }
  } else {
    (next, poll)
  }
}
