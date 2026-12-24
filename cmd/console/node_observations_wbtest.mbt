///|
fn observe_console_poll_requests(
  status : Int32,
  node_body : String,
) -> (Bool) -> String {
  let restore = @fixture.save(["fetch"])
  let calls : Array[@js.Value] = []
  fn fetch(url : String, options : @js.Value) -> @js.Value {
    let target = @web.url(url)
    guard @web.field(target, "origin")
      is ("https://node-observations.test" | "https://legacy-controller.test") else {
      return @fixture.reject("unexpected fixture origin")
    }
    let path = @web.field(target, "pathname")
    calls.push(@web.value(path))
    guard @web.field(options, "method") == "GET" &&
      @web.field(@web.get(options, "headers"), "Authorization") ==
      "Bearer operator-fixture" else {
      return @fixture.reject("unexpected fixture request")
    }
    match path {
      "/mana/v1/operator/node-observations" => @fixture.reply(status, node_body)
      "/mana/v1/telemetry" =>
        @fixture.reply(200, "{\"samples\":[],\"benchmark_summaries\":[]}")
      _ => @fixture.reply(200, "[]")
    }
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
async test "cluster poll uses controller observations through the existing same-origin request cadence" {
  notification_fetch_mutex.acquire()
  defer notification_fetch_mutex.release()
  let hb = {
    ..node_row_heartbeat("node-a", declared_memory_mib=65536),
    timestamp_unix_ms: 30000L,
    running_deployments: ["deployment-a"],
  }
  let snapshot = node_observation_fixture([hb], observed_unix_ms=50000L)
  let stale = {
    ..snapshot,
    nodes: [{ heartbeat: hb, observed_state: Unreachable, gpu_leader: None, }],
  }
  let assignment : @ui.DeploymentRow = {
    assignment_id: "signed-assignment-a",
    deployment_id: "deployment-a",
    desired: Ready,
    observed: Ready,
    transition: None,
    placement_reason: "node-a · #1",
    rollout_active: false,
    model_digest: "fixture-digest",
    node_id: "node-a",
    resource_owner: "",
  }
  let managed = {
    ..assignment,
    assignment_id: "service:adopted",
    observed: Stopped,
  }
  let base = deferred_read_test_model(Deployments)
  let model = {
    ..base,
    endpoint: "https://node-observations.test/mana",
    credential: "operator-fixture",
    cluster_poll_generation: 9L,
    console: { ..base.console, deployments: [assignment, managed], },
  }
  let inspect = observe_console_poll_requests(200, Json(stale).stringify())
  defer ignore(inspect(true))
  let outcome = read_cluster_poll(model, 9L)
  guard outcome is ClusterPolled(9L, rows, [], observed, None) else {
    fail("cluster poll did not use the controller observation")
  }
  assert_eq(rows[0].state, Unreachable)
  assert_eq(observed, stale)
  assert_eq(
    rows[0].last_seen,
    heartbeat_age_label(model.console.locale, 20000L),
  )
  assert_eq(
    @json.parse(inspect(false)),
    Json([
      "/mana/v1/operator/node-observations", "/mana/v1/storage-nodes", "/mana/v1/telemetry",
    ]),
  )
  assert_eq(
    assignment_observed_deployment_state("node-a", "deployment-a", Some(stale)),
    Pending,
  )
  assert_eq(
    assignment_observed_deployment_state(
      "node-a",
      "deployment-a",
      Some(snapshot),
    ),
    Ready,
  )
  assert_eq(
    assignment_observed_deployment_state("node-a", "deployment-a", None),
    Pending,
  )
  assert_eq(
    assignment_observed_deployment_state(
      "node-a",
      "not-yet-started",
      Some(snapshot),
    ),
    Preparing,
  )
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (applied, _) = update_live(model, Outcome(outcome), emit)
  assert_eq(applied.console.deployments[0].observed, Pending)
  assert_true(@ui.render(applied.console).contains("Status unconfirmed"))
  assert_eq(applied.console.deployments[1], managed)
  let (recovered, _) = update_live(
    applied,
    Outcome(ClusterPolled(9L, rows, [], snapshot, None)),
    emit,
  )
  assert_eq(recovered.console.deployments[0].observed, Ready)
  let (unavailable, _) = update_live(
    recovered,
    Outcome(ClusterPollFailed(9L, false)),
    emit,
  )
  assert_eq(unavailable.console.deployments[0].observed, Pending)
  assert_eq(unavailable.console.deployments[1], managed)
}

///|
async test "a controller without node observations cannot report live capacity and a 401 still expires the session" {
  notification_fetch_mutex.acquire()
  defer notification_fetch_mutex.release()
  let model = {
    ..deferred_read_test_model(Nodes),
    endpoint: "https://legacy-controller.test/mana",
    credential: "operator-fixture",
  }
  for (status, unauthorized) in [(404, false), (401, true)] {
    let inspect = observe_console_poll_requests(status, "")
    defer ignore(inspect(true))
    guard read_cluster_poll(model, 10L) is ClusterPollFailed(10L, expired) else {
      fail("missing or denied node observation was used as live evidence")
    }
    assert_eq(expired, unauthorized)
    assert_eq(
      @json.parse(inspect(false)),
      Json(["/mana/v1/operator/node-observations"]),
    )
  }
}
