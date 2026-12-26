///|
test "runtime process does not become ready before the inference probe" {
  let service : @deployment.ModelServiceInstance = {
    service_id: "model-service",
    model_alias: "model-v1",
    artifact_digest: "sha256:" + "a".repeat(64),
    owner: {
      tenant_ref: "company",
      organization_id: "org",
      reservation_id: None,
    },
    node_ids: ["node-a"],
    runtime_kind: ProcessGroup,
    binding_ref: "runtime",
    exclusive: true,
    generation: 1L,
    desired_running: true,
    observed: Running,
    updated_unix_ms: 1L,
  }
  let value = Json(service)
  assert_true(model_service_deployment_row(value).observed == Starting)
  guard value is Object(fields) else { fail("expected service object") }
  fields["ready"] = false
  assert_true(model_service_deployment_row(Json(fields)).observed == Starting)
  fields["transition"] = { "kind": "Starting", "deadline_unix_ms": "601000" }
  assert_eq(
    model_service_deployment_row(Json(fields)).transition,
    Some({ kind: Starting, deadline_unix_ms: 601000L, }),
  )
  fields.remove("transition")
  fields["ready"] = true
  assert_true(model_service_deployment_row(Json(fields)).observed == Ready)
  fields["observed"] = "Stopped"
  assert_true(model_service_deployment_row(Json(fields)).observed == Stopped)
}

///|
test "management reads show fixed company services without lifecycle controls" {
  let platform : @deployment.ModelServiceInstance = {
    service_id: "platform-model",
    model_alias: "platform-model",
    artifact_digest: "sha256:" + "a".repeat(64),
    owner: { tenant_ref: "", organization_id: "", reservation_id: None, },
    node_ids: ["node-a"],
    runtime_kind: Kubernetes,
    binding_ref: "runtime",
    exclusive: true,
    generation: 2L,
    desired_running: false,
    observed: Stopped,
    updated_unix_ms: 2L,
  }
  let company = {
    ..platform,
    service_id: "company-model",
    owner: {
      tenant_ref: "company",
      organization_id: "org",
      reservation_id: None,
    },
    runtime_kind: ProcessGroup,
  }
  let archived = {
    ..company,
    service_id: "released-model",
    owner: { ..company.owner, reservation_id: Some("released"), },
  }
  let assignment = {
    ..platform,
    service_id: "signed-assignment",
    runtime_kind: NodeAssignment,
  }
  let rows = model_service_deployment_rows(
    [Json(platform), Json(company), Json(archived), Json(assignment)],
    [],
  )
  assert_eq(rows.map(row => row.assignment_id), [
    "service:platform-model", "service:company-model",
  ])
  assert_true(rows[0].can_start())
  assert_false(rows[1].can_start())
}

///|
test "accepted startup refresh covers seven minutes without overlap and ends at its deadline" {
  let base = deferred_read_test_model(Deployments)
  let row : @ui.DeploymentRow = {
    assignment_id: "service:company-model",
    deployment_id: "company-model",
    desired: Ready,
    observed: Degraded,
    transition: Some({ kind: Starting, deadline_unix_ms: 600000L, }),
    placement_reason: "#1",
    rollout_active: false,
    model_digest: "digest",
    node_id: "node-a",
    resource_owner: "company",
  }
  let model = {
    ..base,
    console: { ..base.console, deployments: [row], },
    console_read_groups: Map([(DeploymentReads, ReadReady)]),
  }
  let (loading, _) = refresh_transitioning_model_services(
    model,
    _ => @rabbita.none,
    now_unix_ms=420000L,
  )
  assert_true(console_page_read_state(loading) is Refreshing)
  guard loading.console_read_groups.get(DeploymentReads)
    is Some(ReadRefreshing(read_id)) else {
    fail("expected a status request")
  }
  let (overlap, _) = refresh_transitioning_model_services(
    loading,
    _ => @rabbita.none,
    now_unix_ms=420000L,
  )
  assert_true(overlap == loading)
  let (failed, _) = apply_model_service_status(
    loading,
    read_id,
    ModelServiceUpdateFailed(
      authentication_rejected=false,
      state_change=false,
      conflict=false,
    ),
    _ => @rabbita.none,
  )
  assert_true(failed.console.deployments[0].runtime_status_unknown())
  assert_true(failed.console.error_message is Some(_))
  let (idle, _) = refresh_transitioning_model_services(
    failed,
    _ => @rabbita.none,
    now_unix_ms=430000L,
  )
  assert_true(idle == failed)
  let (expired, _) = refresh_transitioning_model_services(
    model,
    _ => @rabbita.none,
    now_unix_ms=600000L,
  )
  assert_true(expired == model)
  // Observed non-readiness without accepted intent should stay idle.
  for state in [@contracts.DeploymentState::Ready, Stopped, Degraded, Starting] {
    let settled = {
      ..model,
      console: {
        ..model.console,
        deployments: [{ ..row, observed: state, transition: None, }],
      },
    }
    let (unchanged, _) = refresh_transitioning_model_services(
      settled,
      _ => @rabbita.none,
      now_unix_ms=420000L,
    )
    assert_true(unchanged == settled)
  }
}

