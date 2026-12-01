///|
extern "js" fn mock_notification_reads(
  outbox_status : Int32,
  alerts_json : String,
) -> () -> Unit =
  #| (outboxStatus, alertsJson) => {
  #|   const fetch = globalThis.fetch;
  #|   globalThis.fetch = async (url, options) => {
  #|     if (url === "https://notification-fixture.invalid/v1/notifications/operator") {
  #|       return { ok: true, status: 200, text: async () => alertsJson };
  #|     }
  #|     if (url === "https://notification-fixture.invalid/v1/notifications/operator/deliveries") {
  #|       return { ok: outboxStatus === 200, status: outboxStatus, text: async () => "[]" };
  #|     }
  #|     return fetch(url, options);
  #|   };
  #|   return () => { globalThis.fetch = fetch; };
  #| }

///|
fn notification_contract_fixture() -> @notifications.NotificationRecord {
  {
    event: {
      version: "test-v1",
      notification_id: "fixture-alert",
      deduplication_key: "fixture-dedup",
      source_receipt: "fixture-receipt",
      topic: ClusterHealth,
      code: "node.heartbeat_stale",
      severity: Warning,
      audience: PlatformOperators,
      title_key: "fixture-title",
      body_key: "fixture-body",
      parameters: { "node_ref": "fixture-node" },
      created_unix_ms: 1789808400000L,
      expires_unix_ms: None,
    },
    lifecycle: Unread,
    generation: 1L,
    assigned_to: None,
    acknowledged_by: None,
    acknowledged_unix_ms: None,
    silenced_until_unix_ms: None,
    resolved_by: None,
    resolved_unix_ms: None,
    updated_unix_ms: 1789808400000L,
  }
}

///|
let notification_fetch_mutex : @async.Mutex = Mutex()

///|
async test "notification read keeps incidents when the outbox fails and reports authentication separately" {
  notification_fetch_mutex.acquire()
  defer notification_fetch_mutex.release()
  let record = notification_contract_fixture()
  let endpoint = "https://notification-fixture.invalid"
  guard { ..record, assigned_to: Some("fixture-operator"), }.to_json()
    is Object(fields) else {
    fail("notification fixture must encode as an object")
  }
  fields["assigned_to_me"] = Json(true)
  let body = Json::array([Json::object(fields)]).stringify()
  for status in [200, 503, 404] {
    let restore = mock_notification_reads(status, body)
    defer restore()
    let read = load_console_alerts_reads(endpoint, "fixture")
    assert_eq(read.notifications[0].notification_id, "fixture-alert")
    assert_true(read.notifications[0].assigned_to_me)
    assert_eq(
      read.notification_deliveries,
      if status == 200 {
        Some([])
      } else {
        None
      },
    )
  }
  let restore = mock_notification_reads(401, body)
  defer restore()
  try ignore(load_console_alerts_reads(endpoint, "fixture")) catch {
    error => assert_true(http_status_is(error, 401))
  } noraise {
    _ =>
      fail("expired operator session was mistaken for a delivery read failure")
  }
}

