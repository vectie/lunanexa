///|
fn metric(name : String) -> Unit {
  runtime.metrics.set_with_string(name, count(get(runtime.metrics, name)) + 1.0)
}

///|
fn knowledge_max_age() -> Double {
  let age = number(v(env("COURSEBOOK_KNOWLEDGE_MAX_AGE_MS")))
  if safe_number(v(age)) && age > 0.0 {
    age
  } else {
    604800000.0
  }
}

///|
async fn collect(timeout : Double) -> V {
  wait(
    @diagnostics.collect(
      obj([
        ("origin", v(origin(env("LUNANEXA_CONTROLLER_URL")))),
        ("operatorToken", v(env("LUNANEXA_GUIDE_DIAGNOSTICS_TOKEN"))),
        ("timeoutMs", v(timeout)),
      ]),
    ),
  )
}

///|
async fn persist(line : String) -> Unit {
  let path = audit_path()
  guard path != "" else { fail("administrator audit sink is not configured") }
  wait(
    append_file(path, line, obj([("encoding", v("utf8")), ("mode", v(0o600))])),
  )
  |> ignore
}

///|
async fn audit(
  outcome : String,
  identity : V,
  category : V,
  receipt : String,
  started : Double,
  revision~ : String = "unavailable",
) -> Unit {
  let elapsed = now() - started
  let line = json(
      obj([
        ("timestamp_unix_ms", v(now())),
        (
          "severity",
          v(if outcome == "success" { "Information" } else { "Warning" }),
        ),
        ("component", v("coursebook-guide")),
        ("event_code", v("GuideAdminDiagnosticRequest")),
        ("actor_ref", v(text(identity, "actor_ref", fallback="unverified"))),
        ("role", v(text(identity, "role", fallback="unverified"))),
        (
          "query_category",
          if truthy(category) {
            category
          } else {
            v("unknown")
          },
        ),
        ("knowledge_revision", v(revision)),
        ("adapter_outcome", v(outcome)),
        ("latency_ms", v(if elapsed > 0.0 { elapsed } else { 0.0 })),
        ("correlation_receipt", v(receipt)),
      ]),
    ) +
    "\n"
  @web.invoke(get(process, "stdout"), "write", [v(line)])
  errdefer (if audit_path() != "" {
    @web.invoke(get(process, "stderr"), "write", [
      v("coursebook administrator audit persistence failed\n"),
    ])
  })
  persist(line)
}

///|
async fn assistant_healthy() -> Bool {
  if !enabled() {
    return false
  }
  let response = wait(
    @web.call(@js.globalThis, "fetch", [
      v(gateway() + "/health"),
      obj([("signal", time_limit(1500.0)), ("redirect", v("error"))]),
    ]),
  ) catch {
    _ => return false
  }
  truthy(get(response, "ok"))
}

///|
async fn admin_health() -> Bool {
  if !configured() {
    return false
  }
  persist("")
  let book = load_book()
  load_manifest(get(book, "book")) |> ignore
  let inspected : Double = @web.global("Date").apply_with_string("parse", [
    text(book, "evidence.repository.inspected_at"),
  ])
  if !safe_number(v(inspected)) || now() - inspected > knowledge_max_age() {
    return false
  }
  let results = collect(1500.0)
  truthy(get(results, "health.ok")) &&
  truthy(get(results, "aggregate.ok")) &&
  text(results, "aggregate.value.contract_version") ==
  "lunanexa.guide-controller-aggregate.v1" &&
  text(results, "aggregate.value.health") == "healthy"
}

///|
async fn projection() -> V {
  let book = load_book()
  let manifest = load_manifest(get(book, "book"))
  let snapshots = collect(
    number(v(env("COURSEBOOK_ADMIN_ADAPTER_TIMEOUT_MS", fallback="2500"))),
  )
  let observed = now()
  let options = obj([
    ("book", get(book, "book")),
    ("evidence", get(book, "evidence")),
    ("manifest", manifest),
    ("snapshots", snapshots),
    ("petEnabled", v(enabled())),
    ("adminEnabled", v(true)),
    ("assistantHealthy", v(assistant_healthy())),
    ("now", v(observed)),
    ("knowledgeMaxAgeMs", v(knowledge_max_age())),
    ("adapterMetrics", runtime.metrics),
  ])
  let result : V = @js.Error_::wrap(() => @diagnostics.build(options))
  runtime.metrics.set_with_string("last_success_unix_ms", observed)
  let adapter = get(result, "adapter")
  adapter.set_with_string("last_success_unix_ms", observed)
  let names = runtime.counters.keys().to_array()
  names.sort_by((a, b) => v(a).apply_with_string("localeCompare", [b]))
  adapter.set_with_string(
    "guide_request_outcomes",
    array(
      names.map(name => {
        obj([("code", v(name)), ("count", v(runtime.counters[name]))])
      }),
    ),
  )
  result
}

///|
fn verify(request : V, url : V, category : V) -> V {
  let params = get(url, "searchParams")
  let entries = @web.call(@web.global("Array"), "from", [
    @web.call(params, "keys", []),
  ])
  guard configured() &&
    text(request, "method") == "GET" &&
    truthy(category) &&
    rows(entries).every(item => string(item) == "category") else {
    return absent
  }
  @diagnostics.verify_identity(
    obj([
      ("headers", get(request, "headers")),
      ("method", get(request, "method")),
      ("pathname", get(url, "pathname")),
      ("key", v(env("COURSEBOOK_ADMIN_AUTH_KEY"))),
      (
        "maximumSkewMs",
        v(number(v(env("COURSEBOOK_ADMIN_AUTH_MAX_SKEW_MS", fallback="60000")))),
      ),
    ]),
  )
}

///|
async fn administrator(request : V, url : V, response : V) -> Unit {
  let started = now()
  let supplied = text(request, "headers.x-lunanexa-correlation-id")
  let receipt = if valid(supplied, "^[A-Za-z0-9][A-Za-z0-9._:-]{0,95}$") {
    supplied
  } else {
    random_id()
  }
  let category = @diagnostics.category(
    @web.call(get(url, "searchParams"), "get", [v("category")]),
  )
  let identity = verify(request, url, category)
  if !truthy(identity) {
    record_outcome("admin_denied")
    let mut status = if configured() { 403 } else { 404 }
    audit("denied", identity, category, receipt, started) catch {
      _ => if configured() { status = 503 }
    }
    return respond_error(
      response, status, "administrator diagnostics are unavailable",
    )
  }
  metric("requests_total")
  let data = try {
    let result = projection()
    audit(
      "success",
      identity,
      category,
      receipt,
      started,
      revision=text(result, "knowledge.revision"),
    )
    result
  } catch {
    _ => {
      metric("failures_total")
      record_outcome("admin_failed")
      audit("failed", identity, category, receipt, started) catch {
        _ => ()
      }
      return respond(
        response,
        503,
        obj([
          ("ok", v(false)),
          ("error", v("administrator diagnostics are temporarily unavailable")),
          ("correlation_receipt", v(receipt)),
        ]),
      )
    }
  }
  record_outcome("admin_success")
  respond(
    response,
    200,
    obj([
      ("ok", v(true)),
      ("category", category),
      ("correlation_receipt", v(receipt)),
      ("diagnostics", data),
    ]),
  )
}
