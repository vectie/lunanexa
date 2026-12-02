///|
fn enterprise_lease_request_fixture() -> @portal.EnterpriseLeaseRequest {
  {
    submission: {
      request_id: "request-a",
      idempotency_key: "submit-a",
      tenant_ref: "tenant-a",
      organization_id: "company-a",
      project_id: "project-a",
      unix_username: "member",
      starts_unix_ms: 100L,
      expires_unix_ms: 1000L,
      requested_model_ids: ["model-a"],
      justification: "Model evaluation",
    },
    subject_ref: "member-a",
    state: Submitted,
    generation: 1L,
    assigned_node_id: None,
    exclusive_lease_id: None,
    decision_receipt: None,
    created_unix_ms: 50L,
    updated_unix_ms: 50L,
  }
}

///|
extern "js" fn mock_enterprise_lease_requests(
  post_status : Int32,
  post_body : String,
  get_status : Int32,
  get_body : String,
) -> (Bool) -> String =
  #| (postStatus, postBody, getStatus, getBody) => {
  #|   const original = globalThis.fetch;
  #|   const requests = [];
  #|   globalThis.fetch = async (url, options) => {
  #|     const target = new URL(url);
  #|     if (target.origin !== "https://lease-review.fixture.invalid") return original(url, options);
  #|     if (!options.signal) throw new Error("missing timeout");
  #|     requests.push({path: target.pathname, method: options.method, body: options.body ? JSON.parse(options.body) : null});
  #|     const [status, body] = options.method === "POST" ? [postStatus, postBody] : [getStatus, getBody];
  #|     if (!status) throw new Error("response lost");
  #|     return {ok: status === 200, status, text: async () => body};
  #|   };
  #|   return restore => {
  #|     if (restore) globalThis.fetch = original;
  #|     return JSON.stringify(requests);
  #|   };
  #| }

///|
async test "enterprise lease review verifies receipts and only reads after conflict or response loss" {
  notification_fetch_mutex.acquire()
  defer notification_fetch_mutex.release()
  let request = enterprise_lease_request_fixture()
  let row = enterprise_lease_row(request)
  let intent = enterprise_lease_review_intent(row, Some("node-a"))
  let approved = request.review(intent, Some("exclusive-request-a"), 60L)
  let rejected = request.review(
    {
      ..enterprise_lease_review_intent(row, None),
      evidence_receipt: "other:review",
    },
    None,
    60L,
  )
  let wrong_node = { ..approved, assigned_node_id: Some("node-b"), }
  let wrong_scope = {
    ..request,
    submission: { ..request.submission, organization_id: "company-b", },
  }
  let model = {
    ..deferred_read_test_model(Agreements),
    endpoint: "https://lease-review.fixture.invalid",
  }
  for
    (submit, post_status, post_body, get_status, get_body, expected, count) in [
      (
        true,
        200,
        Json(approved).stringify(),
        503,
        "",
        LeaseRequestObserved(enterprise_lease_row(approved)),
        1,
      ),
      (
        true,
        0,
        "",
        200,
        Json(approved).stringify(),
        LeaseRequestObserved(enterprise_lease_row(approved)),
        2,
      ),
      (
        true,
        409,
        "",
        200,
        Json(rejected).stringify(),
        LeaseRequestObserved(enterprise_lease_row(rejected)),
        2,
      ),
      (
        true,
        200,
        Json(wrong_node).stringify(),
        200,
        Json(request).stringify(),
        LeaseRequestObserved(row),
        2,
      ),
      (
        true,
        200,
        "{}",
        200,
        Json(wrong_scope).stringify(),
        LeaseRequestUnverified,
        2,
      ),
      (
        true,
        401,
        "",
        200,
        Json(request).stringify(),
        LeaseReviewSessionExpired,
        1,
      ),
      (false, 200, "", 401, "", LeaseReviewSessionExpired, 1),
      (false, 200, "", 404, "", LeaseRequestUnverified, 1),
    ] {
    let observed = mock_enterprise_lease_requests(
      post_status, post_body, get_status, get_body,
    )
    defer ignore(observed(true))
    let result = request_enterprise_lease_read(
      model,
      row,
      if submit {
        Some(intent)
      } else {
        None
      },
    )
    match (result, expected) {
      (LeaseRequestObserved(actual), LeaseRequestObserved(expected)) =>
        assert_eq(actual, expected)
      (LeaseRequestUnverified, LeaseRequestUnverified)
      | (LeaseReviewSessionExpired, LeaseReviewSessionExpired) => ()
      _ => fail("unexpected lease review result")
    }
    guard @json.parse(observed(false)) is Array(requests) else {
      fail("missing requests")
    }
    assert_eq(requests.length(), count)
    if submit {
      assert_eq(requests[0], {
        "method": "POST",
        "path": "/v1/portal/operator/lease-reviews",
        "body": Json(intent),
      })
    }
    if !submit || count == 2 {
      assert_eq(requests[count - 1], {
        "method": "GET",
        "path": "/v1/portal/operator/lease-requests/request-a",
        "body": null,
      })
    }
  }
}

