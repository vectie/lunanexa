///|
test "token binding is origin scoped" {
  let key = token_binding(v("https://example.org/a"))
  assert_eq(s(key, "origin"), "https://example.org")
  assert_eq(
    s(key, "secretKey"),
    s(token_binding(v("https://example.org:443/b")), "secretKey"),
  )
  assert_not_eq(
    s(key, "secretKey"),
    s(token_binding(v("https://example.org:444/b")), "secretKey"),
  )
}
