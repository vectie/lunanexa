///|
test "event redemption failure is distinct from Wi-Fi and stale replies are fenced" {
  let model = { ..polling_fixture(), connecting: true, }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (failed, _) = update(
    model,
    EventTrialFinished(model.session_generation, None),
    emit,
  )
  assert_false(failed.connecting)
  assert_true(failed.portal.error_message.unwrap().contains("Event trial"))
  assert_false(failed.portal.error_message.unwrap().contains("Wi-Fi"))
  let (stale, _) = update(
    model,
    EventTrialFinished(model.session_generation - 1L, Some("wrong-org")),
    emit,
  )
  assert_eq(
    stale.portal.selected_organization_id,
    model.portal.selected_organization_id,
  )
  assert_eq(stale.connecting, model.connecting)
}

///|
#warnings("-alert_unstable")
test "trial redemption clears the old company while loading the new membership" {
  let portal = @enterprise_ui.demo_state()
  let model = { ..polling_fixture(), portal, connecting: true, }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let first = portal.organizations[0]
  let trial : @enterprise_ui.SelfServiceOrganizationView = {
    ..first,
    organization: { ..first.organization, organization_id: "org-trial", },
    membership: {
      ..first.membership,
      organization_id: "org-trial",
      tenant_ref: "tenant-trial",
    },
    default_project_id: Some("project-trial"),
  }
  for
    finished in [
      EventTrialFinished(model.session_generation, Some("org-trial")),
      WifiTrialFinished(model.session_generation, Some("org-trial")),
    ] {
    let (switching, _) = update(model, finished, emit)
    assert_true(switching.connecting)
    assert_eq(switching.portal.selected_organization_id, Some("org-trial"))
    assert_eq(switching.portal.membership, None)
    assert_eq(switching.portal.project_id, "")
    assert_eq(switching.portal.api_keys, [])
    assert_eq(
      @enterprise_ui.selected_organization_header(switching.portal),
      None,
    )
    let (after_stale, _) = update(
      switching,
      ScopedOutcome(
        model.session_generation,
        portal.selected_organization_id,
        Failed(English, "Earlier organization request"),
      ),
      emit,
    )
    assert_true(physical_equal(after_stale, switching))
    let (failed_lookup, _) = update(
      switching,
      Outcome(Failed(English, "Company lookup unavailable")),
      emit,
    )
    assert_false(failed_lookup.connecting)
    let html = app_view(failed_lookup, emit).render_to_string()
    assert_true(html.contains("Reload company access"))
    assert_false(html.contains("Activate one-hour trial"))
    assert_false(html.contains("Join current event"))
    let (retrying, _) = update(
      failed_lookup,
      Portal(SelfService(RefreshOrganizations)),
      emit,
    )
    assert_true(retrying.connecting)
    assert_eq(retrying.portal.selected_organization_id, Some("org-trial"))
    assert_eq(
      @enterprise_ui.selected_organization_header(retrying.portal),
      None,
    )
    let (loaded, _) = update(
      retrying,
      Outcome(
        OrganizationsLoaded(
          retrying.session_generation,
          [first, trial],
          Some("org-trial"),
          None,
        ),
      ),
      emit,
    )
    assert_eq(
      loaded.portal.membership.map(value => value.tenant_ref),
      Some("tenant-trial"),
    )
    assert_eq(loaded.portal.project_id, "project-trial")
    assert_eq(
      @enterprise_ui.selected_organization_header(loaded.portal),
      Some("org-trial"),
    )
  }
}
