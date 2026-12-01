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
      demo_mode: false,
      connecting: true,
      clock_generation: 7L,
      global_policy_generation: 4L,
      global_max_output_units: 1024,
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
  let policy = @settings.public_settings_view(
    @settings.default_global_admin_settings(),
  )
  let (changed, _) = update(previous, TokenChanged("NEW-TEST-ONLY"), emit)
  assert_eq(changed.workbench.files, previous.workbench.files)
  assert_eq(changed.workbench.receipt, "")
  assert_eq(changed.workbench.output_text, "")
  assert_eq(changed.workbench.usage.requests_used, 0)
  assert_true(changed.workbench.allowed_models.is_empty())
  assert_true(changed.workbench.lease is None)
  let (connecting, _) = update(changed, Connect, emit)
  assert_true(connecting.connecting)
  let success = WorkspaceLoaded(contract, policy, ["text.default"])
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
  let policy = @settings.public_settings_view(
    @settings.default_global_admin_settings(),
  )
  let denied = { ..contract, authorized: false, readiness: AccessUnavailable, }
  let (loaded, _) = update(
    connecting,
    Outcome(
      ConnectionBoundOutcome(
        connecting.clock_generation,
        WorkspaceLoaded(denied, policy, ["text.default"]),
      ),
    ),
    emit,
  )
  assert_true(loaded.workbench.lease is None)
  assert_true(loaded.workbench.allowed_models.is_empty())
  assert_false(@workbench_ui.can_send(loaded.workbench))
  assert_eq(loaded.workbench.files, connecting.workbench.files)
}
