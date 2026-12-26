///|
test "lease discovery only decides the initial route for an undecided visitor" {
  assert_true(landing_needs_machines(None, "", false))
  assert_true(landing_needs_machines(None, "unrecognized", false))
  assert_false(landing_needs_machines(None, "", true))
  for section in ["apps", "compute", "models"] {
    assert_false(landing_needs_machines(None, section, false))
    assert_false(landing_needs_machines(linked_destination(section), "", false))
  }
  assert_false(landing_needs_machines(Some(Notifications), "", false))
}

///|
test "the selected organization and refresh generation own model key receipts" {
  let app = organization_recovery_fixture()
  let portal = { ..@enterprise_ui.demo_state(), route: Models, }
  let model = { ..app, portal, }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let version = portal.deliveries.poll_generation
  let receipt = ModelKeysRead(version, Some([]))
  let (foreign, _) = update(
    model,
    ScopedOutcome(model.session_generation, Some("different"), receipt),
    emit,
  )
  assert_eq(foreign.portal.api_keys, portal.api_keys)
  let (old, _) = update(
    model,
    Outcome(ModelKeysRead(version - 1L, Some([]))),
    emit,
  )
  assert_eq(old.portal.api_keys, portal.api_keys)
  let (valid, _) = update(model, Outcome(receipt), emit)
  assert_true(valid.portal.api_keys.is_empty())
  assert_true(
    valid.portal.api_key_secret_generation > portal.api_key_secret_generation,
  )
  let (failed, _) = update(model, Outcome(ModelKeysRead(version, None)), emit)
  assert_eq(failed.portal.api_keys, portal.api_keys)
  assert_true(failed.portal.error_message is Some(_))
}

///|
test "entry is scoped to an active membership and a primary section" {
  let portal = @enterprise_ui.demo_state()
  let membership = portal.membership.unwrap()
  assert_eq(resolve_entry(portal, None, "apps", "", "").route, DesktopIde)
  assert_eq(resolve_entry(portal, None, "compute", "", "").route, MachineAccess)
  assert_eq(resolve_entry(portal, None, "account", "", "").route, Models)
  assert_eq(
    resolve_entry(portal, linked_destination("maas"), "apps", "", "").route,
    Models,
  )
  assert_eq(linked_destination("logout"), None)
  assert_eq(linked_destination("notifications"), Some(Notifications))
  let switched = {
    ..portal,
    selected_organization_id: Some("another-company"),
  }
  let revoked = {
    ..portal,
    membership: Some({ ..membership, active: false, }),
  }
  for blocked in [switched, revoked] {
    assert_true(resolve_entry(blocked, Some(Models), "apps", "", "") == blocked)
  }
  let company = portal.organizations[0]
  let pending = {
    ..portal,
    organizations: [
      {
        ..company,
        organization: { ..company.organization, state: PendingVerification, },
      },
    ],
  }
  assert_eq(
    resolve_entry(pending, Some(Models), "apps", "", "").route,
    SelfService,
  )
  let browsing = portal.update(Navigate(Costs))
  assert_true(authenticated_landing(browsing, Some(Overview)) == browsing)
  let section = section_preference(membership)
  assert_not_eq(
    company_preference(membership.subject_ref),
    company_preference("other"),
  )
  for
    other in [
      { ..membership, subject_ref: "another-user", },
      { ..membership, organization_id: "another-company", },
      { ..membership, membership_id: "new-membership", },
      { ..membership, tenant_ref: "other-tenant", },
    ] {
    assert_not_eq(section_preference(other), section)
  }
}

///|
test "new members land on an available service before onboarding" {
  let portal = @enterprise_ui.demo_state()
  let base = { ..portal, trial: None, model_catalog: [], }
  assert_eq(base.first_destination(), Models)
  let key = base.api_keys[0]
  for
    invalid in [
      { ..key, subject_ref: "other-user", },
      { ..key, scopes: [ModelList], },
      { ..key, expires_unix_ms: base.machine_access.now_unix_ms, },
    ] {
    assert_eq(
      { ..base, api_keys: [invalid], }.first_destination(),
      MachineAccess,
    )
  }
  let apps = {
    ..base,
    api_keys: [],
    machine_access: { ..base.machine_access, machines: [], },
  }
  assert_eq(apps.first_destination(), DesktopIde)
  assert_eq({ ..apps, desktop_clients: [], }.first_destination(), Overview)
}

///|
test "deep links only select fresh scoped records and never launch an app" {
  let portal = @enterprise_ui.demo_state()
  let apps = resolve_entry(portal, Some(DesktopIde), "", "", "comfyui")
  assert_eq(apps.desktop_client.unwrap().client_id, "comfyui")
  assert_eq(apps.desktop_connect_phase, NotStarted)
  let unavailable = resolve_entry(portal, Some(DesktopIde), "", "", "unknown")
  assert_eq(unavailable.desktop_client, None)
  assert_true(unavailable.error_message is Some(_))
  let order = portal.offline_commerce.orders[0]
  let orders = resolve_entry(
    portal,
    Some(OfflineCommerce),
    "",
    order.order_id,
    "",
  )
  assert_eq(orders.route, OfflineCommerce)
  assert_eq(orders.offline_commerce.selected_order_id, Some(order.order_id))
  let stale = resolve_entry(portal, Some(OfflineCommerce), "", "missing", "")
  assert_eq(stale.route, Overview)
  assert_true(stale.error_message is Some(_))
}

