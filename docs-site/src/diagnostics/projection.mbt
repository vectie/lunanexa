///|
fn state_code(value : V) -> String {
  let key = if value.is_string() {
    string(value)
  } else if @web.exists(value) && value.is_object() && !is_array(value) {
    let names = keys(value)
    if names.length() == 1 {
      names[0]
    } else {
      ""
    }
  } else {
    ""
  }
  if valid(key, "^[A-Za-z][A-Za-z0-9._-]{0,63}$") {
    key
  } else {
    "Unknown"
  }
}

///|
fn snapshot(snapshots : V, key : String) -> V {
  let found = get(snapshots, key)
  if truthy(get(found, "ok")) {
    get(found, "value")
  } else {
    absent
  }
}

///|
fn counted(codes : Array[String]) -> Array[V] {
  let counts : Map[String, Int32] = Map([])
  for code in codes {
    counts[code] = counts.get(code).unwrap_or(0) + 1
  }
  let names = counts.keys().to_array()
  names.sort_by((a, b) => v(a).apply_with_string("localeCompare", [b]))
  names.map(name => obj([("code", v(name)), ("count", v(counts[name]))]))
}

///|
/// Aggregate and per-record adapters share the same public state projection.
fn states(source : V, aggregated : Bool) -> V {
  if aggregated {
    let groups = rows(get(source, "by_state"), limit=128).map(row => {
      obj([
        ("code", v(state_code(get(row, "code")))),
        ("count", v(count(get(row, "count")))),
      ])
    })
    return obj([
      ("total", v(count(get(source, "total")))),
      (
        "truncated",
        v(
          truthy(get(source, "truncated")) ||
          count(get(source, "by_state.length")) > 128.0,
        ),
      ),
      ("by_state", array(groups)),
    ])
  }
  let items = rows(source, limit=10000)
  obj([
    ("total", v(items.length())),
    ("truncated", v(is_array(source) && count(get(source, "length")) > 10000.0)),
    (
      "by_state",
      array(counted(items.map(row => state_code(get(row, "state"))))),
    ),
  ])
}

///|
fn alerts(source : V, aggregated : Bool, runbooks : V) -> V {
  let (total, critical, groups) = if aggregated {
    (
      count(get(source, "total")),
      count(get(source, "critical")),
      rows(get(source, "by_code"), limit=128),
    )
  } else {
    let codes : Array[String] = []
    let mut critical = 0
    if is_array(source) {
      let size : Int32 = source.get_with_string("length")
      for i in 0..<size {
        let row : V = source.get_with_index(i)
        if state_code(get(row, "lifecycle")) == "Resolved" {
          continue
        }
        let code = text(row, "event.code")
        codes.push(
          if valid(code, "^[A-Za-z][A-Za-z0-9._-]{0,63}$") {
            code
          } else {
            "Unknown"
          },
        )
        if state_code(get(row, "event.severity")) == "Critical" {
          critical += 1
        }
        if codes.length() >= 10000 {
          break
        }
      }
    }
    (
      codes.length().to_double(),
      critical.to_double(),
      counted(codes).iter().take(128).to_array(),
    )
  }
  let by_code = groups.map(item => {
    let requested = text(item, "code")
    let code = if valid(requested, "^[A-Za-z0-9._:-]{1,80}$") {
      requested
    } else {
      "Unknown"
    }
    let page = @web.get(runbooks, code)
    obj([
      ("code", v(code)),
      ("count", v(count(get(item, "count")))),
      (
        "runbook_page_id",
        if page.is_string() {
          page
        } else {
          get(runbooks, "UnknownDiagnostic")
        },
      ),
    ])
  })
  obj([
    ("total", v(total)),
    ("critical", v(critical)),
    ("by_code", array(by_code)),
  ])
}

///|
fn component(code : String, health : String, page : String) -> V {
  obj([("code", v(code)), ("health", v(health)), ("runbook_page_id", v(page))])
}

///|
fn summarize_skills(
  manifest : V,
  available : Map[String, Bool],
  pet : Bool,
  admin : Bool,
) -> (V, Array[String], Bool) {
  let needed : Set[String] = Set([])
  let mut degraded = true
  let skills = rows(get(manifest, "skills")).map(skill => {
    let id = text(skill, "id")
    let enabled = match id {
      "moonbook.repository-coursebook" => true
      "moonbook.book-pet-query" => pet
      "lunanexa.admin-guide-diagnostics" => admin
      _ => false
    }
    let required = rows(get(skill, "required_evidence")).map(string)
    let missing = required.filter(key => !available.get(key).unwrap_or(false))
    if enabled {
      for key in required {
        needed.insert(key)
      }
    }
    if id == "lunanexa.admin-guide-diagnostics" {
      degraded = !missing.is_empty()
    }
    let health = if !enabled {
      "disabled"
    } else if missing.is_empty() {
      "healthy"
    } else {
      "degraded"
    }
    obj([
      ("id", v(id)),
      ("name", v(text(skill, "name"))),
      ("version", v(text(skill, "version"))),
      ("audience", array(rows(get(skill, "audience")))),
      ("enabled", v(enabled)),
      ("health", v(health)),
      ("required_evidence", array(required)),
      ("missing_evidence", array(missing)),
      ("allowed_tools", array(rows(get(skill, "allowed_tools")))),
      ("allowed_data", array(rows(get(skill, "allowed_data")))),
      ("runbook_page_id", v(text(skill, "runbook_page_id"))),
    ])
  })
  let missing = available
    .keys()
    .filter(key => needed.contains(key) && !available[key])
    .to_array()
  missing.sort_by((a, b) => v(a).apply_with_string("localeCompare", [b]))
  (array(skills), missing, degraded)
}

