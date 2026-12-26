///|
/// A running process is not evidence that its inference endpoint is ready.
fn model_service_deployment_row(value : Json) -> @ui.DeploymentRow raise {
  let service : @deployment.ModelServiceInstance = @json.from_json(value)
  deployment_row_for_instance(service, value)
}

///|
fn deployment_row_for_instance(
  service : @deployment.ModelServiceInstance,
  value : Json,
) -> @ui.DeploymentRow raise {
  let transition : @deployment.ServiceTransition? = match value {
    { "transition": Object(_) as transition, .. } =>
      Some(@json.from_json(transition))
    _ => None
  }
  {
    assignment_id: "service:" + service.service_id,
    deployment_id: service.model_alias,
    desired: if service.desired_running {
      Ready
    } else {
      Stopped
    },
    observed: match service.observed {
      Running => if value is { "ready": True, .. } { Ready } else { Starting }
      Stopped => Stopped
      Partial => Degraded
      Unknown => Preparing
    },
    transition,
    placement_reason: "#\{service.generation}",
    model_digest: service.artifact_digest,
    node_id: service.node_ids.join(" · "),
    resource_owner: service.owner.tenant_ref,
    rollout_active: value is { "rollout_active": True, .. },
  }
}

///|
async fn load_model_service_rows(
  endpoint : String,
  token : String,
  reads? : ConsoleReads,
  retained~ : Array[@ui.DeploymentRow] = [],
) -> Array[@ui.DeploymentRow] {
  let instances : Array[Json] = @json.from_json(
    parse_console_json(
      match reads {
        Some(batch) => batch.read("/v1/model-services")
        None => request("GET", endpoint, "/v1/model-services", token)
      },
    ),
  )
  model_service_deployment_rows(instances, retained)
}

///|
fn model_service_deployment_rows(
  instances : Array[Json],
  retained : Array[@ui.DeploymentRow],
) -> Array[@ui.DeploymentRow] raise {
  let retained_ids : Set[String] = Set([])
  for row in retained {
    retained_ids.insert(row.assignment_id)
  }
  let rows : Array[@ui.DeploymentRow] = []
  for value in instances {
    let instance : @deployment.ModelServiceInstance = @json.from_json(value)
    // Fixed platform and company bindings remain startable at scale zero.
    // Reservation-scoped records only surface while they hold resources or
    // while the operator is still following their transition.
    if instance.runtime_kind != NodeAssignment &&
      (
        instance.holds_resources() ||
        instance.owner.reservation_id is None ||
        retained_ids.contains("service:" + instance.service_id)
      ) {
      rows.push(deployment_row_for_instance(instance, value))
    }
  }
  rows
}

///|
priv enum ModelServiceUpdate {
  ModelServicesObserved(Array[@ui.DeploymentRow])
  ModelServiceChanged(@ui.DeploymentRow)
  ModelServiceUpdateFailed(
    authentication_rejected~ : Bool,
    state_change~ : Bool,
    conflict~ : Bool,
  )
}

///|
fn mark_service_status_check(model : AppModel, read_id : String) -> AppModel {
  let groups = model.console_read_groups.copy()
  groups[DeploymentReads] = ReadRefreshing(read_id)
  { ..model, console_read_groups: groups, }
}

///|
fn read_model_service_status(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
  clear_error~ : Bool = false,
) -> (AppModel, @rabbita.Cmd) {
  guard model.console.operator_authenticated &&
    !model.demo_mode &&
    model.console_read_groups.get(DeploymentReads) == Some(ReadReady) else {
    return (model, @rabbita.none)
  }
  let read_id = random_identifier("service-state")
  let cmd = @rabbita.perform(
    outcome => emit(Outcome(ModelServiceUpdated(read_id, outcome))),
    async fn() noraise {
      ModelServicesObserved(
        load_model_service_rows(
          model.endpoint,
          model.credential,
          retained=model.console.deployments,
        ),
      ) catch {
        error =>
          ModelServiceUpdateFailed(
            authentication_rejected=http_status_is(error, 401),
            state_change=false,
            conflict=false,
          )
      }
    },
  )
  let next = mark_service_status_check(model, read_id)
  let next = if clear_error {
    { ..next, console: { ..next.console, error_message: None, }, }
  } else {
    next
  }
  (next, cmd)
}

