///|
/// Operator reads never participate in dispatch. Only forward numeric
/// aggregates. Runtime references and per-request identities stay private.
async fn ChatQueue::operator_snapshot(q : ChatQueue) -> Json {
  let result = q.overview(@async.now())
  guard result is Object(out) &&
    private_chat_grant() is Some(grant) &&
    @env.get_env_var("LUNANEXA_PRIVATE_CHAT_TOKEN") is Some(token) else {
    return result
  }
  if @env.get_env_var("LUNANEXA_RELEASE_DIR") is Some(dir) &&
    read_release(dir) is Some(release) {
    out["release"] = Json(release)
  }
  let headers : @http.Headers = { "Authorization": "Bearer " + token }
  let status = @async.with_timeout(1000, () => {
    chat_snapshot(grant.origin, headers, None)
  }) catch {
    _ => None
  }
  if status is Some((_, Object(fields))) {
    for
      name in [
        "cache_retained_mib", "cache_reuse_pct", "cache_saved_seconds", "kv_used_tokens",
        "cache_limit_mib",
      ] {
      if fields.get(name) is Some(Number(n, ..)) {
        out[name] = Json(n)
      }
    }
  }
  result
}
