///|
async test "both portals report only accepted runtime progress and settle on matching evidence" {
  let root = @fs.tmpdir(prefix="model-service-progress-")
  defer @fs.rmdir(root, recursive=true)
  let deployments = @deployment_store.FileDeploymentStore::open(
    root + "/deployments.json",
    "progress-fixture-signing-secret",
  )
  let portal = @portal_store.FilePortalStore::open(root + "/portal.json")
  ignore(
    portal.put_membership({
      membership_id: "company-admin",
      subject_ref: "company-admin",
      tenant_ref: "tenant",
      organization_id: "company",
      roles: [OrganizationAdministrator],
      active: true,
      created_unix_ms: @async.now(),
    }),
  )
  let instance : @deployment.ModelServiceInstance = {
    service_id: "progress-service",
    model_alias: "fixture.text",
    artifact_digest: "sha256:" + "a".repeat(64),
    owner: {
      tenant_ref: "tenant",
      organization_id: "company",
      reservation_id: None,
    },
    node_ids: ["node-a"],
    runtime_kind: ProcessGroup,
    binding_ref: "fixture-runtime",
    exclusive: true,
    generation: 1L,
    desired_running: false,
    observed: Partial,
    updated_unix_ms: @async.now(),
  }
  deployments.adopt_service(instance)
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://fixture.invalid/v1/responses",
    "",
    "v1",
    "sha256:" + "b".repeat(64),
    instance.artifact_digest,
  )
  let observed = Ref("Partial")
  let action_state = Ref("Partial")
  let calls : Array[String] = []
  let service = ApiService::new(
      @store.FileStore::open(root + "/api.json"),
      runtime,
      "fixture-operator",
      "fixture-inference",
      "node",
      "test",
    )
    .with_deployment_store(deployments)
    .with_portal_store(portal)
    .with_runtime_controls({
      "fixture-runtime": action => {
        if action != "status" {
          calls.push(action)
          observed.val = action_state.val
        }
        observed.val
      },
    })
  let operator = { "Authorization": "Bearer fixture-operator" }
  let admin = {
    "Authorization": "Bearer fixture-inference",
    "X-LunaNexa-Subject": "company-admin",
  }
  let operations = "/v1/model-services"
  let customer = "/v1/portal/self/model-services"
  let id = instance.service_id
  let read = async fn(customer_view : Bool) {
    let reply = if customer_view {
      service.handle(Get, customer, admin, "")
    } else {
      service.handle(Get, operations, operator, "")
    }
    assert_eq(reply.status, 200, msg=reply.body)
    guard @json.parse(reply.body) is [Object(fields)] else {
      fail("expected the fixture service")
    }
    fields
  }
  assert_eq(read(true).get("transition"), None)
  assert_eq(read(false).get("transition"), None)
  let start = service.handle(Post, customer + "/" + id + ":start", admin, "{}")
  assert_eq(start.status, 200, msg=start.body)
  guard @json.parse(start.body) is { "transition": event, "ready": false, .. } &&
    event is { "kind": "Starting", "deadline_unix_ms": String(_), .. } else {
    fail("accepted startup must be visible before readiness")
  }
  assert_eq(read(true).get("transition"), Some(event))
  assert_eq(read(false).get("transition"), Some(event))
  let repeated = service.handle(
    Post,
    customer + "/" + id + ":start",
    admin,
    "{}",
  )
  assert_eq(repeated.status, 200, msg=repeated.body)
  assert_eq(calls, ["start"])
  assert_eq(deployments.service(id).unwrap().generation, 2L)
  assert_eq(read(true).get("transition"), Some(event))

  let tracked = service.model_service_transitions[id]
  service.model_service_transitions[id] = {
    ..tracked,
    progress: { ..tracked.progress, deadline_unix_ms: 1L, },
  }
  assert_true(
    read(true).get("transition") is Some({ "deadline_unix_ms": "1", .. }),
  )
  // The runtime state ledger remains readable without a process-local receipt.
  let reopened = { ..service, model_service_transitions: Map([]), }
  let no_receipt = reopened.handle(Get, operations, operator, "")
  assert_eq(no_receipt.status, 200)
  assert_false(no_receipt.body.contains("transition"))

  let stop = service.handle(Post, customer + "/" + id + ":stop", admin, "{}")
  assert_eq(stop.status, 200, msg=stop.body)
  assert_true(read(true).get("transition") is Some({ "kind": "Stopping", .. }))
  assert_eq(service.model_service_transition(instance, true), None)
  assert_true(read(false).get("transition") is Some({ "kind": "Stopping", .. }))
  assert_eq(calls, ["start", "stop"])
  observed.val = "Stopped"
  service.reconcile_model_services()
  assert_true(service.model_service_transitions.is_empty())
  assert_eq(read(true).get("transition"), None)
  assert_eq(deployments.service(id).unwrap().observed, Stopped)

  action_state.val = "Unknown"
  let rejected = service.handle(
    Post,
    customer + "/" + id + ":start",
    admin,
    "{}",
  )
  assert_eq(rejected.status, 409, msg=rejected.body)
  assert_eq(read(false).get("transition"), None)
  assert_eq(deployments.service(id).unwrap().observed, Unknown)

  action_state.val = "Partial"
  let retry = service.handle(Post, customer + "/" + id + ":start", admin, "{}")
  assert_eq(retry.status, 200, msg=retry.body)
  assert_true(read(true).get("transition") is Some({ "kind": "Starting", .. }))
  observed.val = "Stopped"
  service.reconcile_model_services()
  assert_eq(read(true).get("transition"), None)
  let retry_after_stop = service.handle(
    Post,
    customer + "/" + id + ":start",
    admin,
    "{}",
  )
  assert_eq(retry_after_stop.status, 200)
  assert_true(read(true).get("transition") is Some({ "kind": "Starting", .. }))
  observed.val = "Running"
  service.reconcile_model_services()
  assert_true(service.model_service_transitions.is_empty())
  assert_eq(read(true).get("ready"), Some(Json(true)))
  observed.val = "Partial"
  service.reconcile_model_services()
  assert_eq(read(false).get("transition"), None)
}
