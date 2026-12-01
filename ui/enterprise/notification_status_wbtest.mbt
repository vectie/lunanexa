///|
test "notification loading and failure are distinct from an empty inbox" {
  let portal = { ..demo_state(), locale: English, route: Notifications, }
  let failed = render({ ..portal, inbox_status: Unavailable, })
  assert_true(failed.contains("Could not load messages."))
  assert_true(failed.contains("Reload"))
  assert_false(failed.contains(enterprise_copy(English, NoNotificationsYet)))
  assert_false(failed.contains("Mark as read"))
  let loading = render({ ..portal, inbox_status: Loading, })
  assert_true(loading.contains("Loading…"))
  assert_false(loading.contains(enterprise_copy(English, NoNotificationsYet)))
  let empty = render({ ..portal, notifications: [], })
  assert_true(empty.contains(enterprise_copy(English, NoNotificationsYet)))
  let inactive_preferences = render({
    ..portal,
    notification_preferences_status: Unavailable,
  })
  assert_true(
    inactive_preferences.contains("Could not load delivery preferences."),
  )
  assert_true(inactive_preferences.contains("Mark as read"))
  assert_false(inactive_preferences.contains("Enable email"))
  let saving = render({ ..portal, inbox_status: Saving, })
  assert_true(saving.contains("Saving…"))
  assert_true(saving.split("Mark as read").next().unwrap().contains("disabled"))
  let unconfirmed = render({ ..portal, inbox_status: Unconfirmed, })
  assert_true(unconfirmed.contains("Could not confirm the change."))
  assert_true(unconfirmed.contains("Mark as read"))
}
