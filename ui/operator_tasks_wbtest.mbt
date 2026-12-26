///|
test "overview review shortcuts target their decision queues, even before first read" {
  let base = { ..demo_state(), locale: ChineseSimplified, }
  let blank = review_destinations({ ..base, enterprise_lease_requests: [], })
  assert_eq(blank[0].0, Agreements)
  assert_eq(blank[0].1, "企业租用申请")
  assert_eq(blank[1].0, Users)
  assert_eq(blank[1].1, "企业注册")
  let pending = base.enterprise_lease_requests[0]
  let history = { ..pending, request_id: "history-row", state: "Approved", }
  let state = {
    ..base,
    route: Agreements,
    enterprise_lease_requests: [history, pending],
  }
  assert_eq(review_destinations(state)[0].1, "企业租用申请 · 1")
  let page = render(state)
  let before_history = page.split("history-row").to_array()[0]
  assert_true(page.contains("history-row"))
  assert_true(before_history.contains(pending.request_id))
  assert_true(before_history.contains("portal-node-id"))
}

///|
test "tasks surface action and issue search without repeating the audit count" {
  let state = { ..demo_state(), route: Overview, locale: ChineseSimplified, }
  let html = render(state)
  assert_true(html.contains("查看请求"))
  assert_true(html.contains("问题编号"))
  assert_true(html.contains("模型与供应方"))
  assert_true(html.contains("交付与结算"))
  assert_true(html.contains("诊断与审计"))
  assert_false(html.contains("变更总数"))
  assert_false(html.contains("<aside class=\"activity-panel\""))
  let requests = render({ ..state, route: Requests, })
  assert_true(requests.contains("搜索请求回执或问题编号"))
  assert_false(requests.contains("id=\"issue-lookup\""))
  let match_row : RequestDetail = {
    revision: Some("1111111111111111"),
    duration_ms: Some(400L),
    timestamp_unix_ms: 1700000000000L,
    action: "workload.invoke.stream",
    model_selector: "example.chat",
    result: "failed",
    receipt: "runtime-1234567890abcdef",
  }
  let detail = render({
    ..state,
    route: Requests,
    request_details: [match_row],
  })
  assert_true(detail.contains("table-scroll request-receipts"))
  assert_true(
    detail.contains("example.chat") &&
    detail.contains("runtime-1234567890abcdef"),
  )
  assert_true(detail.contains("部署 · 1111111111111111"))
  assert_true(
    detail.contains("流式推理 · 400 ms") && detail.contains(">失败<"),
  )
}

///|
test "deploy from library pins exact artifact and version through template selection" {
  let base = demo_state()
  let template = base.catalog_templates[0]
  let row = {
    ..base.models[0],
    state: Approved,
    artifact_digest: template.artifact.digest,
  }
  let different_version = {
    ..template,
    template_id: "other-version",
    model_version: "old",
  }
  let different_digest = {
    ..template,
    template_id: "other-file",
    artifact: { ..template.artifact, digest: "different", },
  }
  let start = {
    ..base,
    route: Models,
    locale: English,
    models: [row],
    quick_node_id: "old",
    quick_lease_days: 30,
    catalog_templates: [different_version, template, different_digest],
  }
  let next = start.begin_deployment(Some(row)).unwrap()
  assert_eq(next.quick_template, "text-small@v1")
  assert_eq(next.quick_node_id, "")
  assert_eq(next.quick_deployment_id, "")
  assert_eq(next.quick_lease_days, 1)
  let task = { ..next, route: Catalog, }
  let html = render(task)
  assert_true(html.contains("Back to Model library"))
  assert_true(html.contains(row.model_id + " · " + row.version))
  assert_true(html.contains("id=\"quick-template\""))
  assert_false(html.contains("other-version"))
  assert_false(html.contains("other-file"))
  assert_false(html.contains("Service operations"))
  assert_false(html.contains("template-registration-form\""))
  assert_true(quick_deployment_can_submit(task))
  assert_false(
    quick_deployment_can_submit({ ..task, quick_template: "other-file@v1", }),
  )
  let stale = { ..task, models: [], }
  assert_false(quick_deployment_can_submit(stale))
  assert_true(render(stale).contains("The model changed"))
  let unmatched = { ..task, catalog_templates: [different_version], }
  let missing = render(unmatched)
  assert_true(missing.contains("No matching template"))
  assert_true(missing.contains("id=\"template-runtime-picker\""))
  assert_false(missing.contains("id=\"quick-template\""))
  assert_false(missing.contains("id=\"template-model-picker\""))
  assert_false(unmatched.template_matches_focus())
  assert_true(start.begin_deployment(None) is None)
}

///|
test "public machine choice cannot silently become a company reservation" {
  let state = { ..demo_state(), route: Deployments, locale: English, }
  let fresh = state.begin_deployment(None).unwrap()
  let machine = state.nodes[0].node_id
  let task = {
    ..fresh,
    route: Catalog,
    quick_node_id: machine,
    quick_lease_days: 7,
    quick_template: "text-small@v1",
    node_ownership: Map([]),
  }
  assert_true(quick_deployment_can_submit(task))
  let html = render(task)
  assert_true(html.contains("Back to Running services"))
  assert_true(html.contains("Placement · " + machine + " · 7 days"))
  let changed = { ..task, node_ownership: Map([(machine, "company-a")]), }
  assert_false(quick_deployment_can_submit(changed))
  assert_true(render(changed).contains("Machine unavailable"))
  assert_false(quick_deployment_can_submit({ ..task, nodes: [], }))
  assert_true(quick_deployment_can_submit({ ..changed, quick_node_id: "", }))
}

///|
test "node incident puts the selected machine first without hiding cluster peers" {
  let base = demo_state()
  let node = base.nodes[1]
  let state = {
    ..base,
    operator_focus: Incident({
      id: "service",
      model: "example",
      generation: 4L,
      node: node.node_id,
      company: "company-a",
      issue: "Unreachable",
    }),
  }
  assert_eq(incident_first(state)[0], node)
  assert_eq(incident_first(state).length(), base.nodes.length())
  assert_eq(incident_first(state)[1], base.nodes[0])
}

///|
test "evidence handoff expands the matching machine and retains peers" {
  let state = demo_state()
  let target = state.nodes[1]
  let selected = {
    ..state,
    route: Nodes,
    operator_focus: NodeEvidence(target.node_id),
  }
  assert_eq(incident_first(selected)[0], target)
  let html = render(selected)
  assert_true(html.contains("node-record node-focus"))
  assert_true(html.contains(state.nodes[0].node_id))
  assert_false(
    render({ ..selected, operator_focus: Browse, }).contains(
      "node-record node-focus",
    ),
  )
}

///|
test "public placement rejects active services and stale or offline nodes" {
  let base = demo_state()
  let node = base.nodes[0]
  let task = {
    ..base,
    route: Catalog,
    quick_template: "text-small@v1",
    quick_node_id: node.node_id,
  }
  assert_true(quick_deployment_can_submit(task))
  let service = {
    ..base.deployments[0],
    node_id: "other · " + node.node_id,
    observed: Ready,
  }
  let busy = { ..task, deployments: [service], }
  assert_false(quick_deployment_can_submit(busy))
  assert_true(render(busy).contains(" · In use"))
  assert_false(
    quick_deployment_can_submit({ ..task, cluster_snapshot_stale: true, }),
  )
  assert_false(
    quick_deployment_can_submit({
      ..task,
      nodes: [{ ..node, state: Unreachable, }],
    }),
  )
}
