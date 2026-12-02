///|
priv enum AccountChangeResult {
  AccountChangeObserved(@ui.AccountView)
  AccountChangeUnverified
  AccountCheckSessionExpired
}

///|
fn same_operator_account(
  left : @ui.AccountView,
  right : @ui.AccountView,
) -> Bool {
  left.account_id == right.account_id &&
  left.subject_ref == right.subject_ref &&
  left.identity_issuer == right.identity_issuer &&
  left.created_unix_ms == right.created_unix_ms
}

///|
fn same_operator_roles(
  left : Array[@ui.UiAccountRole],
  right : Array[@ui.UiAccountRole],
) -> Bool {
  left.length() == right.length() && left.all(role => right.contains(role))
}

///|
fn account_action_suffix(
  action : @ui.DestructiveAction,
  account : @ui.AccountView,
) -> String? {
  match action {
    ActivateAccount(id) if id == account.account_id &&
      account.state is (Invited | Suspended) => Some(":activate")
    SuspendAccount(id) if id == account.account_id && account.state == Active =>
      Some(":suspend")
    RevokeAccount(id) if id == account.account_id && account.state != Revoked =>
      Some(":revoke")
    SetAccountRoles(id, roles) if id == account.account_id &&
      account.state != Revoked &&
      !roles.is_empty() &&
      roles.length() ==
      (
        [PlatformOperator, AuditReader, EnterpriseUser] :
        Array[@ui.UiAccountRole])
      .iter()
      .count_if(role => roles.contains(role)) &&
      !same_operator_roles(roles, account.roles) => Some(":set-roles")
    _ => None
  }
}

///|
fn account_matches_change(
  account : @ui.AccountView,
  before : @ui.AccountView,
  action : @ui.DestructiveAction,
) -> Bool {
  match action {
    ActivateAccount(_) => account.state == Active
    SuspendAccount(_) => account.state == Suspended
    RevokeAccount(_) => account.state == Revoked
    SetAccountRoles(_, roles) =>
      account.state == before.state && same_operator_roles(account.roles, roles)
    _ => false
  }
}

///|
fn account_confirmation(
  account : @ui.AccountView,
  action : @ui.DestructiveAction,
) -> @ui.Confirmation {
  @ui.confirmation_receipt(
    action,
    "\{account.display_name} · \{account.email}",
  )
}

///|
fn clear_account_review(check : @ui.AccountCheck) -> @ui.AccountCheck {
  match check {
    AccountReviewing(_) => AccountCheckIdle
    _ => check
  }
}

///|
fn can_review_account(model : AppModel, account : @ui.AccountView) -> Bool {
  !model.demo_mode &&
  model.console.operator_authenticated &&
  model.console_read_groups.get(AccessReads) is Some(ReadReady) &&
  @ui.account_change_ready(model.console) &&
  model.console.accounts.contains(account)
}

///|
fn prepare_account_change(
  model : AppModel,
  account : @ui.AccountView,
  action : @ui.DestructiveAction,
) -> (AppModel, @rabbita.Cmd) {
  guard can_review_account(model, account) &&
    account_action_suffix(action, account) is Some(_) else {
    return (model, @rabbita.none)
  }
  (
    {
      ..model,
      console: {
        ..model.console,
        account_check: AccountReviewing(account),
        confirmation: Some(account_confirmation(account, action)),
        error_message: None,
        success_message: None,
      },
    },
    @rabbita.none,
  )
}

///|
async fn request_account_change(
  model : AppModel,
  account : @ui.AccountView,
  action : @ui.DestructiveAction,
  suffix : String?,
) -> AccountChangeResult noraise {
  let path = "/v1/accounts/\{account.account_id}"
  if suffix is Some(suffix) {
    let fields = { "expected_account": Json(account) }
    if action is SetAccountRoles(_, roles) {
      fields["roles"] = Json(roles)
    }
    try {
      let observed : @ui.AccountView = @json.from_json(
        parse_console_json(
          request(
            "POST",
            model.endpoint,
            path + suffix,
            model.credential,
            body=Json::object(fields).stringify(),
            timeout_ms=15000,
          ),
        ),
      )
      if same_operator_account(observed, account) &&
        observed.updated_unix_ms >= account.updated_unix_ms &&
        account_matches_change(observed, account, action) {
        return AccountChangeObserved(observed)
      }
    } catch {
      error if http_status_is(error, 401) => return AccountCheckSessionExpired
      _ => ()
    }
  }
  try {
    let observed : @ui.AccountView = @json.from_json(
      parse_console_json(
        request(
          "GET",
          model.endpoint,
          path + "/view",
          model.credential,
          timeout_ms=8000,
        ),
      ),
    )
    if same_operator_account(observed, account) &&
      observed.updated_unix_ms >= account.updated_unix_ms {
      AccountChangeObserved(observed)
    } else {
      AccountChangeUnverified
    }
  } catch {
    error if http_status_is(error, 401) => AccountCheckSessionExpired
    _ => AccountChangeUnverified
  }
}

