///|
async fn load_notification_delivery_rows(
  endpoint : String,
  token : String,
  reads? : ConsoleReads,
) -> Array[@ui.NotificationDeliveryRow] {
  let records : Array[@notifications.NotificationDelivery] = @json.from_json(
    parse_console_json(
      match reads {
        Some(batch) => batch.read("/v1/notifications/operator/deliveries")
        None =>
          request(
            "GET", endpoint, "/v1/notifications/operator/deliveries", token,
          )
      },
    ),
  )
  records.map(delivery => {
    delivery_id: delivery.delivery_id,
    notification_id: delivery.notification_id,
    channel: delivery.channel,
    state: delivery.state,
    attempt_count: delivery.attempt_count,
    updated_unix_ms: delivery.updated_unix_ms,
    last_error_code: delivery.last_error_code.unwrap_or(""),
  })
}

///|
fn retry_notification_deliveries(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard !model.demo_mode &&
    model.console.operator_authenticated &&
    !model.console.loading &&
    model.console.route == Alerts &&
    model.console.notification_deliveries is None &&
    model.console_read_groups.get(AlertsReads) == Some(ReadReady) else {
    return (model, @rabbita.none)
  }
  let read_id = random_identifier("notification-deliveries")
  let groups = model.console_read_groups.copy()
  groups[AlertsReads] = ReadRefreshing(read_id)
  let cmd = @rabbita.perform(
    result => emit(Outcome(NotificationDeliveriesRetried(read_id, result))),
    async fn() noraise {
      Ok(load_notification_delivery_rows(model.endpoint, model.credential)) catch {
        error => Err(http_status_is(error, 401))
      }
    },
  )
  ({ ..model, console_read_groups: groups, }, cmd)
}

///|
fn apply_notification_delivery_retry(
  model : AppModel,
  read_id : String,
  result : Result[Array[@ui.NotificationDeliveryRow], Bool],
) -> (AppModel, @rabbita.Cmd) {
  guard model.console.operator_authenticated &&
    model.console_read_groups.get(AlertsReads) == Some(ReadRefreshing(read_id)) else {
    return (model, @rabbita.none)
  }
  match result {
    Err(true) => (console_session_lost(model), @rabbita.none)
    Ok(_) | Err(false) => {
      let groups = model.console_read_groups.copy()
      groups[AlertsReads] = ReadReady
      let deliveries = match result {
        Ok(rows) => Some(rows)
        Err(_) => None
      }
      (
        {
          ..model,
          console_read_groups: groups,
          console: { ..model.console, notification_deliveries: deliveries, },
        },
        @rabbita.none,
      )
    }
  }
}
