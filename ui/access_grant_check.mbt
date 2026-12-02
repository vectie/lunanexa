///|
pub fn access_grant_can_revoke(
  state : ConsoleState,
  grant : AccessGrantRow,
) -> Bool {
  state.route == Users &&
  !state.loading &&
  state.access_grant_check is GrantCheckIdle &&
  grant.state == GrantActive &&
  state.remote_list_pages
  .get(AccessGrants)
  .map_or(true, page => !page.loading && !page.failed)
}

///|
pub fn access_grant_confirmation(
  state : ConsoleState,
  grant : AccessGrantRow,
) -> Confirmation {
  confirmation_receipt(
    RevokeAccessGrant(grant.grant_id),
    "\{grant.user_id} · \{access_label(state.locale, grant.role)} · \{grant.scope} · \{grant.expires_at} · \{grant.grant_id}",
  )
}

///|
fn access_grant_check_view(
  state : ConsoleState,
  emit : @rabbita.Emit[ConsoleMessage]?,
) -> @rabbita.Html {
  let locale = state.locale
  match state.access_grant_check {
    GrantCheckIdle => @html.nothing
    GrantCheckPending(grant, _) =>
      @html.p(
        class="secondary",
        attrs=@html.Attrs::build().role("status"),
        localized(
          locale,
          "Checking revocation for \{grant.user_id}…",
          "正在核对 \{grant.user_id} 的撤销状态…",
        ),
      )
    GrantCheckUnconfirmed(grant) =>
      @html.div(class="section-heading", [
        @html.p(
          attrs=@html.Attrs::build().role("status"),
          localized(
            locale,
            "Revocation unconfirmed · \{grant.user_id} · \{grant.scope}",
            "撤销未确认 · \{grant.user_id} · \{grant.scope}",
          ),
        ),
        @html.button(
          type_="button",
          class="quiet-button",
          disabled=state.loading,
          on_click=command(emit, CheckAccessGrantRevocation),
          localized(locale, "Check status", "核对状态"),
        ),
      ])
  }
}
