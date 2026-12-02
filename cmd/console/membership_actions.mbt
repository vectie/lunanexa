///|
priv enum MembershipRevocationResult {
  MembershipObserved(@portal.EnterpriseMembership)
  MembershipUnverified
  MembershipSessionExpired
}

///|
fn same_membership(
  observed : @portal.EnterpriseMembership,
  expected : @portal.EnterpriseMembership,
) -> Bool {
  { ..observed, active: expected.active, } == expected
}

///|
fn membership_target_current(
  model : AppModel,
  target : @ui.MembershipTarget,
) -> Bool {
  !model.demo_mode &&
  model.console.operator_authenticated &&
  model.console_read_groups.get(AccessReads) is Some(ReadReady) &&
  model.console.access_packages.any(item => {
    @ui.membership_revoke_target(model.console, item) == Some(target)
  })
}

///|
fn dismiss_membership_review(state : @ui.ConsoleState) -> @ui.ConsoleState {
  match (state.membership_check, state.confirmation) {
    (MembershipReviewing(_), Some({ action: RevokeEnterpriseMembership(_), .. })
    ) => { ..state, membership_check: MembershipIdle, confirmation: None, }
    (MembershipReviewing(_), _) =>
      { ..state, membership_check: MembershipIdle, }
    _ => state
  }
}

///|
fn prepare_membership_revocation(
  model : AppModel,
  target : @ui.MembershipTarget,
) -> (AppModel, @rabbita.Cmd) {
  guard membership_target_current(model, target) else {
    return (model, @rabbita.none)
  }
  (
    {
      ..model,
      console: {
        ..model.console,
        membership_check: MembershipReviewing(target),
        confirmation: Some(
          @ui.membership_confirmation(model.console.locale, target),
        ),
        error_message: None,
        success_message: None,
      },
    },
    @rabbita.none,
  )
}

///|
async fn request_membership_revocation(
  model : AppModel,
  expected : @portal.EnterpriseMembership,
  revoke~ : Bool,
) -> MembershipRevocationResult noraise {
  let path = "/v1/portal/operator/memberships"
  if revoke {
    let intent : Json = {
      "membership_id": expected.membership_id,
      "expected_membership": Json(expected),
    }
    try {
      let observed : @portal.EnterpriseMembership = @json.from_json(
        parse_console_json(
          request(
            "POST",
            model.endpoint,
            path + ":revoke",
            model.credential,
            body=intent.stringify(),
            timeout_ms=15000,
          ),
        ),
      )
      if !observed.active && same_membership(observed, expected) {
        return MembershipObserved(observed)
      }
    } catch {
      error if http_status_is(error, 401) => return MembershipSessionExpired
      _ => ()
    }
  }
  try {
    let observed : @portal.EnterpriseMembership = @json.from_json(
      parse_console_json(
        request(
          "GET",
          model.endpoint,
          path + "/" + expected.membership_id,
          model.credential,
          timeout_ms=8000,
        ),
      ),
    )
    if same_membership(observed, expected) {
      MembershipObserved(observed)
    } else {
      MembershipUnverified
    }
  } catch {
    error if http_status_is(error, 401) => MembershipSessionExpired
    _ => MembershipUnverified
  }
}

///|
fn start_membership_check(
  model : AppModel,
  target : @ui.MembershipTarget,
  revoke~ : Bool,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let id = random_identifier("membership-revocation")
  let next = {
    ..model,
    console: {
      ..model.console,
      membership_check: MembershipChecking(target, id),
      confirmation: None,
      error_message: None,
      success_message: None,
    },
  }
  let cmd = @rabbita.perform(
    result => emit(Outcome(MembershipRevocationChecked(id, result))),
    async fn() noraise {
      request_membership_revocation(model, target.membership, revoke~)
    },
  )
  (next, cmd)
}

///|
fn confirm_membership_revocation(
  model : AppModel,
  membership_id : String,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let state = model.console
  guard state.membership_check is MembershipReviewing(target) &&
    target.membership.membership_id == membership_id &&
    state.confirmation ==
    Some(@ui.membership_confirmation(state.locale, target)) else {
    return (model, @rabbita.none)
  }
  guard membership_target_current(model, target) else {
    return (
      {
        ..model,
        console: {
          ..dismiss_membership_review(state),
          error_message: Some(
            console_copy(
              state.locale,
              "The membership changed. Select it from the current list.",
              "成员记录已变化，请从当前列表重新选择。",
            ),
          ),
        },
      },
      @rabbita.none,
    )
  }
  start_membership_check(model, target, revoke=true, emit)
}

///|
fn recheck_membership_revocation(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard !model.demo_mode &&
    model.console.operator_authenticated &&
    !model.console.loading &&
    model.console.route == Users &&
    model.console.membership_check is MembershipUnconfirmed(target) else {
    return (model, @rabbita.none)
  }
  start_membership_check(model, target, revoke=false, emit)
}

///|
fn mark_membership_revoked(
  row : @ui.AccessPackageView,
  membership : @portal.EnterpriseMembership,
) -> @ui.AccessPackageView {
  {
    ..row,
    membership: Some(membership),
    membership_ready: false,
    can_enable: false,
    ready: false,
    state: "MembershipRevoked",
  }
}

///|
fn apply_membership_revocation(
  model : AppModel,
  id : String,
  result : MembershipRevocationResult,
) -> (AppModel, @rabbita.Cmd) {
  let state = model.console
  guard state.operator_authenticated &&
    state.membership_check is MembershipChecking(target, pending) &&
    pending == id else {
    return (model, @rabbita.none)
  }
  let next = match result {
    MembershipSessionExpired =>
      return (console_session_lost(model), @rabbita.none)
    MembershipObserved(observed) if same_membership(observed, target.membership) => {
      let already_revoked = state.access_packages.any(row => {
        row.membership is Some(current) &&
        !current.active &&
        same_membership(current, observed)
      })
      let revoked = !observed.active || already_revoked
      {
        ..state,
        access_packages: if observed.active {
          state.access_packages
        } else {
          state.access_packages.map(row => {
            if row.membership is Some(current) &&
              same_membership(current, observed) {
              mark_membership_revoked(row, observed)
            } else {
              row
            }
          })
        },
        membership_check: MembershipIdle,
        success_message: if state.route == Users && revoked {
          Some(
            console_copy(
              state.locale,
              "Membership revoked · \{target.person_label} · \{target.organization_label}",
              "成员权限已撤销 · \{target.person_label} · \{target.organization_label}",
            ),
          )
        } else {
          state.success_message
        },
        error_message: if state.route == Users && !revoked {
          Some(
            console_copy(
              state.locale,
              "Revocation unconfirmed. The membership is still active.",
              "未确认撤销，成员权限仍有效。",
            ),
          )
        } else {
          state.error_message
        },
      }
    }
    _ => { ..state, membership_check: MembershipUnconfirmed(target), }
  }
  ({ ..model, console: next, }, @rabbita.none)
}
