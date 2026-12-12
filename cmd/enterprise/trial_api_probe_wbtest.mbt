///|
test "probe receipts keep partial progress and bind the selected model" {
  let partial : Json = {
    "ok": false,
    "discovery": true,
    "passed": ["models", "completion"],
    "model": "selected",
    "stage": "stream",
    "status": 200,
  }
  guard company_probe_summary(partial, "selected", English) is Err(msg) else {
    fail("broken stream")
  }
  assert_true(msg.contains("Chat ✓"))
  assert_true(msg.contains("Stream"))
  let inference_only : Json = {
    "ok": true,
    "discovery": false,
    "passed": ["completion", "stream"],
    "model": "selected",
    "stage": "complete",
    "status": 200,
  }
  assert_true(
    company_probe_summary(inference_only, "selected", English) is Ok(_),
  )
  assert_true(
    company_probe_summary(inference_only, "another", English) is Err(_),
  )
}

///|
test "retry validates only the stream receipt and never certifies a full check" {
  let result : Json = {
    "ok": true,
    "discovery": false,
    "passed": ["stream"],
    "model": "selected",
    "stream_only": true,
    "stage": "complete",
    "status": 200,
  }
  assert_true(company_probe_summary(result, "selected", English) is Err(_))
  guard company_probe_summary(result, "selected", English, stream_only=true)
    is Ok(message) else {
    fail("stream retry")
  }
  assert_true(message.contains("Stream ✓"))
  assert_false(message.contains("Chat"))
  assert_false(message.contains("Listing"))
}
