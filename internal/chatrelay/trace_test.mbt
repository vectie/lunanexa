///|
test "client trace identifiers are optional, bounded and ASCII" {
  assert_eq(@chatrelay.trace_id(None), None)
  assert_eq(@chatrelay.trace_id(Some("  A:1-2_3.4 ")), Some("A:1-2_3.4"))
  let limit = "x".repeat(128)
  assert_eq(@chatrelay.trace_id(Some(limit)), Some(limit))
  for
    invalid in ["", " ", limit + "y", "ab cd", "a,b", "a\r\nb", "a/b", "中文"] {
    assert_eq(@chatrelay.trace_id(Some(invalid)), None)
  }
}
