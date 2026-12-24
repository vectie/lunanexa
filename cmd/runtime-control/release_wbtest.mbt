///|
test "release direction and freshness are pinned, no arbitrary target" {
  let b : Bundle = {
    label: "r1",
    binary: "a".repeat(64),
    manifests: [],
    min_free_mib: 100L,
    max_output_tokens: Some(16384),
  }
  let plan : PairPlan = {
    baseline: b,
    candidate: { ..b, label: "r2", max_output_tokens: Some(131072), },
    nodes: "p",
    lanes: 8,
    context_tokens: 524288,
    shared_kv: true,
  }
  let c : Change = {
    current: "r1",
    target: "r2",
    operation: "switch",
    issued: 100UL,
  }
  assert_true(plan.valid(c, 120UL))
  assert_eq(plan.version(true).max_output_tokens, Some(131072))
  assert_eq(plan.version(false).max_output_tokens, Some(16384))
  assert_true(
    plan.valid(
      { ..c, operation: "rollback", current: "r2", target: "r1", },
      120UL,
    ),
  )
  assert_false(plan.valid({ ..c, target: "unapproved", }, 120UL))
  assert_false(plan.valid({ ..c, operation: "rollback", }, 120UL))
  assert_false(plan.valid(c, 31000UL))
  assert_false(plan.valid(c, 90UL))
  assert_true(sha_digest(b.binary))
  assert_false(sha_digest("x".repeat(64)))
}

///|
test "only a matching published transition may resume after restart" {
  let c : Change = {
    current: "v1",
    target: "v2",
    operation: "switch",
    issued: 100UL,
  }
  let state : Progress = {
    current: "v1",
    alternate: "v2",
    phase: "loading",
    updated: 102UL,
  }
  assert_true(state.matches(c))
  assert_false(state.matches({ ..c, issued: 103UL, }))
  assert_false(state.matches({ ..c, target: "v3", }))
  let ready = { ..state, phase: "ready", }
  assert_false(ready.matches(c))
  let recovery = {
    ..state,
    phase: "recovering",
    current: "v2",
    alternate: "v1",
  }
  assert_true(recovery.matches(c))
}
