///|
test "operator receives GPU details without a navigation or a change to node status" {
  let initial = deferred_read_test_model(Nodes)
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let fixture = notification_contract_fixture()
  let event = {
    ..fixture.event,
    code: "GpuNonServingProcess",
    parameters: {
      "node_ref": "compute-a",
      "service": "Image",
      "gpu_pid": "4321",
      "memory_mib": "120",
    },
  }
  let row = decode_operator_alert(
    Json({ ..fixture, lifecycle: Unread, event, }),
  )
  let message = Outcome(OperatorAlertsPolled(0L, "rev1", Some([row])))
  let (updated, _) = update_live(initial, message, emit)
  assert_eq(updated.console.gpu_alert_revision, Some("rev1"))
  assert_eq(updated.console.overview.alerts, 1)
  assert_eq(updated.console.route, Nodes)
  let rendered = @ui.render(updated.console)
  assert_true(rendered.contains("Image · PID 4321 · 120 MiB"))
  assert_true(rendered.contains("compute-a"))
  let acknowledged = {
    ..row,
    lifecycle: Acknowledged,
    generation: row.generation + 1L,
  }
  let (acked, _) = update_live(
    updated,
    Outcome(OperatorAlertsPolled(0L, "rev2", Some([acknowledged]))),
    emit,
  )
  let (late, _) = update_live(acked, message, emit)
  assert_eq(late.console.gpu_alert_revision, Some("rev2"))
  assert_false(@ui.render(late.console).contains("PID 4321"))
  let (failed, _) = update_live(
    late,
    Outcome(OperatorAlertsPolled(0L, "rev3", None)),
    emit,
  )
  assert_eq(failed.console.gpu_alert_revision, Some("rev2"))
  assert_false(failed.console.cluster_snapshot_stale)
  let (signed_out, _) = update_live(
    console_session_lost(initial),
    message,
    emit,
  )
  assert_true(signed_out.console.notifications.is_empty())
}

///|
test "only fresh compute cards show the leader from the authenticated snapshot" {
  let hb = node_row_heartbeat("compute-a", declared_memory_mib=65536)
  let observations = node_observation_fixture([hb])
  let snapshot = {
    ..observations,
    nodes: [
      {
        ..observations.nodes[0],
        gpu_leader: Some({
          service: "TextService",
          memory_mib: 52759,
          available: true,
        }),
      },
    ],
  }
  let node = build_node_rows(snapshot, node_row_telemetry([]), None, English)[0]
  let base = deferred_read_test_model(Nodes)
  let state = { ..base.console, nodes: [node], locale: English, }
  for route in [@ui.OperatorRoute::Nodes, Overview] {
    let page = { ..state, route, }
    assert_true(@ui.render(page).contains("TextService · 51.5 GiB"))
    assert_false(
      @ui.render({ ..page, cluster_snapshot_stale: true, }).contains(
        "TextService",
      ),
    )
    assert_false(
      @ui.render({ ..page, nodes: [{ ..node, accelerators: [], }], }).contains(
        "TextService",
      ),
    )
  }
}
