///|
fn idle_engine() -> ChatCapacity {
  {
    capacity_version: 1,
    max_lanes: 8,
    active_lanes: 0,
    active_decoders: 0,
    queued_lanes: 0,
    remaining_prefill_tokens: 0,
    prefill_tokens_per_second: Some(2000),
    kv_used_tokens: 0,
    kv_reserved_tokens: 0,
    kv_capacity_tokens: 8 * 524288,
  }
}

///|
fn ready_turn(
  q : ChatQueue,
  key : String,
  session : String?,
  uncached : Int32,
  cached~ : Int32 = 0,
) -> ChatTurn {
  let t = q.join(key, session, 128, 0L).unwrap()
  t.ready = true
  t.cost = Some({
    prompt_tokens: uncached + cached,
    cached_tokens: cached,
    uncached_tokens: uncached,
    output_budget: 16,
  })
  t
}

///|
test "idle borrowing fills every lane and the next release goes to the other key" {
  let q = ChatQueue::new()
  q.capacity = Some(idle_engine())
  for _ in 0..<9 {
    ignore(ready_turn(q, "a", None, 30))
  }
  q.admit(0L)
  assert_eq(q.active.length(), 8)
  let other = ready_turn(q, "b", None, 32)
  q.admit(10L)
  assert_false(other.admitted)
  q.leave(q.active[0])
  q.admit(20L)
  assert_true(other.admitted)
  assert_eq(q.active.length(), 8)
  assert_eq(q.waiting.length(), 1)
}

///|
test "preparing, waiting and running turns preserve order in a scoped conversation" {
  let q = ChatQueue::new()
  q.capacity = Some(idle_engine())
  let first = ready_turn(q, "a", Some("turn"), 30000)
  first.ready = false
  let next = ready_turn(q, "a", Some("turn"), 12)
  let unrelated = ready_turn(q, "b", Some("turn"), 12)
  q.admit(0L)
  assert_true(unrelated.admitted)
  assert_false(next.admitted)
  first.ready = true
  q.admit(1L)
  assert_true(first.admitted)
  assert_false(next.admitted)
  q.leave(first)
  q.admit(2L)
  assert_true(next.admitted)
  assert_eq(q.active.length(), 2)
}

///|
test "outstanding prefill, cache hits, cold concurrency and byte reservations" {
  let q = ChatQueue::new()
  let c = idle_engine()
  assert_true(c.valid())
  q.observe({ ..c, remaining_prefill_tokens: 30000, active_lanes: 1, })
  let bulk = ready_turn(q, "a", None, 30000)
  let hit = ready_turn(q, "a", None, 20, cached=30000)
  q.admit(0L)
  assert_true(hit.admitted && bulk.admitted)
  assert_true(physical_equal(q.active[0], hit))
  for _ in 0..<6 {
    ignore(ready_turn(q, "a", None, 35000))
  }
  q.admit(1L)
  assert_eq(q.active.length(), 7)
  assert_eq(q.waiting.length(), 1)
  q.admit(1L)
  assert_eq(q.active.length(), 7)
  q.observe(c)
  q.admit(2L)
  assert_eq(q.active.length(), 8)
  q.leave(bulk)
  let light = ready_turn(q, "b", None, 30)
  q.capacity = Some({ ..c, kv_reserved_tokens: c.kv_capacity_tokens - 30, })
  q.admit(3L)
  assert_false(light.admitted)
  assert_true(q.join("b", None, 67108864, 4L) is None)
}

///|
test "a two lane worker shares medium turns fairly" {
  let q = ChatQueue::new()
  q.capacity = Some({ ..idle_engine(), max_lanes: 2, })
  let first = ready_turn(q, "a", None, 2500)
  let later = ready_turn(q, "a", None, 2500)
  let b = ready_turn(q, "b", None, 2500)
  q.admit(1L)
  assert_true(first.admitted && b.admitted && !later.admitted)
  q.leave(first)
  q.admit(2L)
  assert_true(later.admitted)
}

