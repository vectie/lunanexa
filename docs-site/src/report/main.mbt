///|
let sections : FixedArray[String] = [
  "health", "alerts", "fleet", "knowledge", "skills",
]

///|
let limitations : FixedArray[String] = [
  "Selected aggregate diagnostics from one saved response; not a live or complete cluster report.",
  "Missing evidence is unknown, not zero. Available counts may be bounded or partial.",
  "Observation time is the server projection time, not a simultaneous controller snapshot or export time.",
  "Receipts and knowledge revisions are references, not independently authenticated proof.",
  "Review operational details before sharing; this download does not send a support request.",
  "No production, physical-cluster, model-response, payment or customer-access qualification is established.",
]

///|
fn[T] reject() -> T {
  abort("The selected diagnostic evidence cannot be exported.")
}

///|
fn is_array(v : @js.Value) -> Bool {
  @web.global("Array").apply_with_string("isArray", [v])
}

///|
fn record(v : @js.Value) -> @js.Value {
  guard @web.exists(v) && v.is_object() && !is_array(v) else { reject() }
  v
}

///|
/// Project each field individually. Never serialize source records or credentials.
fn obj(fields : Array[(String, @js.Value)]) -> @js.Value {
  let result = @js.Object::new()
  for (name, value) in fields {
    result[name] = value
  }
  result.to_value()
}

///|
fn label(v : @js.Value, max~ : Int32 = 128) -> String {
  guard v.is_string() else { reject() }
  let s : String = v.cast()
  guard s.length() > 0 && s.length() <= max else { reject() }
  for ch in s {
    if ch < ' ' || ch == '\u007f' {
      reject()
    }
  }
  s
}

///|
fn code(v : @js.Value) -> String {
  let s = label(v)
  for i, ch in s {
    match ch {
      'A'..<='Z' | 'a'..<='z' | '0'..<='9' => ()
      '.' | '_' | ':' | '@' | '/' | '-' if i != 0 => ()
      _ => reject()
    }
  }
  s
}

///|
fn count(v : @js.Value) -> @js.Value {
  let valid : Bool = @web.global("Number").apply_with_string("isSafeInteger", [
    v,
  ])
  guard valid && (v.cast() : Double) >= 0.0 else { reject() }
  v
}

///|
fn flag(v : @js.Value) -> @js.Value {
  guard v.is_bool() else { reject() }
  v
}

///|
fn health(v : @js.Value) -> @js.Value {
  match label(v) {
    "healthy" | "degraded" | "unavailable" | "stale" | "disabled" => v
    _ => reject()
  }
}

///|
fn[T] list(
  v : @js.Value,
  project : (@js.Value) -> T,
  max~ : Int32 = 128,
) -> FixedArray[T] {
  guard is_array(v) else { reject() }
  let n : Int32 = v.get_with_string("length")
  guard n <= max else { reject() }
  FixedArray::makei(n, i => project(v.get_with_index(i)))
}

///|
fn runbook(item : @js.Value) -> (String, @js.Value) {
  ("runbook_page_id", @web.value(code(@web.get(item, "runbook_page_id"))))
}

///|
fn absent() -> @js.Value {
  obj([("evidence", @web.value("missing"))])
}

///|
fn counts(v : @js.Value, missing : Bool) -> @js.Value {
  if missing {
    return absent()
  }
  let summary = record(v)
  obj([
    ("evidence", @web.value("available")),
    ("total", count(@web.get(summary, "total"))),
    ("truncated", flag(@web.get(summary, "truncated"))),
    (
      "by_state",
      @web.value(
        list(@web.get(summary, "by_state"), row => {
          obj([
            ("code", @web.value(code(@web.get(row, "code")))),
            ("count", count(@web.get(row, "count"))),
          ])
        }),
      ),
    ),
  ])
}