///|
test "a failed cluster tick preserves node history and still observes transitioning deployments" {
  let base = deferred_read_test_model(Deployments)
  let state = @ui.demo_state()
  let row = {
    ..state.deployments[0],
    assignment_id: "service:company-model",
    desired: Ready,
    observed: Starting,
    transition: Some({
      kind: Starting,
      deadline_unix_ms: current_unix_ms() + 600000L,
    }),
  }
  let model = {
    ..base,
    console: { ..base.console, nodes: state.nodes, deployments: [row], },
    console_read_groups: Map([(DeploymentReads, ReadReady)]),
  }
  let generation = model.cluster_poll_generation
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (failed, _) = update_live(
    model,
    Outcome(ClusterPollFailed(generation, false)),
    emit,
  )
  assert_true(failed.console.cluster_snapshot_stale)
  assert_eq(failed.console.nodes, state.nodes)
  assert_eq(failed.cluster_poll_generation, generation)
  guard failed.console_read_groups.get(DeploymentReads)
    is Some(ReadRefreshing(service_read)) else {
    fail("expected a service status read even though node data failed")
  }
  let (repeated, _) = update_live(
    failed,
    Outcome(ClusterPollFailed(generation, false)),
    emit,
  )
  assert_true(
    repeated.console_read_groups.get(DeploymentReads) ==
    Some(ReadRefreshing(service_read)),
  )
  let (nodes_page, _) = update_live(model, Console(Navigate(Nodes)), emit)
  let (stale, _) = update_live(
    nodes_page,
    Outcome(ClusterPollFailed(generation, false)),
    emit,
  )
  assert_true(stale.console.cluster_snapshot_stale)
  assert_true(stale.console_read_groups.get(DeploymentReads) == Some(ReadReady))
  let (refreshed, _) = update_live(stale, Console(Refresh), emit)
  assert_true(refreshed.console.loading)
  let (duplicate, _) = update_live(refreshed, Console(Refresh), emit)
  assert_true(duplicate == refreshed)
  let (recovered, _) = update_live(
    stale,
    Outcome(
      ClusterPolled(generation, state.nodes, [], node_observation_fixture([])),
    ),
    emit,
  )
  assert_false(recovered.console.cluster_snapshot_stale)
  let (out_of_date, _) = update_live(
    recovered,
    Outcome(ClusterPollFailed(generation - 1L, true)),
    emit,
  )
  assert_true(out_of_date == recovered)
  let (expired, _) = update_live(
    recovered,
    Outcome(ClusterPollFailed(generation, true)),
    emit,
  )
  assert_false(expired.console.operator_authenticated)
}

