///|
async test "signature and lease approval survive restart" {
  let directory = @fs.tmpdir(prefix="lunanexa-portal-store-")
  defer @fs.rmdir(directory, recursive=true)
  let path = "\{directory}/portal.json"
  let store = @store.FilePortalStore::open(path)
  ignore(
    store.put_membership({
      membership_id: "member-a",
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      subject_ref: "subject-a",
      roles: [LegalSigner, LeaseRequester],
      active: true,
      created_unix_ms: 1000L,
    }),
  )
  ignore(
    store.publish_agreement({
      agreement_id: "agreement-a",
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      template_ref: "framework-v1",
      title: "Framework agreement",
      summary: "Required for exclusive capacity.",
      rendered_document_hash: "sha256:document",
      state: ReviewRequired,
      generation: 1L,
      signer_subject_ref: None,
      signature_request_receipt: None,
      executed_artifact_hash: None,
      created_unix_ms: 1000L,
      updated_unix_ms: 1000L,
    }),
  )
  let before_signature = store.snapshot()
  let signature_disk = @fs.read_file(path).text()
  @fs.mkdir(path + ".next")
  for _ in 0..<2 {
    try
      store.request_signature(
        "subject-a",
        {
          agreement_id: "agreement-a",
          expected_generation: 1L,
          idempotency_key: "sign-a",
        },
        1100L,
      )
    catch {
      _ => ()
    } noraise {
      _ => fail("signature request unexpectedly persisted")
    }
    assert_eq(
      @async.with_timeout(1000, () => store.snapshot()),
      before_signature,
    )
    assert_eq(@fs.read_file(path).text(), signature_disk)
  }
  @fs.rmdir(path + ".next")
  let requested = store.request_signature(
    "subject-a",
    {
      agreement_id: "agreement-a",
      expected_generation: 1L,
      idempotency_key: "sign-a",
    },
    1100L,
  )
  ignore(
    store.record_execution(
      {
        agreement_id: "agreement-a",
        expected_generation: requested.generation,
        signer_subject_ref: "subject-a",
        executed_artifact_hash: "sha256:executed",
        evidence_receipt: "provider:verified:a",
      },
      1200L,
    ),
  )
  let submitted = store.submit_lease_request(
    "subject-a",
    {
      request_id: "request-a",
      idempotency_key: "submit-a",
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      project_id: "project-a",
      unix_username: "alice",
      starts_unix_ms: 2000L,
      expires_unix_ms: 3000L,
      requested_model_ids: ["model-a"],
      justification: "Evaluation work",
    },
    1300L,
  )
  let before_review = store.snapshot()
  let review_disk = @fs.read_file(path).text()
  @fs.mkdir(path + ".next")
  for _ in 0..<2 {
    try
      store.review_lease_request(
        {
          request_id: "request-a",
          expected_generation: submitted.generation,
          decision: Approve,
          node_id: Some("spark-01"),
          evidence_receipt: "operator:approved:a",
        },
        Some("exclusive-request-a"),
        1400L,
      )
    catch {
      _ => ()
    } noraise {
      _ => fail("lease approval unexpectedly persisted")
    }
    assert_eq(@async.with_timeout(1000, () => store.snapshot()), before_review)
    assert_eq(@fs.read_file(path).text(), review_disk)
  }
  @fs.rmdir(path + ".next")
  ignore(
    store.review_lease_request(
      {
        request_id: "request-a",
        expected_generation: submitted.generation,
        decision: Approve,
        node_id: Some("spark-01"),
        evidence_receipt: "operator:approved:a",
      },
      Some("exclusive-request-a"),
      1400L,
    ),
  )
  let reopened = @store.FilePortalStore::open(path)
  let view = reopened.self_view("subject-a")
  assert_eq(view.agreements[0].state, Executed)
  assert_eq(view.lease_requests[0].state, Approved)
}

