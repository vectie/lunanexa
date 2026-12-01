///|
test "changing company clears old scoped projections but same-company refresh keeps drafts" {
  let base = demo_state()
  let first = base.organizations[0]
  let second = {
    ..first,
    organization: {
      ..first.organization,
      organization_id: "other-company",
      display_name: "Other company",
    },
    membership: {
      ..first.membership,
      organization_id: "other-company",
      tenant_ref: "other-tenant",
    },
    default_project_id: Some("other-project"),
  }
  let state = {
    ..base,
    organizations: [first, second],
    self_service: {
      ..base.self_service,
      step: ContractPayment,
      selected_product: Some(BareGpu),
      selected_offering_id: "previous-offer",
      region: "previous-region",
      action_loading: true,
      offerings_loading: true,
    },
  }
  let refreshed = state.update(
    SelfService(SelectOrganization(first.organization.organization_id)),
  )
  assert_eq(refreshed.api_keys, state.api_keys)
  assert_eq(refreshed.self_service.order, state.self_service.order)
  let changed = state.update(SelfService(SelectOrganization("other-company")))
  assert_eq(changed.project_id, "other-project")
  assert_eq(changed.self_service.project_id, "other-project")
  assert_eq(changed.self_service.step, Capacity)
  assert_eq(changed.self_service.selected_product, Some(BareGpu))
  assert_eq(changed.self_service.selected_offering_id, "")
  assert_eq(changed.self_service.region, "")
  assert_true(changed.self_service.terms is None)
  assert_false(changed.self_service.action_loading)
  assert_false(changed.self_service.offerings_loading)
  assert_true(changed.self_service.order is None)
  assert_true(changed.api_keys.is_empty())
  assert_true(changed.agreements.is_empty())
  assert_true(changed.cost_centers.is_empty())
  assert_true(changed.model_catalog.is_empty())
  assert_true(changed.provider_requests.is_empty())
  assert_true(changed.lease_requests.is_empty())
  assert_true(changed.desktop_clients.is_empty())
  assert_true(changed.deliveries.operations.is_empty())
  assert_false(changed.api_key_issue_open)
  assert_eq(changed.account, state.account)
  assert_eq(
    changed.machine_access.now_unix_ms,
    state.machine_access.now_unix_ms,
  )
  let invalid = state.update(
    SelfService(SelectOrganization("not-a-membership")),
  )
  assert_true(invalid.api_keys.is_empty())
  assert_true(invalid.machine_access.machines.is_empty())
  assert_eq(invalid.membership, None)
  assert_eq(invalid.self_service.step, Organization)
  assert_eq(invalid.self_service.project_id, "")
  assert_false(invalid.self_service.action_loading)
}

///|
test "existing companies are chosen before creating another and rejected companies do not imply pending review" {
  let base = demo_state()
  let state = {
    ..base,
    route: SelfService,
    membership: None,
    selected_organization_id: None,
    self_service: { ..base.self_service, step: Organization, },
  }
  let html = render(state)
  assert_true(html.contains("onboarding-organization"))
  assert_true(html.contains("Choose a company"))
  let rejected = {
    ..base,
    route: SelfService,
    self_service: { ..base.self_service, step: Organization, },
    organizations: base.organizations.map(value => {
      ..value,
      organization: { ..value.organization, state: Rejected, },
    }),
  }
  let notice = render(rejected)
  assert_true(notice.contains("Company unavailable"))
  assert_false(notice.contains("Status updates automatically"))
}

///|
test "company access requires the current active membership in the organization list" {
  let base = demo_state()
  let company = base.organizations[0]
  let state = {
    ..base,
    route: SelfService,
    membership: Some(company.membership),
    selected_organization_id: Some(company.organization.organization_id),
    self_service: {
      ..base.self_service,
      step: Organization,
      return_to_rental: true,
    },
  }
  assert_true(render(state).contains("Continue to rental order"))
  assert_eq(
    state.update(SelfService(ContinueWithOrganization)).route,
    OfflineCommerce,
  )
  let pending = {
    ..company,
    organization: { ..company.organization, state: PendingVerification, },
  }
  let revoked = {
    ..company,
    membership: { ..company.membership, active: false, },
  }
  for organizations in [[], [pending], [revoked]] {
    let stale = { ..state, organizations, }
    let html = render(stale)
    assert_false(html.contains("Organization ready"))
    assert_false(html.contains("Continue to rental order"))
    assert_true(html.contains("Refresh approval status"))
    assert_eq(
      stale.update(SelfService(ContinueWithOrganization)).self_service.step,
      Organization,
    )
    assert_eq(
      stale.update(SelfService(ContinueWithOrganization)).route,
      SelfService,
    )
  }
}
