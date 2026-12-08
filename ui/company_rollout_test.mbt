///|
test "company rollout shows progress until the runtime can be verified" {
  let status : @ui.CompanyRolloutStatus = {
    service_id: "service-1",
    node_ids: ["node-1"],
    active_model: "qwen4-35b-a3b",
    candidate: Some({
      assignment_id: "candidate-1",
      node_id: "node-1",
      template: { template_id: "qwen4", version: "v2", },
      model_alias: "qwen4-35b-a3b",
      artifact_digest: "sha256:" + "a".repeat(64),
      created_unix_ms: 0L,
      verified_instance_id: None,
    }),
    candidate_state: "Starting",
    templates: [],
  }
  let panel : @ui.CompanyRolloutPanel = {
    service_id: status.service_id,
    status: Some(status),
    request_id: "read-1",
    request: Some(Poll),
    node_id: "node-1",
    template: "qwen4@v2",
    switched: false,
    error: None,
  }
  let state = { ..console_state(Deployments), company_rollout: Some(panel), }
  let starting = @ui.render(state)
  assert_true(starting.contains("Starting runtime…"))
  assert_true(starting.contains("class=\"company-rollout-fill\""))
  assert_true(starting.contains("Stop candidate"))
  let ready = @ui.render({
    ..state,
    company_rollout: Some({
      ..panel,
      request: None,
      status: Some({ ..status, candidate_state: "ReadyForTest", }),
    }),
  })
  assert_true(ready.contains("Test inference"))
  assert_false(ready.contains("class=\"company-rollout-fill\""))
}
