///|
test "operator login separates permission denial from expired session and wrong password" {
  let denied = password_login_refusal(ChineseSimplified, {
    status: 403,
    body: "{\"error\":\"operator-access-denied\"}",
  })
  assert_true(denied.contains("身份验证已通过"))
  assert_true(denied.contains("没有平台运维权限"))
  assert_false(denied.contains("过期"))
  let locked = password_login_refusal(ChineseSimplified, {
    status: 429,
    body: "{\"error\":\"account-temporarily-locked\"}",
  })
  assert_true(locked.contains("暂时锁定"))
  assert_false(locked.contains("密码不正确"))
}

///|
#warnings("-alert_unstable")
test "operator denial has a customer portal exit and does not modify credential authority" {
  let base = deferred_read_test_model(Overview)
  let model = {
    ..base,
    console: { ..base.console, locale: ChineseSimplified, },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (denied, _) = update_live(
    model,
    OperatorLoginRefused(
      ChineseSimplified,
      operator_access_denied_notice(ChineseSimplified),
    ),
    emit,
  )
  assert_eq(denied.credential, model.credential)
  let html = login_view(denied, emit).render_to_string()
  assert_true(html.contains("href=\"/user/\""))
  assert_true(html.contains("没有平台运维权限"))
  assert_true(html.contains("注册邮箱／登录名"))
}

///|
test "operator password submission waits for session bootstrap and prevents repeats" {
  let base = deferred_read_test_model(Overview)
  let checking = {
    ..base,
    credential: "",
    login_username: "fixture@example.test",
    login_password: "fixture-password-123",
    console: { ..base.console, loading: true, operator_authenticated: false, },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  assert_true(update_live(checking, OperatorLoginSubmitted, emit).0 == checking)
  let (ready, _) = update_live(checking, GatewaySessionUnavailable, emit)
  assert_false(ready.console.loading)
  assert_eq(ready.login_username, checking.login_username)
  let (submitted, _) = update_live(ready, OperatorLoginSubmitted, emit)
  assert_true(submitted.console.loading)
  assert_true(
    update_live(submitted, OperatorLoginSubmitted, emit).0 == submitted,
  )
}
