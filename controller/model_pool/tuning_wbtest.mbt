///|
test "journal tuning remains readable without any command-generation surface" {
  let tuning : Tuning = @json.from_json(default_tuning().to_json())
  assert_true(tuning == default_tuning())
}
