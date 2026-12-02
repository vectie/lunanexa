///|
test "company approval updates in place and stale waits cannot cross companies" {
  let base = polling_fixture()
  let company = base.portal.organizations[0]
  let pending = {
    ..company,
    organization: { ..company.organization, state: PendingVerification, },
  }
  let model = {
    ..base,
    portal: {
      ..base.portal,
      route: SelfService,
      selected_organization_id: Some(company.organization.organization_id),
      organizations: [pending],
      self_service: { ..base.portal.self_service, step: Organization, },
    },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (next, _) = apply_rental_wait(
    model,
    1L,
    company.organization.organization_id,
    5,
    Ok(Company([company])),
    emit,
  )
  assert_eq(next.portal.organizations[0].organization.state, Active)
  assert_eq(next.portal.self_service, model.portal.self_service)
  let (stale, _) = apply_rental_wait(
    model,
    0L,
    company.organization.organization_id,
    5,
    Ok(Company([company])),
    emit,
  )
  assert_true(stale == model)
  let (other, _) = apply_rental_wait(
    model,
    1L,
    "another-company",
    5,
    Ok(Company([company])),
    emit,
  )
  assert_true(other == model)
  let (refreshing, _) = update(
    model,
    Portal(SelfService(RefreshOrganizations)),
    emit,
  )
  let (superseded, _) = apply_rental_wait(
    refreshing,
    1L,
    company.organization.organization_id,
    5,
    Ok(Company([])),
    emit,
  )
  assert_true(superseded == refreshing)
}

///|
async test "verification retry sends one scoped action and polling resolves an unknown receipt" {
  let base = polling_fixture()
  let company = base.portal.organizations[0]
  let organization = company.organization.organization_id
  let pending = {
    ..company,
    organization: { ..company.organization, state: PendingVerification, },
    verification: Some({
      required: true,
      record: None,
      blocker_code: Some("IdentityVerificationQueueRetryRequired"),
    }),
  }
  let model = {
    ..base,
    endpoint: "https://verification-fixture.invalid",
    connecting: false,
    portal: {
      ..base.portal,
      route: SelfService,
      membership: Some(company.membership),
      selected_organization_id: Some(organization),
      organizations: [pending],
      self_service: { ..base.portal.self_service, step: Organization, },
    },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (busy, _) = update(
    model,
    Portal(SelfService(RetryOrganizationVerification)),
    emit,
  )
  assert_true(busy.portal.self_service.action_loading)
  assert_eq(busy.contract_poll_generation, model.contract_poll_generation + 1L)
  let (duplicate, _) = update(
    busy,
    Portal(SelfService(RetryOrganizationVerification)),
    emit,
  )
  assert_true(duplicate == busy)
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  let path = "/v1/portal/self/organizations:retry-verification"
  let inspect = install_service_deadline_fixture(path, 200, false)
  defer ignore(inspect(true))
  let result = submit_organization_verification_retry(busy, company.membership)
  guard result is Err(message) else {
    fail("a stalled receipt cannot confirm verification")
  }
  assert_true(message.contains("Request timed out"))
  let trace : ServiceDeadlineTrace = @json.from_json(
    @json.parse(inspect(false)),
  )
  assert_eq(trace.calls, ["POST " + path])
  assert_eq(trace.waits, [10000])
  assert_eq(trace.aborts, 1)
  let (uncertain, _) = update(
    busy,
    scoped_outcome(busy, OrganizationVerificationRetried(organization, result)),
    emit,
  )
  assert_false(uncertain.portal.self_service.action_loading)
  assert_true(uncertain.portal.self_service.action_error is Some(_))
  let queued = {
    ..pending,
    verification: Some({ required: true, record: None, blocker_code: None, }),
  }
  let (checked, _) = apply_rental_wait(
    uncertain,
    uncertain.contract_poll_generation,
    organization,
    -1,
    Ok(Company([queued])),
    emit,
  )
  assert_eq(checked.portal.organizations, [queued])
  assert_eq(checked.portal.self_service.action_error, None)
  let (stale, _) = update(
    { ..busy, session_generation: busy.session_generation + 1L, },
    scoped_outcome(
      busy,
      OrganizationVerificationRetried(organization, Ok(queued)),
    ),
    emit,
  )
  assert_eq(stale.portal.organizations, [pending])
}

///|
test "company approval polling clears a lost membership without choosing another company" {
  let base = polling_fixture()
  let company = base.portal.organizations[0]
  let organization = company.organization.organization_id
  let pending = {
    ..company,
    organization: { ..company.organization, state: PendingVerification, },
  }
  let other = {
    ..company,
    organization: { ..company.organization, organization_id: "other-company", },
    membership: { ..company.membership, organization_id: "other-company", },
  }
  let revoked = {
    ..pending,
    membership: { ..pending.membership, active: false, },
  }
  let model = {
    ..base,
    portal: {
      ..base.portal,
      route: SelfService,
      selected_organization_id: Some(organization),
      membership: Some(company.membership),
      organizations: [pending],
      self_service: { ..base.portal.self_service, step: Organization, },
    },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  for incoming in [[], [other], [revoked, other]] {
    let (next, _) = apply_rental_wait(
      model,
      1L,
      organization,
      -1,
      Ok(Company(incoming)),
      emit,
    )
    assert_eq(next.portal.selected_organization_id, None)
    assert_eq(next.portal.membership, None)
    assert_true(next.portal.project_id.is_empty())
    assert_true(next.portal.contract_documents.packets.is_empty())
    assert_true(next.portal.lease_requests.is_empty())
    assert_eq(next.portal.self_service.step, Organization)
    assert_eq(next.session_generation, model.session_generation + 1L)
  }
}

///|
test "scan wait retains submission date and drafts selects passed scan and stops on navigation" {
  let base = polling_fixture()
  let packet = {
    ..base.portal.contract_documents.packets[0],
    state: Generated,
    artifacts: [],
  }
  let organization = base.portal.organizations[0].organization.organization_id
  let model = {
    ..base,
    portal: {
      ..base.portal,
      selected_organization_id: Some(organization),
      contract_documents: {
        ..base.portal.contract_documents,
        packets: [packet],
        confirmation: Some(
          SubmitUndertaking(packet.packet_id, packet.revision, "", "2026-09-16"),
        ),
      },
    },
  }
  let artifact : @offline_commerce.OfflineArtifactSummary = {
    artifact_id: "signed",
    order_id: packet.order_ref,
    kind: ExecutedContractScan,
    revision: 1,
    media_type: "application/pdf",
    byte_count: 1000L,
    sha256: "sha256:" + "a".repeat(64),
    scan_state: ScanPassed,
    review_state: AwaitingReview,
    submitted_by: "subject",
    created_unix_ms: 1000L,
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (next, _) = apply_rental_wait(
    model,
    1L,
    organization,
    5,
    Ok(Scans([artifact])),
    emit,
  )
  assert_eq(
    next.portal.contract_documents.confirmation,
    Some(
      SubmitUndertaking(
        packet.packet_id,
        packet.revision,
        "signed",
        "2026-09-16",
      ),
    ),
  )
  assert_eq(
    next.portal.contract_documents.draft_values,
    model.portal.contract_documents.draft_values,
  )
  let away = { ..model, portal: { ..model.portal, route: Overview, }, }
  let (stale, _) = apply_rental_wait(
    away,
    1L,
    organization,
    5,
    Ok(Scans([artifact])),
    emit,
  )
  assert_true(stale == away)
  let (rejected, _) = apply_rental_wait(
    model,
    1L,
    organization,
    5,
    Ok(Scans([{ ..artifact, scan_state: ScanRejected, }])),
    emit,
  )
  assert_true(rejected.portal.contract_documents.error_message is Some(_))
  let (timeout, _) = apply_rental_wait(
    model,
    1L,
    organization,
    1,
    Ok(Scans([{ ..artifact, scan_state: AwaitingScan, }])),
    emit,
  )
  assert_true(timeout.portal.contract_documents.error_message is Some(_))
}
