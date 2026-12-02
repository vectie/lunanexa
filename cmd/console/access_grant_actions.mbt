///|
priv enum AccessGrantCheckResult {
  GrantStateObserved(@ui.AccessGrantRow)
  GrantStateUnverified
  GrantCheckSessionExpired
}

///|
fn operator_access_grant_row(
  grant : @workspace.WorkspaceAccessGrant,
) -> @ui.AccessGrantRow {
  {
    grant_id: grant.grant_id,
    user_id: grant.user_id,
    role: grant.access,
    scope: grant.tenant_ref,
    state: grant.state,
    expires_at: format_unix_ms(grant.expires_unix_ms, "Unavailable"),
  }
}

///|
fn same_access_grant(
  left : @ui.AccessGrantRow,
  right : @ui.AccessGrantRow,
) -> Bool {
  { ..left, state: right.state, } == right
}

///|
async fn request_access_grant_check(
  model : AppModel,
  grant : @ui.AccessGrantRow,
  revoke~ : Bool,
) -> AccessGrantCheckResult noraise {
  if revoke {
    try {
      let value = parse_console_json(
        request(
          "POST",
          model.endpoint,
          "/v1/workspace/access-grants/\{grant.grant_id}:revoke",
          model.credential,
          timeout_ms=15000,
        ),
      )
      if value is { "access_grant": persisted, "receipt": String(receipt), .. } &&
        receipt != "" {
        let current = operator_access_grant_row(@json.from_json(persisted))
        if current.state == GrantRevoked && same_access_grant(current, grant) {
          return GrantStateObserved(current)
        }
      }
    } catch {
      error if http_status_is(error, 401) => return GrantCheckSessionExpired
      _ => ()
    }
  }
  try {
    let kind : @ui.OperatorList = AccessGrants
    let query : @operator_read.PageQuery = {
      list: kind.read_key(),
      query: grant.grant_id,
      account_id: "",
      cursor: "",
    }
    let response : @operator_read.ReadPage = @json.from_json(
      parse_console_json(
        request(
          "POST",
          model.endpoint,
          "/v1/operator/list-page",
          model.credential,
          body=Json(query).stringify(),
          timeout_ms=8000,
        ),
      ),
    )
    for item in response.items {
      if item is { "grant_id": String(id), .. } && id == grant.grant_id {
        let current = operator_access_grant_row(@json.from_json(item))
        if same_access_grant(current, grant) {
          return GrantStateObserved(current)
        }
      }
    }
    GrantStateUnverified
  } catch {
    error if http_status_is(error, 401) => GrantCheckSessionExpired
    _ => GrantStateUnverified
  }
}

///|
fn candidate_access_grant(
  model : AppModel,
  grant_id : String,
) -> @ui.AccessGrantRow? {
  guard model.demo_mode ||
    (
      model.console.operator_authenticated &&
      model.console_read_groups.get(AccessReads) is Some(ReadReady)
    ) else {
    return None
  }
  model.console.access_grants
  .iter()
  .find_first(grant => {
    grant.grant_id == grant_id &&
    @ui.access_grant_can_revoke(model.console, grant)
  })
}

///|
fn prepare_access_grant_revocation(
  model : AppModel,
  grant_id : String,
) -> (AppModel, @rabbita.Cmd) {
  guard candidate_access_grant(model, grant_id) is Some(grant) else {
    return (model, @rabbita.none)
  }
  (
    {
      ..model,
      console: {
        ..model.console,
        confirmation: Some(@ui.access_grant_confirmation(model.console, grant)),
      },
    },
    @rabbita.none,
  )
}

///|
fn confirm_access_grant_revocation(
  model : AppModel,
  grant_id : String,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard !model.demo_mode &&
    model.console.confirmation is Some(confirmation) &&
    confirmation.action == RevokeAccessGrant(grant_id) else {
    return (model, @rabbita.none)
  }
  guard candidate_access_grant(model, grant_id) is Some(grant) &&
    confirmation == @ui.access_grant_confirmation(model.console, grant) else {
    return (
      {
        ..model,
        console: {
          ..model.console,
          confirmation: None,
          error_message: Some(
            console_copy(
              model.console.locale,
              "The grant is no longer current. Select it again from the updated list.",
              "授权记录已变化，请从最新列表重新选择。",
            ),
          ),
        },
      },
      @rabbita.none,
    )
  }
  start_access_grant_check(model, grant, revoke=true, emit)
}

///|
fn check_access_grant_revocation(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard !model.demo_mode &&
    model.console.operator_authenticated &&
    !model.console.loading &&
    model.console.route == Users &&
    model.console.access_grant_check is GrantCheckUnconfirmed(grant) else {
    return (model, @rabbita.none)
  }
  start_access_grant_check(model, grant, revoke=false, emit)
}

///|
fn start_access_grant_check(
  model : AppModel,
  grant : @ui.AccessGrantRow,
  revoke~ : Bool,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let id = random_identifier("access-grant")
  let next = {
    ..model,
    console: {
      ..model.console,
      access_grant_check: GrantCheckPending(grant, id),
      confirmation: None,
      success_message: None,
      error_message: None,
    },
  }
  let cmd = @rabbita.perform(
    result => emit(Outcome(AccessGrantChecked(id, result))),
    async fn() noraise { request_access_grant_check(model, grant, revoke~) },
  )
  (next, cmd)
}

///|
fn apply_access_grant_check(
  model : AppModel,
  id : String,
  result : AccessGrantCheckResult,
) -> (AppModel, @rabbita.Cmd) {
  let state = model.console
  guard state.operator_authenticated &&
    state.access_grant_check is GrantCheckPending(grant, pending) &&
    id == pending else {
    return (model, @rabbita.none)
  }
  let state = match result {
    GrantCheckSessionExpired =>
      return (console_session_lost(model), @rabbita.none)
    GrantStateUnverified =>
      { ..state, access_grant_check: GrantCheckUnconfirmed(grant), }
    GrantStateObserved(current) => {
      let rows = state.access_grants.map(row => {
        if same_access_grant(row, grant) && row.state != GrantRevoked {
          current
        } else {
          row
        }
      })
      let revoked = current.state == GrantRevoked ||
        rows.any(row => {
          same_access_grant(row, grant) && row.state == GrantRevoked
        })
      {
        ..state,
        access_grants: rows,
        access_grant_check: GrantCheckIdle,
        error_message: if state.route == Users && !revoked {
          Some(
            console_copy(
              state.locale,
              "Revocation was not confirmed. The current grant status is shown.",
              "未确认撤销，已显示此授权的当前状态。",
            ),
          )
        } else {
          state.error_message
        },
        success_message: if state.route == Users && revoked {
          Some(
            console_copy(
              state.locale,
              "Access grant revoked.",
              "访问授权已撤销。",
            ),
          )
        } else {
          state.success_message
        },
      }
    }
  }
  ({ ..model, console: state, }, @rabbita.none)
}
