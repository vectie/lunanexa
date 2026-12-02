///|
fn ready_connection_fixture(
  now : Int64,
) -> (AppModel, @workspace.WorkspaceSelfContract) {
  let workbench = demo_workbench_state(now, English, "text.default").update(
    DraftChanged("private browser draft"),
  )
  let lease = workbench.lease.unwrap()
  (
    {
      endpoint: "https://controller.example",
      scoped_token: "TEST-ONLY",
      subject_ref: lease.subject_ref,
      company: None,
      demo_mode: false,
      connecting: true,
      clock_generation: 7L,
      workbench: {
        ..workbench,
        output_text: "previous output",
        receipt: "previous receipt",
      },
    },
    {
      version: @workspace.contract_version,
      subject_ref: lease.subject_ref,
      user: {
        version: @workspace.contract_version,
        user_id: "user-fixture",
        subject_ref: lease.subject_ref,
        display_name: "Fixture",
        email: "fixture@example.invalid",
        state: UserActive,
        created_unix_ms: now,
        last_active_unix_ms: None,
        identity_receipt: "identity-fixture",
      },
      access_grants: [],
      leases: [lease],
      active_lease: Some(lease),
      authorized: true,
      readiness: WorkspaceReady,
    },
  )
}

///|
test "changing the connection preserves drafts and ignores an older connect result" {
  let (previous, contract) = ready_connection_fixture(current_unix_ms())
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (changed, _) = update(previous, TokenChanged("NEW-TEST-ONLY"), emit)
  assert_eq(changed.workbench.files, previous.workbench.files)
  assert_eq(changed.workbench.receipt, "")
  assert_eq(changed.workbench.output_text, "")
  assert_eq(changed.workbench.usage.requests_used, 0)
  assert_true(changed.workbench.allowed_models.is_empty())
  assert_true(changed.workbench.lease is None)
  let (connecting, _) = update(changed, Connect, emit)
  assert_true(connecting.connecting)
  let success = WorkspaceLoaded(contract, ["text.default"])
  for outcome in [success, PublicFailure(WorkspaceLoadUnavailable, "", true)] {
    let (ignored, _) = update(
      connecting,
      Outcome(ConnectionBoundOutcome(previous.clock_generation, outcome)),
      emit,
    )
    assert_true(ignored == connecting)
  }
  let (loaded, _) = update(
    connecting,
    Outcome(ConnectionBoundOutcome(connecting.clock_generation, success)),
    emit,
  )
  assert_false(loaded.connecting)
  assert_true(@workbench_ui.lease_ready(loaded.workbench))
}

///|
test "a denied workspace response cannot make a stale active lease runnable" {
  let (connecting, contract) = ready_connection_fixture(current_unix_ms())
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let denied = { ..contract, authorized: false, readiness: AccessUnavailable, }
  let (loaded, _) = update(
    connecting,
    Outcome(
      ConnectionBoundOutcome(
        connecting.clock_generation,
        WorkspaceLoaded(denied, ["text.default"]),
      ),
    ),
    emit,
  )
  assert_true(loaded.workbench.lease is None)
  assert_true(loaded.workbench.allowed_models.is_empty())
  assert_false(@workbench_ui.can_send(loaded.workbench))
  assert_eq(loaded.workbench.files, connecting.workbench.files)
}

///|
test "refreshing the workspace releases stale authority even after a temporary failure" {
  let (fixture, _) = ready_connection_fixture(current_unix_ms())
  let previous = { ..fixture, connecting: false, }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  assert_true(@workbench_ui.can_send(previous.workbench))
  let (refreshing, _) = update(previous, Connect, emit)
  assert_true(refreshing.connecting)
  assert_true(refreshing.workbench.lease is None)
  assert_true(refreshing.workbench.allowed_models.is_empty())
  let (failed, _) = update(
    refreshing,
    Outcome(
      ConnectionBoundOutcome(
        refreshing.clock_generation,
        PublicFailure(PublicDetail("ServiceUnavailable", "", true), "", false),
      ),
    ),
    emit,
  )
  assert_false(failed.connecting)
  assert_false(@workbench_ui.can_send(failed.workbench))
  assert_eq(failed.workbench.files, previous.workbench.files)
  assert_eq(
    failed.workbench.usage.requests_used,
    previous.workbench.usage.requests_used,
  )
  assert_eq(failed.workbench.usage.requests_limit, 0)
  let (retry, _) = update(failed, Connect, emit)
  assert_true(retry.connecting)
}

///|
extern "js" fn install_workbench_connection_fetch(
  body : String,
) -> (Bool) -> String =
  #| body => {
  #|   const original = globalThis.fetch;
  #|   const calls = [];
  #|   globalThis.fetch = async (url, options) => {
  #|     const path = new URL(url).pathname;
  #|     calls.push(options.method + ' ' + path);
  #|     if (path === '/v1/workspace/self') return {ok: true, text: async () => body};
  #|     return {ok: false, status: 503, text: async () => '{}' };
  #|   };
  #|   return restore => {
  #|     if (restore) globalThis.fetch = original;
  #|     return calls.join('\n');
  #|   };
  #| }

///|
async test "workspace refresh reads only the authorization that controls the send action" {
  let (model, contract) = ready_connection_fixture(current_unix_ms())
  let working = { ..model, connecting: false, }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  workbench_browser_fixture_mutex.acquire()
  defer workbench_browser_fixture_mutex.release()
  for authorized in [false, true] {
    let contract = if authorized {
      contract
    } else {
      { ..contract, authorized: false, readiness: AccessUnavailable, }
    }
    guard Json(contract) is Object(fields) else {
      fail("expected workspace projection object")
    }
    fields["allowed_models"] = Json(["text.default"])
    let inspect = install_workbench_connection_fetch(Json(fields).stringify())
    defer ignore(inspect(true))
    let (refreshing, _) = update(working, Connect, emit)
    let outcome = read_workspace_outcome(refreshing)
    let (loaded, _) = update(
      refreshing,
      Outcome(ConnectionBoundOutcome(refreshing.clock_generation, outcome)),
      emit,
    )
    assert_eq(inspect(false), "GET /v1/workspace/self")
    assert_false(loaded.connecting)
    assert_eq(@workbench_ui.can_send(loaded.workbench), authorized)
    assert_eq(loaded.workbench.files, model.workbench.files)
  }
}
