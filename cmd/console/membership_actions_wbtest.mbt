///|
fn membership_action_fixture() -> @ui.AccessPackageView {
  let membership : @portal.EnterpriseMembership = {
    membership_id: "member-company-a",
    tenant_ref: "tenant-a",
    organization_id: "company-a",
    subject_ref: "member-subject",
    roles: [BillingViewer],
    active: true,
    created_unix_ms: 42L,
  }
  {
    package_id: "package-a",
    account_id: "member-account",
    subject_ref: membership.subject_ref,
    display_name: "Fixture member",
    email: "member@example.test",
    organization_id: membership.organization_id,
    organization_label: Some("Fixture company A"),
    tenant_ref: membership.tenant_ref,
    user_id: None,
    membership_id: membership.membership_id,
    membership: Some(membership),
    grant_id: None,
    lease_id: None,
    lease_state: None,
    expires_unix_ms: None,
    approved_model_aliases: [],
    account_ready: true,
    membership_ready: false,
    contract_required: false,
    contract_ready: true,
    workspace_ready: false,
    models_ready: false,
    ready: false,
    can_enable: false,
    state: "MembershipRoleRequired",
  }
}

///|
extern "js" fn mock_membership_requests(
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
  #|     if (target.origin !== "https://membership.fixture.invalid") return original(url, options);
  #|     if (!options.signal) throw new Error("missing timeout");
  #|     requests.push({path:target.pathname, method:options.method, body:options.body ? JSON.parse(options.body) : null});
  #|     const [status, body] = options.method === "POST" ? [postStatus, postBody] : [getStatus, getBody];
  #|     if (!status) throw new Error("response lost");
  #|     return {ok:status === 200, status, text:async () => body};
  #|   };
  #|   return restore => {
  #|     if (restore) globalThis.fetch = original;
  #|     return JSON.stringify(requests);
  #|   };
  #| }

///|
async test "membership revocation compares the exact row and recovers with a read only" {
  notification_fetch_mutex.acquire()
  defer notification_fetch_mutex.release()
  let active = membership_action_fixture().membership.unwrap()
  let revoked = { ..active, active: false, }
  let wrong = { ..revoked, organization_id: "company-b", }
  let model = {
    ..deferred_read_test_model(Users),
    endpoint: "https://membership.fixture.invalid",
  }
  for
    (submit, post_status, post_body, get_status, get_body, expected, count) in [
      (
        true,
        200,
        Json(revoked).stringify(),
        503,
        "",
        MembershipObserved(revoked),
        1,
      ),
      (
        true,
        0,
        "",
        200,
        Json(revoked).stringify(),
        MembershipObserved(revoked),
        2,
      ),
      (
        true,
        200,
        Json(wrong).stringify(),
        200,
        Json(active).stringify(),
        MembershipObserved(active),
        2,
      ),
      (true, 200, "{}", 200, Json(wrong).stringify(), MembershipUnverified, 2),
      (
        true,
        401,
        "",
        200,
        Json(active).stringify(),
        MembershipSessionExpired,
        1,
      ),
      (
        false,
        200,
        "",
        200,
        Json(revoked).stringify(),
        MembershipObserved(revoked),
        1,
      ),
      (false, 200, "", 401, "", MembershipSessionExpired, 1),
    ] {
    let observe = mock_membership_requests(
      post_status, post_body, get_status, get_body,
    )
    defer ignore(observe(true))
    match
      (request_membership_revocation(model, active, revoke=submit), expected) {
      (MembershipObserved(row), MembershipObserved(expected)) =>
        assert_eq(row, expected)
      (MembershipUnverified, MembershipUnverified)
      | (MembershipSessionExpired, MembershipSessionExpired) => ()
      _ => fail("unexpected membership observation")
    }
    guard @json.parse(observe(false)) is Array(requests) else {
      fail("missing requests")
    }
    assert_eq(requests.length(), count)
    if submit {
      assert_eq(requests[0], {
        "path": "/v1/portal/operator/memberships:revoke",
        "method": "POST",
        "body": {
          "expected_membership": Json(active),
          "membership_id": active.membership_id,
        },
      })
    }
    if !submit || count == 2 {
      assert_eq(requests[count - 1], {
        "path": "/v1/portal/operator/memberships/member-company-a",
        "method": "GET",
        "body": Json::null(),
      })
    }
  }
}

///|
#warnings("-alert_unstable")
test "membership confirmation follows the selected company and preserves its confirmed status" {
  let row = membership_action_fixture()
  let active = row.membership.unwrap()
  let other_membership = {
    ..active,
    membership_id: "member-company-b",
    organization_id: "company-b",
    tenant_ref: "tenant-b",
  }
  let other = {
    ..row,
    package_id: "package-b",
    organization_id: other_membership.organization_id,
    organization_label: Some("Fixture company B"),
    tenant_ref: other_membership.tenant_ref,
    membership_id: other_membership.membership_id,
    membership: Some(other_membership),
  }
  let base = deferred_read_test_model(Users)
  let model = {
    ..base,
    console_read_groups: Map([(AccessReads, ReadReady)]),
    console: {
      ..base.console,
      access_record_account: row.account_id,
      access_packages: [row, other],
      remote_list_pages: Map([
        (
          AccessRecords,
          {
            total: 2,
            page: 0,
            cursor: "",
            previous_cursor: "",
            next_cursor: "",
            generation: 1L,
            loading: false,
            failed: false,
          },
        ),
      ]),
    },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let target = @ui.membership_revoke_target(model.console, row).unwrap()
  let (ignored, _) = confirm_membership_revocation(
    model,
    active.membership_id,
    emit,
  )
  assert_true(ignored.console.membership_check is MembershipIdle)
  let (reviewing, _) = prepare_membership_revocation(model, target)
  assert_true(reviewing.console.membership_check is MembershipReviewing(_))
  let (dismissed, _) = update(reviewing, Console(DismissConfirmation), emit)
  assert_true(dismissed.console.confirmation is None)
  assert_true(dismissed.console.membership_check is MembershipIdle)
  let (switched, _) = update(
    reviewing,
    Console(AccessRecordAccountChanged("another-account")),
    emit,
  )
  assert_true(switched.console.confirmation is None)
  assert_true(switched.console.membership_check is MembershipIdle)
  let (checking, _) = confirm_membership_revocation(
    reviewing,
    active.membership_id,
    emit,
  )
  guard checking.console.membership_check is MembershipChecking(_, pending) else {
    fail("valid review did not start checking")
  }
  let (duplicate, _) = confirm_membership_revocation(
    checking,
    active.membership_id,
    emit,
  )
  assert_true(
    duplicate.console.membership_check == checking.console.membership_check,
  )
  let (unrelated, _) = apply_membership_revocation(
    checking,
    "older-request",
    MembershipSessionExpired,
  )
  assert_true(unrelated.console.operator_authenticated)
  let (unconfirmed, _) = apply_membership_revocation(
    checking,
    pending,
    MembershipUnverified,
  )
  assert_true(unconfirmed.console.membership_check is MembershipUnconfirmed(_))
  let (rechecking, _) = recheck_membership_revocation(unconfirmed, emit)
  guard rechecking.console.membership_check is MembershipChecking(_, retry) else {
    fail("read-only retry did not start")
  }
  let revoked = { ..active, active: false, }
  let (resolved, _) = apply_membership_revocation(
    rechecking,
    retry,
    MembershipObserved(revoked),
  )
  assert_true(resolved.console.membership_check is MembershipIdle)
  assert_eq(resolved.console.access_packages[0].membership, Some(revoked))
  assert_eq(resolved.console.access_packages[1], other)
  let value : @operator_read.ReadPage = {
    items: [Json(row), Json(other)],
    total: 2,
    page: 0,
    previous_cursor: "",
    next_cursor: "",
    summary: Map([]),
    release_timings: None,
  }
  let refreshed = merge_operator_page(resolved.console, {
    kind: AccessRecords,
    query: operator_page_query(resolved.console, AccessRecords),
    generation: 1L,
    value,
  })
  assert_eq(refreshed.access_packages[0].membership, Some(revoked))
  assert_eq(refreshed.access_packages[1], other)
}
