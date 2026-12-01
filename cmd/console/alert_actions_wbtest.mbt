///|
extern "js" fn mock_alert_action(
  post_status : Int32,
  post_body : String,
  read_status : Int32,
  read_body : String,
) -> (Bool) -> String =
  #| (postStatus, postBody, readStatus, readBody) => {
  #|   const previous = globalThis.fetch;
  #|   const prefetched = globalThis.__lunanexaGetCache;
  #|   globalThis.__lunanexaGetCache = {
  #|     "https://alert-action-fixture.invalid/v1/notifications/operator": Promise.resolve("[]")
  #|   };
  #|   const requests = [];
  #|   globalThis.fetch = async (url, options) => {
  #|     const target = new URL(url);
  #|     if (target.origin !== "https://alert-action-fixture.invalid") return previous(url, options);
  #|     if (!options.signal) throw new Error("missing alert request timeout");
  #|     requests.push({method: options.method, path: target.pathname, body: options.body ? JSON.parse(options.body) : null});
  #|     const [status, body] = options.method === "POST" ? [postStatus, postBody] : [readStatus, readBody];
  #|     if (!status) throw new Error("response lost");
  #|     return { ok: status === 200, status, text: async () => body };
  #|   };
  #|   return restore => {
  #|     if (restore) {
  #|       globalThis.fetch = previous;
  #|       globalThis.__lunanexaGetCache = prefetched;
  #|     }
  #|     return JSON.stringify(requests);
  #|   };
  #| }

///|
async test "alert actions validate the receipt and query only incident rows after reply loss" {
  notification_fetch_mutex.acquire()
  defer notification_fetch_mutex.release()
  let endpoint = "https://alert-action-fixture.invalid"
  let original = notification_contract_fixture()
  let notification_id = original.event.notification_id
  let unchanged = Json([original]).stringify()
  let updated = { ..original, generation: original.generation + 1L, }
  let until = original.updated_unix_ms + 3600000L
  guard { ..updated, assigned_to: Some("fixture-operator"), }.to_json()
    is Object(fields) else {
    fail("expected alert object")
  }
  fields["assigned_to_me"] = Json(true)
  let cases : Array[(AlertAction, String, Json)] = [
    (
      AcknowledgeIncident,
      "acknowledge",
      { ..updated, lifecycle: Acknowledged, }.to_json(),
    ),
    (AssignIncidentToSelf, "assign-self", Json::object(fields)),
    (
      SilenceIncidentUntil(until),
      "silence",
      { ..updated, silenced_until_unix_ms: Some(until), }.to_json(),
    ),
    (ResolveIncident, "resolve", { ..updated, lifecycle: Resolved, }.to_json()),
  ]
  for (action, suffix, updated) in cases {
    for lost in [false, true] {
      let inspect = mock_alert_action(
        if lost {
          0
        } else {
          200
        },
        updated.stringify(),
        200,
        Json([updated]).stringify(),
      )
      defer ignore(inspect(true))
      let received = submit_alert_action(
        endpoint,
        "fixture",
        notification_id,
        original.generation,
        action,
      )
      let expected = decode_operator_alert(updated)
      match received {
        AlertUpdated(record) => {
          assert_false(lost)
          assert_true(record == expected)
        }
        AlertsReconciled([record], confirmed=true) => {
          assert_true(lost)
          assert_true(record == expected)
        }
        _ => fail("alert action was not confirmed")
      }
      guard @json.parse(inspect(false)) is Array(requests) else {
        fail("missing transport fixture")
      }
      assert_eq(requests.length(), if lost { 2 } else { 1 })
      guard requests[0]
        is {
          "method": "POST",
          "path": String(path),
          "body": Object(payload),
          ..
        } else {
        fail("missing fenced write")
      }
      assert_eq(path, "/v1/notifications/operator/\{notification_id}:\{suffix}")
      assert_eq(
        payload.get("expected_generation"),
        Some(Json(original.generation)),
      )
      if action is SilenceIncidentUntil(until) {
        assert_eq(payload.get("silenced_until_unix_ms"), Some(Json(until)))
      }
      if lost {
        assert_true(
          requests[1]
          is { "method": "GET", "path": "/v1/notifications/operator", .. },
        )
      }
    }
  }
  for
    (post_status, read_status) in [
      (409, 200),
      (200, 200),
      (401, 200),
      (409, 401),
      (409, 503),
    ] {
    let inspect = mock_alert_action(
      post_status,
      original.to_json().stringify(),
      read_status,
      unchanged,
    )
    defer ignore(inspect(true))
    let result = submit_alert_action(
      endpoint,
      "fixture",
      notification_id,
      original.generation,
      ResolveIncident,
    )
    if post_status == 401 || read_status == 401 {
      assert_true(result is AlertSessionExpired)
    } else if read_status == 503 {
      assert_true(result is AlertReadFailed)
    } else {
      assert_true(result is AlertsReconciled([_], confirmed=false))
    }
    guard @json.parse(inspect(false)) is Array(requests) else {
      fail("missing write")
    }
    assert_eq(requests.length(), if post_status == 401 { 1 } else { 2 })
  }
}

