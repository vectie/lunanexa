///|
test "primary routes stay directly reachable even on the account page" {
  let selected = demo_state().update(Navigate(AccountAccess))
  assert_eq(selected.route, AccountAccess)
  let page = render({ ..selected, locale: ChineseSimplified, })
  assert_true(page.contains(">算力</button>"))
  assert_true(page.contains(">模型</button>"))
  assert_true(page.contains(">应用</button>"))
  assert_false(page.contains("aria-controls=\"enterprise-navigation\""))
}

///|
test "inactive key history stays collapsed and excludes retained secrets" {
  let base = demo_state()
  let active = {
    ..base.api_keys[0],
    key_id: "key-current",
    display_name: "Current integration",
    maximum_requests: 0L,
  }
  let old = {
    ..active,
    key_id: "key-revoked",
    display_name: "Old integration",
    revoked_unix_ms: Some(1L),
  }
  let html = render({
    ..base,
    route: AccountAccess,
    api_keys: [old, active],
    revealed_api_key: Some({
      key_id: old.key_id,
      secret: "retained-secret-must-not-render",
    }),
  })
  assert_true(html.contains("<summary>Inactive keys (1)</summary>"))
  assert_true(html.contains("Current integration"))
  assert_true(html.contains("Old integration"))
  assert_false(html.contains("retained-secret-must-not-render"))
  assert_true(
    html.find("Current integration").unwrap() <
    html.find("Inactive keys (1)").unwrap(),
  )
}
