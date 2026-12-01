///|
#derive(Eq)
pub(all) enum NotificationStatus {
  Idle
  Loading
  Ready
  Saving
  Unconfirmed
  Unavailable
}

///|
#derive(Eq)
pub(all) enum NotificationSection {
  Inbox
  Preferences
}

///|
fn notification_status_view(
  state : EnterpriseState,
  section : NotificationSection,
  status : NotificationStatus,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let live = @html.Attrs::build().role("status").aria_live("polite")
  match status {
    Idle =>
      @html.p(
        class="empty",
        copy(state.locale, "Choose a company.", "请选择企业。"),
      )
    Loading =>
      @html.p(attrs=live, copy(state.locale, "Loading…", "正在加载…"))
    Saving =>
      @html.p(attrs=live, copy(state.locale, "Saving…", "正在保存…"))
    Unconfirmed =>
      @html.p(
        attrs=live,
        copy(
          state.locale,
          "Could not confirm the change.",
          "未能确认变更。",
        ),
      )
    Unavailable =>
      @html.div(class="inline-state", [
        @html.p(
          attrs=live,
          match section {
            Inbox =>
              copy(
                state.locale,
                "Could not load messages.",
                "无法加载消息。",
              )
            Preferences =>
              copy(
                state.locale,
                "Could not load delivery preferences.",
                "无法加载投递偏好。",
              )
          },
        ),
        @html.button(
          type_="button",
          class="quiet-button",
          on_click=command(emit, RefreshNotifications(section)),
          copy(state.locale, "Reload", "重新加载"),
        ),
      ])
    Ready => @html.nothing
  }
}
