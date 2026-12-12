///|
test "a missing lease snapshot can be retried without blocking other commerce pages" {
  let start = deferred_read_test_model(Agreements)
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let payload : CommerceReadPayload = {
    cost_centers: [],
    agreements: [],
    qualified_services: [],
    enterprise_lease_requests: [],
    offline_commerce: start.console.offline_commerce,
    portal_snapshot_read: false,
  }
  let (waiting, _) = schedule_deferred_reads(start, Agreements, emit)
  guard waiting.console_read_groups.get(CommerceReads) is Some(ReadPending(id)) else {
    fail("missing commerce request")
  }
  let (partial, _) = update_live(
    waiting,
    Outcome(
      DeferredReadLoaded(
        waiting.console.locale,
        CommerceReads,
        id,
        GroupCommerce(payload),
      ),
    ),
    emit,
  )
  assert_true(console_page_read_state(partial) is Failed)
  let orders = {
    ..partial,
    console: { ..partial.console, route: OfflineCommerce, },
  }
  assert_true(console_page_read_state(orders) is Ready)
  assert_true(deferred_read_pending(orders, OfflineCommerce) is None)
  let (retry, _) = update_live(partial, Console(RetryPageRead), emit)
  guard retry.console_read_groups.get(CommerceReads) is Some(ReadPending(next)) else {
    fail("retry did not read the lease queue")
  }
  assert_false(next == id)
  let (complete, _) = update_live(
    retry,
    Outcome(
      DeferredReadLoaded(
        retry.console.locale,
        CommerceReads,
        next,
        GroupCommerce({ ..payload, portal_snapshot_read: true, }),
      ),
    ),
    emit,
  )
  assert_true(console_page_read_state(complete) is Ready)
}

///|
test "issue lookup uses the first authorized page and resets old cursors on a second search" {
  let model = deferred_read_test_model(Nodes)
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (draft, _) = update_live(
    model,
    Console(IssueLookupChanged(" runtime-abc ")),
    emit,
  )
  let (first, _) = update_live(draft, Console(FindIssue), emit)
  assert_eq(first.console.route, Requests)
  assert_eq(first.console.issue_lookup, "")
  assert_true(first.console_read_groups.get(AuditReads) is Some(ReadPending(_)))
  assert_false(first.console.remote_list_pages.contains(RequestReceipts))
  assert_eq(
    operator_page_query(first.console, RequestReceipts).query,
    "runtime-abc",
  )
  let cached = {
    ..first,
    console_read_groups: Map([(AuditReads, ReadReady)]),
    console: {
      ..first.console,
      route: Nodes,
      issue_lookup: "runtime-xyz",
      remote_list_pages: Map([
        (
          RequestReceipts,
          {
            total: 43,
            page: 1,
            cursor: "old",
            previous_cursor: "",
            next_cursor: "",
            generation: 3L,
            loading: false,
            failed: false,
          },
        ),
      ]),
    },
  }
  let (next, _) = update_live(cached, Console(FindIssue), emit)
  let query = operator_page_query(next.console, RequestReceipts)
  assert_eq(query.query, "runtime-xyz")
  assert_eq(query.cursor, "")
  assert_eq(next.console.remote_list_pages[RequestReceipts].generation, 4L)
  assert_true(next.console.remote_list_pages[RequestReceipts].loading)
  let lost = console_session_lost(cached)
  assert_eq(lost.console.issue_lookup, "")
  assert_true(update_live(lost, Console(FindIssue), emit).0 == lost)
}

///|
test "issue handoff returns to its filtered receipt and refuses a changed or ambiguous release" {
  let model = deferred_read_test_model(Requests)
  let base = @ui.demo_state()
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let tag = "1dfd8a868f09f3d8"
  assert_eq(receipt_revision("running@" + tag), Some(tag))
  assert_eq(receipt_revision("running"), None)
  assert_eq(receipt_revision("running@legacy"), None)
  assert_eq(receipt_revision("running@" + tag + "@other"), None)
  let receipt = { ..base.request_details[0], revision: Some(tag), }
  let state = {
    ..base,
    route: Requests,
    request_details: [receipt],
    list_pages: Map([(RequestReceipts, { query: "runtime-example", page: 0, })]),
  }
  let (selected, _) = update_live(
    { ..model, console: state, },
    Console(InspectReceipt(receipt)),
    emit,
  )
  assert_eq(selected.console.route, Deployments)
  assert_eq(focused_console(selected.console).deployments, [base.deployments[0]])
  assert_eq(selected.console.deployments.length(), 2)
  let replaced = {
    ..selected.console,
    deployments: [{ ..base.deployments[0], assignment_id: "replacement", }],
  }
  assert_true(focused_console(replaced).deployments.is_empty())
  let (returned, _) = update_live(selected, Console(Navigate(Requests)), emit)
  assert_eq(
    returned.console.list_pages[RequestReceipts].query,
    "runtime-example",
  )
  assert_true(returned.console.operator_focus is Browse)
  let (expired, _) = update_live(
    returned,
    Console(InspectReceipt({ ..receipt, revision: None, })),
    emit,
  )
  assert_true(expired == returned)
}

