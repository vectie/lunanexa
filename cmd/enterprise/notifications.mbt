///|
fn AppModel::can_read_notifications(self : AppModel) -> Bool {
  !self.demo_mode &&
  !self.connecting &&
  self.token != "" &&
  self.portal.route == Notifications &&
  self.portal.membership.map_or(false, membership => membership.active) &&
  @enterprise_ui.selected_organization_header(self.portal) is Some(_)
}

///|
async fn notification_inbox_result(
  model : AppModel,
  read? : String,
) -> Outcome noraise {
  let result = Ok(
    @json.from_json(@json.parse(model.request("GET", "/v1/notifications/self"))),
  ) catch {
    error => Err(error.to_string())
  }
  NotificationInboxLoaded(result, read)
}

///|
async fn notification_preferences_result(
  model : AppModel,
  desired? : (@notifications.NotificationTopic, Bool),
) -> Outcome noraise {
  let result = Ok(
    @json.from_json(
      @json.parse(model.request("GET", "/v1/notifications/self/preferences")),
    ),
  ) catch {
    error => Err(error.to_string())
  }
  NotificationPreferencesLoaded(result, desired)
}

///|
fn refresh_notification_section(
  model : AppModel,
  section : @enterprise_ui.NotificationSection,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.can_read_notifications() else { return (model, @rabbita.none) }
  let portal = match section {
    Inbox if !(model.portal.inbox_status is (Loading | Saving)) =>
      { ..model.portal, inbox_status: Loading, }
    Preferences if !(model.portal.notification_preferences_status
      is (Loading | Saving)) =>
      { ..model.portal, notification_preferences_status: Loading, }
    _ => return (model, @rabbita.none)
  }
  let cmd = @rabbita.perform(result => emit(scoped_outcome(model, result)), async fn() noraise {
    match section {
      Inbox => notification_inbox_result(model)
      Preferences => notification_preferences_result(model)
    }
  })
  ({ ..model, portal, }, cmd)
}

///|
fn notification_read(
  model : AppModel,
  notification_id : String,
  generation : Int64,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.portal.route == Notifications &&
    model.portal.inbox_status is (Ready | Unconfirmed) &&
    model.portal.notifications
    .iter()
    .find_first(record => {
      record.event.notification_id == notification_id &&
      record.generation == generation &&
      record.lifecycle == Unread
    })
    is Some(record) else {
    return (model, @rabbita.none)
  }
  if model.demo_mode {
    let updated = {
      ..record,
      lifecycle: Read,
      generation: generation + 1L,
      updated_unix_ms: current_unix_ms(),
    }
    return (
      {
        ..model,
        portal: {
          ..model.portal,
          notifications: replace_notification(
            model.portal.notifications,
            updated,
          ),
        },
      },
      @rabbita.none,
    )
  }
  guard model.can_read_notifications() else { return (model, @rabbita.none) }
  let cmd = @rabbita.perform(result => emit(scoped_outcome(model, result)), async fn() noraise {
    submit_notification_read(model, notification_id, generation)
  })
  ({ ..model, portal: { ..model.portal, inbox_status: Saving, }, }, cmd)
}

///|
async fn submit_notification_read(
  model : AppModel,
  notification_id : String,
  generation : Int64,
) -> Outcome noraise {
  try {
    let response = model.request(
      "POST",
      "/v1/notifications/self/\{notification_id}:read",
      body="{\"expected_generation\":\"\{generation}\"}",
    )
    NotificationRead(@json.from_json(@json.parse(response)))
  } catch {
    error if error.to_string().contains("HTTP 401") =>
      NotificationInboxLoaded(Err(error.to_string()), None)
    _ => notification_inbox_result(model, read=notification_id)
  }
}

///|
fn email_preference(
  preferences : Array[@notifications.NotificationPreferenceView],
  topic : @notifications.NotificationTopic,
  enabled : Bool,
) -> @notifications.NotificationPreferenceView {
  let previous = preferences.iter().find_first(pref => pref.topic == topic)
  let channels : Array[@notifications.NotificationChannel] = previous.map_or(
    [InApp],
    pref => pref.channels.filter(channel => channel != Email),
  )
  if enabled {
    channels.push(Email)
  }
  {
    topic,
    channels,
    minimum_severity: previous.map_or(Information, pref => pref.minimum_severity),
    updated_unix_ms: current_unix_ms(),
  }
}

