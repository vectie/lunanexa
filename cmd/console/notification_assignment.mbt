///|
fn decode_operator_alert(value : Json) -> @ui.NotificationRow raise {
  let record : @notifications.NotificationRecord = @json.from_json(value)
  {
    notification_id: record.event.notification_id,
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
fn assign_alert_to_self(
  model : AppModel,
  notification_id : String,
  generation : Int64,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.console.operator_authenticated &&
    !model.console.loading &&
    model.console.route == Alerts &&
    model.console_read_groups.get(AlertsReads) == Some(ReadReady) &&
    model.console.notifications.any(row => {
      row.notification_id == notification_id &&
      row.generation == generation &&
      row.lifecycle != Resolved &&
      !row.assigned_to_me
    }) else {
    return (model, @rabbita.none)
  }
  let read_id = random_identifier("alert-assignment")
  let groups = model.console_read_groups.copy()
  groups[AlertsReads] = ReadRefreshing(read_id)
  let command = @rabbita.perform(
    result => emit(Outcome(AlertAssigned(read_id, result))),
    async fn() noraise {
      try {
        let row = decode_operator_alert(
          parse_console_json(
            request(
              "POST",
              model.endpoint,
              "/v1/notifications/operator/\{notification_id}:assign-self",
              model.credential,
              body=Json({ "expected_generation": Json(generation) }).stringify(),
            ),
          ),
        )
        guard row.notification_id == notification_id &&
          row.assigned_to_me &&
          row.generation > generation else {
          fail("assignment response did not confirm the requested alert")
        }
        Ok(row)
      } catch {
        error => Err(http_status_is(error, 401))
      }
    },
  )
  (
    {
      ..model,
      console_read_groups: groups,
      console: {
        ..model.console,
        loading: true,
        error_message: None,
        success_message: None,
      },
    },
    command,
  )
}

///|
fn apply_alert_assignment(
  model : AppModel,
  read_id : String,
  result : Result[@ui.NotificationRow, Bool],
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.console.operator_authenticated &&
    model.console_read_groups.get(AlertsReads) == Some(ReadRefreshing(read_id)) else {
    return (model, @rabbita.none)
  }
  let groups = model.console_read_groups.copy()
  let console = { ..model.console, loading: false, }
  match result {
    Ok(assigned) => {
      groups[AlertsReads] = ReadReady
      let notifications = console.notifications.map(row => {
        if row.notification_id == assigned.notification_id &&
          row.generation <= assigned.generation {
          assigned
        } else {
          row
        }
      })
      (
        {
          ..model,
          console_read_groups: groups,
          console: { ..console, notifications, },
        },
        @rabbita.none,
      )
    }
    Err(true) => (console_session_lost(model), @rabbita.none)
    Err(false) => {
      // A lost response may follow a committed write. Read before retrying.
      groups.remove(AlertsReads)
      let console = if console.route == Alerts {
        {
          ..console,
          error_message: Some(
            console_copy(
              console.locale,
              "Could not confirm assignment. Checking the latest alert status.",
              "未能确认分配结果，正在核对告警状态。",
            ),
          ),
        }
      } else {
        console
      }
      schedule_deferred_reads(
        { ..model, console_read_groups: groups, console, },
        console.route,
        emit,
      )
    }
  }
}
