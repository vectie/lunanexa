///|
extern "js" fn install_workbench_deadline_fetch(
  trial : Bool,
  stalled_path : String,
  phase : String,
) -> (Bool) -> String =
  #| (trial, stalledPath, phase) => {
  #|   const origin = "https://workbench-timeout.invalid";
  #|   const original = {
  #|     fetch: globalThis.fetch, set: globalThis.setTimeout, clear: globalThis.clearTimeout,
  #|     location: Object.getOwnPropertyDescriptor(globalThis, "location")
  #|   };
  #|   const calls = [], waits = [], active = new Set();
  #|   let aborted = 0;
  #|   if (trial) Object.defineProperty(globalThis, "location", {
  #|     configurable: true, value: {origin, pathname: "/user/workbench/", href: origin + "/user/workbench/?trial=1"}
  #|   });
  #|   globalThis.setTimeout = (callback, delay) => {
  #|     waits.push(delay);
  #|     const timer = original.set(callback, 0);
  #|     active.add(timer);
  #|     return timer;
  #|   };
  #|   globalThis.clearTimeout = timer => {
  #|     active.delete(timer);
  #|     return original.clear(timer);
  #|   };
  #|   globalThis.fetch = async (url, options) => {
  #|     const target = new URL(url);
  #|     if (target.origin !== origin) throw new Error("unexpected request");
  #|     const path = target.pathname;
  #|     calls.push(options.method + " " + path);
  #|     if (!options.signal) throw new Error("workbench request has no deadline");
  #|     const hang = () => new Promise((_, reject) => {
  #|       options.signal.addEventListener("abort", () => {
  #|         aborted++;
  #|         reject(new DOMException("test timeout", "AbortError"));
  #|       }, {once: true});
  #|     });
  #|     if (path === stalledPath) {
  #|       if (phase === "headers") return hang();
  #|       if (phase === "denied") return {ok: false, status: 401, text: hang};
  #|       return {ok: true, status: 200, text: hang};
  #|     }
  #|     let body = {};
  #|     if (path.endsWith("/auth/session")) {
  #|       body = {session_token: "lnxs_fixture", csrf_token: "fixture", expires_unix_ms: String(Date.now() + 60000)};
  #|     } else if (path.endsWith("/v1/portal/self/models")) {
  #|       body = [{alias_name: "text.default", minimum_memory_mib: 8192}];
  #|     }
  #|     return {ok: true, status: 200, text: async () => JSON.stringify(body)};
  #|   };
  #|   return restore => {
  #|     if (restore) {
  #|       for (const timer of active) original.clear(timer);
  #|       globalThis.fetch = original.fetch;
  #|       globalThis.setTimeout = original.set;
  #|       globalThis.clearTimeout = original.clear;
  #|       if (original.location) Object.defineProperty(globalThis, "location", original.location);
  #|       else delete globalThis.location;
  #|     }
  #|     return JSON.stringify({calls, waits, active: active.size, aborted});
  #|   };
  #| }

///|
#derive(FromJson)
priv struct DeadlineFetchLog {
  calls : Array[String]
  waits : Array[Int32]
  active : Int32
  aborted : Int32
}

