///|
#warnings("-alert_unstable")
test "commerce refresh preserves the selected order instead of selecting history" {
  let demo = @offline_commerce.demo_state(English, OperatorCommerce)
  let selected = { ..demo.orders[0], order_id: "selected-order", }
  let current = {
    ..@ui.default_state(),
    offline_commerce: { ..demo, selected_order_id: Some(selected.order_id), },
  }
  let payload : CommerceReadPayload = {
    cost_centers: [],
    agreements: [],
    qualified_services: [],
    enterprise_lease_requests: [],
    offline_commerce: {
      ..demo,
      orders: [demo.orders[0], selected],
      selected_order_id: Some(demo.orders[0].order_id),
    },
    portal_snapshot_read: true,
  }
  let merged = merge_console_group_read(current, GroupCommerce(payload))
  assert_eq(merged.offline_commerce.selected_order_id, Some(selected.order_id))
  let incoming = {
    ..payload,
    offline_commerce: {
      ..payload.offline_commerce,
      orders: [{ ..demo.orders[0], requested_undertaking_term: Some("day"), }],
    },
  }
  let first = merge_console_group_read(
    @ui.default_state(),
    GroupCommerce(incoming),
  )
  assert_eq(first.offline_commerce.undertaking_term, "day")
  let edited = {
    ..first,
    offline_commerce: first.offline_commerce
    .update(UndertakingTermChanged("year"))
    .update(UndertakingQuantityChanged("2")),
  }
  let refreshed = merge_console_group_read(edited, GroupCommerce(incoming))
  assert_eq(refreshed.offline_commerce.undertaking_term, "year")
  assert_eq(refreshed.offline_commerce.undertaking_quantity, "2")
  let removed = merge_console_group_read(
    current,
    GroupCommerce({ ..payload, offline_commerce: demo, }),
  )
  assert_eq(removed.offline_commerce.selected_order_id, Some(selected.order_id))
  assert_true(
    @offline_commerce.render(removed.offline_commerce).contains(
      "Order unavailable",
    ),
  )
}

///|
#warnings("-alert_unstable")
test "deferred page loading and errors never masquerade as empty leases" {
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let initial = deferred_read_test_model(Leases)
  let (pending, _) = schedule_deferred_reads(initial, Leases, emit)
  assert_true(console_page_read_state(pending) is Loading)
  let render = fn(model : AppModel) {
    @ui.interactive_view(
      model.console,
      emit.map(message => Console(message)),
      page_read_state=console_page_read_state(model),
    ).render_to_string()
  }
  let loading = render(pending)
  assert_true(loading.contains("Loading this page"))
  assert_false(loading.contains("0 machines leased"))
  assert_false(loading.contains("No compute or workspace leases"))
  let (failed, _) = update_live(
    pending,
    Outcome(
      DeferredReadFailed(
        AccessReads,
        pending_read_id(pending, AccessReads),
        false,
      ),
    ),
    emit,
  )
  assert_true(console_page_read_state(failed) is Failed)
  let failure = render(failed)
  assert_true(failure.contains("Retry loading"))
  assert_false(failure.contains("0 machines leased"))
  let (retry, _) = update_live(failed, Console(RetryPageRead), emit)
  assert_true(console_page_read_state(retry) is Loading)
  assert_eq(retry.cluster_poll_generation, failed.cluster_poll_generation)
  assert_not_eq(
    pending_read_id(retry, AccessReads),
    pending_read_id(pending, AccessReads),
  )
  let (overlap, _) = update_live(retry, Console(RetryPageRead), emit)
  assert_true(overlap == retry)
  let groups = retry.console_read_groups.copy()
  groups[AccessReads] = ReadReady
  let ready = { ..retry, console_read_groups: groups, }
  assert_true(console_page_read_state(ready) is Ready)
  assert_true(render(ready).contains("0 machines leased"))
  assert_true(console_page_read_state({ ..initial, demo_mode: true, }) is Ready)
  assert_true(console_page_read_state(deferred_read_test_model(Nodes)) is Ready)
}

///|
fn pending_read_id(model : AppModel, group : ConsoleReadGroup) -> String raise {
  guard model.console_read_groups.get(group) is Some(ReadPending(id)) else {
    fail("expected an in-flight page read")
  }
  id
}

