///|
/// One authenticated engine snapshot. Occupancy reported by the worker
/// overlaps local reservations and must never simply be added to them.
#derive(FromJson)
priv struct ChatCapacity {
  capacity_version : Int32
  active_lanes : Int32
  max_lanes : Int32
  active_decoders : Int32
  queued_lanes : Int32
  remaining_prefill_tokens : Int32
  prefill_tokens_per_second : Int32?
  kv_used_tokens : Int32
  kv_reserved_tokens : Int32
  kv_capacity_tokens : Int32
}

///|
#derive(FromJson)
priv struct ChatCost {
  prompt_tokens : Int32
  cached_tokens : Int32
  uncached_tokens : Int32
  output_budget : Int32
}

///|
fn ChatCapacity::valid(c : ChatCapacity) -> Bool {
  c.capacity_version == 1 &&
  c.max_lanes > 0 &&
  c.max_lanes <= 1024 &&
  c.active_lanes >= 0 &&
  c.active_lanes <= c.max_lanes &&
  c.active_decoders >= 0 &&
  c.active_decoders <= c.active_lanes &&
  c.queued_lanes >= 0 &&
  c.queued_lanes <= c.active_lanes &&
  c.remaining_prefill_tokens >= 0 &&
  c.prefill_tokens_per_second.map_or(true, n => n > 0 && n <= 10000000) &&
  c.kv_capacity_tokens > 0 &&
  c.kv_used_tokens >= 0 &&
  c.kv_reserved_tokens >= c.kv_used_tokens &&
  c.kv_reserved_tokens <= c.kv_capacity_tokens
}

///|
fn ChatCost::valid(cost : ChatCost, c : ChatCapacity) -> Bool {
  cost.prompt_tokens > 0 &&
  cost.prompt_tokens <= c.kv_capacity_tokens &&
  cost.output_budget > 0 &&
  cost.output_budget <= c.kv_capacity_tokens - cost.prompt_tokens &&
  cost.cached_tokens >= 0 &&
  cost.cached_tokens <= cost.prompt_tokens &&
  cost.uncached_tokens == cost.prompt_tokens - cost.cached_tokens
}

///|
/// The engine emits an explicit null until the first completed prefill
/// sample. Derived optional fields use omission for None.
fn chat_capacity(json : Json) -> ChatCapacity? {
  if json is Object(fields) &&
    fields.get("prefill_tokens_per_second") is Some(Null) {
    fields.remove("prefill_tokens_per_second")
  }
  let cap : ChatCapacity = @json.from_json(json) catch { _ => return None }
  if cap.valid() {
    Some(cap)
  } else {
    None
  }
}

///|
/// Bound probes independently of generation. A legacy worker that cannot
/// estimate still handles requests serially, including its own 4xx validation.
async fn chat_snapshot(
  origin : String,
  headers : @http.Headers,
  body : String?,
) -> (ChatCapacity, Json)? {
  @async.with_timeout(12000, () => {
    let client = @http.Client(origin, headers~)
    defer client.close()
    let response = match body {
      Some(payload) => client.post("/v1/chat/estimate", payload)
      None => client.get("/status")
    }
    guard response.code == 200 else { return None }
    let json = @json.parse(key_probe_response(client))
    chat_capacity(json).map(cap => (cap, json))
  }) catch {
    _ => None
  }
}