///|
async test "lease idempotency is tenant scoped and conflicting replay is isolated" {
  let directory = @fs.tmpdir(prefix="lunanexa-portal-scope-")
  let store = @store.FilePortalStore::open("\{directory}/portal.json")
  for
    membership in [
      @portal.EnterpriseMembership::{
        membership_id: "member-a",
        tenant_ref: "tenant-a",
        organization_id: "org-a",
        subject_ref: "subject-a",
        roles: [LegalSigner, LeaseRequester],
        active: true,
        created_unix_ms: 1000L,
      },
      {
        membership_id: "member-b",
        tenant_ref: "tenant-b",
        organization_id: "org-b",
        subject_ref: "subject-b",
        roles: [LegalSigner, LeaseRequester],
        active: true,
        created_unix_ms: 1000L,
      },
    ] {
    ignore(store.put_membership(membership))
  }
  for
    agreement in [
      @portal.PortalAgreement::{
        agreement_id: "agreement-a",
        tenant_ref: "tenant-a",
        organization_id: "org-a",
        template_ref: "framework-v1",
        title: "Tenant A agreement",
        summary: "Required for tenant A.",
        rendered_document_hash: "sha256:document-a",
        state: ReviewRequired,
        generation: 1L,
        signer_subject_ref: None,
        signature_request_receipt: None,
        executed_artifact_hash: None,
        created_unix_ms: 1000L,
        updated_unix_ms: 1000L,
      },
      {
        agreement_id: "agreement-b",
        tenant_ref: "tenant-b",
        organization_id: "org-b",
        template_ref: "framework-v1",
        title: "Tenant B agreement",
        summary: "Required for tenant B.",
        rendered_document_hash: "sha256:document-b",
        state: ReviewRequired,
        generation: 1L,
        signer_subject_ref: None,
        signature_request_receipt: None,
        executed_artifact_hash: None,
        created_unix_ms: 1000L,
        updated_unix_ms: 1000L,
      },
    ] {
    ignore(store.publish_agreement(agreement))
  }
  let requested_a = store.request_signature(
    "subject-a",
    {
      agreement_id: "agreement-a",
      expected_generation: 1L,
      idempotency_key: "signature-a",
    },
    1100L,
  )
  let requested_b = store.request_signature(
    "subject-b",
    {
      agreement_id: "agreement-b",
      expected_generation: 1L,
      idempotency_key: "signature-b",
    },
    1100L,
  )
  ignore(
    store.record_execution(
      {
        agreement_id: "agreement-a",
        expected_generation: requested_a.generation,
        signer_subject_ref: "subject-a",
        executed_artifact_hash: "sha256:executed-a",
        evidence_receipt: "provider:verified:a",
      },
      1200L,
    ),
  )
  ignore(
    store.record_execution(
      {
        agreement_id: "agreement-b",
        expected_generation: requested_b.generation,
        signer_subject_ref: "subject-b",
        executed_artifact_hash: "sha256:executed-b",
        evidence_receipt: "provider:verified:b",
      },
      1200L,
    ),
  )
  let submission_a : @portal.LeaseRequestSubmission = {
    request_id: "request-a",
    idempotency_key: "shared-retry-key",
    tenant_ref: "tenant-a",
    organization_id: "org-a",
    project_id: "project-a",
    unix_username: "alice",
    starts_unix_ms: 2000L,
    expires_unix_ms: 3000L,
    requested_model_ids: ["model-a"],
    justification: "Tenant A evaluation",
  }
  let first = store.submit_lease_request("subject-a", submission_a, 1300L)
  let replay = store.submit_lease_request("subject-a", submission_a, 1301L)
  assert_eq(replay, first)
  let second = store.submit_lease_request(
    "subject-b",
    {
      request_id: "request-b",
      idempotency_key: "shared-retry-key",
      tenant_ref: "tenant-b",
      organization_id: "org-b",
      project_id: "project-b",
      unix_username: "bob",
      starts_unix_ms: 2000L,
      expires_unix_ms: 3000L,
      requested_model_ids: ["model-b"],
      justification: "Tenant B evaluation",
    },
    1300L,
  )
  assert_eq(second.subject_ref, "subject-b")
  try
    store.submit_lease_request(
      "subject-a",
      { ..submission_a, request_id: "request-conflict", },
      1302L,
    )
  catch {
    @portal.PortalError::IdempotencyConflict(_) => ()
    error => fail("unexpected replay error: \{Repr(error)}")
  } noraise {
    _ => fail("same-scope idempotency mutation was accepted")
  }
  assert_eq(store.snapshot().lease_requests.length(), 2)
  let reopened = @store.FilePortalStore::open("\{directory}/portal.json")
  assert_eq(reopened.snapshot().lease_requests.length(), 2)
  @fs.rmdir(directory, recursive=true)
}

