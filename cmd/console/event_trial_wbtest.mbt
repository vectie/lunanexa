///|
test "event form uses Beijing time independently of browser timezone" {
  assert_eq(event_time_ms("2026-10-25T00:00"), "1792857600000")
  assert_eq(event_local_time("1792857600000"), "2026-10-25T00:00")
  assert_eq(event_time_ms("invalid"), "")
  let draft = {
    ..@ui.empty_event_trial_panel().draft,
    starts: "2026-10-24T09:00",
    expires: "2026-10-25T23:59",
    model: "text.default",
    nodes: ["a", "b", "c", "d"],
  }
  let policy = event_draft_policy(draft)
  assert_true(policy.valid())
  assert_false(policy.registration_open)
  assert_eq(policy.maximum_users, 30)
  assert_eq(policy.per_node_concurrency, 0)
  assert_eq(policy.input_budget(), 8192)
  assert_eq(policy.output_budget(), 8192)
  assert_eq(
    event_draft_policy({ ..draft, max_output_tokens: "16384", }).output_budget(),
    16384,
  )
  assert_eq(
    event_draft_policy({ ..draft, max_input_bytes: "32768", }).input_budget(),
    32768,
  )
  assert_eq(event_draft_policy(draft).event_id, policy.event_id)
  let ongoing = event_draft_policy({
    ..draft,
    expires: "",
    maximum_users: "0",
    maximum_requests: "0",
  })
  assert_true(ongoing.valid())
  assert_eq(ongoing.expires_unix_ms, 0L)
  assert_eq(ongoing.grant_expires(1000L), 604801000L)
}

///|
test "event policy sampling cannot stall account or lease reads" {
  assert_false(
    console_read_group_paths(AccessReads, "").contains(
      "/v1/accounts/event-trials",
    ),
  )
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let lease = deferred_read_test_model(Leases)
  let (ignored, _) = update_live(lease, Console(ReadEventTrials), emit)
  assert_true(ignored == lease)
  let model = deferred_read_test_model(Users)
  let (fetching, _) = update_live(model, Console(ReadEventTrials), emit)
  guard fetching.console.event_trial.read is Fetching(id) else {
    fail("missing event read")
  }
  let (stale, _) = update_live(
    fetching,
    Outcome(EventTrialsRead("prior", Err(true))),
    emit,
  )
  assert_true(stale == fetching)
  let (loaded, _) = update_live(
    fetching,
    Outcome(EventTrialsRead(id, Ok([]))),
    emit,
  )
  assert_true(loaded.console.event_trial.events == Some([]))
  assert_true(loaded.console_read_groups == model.console_read_groups)
}
