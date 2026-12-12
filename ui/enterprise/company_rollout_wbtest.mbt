///|
#warnings("-alert_unstable")
test "company rollout shows progress until the runtime can be verified" {
  let status : CompanyRolloutStatus = {
    service_id: "service-1",
    node_ids: ["node-1"],
    occupied: [],
    retiring: false,
    can_restore: true,
    active_model: "qwen4-35b-a3b",
    candidate: Some({
      candidate_ref: "candidate-1",
      node_id: "node-1",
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
  assert_false(ready.contains("class=\"deployment-fill\""))
}
