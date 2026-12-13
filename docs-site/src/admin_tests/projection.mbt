///|
fn filename() -> String {
  "lunanexa-guide-support-" + v(observed).to_string() + ".json"
}

///|
fn projection_cases() -> Unit {
  scenario(
    "actual diagnostic projection becomes a bounded allowlisted report with distinct original and report times",
    () => {
      let source = payload()
      source.set_with_string("private_credentials", "excluded")
      get(source, "diagnostics.nodes").set_with_string(
        "private_node", "excluded",
      )
      get(source, "diagnostics.components.0").set_with_string(
        "raw_logs", "excluded",
      )
      get(source, "diagnostics.skills.0").set_with_string("prompt", "excluded")
      let before = stringify(source)
      let result = build(source, [
        "skills", "fleet", "health", "knowledge", "alerts",
      ])
      let content = @web.text(result, "content")
      let data = parse(content)
      expect(get(data, "observed_unix_ms"), observed)
      expect(get(data, "report_created_unix_ms"), created)
      expect(
        get(data, "correlation_receipt"),
        get(source, "correlation_receipt"),
      )
      expect(
        get(data, "selected_sections"),
        (
          ["health", "alerts", "fleet", "knowledge", "skills"] :
          FixedArray[String]),
      )
      expect(get(data, "sections.alerts.total"), 1)
      expect(get(data, "sections.fleet.exclusive_leases.total"), 0)
      expect(get(data, "sections.health.reconciliation.pending_actions"), 1)
      for
        key in [
          "private-node", "private_assignment", "private_credentials", "raw_logs",
          "excluded",
        ] {
        expect(content.contains(key), false)
      }
      expect(stringify(source), before)
      let size : Int32 = @web.global("Buffer").apply_with_string("byteLength", [
        content,
      ])
      expect(size < 131072, true)
      expect(get(result, "filename"), filename())
    },
  )
  scenario(
    "missing aggregate evidence remains unknown and does not export fallback zero counts",
    () => {
      let missing = parse("{\"ok\":false,\"error_code\":\"Unavailable\"}")
      let source = payload(
        overrides=["alerts", "nodes", "leases", "recovery"].map(key => {
          (key, missing)
        }),
      )
      let result = report(source, ["health", "fleet", "alerts"])
      for
        key in [
          "alerts", "fleet.nodes", "fleet.exclusive_leases", "health.reconciliation",
        ] {
        expect(
          get(result, "sections." + key),
          obj([("evidence", v("missing"))]),
        )
      }
      expect(
        @web.call(get(result, "missing_evidence"), "includes", [
          v("node-summary"),
        ]),
        true,
      )
    },
  )
  scenario(
    "current fixed controller aggregate shape flows through production projection into report",
    () => {
      let aggregate = parse(
        (
          #|{"ok":true,"value":{
          #|"contract_version":"lunanexa.guide-controller-aggregate.v1","health":"healthy",
          #|"alerts":{"total":2,"critical":1,"by_code":[{"code":"NodeUnreachable","count":2}]},
          #|"nodes":{"total":3,"truncated":false,"by_state":[{"code":"Active","count":2},{"code":"Unreachable","count":1}],"private_node":"excluded"},
          #|"exclusive_leases":{"total":1,"truncated":false,"by_state":[{"code":"Active","count":1}]},
          #|"reconciliation_pending_actions":4}}
        ),
      )
      get(aggregate, "value").set_with_string(
        "generated_unix_ms",
        v(observed - 100.0).to_string(),
      )
      let data = report(payload(overrides=[("aggregate", aggregate)]), [
        "health", "alerts", "fleet",
      ])
      expect(get(data, "sections.health.reconciliation.pending_actions"), 4)
      expect(get(data, "sections.alerts.total"), 2)
      expect(get(data, "sections.fleet.nodes.total"), 3)
      expect(get(data, "observed_unix_ms"), observed)
      expect(
        stringify(data).contains("private_node") ||
        stringify(data).contains("excluded"),
        false,
      )
    },
  )
  scenario(
    "operator can export only knowledge while retaining context and unavailable-evidence caveats",
    () => {
      let source = payload()
      let data = report(source, ["knowledge"])
      expect(
        @web.call(@web.global("Object"), "keys", [get(data, "sections")]),
        (["knowledge"] : FixedArray[String]),
      )
      expect(
        get(data, "sections.knowledge.revision"),
        get(source, "diagnostics.knowledge.revision"),
      )
      let limits = stringify(get(data, "limitations"))
      includes(limits, "Missing evidence is unknown")
      includes(limits, "not independently authenticated")
    },
  )
  scenario(
    "reports preserve truncation, stale knowledge, Unicode names and null knowledge age",
    () => {
      let source = payload()
      get(source, "diagnostics.nodes").set_with_string("truncated", true)
      let knowledge = get(source, "diagnostics.knowledge")
      knowledge.set_with_string("stale", true)
      knowledge.set_with_string("age_ms", parse("null"))
      knowledge.set_with_string("last_successful_index_build", parse("null"))
      get(source, "diagnostics.skills.0").set_with_string(
        "name", "中文指南 · café",
      )
      let data = report(source, ["fleet", "knowledge", "skills"])
      expect(get(data, "sections.fleet.nodes.truncated"), true)
      expect(get(data, "sections.knowledge.age_ms").is_null(), true)
      expect(get(data, "sections.knowledge.stale"), true)
      expect(get(data, "sections.skills.0.name"), "中文指南 · café")
    },
  )
  scenario(
    "no empty, duplicate or unknown section and no malformed observation can produce a report",
    () => {
      let selections : Array[FixedArray[String]] = [
        [],
        ["logs"],
        ["health", "health"],
      ]
      for selection in selections {
        throws(() => build(payload(), selection))
      }
      for
        (path, key, value) in [
          ("", "ok", v(false)),
          ("", "category", v("alerts")),
          ("diagnostics", "generated_unix_ms", v("123")),
          ("diagnostics", "contract_version", v("unknown")),
          ("diagnostics", "missing_evidence", parse("null")),
          ("", "correlation_receipt", v("receipt\nextra")),
          ("diagnostics.nodes", "total", v(-1)),
        ] {
        let source = payload()
        let target = if path == "" { source } else { get(source, path) }
        target.set_with_string(key, value)
        throws(() => build(source, ["fleet"]))
      }
    },
  )
  scenario(
    "report size and projected collection bounds reject instead of silently truncating",
    () => {
      let source = payload()
      let row = obj([
        ("code", v("Alert")),
        ("count", v(1)),
        ("runbook_page_id", v("debug-controller")),
      ])
      get(source, "diagnostics.active_alerts").set_with_string(
        "by_code",
        FixedArray::make(129, row),
      )
      throws(() => build(source, ["alerts"]))
      let large = payload()
      let skill = get(large, "diagnostics.skills.0")
      skill.set_with_string(
        "required_evidence",
        FixedArray::make(32, "a".repeat(128)),
      )
      skill.set_with_string(
        "missing_evidence",
        FixedArray::make(32, "b".repeat(128)),
      )
      get(large, "diagnostics").set_with_string(
        "skills",
        FixedArray::make(32, skill),
      )
      throws(() => build(large, ["skills"]))
    },
  )
}
