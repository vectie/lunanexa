///|
test "only an idle matching pair may change to the offered release" {
  let state : ReleaseView = {
    current: "rev1",
    alternate: "rev2",
    operation: "switch",
    phase: "ready",
    nodes: "pool",
    context_tokens: 524288,
    max_output_tokens: Some(131072),
    lanes: 8,
    shared_kv: true,
    updated: 123UL,
  }
  let intent : ReleaseIntent = {
    current: "rev1",
    target: "rev2",
    operation: "switch",
  }
  assert_true(state.accepts(intent))
  assert_false(state.accepts({ ..intent, target: "rev3", }))
  assert_false(state.accepts({ ..intent, current: "rev2", }))
  assert_false(state.accepts({ ..intent, operation: "rollback", }))
  for phase in ["offline", "loading", "checking", "failed", "recovering"] {
    let other = { ..state, phase, }
    assert_false(other.accepts(intent))
  }
  let restored = { ..state, phase: "restored", }
  assert_true(restored.accepts(intent))
}
