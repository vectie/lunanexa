///|
fn quick_deployment_fixture() -> (
  AppModel,
  @deployment.ModelServiceIntent,
  @deployment.DeploymentOperation,
) {
  let base = deferred_read_test_model(Catalog)
  let fixture = @ui.demo_state()
  let example = fixture.service_deployments[0]
  let state = {
    ..base.console,
    catalog_templates: fixture.catalog_templates,
    quick_template: catalog_template_key(fixture.catalog_templates[0]),
    quick_deployment_id: "service-fixture",
  }
  let model = {
    ..base,
    console: state,
    console_read_groups: Map([(DeploymentReads, ReadReady)]),
  }
  let intent = quick_deployment_intent(state, 1L).unwrap()
  let operation : @deployment.DeploymentOperation = {
    ..example,
    operation_id: "operation:service-fixture:1",
    deployment_id: intent.deployment_id,
    state: Blocked,
    plan: {
      ..example.plan,
      intent,
      executable: false,
      findings: [
        {
          code: NoCompatibleNode,
          severity: Blocking,
          message: "no eligible machine",
        },
      ],
    },
  }
  (model, intent, operation)
}

///|
extern "js" fn fake_quick_deployment_fetch(
  post_status : Int32,
  post_body : String,
  get_status : Int32,
  get_body : String,
  stall_post : Bool,
) -> (Bool) -> String =
  #| (postStatus, postBody, getStatus, getBody, stallPost) => {
  #|   const original = globalThis.fetch;
  #|   const originalTimer = globalThis.setTimeout;
  #|   if (stallPost) globalThis.setTimeout = (callback, delay) => originalTimer(callback, delay === 15000 ? 0 : delay);
  #|   const requests = [];
  #|   globalThis.fetch = async (url, options) => {
  #|     const target = new URL(url);
  #|     if (target.origin !== "https://quick-deployment.fixture.invalid") return original(url, options);
  #|     if (!options.signal) throw new Error("missing request deadline");
  #|     requests.push({ path: target.pathname, method: options.method, body: options.body ? JSON.parse(options.body) : null });
  #|     const [status, body] = options.method === "POST" ? [postStatus, postBody] : [getStatus, getBody];
  #|     if (!status) throw new Error("dropped response");
  #|     const text = stallPost && options.method === "POST"
  #|       ? () => new Promise((_, reject) => options.signal.addEventListener("abort", () => reject(new Error("body timed out")), {once: true}))
  #|       : async () => body;
  #|     return { ok: status >= 200 && status < 300, status, text };
  #|   };
  #|   return restore => {
  #|     if (restore) {
  #|       globalThis.fetch = original;
  #|       globalThis.setTimeout = originalTimer;
  #|     }
  #|     return JSON.stringify(requests);
  #|   };
  #| }

///|
async test "quick deployments match the complete typed receipt and only read after an uncertain write" {
  notification_fetch_mutex.acquire()
  defer notification_fetch_mutex.release()
  let (base, intent, blocked) = quick_deployment_fixture()
  assert_eq(intent.lease_duration_ms, 86400000L)
  let longer = { ..base.console, quick_lease_days: 30, }
  assert_eq(
    quick_deployment_intent(longer, 1L).unwrap().lease_duration_ms,
    2592000000L,
  )
  let model = { ..base, endpoint: "https://quick-deployment.fixture.invalid", }
  let accepted = {
    ..blocked,
    state: Reconciling,
    plan: { ..blocked.plan, executable: true, findings: [], },
  }
  let other = {
    ..accepted,
    plan: {
      ..accepted.plan,
      intent: { ..intent, lease_duration_ms: intent.lease_duration_ms + 1L, },
    },
  }
  let wrong_id = { ..accepted, deployment_id: "another-deployment", }
  let cases = [
    (
      true,
      202,
      Json(blocked).stringify(),
      503,
      "",
      DeploymentObserved(blocked),
      1,
    ),
    (
      true,
      202,
      Json(accepted).stringify(),
      503,
      "",
      DeploymentObserved(accepted),
      1,
    ),
    (
      true,
      0,
      "",
      200,
      Json(accepted).stringify(),
      DeploymentObserved(accepted),
      2,
    ),
    (
      true,
      202,
      Json(other).stringify(),
      200,
      Json(wrong_id).stringify(),
      DeploymentUnverified,
      2,
    ),
    (true, 409, "{}", 200, Json(other).stringify(), DeploymentNameInUse, 2),
    (true, 400, "{}", 200, "", DeploymentRejected(access_denied=false), 1),
    (true, 403, "{}", 200, "", DeploymentRejected(access_denied=true), 1),
    (true, 422, "{}", 200, "", DeploymentRejected(access_denied=false), 1),
    (
      true,
      401,
      "",
      200,
      Json(accepted).stringify(),
      DeploymentSessionExpired,
      1,
    ),
    (false, 202, "", 401, "", DeploymentSessionExpired, 1),
    (false, 202, "", 404, "", DeploymentNotFound, 1),
    (
      false,
      202,
      "",
      200,
      Json(blocked).stringify(),
      DeploymentObserved(blocked),
      1,
    ),
  ]
  for
    (submit, post_status, post_body, get_status, get_body, expected, count) in cases {
    let captured = fake_quick_deployment_fetch(
      post_status, post_body, get_status, get_body, false,
    )
    defer ignore(captured(true))
    match (check_quick_deployment(model, intent, submit~), expected) {
      (DeploymentObserved(actual), DeploymentObserved(expected)) =>
        assert_eq(actual, expected)
      (
        DeploymentRejected(access_denied=actual),
        DeploymentRejected(access_denied=expected),
      ) => assert_eq(actual, expected)
      (DeploymentNotFound, DeploymentNotFound)
      | (DeploymentNameInUse, DeploymentNameInUse)
      | (DeploymentUnverified, DeploymentUnverified)
      | (DeploymentSessionExpired, DeploymentSessionExpired) => ()
      _ => fail("unexpected deployment result")
    }
    guard @json.parse(captured(false)) is Array(requests) else {
      fail("missing request evidence")
    }
    assert_eq(requests.length(), count)
    if submit {
      assert_eq(requests[0], {
        "path": SERVICE_DEPLOYMENTS_PATH,
        "method": "POST",
        "body": Json(intent),
      })
    }
    if !submit || count == 2 {
      assert_eq(requests[count - 1], {
        "path": SERVICE_DEPLOYMENTS_PATH + "/" + intent.deployment_id,
        "method": "GET",
        "body": null,
      })
    }
  }
  let stalled = fake_quick_deployment_fetch(
    401,
    "",
    200,
    Json(accepted).stringify(),
    true,
  )
  defer ignore(stalled(true))
  assert_true(
    check_quick_deployment(model, intent, submit=true)
    is DeploymentSessionExpired,
  )
  assert_true(@json.parse(stalled(false)) is [{ "method": "POST", .. }])
}

