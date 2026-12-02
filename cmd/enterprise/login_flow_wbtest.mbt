///|
test "customer login distinguishes a temporary lock from wrong password" {
  let locked = gateway_auth_refusal(
    ChineseSimplified,
    { status: 429, body: "{\"error\":\"account-temporarily-locked\"}", },
    false,
  )
  assert_true(locked.contains("暂时锁定"))
  assert_false(locked.contains("密码不正确"))
  let rejected = gateway_auth_refusal(
    ChineseSimplified,
    { status: 401, body: "{\"error\":\"invalid-credentials\"}", },
    false,
  )
  assert_true(rejected.contains("注册手机号或邮箱"))
  assert_true(rejected.contains("账号或密码不正确"))
}

///|
test "ambiguous registration offers sign-in while password timeout offers retry" {
  let timeout = { status: 0, body: "", }
  assert_eq(
    gateway_auth_refusal(ChineseSimplified, timeout, true),
    "注册结果尚未确认，请尝试用该账号登录。",
  )
  assert_eq(
    gateway_auth_refusal(ChineseSimplified, timeout, false),
    "登录超时，请重试。",
  )
  let payload = @json.parse(
    registration_body(" +8613800138000 ", "Fixture", "fixture-secret"),
  )
  assert_true(
    payload is { "phone": "+8613800138000", "audience": "enterprise", .. },
  )
}
