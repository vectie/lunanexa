///|
async test "pending platform assignments atomically exclude another deployment on the same node" {
  let root = @fs.tmpdir(prefix="platform-service-admission-")
  defer @fs.rmdir(root, recursive=true)
  let catalog = @deployment_store.FileDeploymentStore::open(
    root + "/deployments.json",
    "fixture-signing",
  )
  let template = machine_dedicated_template()
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://fixture.invalid/v1/responses",
    "",
    "v1",
    template.runtime.image_digest,
    template.artifact.digest,
  )
  let service = ApiService::new(
    @store.FileStore::open(root + "/state.json"),
    runtime,
    "operator",
    "inference",
    "node",
    "test",
  ).with_deployment_store(catalog)
  let assignment : @contracts.DesiredAssignment = {
    assignment_id: "first",
    deployment_id: "first",
    node_id: "node-a",
    artifact: template.artifact,
    runtime: template.runtime,
    resources: template.resources,
    devices: ["gpu"],
    network: template.network,
    health: template.health,
    data_policy: template.data_policy,
    generation: 1L,
    lease_expires_unix_ms: @async.now() + 60000L,
    controller_epoch: 1L,
    group: None,
    reservation: None,
    signature: "",
  }
  let owner : @deployment.ServiceOwner = {
    tenant_ref: "",
    organization_id: "",
    reservation_id: None,
  }
  service.register_assignment_service(assignment, owner)
  service.register_assignment_service(assignment, owner)
  assert_true(catalog.service("first").unwrap().exclusive)
  try
    service.register_assignment_service(
      { ..assignment, assignment_id: "second", deployment_id: "second", },
      owner,
    )
  catch {
    _ => ()
  } noraise {
    _ => fail("two pending platform deployments claimed the same GPU node")
  }
  assert_eq(catalog.services().length(), 1)
}

///|
async test "slow observations do not block admission or overwrite a newer lifecycle intent" {
  let root = @fs.tmpdir(prefix="service-observation-race-")
  defer @fs.rmdir(root, recursive=true)
  let catalog = @deployment_store.FileDeploymentStore::open(
    root + "/deployments.json",
    "fixture-signing",
  )
  let template = machine_dedicated_template()
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://fixture.invalid/v1/responses",
    "",
    "v1",
    template.runtime.image_digest,
    template.artifact.digest,
  )
  let entered = Ref(false)
  let release = Ref(false)
  let first = Ref(true)
  let service = ApiService::new(
      @store.FileStore::open(root + "/state.json"),
      runtime,
      "operator",
      "inference",
      "node",
      "test",
    )
    .with_deployment_store(catalog)
    .with_runtime_controls({
      "adapter": action => {
        if action == "status" && first.val {
          first.val = false
          entered.val = true
          while !release.val {
            @async.sleep(1)
          }
          "Stopped"
        } else if action == "start" {
          "Running"
        } else {
          "Stopped"
        }
      },
    })
  catalog.adopt_service({
    service_id: "model",
    model_alias: "model",
    artifact_digest: template.artifact.digest,
    owner: { tenant_ref: "", organization_id: "", reservation_id: None, },
    node_ids: ["node-a"],
    runtime_kind: ProcessGroup,
    binding_ref: "adapter",
    exclusive: true,
    generation: 1L,
    desired_running: false,
    observed: Stopped,
    updated_unix_ms: 1L,
  })
  @async.with_task_group(group => {
    group.spawn_bg(() => service.reconcile_model_services())
    @async.with_timeout(1000, () => {
      while !entered.val {
        @async.sleep(1)
      }
      let started = service.apply_model_service_action("model", "start")
      assert_eq(started.observed, Running)
    })
    release.val = true
  })
  assert_eq(catalog.service("model").unwrap().observed, Running)
}

