///|
test "independent unkeyed OpenAI requests get distinct identities within one millisecond" {
  let value = decode_openai_chat(
    "{\"model\":\"hosted.fixture\",\"messages\":[{\"role\":\"user\",\"content\":\"same prompt\"}]}",
  ).unwrap()
  let authority : @access.ApiAuthorization = {
    key_id: "fixture-key",
    tenant_ref: "tenant",
    subject_ref: "subject",
    organization_id: "organization",
    project_id: "project",
  }
  let now = 1788015700000L
  let budgets = @settings.default_global_admin_settings().request_budgets
  for stream in [false, true] {
    let (first, first_digest) = openai_workload(
      value,
      authority,
      {},
      stream,
      now,
      budgets,
    )
    let (second, second_digest) = openai_workload(
      value,
      authority,
      {},
      stream,
      now,
      budgets,
    )
    assert_not_eq(first.idempotency_key, second.idempotency_key)
    assert_not_eq(first.workload_id, second.workload_id)
    assert_not_eq(first_digest, second_digest)
    assert_eq(first.deadline_unix_ms, second.deadline_unix_ms)
    @contracts.validate_workload(first)
    @contracts.validate_workload(second)
  }
}

///|
test "OpenAI explicit retry keys keep their prior identity without entropy" {
  let value = decode_openai_chat(
    "{\"model\":\"hosted.fixture\",\"messages\":[{\"role\":\"user\",\"content\":\"same prompt\"}]}",
  ).unwrap()
  let authority : @access.ApiAuthorization = {
    key_id: "fixture-key",
    tenant_ref: "tenant",
    subject_ref: "subject",
    organization_id: "organization",
    project_id: "project",
  }
  let now = 1788015700000L
  let budgets = @settings.default_global_admin_settings().request_budgets
  let no_entropy = fn(_size : Int32) { None }
  let headers = { "Idempotency-Key": "known-retry-key" }
  let (request, digest) = openai_workload(
    value,
    authority,
    headers,
    false,
    now,
    budgets,
    entropy=no_entropy,
  )
  let old_identity : Json = [
    body_identity(value),
    authority.tenant_ref,
    authority.key_id,
    "known-retry-key",
    now,
  ]
  assert_eq(digest, digest_hex(old_identity.stringify()))
  assert_eq(request.idempotency_key, "known-retry-key")
  let (retried, _) = openai_workload(
    value,
    authority,
    headers,
    false,
    now + 1L,
    budgets,
    entropy=no_entropy,
  )
  assert_eq(idempotency_scope(request), idempotency_scope(retried))
  try
    openai_workload(
      value,
      authority,
      {},
      false,
      now,
      budgets,
      entropy=no_entropy,
    )
  catch {
    OpenAiRequestEntropyUnavailable => {
      let failure = openai_request_identity_unavailable()
      assert_eq(failure.status, 503)
      assert_true(
        @json.parse(failure.body)
        is {
          "error": {
            "code": "RequestIdentityUnavailable",
            "retryable": true,
            ..
          },
          ..
        },
      )
    }
  } noraise {
    _ => fail("unkeyed requests need an allocated identity")
  }
}