///|
#export_name("buildGuideDiagnostics")
pub fn build(options : V) -> V {
  let book = get(options, "book")
  let manifest = validate_manifest(get(options, "manifest"), book)
  let runbooks = get(manifest, "diagnostic_runbooks")
  let evidence = get(options, "evidence")
  let snapshots = get(options, "snapshots")
  let metrics = get(options, "adapterMetrics")
  let observed = now(options)
  let inspected = text(evidence, "repository.inspected_at")
  let at : Double = @web.global("Date").apply_with_string("parse", [inspected])
  let age = observed - at
  let known = (@web.global("Number").apply_with_string("isFinite", [at]) : Bool)
  let limit = count(get(options, "knowledgeMaxAgeMs"))
  let max_age = if limit > 0.0 { limit } else { 604800000.0 }
  let stale = !known || age > max_age
  let aggregate = snapshot(snapshots, "aggregate")
  let aggregated = text(aggregate, "contract_version") ==
    "lunanexa.guide-controller-aggregate.v1"
  let pet = truthy(get(options, "petEnabled"))
  let assistant = truthy(get(options, "assistantHealthy"))
  let admin = get(options, "adminEnabled").is_undefined() ||
    truthy(get(options, "adminEnabled"))
  let available : Map[String, Bool] = {
    "coursebook": text(book, "contract_version") ==
    "moonbook.repository-coursebook.v1",
    "coursebook-evidence": text(evidence, "contract_version") ==
    "moonbook.repository-coursebook-evidence.v1",
    "moonclaw-health": pet && assistant,
    "controller-health": truthy(get(snapshots, "health.ok")),
    "operator-alerts": aggregated || truthy(get(snapshots, "alerts.ok")),
    "node-summary": aggregated || truthy(get(snapshots, "nodes.ok")),
    "lease-summary": aggregated || truthy(get(snapshots, "leases.ok")),
    "reconciliation-plan": aggregated || truthy(get(snapshots, "recovery.ok")),
  }
  let (skills, missing, degraded) = summarize_skills(
    manifest, available, pet, admin,
  )
  let components = [
    component(
      "Coursebook",
      if available["coursebook"] {
        "healthy"
      } else {
        "unavailable"
      },
      "source-ledger",
    ),
    component(
      "KnowledgeIndex",
      if stale {
        "stale"
      } else {
        "healthy"
      },
      text(runbooks, "KnowledgeRevisionStale"),
    ),
    component(
      "GuideAssistant",
      if !pet {
        "disabled"
      } else if assistant {
        "healthy"
      } else {
        "unavailable"
      },
      text(runbooks, "GuideAdapterUnavailable"),
    ),
    component(
      "PlatformController",
      if available["controller-health"] {
        "healthy"
      } else {
        "unavailable"
      },
      text(runbooks, "ControllerUnavailable"),
    ),
    component(
      "AdministratorDiagnostics",
      if degraded {
        "degraded"
      } else {
        "healthy"
      },
      "debug-controller",
    ),
  ]
  fn source(key : String, fallback : String) -> V {
    if aggregated {
      get(aggregate, key)
    } else {
      snapshot(snapshots, fallback)
    }
  }
  let pending = if aggregated {
    count(get(aggregate, "reconciliation_pending_actions"))
  } else {
    let actions = get(snapshot(snapshots, "recovery"), "actions")
    if is_array(actions) {
      count(get(actions, "length"))
    } else {
      0.0
    }
  }
  let last = count(get(metrics, "last_success_unix_ms"))
  let result = obj([
    ("contract_version", v("lunanexa.guide-diagnostics.v1")),
    ("generated_unix_ms", v(count(v(observed)))),
    (
      "knowledge",
      obj([
        ("revision", v(hash([json(book), json(evidence)]))),
        (
          "last_successful_index_build",
          if inspected == "" {
            absent
          } else {
            v(inspected)
          },
        ),
        (
          "age_ms",
          if !known {
            absent
          } else if age < 0.0 {
            v(0)
          } else {
            v(age)
          },
        ),
        ("maximum_age_ms", v(max_age)),
        ("stale", v(stale)),
      ]),
    ),
    ("components", array(components)),
    ("active_alerts", alerts(source("alerts", "alerts"), aggregated, runbooks)),
    (
      "reconciliation",
      obj([
        ("pending_actions", v(pending)),
        (
          "runbook_page_id",
          if pending > 0.0 {
            get(runbooks, "ReconciliationBacklog")
          } else {
            v("observability-recovery")
          },
        ),
      ]),
    ),
    ("nodes", states(source("nodes", "nodes"), aggregated)),
    (
      "exclusive_leases",
      states(source("exclusive_leases", "leases"), aggregated),
    ),
    ("skills", skills),
    ("missing_evidence", array(missing)),
    (
      "adapter",
      obj([
        ("health", v(if missing.is_empty() { "healthy" } else { "degraded" })),
        ("requests_total", v(count(get(metrics, "requests_total")))),
        ("failures_total", v(count(get(metrics, "failures_total")))),
        ("last_success_unix_ms", if last == 0.0 { absent } else { v(last) }),
      ]),
    ),
  ])
  guard bytes(json(result)) <= max_output else {
    abort("diagnostic projection exceeds output budget")
  }
  result
}
