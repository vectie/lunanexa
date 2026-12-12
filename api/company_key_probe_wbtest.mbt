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

///|
test "promotion proof needs the expected answer and a complete generation" {
  assert_true(
    verified_candidate_output({ "output_text": " 4\n", "finish_reason": "stop" }),
  )
  assert_false(
    verified_candidate_output({
      "output_text": "wrong",
      "finish_reason": "stop",
    }),
  )
  assert_false(
    verified_candidate_output({ "output_text": "4", "finish_reason": "length" }),
  )
  assert_false(verified_candidate_output({ "output_text": "4" }))
  assert_false(
    verified_candidate_output({
      "output_text": "4",
      "finish_reason": "stop",
      "error": "failed",
    }),
  )
  assert_eq(
    probe_reference("error · runtime-1234567890abcdef\" other"),
    Some("runtime-1234567890abcdef"),
  )
  assert_eq(probe_reference("runtime-1234567890abcdef1234"), None)
  assert_eq(probe_reference("runtime-example"), None)
}

///|
test "image proof is bound to the tested artifact, recipe and runtime" {
  let raw : Json = {
    "template_id": "tested",
    "version": "v1",
    "artifact": "sha256:" + "c".repeat(64),
    "image": "sha256:" + "d".repeat(64),
    "image_input": true,
    "tool_calling": false,
  }
  let records = recipe_evidence(Json([raw]).stringify())
  let item = records[("tested", "v1")]
  let base = machine_dedicated_template()
  assert_true(base.artifact.digest != item.artifact)
  assert_true(base.runtime.image_digest != item.image)
  let tested = {
    ..base,
    template_id: item.template_id,
    version: item.version,
    runtime: { ..base.runtime, image_digest: item.image, },
    artifact: { ..base.artifact, digest: item.artifact, },
  }
  assert_true(verified_features(records, tested).image)
  assert_false(verified_features(records, tested).tools)
  let tools_only = { ..item, image_input: false, tool_calling: true, }
  let alternate = Map([(("tested", "v1"), tools_only)])
  assert_true(verified_features(alternate, tested).tools)
  assert_false(verified_features(alternate, tested).image)
  assert_false(
    verified_features(records, { ..tested, artifact: base.artifact, }).image,
  )
  assert_false(verified_features(records, { ..tested, version: "v2", }).image)
  assert_false(
    verified_features(records, { ..tested, runtime: base.runtime, }).image,
  )
  let duplicate = Some(recipe_evidence(Json([raw, raw]).stringify())) catch {
    _ => None
  }
  assert_true(duplicate is None)
}

///|
test "only a terminal dispatch fingerprint confirms the serving release" {
  let tag = company_release("assignment-a")
  let answer : Json = {
    "model": "test",
    "choices": [{ "message": { "content": "4" }, "finish_reason": "stop" }],
  }
  let evidence : DispatchEvidence = { revision: None, }
  assert_true(
    company_key_probe_answer(
      with_release(answer, Some(tag)).stringify(),
      "test",
      evidence~,
    ),
  )
  assert_eq(evidence.revision, Some(tag))
  let chunk : Json = {
    "model": "test",
    "choices": [{ "delta": { "content": "4" }, "finish_reason": "stop" }],
  }
  let frame = with_release(chunk, Some(company_release("assignment-b"))).stringify()
  assert_true(
    company_key_probe_stream_answer(
      "data: " + frame + "\n\ndata: [DONE]\n",
      model="test",
      evidence~,
    ),
  )
  assert_true(evidence.revision != Some(tag))
  assert_eq(release_fingerprint(with_release({}, None)), None)
  assert_eq(release_fingerprint({ "system_fingerprint": "private-path" }), None)
}