///|
fn confirm_account_change(
  model : AppModel,
  action : @ui.DestructiveAction,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.console.account_check is AccountReviewing(account) &&
    model.console.confirmation == Some(account_confirmation(account, action)) else {
    return (model, @rabbita.none)
  }
  guard can_review_account(model, account) &&
    account_action_suffix(action, account) is Some(suffix) else {
    return (
      {
        ..model,
        console: {
          ..model.console,
          confirmation: None,
          account_check: AccountCheckIdle,
          error_message: Some(
            console_copy(
              model.console.locale,
              "The account changed. Select it again from the latest list.",
              "账户资料已变化，请从最新列表重新选择。",
            ),
          ),
        },
      },
      @rabbita.none,
    )
  }
  start_account_check(model, account, action, Some(suffix), emit)
}

///|
fn check_account_change(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard !model.demo_mode &&
    model.console.operator_authenticated &&
    !model.console.loading &&
    model.console.route == Users &&
    model.console.account_check is AccountCheckUnconfirmed(account, action) else {
    return (model, @rabbita.none)
  }
  start_account_check(model, account, action, None, emit)
}

///|
fn start_account_check(
  model : AppModel,
  account : @ui.AccountView,
  action : @ui.DestructiveAction,
  suffix : String?,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let id = random_identifier("account-change")
  let next = {
    ..model,
    console: {
      ..model.console,
      account_check: AccountCheckPending(account, action, id),
      confirmation: None,
      error_message: None,
      success_message: None,
    },
  }
  let cmd = @rabbita.perform(
    result => emit(Outcome(AccountChangeChecked(id, result))),
    async fn() noraise {
      request_account_change(model, account, action, suffix)
    },
  )
  (next, cmd)
}

///|
fn latest_operator_account(
  visible : Array[@ui.AccountView],
  incoming : @ui.AccountView,
) -> @ui.AccountView {
  visible
  .iter()
  .find_first(row => {
    same_operator_account(row, incoming) &&
    row.updated_unix_ms > incoming.updated_unix_ms
  })
  .unwrap_or(incoming)
}

///|
fn apply_account_change(
  model : AppModel,
  id : String,
  result : AccountChangeResult,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let state = model.console
  guard state.operator_authenticated &&
    state.account_check is AccountCheckPending(before, action, pending) &&
    id == pending else {
    return (model, @rabbita.none)
  }
  match result {
    AccountCheckSessionExpired => (console_session_lost(model), @rabbita.none)
    AccountChangeObserved(account) if same_operator_account(account, before) &&
      account.updated_unix_ms >= before.updated_unix_ms => {
      let current = latest_operator_account(state.accounts, account)
      let confirmed = account_matches_change(current, before, action)
      if confirmed &&
        !(action is ActivateAccount(_)) &&
        model.credential.has_prefix("lnxs_") &&
        state.authenticated_account.map_or(false, own => {
          same_operator_account(own, current)
        }) {
        let next = console_session_lost(model)
        return (
          {
            ..next,
            console: {
              ..next.console,
              error_message: None,
              success_message: Some(
                console_copy(
                  state.locale,
                  "Account updated. Sign in again.",
                  "账户已更新，请重新登录。",
                ),
              ),
            },
          },
          @rabbita.none,
        )
      }
      let accounts = state.accounts.map(row => {
        if same_operator_account(row, current) {
          current
        } else {
          row
        }
      })
      let choices = state.account_choices.map(choices => {
        choices.map(choice => {
          if choice.account_id == current.account_id &&
            choice.subject_ref == current.subject_ref {
            { ..choice, roles: current.roles, state: current.state, }
          } else {
            choice
          }
        })
      })
      let next = {
        ..model,
        console: {
          ..state,
          accounts,
          account_choices: choices,
          account_check: AccountCheckIdle,
          error_message: if state.route == Users && !confirmed {
            Some(
              console_copy(
                state.locale,
                "Change unconfirmed. The current account is shown.",
                "变更未确认，已显示账户的当前状态。",
              ),
            )
          } else {
            state.error_message
          },
          success_message: if state.route == Users && confirmed {
            Some(
              console_copy(
                state.locale,
                "Account updated.",
                "账户已更新。",
              ),
            )
          } else {
            state.success_message
          },
        },
      }
      if state.route == Users &&
        state.access_record_account == current.account_id &&
        (
          before.state != current.state ||
          !same_operator_roles(before.roles, current.roles)
        ) {
        return schedule_operator_page(next, AccessRecords, "", 0, emit)
      }
      (next, @rabbita.none)
    }
    _ =>
      (
        {
          ..model,
          console: {
            ..state,
            account_check: AccountCheckUnconfirmed(before, action),
          },
        },
        @rabbita.none,
      )
  }
}