///|
#warnings("-alert_unstable")
test "alert self assignment follows the current operator projection and generation" {
  let base = deferred_read_test_model(Alerts)
  let row = {
    ..alerts_window_test_row("fixture-alert", 1789808400000L, Unread),
    assigned_to: "platform-operator",
  }
  let model = {
    ..base,
    console: { ..base.console, notifications: [row], },
    console_read_groups: Map([(AlertsReads, ReadReady)]),
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let request = Console(AssignAlertToSelf(row.notification_id, row.generation))
  let (assigned, _) = update_live(model, request, emit)
  assert_false(assigned.console.loading)
  let (duplicate, cmd) = update_live(assigned, request, emit)
  assert_true(duplicate == assigned)
  debug_inspect(cmd, content="[]")
  let stale = Console(
    AssignAlertToSelf(row.notification_id, row.generation + 1L),
  )
  let (rejected, cmd) = update_live(model, stale, emit)
  assert_true(rejected == model)
  debug_inspect(cmd, content="[]")
  guard assigned.console_read_groups.get(AlertsReads)
    is Some(ReadRefreshing(id)) else {
    fail("assignment needs a scoped completion")
  }
  let (old, cmd) = update_live(
    assigned,
    Outcome(AlertActionFinished("older", AlertSessionExpired)),
    emit,
  )
  assert_true(old == assigned)
  debug_inspect(cmd, content="[]")
  let (core_refreshed, _) = update_live(
    assigned,
    Outcome(Loaded(base.console)),
    emit,
  )
  assert_eq(core_refreshed.console.notifications, [row])
  let result = {
    ..row,
    generation: row.generation + 1L,
    assigned_to: "fixture-operator",
    assigned_to_me: true,
  }
  let (own, cmd) = update_live(
    core_refreshed,
    Outcome(AlertActionFinished(id, AlertUpdated(result))),
    emit,
  )
  assert_false(own.console.loading)
  assert_true(own.console.notifications == [result])
  assert_eq(
    own.console.notification_deliveries,
    model.console.notification_deliveries,
  )
  debug_inspect(cmd, content="[]")
  let (ignored, cmd) = update_live(
    own,
    Console(AssignAlertToSelf(row.notification_id, result.generation)),
    emit,
  )
  assert_true(ignored == own)
  debug_inspect(cmd, content="[]")
  let html = @ui.interactive_view(
    own.console,
    emit.map(message => Console(message)),
  ).render_to_string()
  assert_true(html.contains(">Me</td>"))
  assert_true(html.contains("disabled>Assign to me</button>"))
  assert_false(html.contains("fixture-operator"))
  let (checking, _) = update_live(
    assigned,
    Outcome(AlertActionFinished(id, AlertReadFailed)),
    emit,
  )
  assert_true(checking.console_read_groups.get(AlertsReads) is None)
  let (blocked, cmd) = update_live(checking, request, emit)
  assert_true(blocked == checking)
  debug_inspect(cmd, content="[]")
  let (reloading, _) = update_live(checking, Console(RetryPageRead), emit)
  assert_true(
    reloading.console_read_groups.get(AlertsReads) is Some(ReadPending(_)),
  )
}

///|
#warnings("-alert_unstable")
test "outbox retry keeps the incident page visible and fences its response" {
  let base = deferred_read_test_model(Alerts)
  let incident = alerts_window_test_row("fixture-alert", 1789808400000L, Unread)
  let model = {
    ..base,
    console: {
      ..base.console,
      notifications: [incident],
      notification_deliveries: None,
    },
    console_read_groups: Map([(AlertsReads, ReadReady)]),
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let render = fn(model : AppModel) {
    @ui.interactive_view(
      model.console,
      emit.map(message => Console(message)),
      page_read_state=console_page_read_state(model),
    ).render_to_string()
  }
  let missing = render(model)
  assert_true(missing.contains("Could not load delivery records"))
  assert_true(missing.contains(">Retry</button>"))
  assert_true(missing.contains(">Acknowledge</button>"))
  assert_false(missing.contains("No outbound delivery records"))
  let retry = Console(RetryNotificationDeliveries)
  let (retrying, _) = update_live(model, retry, emit)
  guard retrying.console_read_groups.get(AlertsReads)
    is Some(ReadRefreshing(id)) else {
    fail("expected a scoped outbox read")
  }
  let loading = render(retrying)
  assert_true(loading.contains("Updating alert center"))
  assert_true(loading.contains(">Acknowledge</button>"))
  assert_true(loading.contains("disabled>Retry</button>"))
  let (duplicate, _) = update_live(retrying, retry, emit)
  assert_true(duplicate == retrying)
  let (stale, _) = update_live(
    retrying,
    Outcome(NotificationDeliveriesRetried("older-request", Err(true))),
    emit,
  )
  assert_true(stale == retrying)
  let (failure, _) = update_live(
    retrying,
    Outcome(NotificationDeliveriesRetried(id, Err(false))),
    emit,
  )
  assert_true(failure.console.notification_deliveries is None)
  assert_true(console_page_read_state(failure) is Ready)
  let (success, _) = update_live(
    retrying,
    Outcome(NotificationDeliveriesRetried(id, Ok([]))),
    emit,
  )
  assert_eq(success.console.notifications, [incident])
  assert_true(render(success).contains("No outbound delivery records"))
  let (expired, _) = update_live(
    retrying,
    Outcome(NotificationDeliveriesRetried(id, Err(true))),
    emit,
  )
  assert_false(expired.console.operator_authenticated)
}