///|
async test "multi-organization membership is explicit and tenant isolated" {
  let directory = @fs.tmpdir(prefix="lunanexa-portal-corrupt-")
  let path = "\{directory}/portal.json"
  let store = @store.FilePortalStore::open(path)
  ignore(
    store.put_membership({
      membership_id: "member-a",
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      subject_ref: "subject-multi",
      roles: [OrganizationAdministrator],
      active: true,
      created_unix_ms: 1000L,
    }),
  )
  ignore(
    store.put_membership({
      membership_id: "member-b",
      tenant_ref: "tenant-b",
      organization_id: "org-b",
      subject_ref: "subject-multi",
      roles: [Developer],
      active: true,
      created_unix_ms: 1001L,
    }),
  )
  assert_eq(store.memberships_for_subject("subject-multi").length(), 2)
  assert_eq(
    store.self_view_for_organization("subject-multi", "org-a").membership.tenant_ref,
    "tenant-a",
  )
  assert_eq(
    store.self_view_for_organization("subject-multi", "org-b").membership.tenant_ref,
    "tenant-b",
  )
  try store.self_view("subject-multi") catch {
    @portal.PortalError::OrganizationSelectionRequired => ()
    error => fail("unexpected organization selection error: \{Repr(error)}")
  } noraise {
    _ => fail("an ambiguous organization was selected implicitly")
  }
  try
    store.put_membership({
      membership_id: "member-cross-tenant",
      tenant_ref: "tenant-forged",
      organization_id: "org-a",
      subject_ref: "subject-other",
      roles: [Developer],
      active: true,
      created_unix_ms: 1002L,
    })
  catch {
    @portal.PortalError::TenantMismatch => ()
    error => fail("unexpected tenant isolation error: \{Repr(error)}")
  } noraise {
    _ => fail("an organization was attached to a second tenant")
  }
  let reopened = @store.FilePortalStore::open(path)
  assert_eq(reopened.memberships_for_subject("subject-multi").length(), 2)
  @fs.rmdir(directory, recursive=true)
}

///|
async test "corrupted portal snapshot cannot duplicate an active organization membership" {
  let directory = @fs.tmpdir(prefix="lunanexa-portal-duplicate-")
  let path = "\{directory}/portal.json"
  let snapshot : @portal.PortalSnapshot = {
    schema_version: @portal.snapshot_schema_version,
    memberships: [
      {
        membership_id: "member-a",
        tenant_ref: "tenant-a",
        organization_id: "org-a",
        subject_ref: "subject-collision",
        roles: [LeaseRequester],
        active: true,
        created_unix_ms: 1000L,
      },
      {
        membership_id: "member-b",
        tenant_ref: "tenant-a",
        organization_id: "org-a",
        subject_ref: "subject-collision",
        roles: [LeaseRequester],
        active: true,
        created_unix_ms: 1000L,
      },
    ],
    agreements: [],
    lease_requests: [],
  }
  @fs.write_file(
    path,
    snapshot.to_json().stringify(),
    create_mode=CreateOrTruncate,
    permission=0o600,
  )
  try @store.FilePortalStore::open(path) catch {
    @portal.PortalError::InvalidInput(_) => ()
    error => fail("unexpected snapshot error: \{Repr(error)}")
  } noraise {
    _ => fail("duplicate active organization membership was restored")
  }
  @fs.rmdir(directory, recursive=true)
}

///|
async test "operator revocation closes exactly one membership and survives restart" {
  let directory = @fs.tmpdir(prefix="lunanexa-portal-revoke-")
  defer @fs.rmdir(directory, recursive=true)
  let path = "\{directory}/portal.json"
  let store = @store.FilePortalStore::open(path)
  for (id, subject) in [("member-a", "subject-a"), ("member-b", "subject-b")] {
    ignore(
      store.put_membership({
        membership_id: id,
        tenant_ref: "tenant-a",
        organization_id: "org-a",
        subject_ref: subject,
        roles: [OrganizationAdministrator, Developer],
        active: true,
        created_unix_ms: 1000L,
      }),
    )
  }
  let reviewed = store.membership("member-b").unwrap()
  let before = @fs.read_file(path).text()
  @fs.mkdir(path + ".next")
  try store.revoke_membership("member-b", expected_membership=reviewed) catch {
    _ => ()
  } noraise {
    _ => fail("a failed durable write confirmed a revocation")
  }
  assert_eq(store.membership("member-b"), Some(reviewed))
  assert_eq(@fs.read_file(path).text(), before)
  @fs.rmdir(path + ".next")
  let revoked = store.revoke_membership(
    "member-b",
    expected_membership=reviewed,
  )
  assert_false(revoked.active)
  assert_eq(store.revoke_membership("member-b"), revoked)
  let restored = @store.FilePortalStore::open(path)
  let memberships = restored.snapshot().memberships
  assert_true(
    memberships.any(value => value.membership_id == "member-a" && value.active),
  )
  assert_true(
    memberships.any(value => value.membership_id == "member-b" && !value.active),
  )
  try restored.revoke_membership("missing") catch {
    @portal.PortalError::NotFound(_) => ()
    error => fail("unexpected revocation error: \{Repr(error)}")
  } noraise {
    _ => fail("missing membership was revoked")
  }
}