///|
fn model_service_change(
  model : AppModel,
  assignment_id : String,
  start : Bool,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let now_unix_ms = current_unix_ms()
  guard model.console.operator_authenticated &&
    model.console.route == Deployments &&
    !model.demo_mode &&
    !model.console.loading &&
    model.console_read_groups.get(DeploymentReads) == Some(ReadReady) &&
    assignment_id.has_prefix("service:") &&
    model.console.deployments.any(row => {
      row.assignment_id == assignment_id &&
      (if start {
        model.console.deployment_access(row).can_start(now_unix_ms~) &&
        !model.console.another_service_active(row)
      } else {
        model.console.deployment_access(row).can_stop(now_unix_ms~)
      })
    }) else {
    return (model, @rabbita.none)
  }
  let action = if start { "start" } else { "stop" }
  let id = assignment_id["service:".length():].to_owned()
  let read_id = random_identifier("service-action")
  let cmd = @rabbita.perform(
    outcome => emit(Outcome(ModelServiceUpdated(read_id, outcome))),
    async fn() noraise {
      try {
        let reply = request(
          "POST",
          model.endpoint,
          "/v1/model-services/\{id}:\{action}",
          model.credential,
        )
        let row = model_service_deployment_row(parse_console_json(reply))
        guard row.assignment_id == assignment_id else {
          fail("unexpected service response")
        }
        ModelServiceChanged(row)
      } catch {
        error =>
          ModelServiceUpdateFailed(
            authentication_rejected=http_status_is(error, 401),
            state_change=true,
            conflict=http_status_is(error, 409),
          )
      }
    },
  )
  let next = mark_service_status_check(model, read_id)
  (
    {
      ..next,
      console: {
        ..next.console,
        confirmation: None,
        error_message: None,
        success_message: None,
      },
    },
    cmd,
  )
}

///|
/// Reuse the cluster tick for unresolved transitions. Poll only status and keep
/// the rows visible while it is read; there is no extra idle endpoint traffic.
fn refresh_transitioning_model_services(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
  now_unix_ms~ : Int64 = current_unix_ms(),
) -> (AppModel, @rabbita.Cmd) {
  guard model.console.route == Deployments &&
    !model.console.loading &&
    model.console.confirmation is None &&
    model.console.deployments.any(row => {
      row.transition.map_or(false, transition => {
        transition.is_active(now_unix_ms)
      })
    }) else {
    return (model, @rabbita.none)
  }
  read_model_service_status(model, emit)
}

///|
fn apply_model_service_status(
  model : AppModel,
  read_id : String,
  result : ModelServiceUpdate,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.console.operator_authenticated &&
    model.console_read_groups.get(DeploymentReads) ==
    Some(ReadRefreshing(read_id)) else {
    return (model, @rabbita.none)
  }
  let groups = model.console_read_groups.copy()
  groups[DeploymentReads] = ReadReady
  let next = { ..model, console_read_groups: groups, }
  let state = next.console
  match result {
    ModelServicesObserved(rows) =>
      (
        {
          ..next,
          console: {
            ..state,
            deployments: rows +
            state.deployments.filter(row => {
              !row.assignment_id.has_prefix("service:")
            }),
          },
        },
        @rabbita.none,
      )
    ModelServiceChanged(updated) =>
      (
        {
          ..next,
          console: {
            ..state,
            deployments: state.deployments.map(row => {
              if row.assignment_id == updated.assignment_id {
                updated
              } else {
                row
              }
            }),
          },
        },
        @rabbita.none,
      )
    ModelServiceUpdateFailed(authentication_rejected=true, ..) =>
      (console_session_lost(next), @rabbita.none)
    ModelServiceUpdateFailed(
      authentication_rejected=false,
      state_change~,
      conflict~,
    ) => {
      let message = if state_change && conflict {
        console_copy(
          state.locale,
          "Service change did not complete. Check resource ownership if the conflict persists.",
          "服务操作未完成。若持续冲突，请检查资源归属。",
        )
      } else if state_change {
        console_copy(
          state.locale,
          "Could not confirm the service change. Check its status before retrying.",
          "未能确认服务操作结果。请核对状态后再重试。",
        )
      } else {
        console_copy(
          state.locale,
          "Could not verify model service status. Refresh to retry.",
          "未能核实模型服务状态，请刷新重试。",
        )
      }
      let next = {
        ..next,
        console: {
          ..state,
          deployments: if state_change {
            state.deployments
          } else {
            state.deployments.map(row => {
              if row.assignment_id.has_prefix("service:") {
                { ..row, observed: Preparing, transition: None, }
              } else {
                row
              }
            })
          },
          error_message: if state.route == Deployments {
            Some(message)
          } else {
            state.error_message
          },
        },
      }
      if state_change {
        // A timed-out response may follow a committed intent. Read back the
        // actual state before enabling another state-changing action.
        read_model_service_status(next, emit)
      } else {
        (next, @rabbita.none)
      }
    }
  }
}