///|
fn change_notification_email(
  model : AppModel,
  topic : @notifications.NotificationTopic,
  enabled : Bool,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.portal.route == Notifications &&
    model.portal.notification_preferences_status is (Ready | Unconfirmed) else {
    return (model, @rabbita.none)
  }
  let updated = email_preference(
    model.portal.notification_preferences,
    topic,
    enabled,
  )
  if model.demo_mode {
    return (
      {
        ..model,
        portal: {
          ..model.portal,
          notification_preferences: replace_notification_preference(
            model.portal.notification_preferences,
            updated,
          ),
        },
      },
      @rabbita.none,
    )
  }
  guard model.can_read_notifications() else { return (model, @rabbita.none) }
  let cmd = @rabbita.perform(result => emit(scoped_outcome(model, result)), async fn() noraise {
    submit_notification_email(model, updated, enabled)
  })
  (
    {
      ..model,
      portal: { ..model.portal, notification_preferences_status: Saving, },
    },
    cmd,
  )
}

///|
async fn submit_notification_email(
  model : AppModel,
  updated : @notifications.NotificationPreferenceView,
  enabled : Bool,
) -> Outcome noraise {
  try {
    let body = Json({
      "topic": updated.topic.to_json(),
      "channels": Json(updated.channels),
      "minimum_severity": updated.minimum_severity.to_json(),
    }).stringify()
    let response = model.request(
      "PUT",
      "/v1/notifications/self/preferences",
      body~,
    )
    NotificationPreferenceUpdated(@json.from_json(@json.parse(response)))
  } catch {
    error if error.to_string().contains("HTTP 401") =>
      NotificationPreferencesLoaded(Err(error.to_string()), None)
    _ =>
      notification_preferences_result(model, desired=(updated.topic, enabled))
  }
}

///|
fn apply_notification_inbox(
  model : AppModel,
  result : Result[Array[@notifications.NotificationRecord], String],
  read : String?,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.portal.inbox_status is (Loading | Saving) else {
    return (model, @rabbita.none)
  }
  let portal = match result {
    Ok(notifications) => {
      let missing_change = notifications.any(record => {
        Some(record.event.notification_id) == read && record.lifecycle == Unread
      })
      {
        ..model.portal,
        notifications,
        inbox_status: if missing_change {
          Unconfirmed
        } else {
          Ready
        },
      }
    }
    Err(error) if model.token.has_prefix("lnxs_") && error.contains("HTTP 401") =>
      return update(model, Outcome(Failed(model.portal.locale, error)), emit)
    Err(_) => { ..model.portal, notifications: [], inbox_status: Unavailable, }
  }
  ({ ..model, portal, }, @rabbita.none)
}

///|
fn apply_notification_preferences(
  model : AppModel,
  result : Result[Array[@notifications.NotificationPreferenceView], String],
  desired : (@notifications.NotificationTopic, Bool)?,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.portal.notification_preferences_status is (Loading | Saving) else {
    return (model, @rabbita.none)
  }
  let portal = match result {
    Ok(notification_preferences) => {
      let missing_change = match desired {
        Some((topic, enabled)) =>
          notification_preferences.any(pref => {
            pref.topic == topic && pref.channels.contains(Email)
          }) !=
          enabled
        None => false
      }
      {
        ..model.portal,
        notification_preferences,
        notification_preferences_status: if missing_change {
          Unconfirmed
        } else {
          Ready
        },
      }
    }
    Err(error) if model.token.has_prefix("lnxs_") && error.contains("HTTP 401") =>
      return update(model, Outcome(Failed(model.portal.locale, error)), emit)
    Err(_) =>
      {
        ..model.portal,
        notification_preferences: [],
        notification_preferences_status: Unavailable,
      }
  }
  ({ ..model, portal, }, @rabbita.none)
}
