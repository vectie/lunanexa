///|
test "runtime profiles discard obsolete command overrides" {
  let profile = fixture_runtime_profile()
  guard profile.to_json() is Object(fields) else { fail("invalid fixture") }
  fields["arguments"] = ["unsupported"]
  fields["speculative"] = { "method": "unsupported" }
  let parsed : RuntimeProfile = @json.from_json(Json::object(fields))
  assert_true(parsed == profile)
  assert_false(parsed.to_json().stringify().contains("unsupported"))
}
