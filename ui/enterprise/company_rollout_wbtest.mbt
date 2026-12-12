///|
#warnings("-alert_unstable")
test "company rollout shows progress until the runtime can be verified" {
  let status : CompanyRolloutStatus = {
    impact: None,
    recovery: None,
    service_id: "service-1",
    node_ids: ["node-1"],
    occupied: [],
    retiring: false,
    can_restore: true,
    active_model: "qwen4-35b-a3b",
    candidate: Some({
      candidate_ref: "candidate-1",
      node_id: "node-1",
      peer_node_id: None,
      model_alias: "qwen4-35b-a3b",
      created_unix_ms: 0L,
    }),
    candidate_state: "Starting",
    templates: [],
  }
  let panel : CompanyRolloutPanel = {
    service_id: status.service_id,
    status: Some(status),
    request_id: "read-1",
    request: Some(Poll),
    node_id: "node-1",
    template: "qwen4@v2",
    switched: false,
    error: None,
  }
  let base = demo_state()
  let service : ExternalModelServiceView = @json.from_json({
    "service_id": status.service_id,
    "can_stop": false,
    "can_switch": true,
    "model_alias": "original",
    "ready": false,
    "state": "Stopped",
  })
  let state = {
    ..base,
    route: Models,
    company_rollout: Some(panel),
    deliveries: { ..base.deliveries, external_model: Some(service), },
  }
  let membership = { ..state.membership.unwrap(), roles: [Developer], }
  assert_false(
    render({ ..state, membership: Some(membership), }).contains(
      "Stop candidate",
    ),
  )
  assert_true(state.update(Navigate(AccountAccess)).company_rollout is None)
  assert_true(
    state.update(SelfService(SelectOrganization("other"))).company_rollout
    is None,
  )
  let starting = render(state)
  let after = render({
    ..state,
    company_rollout: Some({
      ..panel,
      switched: true,
      request: None,
      status: Some({
        ..status,
        candidate: None,
        recovery: Some({
          previous_model: "prior",
          restored: 2,
          failed: 1,
          idle: 3,
          unknown: 1,
          complete: false,
          mean_ms: 1210,
        }),
      }),
    }),
  })
  assert_true(after.contains("Previous users back · 2/7"))
  assert_true(after.contains("No calls 3"))
  assert_true(starting.contains("Starting runtime…"))
  assert_true(starting.contains("class=\"deployment-fill\""))
  assert_true(starting.contains("Stop candidate"))
  let ready = render({
    ..state,
    company_rollout: Some({
      ..panel,
      request: None,
      status: Some({ ..status, candidate_state: "ReadyForTest", }),
    }),
  })
  assert_true(ready.contains("Test inference"))
  let verified = render({
    ..state,
    company_rollout: Some({
      ..panel,
      request: None,
      status: Some({
        ..status,
        active_model: "previous",
        candidate_state: "Verified",
        impact: Some({
          "qwen4-35b-a3b": { covered: 1, missing: 1, unknown: 1, projects: [], },
        }),
      }),
    }),
  })
  assert_true(verified.contains("previous → qwen4-35b-a3b"))
  assert_true(verified.contains("1 covered · 1 need a key · 1 unknown"))
  assert_false(ready.contains("class=\"deployment-fill\""))
  let switched = {
    ..state,
    company_rollout: Some({
      ..panel,
      switched: true,
      request: None,
      status: Some({ ..status, candidate: None, candidate_state: "None", }),
    }),
  }
  let pending = render(switched)
  assert_true(pending.contains("Refresh connection status"))
  assert_false(pending.contains("Deploy candidate"))
  assert_false(pending.contains("Switched. Test"))
  let serving = render({
    ..switched,
    deliveries: {
      ..state.deliveries,
      external_model: Some({
        ..service,
        model_alias: status.active_model,
        ready: true,
        state: "Running",
      }),
    },
  })
  assert_true(serving.contains("Create API key"))
  assert_false(serving.contains("on the model card"))
  let exhausted = {
    ..state.api_keys[0],
    allowed_models: [status.active_model],
    maximum_requests: 1L,
    consumed_requests: 1L,
  }
  assert_true(
    render({ ..state, api_keys: [exhausted], }).contains(
      "You will need a matching key",
    ),
  )
}

///|
test "preflight selects only a single fitting node and forgets an invalidated choice" {
  let status : CompanyRolloutStatus = decode_company_rollout({
    "service_id": "company",
    "node_ids": ["a", "b"],
    "occupied": ["a"],
    "retiring": false,
    "can_restore": true,
    "active_model": "original",
    "candidate_state": "Empty",
    "candidate": null,
    "templates": [
      {
        "template_id": "t",
        "version": "v",
        "model_alias": "next",
        "memory_mib": 2048,
        "artifact_bytes": "1048576",
        "targets": [
          { "node_id": "a", "fit": "Interrupt", "cached": false },
          {
            "node_id": "b",
            "fit": "Available",
            "cached": true,
            "previous_seconds": 104,
          },
        ],
      },
    ],
  })
  let panel : CompanyRolloutPanel = {
    service_id: "company",
    status: Some(status),
    request_id: "",
    request: None,
    node_id: "",
    template: "t@v",
    switched: false,
    error: None,
  }
  let ready = panel.select_target()
  assert_eq(ready.node_id, "b")
  let busy = { ..ready, status: Some({ ..status, occupied: ["a", "b"], }), }
  assert_eq(busy.select_target().node_id, "")
  assert_true(busy.available().is_empty())
  assert_true({ ..ready, template: "changed", }.available().is_empty())
  let pair = {
    ..status.templates[0],
    targets: Some([
      {
        node_id: "a",
        peer_node_id: Some("b"),
        fit: "Available",
        cached: true,
        previous_seconds: None,
      },
    ]),
  }
  let paired = { ..status, templates: [pair], occupied: [], }
  let selected = { ..panel, status: Some(paired), }.select_target()
  assert_eq(selected.node_id, "a")
  assert_eq(placement_name("a", Some("b")), "a + b")
  for denied in [{ ..paired, occupied: ["b"], }, { ..paired, node_ids: ["a"], }] {
    assert_true({ ..selected, status: Some(denied), }.available().is_empty())
  }
}
