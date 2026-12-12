///|
// Closed diagnostic labels only: exception strings and upstream bodies may
// contain customer input, credentials, or private endpoint details.
fn runtime_failure_outcome(error : Error) -> String {
  match error {
    @async.TimeoutError => "deadline_exceeded"
    @async.WaitedTaskAlreadyCancelled => "cancelled"
    @runtimes.RemoteRuntimeError::UnsupportedCapability =>
      "unsupported_capability"
    @runtimes.RemoteRuntimeError::UpstreamRejected(status~, body=_) =>
      if status >= 400 && status <= 599 {
        "upstream_http_\{status}"
      } else {
        "upstream_http_rejected"
      }
    @runtimes.RemoteRuntimeError::UpstreamFailed(..) => "upstream_failed_event"
    @runtimes.RemoteRuntimeError::InvalidUpstreamResponse(message) =>
      match message {
        "tool calls must belong to an assistant message" =>
          "invalid_tool_call_role"
        "chat message must contain text or tool calls" => "missing_chat_content"
        "chat content must be text or text parts" => "invalid_chat_content"
        "function call must identify its call, name and arguments" =>
          "invalid_function_call"
        "tool result must identify its call and content" =>
          "invalid_tool_result"
        "upstream stream ended before its completion marker" =>
          "missing_completion_marker"
        "stream exceeded output event ceiling" => "output_event_ceiling"
        "upstream stream event exceeded the configured limit" =>
          "stream_event_bytes"
        "upstream stream exceeded the configured limit" =>
          "stream_response_bytes"
        _ => "invalid_upstream_response"
      }
    @runtimes.RemoteRuntimeError::InsecureEndpoint(_) => "insecure_endpoint"
    @runtimes.RemoteRuntimeError::InvalidNodeRouting(_) =>
      "invalid_node_routing"
    @runtimes.RemoteRuntimeError::RoutingTargetUnavailable(_) =>
      "routing_target_unavailable"
    _ => "runtime_failure"
  }
}

///|
async fn ApiService::record_runtime_failure(
  self : ApiService,
  error : Error,
  workload_id : String,
  accepted : Int64,
  completed : Int64,
) -> Unit {
  let correlation_id = "runtime-\{digest_hex(workload_id)}"
  self.record_component_event(
    "event-\{correlation_id}",
    completed,
    Warning,
    "runtime-adapter",
    "RuntimeInvocationFailed",
    correlation_id,
    "workload",
    runtime_failure_outcome(error),
    502,
    (completed - accepted).clamp(min=0L, max=86400000L),
  ) catch {
    // Observability cannot replace the original inference failure.
    _ => ()
  }
}

///|
fn runtime_reference(workload_id : String) -> String {
  "runtime-" + digest_hex(workload_id)[:16].to_owned()
}

///|
/// An authorized request may fail before entering the adapter. Reuse the
/// operator receipt index, without creating a billable workload or recording
/// the request, credential, diagnostic text or customer-provided retry key.
async fn ApiService::admission_rejection(
  self : ApiService,
  request : @contracts.WorkloadEnvelope,
  reply : HttpReply,
  stage : String,
) -> HttpReply {
  guard request.output_format == "openai.chat.completion" &&
    (
      request.workload_id.has_prefix("openai-client-") ||
      request.workload_id.has_prefix("openai-probe-")
    ) else {
    return reply
  }
  let value = @json.parse(reply.body) catch { _ => return reply }
  guard value is { "error": Object(fields), .. } &&
    fields.get("message") is Some(String(message)) &&
    fields.get("code") is Some(String(code)) &&
    @contracts.valid_identifier(code) else {
    return reply
  }
  let reference = runtime_reference(request.workload_id)
  self.with_audit_lock(() => {
    let event = self.next_audit(
      "credential-scope:" + request.credential_scope,
      "workload.reject",
      request.model_selector,
      stage,
      "rejected",
      code,
      "rejected:" + request.workload_id + ":" + reference,
      @async.now(),
    )
    self.store.append_audit(event)
  }) catch {
    _ => return reply
  }
  fields["case_ref"] = Json(reference)
  fields["message"] = Json(message + " [" + reference + "]")
  json_reply(reply.status, value)
}

///|
fn failure_reference(event : @contracts.AuditEvent) -> String? {
  guard event.action
    is ("workload.fail" | "workload.deadline" | "workload.reject") &&
    event.correlation_receipt.split(":").to_array() is [_, id, _] else {
    return None
  }
  Some(runtime_reference(id.to_owned()))
}

///|
/// Attach only the closed outcome and elapsed time to the current page. A
/// missing diagnostic (e.g. log rotation) never turns a failure into success.
async fn ApiService::request_page_items(
  self : ApiService,
  events : Array[@contracts.AuditEvent],
) -> Array[Json] {
  let rows = events.map(event => Json(event))
  let pending : Map[String, Map[String, Json]] = Map([])
  for i, event in events {
    if failure_reference(event) is Some(reference) && rows[i] is Object(fields) {
      fields["case_ref"] = Json(reference)
      pending[reference] = fields
    }
  }
  if !pending.is_empty() && self.observability_store is Some(store) {
    for sample in store.snapshot().events {
      if sample.component == "runtime-adapter" &&
        sample.event_code == "RuntimeInvocationFailed" &&
        sample.correlation_id.has_prefix("runtime-") &&
        sample.correlation_id.length() == 72 &&
        pending.get(sample.correlation_id[:24].to_owned()) is Some(fields) {
        fields["runtime_outcome"] = Json(sample.outcome)
        fields["duration_ms"] = Json(sample.duration_ms)
      }
    }
  }
  rows
}
