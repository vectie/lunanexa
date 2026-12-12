///|
test "refreshing a same-name replacement drops the previous restore confirmation" {
  let previous = {
    ..company_model_action_fixture("reserved", "Running"),
    restore: Some({ target: "original", revision: "a", }),
  }
  let current = {
    ..previous,
    restore: Some({ target: "original", revision: "b", }),
  }
  let panel = {
    ..@enterprise_ui.default_delivery_panel(),
    external_model: Some(previous),
    external_start_confirmation: true,
  }
  assert_true(
    company_models_update(panel, Some(previous), [previous]).external_start_confirmation,
  )
  assert_false(
    company_models_update(panel, Some(current), [current]).external_start_confirmation,
  )
  let (updated, message) = company_model_action_observation(
    [current],
    Some({
      service_id: current.service_id,
      expected_state: "Running",
      expected_model: Some("original"),
      kind: StaleRelease,
    }),
    true,
    English,
  )
  assert_true(updated == [current])
  assert_true(message.unwrap().contains("Review"))
}