///|
async test "credential membership follows the exact company grant across revoke and rejoin" {
  let directory = @fs.tmpdir(prefix="lunanexa-credential-membership-")
  defer @fs.rmdir(directory, recursive=true)
  let path = "\{directory}/portal.json"
  let store = @store.FilePortalStore::open(path)
  let subject = "subject-a"
  let tenant = "tenant-shared"
  let member_a = store.put_membership({
    membership_id: "member-a",
    tenant_ref: tenant,
    organization_id: "org-a",
    subject_ref: subject,
    roles: [Developer],
    active: true,
    created_unix_ms: 1000L,
  })
  let member_b = store.put_membership({
    ..member_a,
    membership_id: "member-b",
    organization_id: "org-b",
    roles: [OrganizationAdministrator],
  })
  let billing_member = store.put_membership({
    ..member_a,
    membership_id: "member-billing",
    organization_id: "org-billing",
    roles: [BillingViewer],
  })
  assert_eq(
    store.developer_membership(subject, tenant, "org-a"),
    Some(member_a),
  )
  assert_eq(
    store.developer_membership(subject, tenant, "org-b"),
    Some(member_b),
  )
  assert_eq(store.developer_membership(subject, "tenant-other", "org-a"), None)
  assert_eq(store.developer_membership(subject, tenant, "org-billing"), None)
  assert_true(
    store.credential_membership_active(subject, tenant, "org-a", None),
  )
  assert_false(
    store.credential_membership_active(subject, tenant, "org-billing", None),
  )
  assert_false(
    store.credential_membership_active(
      subject,
      tenant,
      "org-billing",
      Some(billing_member.membership_id),
    ),
  )

  ignore(store.revoke_membership(member_a.membership_id))
  assert_eq(store.developer_membership(subject, tenant, "org-a"), None)
  assert_false(
    store.credential_membership_active(
      subject,
      tenant,
      "org-a",
      Some(member_a.membership_id),
    ),
  )
  assert_true(
    store.credential_membership_active(subject, tenant, "org-b", None),
  )
  let rejoined = store.put_membership({
    ..member_a,
    membership_id: "member-a-rejoined",
  })
  let reopened = @store.FilePortalStore::open(path)
  assert_eq(
    reopened.developer_membership(subject, tenant, "org-a"),
    Some(rejoined),
  )
  for
    (owner, scope, company, membership_id, authorized) in [
      (subject, tenant, "org-a", Some(rejoined.membership_id), true),
      (subject, tenant, "org-a", Some(member_a.membership_id), false),
      (subject, tenant, "org-a", None, false),
      (subject, tenant, "org-b", Some(member_b.membership_id), true),
      (subject, tenant, "org-b", None, true),
      (subject, tenant, "org-b", Some(rejoined.membership_id), false),
      (subject, "tenant-other", "org-a", Some(rejoined.membership_id), false),
      ("subject-other", tenant, "org-a", Some(rejoined.membership_id), false),
      (subject, tenant, "org-a", Some("missing"), false),
    ] {
    assert_eq(
      reopened.credential_membership_active(
        owner, scope, company, membership_id,
      ),
      authorized,
    )
  }
}