///|
async test "workbench connection recovers from stalled response headers or body" {
  let (fixture, _) = ready_connection_fixture(current_unix_ms())
  let model = {
    ..fixture,
    endpoint: "https://workbench-timeout.invalid",
    connecting: false,
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  workbench_browser_fixture_mutex.acquire()
  defer workbench_browser_fixture_mutex.release()
  for
    (trial, path, phase, code, denied) in [
      (
        false, "/v1/workspace/self", "headers", "WorkbenchConnectionTimedOut", false,
      ),
      (
        false, "/v1/workspace/self", "body", "WorkbenchConnectionTimedOut", false,
      ),
      (true, "/user/auth/session", "body", "WorkbenchConnectionTimedOut", false),
      (true, "/user/auth/session", "denied", "Unauthenticated", true),
    ] {
    let probe = install_workbench_deadline_fetch(trial, path, phase)
    defer ignore(probe(true))
    let model = if trial {
      { ..model, endpoint: model.endpoint + "/user", }
    } else {
      model
    }
    let (connecting, _) = update(model, Connect, emit)
    assert_true(connecting.connecting)
    let outcome = read_workspace_outcome(connecting)
    guard outcome is PublicFailure(PublicDetail(actual, _, _), _, stale) else {
      fail("expected a bounded connection failure")
    }
    assert_eq(actual, code)
    assert_eq(stale, denied)
    let (settled, _) = update(
      connecting,
      Outcome(ConnectionBoundOutcome(connecting.clock_generation, outcome)),
      emit,
    )
    assert_false(settled.connecting)
    assert_eq(settled.workbench.files, model.workbench.files)
    assert_eq(
      settled.workbench.usage.requests_used,
      model.workbench.usage.requests_used,
    )
    assert_false(@workbench_ui.can_send(settled.workbench))
    assert_true(update(settled, Connect, emit).0.connecting)
    let notice = settled.workbench.error_message.unwrap()
    assert_eq(notice.contains("Sign in again"), denied)
    assert_eq(notice.contains("timed out"), !denied)
    let log : DeadlineFetchLog = @json.from_json(@json.parse(probe(false)))
    assert_eq(log.calls, ["GET \{path}"])
    assert_eq(log.waits, [workbench_read_timeout_ms])
    assert_eq(log.aborted, 1)
    assert_eq(log.active, 0)
  }
}

///|
async test "workbench send timeout keeps its deadline and never repeats the workload" {
  let (fixture, _) = ready_connection_fixture(current_unix_ms())
  let model = {
    ..fixture,
    endpoint: "https://workbench-timeout.invalid",
    connecting: false,
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  workbench_browser_fixture_mutex.acquire()
  defer workbench_browser_fixture_mutex.release()
  for
    (trial, path, runtime_ms) in [
      (false, "/v1/workloads", 30000),
      (true, "/user/v1/portal/self/trial/workloads", 120000),
    ] {
    let probe = install_workbench_deadline_fetch(trial, path, "body")
    defer ignore(probe(true))
    let model = if trial {
      { ..model, endpoint: model.endpoint + "/user", }
    } else {
      model
    }
    let (sending, _) = update(model, Workbench(SendRequest), emit)
    assert_true(sending.workbench.loading)
    let outcome = send_workload_outcome(sending)
    assert_true(
      outcome
      is PublicFailure(
        PublicDetail("WorkbenchWorkloadUnconfirmed", _, false),
        "",
        false,
      ),
    )
    let message = Outcome(
      ConnectionBoundOutcome(
        sending.clock_generation,
        DraftBoundOutcome(
          sending.workbench.draft_import_generation,
          InputBoundOutcome(sending.workbench.draft_revision, outcome),
        ),
      ),
    )
    let (edited, _) = update(
      sending,
      Workbench(DraftChanged("new private draft")),
      emit,
    )
    let (settled, _) = update(edited, message, emit)
    assert_false(settled.workbench.loading)
    assert_eq(settled.workbench.files, edited.workbench.files)
    assert_eq(settled.workbench.usage, model.workbench.usage)
    assert_eq(settled.workbench.output_text, "")
    assert_eq(settled.workbench.receipt, "")
    assert_true(
      settled.workbench.error_message.unwrap().contains("may have completed"),
    )
    assert_true(update(settled, Connect, emit).0.connecting)
    let (switched, _) = update(sending, TokenChanged("NEW-FIXTURE-ONLY"), emit)
    assert_true(update(switched, message, emit).0 == switched)
    let log : DeadlineFetchLog = @json.from_json(@json.parse(probe(false)))
    assert_eq(log.calls.filter(call => call.has_prefix("POST ")), [
      "POST \{path}",
    ])
    let send_timeout = log.waits.last().unwrap()
    assert_true(send_timeout > runtime_ms)
    assert_true(send_timeout <= runtime_ms + 10000)
    assert_eq(log.aborted, 1)
    assert_eq(log.active, 0)
  }
}
