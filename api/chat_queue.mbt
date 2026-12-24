///|
/// One process serves one private grant. Keep the single writer on its
/// event loop. No socket I/O, timers or callbacks inside a scheduling pass.
priv struct ChatQueue {
  changed : @async.CondVar
  waiting : Array[ChatTurn]
  active : Array[ChatTurn]
  mut capacity : ChatCapacity?
  mut refreshed : Int64
  mut probing : Bool
  mut sequence : Int64
  mut last_first_ms : Int64?
  mut coalesced : Int64
  mut publishing : Bool
  mut maintenance : Bool
}

///|
priv struct ChatTurn {
  key : String
  session : String?
  arrived : Int64
  bytes : Int32
  mut order : Int64
  mut ready : Bool
  mut cost : ChatCost?
  mut admitted : Bool
  mut decoding : Bool
  mut pending_prefix : String?
  mut deferred : Bool
}

///|
fn ChatQueue::new() -> ChatQueue {
  {
    changed: Cond(),
    waiting: [],
    active: [],
    capacity: None,
    refreshed: 0L,
    probing: false,
    sequence: 0L,
    last_first_ms: None,
    coalesced: 0L,
    publishing: false,
    maintenance: @env.get_env_var("LUNANEXA_RELEASE_DIR") is Some(_),
  }
}

///|
/// Reserve the position before estimating. A small follow-up can finish
/// tokenizing first, but cannot overtake an earlier turn in its session.
fn ChatQueue::join(
  q : ChatQueue,
  key : String,
  session : String?,
  bytes : Int32,
  now : Int64,
) -> ChatTurn? {
  let mut held = 0L
  let mut count = 0
  for t in q.waiting {
    held += t.bytes.to_int64()
    if t.key == key {
      count += 1
    }
  }
  if count >= 16 ||
    q.waiting.length() >= 64 ||
    held + bytes.to_int64() > 67108864L {
    return None
  }
  q.sequence += 1L
  let t = {
    key,
    session,
    arrived: now,
    bytes,
    order: q.sequence,
    ready: false,
    cost: None,
    admitted: false,
    decoding: false,
    pending_prefix: None,
    deferred: false,
  }
  q.waiting.push(t)
  Some(t)
}

///|
fn ChatTurn::cold(t : ChatTurn) -> Bool {
  t.cost.map_or(true, c => c.uncached_tokens > 2048)
}

///|
fn ChatTurn::reservation(t : ChatTurn) -> Int32 {
  t.cost.map_or(0, c => c.prompt_tokens + c.output_budget)
}

///|
fn ChatTurn::same_session(t : ChatTurn, other : ChatTurn) -> Bool {
  t.session is Some(_) && t.session == other.session && t.key == other.key
}

///|
/// The reference binds the exact token boundary to an authorized scope.
/// Keep dependents on the fair queue, including short cold prompts.
fn ChatQueue::depends(q : ChatQueue, t : ChatTurn) -> Bool {
  t.pending_prefix is Some(_) &&
  q.active.any(a => a.pending_prefix == t.pending_prefix)
}

///|
fn ChatQueue::hold(q : ChatQueue, t : ChatTurn) -> Unit {
  if !t.deferred {
    q.coalesced += 1L
    t.deferred = true
  }
}

///|
fn ChatQueue::published(q : ChatQueue, json : Json) -> Unit {
  guard json is Object(fields) &&
    fields.get("sealed_prefixes") is Some(Array(published_ids)) else {
    return
  }
  for a in q.active {
    if a.pending_prefix is Some(id) && published_ids.contains(Json(id)) {
      a.pending_prefix = None
      q.changed.broadcast()
    }
  }
}

///|
/// Use direct worker observations and synchronous local reservations for
/// the gap between acceptance and the next observation. Never commit a
/// second long prefill behind a busy engine. Small hits can use any lane.
fn ChatQueue::fits(q : ChatQueue, t : ChatTurn) -> Bool {
  guard t.ready &&
    !t.deferred &&
    !q.depends(t) &&
    !q.active.any(a => a.same_session(t)) else {
    return false
  }
  guard q.capacity is Some(c) else { return q.active.is_empty() }
  if q.active.length().max(c.active_lanes) >= c.max_lanes {
    return false
  }
  if t.cost is None {
    return q.active.is_empty() && c.active_lanes == 0
  }
  let mut reserved = 0
  let mut cold = 0
  let mut rows = 0
  for a in q.active {
    if a.cost is None {
      return false
    }
    reserved += a.reservation()
    if a.cold() && !a.decoding && a.cost is Some(cost) {
      cold += 1
      rows += cost.uncached_tokens
    }
  }
  if reserved.max(c.kv_reserved_tokens) > c.kv_capacity_tokens - t.reservation() {
    return false
  }
  if !t.cold() {
    return true
  }
  // Non-streaming replies have no content marker until the final byte.
  // Once the engine confirms all our lanes are decoding, free their
  // prefill credit without releasing their session or KV reservations.
  if c.active_lanes == q.active.length() &&
    c.active_decoders == c.active_lanes &&
    c.remaining_prefill_tokens == 0 {
    return true
  }
  let outstanding = rows.max(c.remaining_prefill_tokens)
  if cold == 0 && c.remaining_prefill_tokens <= 2048 {
    return true
  }
  // At most two cold prefills, and at most three seconds of combined
  // estimated work when borrowing a second prefill slot.
  cold < 2 &&
  c.queued_lanes == 0 &&
  c.prefill_tokens_per_second is Some(rate) &&
  t.cost is Some(cost) &&
  outstanding <= 3 * rate - cost.uncached_tokens
}

