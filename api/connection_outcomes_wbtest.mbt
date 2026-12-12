///|
test "connection outcomes count metered client completions once across keys and Beijing days" {
  let day = 86400000L
  // One second before midnight in Beijing.
  let first = 10L * day + 57600000L - 1000L
  let now = first + 7L * day
  let key : @access.ApiCredentialView = {
    key_id: "a",
    subject_ref: "user",
    tenant_ref: "tenant",
    organization_id: Some("org"),
    project_id: Some("project"),
    display_name: "test",
    scopes: [Inference],
    allowed_models: ["model"],
    issued_unix_ms: 1L,
    expires_unix_ms: now + 1L,
    revoked_unix_ms: None,
    maximum_requests: 0L,
    model_sources: None,
    consumed_requests: 0L,
  }
  let event : @contracts.AuditEvent = {
    sequence: 1L,
    event_id: "event",
    timestamp_unix_ms: first,
    actor: "credential-scope:api-key:a",
    policy_version: "v1",
    action: "workload.invoke",
    target: "model",
    prior_state: "running",
    next_state: "succeeded",
    result: "accepted",
    correlation_receipt: "workload:openai-client-a:digest",
    previous_hash: "",
    event_hash: "",
  }
  let usage : @commercial.UsageObservation = {
    event_id: "u",
    organization_id: "org",
    project_id: "project",
    actor_ref: "user",
    workload_id: "openai-client-a",
    node_id: "node",
    lease_epoch: 0L,
    meter: "accelerator-second",
    quantity: 1L,
    unit: "second",
    started_unix_ms: first - 500L,
    ended_unix_ms: first,
    observed_unix_ms: first,
  }
  let rotated = { ..key, key_id: "b", }
  let version = company_release("assignment-1")
  let tagged = { ..event, prior_state: "running@" + version, }
  let charge = inference_charge_identity(usage.workload_id, "org", "project")
  let usage_id = "usage-\{charge[:32]}"
  let receipts = Map([(usage_id, { ..usage, event_id: usage_id, })])
  let verified = recent_completions(
    [key, rotated],
    [
      {
        ..tagged,
        action: "workload.invoke.stream",
        timestamp_unix_ms: first + 1L,
      },
      tagged,
      { ..tagged, next_state: "failed", timestamp_unix_ms: now, },
      {
        ..tagged,
        timestamp_unix_ms: now,
        correlation_receipt: "workload:openai-probe-test:receipt",
      },
    ],
    receipts,
    now,
  )
  let completed = verified["a"]["model"]
  assert_eq(completed.completed_unix_ms, first + 1L)
  assert_eq(completed.revision, version)
  assert_false(verified.contains("b"))
  assert_true(recent_completions([key], [event], receipts, now).is_empty())
  assert_true(recent_completions([key], [tagged], Map([]), now).is_empty())
  for
    other in [
      rotated,
      { ..key, subject_ref: "other", },
      { ..key, organization_id: Some("another"), },
      { ..key, project_id: Some("other"), },
      { ..key, allowed_models: ["different"], },
      { ..key, revoked_unix_ms: Some(now), },
      { ..key, expires_unix_ms: now, },
      { ..key, issued_unix_ms: first, },
      { ..key, scopes: [ModelList], },
    ] {
    assert_true(recent_completions([other], [tagged], receipts, now).is_empty())
  }
  let card : @commercial.RateCard = {
    rate_card_id: "rate",
    version: "v1",
    meter: "accelerator-second",
    unit: "second",
    unit_price: @commercial.money(25L, "CNY", 2),
    effective_from_unix_ms: first,
    effective_until_unix_ms: now,
  }
  let rate = metered_rate_hint(Some(card), first)
  assert_true(metered_rate_hint(Some(card), now) is None)
  assert_true(metered_rate_hint(Some(card), first - 1L) is None)
  let payload = with_recent_calls(key, verified.get("a"), rate~).stringify()
  assert_true(payload.contains("CNY 0.25"))
  assert_false(payload.contains("rate_card_id"))
  assert_true(payload.contains("recent_calls") && payload.contains(version))
  assert_false(payload.contains("openai-client-") || payload.contains(usage_id))
  assert_false(
    with_recent_calls(key, None).stringify().contains("recent_calls"),
  )
  let calls = recent_model_calls(
    [
      event,
      event,
      {
        ..event,
        action: "workload.invoke.stream",
        correlation_receipt: "workload:openai-client-second:digest",
      },
      { ..event, correlation_receipt: "workload:openai-client-third:digest", },
      {
        ..event,
        target: "other",
        correlation_receipt: "workload:openai-client-previous:digest",
      },
      {
        ..event,
        next_state: "failed",
        correlation_receipt: "workload:openai-client-failed:digest",
      },
      { ..event, correlation_receipt: "workload:openai-probe-test:digest", },
      {
        ..event,
        timestamp_unix_ms: first - 1L,
        correlation_receipt: "workload:openai-client-old:digest",
      },
    ],
    "model",
    now,
  )
  assert_eq(calls.length(), 3)
  let recent = recent_integrations(
    [
      usage,
      usage,
      { ..usage, actor_ref: "second", workload_id: "openai-client-second", },
      { ..usage, actor_ref: "third", workload_id: "openai-client-third", },
      { ..usage, actor_ref: "previous", workload_id: "openai-client-previous", },
      { ..usage, actor_ref: "failed", workload_id: "openai-client-failed", },
      { ..usage, organization_id: "other", actor_ref: "another", },
      { ..usage, node_id: "public", actor_ref: "shared", },
      { ..usage, actor_ref: "old", ended_unix_ms: first - 1L, },
      { ..usage, workload_id: "openai-probe-test", actor_ref: "probe", },
    ].iter(),
    "org",
    ["node"],
    calls,
    now,
  )
  assert_eq(recent.length(), 3)
  let active = recent[("project", "user")]
  assert_true(active.observe_key(key, now))
  assert_true(active.observe_key(rotated, now))
  active.grants["new"] = ()
  let expired = recent[("project", "second")]
  assert_false(
    expired.observe_key(
      { ..key, subject_ref: "second", expires_unix_ms: now, },
      now,
    ),
  )
  let impact = impact_summary(recent.values().to_array(), "new")
  assert_true(impact is { "covered": 1, "missing": 1, "unknown": 1, .. })
  assert_true(
    impact
    is {
      "projects": Array(
        [{ "project": "project", "covered": 1, "missing": 1, "unknown": 1, .. }],
      ),
      ..
    },
  )
  assert_false(impact.stringify().contains("second"))
  let retry = {
    ..event,
    actor: "credential-scope:api-key:b",
    timestamp_unix_ms: first + 1000L,
    action: "workload.invoke.stream",
    correlation_receipt: "workload:openai-client-b:digest",
  }
  let failed = {
    ..event,
    action: "workload.fail",
    timestamp_unix_ms: first - 2000L,
    next_state: "failed",
    correlation_receipt: "failed:openai-client-c:digest",
  }
  let records = [
    usage,
    { ..usage, workload_id: "openai-client-b", },
    { ..usage, workload_id: "openai-client-d", project_id: "other", },
  ]
  let release = "0123456789abcdef"
  let proof : DispatchEvidence = { revision: Some(release), }
  let change : @deployment.CompanyCutover = {
    model: "model",
    previous_model: "old",
    revision: release,
    started_unix_ms: first,
  }
  let second = { ..key, key_id: "second", subject_ref: "second", }
  let third = { ..key, key_id: "third", subject_ref: "third", }
  let tagged = { ..retry, prior_state: proof.dispatch_state("streaming"), }
  let receipt = {
    ..usage,
    started_unix_ms: first + 100L,
    ended_unix_ms: first + 1000L,
    workload_id: "openai-client-b",
  }
  let post = [
    tagged,
    tagged,
    {
      ..failed,
      actor: "credential-scope:api-key:second",
      timestamp_unix_ms: first + 250L,
      prior_state: proof.dispatch_state("running"),
    },
    {
      ..tagged,
      actor: "credential-scope:api-key:third",
      prior_state: "running@public-release",
    },
    {
      ..tagged,
      actor: "credential-scope:api-key:third",
      correlation_receipt: "workload:openai-probe-test:digest",
    },
    {
      ..tagged,
      actor: "credential-scope:api-key:third",
      timestamp_unix_ms: first + day + 1L,
    },
  ]
  let summary = recovery_summary(
    change,
    "org",
    ["node"],
    recent,
    post,
    [key, rotated, second, third],
    connection_usage([receipt].iter()),
    now,
  )
  assert_true(
    summary
    is {
      "restored": 1,
      "failed": 1,
      "idle": 1,
      "unknown": 0,
      "mean_ms": 900,
      "complete": true,
      ..
    },
    msg=summary.stringify(),
  )
  assert_false(summary.stringify().contains("second"))
  let missing = recovery_summary(
    change,
    "org",
    ["node"],
    recent,
    post,
    [key, rotated, second, third],
    Map([]),
    now,
  )
  assert_true(missing is { "restored": 0, "unknown": 1, .. })
  let events = [
    retry,
    event,
    event,
    failed,
    {
      ..event,
      target: "wrong-project",
      correlation_receipt: "workload:openai-client-d:digest",
    },
    {
      ..event,
      target: "unbilled",
      correlation_receipt: "workload:openai-client-e:digest",
    },
    {
      ..event,
      target: "probe",
      correlation_receipt: "workload:openai-probe-a:digest",
    },
    {
      ..event,
      target: "legacy",
      correlation_receipt: "workload:openai-legacy:digest",
    },
    {
      ..event,
      actor: "credential-scope:api-key:missing",
      correlation_receipt: "workload:openai-client-f:digest",
    },
  ]
  let counts = connection_outcomes(
    events,
    [key, rotated],
    connection_usage(records.iter()),
    now,
  )
  assert_eq(counts["connection_attempts"], 3)
  assert_eq(counts["connection_successes"], 1)
  assert_eq(counts["mean_first_success_ms"], 2000)
  assert_eq(counts["eligible_7d"], 1)
  assert_eq(counts["reused_7d"], 1)
  let partial = connection_outcomes(
    events,
    [key, rotated],
    connection_usage(records.iter()),
    now - 1L,
  )
  assert_eq(partial["eligible_7d"], 0)
  assert_eq(partial["reused_7d"], 0)
  for time in [first + 500L, now + 1L] {
    let missed = connection_outcomes(
      [event, { ..retry, timestamp_unix_ms: time, }],
      [key, rotated],
      connection_usage(records.iter()),
      now + 1000L,
    )
    assert_eq(missed["eligible_7d"], 1)
    assert_eq(missed["reused_7d"], 0)
  }
  let empty = connection_outcomes(
    [failed],
    [key],
    connection_usage(records.iter()),
    now,
  )
  assert_eq(empty["connection_attempts"], 1)
  assert_false(empty.contains("mean_first_success_ms"))
}

