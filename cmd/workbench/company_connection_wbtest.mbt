///|
extern "js" fn install_company_workbench_fetch(
  workspace : String,
  reply : String,
  status : Int32,
) -> (Bool) -> String =
  #| (workspace, reply, status) => {
  #|   const origin = "https://company-workbench.invalid";
  #|   const path = "/user/workbench/";
  #|   const location = Object.getOwnPropertyDescriptor(globalThis, "location");
  #|   const fetch = globalThis.fetch;
  #|   const calls = [];
  #|   let auth = 0;
  #|   Object.defineProperty(globalThis, "location", {
  #|     configurable: true, value: {origin, pathname: path, href: origin + path + "?organization=company%3Ab&trial=1"}
  #|   });
  #|   globalThis.fetch = async (url, options) => {
  #|     const target = new URL(url);
  #|     if (target.origin !== origin || options.credentials !== "same-origin" || options.redirect !== "error") {
  #|       throw new Error("unexpected browser scope");
  #|     }
  #|     calls.push(options.method + " " + target.pathname);
  #|     if (target.pathname === "/user/auth/session") {
  #|       auth++;
  #|       return {ok: true, status: 200, text: async () => JSON.stringify({
  #|         session_token: "lnxs_fixture_" + auth, csrf_token: "fixture", expires_unix_ms: String(Date.now() + 60000)
  #|       })};
  #|     }
  #|     if (options.headers.Authorization !== "Bearer lnxs_fixture_" + auth ||
  #|         options.headers["X-LunaNexa-Organization"] !== "company:b" ||
  #|         options.headers["X-LunaNexa-Subject"]) throw new Error("unexpected scope headers");
  #|     if (target.pathname === "/user/v1/portal/self/workbench") {
  #|       return {ok: true, status: 200, text: async () => workspace};
  #|     }
  #|     if (target.pathname === "/user/v1/portal/self/workbench/workloads") {
  #|       const data = JSON.parse(options.body);
  #|       if (data.key_id !== "key-b" || data.workload.model_selector !== "model.b" ||
  #|           data.workload.resource_ceiling.max_accelerator_memory_mib !== 1024 ||
  #|           data.workload.data_policy.classification !== "Confidential" || data.workload.stream !== false) throw new Error("unexpected workload");
  #|       return {ok: status < 300, status, text: async () => reply};
  #|     }
  #|     throw new Error("unexpected path");
  #|   };
  #|   return restore => {
  #|     if (restore) {
  #|       globalThis.fetch = fetch;
  #|       if (location) Object.defineProperty(globalThis, "location", location);
  #|       else delete globalThis.location;
  #|     }
  #|     return JSON.stringify(calls);
  #|   };
  #| }

