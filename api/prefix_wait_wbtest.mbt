///|
test "cold dependents wait even with idle slots and re-estimate before admission" {
  let q = ChatQueue::new()
  q.capacity = Some(idle_engine())
  let a = ready_turn(q, "m", None, 1024)
  let b = ready_turn(q, "w", None, 1024)
  a.pending_prefix = Some("opaque")
  b.pending_prefix = Some("opaque")
  let unrelated = ready_turn(q, "x", None, 1024)
  q.admit(1L)
  assert_true(a.admitted && unrelated.admitted && !b.admitted && b.deferred)
  assert_false(q.overview(2L).stringify().contains("opaque"))
  q.published({ "sealed_prefixes": ["opaque"] })
  assert_false(q.depends(b))
  q.admit(3L)
  assert_false(b.admitted)
  b.pending_prefix = None
  b.deferred = false
  q.admit(4L)
  assert_true(b.admitted && a.admitted)
}

///|
test "cancelled publisher releases the cohort and leaves the original position" {
  let q = ChatQueue::new()
  q.capacity = Some(idle_engine())
  for k in ["m", "w", "x"] {
    let t = ready_turn(q, k, None, 512)
    t.pending_prefix = Some("a")
  }
  q.admit(1L)
  assert_eq(q.active.length(), 1)
  q.leave(q.active[0])
  for waiter in q.waiting {
    assert_false(q.depends(waiter))
    waiter.deferred = false
  }
  q.admit(2L)
  assert_eq(q.active.length(), 1)
  assert_eq(q.active[0].key, "w")
  assert_eq(q.waiting.length(), 1)
}

///|
test "only approved system and tool templates can cross key scopes" {
  let input : Json = ["model", "system text", []]
  let digest = @crypto.bytes_to_hex_string(
    @crypto.sha256(@utf8.encode(input.stringify())),
  )
  let company = "company/" + digest
  let public_rule = "public/" + digest
  let chat : Array[Json] = [
    { "role": "system", "content": "system text" },
    { "role": "user", "content": "one" },
  ]
  let a = template_scope(company, "org", "model", chat, None)
  assert_true(a is Some(_))
  assert_true(template_scope(company, "else", "model", chat, None) != a)
  assert_eq(
    template_scope(public_rule, "org", "model", chat, None),
    template_scope(public_rule, "else", "model", chat, None),
  )
  assert_eq(template_scope(company, "org", "other", chat, None), None)
  assert_eq(
    template_scope(company, "org", "model", chat, Some([{ "tool": "other" }])),
    None,
  )
  chat[0] = { "role": "system", "content": "another" }
  assert_eq(template_scope(company, "org", "model", chat, None), None)
}