///|
async test "a draining reservation keeps its published runtime observable until termination" {
  let root = @fs.tmpdir(prefix="service-reservation-drain-")
  defer @fs.rmdir(root, recursive=true)
  let catalog_path = root + "/deployments.json"
  let catalog = @deployment_store.FileDeploymentStore::open(
    catalog_path, "fixture-signing",
  )
  let durable = @store.FileStore::open(root + "/state.json")
  let scheduler = @scheduler.FileScheduler::open(root + "/scheduler.json", 4)
  let template = machine_dedicated_template()
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://fixture.invalid/v1/responses",
    "",
    "v1",
    template.runtime.image_digest,
    template.artifact.digest,
  )
  let base = ApiService::new(
    durable, runtime, "operator", "inference", "node", "test",
  ).with_deployment_store(catalog)
  let service = { ..base, scheduler: Some(scheduler), }
  let now = @async.now()
  let heartbeat = customer_machine_test_heartbeat(now)
  let reservation : @scheduler.NodeReservationRequest = {
    reservation_id: "reservation-a",
    idempotency_key: "reservation-a",
    tenant_ref: "tenant-a",
    organization_id: "org-a",
    authority_ref: "grant-a",
    lease_id: "lease-a",
    node_ids: [heartbeat.node_id],
    starts_unix_ms: now - 1000L,
    expires_unix_ms: now + 60000L,
    memory_mib_per_node: 10000,
    gpu_memory_mib_per_node: 8000,
    max_concurrency_per_node: 2,
  }
  ignore(scheduler.reserve_nodes(reservation, reservation.node_ids, now))
  let owner : @deployment.ServiceOwner = {
    tenant_ref: reservation.tenant_ref,
    organization_id: reservation.organization_id,
    reservation_id: Some(reservation.reservation_id),
  }
  let assignment : @contracts.DesiredAssignment = {
    assignment_id: "service-a",
    deployment_id: "workload-a",
    node_id: heartbeat.node_id,
    artifact: template.artifact,
    runtime: template.runtime,
    resources: template.resources,
    devices: ["gpu"],
    network: template.network,
    health: template.health,
    data_policy: template.data_policy,
    generation: 2L,
    lease_expires_unix_ms: reservation.expires_unix_ms,
    controller_epoch: 3L,
    group: None,
    reservation: Some({
      reservation_id: reservation.reservation_id,
      tenant_ref: reservation.tenant_ref,
    }),
    signature: "fixture",
  }
  service.register_assignment_service(assignment, owner)
  durable.put_assignment(assignment)
  let matching = {
    ..heartbeat,
    controller_epoch: assignment.controller_epoch,
    observed_generation: assignment.generation,
    running_deployments: [assignment.deployment_id],
    timestamp_unix_ms: @async.now(),
  }
  durable.put_heartbeat({
    ..matching,
    controller_epoch: assignment.controller_epoch - 1L,
  })
  service.reconcile_model_services()
  assert_eq(
    catalog.service(assignment.assignment_id).unwrap().observed,
    Unknown,
  )
  durable.put_heartbeat(matching)
  // If the first observation updates the record's timestamp, the same fresh
  // heartbeat still proves this assignment's generation on subsequent reads.
  @async.sleep(2)
  service.reconcile_model_services()
  service.reconcile_model_services()
  assert_eq(
    catalog.service(assignment.assignment_id).unwrap().observed,
    Running,
  )
  ignore(scheduler.begin_node_release(reservation.reservation_id, @async.now()))
  service.reconcile_model_services()
  assert_eq(
    catalog.service(assignment.assignment_id).unwrap().observed,
    Running,
  )
  try
    service.register_assignment_service(
      { ..assignment, assignment_id: "new-service", },
      owner,
    )
  catch {
    @deployment.DeploymentError::InvalidState(_) => ()
    error => raise error
  } noraise {
    _ => fail("a new service was admitted while its reservation was draining")
  }

  // A crash after persisting stop but before removing the assignment must not
  // restore the previous start intent or release the existing runtime claim.
  service.retire_assignment_service(assignment.assignment_id)
  let reopened = @deployment_store.FileDeploymentStore::open(
    catalog_path, "fixture-signing",
  )
  let service = service.with_deployment_store(reopened)
  service.reconcile_model_services()
  let stopping = reopened.service(assignment.assignment_id).unwrap()
  assert_false(stopping.desired_running)
  assert_true(stopping.holds_resources())

  assert_eq(service.stop_assignment(assignment.assignment_id).status, 202)
  service.reconcile_model_services()
  assert_true(
    reopened.service(assignment.assignment_id).unwrap().holds_resources(),
  )
  durable.put_heartbeat({
    ..matching,
    running_deployments: [],
    timestamp_unix_ms: @async.now(),
  })
  @async.sleep(2)
  service.reconcile_model_services()
  service.reconcile_model_services()
  let stopped = reopened.service(assignment.assignment_id).unwrap()
  assert_eq(stopped.observed, Stopped)
  assert_false(stopped.holds_resources())
  durable.put_heartbeat({
    ..matching,
    timestamp_unix_ms: @async.now() - 600000L,
  })
  service.reconcile_model_services()
  assert_eq(reopened.service(assignment.assignment_id), Some(stopped))
}
