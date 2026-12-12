///|
fn cache_usage_only(output : Json) -> Json? {
  match output {
    { "cached_input_tokens": Number(n, ..), .. } if n >= 0.0 && n == n.round() =>
      Some({ "cached_input_tokens": Json(n) })
    _ => None
  }
}

///|
/// Only a bounded prefix digest is retained in process memory. Tenant and
/// generation scope prevent affinity reuse across tenants or model restarts.
fn ApiService::event_prefix_key(
  self : ApiService,
  request : @contracts.WorkloadEnvelope,
) -> String {
  guard self.model_pool is Some(pool) &&
    pool.active() &&
    pool.tuning().cache_aware_routing &&
    (
      request.data_policy.allow_cache ||
      request.payload is { "runtime_prefix_cache": true, .. }
    ) else {
    return ""
  }
  let text = match request.payload {
    {
      "messages": Array(
        [{ "role": String(role), "content": String(text), .. }, ..],
      ),
      ..
    } => role + ":" + text
    { "input": String(text), .. }
    | { "prompt": String(text), .. }
    | String(text) => text
    _ => ""
  }
  if text.length() < 1024 {
    return ""
  }
  sha256_digest(
    Json([
      request.tenant_ref,
      request.model_selector,
      pool.generation().to_string(),
      text[:text.length().min(4096)].to_owned(),
    ]).stringify(),
  )
}