///|
test "service generations and public operations resolve only their own instances" {
  let base = @ui.demo_state()
  let op = base.service_deployments[0]
  let public_row = {
    ..base.deployments[0],
    assignment_id: op.assignment_ids[0],
  }
  let service : @ui.ServiceAllocation = {
    id: "reserved",
    model: "same",
    node: "node-1",
    generation: 4L,
    company: "tenant",
    issue: "Partial",
  }
  let private_row = {
    ..base.deployments[0],
    assignment_id: "service:reserved",
    resource_owner: "tenant",
  }
  let state = {
    ..base,
    serving: [service],
    deployments: [public_row, private_row],
    route: Deployments,
  }
  let inspect = (key : String) => {
    let receipt = {
      ..base.request_details[0],
      model_selector: "same",
      revision: Some(release_fingerprint(key)),
    }
    focused_console({ ..state, operator_focus: RequestCase(receipt), }).deployments
  }
  assert_eq(inspect("public/\{op.deployment_id}/\{op.generation}"), [public_row])
  assert_eq(inspect("public/\{op.deployment_id}/\{op.generation + 1L}"), [])
  assert_eq(inspect("binding/reserved/4"), [private_row])
  assert_eq(inspect("binding/reserved/3"), [])
  assert_false(private_row.can_stop())
  assert_false(private_row.can_start())
  let newer = {
    ..state,
    serving: [{ ..service, generation: 5L, }],
    operator_focus: Incident(service),
  }
  assert_true(focused_console(newer).deployments.is_empty())
}

///|
test "returning to a pending deployment resumes one read and ignores its old timer" {
  let (model, intent, example) = quick_deployment_fixture()
  let planned = {
    ..example,
    state: Reconciling,
    created_unix_ms: current_unix_ms(),
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (checking, _) = update_live(model, Console(SubmitQuickDeployment), emit)
  guard checking.console.quick_deployment_check
    is QuickDeploymentChecking(_, id) else {
    fail("deployment should be checking")
  }
  let (away, _) = update_live(checking, Console(Navigate(Deployments)), emit)
  let (waiting, _) = update_live(
    away,
    Outcome(
      QuickDeploymentChecked(id, model.credential, DeploymentObserved(planned)),
    ),
    emit,
  )
  assert_true(
    waiting.console.quick_deployment_check is QuickDeploymentWaiting(_, _),
  )
  assert_true(waiting.console.begin_deployment(None) is None)
  let (resumed, _) = update_live(waiting, Console(Navigate(Catalog)), emit)
  guard resumed.console.quick_deployment_check
    is QuickDeploymentChecking(actual, new_id) else {
    fail("return should check the existing intent")
  }
  assert_eq(actual, intent)
  assert_true(new_id != id)
  let (ready, _) = update_live(
    resumed,
    Outcome(
      QuickDeploymentChecked(
        new_id,
        model.credential,
        DeploymentObserved({ ..planned, state: Ready, }),
      ),
    ),
    emit,
  )
  assert_true(ready.console.quick_deployment_check is QuickDeploymentResolved)
  assert_true(
    update_live(ready, QuickDeploymentPollDue(id, model.credential), emit).0 ==
    ready,
  )
}

///|
#warnings("-alert_unstable")
test "login supports autofill even before input events, with required fields" {
  let base = deferred_read_test_model(Overview)
  let model = {
    ..base,
    credential: "",
    console: { ..base.console, operator_authenticated: false, },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let html = login_view(model, emit).render_to_string()
  assert_true(html.contains("autocomplete=\"username\""))
  assert_true(html.contains("autocomplete=\"current-password\""))
  assert_true(html.contains("required"))
  assert_false(html.contains("type=\"submit\" disabled"))
  assert_true(update_live(model, OperatorLoginSubmitted, emit).0 == model)
}