///|
/// Least occupied key first. Rotate equally occupied keys after each grant.
/// Within a key favor cheap prompts, aging long turns back into FIFO.
fn ChatQueue::pick(q : ChatQueue, now : Int64) -> Int32? {
  let mut best = -1
  let mut least = 0
  for i, t in q.waiting {
    if !q.fits(t) {
      continue
    }
    let mut blocked = false
    for j in 0..<i {
      if t.same_session(q.waiting[j]) {
        blocked = true
        break
      }
    }
    if blocked {
      continue
    }
    let mut held = 0
    for a in q.active {
      if a.key == t.key {
        held += 1
      }
    }
    if best < 0 || held < least {
      best = i
      least = held
    } else if held == least {
      let prev = q.waiting[best]
      if t.key == prev.key {
        if prev.cold() && !t.cold() && now - prev.arrived < 15000L {
          best = i
        }
      } else if t.order < prev.order {
        best = i
      }
    }
  }
  if best < 0 {
    None
  } else {
    Some(best)
  }
}

///|
fn ChatQueue::admit(q : ChatQueue, now : Int64) -> Unit {
  while q.pick(now) is Some(index) {
    let t = q.waiting.remove(index)
    t.admitted = true
    q.active.push(t)
    q.sequence += 1L
    for w in q.waiting {
      if t.pending_prefix is Some(_) && w.pending_prefix == t.pending_prefix {
        q.hold(w)
      }
      if w.key == t.key {
        w.order = q.sequence
      }
    }
    q.changed.broadcast()
  }
}

///|
fn ChatQueue::leave(q : ChatQueue, t : ChatTurn) -> Unit {
  let list = if t.admitted { q.active } else { q.waiting }
  for i, a in list {
    if physical_equal(a, t) {
      ignore(list.remove(i))
      break
    }
  }
  if t.admitted {
    q.refreshed = 0L
  }
  q.changed.broadcast()
}

///|
async fn ChatQueue::estimate(
  q : ChatQueue,
  t : ChatTurn,
  origin : String,
  headers : @http.Headers,
  payload : String,
) -> Unit {
  t.ready = false
  t.deferred = false
  t.pending_prefix = None
  t.cost = None
  if chat_snapshot(origin, headers, Some(payload)) is Some((cap, json)) {
    q.capacity = Some(cap)
    q.refreshed = @async.now()
    q.published(json)
    let cost : ChatCost? = Some(@json.from_json(json)) catch { _ => None }
    if cost is Some(c) && c.valid(cap) {
      t.cost = cost
      if json is Object(fields) &&
        fields.get("cold_prefix") is Some(String(id)) &&
        !id.is_empty() {
        t.pending_prefix = Some(id)
        if q.depends(t) {
          q.hold(t)
        }
      }
    }
  }
  t.ready = true
}

///|
async fn ChatQueue::wait(
  q : ChatQueue,
  t : ChatTurn,
  origin : String,
  headers : @http.Headers,
  payload : String,
) -> Unit {
  q.estimate(t, origin, headers, payload)
  while !t.admitted {
    if t.deferred && !q.depends(t) {
      q.estimate(t, origin, headers, payload)
    }
    let now = @async.now()
    if q.capacity is Some(_) && !q.probing && now - q.refreshed >= 1200L {
      q.probing = true
      defer {
        q.probing = false
        q.changed.broadcast()
      }
      if chat_snapshot(origin, headers, None) is Some((cap, status)) {
        q.published(status)
        q.capacity = Some(cap)
      } else {
        q.capacity = None
      }
      q.refreshed = @async.now()
    }
    if t.deferred && !q.depends(t) {
      continue
    }
    if !q.probing {
      q.admit(@async.now())
    }
    if !t.admitted {
      ignore(@async.with_timeout_opt(1250, () => q.changed.wait()))
    }
  }
}

///|
fn ChatQueue::overview(q : ChatQueue, now : Int64) -> Json {
  let mut rows = 0L
  let mut unknown = false
  for t in q.waiting {
    if t.cost is Some(c) {
      rows += c.uncached_tokens.to_int64()
    } else {
      unknown = true
    }
  }
  let fields : Map[String, Json] = {
    "waiting": Json(q.waiting.length()),
    "prefix_waits": Json(q.coalesced),
    "active": Json(q.active.length()),
    "waiting_prefill_tokens": Json(rows),
  }
  if q.last_first_ms is Some(ms) {
    fields["last_first_ms"] = Json(ms)
  }
  if q.capacity is Some(c) && now - q.refreshed <= 5000L {
    fields["max_lanes"] = Json(c.max_lanes)
    fields["active_decoders"] = Json(c.active_decoders)
    fields["remaining_prefill_tokens"] = Json(c.remaining_prefill_tokens)
    if !unknown && c.prefill_tokens_per_second is Some(rate) {
      fields["estimated_prefill_ms"] = Json(
        (rows + c.remaining_prefill_tokens.to_int64()) * 1000L / rate.to_int64(),
      )
    }
  }
  Json::object(fields)
}
