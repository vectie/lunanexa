///|
async test "fixed company candidate stages on the selected node and cannot switch before inference" {
  exercise_company_placement(false)
}

///|
async test "paired company recipe publishes, reconciles and retires both ranks together" {
  exercise_company_placement(true)
}

///|
async fn exercise_company_placement(paired : Bool) -> Unit {
  let root = @fs.tmpdir(prefix="company-model-rollout-")
  defer @fs.rmdir(root, recursive=true)
  let deployments_path = root + "/deployments.json"
  let deployments = @deployment_store.FileDeploymentStore::open(
    deployments_path, "fixture",
  )
  let base = machine_dedicated_template()
  let template = {
    ..base,
    runtime: { ..base.runtime, supports_multi_node: paired, },
  }
  ignore(deployments.register_template(template))
  let registry = machine_dedicated_registry(root + "/registry.json", template)
  let state = @store.FileStore::open(root + "/state.json")
  let portal = @portal_store.FilePortalStore::open(root + "/portal.json")
  state.fence_controller(1L)
  let now = @async.now()
  for
    (subject, organization_id, roles) in [
      (
        "company-admin",
        "org-a",
        [@portal.EnterpriseRole::OrganizationAdministrator],
      ),
      ("company-member", "org-a", [Developer]),
      ("other-admin", "org-b", [OrganizationAdministrator]),
    ] {
    ignore(
      portal.put_membership({
        membership_id: subject,
        subject_ref: subject,
        tenant_ref: "tenant-a",
        organization_id,
        roles,
        active: true,
        created_unix_ms: now,
      }),
    )
  }
  let heartbeat = customer_machine_test_heartbeat(now)
  state.put_heartbeat({
    ..heartbeat,
    observed_generation: 8L,
    inventory: {
      ..heartbeat.inventory,
      runtime_names: [template.runtime.name],
      accelerators: [
        {
          device_id: "gpu",
          architecture: template.architecture,
          memory_total_mib: 8192,
          memory_free_mib: 8192,
          healthy: true,
        },
      ],
      labels: { "lunanexa.data-classes": "Internal" },
    },
  })
  let old : @deployment.ModelServiceInstance = {
    service_id: "company-text",
    model_alias: "text.previous",
    artifact_digest: template.artifact.digest,
    owner: {
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      reservation_id: None,
    },
    node_ids: [heartbeat.node_id, "customer-node-b"],
    runtime_kind: ProcessGroup,
    binding_ref: "previous",
    exclusive: true,
    generation: 1L,
    desired_running: false,
    observed: Stopped,
    updated_unix_ms: now,
  }
  deployments.adopt_service(old)
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://fixture.invalid/v1/responses",
    "",
    "v1",
    template.runtime.image_digest,
    template.artifact.digest,
  )
  let service = ApiService::with_registry(
      state, registry, runtime, "operator", "inference", "node", "test",
    )
    .with_deployment_store(
      deployments,
      available_secret_refs=template.secret_refs,
    )
    .with_portal_store(portal)
    .with_company_text_runtime_route({
      network: "10.42.0.0",
      prefix_length: 16,
      port: 8080,
    })
  let path = "/v1/portal/self/model-services/company-text/rollout"
  let operator : Map[String, String] = { "Authorization": "Bearer operator" }
  let company_headers = (subject : String) => {
    "Authorization": "Bearer inference",
    "X-LunaNexa-Subject": subject,
  }
  let admin = company_headers("company-admin")
  let template_ref : @deployment.TemplateRef = {
    template_id: template.template_id,
    version: template.version,
  }
  let payload : Json = {
    "node_id": Json(heartbeat.node_id),
    "template": Json(template_ref),
  }
  let outside : Json = {
    "node_id": "another-company-node",
    "template": Json(template_ref),
  }
  assert_eq(
    service.handle(Post, path + ":prepare", Map([]), payload.stringify()).status,
    401,
  )
  assert_eq(
    service.handle(
      Post,
      "/v1/model-services/company-text/rollout:prepare",
      operator,
      payload.stringify(),
    ).status,
    403,
  )
  assert_eq(
    service.handle(
      Post,
      path + ":prepare",
      company_headers("company-member"),
      payload.stringify(),
    ).status,
    403,
  )
  assert_eq(
    service.handle(
      Post,
      path + ":prepare",
      company_headers("other-admin"),
      payload.stringify(),
    ).status,
    404,
  )
  assert_eq(
    service.handle(Post, path + ":prepare", admin, outside.stringify()).status,
    409,
  )
  assert_eq(
    service.handle(Get, path, company_headers("company-member"), "").status,
    403,
  )
  assert_eq(
    service.handle(Get, path, company_headers("other-admin"), "").status,
    404,
  )
  let preview = service.handle(Get, path, admin, "")
  assert_eq(preview.status, 200)
  if paired {
    let first = state.heartbeats()[0]
    let beat = (id : String, peer : String, address : String, free : Int32) => {
      let labels = first.inventory.labels.copy()
      labels[@contracts.cx7_peer_label] = peer
      labels[@contracts.cx7_address_label] = address
      {
        ..first,
        node_id: id,
        inventory: {
          ..first.inventory,
          node_id: id,
          labels,
          accelerators: [
            { ..first.inventory.accelerators[0], memory_free_mib: free, },
          ],
        },
      }
    }
    let a = first.node_id
    let b = "customer-node-b"
    let pair : Json = {
      "node_id": a,
      "peer_node_id": b,
      "template": Json(template_ref),
    }
    let prepare = () => {
      service.handle(Post, path + ":prepare", admin, pair.stringify())
    }
    state.put_heartbeat(beat(a, b, "198.18.0.1", 8192))
    assert_eq(prepare().status, 409)
    for
      worker in [
        beat(b, "another", "198.18.0.2", 8192),
        beat(b, a, "198.18.0.1", 8192),
        beat(b, a, "198.18.0.2", 1),
      ] {
      state.put_heartbeat(worker)
      assert_eq(prepare().status, 409)
      assert_true(state.assignments().is_empty())
      assert_true(deployments.company_model_rollout(old.service_id) is None)
    }
    let worker = beat(b, a, "198.18.0.2", 8192)
    state.put_heartbeat(worker)
    assert_eq(
      service.handle(Post, path + ":prepare", admin, payload.stringify()).status,
      409,
    )
    let options = service.handle(Get, path, admin, "")
    assert_true(
      options.body.contains("peer_node_id") &&
      options.body.contains("Available"),
      msg=options.body,
    )
    let times = []
    for _ in 0..<25 {
      let start = @async.now()
      assert_eq(service.handle(Get, path, admin, "").status, 200)
      times.push(@async.now() - start)
    }
    println(
      "Company preview P95 (25 local reads, two nodes, no customer history): \{timing_p95(times)} ms",
    )
    let response = prepare()
    assert_eq(response.status, 200, msg=response.body)
    assert_eq(prepare().status, 200)
    let candidate = deployments.company_model_rollout(old.service_id).unwrap().candidate.unwrap()
    assert_eq(state.assignments().length(), 2)
    let ids = candidate.assignment_ids()
    assert_eq(ids.length(), 2)
    for index, id in ids {
      let item = state.assignment(id).unwrap()
      assert_eq(item.group.unwrap().rank, index)
      assert_eq(item.node_id, old.node_ids[index])
      assert_eq(deployments.service(id).unwrap().owner, old.owner)
      assert_true(item.signature != "")
      assert_eq(service.stop_assignment(id).status, 403)
    }
    state.put_heartbeat({ ..worker, observed_generation: 15L, })
    service.reconcile_company_model_assignment(old, candidate, false)
    for id in ids {
      assert_eq(state.assignment(id).unwrap().generation, 16L)
    }
    let command = (
      { "candidate_ref": company_candidate_ref(old.service_id, candidate) } :
      Json).stringify()
    assert_eq(
      service.handle(Post, path + ":promote", admin, command).status,
      409,
    )
    let loaded = @deployment_store.FileDeploymentStore::open(
      deployments_path, "fixture",
    )
    assert_eq(
      loaded.company_model_rollout(old.service_id).unwrap().candidate,
      Some(candidate),
    )
    assert_eq(
      service.handle(Post, path + ":discard", admin, command).status,
      200,
    )
    assert_true(state.assignments().is_empty())
    for id in ids {
      assert_false(deployments.service(id).unwrap().desired_running)
    }
    assert_eq(deployments.service(old.service_id), Some(old))
    return
  }
  assert_true(preview.body.contains("\"Available\""))
  assert_true(preview.body.contains("\"Offline\""))
  assert_false(preview.body.contains(template.artifact.uri))
  assert_true(state.assignments().is_empty())
  assert_true(deployments.company_model_rollout(old.service_id) is None)
  let evidence = service.planning_evidence(now)
  let node = management_node(state.heartbeats()[0], now, 60000L)
  let empty = { ..node, memory_free_mib: 0, }
  assert_eq(
    company_fit(template, evidence, node, node.memory_free_mib, false),
    "Incompatible",
  )
  let template = deployments.template(template_ref).unwrap()
  assert_eq(
    company_fit(template, evidence, empty, node.memory_free_mib, true),
    "Interrupt",
  )
  assert_eq(
    company_fit(template, evidence, empty, node.memory_free_mib, false),
    "Memory",
  )
  assert_eq(
    company_fit(
      {
        ..template,
        runtime: { ..template.runtime, supports_multi_node: true, },
      },
      evidence,
      node,
      node.memory_free_mib,
      false,
    ),
    "PairRequired",
  )
  let prepared = service.handle(
    Post,
    path + ":prepare",
    admin,
    payload.stringify(),
  )
  inspect(prepared.status, content="200")
  let staged = deployments.company_model_rollout(old.service_id).unwrap()
  let candidate = staged.candidate.unwrap()
  guard @json.parse(prepared.body)
    is {
      "candidate": Object(_) as projected_candidate,
      "candidate_state": "Starting",
      ..
    } else {
    fail("expected a candidate object in the rollout response")
  }
  guard projected_candidate is { "candidate_ref": String(reference), .. } else {
    fail("missing candidate reference")
  }
  let command = ({ "candidate_ref": reference } : Json).stringify()
  assert_eq(reference, company_candidate_ref(old.service_id, candidate))
  for
    field in [
      "artifact_digest", "assignment_id", "verified_instance_id", "binding_ref",
      "signature",
    ] {
    assert_false(prepared.body.contains(field))
  }
  assert_eq(service.handle(Get, path, admin, "").body, prepared.body)
  assert_eq(
    service.handle(
      Post,
      path + ":discard",
      admin,
      "{\"candidate_ref\":\"stale\"}",
    ).status,
    409,
  )
  assert_eq(staged.active, None)
  assert_eq(candidate.node_id, heartbeat.node_id)
  assert_eq(
    deployments.service(candidate.assignment_id).unwrap().owner,
    old.owner,
  )
  assert_true(
    state.assignment(candidate.assignment_id).unwrap().signature != "",
  )
  assert_eq(state.assignment(candidate.assignment_id).unwrap().generation, 9L)
  assert_eq(
    service.handle(Post, path + ":prepare", admin, payload.stringify()).status,
    200,
  )
  assert_eq(state.assignments().length(), 1)
  let observed = state.heartbeats()[0]
  state.put_heartbeat({ ..observed, observed_generation: 11L, })
  service.reconcile_company_model_assignment(old, candidate, false)
  assert_eq(state.assignment(candidate.assignment_id).unwrap().generation, 12L)
  assert_eq(deployments.company_model_rollout(old.service_id), Some(staged))
  assert_eq(service.handle(Post, path + ":verify", admin, command).status, 409)
  assert_eq(service.handle(Post, path + ":promote", admin, command).status, 409)
  let recovered = @deployment_store.FileDeploymentStore::open(
    deployments_path, "fixture",
  )
  assert_eq(recovered.company_model_rollout(old.service_id), Some(staged))
  let recovered_service = { ..service, deployment_store: Some(recovered), }
  let discarded = recovered_service.handle(
    Post,
    path + ":discard",
    admin,
    command,
  )
  assert_eq(discarded.status, 200)
  assert_true(
    @json.parse(discarded.body)
    is { "candidate": Null, "candidate_state": "Empty", .. },
  )
  assert_eq(state.assignments(), [])
  assert_eq(recovered.service(old.service_id), Some(old))
  assert_true(recovered_service.node_has_service_allocation(heartbeat.node_id))
  assert_true(recovered_service.node_has_service_allocation("customer-node-b"))
  assert_false(Json(staged).stringify().contains("restore_requested_unix_ms"))

  // Reuse the signed candidate as the current serving fixture. First report
  // that it still occupies the machine, then confirm that it actually exited.
  let runtime_state = Ref("Stopped")
  let started = Ref(0)
  let restore = recovered_service
    .with_external_text_route(
      old.model_alias,
      old.owner.tenant_ref,
      heartbeat.node_id,
      "http://127.0.0.1:1",
      old.model_alias,
      "v1",
      template.runtime.image_digest,
      old.artifact_digest,
    )
    .with_runtime_controls({
      "previous": action => {
        if action == "start" {
          started.val += 1
          runtime_state.val = "Running"
        }
        runtime_state.val
      },
    })
  let before_active = recovered.company_model_rollout(old.service_id).unwrap()
  recovered.save_company_model_rollout(Some(before_active), {
    ..before_active,
    active: Some(candidate),
  })
  let revision = company_release(candidate.assignment_id)
  let request = (
    { "expected_model": candidate.model_alias, "expected_revision": revision } :
    Json).stringify()
  let reviewed = restore.model_service_portal_view(old, true)
  assert_true(
    reviewed is { "restore_revision": String(seen), .. } && seen == revision,
  )
  let current = recovered.company_model_rollout(old.service_id).unwrap()
  let changed = {
    ..current,
    active: Some({ ..candidate, assignment_id: "replacement-same-name", }),
  }
  recovered.save_company_model_rollout(Some(current), changed)
  let remaining = state.assignments()
  assert_eq(restore.handle(Post, path + ":restore", admin, request).status, 409)
  assert_eq(recovered.company_model_rollout(old.service_id), Some(changed))
  assert_eq(state.assignments(), remaining)
  assert_eq(recovered.service(old.service_id), Some(old))
  recovered.save_company_model_rollout(Some(changed), current)
  let unversioned = ({ "expected_model": candidate.model_alias } : Json).stringify()
  assert_eq(
    restore.handle(Post, path + ":restore", admin, unversioned).status,
    409,
  )
  assert_eq(
    restore.handle(
      Post,
      path + ":restore",
      company_headers("company-member"),
      request,
    ).status,
    403,
  )
  assert_eq(
    restore.handle(
      Post,
      path + ":restore",
      company_headers("other-admin"),
      request,
    ).status,
    404,
  )
  assert_eq(
    restore.handle(
      Post,
      path + ":restore",
      admin,
      ({ "expected_model": "outdated", "expected_revision": revision } : Json).stringify(),
    ).status,
    409,
  )
  assert_eq(restore.handle(Post, path + ":restore", admin, request).status, 202)
  assert_eq(restore.handle(Post, path + ":restore", admin, request).status, 202)
  let restarted = @deployment_store.FileDeploymentStore::open(
    deployments_path, "fixture",
  )
  let restore = { ..restore, deployment_store: Some(restarted), }
  let observed = state.heartbeats()[0]
  let workload = restarted.service(candidate.assignment_id).unwrap().model_alias
  state.put_heartbeat({
    ..observed,
    running_deployments: [workload],
    timestamp_unix_ms: @async.now(),
  })
  restore.reconcile_model_services()
  assert_eq(started.val, 0)
  state.put_heartbeat({
    ..observed,
    running_deployments: [],
    timestamp_unix_ms: @async.now(),
  })
  restore.reconcile_model_services()
  assert_eq(started.val, 1)
  assert_eq(restarted.service(old.service_id).unwrap().node_ids, old.node_ids)
  assert_eq(
    restarted.company_model_rollout(old.service_id).unwrap().restore_requested_unix_ms,
    None,
  )
  restore.reconcile_model_services()
  assert_eq(started.val, 1)
  let persisted = @deployment_store.FileDeploymentStore::open(
    deployments_path, "fixture",
  )
  let switched = persisted.company_model_rollout(old.service_id).unwrap().cutover.unwrap()
  assert_eq(switched.previous_model, candidate.model_alias)
  assert_eq(switched.model, old.model_alias)
  assert_eq(
    switched.revision,
    binding_release(persisted.service(old.service_id).unwrap()),
  )
}