///|
test "confirmed managed stop retains the observed transition and rejects stale outcomes" {
  let base = deferred_read_test_model(Deployments)
  let row : @ui.DeploymentRow = {
    ..@ui.demo_state().deployments[0],
    assignment_id: "service:company-model",
    desired: Ready,
    observed: Ready,
  }
  let model = {
    ..base,
    console: { ..base.console, deployments: [row], },
    console_read_groups: Map([(DeploymentReads, ReadReady)]),
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let confirm = Console(ConfirmAction(StopDeployment(row.assignment_id)))
  let (unconfirmed, _) = update_live(model, confirm, emit)
  assert_true(unconfirmed == model)
  let (reviewing, _) = update_live(
    model,
    Console(BeginStopDeployment(row.assignment_id)),
    emit,
  )
  let (pending, _) = update_live(reviewing, confirm, emit)
  assert_true(pending.console.confirmation is None)
  guard pending.console_read_groups.get(DeploymentReads)
    is Some(ReadRefreshing(id)) else {
    fail("expected a managed stop")
  }
  assert_true(pending.console.deployments[0] == row)
  let (duplicate, _) = update_live(pending, confirm, emit)
  assert_true(duplicate == pending)
  let stopping = {
    ..row,
    desired: Stopped,
    observed: Degraded,
    transition: Some({
      kind: Stopping,
      deadline_unix_ms: current_unix_ms() + 600000L,
    }),
  }
  let (loaded, _) = update_live(
    pending,
    Outcome(ModelServiceUpdated(id, ModelServiceChanged(stopping))),
    emit,
  )
  assert_true(loaded.console.deployments[0] == stopping)
  assert_true(loaded.console.success_message is None)
  assert_eq(loaded.cluster_poll_generation, model.cluster_poll_generation)
  let (duplicate, _) = update_live(
    loaded,
    Console(BeginStopDeployment(row.assignment_id)),
    emit,
  )
  assert_true(duplicate == loaded)
  let (checking, _) = refresh_transitioning_model_services(loaded, emit)
  assert_true(console_page_read_state(checking) is Refreshing)
  let (stale, _) = update_live(
    checking,
    Outcome(
      ModelServiceUpdated(
        id,
        ModelServiceUpdateFailed(
          authentication_rejected=true,
          state_change=true,
          conflict=false,
        ),
      ),
    ),
    emit,
  )
  assert_true(stale == checking)
  guard checking.console_read_groups.get(DeploymentReads)
    is Some(ReadRefreshing(check_id)) else {
    fail("expected a status request")
  }
  let (settled, _) = update_live(
    checking,
    Outcome(
      ModelServiceUpdated(
        check_id,
        ModelServicesObserved([
          { ..stopping, observed: Stopped, transition: None, },
        ]),
      ),
    ),
    emit,
  )
  assert_true(settled.console.deployments[0].observed == Stopped)
  assert_true(settled.console.deployments[0].can_start())
}

///|
test "core refresh does not lose a managed change across related routes" {
  let base = deferred_read_test_model(Deployments)
  let row = {
    ..@ui.demo_state().deployments[0],
    assignment_id: "service:company-model",
    desired: Stopped,
    observed: Stopped,
  }
  let model = {
    ..base,
    console: { ..base.console, deployments: [row], },
    console_read_groups: Map([(DeploymentReads, ReadReady)]),
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (starting, _) = update_live(
    model,
    Console(ModelPoolAction("service-start/company-model")),
    emit,
  )
  guard starting.console_read_groups.get(DeploymentReads)
    is Some(ReadRefreshing(id)) else {
    fail("expected an in-flight managed start")
  }
  let (ignored, _) = update_live(starting, Console(Refresh), emit)
  assert_true(ignored == starting)
  let (away, _) = update_live(starting, Console(Navigate(Nodes)), emit)
  let (refresh, _) = update_live(away, Console(Refresh), emit)
  assert_true(refresh.console.loading)
  let (catalog, _) = update_live(refresh, Console(Navigate(Catalog)), emit)
  let (reloaded, _) = update_live(catalog, Outcome(Loaded(base.console)), emit)
  assert_true(
    reloaded.console_read_groups.get(DeploymentReads) ==
    Some(ReadRefreshing(id)),
  )
  let (still_busy, _) = update_live(reloaded, Console(Refresh), emit)
  assert_true(still_busy == reloaded)
  let row = { ..row, desired: Ready, observed: Starting, }
  let (updated, _) = update_live(
    reloaded,
    Outcome(ModelServiceUpdated(id, ModelServiceChanged(row))),
    emit,
  )
  let (returned, _) = update_live(updated, Console(Navigate(Deployments)), emit)
  assert_true(console_page_read_state(returned) is Ready)
  assert_true(returned.console.deployments[0] == row)
  assert_false(returned.console.deployments[0].can_start())
}

///|
test "an uncertain start checks status before exposing another action" {
  let base = deferred_read_test_model(Deployments)
  let row : @ui.DeploymentRow = {
    ..@ui.demo_state().deployments[0],
    assignment_id: "service:test-model",
    desired: Stopped,
    observed: Stopped,
  }
  let model = {
    ..base,
    console: { ..base.console, deployments: [row], },
    console_read_groups: Map([(DeploymentReads, ReadReady)]),
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (pending, _) = update_live(
    model,
    Console(ModelPoolAction("service-start/test-model")),
    emit,
  )
  guard pending.console_read_groups.get(DeploymentReads)
    is Some(ReadRefreshing(id)) else {
    fail("expected a managed start")
  }
  let (checking, _) = update_live(
    pending,
    Outcome(
      ModelServiceUpdated(
        id,
        ModelServiceUpdateFailed(
          authentication_rejected=false,
          state_change=true,
          conflict=false,
        ),
      ),
    ),
    emit,
  )
  guard checking.console_read_groups.get(DeploymentReads)
    is Some(ReadRefreshing(check_id)) else {
    fail("expected verification after uncertain start")
  }
  assert_not_eq(check_id, id)
  assert_true(checking.console.error_message is Some(_))
  let (failed, _) = update_live(
    checking,
    Outcome(
      ModelServiceUpdated(
        check_id,
        ModelServiceUpdateFailed(
          authentication_rejected=false,
          state_change=false,
          conflict=false,
        ),
      ),
    ),
    emit,
  )
  assert_true(failed.console.deployments[0].runtime_status_unknown())
  let (retry, _) = update_live(
    failed,
    Console(ModelPoolAction("service-start/test-model")),
    emit,
  )
  assert_true(retry == failed)
}

///|
test "stopped services honor current ownership and other live placements on either member" {
  let base = deferred_read_test_model(Deployments)
  let row = {
    ..@ui.demo_state().deployments[0],
    assignment_id: "service:old",
    node_id: "one · two",
    desired: Stopped,
    observed: Stopped,
  }
  let model = {
    ..base,
    console: {
      ..base.console,
      deployments: [row],
      node_ownership: Map([("two", "Company")]),
    },
    console_read_groups: Map([(DeploymentReads, ReadReady)]),
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  assert_eq(model.console.deployment_access(row).resource_owner, "Company")
  let start = Console(ModelPoolAction("service-start/old"))
  let (blocked, _) = update_live(model, start, emit)
  assert_true(blocked == model)
  let active = {
    ..row,
    assignment_id: "service:current",
    node_id: "two",
    desired: Ready,
    observed: Ready,
  }
  let busy = {
    ..model,
    console: {
      ..model.console,
      node_ownership: Map([]),
      deployments: [row, active],
    },
  }
  let (ignored, _) = update_live(busy, start, emit)
  assert_true(ignored == busy)
  let review = Console(BeginStopDeployment(active.assignment_id))
  let (armed, _) = update_live(busy, review, emit)
  assert_true(armed.console.confirmation is Some(_))
  let reserved = {
    ..armed,
    console: { ..armed.console, node_ownership: model.console.node_ownership, },
  }
  let (kept, _) = update_live(
    reserved,
    Console(ConfirmAction(StopDeployment(active.assignment_id))),
    emit,
  )
  assert_true(kept == reserved)
}

///|
test "settings read is opt-in, scoped, retryable and independent of the service list" {
  let model = deferred_read_test_model(Deployments)
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  assert_false(
    console_read_group_paths(DeploymentReads, "").contains("/v1/model-pool"),
  )
  let (started, _) = update_live(model, Console(ReadModelPool), emit)
  guard started.console.model_pool.read is Fetching(id) else {
    fail("no settings read")
  }
  let (duplicate, _) = update_live(started, Console(ReadModelPool), emit)
  assert_true(duplicate == started)
  let (ignored, _) = update_live(
    started,
    Outcome(ModelPoolRead("stale", Err(true))),
    emit,
  )
  assert_true(ignored == started)
  let (failed, _) = update_live(
    started,
    Outcome(ModelPoolRead(id, Err(false))),
    emit,
  )
  assert_true(failed.console.model_pool.read is Failed)
  assert_true(failed.console.deployments == model.console.deployments)
  let (again, _) = update_live(failed, Console(ReadModelPool), emit)
  assert_true(again.console.model_pool.read is Fetching(_))
}
