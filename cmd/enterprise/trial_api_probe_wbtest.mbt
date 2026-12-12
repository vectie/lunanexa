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
  guard company_probe_summary(partial, "selected", English, "A") is Err(msg) else {
    fail("broken stream")
  }
  assert_true(msg.contains("Chat ✓"))
  assert_true(msg.contains("Stream"))
  let inference_only : Json = {
    "stream_revision": "A",
    "completion_revision": "A",
    "ok": true,
    "discovery": false,
    "passed": ["completion", "stream"],
    "model": "selected",
    "stage": "complete",
    "status": 200,
  }
  assert_true(
    company_probe_summary(inference_only, "selected", English, "A") is Ok(_),
  )
  assert_true(
    company_probe_summary(inference_only, "another", English, "A") is Err(_),
  )
  // Even if the page returns to A after B, neither observation alone is proof.
  guard inference_only is Object(fields) else { fail("object") }
  fields["stream_revision"] = "B"
  assert_true(
    company_probe_summary(inference_only, "selected", English, "A") is Err(_),
  )
  assert_true(
    company_probe_summary(inference_only, "selected", English, "B") is Err(_),
  )
  fields.remove("stream_revision")
  assert_true(
    company_probe_summary(inference_only, "selected", English, "A") is Err(_),
  )
}

///|
test "retry validates only the stream receipt and never certifies a full check" {
  let result : Json = {
    "stream_revision": "A",
    "ok": true,
    "discovery": false,
    "passed": ["stream"],
    "model": "selected",
    "stream_only": true,
    "stage": "complete",
    "status": 200,
  }
  assert_true(company_probe_summary(result, "selected", English, "A") is Err(_))
  guard company_probe_summary(
      result,
      "selected",
      English,
      "A",
      stream_only=true,
    )
    is Ok(message) else {
    fail("stream retry")
  }
  assert_true(message.contains("Stream ✓"))
  assert_false(message.contains("Chat"))
  assert_false(message.contains("Listing"))
}
