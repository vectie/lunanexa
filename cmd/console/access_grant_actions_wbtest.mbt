///|
fn access_grant_action_fixture() -> @workspace.WorkspaceAccessGrant {
  {
    version: @workspace.contract_version,
    grant_id: "grant-1",
    user_id: "user-1",
    tenant_ref: "tenant-1",
    access: Developer,
    starts_unix_ms: 1L,
    expires_unix_ms: 32503680000000L,
    state: GrantActive,
    policy_receipt: "fixture-policy",
  }
}

///|
extern "js" fn mock_access_grant_action(
  write_reply : String,
  read_status : Int32,
  read_reply : String,
) -> (Bool) -> String =
  #| (writeReply, readStatus, readReply) => {
  #|   const previous = globalThis.fetch;
  #|   const requests = [];
  #|   globalThis.fetch = async (url, options) => {
  #|     const target = new URL(url);
  #|     if (target.origin !== "https://grant-fixture.invalid") return previous(url, options);
  #|     if (!options.signal) throw new Error("missing timeout");
  #|     const read = target.pathname === "/v1/operator/list-page";
  #|     requests.push({path:target.pathname, method:options.method, body:options.body ? JSON.parse(options.body) : null});
  #|     if (!read && !writeReply) throw new Error("response lost");
  #|     const [status, body] = read ? [readStatus, readReply] : [200, writeReply];
  #|     return {ok:status === 200, status, text:async () => body};
  #|   };
  #|   return restore => {
  #|     if (restore) globalThis.fetch = previous;
  #|     return JSON.stringify(requests);
  #|   };
  #| }

///|
async test "grant revocation needs the matching committed row and reconciles only the selected grant" {
  notification_fetch_mutex.acquire()
  defer notification_fetch_mutex.release()
  let active = access_grant_action_fixture()
  let revoked = { ..active, state: GrantRevoked, }
  let different = { ..revoked, tenant_ref: "different-tenant", }
  let as_receipt = fn(grant : @workspace.WorkspaceAccessGrant) {
    ({ "access_grant": Json(grant), "receipt": "fixture" } : Json).stringify()
  }
  let as_page = fn(grant : @workspace.WorkspaceAccessGrant) {
    let page : @operator_read.ReadPage = {
      items: [Json(grant)],
      total: 1,
      page: 0,
      previous_cursor: "",
      next_cursor: "",
      summary: Map([]),
      release_timings: None,
    }
    Json(page).stringify()
  }
  let model = {
    ..deferred_read_test_model(Users),
    endpoint: "https://grant-fixture.invalid",
  }
  let grant = operator_access_grant_row(active)
  for
    (submit, receipt, status, page, expected, count) in [
      (
        true,
        as_receipt(revoked),
        503,
        "",
        GrantStateObserved(operator_access_grant_row(revoked)),
        1,
      ),
      (
        true,
        "",
        200,
        as_page(revoked),
        GrantStateObserved(operator_access_grant_row(revoked)),
        2,
      ),
      (
        true,
        as_receipt(different),
        200,
        as_page(active),
        GrantStateObserved(grant),
        2,
      ),
      (
        true,
        as_receipt(active),
        200,
        as_page(different),
        GrantStateUnverified,
        2,
      ),
      (true, "malformed", 503, "", GrantStateUnverified, 2),
      (
        false,
        "",
        200,
        as_page(revoked),
        GrantStateObserved(operator_access_grant_row(revoked)),
        1,
      ),
      (false, "", 401, "", GrantCheckSessionExpired, 1),
    ] {
    let probe = mock_access_grant_action(receipt, status, page)
    defer ignore(probe(true))
    let result = request_access_grant_check(model, grant, revoke=submit)
    match (result, expected) {
      (GrantStateObserved(row), GrantStateObserved(expected)) =>
        assert_eq(row, expected)
      (GrantStateUnverified, GrantStateUnverified)
      | (GrantCheckSessionExpired, GrantCheckSessionExpired) => ()
      _ => fail("incorrect grant status")
    }
    guard @json.parse(probe(false)) is Array(requests) else {
      fail("expected request log")
    }
    assert_eq(requests.length(), count)
    if submit {
      assert_true(
        requests[0]
        is {
          "path": "/v1/workspace/access-grants/grant-1:revoke",
          "method": "POST",
          ..
        },
      )
    }
    if !submit || count == 2 {
      assert_true(
        requests[count - 1]
        is {
          "path": "/v1/operator/list-page",
          "method": "POST",
          "body": {
            "list": "access-grants",
            "query": "grant-1",
            "cursor": "",
            ..
          },
          ..
        },
      )
    }
  }
}

