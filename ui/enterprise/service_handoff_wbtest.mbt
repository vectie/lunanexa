///|
test "partial and unavailable model services retain their reference and expose a bounded handoff" {
  let base = default_state(1000L)
  for status in ["Partial", "Unavailable"] {
    let service : ExternalModelServiceView = {
      service_id: "existing-service",
      model_alias: "model.chat",
      state: status,
      can_stop: true,
      ready: false,
      context_window_tokens: Some(524288),
      connection: None,
      can_switch: false,
      restore: None,
      transition: None,
    }
    let state = {
      ..base,
      route: Models,
      deliveries: {
        ..base.deliveries,
        loaded: true,
        external_model: Some(service),
      },
    }
    let html = render(state)
    assert_true(html.contains("Copy service reference"))
    assert_true(html.contains("platform operator"))
    assert_true(html.contains("<h2>model.chat</h2>"))
    assert_false(html.contains("Create API key"))
    assert_false(html.contains("Test model.chat"))
    assert_true(
      html.contains(
        if status == "Partial" {
          "Service not ready"
        } else {
          "Service status unavailable"
        },
      ),
    )
    assert_false(html.contains("Partially stopped"))
    let overview = render({ ..state, route: Overview, })
    if status == "Partial" {
      assert_true(overview.contains("Service not ready"))
    }
    assert_true(overview.contains("View service"))
    assert_eq(
      state.deliveries.external_model.unwrap().service_id,
      "existing-service",
    )
  }
}

///|
test "MaaS displays accepted progress and avoids duplicate lifecycle buttons" {
  let base = demo_state()
  let now = model_service_browser_time()
  for
    (kind, observed, active, status, start, stop) in [
      ("Starting", "Stopped", true, "Starting…", false, true),
      ("Stopping", "Running", true, "Stopping…", false, false),
      ("Starting", "Stopped", false, "Start unconfirmed", true, false),
      ("Stopping", "Running", false, "Stop unconfirmed", false, true),
      ("Stopping", "Partial", false, "Stop unconfirmed", false, true),
    ] {
    let service : ExternalModelServiceView = @json.from_json({
      "service_id": "company-model",
      "model_alias": "model.chat",
      "state": observed,
      "can_stop": true,
      "ready": observed == "Running",
      "transition": {
        "kind": kind,
        "deadline_unix_ms": (if active { now + 60000L } else { now - 1L }).to_string(),
      },
    })
    assert_eq(service.state, observed)
    assert_eq(service.ready, observed == "Running")
    let panel = { ..base.deliveries, external_model: Some(service), }
    let page = render({ ..base, route: Models, deliveries: panel, })
    assert_true(page.contains(status))
    assert_eq(page.contains("class=\"deployment-track\""), active)
    let membership = { ..base.membership.unwrap(), roles: [Developer], }
    let member_page = render({
      ..base,
      route: Models,
      deliveries: panel,
      membership: Some(membership),
    })
    assert_false(
      member_page.contains(">Stop service<") ||
      member_page.contains(">Start service<"),
    )
    assert_false(member_page.contains("Test connection"))
    assert_eq(page.contains(">Start service<"), start)
    assert_eq(page.contains(">Stop service<"), stop)
    assert_eq(page.contains("Copy service reference"), !active)
  }
}
