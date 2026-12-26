///|
fn decode_operator_alert(value : Json) -> @ui.NotificationRow raise {
  let record : @notifications.NotificationRecord = @json.from_json(value)
  {
    notification_id: record.event.notification_id,
    gpu_detail: if record.event.code.has_prefix("Gpu") &&
      record.event.parameters.get("service") is Some(service) &&
      record.event.parameters.get("gpu_pid") is Some(pid) {
      let amount = record.event.parameters.get("memory_mib").unwrap_or("-1")
      Some(
        service +
        " · PID " +
        pid +
        (if amount == "-1" { "" } else { " · " + amount + " MiB" }),
      )
    } else {
      None
    },
    code: record.event.code,
    severity: record.event.severity,
    lifecycle: record.lifecycle,
    topic: record.event.topic,
    created_unix_ms: record.event.created_unix_ms,
    generation: record.generation,
    node_ref: record.event.parameters.get("node_ref").unwrap_or(""),
    assigned_to: record.assigned_to.unwrap_or(""),
    assigned_to_me: value is { "assigned_to_me": True, .. },
    silenced_until_unix_ms: record.silenced_until_unix_ms,
  }
}

///|
priv enum AlertAction {
  AcknowledgeIncident
  AssignIncidentToSelf
  SilenceIncidentUntil(Int64)
  ResolveIncident
}

///|
fn AlertAction::available(
  self : AlertAction,
  row : @ui.NotificationRow,
) -> Bool {
  let available = match self {
    AcknowledgeIncident => row.lifecycle != Acknowledged
    AssignIncidentToSelf => !row.assigned_to_me
    SilenceIncidentUntil(_) | ResolveIncident => true
  }
  row.lifecycle != Resolved && available
}

///|
fn AlertAction::confirmed(
  self : AlertAction,
  row : @ui.NotificationRow,
) -> Bool {
  match self {
    AcknowledgeIncident => row.lifecycle == Acknowledged
    AssignIncidentToSelf => row.assigned_to_me
    SilenceIncidentUntil(until) => row.silenced_until_unix_ms == Some(until)
    ResolveIncident => row.lifecycle == Resolved
  }
}

///|
priv enum AlertActionResult {
  AlertUpdated(@ui.NotificationRow)
  AlertsReconciled(Array[@ui.NotificationRow], confirmed~ : Bool)
  AlertReadFailed
  AlertSessionExpired
}

///|
async fn load_operator_alert_rows(
  endpoint : String,
  token : String,
  reads? : ConsoleReads,
  timeout_ms~ : Int32 = 0,
) -> Array[@ui.NotificationRow] {
  let records : Array[Json] = @json.from_json(
    parse_console_json(
      match reads {
        Some(batch) => batch.read("/v1/notifications/operator")
        None =>
          request(
            "GET",
            endpoint,
            "/v1/notifications/operator",
            token,
            timeout_ms~,
          )
      },
    ),
  )
  records.map(value => decode_operator_alert(value))
}

///|
async fn submit_alert_action(
  endpoint : String,
  token : String,
  notification_id : String,
  generation : Int64,
  action : AlertAction,
) -> AlertActionResult noraise {
  let timeout_ms = 15000
  let suffix = match action {
    AcknowledgeIncident => "acknowledge"
    AssignIncidentToSelf => "assign-self"
    SilenceIncidentUntil(_) => "silence"
    ResolveIncident => "resolve"
  }
  let body = match action {
    SilenceIncidentUntil(until) =>
      Json({
        "expected_generation": Json(generation),
        "silenced_until_unix_ms": Json(until),
      })
    _ => Json({ "expected_generation": Json(generation) })
  }
  let confirms = fn(row : @ui.NotificationRow) {
    row.notification_id == notification_id &&
    row.generation > generation &&
    action.confirmed(row)
  }
  try {
    let row = decode_operator_alert(
      parse_console_json(
        request(
          "POST",
          endpoint,
          "/v1/notifications/operator/\{notification_id}:\{suffix}",
          token,
          body=body.stringify(),
          timeout_ms~,
        ),
      ),
    )
    guard confirms(row) else {
      fail("alert response did not confirm the action")
    }
    AlertUpdated(row)
  } catch {
    error if http_status_is(error, 401) => AlertSessionExpired
    _ =>
      // Reconcile only incident rows after an uncertain response. Delivery
      // records and the cluster snapshot are independent of this write.
      try {
        let rows = load_operator_alert_rows(endpoint, token, timeout_ms~)
        AlertsReconciled(rows, confirmed=rows.any(confirms))
      } catch {
        error if http_status_is(error, 401) => AlertSessionExpired
        _ => AlertReadFailed
      }
  }
}

///|
fn change_operator_alert(
  model : AppModel,
  notification_id : String,
  generation : Int64,
  action : AlertAction,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard !model.demo_mode &&
    model.console.operator_authenticated &&
    !model.console.loading &&
    model.console.route == Alerts &&
    model.console_read_groups.get(AlertsReads) == Some(ReadReady) &&
    model.console.notifications.any(row => {
      row.notification_id == notification_id &&
      row.generation == generation &&
      action.available(row)
    }) else {
    return (model, @rabbita.none)
  }
  let read_id = random_identifier("alert-action")
  let groups = model.console_read_groups.copy()
  groups[AlertsReads] = ReadRefreshing(read_id)
  let command = @rabbita.perform(
    result => emit(Outcome(AlertActionFinished(read_id, result))),
    async fn() noraise {
      submit_alert_action(
        model.endpoint,
        model.credential,
        notification_id,
        generation,
        action,
      )
    },
  )
  (
    {
      ..model,
      console_read_groups: groups,
      console: { ..model.console, error_message: None, success_message: None, },
    },
    command,
  )
}

///|
fn apply_alert_action(
  model : AppModel,
  read_id : String,
  result : AlertActionResult,
) -> (AppModel, @rabbita.Cmd) {
  guard model.console.operator_authenticated &&
    model.console_read_groups.get(AlertsReads) == Some(ReadRefreshing(read_id)) else {
    return (model, @rabbita.none)
  }
  let groups = model.console_read_groups.copy()
  let console = model.console
  let (rows, confirmed) = match result {
    AlertUpdated(updated) =>
      (
        console.notifications.map(row => {
          if row.notification_id == updated.notification_id &&
            row.generation <= updated.generation {
            updated
          } else {
            row
          }
        }),
        true,
      )
    AlertsReconciled(rows, confirmed~) => (rows, confirmed)
    AlertSessionExpired => return (console_session_lost(model), @rabbita.none)
    AlertReadFailed => {
      groups.remove(AlertsReads)
      return ({ ..model, console_read_groups: groups, }, @rabbita.none)
    }
  }
  groups[AlertsReads] = ReadReady
  let console = merge_console_group_read(
    console,
    GroupAlerts({
      notifications: rows,
      notification_deliveries: console.notification_deliveries,
    }),
  )
  let console = if !confirmed && console.route == Alerts {
    {
      ..console,
      error_message: Some(
        console_copy(
          console.locale,
          "Could not confirm the alert change. The latest status is shown below.",
          "未能确认告警变更，下方显示最新状态。",
        ),
      ),
    }
  } else {
    console
  }
  ({ ..model, console_read_groups: groups, console, }, @rabbita.none)
}