///|
#warnings("-alert_unstable")
test "grant confirmation fences stale rows and only retries a read" {
  let base = deferred_read_test_model(Users)
  let raw = access_grant_action_fixture()
  let grant = operator_access_grant_row(raw)
  let model = {
    ..base,
    console: { ..base.console, access_grants: [grant], },
    console_read_groups: Map([(AccessReads, ReadReady)]),
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let confirm = Console(ConfirmAction(RevokeAccessGrant(grant.grant_id)))
  assert_true(update_live(model, confirm, emit).0 == model)
  let opened = update_live(
      model,
      Console(BeginRevokeAccessGrant(grant.grant_id)),
      emit,
    ).0
  assert_true(opened.console.confirmation is Some(_))
  let altered = {
    ..opened,
    console: {
      ..opened.console,
      access_grants: [{ ..grant, scope: "another-tenant", }],
    },
  }
  let refused = update_live(altered, confirm, emit).0
  assert_true(refused.console.confirmation is None)
  assert_true(refused.console.access_grant_check is GrantCheckIdle)
  let pending = update_live(opened, confirm, emit).0
  assert_true(pending.console.confirmation is None)
  assert_false(pending.console.loading)
  assert_true(update_live(pending, confirm, emit).0 == pending)
  guard pending.console.access_grant_check is GrantCheckPending(_, id) else {
    fail("expected one dispatch")
  }
  let unknown = update_live(
      pending,
      Outcome(AccessGrantChecked(id, GrantStateUnverified)),
      emit,
    ).0
  assert_true(unknown.console.access_grant_check is GrantCheckUnconfirmed(_))
  assert_true(@ui.render(unknown.console).contains("Check status"))
  let rechecking = update_live(
      unknown,
      Console(CheckAccessGrantRevocation),
      emit,
    ).0
  guard rechecking.console.access_grant_check is GrantCheckPending(_, check_id) else {
    fail("expected read-only retry")
  }
  let revoked = { ..grant, state: GrantRevoked, }
  let outcome = GrantStateObserved(revoked)
  assert_true(
    update_live(rechecking, Outcome(AccessGrantChecked(id, outcome)), emit).0 ==
    rechecking,
  )
  let completed = update_live(
      rechecking,
      Outcome(AccessGrantChecked(check_id, outcome)),
      emit,
    ).0
  assert_true(completed.console.access_grant_check is GrantCheckIdle)
  assert_eq(completed.console.access_grants, [revoked])
  let signed_out = console_session_lost(rechecking)
  assert_true(
    update_live(
      signed_out,
      Outcome(AccessGrantChecked(check_id, outcome)),
      emit,
    ).0 ==
    signed_out,
  )
  let read : OperatorPageRead = {
    kind: AccessGrants,
    query: operator_page_query(completed.console, AccessGrants),
    generation: 0L,
    value: {
      items: [Json(raw)],
      total: 1,
      page: 0,
      previous_cursor: "",
      next_cursor: "",
      summary: Map([]),
      release_timings: None,
    },
  }
  assert_eq(merge_operator_page(completed.console, read).access_grants, [
    revoked,
  ])
}
