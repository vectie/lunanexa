///|
fn account_action_fixture() -> @ui.AccountView {
  {
    account_id: "account-aria",
    subject_ref: "operator-fixture-subject",
    identity_issuer: "https://identity.fixture.invalid",
    identity_receipt: "fixture-identity",
    display_name: "Aria Chen",
    email: "aria@example.test",
    roles: [EnterpriseUser],
    state: Active,
    created_unix_ms: 1L,
    updated_unix_ms: 2L,
  }
}

///|
extern "js" fn mock_operator_account_requests(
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
  #|     if (target.origin !== "https://operator-account.fixture.invalid") return original(url, options);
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
async test "account changes send the reviewed snapshot and use only an exact account read after a missing response" {
  notification_fetch_mutex.acquire()
  defer notification_fetch_mutex.release()
  let account = account_action_fixture()
  let new_roles : Array[@ui.UiAccountRole] = [PlatformOperator, EnterpriseUser]
  let action : @ui.DestructiveAction = SetAccountRoles(
    account.account_id,
    new_roles,
  )
  let updated = {
    ..account,
    roles: [EnterpriseUser, PlatformOperator],
    updated_unix_ms: 3L,
  }
  let wrong_account = { ..updated, subject_ref: "another-subject", }
  let stale = { ..updated, updated_unix_ms: 1L, }
  let model = {
    ..deferred_read_test_model(Users),
    endpoint: "https://operator-account.fixture.invalid",
  }
  for
    (submit, post_status, post_reply, get_status, get_reply, expected, count) in [
      (
        true,
        200,
        Json(updated).stringify(),
        500,
        "",
        AccountChangeObserved(updated),
        1,
      ),
      (
        true,
        0,
        "",
        200,
        Json(updated).stringify(),
        AccountChangeObserved(updated),
        2,
      ),
      (
        true,
        200,
        Json(wrong_account).stringify(),
        200,
        Json(account).stringify(),
        AccountChangeObserved(account),
        2,
      ),
      (
        true,
        200,
        Json(stale).stringify(),
        200,
        Json(wrong_account).stringify(),
        AccountChangeUnverified,
        2,
      ),
      (true, 409, "", 500, "", AccountChangeUnverified, 2),
      (
        true,
        401,
        "",
        200,
        Json(account).stringify(),
        AccountCheckSessionExpired,
        1,
      ),
      (
        false,
        200,
        "",
        200,
        Json(updated).stringify(),
        AccountChangeObserved(updated),
        1,
      ),
      (false, 200, "", 401, "", AccountCheckSessionExpired, 1),
    ] {
    let observe = mock_operator_account_requests(
      post_status, post_reply, get_status, get_reply,
    )
    defer ignore(observe(true))
    let result = request_account_change(
      model,
      account,
      action,
      if submit {
        Some(":set-roles")
      } else {
        None
      },
    )
    match (result, expected) {
      (AccountChangeObserved(row), AccountChangeObserved(expected)) =>
        assert_eq(row, expected)
      (AccountChangeUnverified, AccountChangeUnverified)
      | (AccountCheckSessionExpired, AccountCheckSessionExpired) => ()
      _ => fail("unexpected account observation")
    }
    guard @json.parse(observe(false)) is Array(requests) else {
      fail("missing request log")
    }
    assert_eq(requests.length(), count)
    if submit {
      assert_eq(requests[0], {
        "path": "/v1/accounts/account-aria:set-roles",
        "method": "POST",
        "body": { "expected_account": Json(account), "roles": Json(new_roles) },
      })
    }
    if !submit || count == 2 {
      assert_eq(requests[count - 1], {
        "path": "/v1/accounts/account-aria/view",
        "method": "GET",
        "body": Json::null(),
      })
    }
  }
}

///|
#warnings("-alert_unstable")
test "account confirmation binds the row and its lifecycle until the requested change can be observed" {
  let account = account_action_fixture()
  let base = deferred_read_test_model(Users)
  let model = {
    ..base,
    console: { ..base.console, accounts: [account], },
    console_read_groups: Map([(AccessReads, ReadReady)]),
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let action : @ui.DestructiveAction = SuspendAccount(account.account_id)
  let open = Console(BeginAccountChange(account, action))
  let confirm = Console(ConfirmAction(action))
  assert_true(update_live(model, confirm, emit).0 == model)
  let wrong = Console(
    BeginAccountChange(account, RevokeAccount("another-account")),
  )
  assert_true(update_live(model, wrong, emit).0 == model)
  let opened = update_live(model, open, emit).0
  assert_true(opened.console.confirmation is Some(_))
  assert_true(
    @ui.render(opened.console).contains("Aria Chen · aria@example.test"),
  )
  let changed = {
    ..opened,
    console: {
      ..opened.console,
      accounts: [{ ..account, updated_unix_ms: 3L, roles: [AuditReader], }],
    },
  }
  let refused = update_live(changed, confirm, emit).0
  assert_true(refused.console.account_check is AccountCheckIdle)
  assert_true(refused.console.confirmation is None)
  assert_true(refused.console.error_message is Some(_))
  let pending = update_live(opened, confirm, emit).0
  assert_false(pending.console.loading)
  assert_true(update_live(pending, confirm, emit).0 == pending)
  assert_true(update_live(pending, open, emit).0 == pending)
  guard pending.console.account_check is AccountCheckPending(_, _, id) else {
    fail("expected write pending")
  }
  let unknown = update_live(
      pending,
      Outcome(AccountChangeChecked(id, AccountChangeUnverified)),
      emit,
    ).0
  assert_true(unknown.console.account_check is AccountCheckUnconfirmed(_, _))
  assert_true(@ui.render(unknown.console).contains("Change unconfirmed"))
  assert_true(@ui.render(unknown.console).contains("Check status"))
  let retrying = update_live(unknown, Console(CheckAccountChange), emit).0
  guard retrying.console.account_check is AccountCheckPending(_, _, check_id) else {
    fail("expected check pending")
  }
  let current = { ..account, state: Suspended, updated_unix_ms: 4L, }
  let observed = AccountChangeObserved(current)
  assert_true(
    update_live(retrying, Outcome(AccountChangeChecked(id, observed)), emit).0 ==
    retrying,
  )
  let completed = update_live(
      retrying,
      Outcome(AccountChangeChecked(check_id, observed)),
      emit,
    ).0
  assert_eq(completed.console.accounts, [current])
  assert_true(completed.console.account_check is AccountCheckIdle)
  assert_true(completed.console.success_message is Some(_))
  let missed = update_live(
      retrying,
      Outcome(AccountChangeChecked(check_id, AccountChangeObserved(account))),
      emit,
    ).0
  assert_true(missed.console.error_message is Some(_))
  assert_true(missed.console.success_message is None)
  let signed_out = console_session_lost(retrying)
  assert_true(
    update_live(
      signed_out,
      Outcome(AccountChangeChecked(check_id, observed)),
      emit,
    ).0 ==
    signed_out,
  )
  let page : OperatorPageRead = {
    kind: Accounts,
    query: operator_page_query(completed.console, Accounts),
    generation: 0L,
    value: {
      items: [Json(account)],
      total: 1,
      page: 0,
      previous_cursor: "",
      next_cursor: "",
      summary: Map([]),
      release_timings: None,
    },
  }
  assert_eq(merge_operator_page(completed.console, page).accounts, [current])
  let reactivated = { ..account, updated_unix_ms: 5L, }
  let newer = { ..page, value: { ..page.value, items: [Json(reactivated)], }, }
  assert_eq(merge_operator_page(completed.console, newer).accounts, [
    reactivated,
  ])
}
