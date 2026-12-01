///|
async test "competing lease reviews leave node ownership consistent with the decided request" {
  let root = @fs.tmpdir(prefix="lunanexa-lease-review-race-")
  defer @fs.rmdir(root, recursive=true)
  let now = @async.now()
  let heartbeat = customer_machine_test_heartbeat(now)
  let durable = @store.FileStore::open(root + "/state.json")
  durable.put_heartbeat(heartbeat)
  let portal = @portal_store.FilePortalStore::open(root + "/portal.json")
  let leases = @nodelease_store.FileExclusiveLeaseStore::open(
    root + "/exclusive.json",
    "fixture-signing",
  )
  let helper = verified_machine_commerce_helper()
  let template = machine_dedicated_template()
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://fixture.invalid/v1/responses",
    "",
    "v1",
    template.runtime.image_digest,
    template.artifact.digest,
  )
  let service = ApiService::new(
      durable, runtime, "operator-token", "inference", "node", "test",
    )
    .with_portal_store(portal)
    .with_exclusive_lease_store(leases)
    .with_machine_helper_adapter_evidence({
      ..helper,
      covered_node_ids: [heartbeat.node_id],
    })
  ignore(
    portal.put_membership({
      membership_id: "member-a",
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      subject_ref: "subject-a",
      roles: [LegalSigner, LeaseRequester],
      active: true,
      created_unix_ms: now,
    }),
  )
  ignore(
    portal.publish_agreement({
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
      created_unix_ms: now,
      updated_unix_ms: now,
    }),
  )
  let signing = portal.request_signature(
    "subject-a",
    {
      agreement_id: "agreement-a",
      expected_generation: 1L,
      idempotency_key: "sign-a",
    },
    now,
  )
  ignore(
    portal.record_execution(
      {
        agreement_id: "agreement-a",
        expected_generation: signing.generation,
        signer_subject_ref: "subject-a",
        executed_artifact_hash: "sha256:executed",
        evidence_receipt: "test-fixture:verified:a",
      },
      now,
    ),
  )
  let request = portal.submit_lease_request(
    "subject-a",
    {
      request_id: "request-a",
      idempotency_key: "submit-a",
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      project_id: "project-a",
      unix_username: "alice",
      starts_unix_ms: now + 1000L,
      expires_unix_ms: now + 60000L,
      requested_model_ids: ["model-a"],
      justification: "Evaluation work",
    },
    now,
  )
  let approval : @portal.LeaseReview = {
    request_id: request.submission.request_id,
    expected_generation: request.generation,
    decision: Approve,
    node_id: Some(heartbeat.node_id),
    evidence_receipt: "operator:approved:a",
  }
  let rejection = {
    ..approval,
    decision: Reject,
    node_id: None,
    evidence_receipt: "operator:rejected:a",
  }
  let submit = async fn(review : @portal.LeaseReview) {
    service.handle(
      Post,
      "/v1/portal/operator/lease-reviews",
      { "Authorization": "Bearer operator-token" },
      review.to_json().stringify(),
    )
  }
  let (approved, rejected, while_locked) = @async.with_task_group(group => {
    let (approve, reject, pending) = {
      // Hold reservation admission while approval reaches it. A competing
      // rejection must wait at the same fence to avoid stranding a node.
      service.resource_mutex.acquire()
      defer service.resource_mutex.release()
      let approve = group.spawn(() => submit(approval))
      @async.pause()
      let reject = group.spawn(() => submit(rejection))
      @async.pause()
      (approve, reject, portal.lease_request(approval.request_id).unwrap())
    }
    (approve.wait(), reject.wait(), pending)
  })
  let decided = portal.lease_request(approval.request_id).unwrap()
  if rejected.status == 200 {
    assert_eq(approved.status, 409)
    assert_eq(decided.state, Rejected)
    assert_true(leases.leases().is_empty())
  } else {
    assert_eq(rejected.status, 409)
    assert_eq(approved.status, 200)
    assert_eq(decided.state, Approved)
    let recorded = leases.leases()
    assert_eq(recorded.length(), 1)
    assert_eq(decided.exclusive_lease_id, Some(recorded[0].intent.lease_id))
  }
  assert_eq(while_locked, request)

  // A failed approval may leave a signed reservation without node evidence.
  // Both a rejection and expiry release only that undelivered claim.
  for request_id in ["request-rejected", "request-expired", "request-recovery"] {
    let pending = portal.submit_lease_request(
      request.subject_ref,
      {
        ..request.submission,
        request_id,
        idempotency_key: "submit-" + request_id,
        expires_unix_ms: now + 30000L,
      },
      now,
    )
    let leased_node = "node-" + request_id
    let lease_id = "exclusive-" + request_id
    let reservation = leases.issue(
      {
        version: @nodelease.contract_version,
        idempotency_key: portal_lease_idempotency_prefix + request_id,
        lease_id,
        node_id: leased_node,
        subject_ref: pending.subject_ref,
        unix_username: pending.submission.unix_username,
        access_credential_ref: "ssh-cert:" + lease_id,
        starts_unix_ms: pending.submission.starts_unix_ms,
        expires_unix_ms: pending.submission.expires_unix_ms,
      },
      now,
    )
    if request_id == "request-expired" {
      service.reconcile_exclusive_leases_at(
        pending.submission.expires_unix_ms,
        true,
      )
    } else {
      let staging_path = root + "/exclusive.json.next"
      if request_id == "request-recovery" {
        @fs.mkdir(staging_path)
      }
      assert_eq(
        submit({
          ..rejection,
          request_id,
          expected_generation: pending.generation,
          evidence_receipt: "operator:rejected:pending",
        }).status,
        200,
      )
      if request_id == "request-recovery" {
        assert_eq(leases.lease(lease_id), Some(reservation))
        @fs.rmdir(staging_path)
        service.reconcile_exclusive_leases_at(@async.now(), true)
      }
    }
    let cancelled = leases.lease(lease_id).unwrap()
    assert_eq(cancelled.state, Cancelled)
    assert_eq(cancelled.generation, reservation.generation + 1L)
    assert_false(leases.node_blocks_managed_placement(leased_node))
    assert_true(durable.node_directive(leased_node) is None)
    let replay = service.handle(
      Post,
      "/v1/exclusive-node-leases/\{lease_id}:terminate",
      { "Authorization": "Bearer operator-token" },
      @nodelease.ExclusiveLeaseTerminationRequest::{
        expected_generation: cancelled.generation,
        reason: "check-settled",
      }
      .to_json()
      .stringify(),
    )
    assert_eq(replay.status, 202)
    assert_eq(@json.from_json(@json.parse(replay.body)), cancelled)
    assert_true(durable.node_directive(leased_node) is None)
  }
}