///|
test "alert buttons are fenced during an action and reflect the current incident status" {
  let base = deferred_read_test_model(Alerts)
  let row = alerts_window_test_row(
    "fixture-alert",
    alerts_window_now_ms,
    Unread,
  )
  let model = {
    ..base,
    console: { ..base.console, notifications: [row], },
    console_read_groups: Map([(AlertsReads, ReadReady)]),
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let render = fn(state : AppModel, now : Int64) {
    @ui.interactive_view(
      state.console,
      emit.map(message => Console(message)),
      alerts_window=AllAlerts,
      now_unix_ms=now,
      page_read_state=console_page_read_state(state),
    ).render_to_string()
  }
  let request = Console(SilenceAlert(row.notification_id, row.generation))
  let (pending, _) = update_live(model, request, emit)
  let html = render(pending, alerts_window_now_ms)
  assert_false(pending.console.loading)
  assert_true(html.contains("Updating alert center"))
  for label in ["Acknowledge", "Assign to me", "Silence 1h", "Resolve"] {
    assert_true(html.contains("disabled>\{label}</button>"))
  }
  assert_true(
    update_live(
      pending,
      Console(ResolveAlert(row.notification_id, row.generation)),
      emit,
    ).0 ==
    pending,
  )
  guard pending.console_read_groups.get(AlertsReads) is Some(ReadRefreshing(id)) else {
    fail("expected alert action")
  }
  let until = alerts_window_now_ms + 3600000L
  let silenced = {
    ..row,
    silenced_until_unix_ms: Some(until),
    generation: row.generation + 1L,
  }
  let (done, _) = update_live(
    pending,
    Outcome(AlertActionFinished(id, AlertUpdated(silenced))),
    emit,
  )
  assert_true(render(done, alerts_window_now_ms).contains("Silenced until"))
  assert_false(render(done, until).contains("Silenced until"))
  let (unconfirmed, _) = update_live(
    pending,
    Outcome(AlertActionFinished(id, AlertsReconciled([row], confirmed=false))),
    emit,
  )
  assert_true(
    render(unconfirmed, alerts_window_now_ms).contains(
      "The latest status is shown below.",
    ),
  )
  assert_true(
    update_live(unconfirmed, request, emit).0.console_read_groups.get(
      AlertsReads,
    )
    is Some(ReadRefreshing(_)),
  )
  let (pending, _) = update_live(
    done,
    Console(ResolveAlert(row.notification_id, silenced.generation)),
    emit,
  )
  guard pending.console_read_groups.get(AlertsReads) is Some(ReadRefreshing(id)) else {
    fail("expected resolve")
  }
  let resolved = {
    ..silenced,
    lifecycle: Resolved,
    generation: silenced.generation + 1L,
    silenced_until_unix_ms: None,
  }
  let (closed, _) = update_live(
    pending,
    Outcome(AlertActionFinished(id, AlertUpdated(resolved))),
    emit,
  )
  assert_eq(closed.console.overview.alerts, 0)
  assert_true(
    render(closed, alerts_window_now_ms).contains("disabled>Resolve</button>"),
  )
  assert_true(
    update_live(
      closed,
      Console(ResolveAlert(row.notification_id, resolved.generation)),
      emit,
    ).0 ==
    closed,
  )
}
