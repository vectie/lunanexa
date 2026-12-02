///|
extern "js" fn install_service_deadline_fixture(
  stalled : String,
  status : Int32,
  before_headers : Bool,
) -> (Bool) -> String =
  #| (stalled, status, beforeHeaders) => {
  #|   const original = {fetch: globalThis.fetch, timer: globalThis.setTimeout};
  #|   const calls = [], waits = [];
  #|   let aborts = 0;
  #|   globalThis.setTimeout = (callback, ms) => {
  #|     if (ms !== 10000 && ms !== 20000) return original.timer(callback, ms);
  #|     waits.push(ms);
  #|     return original.timer(callback, 0);
  #|   };
  #|   globalThis.fetch = async (url, options) => {
  #|     const path = new URL(url).pathname;
  #|     calls.push(options.method + " " + path);
  #|     if (path !== stalled || !options.signal) throw new Error("unexpected request");
  #|     const hang = () => new Promise((_, reject) => {
  #|       options.signal.addEventListener("abort", () => {
  #|         aborts++;
  #|         reject(new DOMException("fixture cancelled", "AbortError"));
  #|       }, {once: true});
  #|     });
  #|     if (beforeHeaders) return hang();
  #|     return {status, ok: status < 300, text: hang};
  #|   };
  #|   return restore => {
  #|     if (restore) {
  #|       globalThis.fetch = original.fetch;
  #|       globalThis.setTimeout = original.timer;
  #|     }
  #|     return JSON.stringify({calls, waits, aborts});
  #|   };
  #| }

///|
#derive(FromJson)
priv struct ServiceDeadlineTrace {
  calls : Array[String]
  waits : Array[Int32]
  aborts : Int32
}

///|
test "delivery progress keeps refreshing through a launch-option failure" {
  let operation : @enterprise_ui.DeliveryView = {
    operation_id: "delivery-fixture",
    project_id: "project-fixture",
    kind: "Workspace",
    template_id: "template-fixture",
    template_version: "1",
    node_count: 1,
    stage: "StartingWorkspace",
    generation: 3L,
    cache_hit: false,
    transferred_bytes: 0L,
    total_bytes: None,
    failure_code: None,
    expires_at_ms: 99999L,
    can_manage: true,
  }
  let panel = {
    ..@enterprise_ui.default_delivery_panel(),
    operations: [operation],
    error: Some("Launch options unavailable"),
  }
  assert_true(delivery_progress_pending(panel, DesktopIde))
  assert_false(delivery_progress_pending(panel, Models))
  assert_false(
    delivery_progress_pending({ ..panel, operations_stale: true, }, DesktopIde),
  )
  assert_false(
    delivery_progress_pending(
      { ..panel, operations: [{ ..operation, stage: "Ready", }], },
      DesktopIde,
    ),
  )
}

///|
async test "opening a company application settles a stalled receipt without navigating or replaying" {
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  let path = "/v1/portal/self/client-handoffs"
  let inspect = install_service_deadline_fixture(path, 200, false)
  defer ignore(inspect(true))
  let model = {
    ..gateway_auth_test_model(),
    endpoint: "https://service-deadline.invalid",
    token: "lnxs_fixture",
    portal: {
      ..@enterprise_ui.demo_state(),
      route: DesktopIde,
      locale: English,
    },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (pending, _) = update(model, Portal(LaunchDesktopClient), emit)
  let (id, _) = pending.pending_application_launch.unwrap()
  assert_true(pending.portal.loading)
  let error = try request_desktop_handoff(pending, id) catch {
    error => error.to_string()
  } noraise {
    _ => fail("the stalled receipt cannot open the application")
  }
  assert_true(error.contains("Request timed out"))
  let (settled, _) = complete_application_launch(pending, id, Err(error), emit)
  assert_true(settled.pending_application_launch is None)
  assert_false(settled.portal.loading)
  assert_eq(settled.portal.desktop_client, model.portal.desktop_client)
  assert_true(
    settled.portal.error_message
    .unwrap()
    .contains("Opening the application timed out"),
  )
  let trace : ServiceDeadlineTrace = @json.from_json(
    @json.parse(inspect(false)),
  )
  assert_eq(trace.calls, ["POST " + path])
  assert_eq(trace.waits, [20000])
  assert_eq(trace.aborts, 1)
}

///|
async test "machine access refresh settles stalls and preserves known HTTP refusals" {
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  let path = "/v1/machine-access/self"
  let model = {
    ..gateway_auth_test_model(),
    endpoint: "https://service-deadline.invalid",
    token: "lnxs_fixture",
    portal: {
      ..@enterprise_ui.demo_state(),
      route: MachineAccess,
      locale: English,
    },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  for
    (status, before_headers, message) in [
      (200, true, "Request timed out"),
      (401, false, "HTTP 401"),
      (403, false, "HTTP 403"),
    ] {
    let inspect = install_service_deadline_fixture(path, status, before_headers)
    defer ignore(inspect(true))
    let (pending, _) = refresh_machine_access(model, emit)
    assert_true(pending.portal.machine_access.refreshing)
    let error = try request_machine_access(pending) catch {
      error => error.to_string()
    } noraise {
      _ => fail("expected machine access deadline")
    }
    assert_true(error.contains(message))
    let (settled, _) = apply_machine_access_refresh(pending, Err(error), emit)
    assert_false(settled.portal.machine_access.refreshing)
    if status == 401 {
      assert_true(settled.connecting)
      assert_eq(settled.token, "")
    } else {
      assert_eq(settled.token, model.token)
      assert_true(
        settled.portal.machine_access.machines ==
        model.portal.machine_access.machines,
      )
      assert_true(settled.portal.machine_access.refresh_error is Some(_))
    }
    let trace : ServiceDeadlineTrace = @json.from_json(
      @json.parse(inspect(false)),
    )
    assert_eq(trace.calls, ["GET " + path])
    assert_eq(trace.waits, [10000])
    assert_eq(trace.aborts, 1)
  }
}