///|
async test "lease histories stay organization scoped after membership revocation and reopen" {
  let directory = @fs.tmpdir(prefix="lunanexa-portal-lease-history-")
  defer @fs.rmdir(directory, recursive=true)
  let path = "\{directory}/portal.json"
  let membership : @portal.EnterpriseMembership = {
    membership_id: "member-a",
    tenant_ref: "tenant-a",
    organization_id: "org-a",
    subject_ref: "subject-a",
    roles: [LeaseRequester],
    active: true,
    created_unix_ms: 1000L,
  }
  let request : @portal.EnterpriseLeaseRequest = {
    submission: {
      request_id: "request-a",
      idempotency_key: "submit-a",
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      project_id: "project-a",
      unix_username: "alice",
      starts_unix_ms: 2000L,
      expires_unix_ms: 3000L,
      requested_model_ids: ["model-a"],
      justification: "Company A evaluation",
    },
    subject_ref: membership.subject_ref,
    state: Submitted,
    generation: 1L,
    assigned_node_id: None,
    exclusive_lease_id: None,
    decision_receipt: None,
    created_unix_ms: 1300L,
    updated_unix_ms: 1300L,
  }
  let peer_request = {
    ..request,
    subject_ref: "subject-peer",
    submission: {
      ..request.submission,
      request_id: "request-a-peer",
      idempotency_key: "submit-a-peer",
      unix_username: "peer",
    },
  }
  let other_request = {
    ..request,
    submission: {
      ..request.submission,
      request_id: "request-b",
      idempotency_key: "submit-b",
      tenant_ref: "tenant-b",
      organization_id: "org-b",
      project_id: "project-b",
      requested_model_ids: ["model-b"],
      justification: "Company B evaluation",
    },
    state: Approved,
    generation: 2L,
    assigned_node_id: Some("spark-02"),
    exclusive_lease_id: Some("exclusive-request-b"),
    decision_receipt: Some("operator:approved:b"),
    updated_unix_ms: 1400L,
  }
  let original : @portal.PortalSnapshot = {
    schema_version: @portal.snapshot_schema_version,
    memberships: [
      membership,
      {
        ..membership,
        membership_id: "member-a-peer",
        subject_ref: "subject-peer",
      },
      {
        ..membership,
        membership_id: "member-a-admin",
        subject_ref: "subject-admin",
        roles: [OrganizationAdministrator],
      },
      {
        ..membership,
        membership_id: "member-b",
        tenant_ref: "tenant-b",
        organization_id: "org-b",
      },
    ],
    agreements: [],
    lease_requests: [request, peer_request, other_request],
  }
  @fs.write_file(
    path,
    original.to_json().stringify(),
    create_mode=CreateOrTruncate,
    permission=0o600,
  )
  let store = @store.FilePortalStore::open(path)
  let original_history = store.snapshot().lease_requests
  assert_eq(
    store.self_view_for_organization("subject-a", "org-a").lease_requests,
    [request],
  )
  assert_eq(
    store.self_view_for_organization("subject-a", "org-b").lease_requests,
    [other_request],
  )

  let revoked = store.revoke_membership("member-b")
  assert_false(revoked.active)
  let reopened = @store.FilePortalStore::open(path)
  assert_eq(reopened.self_view("subject-a").lease_requests, [request])
  assert_eq(reopened.self_view("subject-admin").lease_requests, [
    request, peer_request,
  ])
  try reopened.self_view_for_organization("subject-a", "org-b") catch {
    @portal.PortalError::Unauthorized(_) => ()
    error => fail("unexpected company access error: \{Repr(error)}")
  } noraise {
    _ => fail("a revoked membership remained authorized")
  }
  try
    reopened.submit_lease_request("subject-a", other_request.submission, 1500L)
  catch {
    @portal.PortalError::Unauthorized(_) => ()
    error => fail("unexpected lease request error: \{Repr(error)}")
  } noraise {
    _ => fail("a revoked member replayed a historical request")
  }
  let history = reopened.snapshot()
  assert_eq(history.lease_requests, original_history)

  let wrong_tenant = {
    ..other_request,
    submission: { ..other_request.submission, tenant_ref: "tenant-a", },
  }
  let mismatched = { ..history, lease_requests: [wrong_tenant], }
  let invalid_path = "\{directory}/invalid.json"
  @fs.write_file(
    invalid_path,
    mismatched.to_json().stringify(),
    create_mode=CreateOrTruncate,
    permission=0o600,
  )
  try @store.FilePortalStore::open(invalid_path) catch {
    @portal.PortalError::InvalidInput(_) => ()
    error => fail("unexpected request history error: \{Repr(error)}")
  } noraise {
    _ => fail("a historical request was attached to the wrong tenant")
  }
}