///|
fn project(
  v : @js.Value,
  section : String,
  missing : FixedArray[String],
) -> @js.Value {
  match section {
    "health" => {
      let reconciliation = if missing.contains("reconciliation-plan") {
        absent()
      } else {
        let plan = record(@web.get(v, "reconciliation"))
        obj([
          ("evidence", @web.value("available")),
          ("pending_actions", count(@web.get(plan, "pending_actions"))),
          runbook(plan),
        ])
      }
      obj([
        (
          "adapter_health",
          health(@web.get(record(@web.get(v, "adapter")), "health")),
        ),
        (
          "components",
          @web.value(
            list(@web.get(v, "components"), item => {
              obj([
                ("code", @web.value(code(@web.get(item, "code")))),
                ("health", health(@web.get(item, "health"))),
                runbook(item),
              ])
            }),
          ),
        ),
        ("reconciliation", reconciliation),
      ])
    }
    "alerts" => {
      let alerts = record(@web.get(v, "active_alerts"))
      if missing.contains("operator-alerts") {
        return absent()
      }
      obj([
        ("evidence", @web.value("available")),
        ("total", count(@web.get(alerts, "total"))),
        ("critical", count(@web.get(alerts, "critical"))),
        (
          "by_code",
          @web.value(
            list(@web.get(alerts, "by_code"), item => {
              obj([
                ("code", @web.value(code(@web.get(item, "code")))),
                ("count", count(@web.get(item, "count"))),
                runbook(item),
              ])
            }),
          ),
        ),
      ])
    }
    "fleet" =>
      obj([
        (
          "nodes",
          counts(@web.get(v, "nodes"), missing.contains("node-summary")),
        ),
        (
          "exclusive_leases",
          counts(
            @web.get(v, "exclusive_leases"),
            missing.contains("lease-summary"),
          ),
        ),
      ])
    "knowledge" => {
      let k = record(@web.get(v, "knowledge"))
      let built = @web.get(k, "last_successful_index_build")
      let age = @web.get(k, "age_ms")
      obj([
        ("revision", @web.value(code(@web.get(k, "revision")))),
        (
          "last_successful_index_build",
          if built.is_null() {
            built
          } else {
            @web.value(label(built, max=80))
          },
        ),
        ("age_ms", if age.is_null() { age } else { count(age) }),
        ("maximum_age_ms", count(@web.get(k, "maximum_age_ms"))),
        ("stale", flag(@web.get(k, "stale"))),
      ])
    }
    "skills" =>
      @web.value(
        list(
          @web.get(v, "skills"),
          item => {
            obj([
              ("id", @web.value(code(@web.get(item, "id")))),
              ("name", @web.value(label(@web.get(item, "name"), max=120))),
              ("version", @web.value(label(@web.get(item, "version"), max=64))),
              ("enabled", flag(@web.get(item, "enabled"))),
              ("health", health(@web.get(item, "health"))),
              (
                "required_evidence",
                @web.value(
                  list(@web.get(item, "required_evidence"), code, max=32),
                ),
              ),
              (
                "missing_evidence",
                @web.value(
                  list(@web.get(item, "missing_evidence"), code, max=32),
                ),
              ),
              runbook(item),
            ])
          },
          max=32,
        ),
      )
    _ => reject()
  }
}

///|
fn freeze(v : @js.Value) -> @js.Value {
  @web.call(@web.global("Object"), "freeze", [v])
}

///|
fn build(
  payload : @js.Value,
  selection : @js.Value,
  created : @js.Value,
) -> @js.Value {
  guard (flag(@web.get(payload, "ok")).cast() : Bool) &&
    label(@web.get(payload, "category")) == "overview" else {
    reject()
  }
  let v = record(@web.get(payload, "diagnostics"))
  guard label(@web.get(v, "contract_version")) ==
    "lunanexa.guide-diagnostics.v1" else {
    reject()
  }
  let requested = list(selection, code, max=sections.length())
  let chosen = sections.iter().filter(s => requested.contains(s)).to_array()
  guard !chosen.is_empty() && chosen.length() == requested.length() else {
    reject()
  }
  let missing = list(@web.get(v, "missing_evidence"), code)
  let observation = count(@web.get(v, "generated_unix_ms"))
  let timestamp = if created.is_undefined() {
    @web.call(@web.global("Date"), "now", [])
  } else {
    created
  }
  let output = obj([
    ("contract_version", @web.value("lunanexa.guide-support-report.v1")),
    ("observed_unix_ms", observation),
    ("report_created_unix_ms", count(timestamp)),
    (
      "correlation_receipt",
      @web.value(code(@web.get(payload, "correlation_receipt"))),
    ),
    (
      "selected_sections",
      @web.value(FixedArray::makei(chosen.length(), i => chosen[i])),
    ),
    ("missing_evidence", @web.value(missing)),
    ("limitations", @web.value(limitations)),
    (
      "sections",
      obj(chosen.map(section => (section, project(v, section, missing)))),
    ),
  ])
  let json : String = @web.global("JSON").apply_with_string("stringify", [
    output,
    @web.value(0),
    @web.value(2),
  ])
  let content = json + "\n"
  let encoder : @js.Value = @web.global("TextEncoder").new(
    ([] : FixedArray[@js.Value]),
  )
  let bytes = @web.call(encoder, "encode", [@web.value(content)])
  guard (bytes.get_with_string("byteLength") : Int32) <= 131072 else {
    reject()
  }
  freeze(
    obj([
      ("content", @web.value(content)),
      (
        "filename",
        @web.value(
          "lunanexa-guide-support-" + observation.to_string() + ".json",
        ),
      ),
    ]),
  )
}

///|
fn main {
  @js.globalThis.set_with_string(
    "LunaNexaDiagnosticReport",
    freeze(
      obj([
        ("build", @web.value(build)),
        ("sections", freeze(@web.value(sections))),
      ]),
    ),
  )
}