///|
test "organization approval expires cached access reads after navigating away" {
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let initial = deferred_read_test_model(Users)
  let organization : @ui.PendingOrganizationRow = {
    organization_id: "company-to-approve",
    display_name: "Test Company",
    legal_name: "Test Company Ltd",
    country_code: "CN",
    registration_number: "test-registration",
    registered_address: "Test address",
    contact_email: "contact@example.invalid",
  }
  let state = {
    ..initial,
    console_read_groups: Map([(AccessReads, ReadReady)]),
    console: { ..initial.console, pending_organizations: [organization], },
  }
  let approve = Console(
    ApproveOrganization(organization.organization_id, organization.legal_name),
  )
  let (approving, _) = update_live(state, approve, emit)
  assert_true(@ui.render(approving.console).contains("Approving…"))
  let (duplicate, _) = update_live(approving, approve, emit)
  assert_true(duplicate == approving)
  let (uncertain, _) = update_live(
    approving,
    Outcome(
      OrganizationApprovalFinished(
        approving.credential,
        organization.organization_id,
        RegistrationApprovalFailed,
      ),
    ),
    emit,
  )
  assert_true(console_page_read_state(uncertain) is Loading)
  let (stale_click, _) = update_live(uncertain, approve, emit)
  assert_true(stale_click == uncertain)
  let read_id = pending_read_id(uncertain, AccessReads)
  let (unavailable, _) = update_live(
    uncertain,
    Outcome(DeferredReadFailed(AccessReads, read_id, false)),
    emit,
  )
  assert_true(console_page_read_state(unavailable) is Failed)
  let (failed_read_click, _) = update_live(unavailable, approve, emit)
  assert_true(failed_read_click == unavailable)
  let snapshot : AccessReadPayload = {
    pages: [],
    people: None,
    access_organizations: [],
    accounts: [],
    pending_organizations: [],
    trial_summary: None,
    event_trials: None,
    access_packages: [],
    users: [],
    access_grants: [],
    compute_leases: [],
    exclusive_node_leases: [],
  }
  let (resolved, _) = update_live(
    uncertain,
    Outcome(
      DeferredReadLoaded(English, AccessReads, read_id, GroupAccess(snapshot)),
    ),
    emit,
  )
  assert_true(console_page_read_state(resolved) is Ready)
  assert_true(resolved.console.pending_organizations.is_empty())
  let (already_reviewed, _) = update_live(resolved, approve, emit)
  assert_true(already_reviewed == resolved)
  let (still_pending, _) = update_live(
    uncertain,
    Outcome(
      DeferredReadLoaded(
        English,
        AccessReads,
        read_id,
        GroupAccess({ ..snapshot, pending_organizations: [organization], }),
      ),
    ),
    emit,
  )
  let (retry, _) = update_live(still_pending, approve, emit)
  assert_eq(
    retry.console.approving_organization,
    Some(organization.organization_id),
  )
  let (away, _) = update_live(approving, Console(Navigate(Nodes)), emit)
  let (stale, _) = update_live(
    away,
    Outcome(
      OrganizationApprovalFinished(
        "another-session",
        organization.organization_id,
        RegistrationSessionExpired,
      ),
    ),
    emit,
  )
  assert_true(stale == away)
  let (approved, _) = update_live(
    away,
    Outcome(
      OrganizationApprovalFinished(
        away.credential,
        organization.organization_id,
        RegistrationApproved,
      ),
    ),
    emit,
  )
  assert_true(approved.console.pending_organizations.is_empty())
  assert_eq(approved.console.approving_organization, None)
  assert_false(approved.console_read_groups.contains(AccessReads))
  assert_eq(approved.cluster_poll_generation, away.cluster_poll_generation)
  let (returned, _) = update_live(approved, Console(Navigate(Users)), emit)
  assert_true(console_page_read_state(returned) is Loading)
  let (conflict, _) = update_live(
    approving,
    Outcome(
      OrganizationApprovalFinished(
        approving.credential,
        organization.organization_id,
        RegistrationChanged,
      ),
    ),
    emit,
  )
  assert_true(console_page_read_state(conflict) is Loading)
  assert_true(conflict.console.error_message.unwrap().contains("changed"))
  assert_true(conflict.console.pending_organizations.is_empty())
}

///|
test "invalidated commerce reads cannot replace the new organization or expire the session" {
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let initial = deferred_read_test_model(CostCenters)
  let (old, _) = schedule_deferred_reads(initial, CostCenters, emit)
  let old_id = pending_read_id(old, CommerceReads)
  let (changed, _) = update_live(
    old,
    CommercialOrganizationChanged("new-organization"),
    emit,
  )
  let (pending, _) = schedule_deferred_reads(changed, CostCenters, emit)
  let new_id = pending_read_id(pending, CommerceReads)
  assert_not_eq(old_id, new_id)
  let payload : CommerceReadPayload = {
    cost_centers: [],
    agreements: [],
    qualified_services: [],
    enterprise_lease_requests: [],
    offline_commerce: @offline_commerce.default_state(English, OperatorCommerce),
    portal_snapshot_read: true,
  }
  for
    outcome in [
      DeferredReadLoaded(English, CommerceReads, old_id, GroupCommerce(payload)),
      DeferredReadFailed(CommerceReads, old_id, true),
      DeferredReadFailed(CommerceReads, old_id, false),
    ] {
    let (unchanged, _) = update_live(pending, Outcome(outcome), emit)
    assert_true(unchanged == pending)
  }
  let (loaded, _) = update_live(
    pending,
    Outcome(
      DeferredReadLoaded(English, CommerceReads, new_id, GroupCommerce(payload)),
    ),
    emit,
  )
  assert_true(console_page_read_state(loaded) is Ready)
  assert_eq(loaded.commercial_organization, "new-organization")
  let (unchanged, _) = update_live(
    loaded,
    Outcome(DeferredReadFailed(CommerceReads, new_id, true)),
    emit,
  )
  assert_true(unchanged == loaded)
}
