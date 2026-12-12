///|
/// Fixed window of completed attempts on this controller. Never retain the
/// request, response, tenant, key, URL, model selector or a user identifier.
priv struct ClientTiming {
  category : String
  stream : Bool
  failed : Bool
  queue_ms : Int64
  first_ms : Int64?
  total_ms : Int64
}

///|
priv struct ClientWindow {
  samples : Array[ClientTiming]
  mut next : Int32
}

///|
fn ClientWindow::new() -> ClientWindow {
  { samples: [], next: 0, }
}

///|
fn ClientWindow::append(self : ClientWindow, sample : ClientTiming) -> Unit {
  if self.samples.length() < 256 {
    self.samples.push(sample)
  } else {
    self.samples[self.next] = sample
  }
  self.next = (self.next + 1) % 256
}

///|
fn client_category(payload : Json, bytes : Int32) -> String {
  if payload is { "messages": Array(messages), .. } &&
    messages.any(message => {
      message is { "content": Array(parts), .. } &&
      parts.any(part => part is { "type": "image_url", .. })
    }) {
    "image"
  } else if bytes >= 65536 {
    "long"
  } else {
    "short"
  }
}

///|
fn ApiService::record_client_timing(
  self : ApiService,
  request : @contracts.WorkloadEnvelope,
  response : @contracts.WorkloadResponse,
) -> Unit {
  guard request.workload_id.has_prefix("openai-client-") &&
    request.output_format == "openai.chat.completion" else {
    return
  }
  let timing = response.timing
  let start = timing.accepted_unix_ms
  let end = timing.completed_unix_ms
  guard start > 0L && end >= start else { return }
  let first = timing.first_output_unix_ms
  self.client_window.append({
    category: client_category(
      request.payload,
      request.resource_ceiling.max_input_units,
    ),
    stream: request.stream,
    failed: response.state != Succeeded,
    queue_ms: response.usage.queue_ms.max(0L),
    first_ms: if request.stream && first >= start && first <= end {
      Some(first - start)
    } else {
      None
    },
    total_ms: end - start,
  })
}

///|
fn timing_p95(times : Array[Int64]) -> Int32 {
  times.sort()
  times[(times.length() * 95 - 1) / 100].min(2147483647L).to_int()
}

///|
fn ClientWindow::summarize(
  self : ClientWindow,
  counts : Map[String, Int32],
) -> Unit {
  for category in ["short", "long", "image"] {
    let rows = self.samples.filter(sample => sample.category == category)
    if rows.is_empty() {
      continue
    }
    let key = "latency_" + category + "_"
    let completed = rows.filter(sample => !sample.failed)
    counts[key + "count"] = rows.length()
    counts[key + "failed"] = rows.length() - completed.length()
    counts[key + "streams"] = rows.count_if(r => r.stream)
    counts[key + "stream_failed"] = rows.count_if(r => r.stream && r.failed)
    if !completed.is_empty() {
      counts[key + "queue"] = timing_p95(completed.map(r => r.queue_ms))
      counts[key + "total"] = timing_p95(completed.map(r => r.total_ms))
      let first = completed.filter_map(r => r.first_ms)
      if !first.is_empty() {
        counts[key + "first"] = timing_p95(first)
      }
    }
  }
}
