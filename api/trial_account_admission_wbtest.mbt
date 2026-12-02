///|
async test "trial request and account revocation finish in either order without charging denied keys" {
  for
    (operation, operator_first) in [
      (":suspend", false),
      (":suspend", true),
      (":set-roles", true),
    ] {
    let directory = @fs.tmpdir(prefix="trial-account-admission-")
    defer @fs.rmdir(directory, recursive=true)
    let now = @async.now()
    let accounts = @account.AccountStore::open(
      directory + "/accounts.json",
      "trial-account-admission-session-secret",
    )
    let original = accounts.register_open(
        "https://identity.example", "trial-account-user", "trial-account-assertion",
        "Trial User", "trial@example.invalid", 60000L, now,
      ).account
    let trial = accounts.ensure_trial(
      {
        trial_id: "trial-account-lock",
        account_id: original.account_id,
        organization_id: "trial-org",
        tenant_ref: "trial-tenant",
        project_id: "trial-project",
        allowed_models: ["text.trial"],
        maximum_requests: 2L,
        expires_unix_ms: now + 60000L,
      },
      now,
    )
    let access = @access.AccessStore::open(
      directory + "/access.json",
      "trial-account-admission-access-secret",
    )
    let issued = access.issue(
      {
        key_id: "trial-key",
        tenant_ref: trial.tenant_ref,
        subject_ref: original.subject_ref,
        organization_id: trial.organization_id,
        project_id: trial.project_id,
        display_name: "Trial API key",
        scopes: [Inference],
        allowed_models: trial.allowed_models,
        expires_unix_ms: trial.expires_unix_ms,
        maximum_requests: trial.maximum_requests,
      },
      now,
    )
    let trial = accounts.bind_trial_api_key(
      trial.trial_id,
      issued.credential.key_id,
      now,
    )
    let store = @store.FileStore::open(directory + "/service.json")
    let runtime = @runtimes.OpenAiTextRuntime::new(
      "https://runtime.example.invalid/v1/responses",
      "",
      "v1",
      "sha256:" + "a".repeat(64),
      "sha256:" + "b".repeat(64),
    )
    let service = ApiService::new(
        store, runtime, "operator", "inference", "node", "v1",
      )
      .with_account_store(accounts, "trial-account-admission-identity-secret")
      .with_access_store(access)
    let headers = { "Authorization": "Bearer operator" }
    let original_path = "/v1/accounts/\{original.account_id}"
    // A previously observed trial must still match the exact current binding
    // at quota commit. The access key itself remains live during these checks.
    let assert_denied = async fn(candidate : @account.TrialEntitlement) {
      try
        service.consume_personal_trial_key(
          issued.secret,
          Inference,
          Some("text.trial"),
          candidate,
        )
      catch {
        @account.AccountError::Unauthorized => ()
        error => raise error
      } noraise {
        _ => fail("stale account or trial binding consumed quota")
      }
    }
    ignore(accounts.set_roles(original.account_id, [AuditReader], now))
    assert_denied(trial)
    let current = accounts.set_roles(
      original.account_id,
      [EnterpriseUser, AuditReader],
      now,
    )
    assert_denied({ ..trial, api_key_id: Some("old-key"), })
    assert_eq(
      accounts.trial_for_account(original.account_id).unwrap().consumed_requests.unwrap_or(
        0L,
      ),
      0L,
    )
    assert_eq(
      access.credential(issued.credential.key_id).unwrap().consumed_requests,
      0L,
    )
    let stale : Json = { "expected_account": original }
    let stale_reply = service.handle(
      Post,
      original_path + ":suspend",
      headers,
      stale.stringify(),
    )
    assert_eq(stale_reply.status, 409, msg=stale_reply.body)
    assert_true(
      access.credential(issued.credential.key_id).unwrap().revoked_unix_ms
      is None,
    )

    // A callback runs while AccessStore owns its lock. Holding it here lets
    // both operation orders queue deterministically without timing sleeps.
    let holding_access = @async.Mutex()
    let release_access = @async.Mutex()
    holding_access.acquire()
    release_access.acquire()
    let suspend : Json = { "expected_account": current }
    let roles : Json = { "expected_account": current, "roles": ["AuditReader"] }
    let operator = async fn() {
      let body = if operation == ":suspend" { suspend } else { roles }
      service.handle(Post, original_path + operation, headers, body.stringify())
    }
    let request = async fn() {
      try {
        ignore(
          service.consume_personal_trial_key(
            issued.secret,
            Inference,
            Some("text.trial"),
            trial,
          ),
        )
        true
      } catch {
        @access.AccessError::Unauthorized => false
        error => raise error
      }
    }
    let (reply, admitted) = @async.with_timeout(3000, () => {
      @async.with_task_group(group => {
        let holder = group.spawn(() => {
          try
            access.authorize(issued.secret, Inference, now, true, reserve_quota=_ => {
              holding_access.release()
              release_access.acquire()
              release_access.release()
              false
            })
          catch {
            @access.AccessError::QuotaExceeded => ()
            error => raise error
          } noraise {
            _ => fail("test holder must not charge quota")
          }
        })
        holding_access.acquire()
        holding_access.release()
        let await_outer_lock = async fn() {
          while service.trial_account_mutex.try_acquire() {
            service.trial_account_mutex.release()
            @async.pause()
          }
        }
        let (operator_task, request_task) = if operator_first {
          let operator_task = group.spawn(operator)
          await_outer_lock()
          (operator_task, group.spawn(request))
        } else {
          let request_task = group.spawn(request)
          await_outer_lock()
          (group.spawn(operator), request_task)
        }
        @async.pause()
        assert_true(operator_task.try_wait() is None)
        assert_true(request_task.try_wait() is None)
        release_access.release()
        holder.wait()
        (operator_task.wait(), request_task.wait())
      })
    })
    assert_eq(reply.status, 200, msg=reply.body)
    assert_eq(admitted, !operator_first)
    let expected_requests = if admitted { 1L } else { 0L }
    let persisted = access.credential(issued.credential.key_id).unwrap()
    assert_eq(persisted.consumed_requests, expected_requests)
    assert_true(persisted.revoked_unix_ms is Some(_))
    let trial = accounts.trial_for_account(original.account_id).unwrap()
    assert_eq(trial.consumed_requests.unwrap_or(0L), expected_requests)
  }
}
