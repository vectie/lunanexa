///|
test "company key probe requires a completed stream with a valid answer" {
  let content =
    #|data: {"choices":[{"delta":{"content":"4"},"finish_reason":null}]}
    #|
  let stop =
    #|data: {"choices":[{"delta":{},"finish_reason":"stop"}]}
    #|
  let done = "data: [DONE]\n\n"
  assert_true(company_key_probe_stream_answer(content + stop + done))
  assert_false(company_key_probe_stream_answer(content + stop))
  assert_false(company_key_probe_stream_answer(content + done))
  assert_false(company_key_probe_stream_answer(stop + done))
  assert_false(
    company_key_probe_stream_answer(
      content +
      stop +
      "data: {\"error\":{\"code\":\"RuntimeUnavailable\"}}\n" +
      done,
    ),
  )
}

///|
test "probe checks model, answer, order and terminal events" {
  let raw =
    #|{"model":"active","choices":[{"message":{"content":"4"},"finish_reason":"stop"}]}
  assert_true(company_key_probe_answer(raw, "active"))
  assert_false(company_key_probe_answer(raw, "other"))
  let delta = "data: {\"model\":\"active\",\"choices\":[{\"delta\":{\"content\":\"4\"}}]}\n"
  let stop = "data: {\"choices\":[{\"finish_reason\":\"stop\"}]}\n"
  let done = "data: [DONE]\n"
  assert_false(company_key_probe_stream_answer(delta + done + stop))
  assert_false(
    company_key_probe_stream_answer(delta + stop + done, model="other"),
  )
  assert_false(company_key_probe_stream_answer(delta + stop + done + delta))
}
