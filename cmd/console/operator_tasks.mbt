///|
/// Keep the same bounded, authority-checked POST as the receipts page. The
/// first visit already fetches that page; later lookups need only one read.
fn find_issue(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let query = model.console.issue_lookup.trim().to_owned()
  guard query != "" &&
    query.length() <= 256 &&
    (model.demo_mode || model.console.operator_authenticated) else {
    return (model, @rabbita.none)
  }
  let pages = model.console.list_pages.copy()
  pages[RequestReceipts] = { query, page: 0, }
  let remote = model.console.remote_list_pages.copy()
  if remote.get(RequestReceipts) is Some(old) {
    remote[RequestReceipts] = { ..old, page: 0, cursor: "", }
  }
  let current = {
    ..model,
    console: {
      ..model.console,
      issue_lookup: "",
      list_pages: pages,
      remote_list_pages: remote,
    },
  }
  let (next, nav) = update_live(current, Console(Navigate(Requests)), emit)
  if !current.console_read_groups.contains(AuditReads) {
    return (next, nav)
  }
  let (next, search) = schedule_operator_page(
    next,
    RequestReceipts,
    "",
    0,
    emit,
  )
  (next, @rabbita.batch([nav, search]))
}

///|
fn enter_task(
  model : AppModel,
  route : @ui.OperatorRoute,
  focus : @ui.OperatorFocus,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let (next, nav) = update_live(model, Console(Navigate(route)), emit)
  ({ ..next, console: { ..next.console, operator_focus: focus, }, }, nav)
}

///|
/// A receipt identifies what ran at dispatch. A later service sharing an
/// alias cannot be substituted for an absent, changed or pre-admission run.
fn receipt_revision(prior : String) -> String? {
  guard prior.split("@").to_array() is [_, tag] &&
    tag.length() == 16 &&
    tag.iter().all(c => c is ('0'..<='9' | 'a'..<='f')) else {
    return None
  }
  Some(tag.to_owned())
}

///|
/// Mirrors the opaque public fingerprints in api/serving_release.mbt.
fn release_fingerprint(value : String) -> String {
  @crypto.bytes_to_hex_string(@crypto.sha256(@utf8.encode(value)))[:16].to_owned()
}

///|
/// Scope the presented rows only, leaving the controller's complete read and
/// checks intact. No extra reads or per-service probes run on navigation.
fn focused_console(state : @ui.ConsoleState) -> @ui.ConsoleState {
  match (state.route, state.operator_focus) {
    (Deployments, RequestCase(detail)) => {
      guard detail.revision is Some(tag) else {
        return { ..state, deployments: [], }
      }
      let ids : Map[String, Unit] = Map([])
      for op in state.service_deployments {
        if release_fingerprint("public/\{op.deployment_id}/\{op.generation}") ==
          tag {
          for id in op.assignment_ids {
            ids[id] = ()
          }
        }
      }
      for service in state.serving {
        if release_fingerprint("binding/\{service.id}/\{service.generation}") ==
          tag {
          ids["service:" + service.id] = ()
        }
      }
      let rows = state.deployments.filter(row => {
        ids.contains(row.assignment_id) ||
        (
          !row.assignment_id.has_prefix("service:") &&
          release_fingerprint("assignment/" + row.assignment_id) == tag
        )
      })
      { ..state, deployments: rows, }
    }
    (Deployments, Incident(item)) => {
      let rows = state.deployments.filter(row => {
        (
          row.assignment_id == "service:" + item.id ||
          row.assignment_id == item.id
        ) &&
        state.serving.any(service => {
          service.id == item.id && service.generation == item.generation
        })
      })
      { ..state, deployments: rows, }
    }
    _ => state
  }
}

///|
/// Keep topology first in the node inventory. An explicit evidence handoff
/// brings the expanded record into view after the normal route scroll.
fn focus_node_evidence() -> @rabbita.Cmd {
  @render_cmd.custom_cmd(kind=AfterRender, _ => {
    @web.attempt(() => {
      let summary = @web.query(".node-focus[open] > summary")
      if @web.exists(summary) {
        @web.invoke(summary, "focus", [
          @web.obj({ "preventScroll": @web.value(true) }),
        ])
        @web.invoke(summary, "scrollIntoView", [
          @web.obj({ "block": @web.value("center") }),
        ])
      }
      summary
    })
    |> ignore
  })
}
