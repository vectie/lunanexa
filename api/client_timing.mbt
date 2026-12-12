///|
/// Fixed window of completed attempts on this controller. Never retain the
/// payload, tenant, key, URL or user. Only identified deployment routes
/// contribute an approved model label and an opaque release fingerprint.
priv struct ClientTiming {
  release : (String, String)?
  output : Int32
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
  evidence : DispatchEvidence,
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
    release: evidence.revision.map(tag => (request.model_selector, tag)),
    output: response.usage.output_units,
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
  summarize_samples(self.samples, counts)
}

///|
fn ClientWindow::by_release(
  self : ClientWindow,
) -> Array[@operator_read.ReleaseTiming] {
  let groups : Map[(String, String), Array[ClientTiming]] = Map([])
  for sample in self.samples {
    if sample.release is Some(id) {
      groups.get_or_init(id, () => []).push(sample)
    }
  }
  let keys = groups.keys().to_array()
  keys.sort()
  keys.map(id => {
    let counts = Map([])
    summarize_samples(groups[id], counts)
    { model: id.0, revision: id.1, counts, }
  })
}

///|
fn summarize_samples(
  samples : Array[ClientTiming],
  counts : Map[String, Int32],
) -> Unit {
  for category in ["short", "long", "image"] {
    let rows = samples.filter(sample => sample.category == category)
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
      // Throughput as experienced per request, including queue and prefill.
      let mut units = 0L
      let mut elapsed = 0L
      for row in completed {
        if row.total_ms > 0L && row.output > 0 {
          units += row.output.to_int64()
          elapsed += row.total_ms
        }
      }
      if elapsed > 0L {
        counts[key + "rate_tenths"] = (units * 10000L / elapsed)
          .min(2147483647L)
          .to_int()
      }
      counts[key + "queue"] = timing_p95(completed.map(r => r.queue_ms))
      counts[key + "total"] = timing_p95(completed.map(r => r.total_ms))
      let first = completed.filter_map(r => r.first_ms)
      if !first.is_empty() {
        counts[key + "first"] = timing_p95(first)
      }
    }
  }
}
