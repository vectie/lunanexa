///|
test "operator overview accepts the wire format, rolls back only a fresh idle pair" {
  let q : @ui.InferenceQueue = @json.from_json(
    parse_console_json(
      (
        #|{"active":0,"waiting":0,"release":{"current":"fast","alternate":"previous","phase":"ready","nodes":"cluster A","lanes":8,"context_tokens":524288,"shared_kv":true,"operation":"rollback","updated":"1798033272650"}}
      ),
    ),
  )
  let r = q.release.unwrap()
  let m = deferred_read_test_model(Overview)
  let model = {
    ..m,
    console: {
      ..m.console,
      loading: false,
      cluster_snapshot_stale: false,
      overview: { ..m.console.overview, inference_queue: Some(q), },
    },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let html = @ui.render({ ..model.console, locale: English, })
  assert_true(html.contains("Roll back to previous"))
  assert_true(html.contains("Confirm restart"))
  let (pending, _) = update(model, Console(ChangeRuntimeRelease(r)), emit)
  assert_true(pending.console.loading)
  let (blocked, _) = update(
    model,
    Console(ChangeRuntimeRelease({ ..r, current: "stale", })),
    emit,
  )
  assert_false(blocked.console.loading)
  let (rejected, _) = update(
    pending,
    RuntimeReleaseSubmitted(model.credential, false),
    emit,
  )
  assert_false(rejected.console.loading)
  assert_true(rejected.console.error_message is Some(_))
  let (ok, _) = update(
    pending,
    RuntimeReleaseSubmitted(model.credential, true),
    emit,
  )
  assert_false(ok.console.loading)
  for phase in ["loading", "recovering", "checking", "offline", "failed"] {
    let view = { ..r, phase, operation: "none", }
    let disabled = @ui.render({
      ..model.console,
      locale: English,
      overview: {
        ..model.console.overview,
        inference_queue: Some({ ..q, release: Some(view), }),
      },
    })
    assert_false(disabled.contains("Confirm restart"))
    if phase == "loading" {
      assert_true(disabled.contains("<progress"))
    }
  }
}

///|
test "returning to overview reads queue immediately, discards interrupted visits" {
  let base = deferred_read_test_model(Nodes)
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (first, _) = update_live(base, Console(Navigate(Overview)), emit)
  guard first.console.queue_read is Some(id) else {
    fail("missing overview read")
  }
  let (next, _) = update_live(first, Console(Navigate(Nodes)), emit)
  assert_true(next.console.queue_read is None)
  let (again, _) = update_live(next, Console(Navigate(Overview)), emit)
  let (stale, _) = update_live(
    again,
    Outcome(OverviewQueueLoaded(id, None)),
    emit,
  )
  assert_true(stale == again)
  guard again.console.queue_read is Some(current) else {
    fail("missing read after returning")
  }
  let (done, _) = update_live(
    again,
    Outcome(OverviewQueueLoaded(current, None)),
    emit,
  )
  assert_true(done.console.queue_read is None)
}