///|
test "fair turns rotate keys even when all earlier work belongs to one key" {
  let q = ChatQueue::new()
  q.capacity = Some({ ..idle_engine(), max_lanes: 1, })
  for _ in 0..<8 {
    ignore(ready_turn(q, "a", None, 20000))
  }
  for _ in 0..<2 {
    ignore(ready_turn(q, "b", None, 20000))
  }
  for want in ["a", "b", "a", "b", "a"] {
    q.admit(0L)
    assert_eq(q.active.length(), 1)
    assert_eq(q.active[0].key, want)
    q.leave(q.active[0])
  }
}

///|
test "loss of capacity feedback serializes and cancellation frees the bounded queue" {
  let q = ChatQueue::new()
  for _ in 0..<16 {
    ignore(ready_turn(q, "a", None, 50))
  }
  assert_true(q.join("a", None, 1, 0L) is None)
  let t = ready_turn(q, "b", None, 50)
  q.leave(q.waiting[1])
  q.admit(1L)
  assert_eq(q.active.length(), 1)
  q.leave(q.active[0])
  q.admit(2L)
  assert_true(t.admitted)
  assert_false({ ..idle_engine(), active_decoders: 1, }.valid())
  assert_false({ ..idle_engine(), capacity_version: 2, }.valid())
}

///|
async test "only operators can observe aggregate queue costs and identifiers never leave" {
  let root = @fs.tmpdir(prefix="lunanexa-fair-")
  defer @fs.rmdir(root, recursive=true)
  let store = @store.FileStore::open(root + "/control")
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://runtime.invalid/v1/responses",
    "runtime-fixture",
    "v1",
    "sha256:" + "a".repeat(64),
    "sha256:" + "b".repeat(64),
  )
  let service = ApiService::new(
    store, runtime, "operator", "inference", "node", "test",
  )
  let path = "/v1/operator/inference-queue"
  assert_eq(service.handle(Get, path, {}, "").status, 401)
  assert_eq(
    service.handle(Get, path, { "Authorization": "Bearer inference" }, "").status,
    401,
  )
  let q = service.chat_queue
  q.capacity = Some(idle_engine())
  q.refreshed = @async.now()
  ignore(ready_turn(q, "private-key-name", Some("private-session"), 30000))
  let reply = service.handle(
    Get,
    path,
    { "Authorization": "Bearer operator" },
    "",
  )
  assert_eq(reply.status, 200)
  assert_false(reply.body.contains("private-"))
  // Operator time and token totals use the same Int64 wire format as
  // other LunaNexa counters. Decode exactly as an operator client does.
  let summary : QueueReportFixture = @json.from_json(@json.parse(reply.body))
  assert_eq(summary.estimated_prefill_ms, Some(15000L))
  assert_eq(summary.waiting_prefill_tokens, 30000L)
  assert_eq(summary.waiting, 1)
  let stale : QueueReportFixture = @json.from_json(
    q.overview(q.refreshed + 5001L),
  )
  assert_eq(stale.estimated_prefill_ms, None)
}

///|
#derive(FromJson)
priv struct QueueReportFixture {
  waiting : Int32
  waiting_prefill_tokens : Int64
  estimated_prefill_ms : Int64?
}

///|
test "a fresh engine can lend all lanes before its first measured prefill" {
  let snapshot : Json = {
    "capacity_version": 1,
    "max_lanes": 8,
    "active_lanes": 0,
    "active_decoders": 0,
    "queued_lanes": 0,
    "remaining_prefill_tokens": 0,
    "kv_used_tokens": 0,
    "kv_reserved_tokens": 0,
    "kv_capacity_tokens": 4325376,
    "prefill_tokens_per_second": Json::null(),
  }
  let cold = chat_capacity(snapshot).unwrap()
  assert_eq(cold.prefill_tokens_per_second, None)
  let q = ChatQueue::new()
  q.capacity = Some(cold)
  for i in 0..<9 {
    ignore(ready_turn(q, "shared", Some(i.to_string()), 40000))
  }
  q.admit(0L)
  assert_eq(q.active.length(), 8)
  assert_eq(q.waiting.length(), 1)
  q.leave(q.active[0])
  q.admit(1L)
  assert_eq(q.active.length(), 8)
  assert_eq(q.waiting.length(), 0)
}
