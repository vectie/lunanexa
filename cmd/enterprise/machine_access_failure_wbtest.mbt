///|
test "failed machine action leaves confirmation available for retry or cancellation" {
  let base = gateway_auth_test_model()
  let model = {
    ..base,
    token: "lnxs_fixture",
    portal: {
      ..base.portal,
      machine_access: {
        ..base.portal.machine_access,
        loading: true,
        confirmation_lease_ref: Some("machine-lease"),
        confirmation_text: "machine-lease",
      },
    },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (failed, _) = update(
    model,
    scoped_outcome(model, MachineAccessFailed("HTTP 409 Conflict")),
    emit,
  )
  assert_false(failed.portal.machine_access.loading)
  assert_eq(
    failed.portal.machine_access.confirmation_lease_ref,
    Some("machine-lease"),
  )
  assert_true(failed.portal.error_message is Some(_))
  let (expired, _) = update(
    model,
    scoped_outcome(model, MachineAccessFailed("HTTP 401 Unauthenticated")),
    emit,
  )
  assert_eq(expired.token, "")
  assert_true(expired.connecting)
  assert_false(expired.portal.machine_access.loading)
  assert_true(expired.portal.machine_access.confirmation_lease_ref is None)
}
