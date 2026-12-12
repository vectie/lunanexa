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
  assert_true(serving.contains("Switched. Test the public connection"))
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