///|
test "changing companies keeps the section while retiring stale scoped data" {
  let base = organization_recovery_fixture()
  let model = { ..base, portal: { ..base.portal, route: Models, }, }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (next, _) = update(
    model,
    Portal(SelfService(SelectOrganization("company-b"))),
    emit,
  )
  assert_true(next.connecting)
  assert_eq(next.portal.selected_organization_id, Some("company-b"))
  assert_eq(next.portal.route, Models)
  assert_true(next.portal.model_catalog.is_empty())
  assert_true(next.portal.api_keys.is_empty())
  assert_true(next.portal.desktop_clients.is_empty())
  assert_true(next.session_generation > model.session_generation)
}

///|
fn install_landing_fixture(link : String) -> () -> Unit {
  let restore = @fixture.save(["location", "history", "localStorage"])
  let location = @web.obj({
    "href": @web.value("https://portal.example.test/user/" + link),
  })
  let history = @web.obj({
    "replaceState": @web.value((
      _state : @js.Value,
      _title : @js.Value,
      url : @js.Value,
    ) => location.set_with_string("href", url.to_string())),
  })
  let values : Map[String, String] = Map([])
  let storage = @web.obj({
    "getItem": @web.value((key : String) => values.get(key).unwrap_or("")),
    "setItem": @web.value((key : String, text : String) => values[key] = text),
  })
  @fixture.set("location", location)
  @fixture.set("history", history)
  @fixture.set("localStorage", storage)
  restore
}

///|
test "an authenticated task link wins once, leaving it resumes local navigation" {
  let restore = install_landing_fixture(
    "?view=apps&app=comfyui&organization=org-northstar",
  )
  defer restore()
  let portal = @enterprise_ui.demo_state()
  let membership = portal.membership.unwrap()
  let model = { ..gateway_auth_test_model(), token: "lnxs_session", portal, }
  remember_destination(section_preference(membership), "models")
  let selected = authenticated_landing(portal, Some(portal.route))
  assert_eq(selected.route, DesktopIde)
  assert_eq(selected.desktop_client.unwrap().client_id, "comfyui")
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (next, _) = update(
    { ..model, portal: selected, },
    Portal(Navigate(MachineAccess)),
    emit,
  )
  assert_eq(next.portal.route, MachineAccess)
  assert_eq(portal_parameter("view"), "")
  assert_eq(read_destination(section_preference(membership)), "compute")
  assert_eq(
    authenticated_landing(portal, Some(portal.route)).route,
    MachineAccess,
  )
}

///|
#warnings("-alert_unstable")
test "company selection waits for its services before presenting onboarding" {
  let base = gateway_auth_test_model()
  let model = { ..base, token: "lnxs_session", connecting: true, }
  let portal = @enterprise_ui.demo_state()
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (selecting, _) = update(
    model,
    Outcome(
      OrganizationsLoaded(
        model.session_generation,
        [portal.organizations[0]],
        None,
        portal.account,
      ),
    ),
    emit,
  )
  assert_true(selecting.portal.membership is Some(_))
  assert_true(selecting.portal.loading)
  let html = app_view(selecting, emit).render_to_string()
  assert_true(html.contains("Loading your account"))
  assert_false(html.contains("Get a new service"))
}

///|
test "opening a machine notification keeps the lease focus through refresh" {
  let base = organization_recovery_fixture()
  let model = { ..base, portal: { ..base.portal, route: Notifications, }, }
  let event = model.portal.notifications[0].event
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (next, _) = update(
    model,
    Portal(OpenNotification(event.notification_id)),
    emit,
  )
  assert_eq(next.portal.route, MachineAccess)
  assert_eq(
    next.portal.machine_access.focused_lease,
    event.parameters.get("lease_ref"),
  )
  assert_true(next.portal.notifications == model.portal.notifications)
}

///|
test "a slow catalog cannot overwrite a newer read or switch sections" {
  let base = organization_recovery_fixture()
  let model = {
    ..base,
    portal: {
      ..base.portal,
      route: Models,
      catalog_status: CatalogLoading("fresh"),
    },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (old, _) = apply_application_catalog(
    model,
    "old",
    Err(ApplicationSessionExpired),
    emit,
  )
  assert_eq(old.portal.catalog_status, CatalogLoading("fresh"))
  let (failed, _) = apply_application_catalog(
    model,
    "fresh",
    Err(ApplicationStatusUnavailable),
    emit,
  )
  assert_eq(failed.portal.catalog_status, CatalogUnavailable)
  assert_eq(failed.portal.route, Models)
  assert_false(failed.connecting)
  let (empty, _) = apply_application_catalog(model, "fresh", Ok([]), emit)
  assert_eq(empty.portal.route, Models)
  assert_eq(empty.portal.catalog_status, CatalogReady)
  assert_true(empty.portal.desktop_clients.is_empty())
}
