///|
fn flux_assignment() -> @contracts.DesiredAssignment {
  let manifest = route_fixture()
  {
    assignment_id: "assignment-a",
    deployment_id: "deployment-a",
    node_id: manifest.node_id,
    artifact: {
      digest: manifest.request.candidate.model_artifact_digest,
      uri: "s3://models/fixture",
      size_bytes: 1L,
      signature_ref: "s3://models/fixture.sig",
    },
    runtime: manifest.request.candidate.runtime,
    resources: {
      accelerator_count: 1,
      accelerator_memory_mib: 100,
      cpu_millis: 100,
      memory_mib: 256,
    },
    devices: ["gpu-0"],
    network: {
      allow_controller: true,
      allow_artifact_store: true,
      allowed_egress: [],
    },
    health: {
      readiness_path: "/readyz",
      interval_ms: 1000,
      failure_threshold: 3,
      termination_grace_ms: 5000,
    },
    data_policy: promoted_request().data_policy,
    generation: 5L,
    controller_epoch: 2L,
    group: None,
    reservation: None,
    lease_expires_unix_ms: 60000L,
    signature: "verified-assignment-fixture",
  }
}

///|
test "signed route matches only the running current-epoch approved model and device" {
  let assignment = flux_assignment()
  let runtime = promoted_fixture()
  let selector = route_fixture().model_alias
  let beat : @contracts.NodeHeartbeat = {
    node_id: assignment.node_id,
    state: Active,
    observed_generation: assignment.generation,
    controller_epoch: assignment.controller_epoch,
    inventory: {
      node_id: assignment.node_id,
      agent_version: "agent-v1",
      os_release: "Linux",
      runtime_names: ["lunaflux"],
      accelerators: [
        {
          device_id: "gpu-0",
          architecture: "nvidia-sm120",
          memory_total_mib: 1000,
          memory_free_mib: 900,
          healthy: true,
        },
      ],
      labels: Map([]),
      taints: [],
    },
    running_deployments: [assignment.deployment_id],
    runtime_endpoints: None,
    timestamp_unix_ms: 10L,
    signature: "verified-beat-fixture",
  }
  assert_true(runtime.allows_managed_assignment(assignment, selector, beat, 2L))
  assert_true(runtime.allows_lunaflux_node(beat.node_id, "nvidia-sm120"))
  assert_false(runtime.allows_lunaflux_node("other", "nvidia-sm120"))
  assert_false(runtime.allows_lunaflux_node(beat.node_id, "other"))
  let unsigned = { ..assignment, signature: "", }
  let before = { ..beat, observed_generation: 0L, running_deployments: [], }
  assert_true(runtime.allows_lunaflux_placement(unsigned, before, 2L))
  assert_false(
    runtime.allows_managed_assignment(unsigned, selector, before, 2L),
  )
  assert_false(
    runtime.allows_lunaflux_placement(
      unsigned,
      { ..before, inventory: { ..before.inventory, runtime_names: [], }, },
      2L,
    ),
  )
  assert_false(
    runtime.allows_lunaflux_placement(
      { ..unsigned, node_id: "other", },
      before,
      2L,
    ),
  )
  assert_false(
    runtime.allows_managed_assignment(assignment, selector, beat, 3L),
  )
  for
    changed in [
      { ..assignment, node_id: "node-2", },
      { ..assignment, devices: ["gpu-2"], },
      {
        ..assignment,
        health: { ..assignment.health, readiness_path: "/health", },
      },
      { ..assignment, runtime: { ..assignment.runtime, version: "other", }, },
      {
        ..assignment,
        artifact: { ..assignment.artifact, digest: catalog_test_digest('e'), },
      },
      { ..assignment, deployment_id: "other", },
      { ..assignment, signature: "", },
    ] {
    assert_false(runtime.allows_managed_assignment(changed, selector, beat, 2L))
  }
  for
    changed in [
      { ..beat, state: Cordoned, },
      { ..beat, controller_epoch: 1L, },
      { ..beat, observed_generation: 4L, },
      { ..beat, running_deployments: [], },
      { ..beat, inventory: { ..beat.inventory, accelerators: [], }, },
    ] {
    assert_false(
      runtime.allows_managed_assignment(assignment, selector, changed, 2L),
    )
  }
}

///|
test "company assignment requires a matching signed HTTPS endpoint and rejects plain chat" {
  let route = route_fixture()
  let manifest = {
    ..route,
    request: {
      ..route.request,
      serving: {
        ..route.request.serving,
        listener_origin: "https://10.42.1.77:8443",
      },
    },
  }
  let policy = verifier_test_policy(manifest.rollout_digest())
  let key = verifier_test_secret()
  let verifier = LunaFluxPromotionVerifier::new(policy, key[:])
  defer verifier.close()
  let receipts = verifier_test_receipts(manifest.request, policy, key)
  let runtime = verifier.bind_route(manifest, receipts, "fixture-credential")
  let assignment = flux_assignment()
  let endpoint : @contracts.RuntimeEndpoint = {
    assignment_id: assignment.assignment_id,
    deployment_id: assignment.deployment_id,
    generation: assignment.generation,
    controller_epoch: assignment.controller_epoch,
    instance_id: "a".repeat(64),
    address: "10.42.1.77",
    port: 8443,
    artifact_digest: assignment.artifact.digest,
    image_digest: assignment.runtime.image_digest,
    observed_unix_ms: 900L,
  }
  assert_true(runtime.matches_lunaflux_endpoint(endpoint))
  assert_false(
    runtime.matches_lunaflux_endpoint({ ..endpoint, address: "10.42.1.78", }),
  )
  assert_false(runtime.matches_lunaflux_endpoint({ ..endpoint, port: 8080, }))
  let network : @contracts.RuntimeRoutePolicy = {
    network: "10.42.1.0",
    prefix_length: 24,
    port: 8443,
  }
  assert_true(network.allows(endpoint))
  assert_true(endpoint.matches(assignment, 1000L))
  try
    OpenAiTextRuntime::attested_chat(
      network,
      endpoint,
      assignment,
      manifest.model_alias,
      1000L,
    )
  catch {
    InvalidNodeRouting(_) => ()
    e => raise e
  } noraise {
    _ => fail("LunaFlux was downgraded to plaintext Chat Completions")
  }
}

///|
async test "promoted readiness checks both LunaFlux paths without disclosing bearer" {
  let admitted = promoted_fixture()
  let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  defer server.close()
  let route = {
    ..admitted.lunaflux_route.unwrap(),
    origin: "http://\{server.addr}",
  }
  let runtime = { ..admitted, lunaflux_route: Some(route), }
  let paths : Array[String] = []
  @async.with_task_group <| group => {
    group.spawn_bg(no_wait=true) <| () => {
      server.run_forever() <| ((req, _body, conn) => {
        assert_eq(req.headers.get("Authorization"), None)
        paths.push(req.path)
        conn.send_response(200, "OK")
        conn.write_string(
          if req.path == "/healthz" {
            "{\"status\":\"healthy\"}\n"
          } else if paths.length() == 2 {
            "{\"status\":\"ready\"}\n"
          } else {
            "{\"status\":\"ready\"}\nextra"
          },
        )
        conn.end_response()
      })
    }
    assert_eq(runtime.lunaflux_readiness(), Some(true))
    assert_eq(runtime.lunaflux_readiness(), Some(false))
    assert_eq(paths, ["/healthz", "/readyz", "/healthz", "/readyz"])
  }
}