///|
test "portal probe tagging is absent from the runtime payload and does not affect the budget" {
  let probe = decode_openai_chat(company_key_probe_body("model", true)).unwrap()
  let authority : @access.ApiAuthorization = {
    key_id: "key",
    subject_ref: "subject",
    tenant_ref: "tenant",
    organization_id: "organization",
    project_id: "project",
  }
  let budgets = @settings.default_global_admin_settings().request_budgets
  let (test_request, _) = openai_workload(
    probe,
    authority,
    {},
    true,
    1L,
    budgets,
  )
  let (customer, _) = openai_workload(
    { ..probe, lunanexa_probe: None, },
    authority,
    {},
    true,
    1L,
    budgets,
  )
  assert_true(test_request.workload_id.has_prefix("openai-probe-"))
  assert_true(customer.workload_id.has_prefix("openai-client-"))
  assert_true(customer.resource_ceiling == test_request.resource_ceiling)
  assert_eq(customer.payload, test_request.payload)
  assert_false(customer.payload.stringify().contains("lunanexa_probe"))
}

///|
test "client timing separates images and long inputs, drops old samples and excludes failures from p95" {
  assert_eq(client_category({}, 65535), "short")
  assert_eq(client_category({}, 65536), "long")
  assert_eq(
    client_category(
      { "messages": [{ "content": [{ "type": "image_url" }] }] },
      100000,
    ),
    "image",
  )
  let window = ClientWindow::new()
  let sample : ClientTiming = {
    release: Some(("approved", "A")),
    output: 10,
    category: "short",
    stream: false,
    failed: false,
    queue_ms: 3L,
    first_ms: None,
    total_ms: 40L,
  }
  window.append({ ..sample, category: "long", })
  for _ in 0..<255 {
    window.append(sample)
  }
  window.append({ ..sample, stream: true, failed: true, total_ms: 9000L, })
  let counts = Map([])
  window.summarize(counts)
  assert_eq(counts.get("latency_short_count"), Some(256))
  assert_eq(counts.get("latency_short_stream_failed"), Some(1))
  assert_eq(counts.get("latency_short_total"), Some(40))
  assert_true(counts.get("latency_short_first") is None)
  assert_true(counts.get("latency_long_count") is None)
  assert_eq(timing_p95([ for i in 1..<=20 => i.to_int64() ]), 19)
  window.append({ ..sample, release: Some(("approved", "B")), failed: true, })
  let rows = window.by_release()
  assert_eq(rows.length(), 2)
  assert_eq(rows[0].counts["latency_short_count"], 255)
  assert_eq(rows[0].counts["latency_short_rate_tenths"], 2500)
  assert_eq(rows[1].counts["latency_short_failed"], 1)
  assert_false(rows[1].counts.contains("latency_short_total"))
}
