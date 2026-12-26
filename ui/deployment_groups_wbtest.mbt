///|
test "deployment family comes from artifact identity and preserves company ownership" {
  let base = demo_state()
  let known = { ..base.models[0], model_id: "incoai-glm-5.3-flash-dflash2", }
  let row = {
    ..base.deployments[0],
    deployment_id: "qwen-is-just-a-service-name",
    model_digest: known.artifact_digest,
    node_id: "node-owned",
    resource_owner: "tenant-owned",
  }
  let state = {
    ..base,
    route: Deployments,
    models: [known],
    deployments: [row],
  }
  assert_eq(deployment_model_id(state, row), known.model_id)
  let html = render(state)
  assert_true(html.contains("GLM 5.3"))
  assert_true(html.contains("Company reservation"))
  assert_true(html.contains("node-owned"))
  assert_true(html.contains(row.assignment_id))
  assert_false(html.contains("Stop…"))
  let unknown = { ..row, model_digest: "unmatched", }
  assert_eq(deployment_model_id(state, unknown), "")
  assert_true(
    render({ ..state, deployments: [unknown], }).contains("Unidentified model"),
  )
}

///|
test "pool picker groups only available models by family and numeric generation" {
  let pool = decode_model_pool_view({
    "adopted": true,
    "active": true,
    "generation": Json(1L),
    "model": "qwen3.8-b",
    "models": ["qwen3.6-a", "qwen3.8-b"],
    "replicas": [],
  })
  let html = render({
    ..demo_state(),
    route: Deployments,
    model_pool: { ..empty_model_pool_panel(), read: Ready, view: Some(pool), },
  })
  assert_true(html.contains("<optgroup label=\"Qwen 3.8\">"))
  assert_true(
    html.find("<optgroup label=\"Qwen 3.8\">").unwrap() <
    html.find("<optgroup label=\"Qwen 3.6\">").unwrap(),
  )
  assert_false(html.contains("<optgroup label=\"GLM"))
  assert_true(html.contains("<summary>高级设置</summary>"))
  assert_true(html.contains("<details class=\"pool-deployment-settings\">"))
  assert_true(html.contains("服务未就绪"))
}

///|
#warnings("-alert_unstable")
test "stopped managed service offers start as a normal action while stop stays destructive" {
  let base = demo_state().deployments[0]
  let stopped = {
    ..base,
    assignment_id: "service:existing-service",
    observed: Stopped,
  }
  let start = deployment_item(ChineseSimplified, stopped, None).render_to_string()
  assert_true(start.contains("class=\"primary-button\""))
  assert_true(start.contains(">启动</button>"))
  assert_false(start.contains("danger-secondary"))
  let running = { ..stopped, observed: Ready, }
  let stop = deployment_item(ChineseSimplified, running, None).render_to_string()
  assert_true(stop.contains("class=\"danger-secondary\""))
  assert_true(stop.contains(">停止…</button>"))
  let assignment = { ..stopped, assignment_id: "assignment:old", }
  let legacy = deployment_item(ChineseSimplified, assignment, None).render_to_string()
  assert_false(legacy.contains(">启动</button>"))
  assert_false(legacy.contains(">停止…</button>"))
}

///|
#warnings("-alert_unstable")
test "managed status distinguishes unknown observations from commanded stop" {
  let row = {
    ..demo_state().deployments[0],
    assignment_id: "service:existing-service",
    desired: Stopped,
    observed: Preparing,
  }
  let unknown = deployment_item(English, row, None).render_to_string()
  assert_true(unknown.contains("Status unconfirmed"))
  assert_true(unknown.contains("Stop requested"))
  assert_true(unknown.contains(">Refresh</button>"))
  assert_false(unknown.contains(">Stop…</button>"))
  assert_false(unknown.contains(">Start</button>"))
  let still_running = deployment_item(
    English,
    { ..row, observed: Ready, },
    None,
    busy=true,
  ).render_to_string()
  assert_true(still_running.contains("Still running"))
  assert_true(still_running.contains("Stop requested"))
  assert_true(still_running.contains("disabled"))
  let not_ready = deployment_item(
    English,
    { ..row, desired: Ready, observed: Degraded, },
    None,
  ).render_to_string()
  assert_true(not_ready.contains("Not ready"))
  let stopping = deployment_item(English, { ..row, observed: Degraded, }, None).render_to_string()
  assert_true(stopping.contains("Stop unconfirmed"))
}

///|
#warnings("-alert_unstable")
test "managed transitions preserve stop during startup and expose refresh after the deadline" {
  let row = {
    ..demo_state().deployments[0],
    assignment_id: "service:existing-service",
    desired: Ready,
    observed: Degraded,
    transition: Some({ kind: Starting, deadline_unix_ms: 600000L, }),
  }
  let starting = deployment_item(
    ChineseSimplified,
    row,
    None,
    now_unix_ms=420000L,
  ).render_to_string()
  assert_true(starting.contains(">启动中 · 420 s<"))
  assert_true(starting.contains("class=\"deployment-track\""))
  assert_true(starting.contains(">停止…</button>"))
  assert_false(starting.contains(">启动</button>"))
  let start_unconfirmed = deployment_item(
    ChineseSimplified,
    row,
    None,
    now_unix_ms=600000L,
  ).render_to_string()
  assert_true(start_unconfirmed.contains(">启动未确认<"))
  assert_true(start_unconfirmed.contains(">刷新</button>"))
  let stopped = {
    ..row,
    desired: Stopped,
    transition: Some({ kind: Stopping, deadline_unix_ms: 600000L, }),
  }
  let stopping = deployment_item(
    ChineseSimplified,
    stopped,
    None,
    now_unix_ms=420000L,
  ).render_to_string()
  assert_true(stopping.contains(">停止中 · 420 s<"))
  assert_false(stopping.contains(">停止…</button>"))
  let stop_unconfirmed = deployment_item(
    ChineseSimplified,
    stopped,
    None,
    now_unix_ms=600000L,
  ).render_to_string()
  assert_true(stop_unconfirmed.contains(">停止未确认<"))
  assert_true(stop_unconfirmed.contains(">刷新</button>"))
}