///|
async test "company workbench uses the selected organization and key through first inference" {
  workbench_browser_fixture_mutex.acquire()
  defer workbench_browser_fixture_mutex.release()
  let (fixture, contract) = ready_connection_fixture(current_unix_ms())
  guard Json(contract) is Object(fields) else {
    fail("fixture projection is invalid")
  }
  fields["keys"] = [
    {
      "key_id": "key-b",
      "display_name": "Work key",
      "project_id": "project-b",
      "project_name": "Project B",
      "allowed_models": ["model.b"],
      "model_memory_mib": { "model.b": 1024 },
    },
  ]
  let result : @contracts.WorkloadResponse = {
    version: @contracts.contract_version,
    workload_id: "fixture-workload",
    state: Succeeded,
    output: Some(Json("model response")),
    error: None,
    usage: {
      input_units: 32,
      output_units: 8,
      accelerator_ms: 0L,
      queue_ms: 0L,
    },
    artifact_digest: "",
    runtime_version: "",
    execution_node_id: None,
    timing: {
      accepted_unix_ms: 1L,
      started_unix_ms: 2L,
      first_output_unix_ms: 3L,
      completed_unix_ms: 4L,
    },
    retryable: false,
    audit_receipt: "fixture-receipt",
  }
  let probe = install_company_workbench_fetch(
    Json(fields).stringify(),
    Json(result).stringify(),
    200,
  )
  defer ignore(probe(true))
  assert_eq(browser_company_organization(), Some("company:b"))
  let endpoint = configured_endpoint()
  assert_false(trial_session_mode(endpoint))
  let model = {
    ..fixture,
    endpoint,
    company: Some({
      organization_id: "company:b",
      keys: [],
      selected_key_id: "",
      require_key_selection: false,
    }),
    connecting: false,
    workbench: { ..fixture.workbench, restricted_models: true, },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (model, _) = update(model, Connect, emit)
  assert_false(@workbench_ui.can_send(model.workbench))
  let outcome = read_workspace_outcome(model)
  let (model, _) = update(model, Outcome(outcome), emit)
  assert_eq(model.selected_company_key().map(key => key.key_id), Some("key-b"))
  assert_eq(model.workbench.allowed_models, ["model.b"])
  assert_eq(model.workbench.model_selector, "model.b")
  assert_true(@workbench_ui.can_send(model.workbench))
  assert_true(
    update(model, Workbench(ModelChanged("foreign-model")), emit).0 == model,
  )
  let (model, _) = update(model, Workbench(SendRequest), emit)
  assert_true(model.workbench.loading)
  let response = send_workload_outcome(model)
  assert_true(response is RequestCompleted(_))
  let (model, _) = update(model, Outcome(response), emit)
  assert_eq(model.workbench.output_text, "model response")
  assert_eq(model.workbench.receipt, "fixture-receipt")
  let calls : Array[String] = @json.from_json(@json.parse(probe(false)))
  assert_eq(calls, [
    "GET /user/auth/session", "GET /user/v1/portal/self/workbench", "GET /user/auth/session",
    "POST /user/v1/portal/self/workbench/workloads",
  ])
  let cross_origin = read_workspace_outcome({
    ..model,
    endpoint: "https://other.invalid/user",
  })
  assert_true(cross_origin is PublicFailure(_, _, true))
  assert_eq(@json.parse(probe(false)), Json(calls))
}

///|
#warnings("-alert_unstable")
test "company workbench keeps Send disabled until an eligible key is chosen" {
  let (fixture, contract) = ready_connection_fixture(current_unix_ms())
  let model = {
    ..fixture,
    company: Some({
      organization_id: "company:b",
      keys: [],
      selected_key_id: "",
      require_key_selection: false,
    }),
    workbench: { ..fixture.workbench, restricted_models: true, },
  }
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (empty, _) = update(
    model,
    Outcome(CompanyWorkspaceLoaded(contract, [])),
    emit,
  )
  let html = app_view(empty, emit).render_to_string()
  assert_true(html.contains("Open MaaS"))
  assert_true(html.contains("organization=company%3Ab"))
  assert_false(html.contains("id=\"manual-model-selector\""))
  assert_false(html.contains("id=\"workspace-token\""))
  assert_false(@workbench_ui.can_send(empty.workbench))
  let keys : Array[CompanyKey] = [
    {
      key_id: "key-one",
      display_name: "First",
      project_id: "project-one",
      project_name: "Project One",
      allowed_models: ["model.one"],
      model_memory_mib: { "model.one": 1024 },
    },
    {
      key_id: "key-two",
      display_name: "Second",
      project_id: "project-two",
      project_name: "Project Two",
      allowed_models: ["model.two"],
      model_memory_mib: { "model.two": 2048 },
    },
  ]
  let (unselected, _) = update(
    model,
    Outcome(CompanyWorkspaceLoaded(contract, keys)),
    emit,
  )
  assert_false(@workbench_ui.can_send(unselected.workbench))
  assert_true(
    app_view(unselected, emit).render_to_string().contains("Select a key"),
  )
  let (chosen, _) = update(unselected, CompanyKeyChanged("key-two"), emit)
  assert_true(@workbench_ui.can_send(chosen.workbench))
  assert_eq(chosen.workbench.model_selector, "model.two")
  let (refreshed, _) = update(
    chosen,
    Outcome(CompanyWorkspaceLoaded(contract, [keys[0]])),
    emit,
  )
  assert_eq(refreshed.workbench.model_selector, "model.one")
  let (expired, _) = update(
    refreshed,
    Outcome(PublicFailure(PublicDetail("Unauthenticated", "", false), "", true)),
    emit,
  )
  let notice = app_view(expired, emit).render_to_string()
  assert_true(
    notice.contains(
      "Sign in to the enterprise portal, then refresh this workbench.",
    ),
  )
  assert_true(notice.contains("Open customer portal"))
  assert_true(notice.contains("target=\"_blank\""))
  assert_false(notice.contains("Unauthenticated:"))
  assert_false(@workbench_ui.can_send(expired.workbench))
}

///|
fn company_quota_fixture(
  alternate_key : Bool,
) -> (AppModel, @workspace.WorkspaceSelfContract, CompanyKey) {
  let (fixture, contract) = ready_connection_fixture(current_unix_ms())
  let selected : CompanyKey = {
    key_id: "key-b",
    display_name: "Work key",
    project_id: "project-b",
    project_name: "Project B",
    allowed_models: ["model.b"],
    model_memory_mib: { "model.b": 1024 },
  }
  let alternative : CompanyKey = {
    key_id: "key-alternative",
    display_name: "Backup",
    project_id: "project-alternative",
    project_name: "Other project",
    allowed_models: ["model.alternative"],
    model_memory_mib: { "model.alternative": 1024 },
  }
  let model = {
    ..fixture,
    endpoint: "https://company-workbench.invalid/user",
    company: Some({
      organization_id: "company:b",
      keys: if alternate_key {
        [selected, alternative]
      } else {
        [selected]
      },
      selected_key_id: "",
      require_key_selection: false,
    }),
    connecting: false,
    workbench: { ..fixture.workbench, restricted_models: true, },
  }
  (model.select_company_key(selected.key_id), contract, alternative)
}

///|
fn workbench_rejection(code : String) -> String {
  (
    {
      "error": { "code": code, "message": "Fixture error", "retryable": false },
    } : Json).stringify()
}

///|
#warnings("-alert_unstable")
async test "company workbench retires an exhausted key and keeps its lease and recovery in the same company" {
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  workbench_browser_fixture_mutex.acquire()
  defer workbench_browser_fixture_mutex.release()
  for alternate_key in [false, true] {
    let (model, contract, alternative) = company_quota_fixture(alternate_key)
    let probe = install_company_workbench_fetch(
      "",
      workbench_rejection("QuotaExceeded"),
      429,
    )
    defer ignore(probe(true))
    let (sending, _) = update(model, Workbench(SendRequest), emit)
    assert_true(sending.workbench.loading)
    let outcome = run_workload_command(sending)
    assert_true(
      outcome
      is ConnectionBoundOutcome(
        _,
        DraftBoundOutcome(_, CompanyKeyQuotaExhausted("company:b", "key-b")),
      ),
    )
    let (edited, _) = update(
      sending,
      Workbench(DraftChanged("a newer local draft")),
      emit,
    )
    let (exhausted, cmd) = update(edited, Outcome(outcome), emit)
    debug_inspect(cmd, content="[]")
    assert_eq(exhausted.workbench.lease, model.workbench.lease)
    assert_eq(exhausted.workbench.files, edited.workbench.files)
    assert_eq(exhausted.workbench.usage, model.workbench.usage)
    assert_true(exhausted.selected_company_key() is None)
    assert_eq(exhausted.workbench.allowed_models, [])
    assert_eq(exhausted.workbench.model_selector, "")
    assert_false(exhausted.workbench.loading)
    assert_false(@workbench_ui.can_send(exhausted.workbench))
    let recovery = app_view(exhausted, emit).render_to_string()
    if alternate_key {
      assert_true(recovery.contains("Select a key"))
      assert_true(recovery.contains("Backup · Other project"))
      assert_false(recovery.contains("Work key"))
      assert_false(recovery.contains("Open MaaS"))
      let (refreshing, _) = update(exhausted, Connect, emit)
      let (remaining, _) = update(
        refreshing,
        Outcome(CompanyWorkspaceLoaded(contract, [alternative])),
        emit,
      )
      assert_true(remaining.selected_company_key() is None)
      assert_eq(remaining.workbench.model_selector, "")
      assert_false(@workbench_ui.can_send(remaining.workbench))
      let (chosen, _) = update(
        remaining,
        CompanyKeyChanged(alternative.key_id),
        emit,
      )
      assert_true(chosen.selected_company_key() == Some(alternative))
      assert_eq(chosen.workbench.allowed_models, alternative.allowed_models)
      assert_true(@workbench_ui.can_send(chosen.workbench))
    } else {
      assert_true(recovery.contains("Open MaaS"))
      assert_true(
        recovery.contains("/user/?view=maas&amp;organization=company%3Ab"),
      )
    }
    let calls : Array[String] = @json.from_json(@json.parse(probe(false)))
    assert_eq(calls, [
      "GET /user/auth/session", "POST /user/v1/portal/self/workbench/workloads",
    ])
  }
}

///|
async test "company workbench ignores an exhausted-key response for another request, company or key" {
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (model, _, alternative) = company_quota_fixture(true)
  workbench_browser_fixture_mutex.acquire()
  defer workbench_browser_fixture_mutex.release()
  let probe = install_company_workbench_fetch(
    "",
    workbench_rejection("QuotaExceeded"),
    429,
  )
  defer ignore(probe(true))
  let (sending, _) = update(model, Workbench(SendRequest), emit)
  let response = run_workload_command(sending)
  let company = sending.company.unwrap()
  for
    other in [
      { ..sending, clock_generation: sending.clock_generation + 1L, },
      {
        ..sending,
        workbench: {
          ..sending.workbench,
          draft_import_generation: sending.workbench.draft_import_generation +
          1L,
        },
      },
      {
        ..sending,
        company: Some({ ..company, organization_id: "company:c", }),
      },
      {
        ..sending,
        company: Some({ ..company, selected_key_id: alternative.key_id, }),
      },
    ] {
    assert_true(update(other, Outcome(response), emit).0 == other)
  }
  assert_true(
    update(
      sending,
      Outcome(CompanyKeyQuotaExhausted("company:b", "key-b")),
      emit,
    ).0 ==
    sending,
  )
}

///|
async test "other company workbench refusals do not retire a usable key" {
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (model, _, _) = company_quota_fixture(false)
  workbench_browser_fixture_mutex.acquire()
  defer workbench_browser_fixture_mutex.release()
  for
    (status, code) in [
      (429, "WorkspaceRateExceeded"),
      (429, "WorkspaceConcurrencyExceeded"),
      (409, "QuotaExceeded"),
    ] {
    let probe = install_company_workbench_fetch(
      "",
      workbench_rejection(code),
      status,
    )
    defer ignore(probe(true))
    let (sending, _) = update(model, Workbench(SendRequest), emit)
    let outcome = run_workload_command(sending)
    let (settled, _) = update(sending, Outcome(outcome), emit)
    assert_true(settled.selected_company_key() == model.selected_company_key())
    assert_eq(settled.workbench.allowed_models, model.workbench.allowed_models)
    assert_true(settled.workbench.error_message.unwrap().contains(code))
    assert_true(@workbench_ui.can_send(settled.workbench))
  }
}