///|
test "quick deployment recovery keeps the reviewed form and blocks name reuse after a recorded failure" {
  let (model, intent, blocked) = quick_deployment_fixture()
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let submit = Console(SubmitQuickDeployment)
  let (checking, _) = update_live(model, submit, emit)
  guard checking.console.quick_deployment_check
    is QuickDeploymentChecking(sent, id) else {
    fail("expected active deployment")
  }
  assert_eq(sent, intent)
  assert_true(update_live(checking, submit, emit).0 == checking)
  assert_true(
    update_live(checking, Console(QuickDeploymentIdChanged("another")), emit).0 ==
    checking,
  )
  let (unverified, _) = update_live(
    checking,
    Outcome(QuickDeploymentChecked(id, model.credential, DeploymentUnverified)),
    emit,
  )
  assert_true(
    unverified.console.quick_deployment_check ==
    QuickDeploymentUnconfirmed(intent),
  )
  assert_true(update_live(unverified, submit, emit).0 == unverified)
  let (retry, _) = update_live(
    unverified,
    Console(RetryQuickDeploymentRead),
    emit,
  )
  guard retry.console.quick_deployment_check
    is QuickDeploymentChecking(seen, retry_id) else {
    fail("read-only retry did not start")
  }
  assert_eq(seen, intent)
  assert_true(
    update_live(
      retry,
      Outcome(
        QuickDeploymentChecked(
          id,
          model.credential,
          DeploymentObserved(blocked),
        ),
      ),
      emit,
    ).0 ==
    retry,
  )
  assert_true(
    update_live(
      retry,
      Outcome(
        QuickDeploymentChecked(
          retry_id,
          "old-session",
          DeploymentSessionExpired,
        ),
      ),
      emit,
    ).0 ==
    retry,
  )
  let (observed, _) = update_live(
    retry,
    Outcome(
      QuickDeploymentChecked(
        retry_id,
        model.credential,
        DeploymentObserved(blocked),
      ),
    ),
    emit,
  )
  assert_eq(observed.console.service_deployments, [blocked])
  assert_eq(observed.console.success_message, None)
  assert_true(
    observed.console_read_groups.get(DeploymentReads) is Some(ReadReady),
  )
  assert_false(@ui.quick_deployment_can_submit(observed.console))
  let (empty, _) = update_live(
    observed,
    Console(QuickDeploymentIdChanged("")),
    emit,
  )
  assert_false(@ui.quick_deployment_can_submit(empty.console))
  let (new_name, _) = update_live(
    empty,
    Console(QuickDeploymentIdChanged("replacement")),
    emit,
  )
  assert_true(@ui.quick_deployment_can_submit(new_name.console))
  let (missing, _) = update_live(
    retry,
    Outcome(
      QuickDeploymentChecked(retry_id, model.credential, DeploymentNotFound),
    ),
    emit,
  )
  assert_eq(missing.console.quick_deployment_id, intent.deployment_id)
  assert_true(@ui.quick_deployment_can_submit(missing.console))
}

///|
test "a deferred catalog read begun before the deployment cannot erase a verified receipt" {
  let (model, _, operation) = quick_deployment_fixture()
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (checking, _) = update_live(model, Console(SubmitQuickDeployment), emit)
  guard checking.console.quick_deployment_check
    is QuickDeploymentChecking(_, id) else {
    fail("expected active deployment")
  }
  let (away, _) = update_live(checking, Console(Navigate(Policies)), emit)
  let (stale, _) = begin_deferred_read(away, DeploymentReads, emit)
  let stale_id = pending_read_id(stale, DeploymentReads)
  let (observed, _) = update_live(
    stale,
    Outcome(
      QuickDeploymentChecked(
        id,
        model.credential,
        DeploymentObserved(operation),
      ),
    ),
    emit,
  )
  assert_false(observed.console_read_groups.contains(DeploymentReads))
  let (returned, _) = update_live(observed, Console(Navigate(Catalog)), emit)
  let late = Outcome(
    DeferredReadLoaded(
      model.console.locale,
      DeploymentReads,
      stale_id,
      GroupDeployment({
        model_pool: None,
        deployments: [],
        service_deployments: [],
      }),
    ),
  )
  assert_true(update_live(returned, late, emit).0 == returned)
  assert_eq(returned.console.service_deployments, [operation])
}