///|
test "enterprise lease review locks stale buttons and ignores old sessions and snapshots" {
  let request = enterprise_lease_request_fixture()
  let row = enterprise_lease_row(request)
  let intent = enterprise_lease_review_intent(row, None)
  let decided = enterprise_lease_row(request.review(intent, None, 60L))
  let base = deferred_read_test_model(Agreements)
  let model = {
    ..base,
    console_read_groups: Map([(CommerceReads, ReadReady)]),
    console: { ..base.console, enterprise_lease_requests: [row], },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let decision = Console(RejectEnterpriseLease(row.request_id, row.generation))
  let (checking, _) = update_live(model, decision, emit)
  guard checking.console.lease_review is LeaseReviewChecking(selected, id) else {
    fail("review did not start")
  }
  assert_eq(selected, row)
  assert_true(update_live(checking, decision, emit).0 == checking)
  let (unverified, _) = apply_enterprise_lease_read(
    checking,
    id,
    model.credential,
    LeaseRequestUnverified,
  )
  assert_true(unverified.console.lease_review == LeaseReviewUnconfirmed(row))
  assert_true(update_live(unverified, decision, emit).0 == unverified)
  let (retry, _) = update_live(
    unverified,
    Console(RetryEnterpriseLeaseRead),
    emit,
  )
  guard retry.console.lease_review is LeaseReviewChecking(_, retry_id) else {
    fail("read-only retry did not start")
  }
  assert_true(
    apply_enterprise_lease_read(
      retry,
      id,
      model.credential,
      LeaseRequestObserved(row),
    ).0 ==
    retry,
  )
  assert_true(
    apply_enterprise_lease_read(
      retry,
      retry_id,
      "old-session",
      LeaseReviewSessionExpired,
    ).0 ==
    retry,
  )
  let (observed, _) = apply_enterprise_lease_read(
    retry,
    retry_id,
    model.credential,
    LeaseRequestObserved(decided),
  )
  assert_true(observed.console.lease_review is LeaseReviewIdle)
  assert_eq(observed.console.enterprise_lease_requests, [decided])
  assert_true(update_live(observed, decision, emit).0 == observed)
  assert_eq(merge_enterprise_lease_rows([decided], [row]), [decided])
  assert_false(
    apply_enterprise_lease_read(
      retry,
      retry_id,
      model.credential,
      LeaseReviewSessionExpired,
    ).0.console.operator_authenticated,
  )
}

///|
test "live portal picker evaluates node evidence before translated labels" {
  let free = node_row_heartbeat("node-free", declared_memory_mib=124608)
  let assigned = { ..free, node_id: "node-assigned", }
  let busy = {
    ..free,
    node_id: "node-busy",
    running_deployments: ["running-service"],
  }
  let stale = {
    ..free,
    node_id: "node-stale",
    timestamp_unix_ms: free.timestamp_unix_ms - 20000L,
  }
  let observations = node_observation_fixture(
    [free, assigned, busy],
    observed_unix_ms=free.timestamp_unix_ms,
  )
  let nodes = build_node_rows(
    {
      ..observations,
      nodes: observations.nodes +
      [{ heartbeat: stale, observed_state: Unreachable, }],
    },
    node_row_telemetry([]),
    None,
    English,
  )
  let base = { ..@ui.default_state(), nodes, }
  assert_false(@ui.enterprise_lease_node_available(base, "node-free"))
  let known = {
    ..base,
    nodes: node_rows_with_lease_holders(nodes, [
      ("node-assigned", "company-a · member"),
    ]),
  }
  assert_true(@ui.enterprise_lease_node_available(known, "node-free"))
  assert_false(@ui.enterprise_lease_node_available(known, "node-assigned"))
  assert_false(@ui.enterprise_lease_node_available(known, "node-busy"))
  assert_false(@ui.enterprise_lease_node_available(known, "node-stale"))
  assert_false(
    @ui.enterprise_lease_node_available(
      { ..known, cluster_snapshot_stale: true, },
      "node-free",
    ),
  )
  let request = enterprise_lease_request_fixture()
  let row = enterprise_lease_row(request)
  let approved = enterprise_lease_row(
    request.review(
      enterprise_lease_review_intent(row, Some("node-free")),
      Some("exclusive-request-a"),
      60L,
    ),
  )
  let stale_read = GroupCommerce({
    cost_centers: [],
    agreements: [],
    qualified_services: [],
    enterprise_lease_requests: [row],
    offline_commerce: known.offline_commerce,
    portal_snapshot_read: true,
  })
  let merged = merge_console_group_read(
    { ..known, enterprise_lease_requests: [approved], },
    stale_read,
  )
  assert_eq(merged.enterprise_lease_requests, [approved])
  assert_false(@ui.enterprise_lease_node_available(merged, "node-free"))
}
