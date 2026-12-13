///|
test "notification reads follow the selected company and fail independently" {
  let portal = @enterprise_ui.demo_state()
  let first = portal.organizations[0]
  let second = {
    ..first,
    organization: { ..first.organization, organization_id: "company-b", },
    membership: {
      ..first.membership,
      organization_id: "company-b",
      tenant_ref: "tenant-b",
    },
  }
  let model = {
    ..gateway_auth_test_model(),
    token: "lnxs_fixture",
    portal: {
      ..portal,
      route: Overview,
      organizations: [first, second],
      inbox_status: Idle,
      notification_preferences_status: Idle,
    },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  assert_true(
    update(model, Portal(RefreshNotifications(Inbox)), emit).0 == model,
  )
  let (loading, _) = update(model, Portal(Navigate(Notifications)), emit)
  assert_true(loading.portal.inbox_status == Loading)
  assert_true(loading.portal.notification_preferences_status == Loading)
  let prefs = scoped_outcome(
    loading,
    NotificationPreferencesLoaded(Err("HTTP 503"), None),
  )
  let inbox = scoped_outcome(
    loading,
    NotificationInboxLoaded(Ok(portal.notifications), None),
  )
  let (failed, _) = update(loading, prefs, emit)
  assert_true(failed.portal.inbox_status == Loading)
  assert_true(failed.portal.notification_preferences_status == Unavailable)
  let (loaded, _) = update(failed, inbox, emit)
  assert_true(loaded.portal.inbox_status == Ready)
  assert_true(loaded.portal.notifications == portal.notifications)
  let (retrying, _) = update(
    loaded,
    Portal(RefreshNotifications(Preferences)),
    emit,
  )
  assert_true(retrying.portal.notification_preferences_status == Loading)
  assert_true(retrying.portal.inbox_status == Ready)
  assert_true(
    update(retrying, Portal(RefreshNotifications(Preferences)), emit).0 ==
    retrying,
  )
  let (switched, _) = update(
    retrying,
    Portal(SelfService(SelectOrganization("company-b"))),
    emit,
  )
  assert_true(switched.portal.inbox_status == Idle)
  assert_true(switched.portal.notification_preferences_status == Idle)
  assert_true(switched.portal.notifications.is_empty())
  assert_true(update(switched, inbox, emit).0 == switched)
  assert_true(update(switched, prefs, emit).0 == switched)
}

///|
fn install_notification_receipt_fixture(
  path : String,
  organization : String,
  read_json : String,
) -> (Bool) -> String {
  let restore = @fixture.save(["fetch"])
  let calls : Array[@js.Value] = []

  fn fetch(url : String, options : @js.Value) -> @js.Value {
    let target = @web.url(url)
    let route = @web.field(target, "pathname")
    let verb = @web.field(options, "method")
    let headers = @web.get(options, "headers")
    let scope = @web.field(headers, "X-LunaNexa-Organization")
    guard scope == organization &&
      (route == path || route.has_prefix(path + "/")) else {
      return @fixture.reject("Unexpected notification scope")
    }
    calls.push(
      @web.obj({
        "method": @web.value(verb),
        "path": @web.value(route),
        "body": @fixture.body(options),
      }),
    )
    if verb != "GET" {
      return @fixture.reject("Connection closed after sending request")
    }
    @fixture.reply(200, read_json)
  }
  @fixture.set("fetch", @web.value(fetch))
  fn read(finished : Bool) -> String {
    if finished {
      restore()
    }
    @web.stringify(@web.as_array(calls))
  }
  read
}

///|
async test "a lost inbox write is checked once against the same company before another write" {
  let portal = @enterprise_ui.demo_state()
  let previous = portal.notifications[0]
  let id = previous.event.notification_id
  let generation = previous.generation
  let model = {
    ..gateway_auth_test_model(),
    token: "lnxs_fixture",
    portal: { ..portal, route: Notifications, loading: true, },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let request = Portal(MarkNotificationRead(id, generation))
  assert_true(
    update(model, Portal(MarkNotificationRead(id, generation + 1L)), emit).0 ==
    model,
  )
  let (pending, _) = update(model, request, emit)
  assert_true(pending.portal.inbox_status == Saving)
  assert_true(update(pending, request, emit).0 == pending)
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  for committed in [true, false] {
    let decoded = if committed {
      { ..previous, lifecycle: Read, generation: generation + 1L, }
    } else {
      previous
    }
    let inspect = install_notification_receipt_fixture(
      "/v1/notifications/self",
      portal.selected_organization_id.unwrap(),
      Json([decoded]).stringify(),
    )
    defer ignore(inspect(true))
    let result = submit_notification_read(pending, id, generation)
    let (completed, _) = update(pending, scoped_outcome(pending, result), emit)
    assert_true(completed.portal.loading)
    assert_true(completed.portal.notifications == [decoded])
    assert_true(
      completed.portal.inbox_status ==
      (if committed { Ready } else { Unconfirmed }),
    )
    assert_true(
      update(completed, request, emit).0.portal.inbox_status ==
      (if committed { Ready } else { Saving }),
    )
    guard @json.parse(inspect(false))
      is [
        {
          "method": "POST",
          "body": { "expected_generation": String(sent), .. },
          ..
        },
        { "method": "GET", "path": "/v1/notifications/self", .. },
      ] else {
      fail("expected one mutation and one inbox read")
    }
    assert_eq(sent, generation.to_string())
  }
}

///|
async test "email changes preserve other delivery settings and reconcile a lost reply" {
  let portal = @enterprise_ui.demo_state()
  let existing : @notifications.NotificationPreferenceView = {
    topic: LeaseLifecycle,
    channels: [InApp, Webhook, Email],
    minimum_severity: Warning,
    updated_unix_ms: 17L,
  }
  let portal = {
    ..portal,
    route: Notifications,
    notification_preferences: [existing],
  }
  let model = { ..gateway_auth_test_model(), token: "lnxs_fixture", portal, }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let request = Portal(SetNotificationEmail(LeaseLifecycle, false))
  let (pending, _) = update(model, request, emit)
  assert_true(pending.portal.notification_preferences_status == Saving)
  assert_true(update(pending, request, emit).0 == pending)
  assert_true(pending.portal.inbox_status == Ready)
  let intended = email_preference(
    portal.notification_preferences,
    LeaseLifecycle,
    false,
  )
  assert_true(intended.channels == [InApp, Webhook])
  assert_true(intended.minimum_severity == Warning)
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  let inspect = install_notification_receipt_fixture(
    "/v1/notifications/self/preferences",
    portal.selected_organization_id.unwrap(),
    Json([intended]).stringify(),
  )
  defer ignore(inspect(true))
  let result = submit_notification_email(pending, intended, false)
  let (completed, _) = update(pending, scoped_outcome(pending, result), emit)
  assert_true(completed.portal.notification_preferences_status == Ready)
  assert_true(completed.portal.notification_preferences == [intended])
  guard @json.parse(inspect(false))
    is [
      {
        "method": "PUT",
        "body": {
          "channels": ["InApp", "Webhook"],
          "minimum_severity": "Warning",
          ..
        },
        ..
      },
      { "method": "GET", .. },
    ] else {
    fail("expected one saved preference and one preference read")
  }
}
