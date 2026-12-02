///|
#derive(Eq)
pub(all) enum AccountCheck {
  AccountCheckIdle
  AccountReviewing(AccountView)
  AccountCheckPending(AccountView, DestructiveAction, String)
  AccountCheckUnconfirmed(AccountView, DestructiveAction)
}

///|
pub fn account_change_ready(state : ConsoleState) -> Bool {
  state.route == Users &&
  !state.loading &&
  state.account_check is (AccountCheckIdle | AccountReviewing(_)) &&
  state.remote_list_pages
  .get(Accounts)
  .map_or(true, page => !page.loading && !page.failed)
}

///|
fn account_check_view(
  state : ConsoleState,
  emit : @rabbita.Emit[ConsoleMessage]?,
) -> @rabbita.Html {
  let locale = state.locale
  match state.account_check {
    AccountCheckIdle | AccountReviewing(_) => @html.nothing
    AccountCheckPending(account, _, _) =>
      @html.p(
        class="secondary",
        attrs=@html.Attrs::build().role("status"),
        localized(
          locale,
          "Checking the change for \{account.display_name}…",
          "正在核对 \{account.display_name} 的账户变更…",
        ),
      )
    AccountCheckUnconfirmed(account, _) =>
      @html.div(class="section-heading", [
        @html.p(
          attrs=@html.Attrs::build().role("status"),
          localized(
            locale,
            "Change unconfirmed · \{account.display_name}",
            "账户变更未确认 · \{account.display_name}",
          ),
        ),
        @html.button(
          type_="button",
          class="quiet-button",
          disabled=state.loading,
          on_click=command(emit, CheckAccountChange),
          localized(locale, "Check status", "核对状态"),
        ),
      ])
  }
}

///|
fn account_action_label(
  locale : @i18n.Locale,
  action : DestructiveAction,
) -> String? {
  match action {
    ActivateAccount(_) =>
      Some(localized(locale, "Activate account", "激活账户"))
    SuspendAccount(_) =>
      Some(localized(locale, "Suspend sign-in", "暂停登录"))
    RevokeAccount(_) =>
      Some(localized(locale, "Revoke account", "撤销账户"))
    SetAccountRoles(_, _) =>
      Some(localized(locale, "Change roles", "更改角色"))
    _ => None
  }
}
