///|
async test "model pool actions require operator authority and configured scope" {
  let directory = @fs.tmpdir(prefix="model-pool-api-")
  defer @fs.rmdir(directory, recursive=true)
  let store = @store.FileStore::open(directory + "/control.json")
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://runtime.invalid/v1/responses",
    "",
    "test",
    "sha256:" + "b".repeat(64),
    "sha256:" + "a".repeat(64),
  )
  let service = ApiService::new(
    store, runtime, "operator", "inference", "node", "test",
  )
  for
    action in [
      "adopt", "prepare", "switch", "activate", "rollback", "benchmark", "speculative",
      "tuning", "scope",
    ] {
    assert_eq(
      service.handle(Post, "/v1/model-pool:" + action, Map([]), "{}").status,
      401,
    )
    assert_eq(
      service.handle(
        Post,
        "/v1/model-pool:" + action,
        { "Authorization": "Bearer operator" },
        "{}",
      ).status,
      503,
    )
  }
  assert_true(store.assignments().is_empty())
}

///|
async test "scope UI action drains routing before pause and retries without interrupting a stream" {
  let directory = @fs.tmpdir(prefix="model-pool-scope-api-")
  defer @fs.rmdir(directory, recursive=true)
  let targets : Array[@model_pool.Target] = [
    for i in 0..<4 => {
      {
        deployment: "model-\{i}",
        node_id: "node-\{i}",
        kube_node: "node-\{i}",
        cache_root: "/cache",
      }
    }
  ]
  let writes : Array[String] = []
  let stopped : Set[String] = Set(["node-0"])
  let last_replica_replaced = Ref(false)
  let transport : @model_pool.Transport = (verb, path, _) => {
    let target = targets
      .iter()
      .find_first(t => path.has_suffix("/" + t.deployment))
      .unwrap()
    if verb == "PATCH" {
      writes.push(target.node_id)
      stopped.insert(target.node_id)
      return (200, {})
    }
    (
      200,
      {
        "metadata": {
          "name": target.deployment,
          "uid": if target.node_id == "node-3" && last_replica_replaced.val {
            "replacement"
          } else {
            target.node_id
          },
          "resourceVersion": "1",
        },
        "spec": {
          "replicas": if stopped.contains(target.node_id) {
            0
          } else {
            1
          },
          "template": {
            "spec": {
              "nodeSelector": { "kubernetes.io/hostname": target.kube_node },
            },
          },
        },
      },
    )
  }
  let pool = @model_pool.Pool::open(
    transport,
    "models",
    targets,
    directory + "/pool.json",
  )
  pool.adopt()
  let store = @store.FileStore::open(directory + "/control.json")
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://runtime.invalid/v1/responses",
    "",
    "test",
    "sha256:" + "b".repeat(64),
    "sha256:" + "a".repeat(64),
  )
  let service = ApiService::new(
    store, runtime, "operator", "inference", "node", "test",
  ).with_event_text_pool(
    {
      model_alias: "test",
      served_model: "test",
      runtime_version: "v1",
      image_digest: "sha256:" + "b".repeat(64),
      artifact_digest: "sha256:" + "a".repeat(64),
      replicas: [
        for i in 0..<4 => {
          { node_id: "node-\{i}", origin: "http://127.0.0.1:\{9000 + i}", }
        }
      ],
    },
    "credential",
  )
  let service = { ..service, model_pool: Some(pool), }
  let deployments = @deployment_store.FileDeploymentStore::open(
    directory + "/deployments.json",
    "fixture-authority",
  )
  let service = service.with_deployment_store(deployments)
  for target in targets {
    deployments.adopt_service({
      service_id: target.deployment,
      model_alias: "test",
      artifact_digest: "sha256:" + "a".repeat(64),
      owner: { tenant_ref: "", organization_id: "", reservation_id: None, },
      node_ids: [target.node_id],
      runtime_kind: Kubernetes,
      binding_ref: target.deployment,
      exclusive: true,
      generation: 1L,
      desired_running: target.node_id != "node-0",
      observed: if ["node-0", "node-2"].contains(target.node_id) {
        Stopped
      } else {
        Running
      },
      updated_unix_ms: @async.now(),
    })
  }
  let before = deployments.services()
  let apply = async fn(body : Json) {
    service.handle(
      Post,
      "/v1/model-pool:scope",
      { "Authorization": "Bearer operator" },
      body.stringify(),
    )
  }
  let invalid : Json = {
    "node_ids": ["node-0", "node-1"],
    "names": { "node-0": "" },
  }
  assert_eq(apply(invalid).status, 409)
  assert_true(pool.selected_targets() == targets)
  assert_eq(deployments.services(), before)
  assert_true(writes.is_empty())
  assert_eq(
    service.event_trial_router.reserve("live", ["node-2"], 0),
    Some("node-2"),
  )
  let body : Json = {
    "node_ids": ["node-0", "node-1"],
    "names": { "node-0": "176", "node-1": "177" },
  }
  let first = apply(body)
  assert_eq(first.status, 409)
  assert_true(first.body.contains("不会中断回答"))
  assert_true(writes.is_empty())
  assert_eq(deployments.services(), before)
  assert_eq(service.active_event_routes().map(r => r.node_id), [
    "node-0", "node-1",
  ])
  service.event_trial_router.release("live")
  last_replica_replaced.val = true
  assert_eq(apply(body).status, 409)
  assert_true(writes.is_empty())
  assert_eq(deployments.services(), before)
  last_replica_replaced.val = false
  let retry = apply(body)
  assert_eq(retry.status, 200)
  assert_eq(writes, ["node-2", "node-3"])
  assert_true(retry.body.contains("177"))
  for binding in ["model-0", "model-1"] {
    assert_eq(
      deployments.service(binding),
      before.iter().find_first(s => s.service_id == binding),
    )
  }
  let stopped_request = deployments.service("model-2").unwrap()
  assert_false(stopped_request.desired_running)
  assert_true(
    stopped_request.observed == Unknown && stopped_request.holds_resources(),
  )
  let after = deployments.services()
  assert_eq(apply(body).status, 200)
  assert_eq(deployments.services(), after)
  assert_eq(writes, ["node-2", "node-3"])
}

///|
fn pool_switch_fixture_spec(
  target : @model_pool.Target,
  stopped : Bool,
  args : Array[Json],
  mount : String,
  model : String,
) -> Json {
  let spec : Map[String, Json] = {
    "template": {
      "spec": {
        "nodeSelector": { "kubernetes.io/hostname": target.kube_node },
        "containers": [
          {
            "name": "vllm",
            "command": ["vllm"],
            "args": args,
            "volumeMounts": [
              { "name": "model", "mountPath": mount, "readOnly": true },
            ],
          },
        ],
        "volumes": [{ "name": "model", "hostPath": { "path": model } }],
      },
    },
  }
  // Omission exercises the Kubernetes default of one replica on rollback.
  if stopped {
    spec["replicas"] = 0
  }
  Json(spec)
}

///|
async test "pool switch validates all replicas before claims and rollback restores saved scale" {
  let directory = @fs.tmpdir(prefix="model-pool-lifecycle-api-")
  defer @fs.rmdir(directory, recursive=true)
  let targets : Array[@model_pool.Target] = [
    for i in 0..<4 => {
      {
        deployment: "model-\{i}",
        node_id: "node-\{i}",
        kube_node: "node-\{i}",
        cache_root: "/cache",
      }
    }
  ]
  let specs : Map[String, Json] = Map([])
  for i, target in targets {
    specs[target.node_id] = pool_switch_fixture_spec(
      target,
      i == 0,
      ["serve", "/models/old"],
      "/models/old",
      "/cache/old",
    )
  }
  let original = specs.copy()
  let writes : Array[String] = []
  let reject_last = Ref(false)
  let invalid_last = Ref(false)
  let versions : Map[String, Int32] = Map([])
  let transport : @model_pool.Transport = (verb, path, body) => {
    let target = targets
      .iter()
      .find_first(target => path.has_suffix("/" + target.deployment))
      .unwrap()
    let node = target.node_id
    let revision = versions.get_or_default(node, 1)
    if verb == "PATCH" {
      writes.push(node)
      let version_test : Json = {
        "op": "test",
        "path": "/metadata/resourceVersion",
        "value": revision.to_string(),
      }
      guard body is Some(Array(patch)) && patch[1] == version_test else {
        fail("expected patch against latest resource version")
      }
      if node == "node-1" && reject_last.val {
        return (409, {})
      }
      specs[node] = match patch {
        [_, _, { "path": "/spec", "value": saved, .. }] => saved
        [
          _,
          _,
          { "value": Array(args), .. },
          { "value": String(mount), .. },
          { "value": String(model), .. },
          ..,
        ] => pool_switch_fixture_spec(target, false, args, mount, model)
        _ => fail("expected switch or rollback patch")
      }
      versions[node] = revision + 1
      return (200, {})
    }
    let spec : Json = if node == "node-1" && invalid_last.val {
      {
        "template": {
          "spec": {
            "nodeSelector": { "kubernetes.io/hostname": target.kube_node },
          },
        },
      }
    } else {
      specs[node]
    }
    (
      200,
      {
        "metadata": {
          "name": target.deployment,
          "uid": node,
          "resourceVersion": revision.to_string(),
        },
        "spec": spec,
      },
    )
  }
  let artifact_digest = "sha256:" + "a".repeat(64)
  let pool = @model_pool.Pool::open(
    transport,
    "models",
    targets,
    directory + "/pool.json",
    profiles=[
      {
        artifact_digests: [artifact_digest],
        architecture: "nvidia-sm120",
        arguments: [],
        speculative: None,
      },
    ],
  )
  pool.adopt()
  pool.select_nodes(["node-0", "node-1"], {})
  let store = @store.FileStore::open(directory + "/control.json")
  let ledger_path = directory + "/deployments.json"
  let ledger = @deployment_store.FileDeploymentStore::open(
    ledger_path, "signing",
  )
  for target in pool.selected_targets() {
    let running = target.node_id == "node-1"
    ledger.adopt_service({
      service_id: target.deployment,
      model_alias: "test",
      artifact_digest,
      owner: { tenant_ref: "", organization_id: "", reservation_id: None, },
      node_ids: [target.node_id],
      runtime_kind: Kubernetes,
      binding_ref: target.deployment,
      exclusive: true,
      generation: 1L,
      desired_running: running,
      observed: if running {
        Running
      } else {
        Stopped
      },
      updated_unix_ms: @async.now(),
    })
  }
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://runtime.invalid/v1/responses",
    "",
    "test",
    "sha256:" + "b".repeat(64),
    artifact_digest,
  )
  let core = ApiService::new(
    store, runtime, "operator", "inference", "node", "test",
  )
  let service = {
    ..core.with_deployment_store(ledger),
    model_pool: Some(pool),
  }
  let act = async fn(action : String) {
    service.handle(
      Post,
      "/v1/model-pool:" + action,
      { "Authorization": "Bearer operator" },
      "{}",
    )
  }
  let before = ledger.services()
  assert_eq(act("switch").status, 409)
  pool.select({
    model_id: "test",
    version: "v1",
    model_alias: "test",
    served_model: "test",
    artifact: {
      digest: artifact_digest,
      uri: "modelstore://test/model",
      size_bytes: 1L,
      signature_ref: "test",
    },
  })
  assert_eq(act("switch").status, 409)
  for target in pool.selected_targets() {
    let heartbeat = customer_machine_test_heartbeat(@async.now())
    store.put_heartbeat({
      ..heartbeat,
      node_id: target.node_id,
      inventory: {
        ..heartbeat.inventory,
        node_id: target.node_id,
        labels: {
          "lunanexa.io/verified-artifact-digests": Json([artifact_digest]).stringify(),
        },
      },
    })
  }
  invalid_last.val = true
  let rejected = act("switch")
  assert_eq(rejected.status, 409)
  assert_true(
    rejected.body.contains("existing deployment shape"),
    msg=rejected.body,
  )
  assert_eq(ledger.services(), before)
  assert_true(writes.is_empty())
  invalid_last.val = false
  reject_last.val = true
  assert_eq(act("switch").status, 409)
  assert_eq(writes, ["node-0", "node-1"])
  let started = ledger.service("model-0").unwrap()
  assert_true(started.desired_running)
  assert_eq(pool.switched(), ["node-0"])
  reject_last.val = false
  versions["node-1"] = 3
  writes.clear()
  let switched = act("switch")
  assert_eq(switched.status, 200, msg=switched.body)
  assert_eq(writes, ["node-1"])
  assert_eq(ledger.service("model-0"), Some(started))

  writes.clear()
  reject_last.val = true
  assert_eq(act("rollback").status, 409)
  assert_eq(writes, ["node-0", "node-1"])
  assert_eq(specs["node-0"], original["node-0"])
  let reopened = @deployment_store.FileDeploymentStore::open(
    ledger_path, "signing",
  )
  let pending = reopened.service("model-0").unwrap()
  assert_false(pending.desired_running)
  assert_true(pending.observed == Unknown && pending.holds_resources())
  assert_true(reopened.service("model-1").unwrap().desired_running)
  writes.clear()
  reject_last.val = false
  let restored = act("rollback")
  assert_eq(restored.status, 200, msg=restored.body)
  assert_eq(writes, ["node-1"])
  assert_eq(specs["node-1"], original["node-1"])
  assert_eq(ledger.service("model-0"), Some(pending))
  assert_true(pool.selection() is None)
  ledger.observe_service("model-0", pending.generation, Stopped, @async.now())
  assert_false(ledger.service("model-0").unwrap().holds_resources())
}

///|
async test "pool tuning preserves scale and retries only replicas with unapplied arguments" {
  let directory = @fs.tmpdir(prefix="model-pool-tuning-api-")
  defer @fs.rmdir(directory, recursive=true)
  let targets : Array[@model_pool.Target] = [
    for i in 0..<4 => {
      {
        deployment: "tuning-model-\{i}",
        node_id: "node-\{i}",
        kube_node: "node-\{i}",
        cache_root: "/cache",
      }
    }
  ]
  let artifact_digest = "sha256:" + "a".repeat(64)
  let arguments : Map[String, Json] = Map([])
  let writes : Array[(String, Json)] = []
  let stopped = Ref(false)
  let reject_second_write = Ref(false)
  let transport : @model_pool.Transport = (verb, path, body) => {
    let target = targets
      .iter()
      .find_first(target => path.has_suffix("/" + target.deployment))
      .unwrap()
    if verb == "PATCH" {
      let patch = body.unwrap()
      writes.push((target.node_id, patch))
      if stopped.val {
        assert_true(
          patch
          is [
            { "op": "test", "path": "/metadata/uid", .. },
            { "op": "test", "path": "/metadata/resourceVersion", .. },
            {
              "op": "replace",
              "path": "/spec/template/spec/containers/0/args",
              ..
            },
          ],
        )
      }
      if target.node_id == "node-1" && reject_second_write.val {
        return (503, {})
      }
      guard patch is Array(operations) &&
        operations
        .iter()
        .find_first(op => {
          op is { "path": "/spec/template/spec/containers/0/args", .. }
        })
        is Some({ "value": updated, .. }) else {
        fail("expected an argument update")
      }
      arguments[target.node_id] = updated
      return (200, {})
    }
    let replicas = if stopped.val && target.node_id == "node-0" { 0 } else { 1 }
    (
      200,
      {
        "metadata": {
          "name": target.deployment,
          "uid": target.node_id,
          "resourceVersion": "1",
          "generation": 2,
        },
        "spec": {
          "replicas": replicas,
          "template": {
            "spec": {
              "nodeSelector": { "kubernetes.io/hostname": target.kube_node },
              "containers": [
                {
                  "name": "vllm",
                  "command": ["vllm"],
                  "args": arguments.get_or_default(target.node_id, []),
                  "image": "fixture-image",
                  "volumeMounts": [
                    {
                      "name": "model",
                      "mountPath": "/models/old",
                      "readOnly": true,
                    },
                  ],
                },
              ],
              "volumes": [
                { "name": "model", "hostPath": { "path": "/cache/old" } },
              ],
            },
          },
        },
        "status": { "observedGeneration": 1 },
      },
    )
  }
  let pool = @model_pool.Pool::open(
    transport,
    "models",
    targets,
    directory + "/pool.json",
    profiles=[
      {
        artifact_digests: [artifact_digest],
        architecture: "nvidia-sm120",
        arguments: ["--dtype", "half"],
        speculative: Some({ "method": "mtp" }),
      },
    ],
  )
  pool.adopt()
  pool.select_nodes(["node-0", "node-1"], {})
  pool.select({
    model_id: "tuning-model",
    version: "v1",
    model_alias: "tuning-model",
    served_model: "tuning-model",
    artifact: {
      digest: artifact_digest,
      uri: "modelstore://test/model",
      size_bytes: 1L,
      signature_ref: "test-signature",
    },
  })
  let store = @store.FileStore::open(directory + "/control.json")
  let deployments = @deployment_store.FileDeploymentStore::open(
    directory + "/deployments.json",
    "fixture-signing",
  )
  for target in pool.selected_targets() {
    let running = target.node_id == "node-1"
    deployments.adopt_service({
      service_id: target.deployment,
      model_alias: "tuning-model",
      artifact_digest,
      owner: { tenant_ref: "", organization_id: "", reservation_id: None, },
      node_ids: [target.node_id],
      runtime_kind: Kubernetes,
      binding_ref: target.deployment,
      exclusive: true,
      generation: 1L,
      desired_running: running,
      observed: if running {
        Partial
      } else {
        Stopped
      },
      updated_unix_ms: @async.now(),
    })
  }
  let before = deployments.services()
  let runtime = @runtimes.OpenAiTextRuntime::new(
    "https://fixture.invalid/v1/responses",
    "",
    "test",
    "sha256:" + "b".repeat(64),
    artifact_digest,
  )
  let service = ApiService::new(
    store, runtime, "operator", "inference", "node", "test",
  ).with_deployment_store(deployments)
  let service = { ..service, model_pool: Some(pool), }
  let save = async fn(body : String) {
    service.handle(
      Post,
      "/v1/model-pool:tuning",
      { "Authorization": "Bearer operator" },
      body,
    )
  }
  assert_eq(save("{}").status, 409)
  assert_eq(deployments.services(), before)
  let staged = { ..@model_pool.default_tuning(), prefix_caching: Some(true), }
  let response = save(staged.to_json().stringify())
  assert_eq(response.status, 200, msg=response.body)
  assert_true(writes.is_empty())
  assert_true(pool.tuning() == staged)
  for node in ["node-0", "node-1"] {
    pool.switch_replica(node)
  }
  writes.clear()
  stopped.val = true
  assert_false(pool.configuration("node-0").ready)
  assert_false(pool.configuration("node-1").ready)
  let routing = { ..staged, cache_aware_routing: true, }
  let response = save(routing.to_json().stringify())
  assert_eq(response.status, 200, msg=response.body)
  assert_true(writes.is_empty())
  assert_eq(deployments.services(), before)
  let tuning = {
    ..routing,
    chunked_prefill: Some(true),
    max_num_batched_tokens: 2048,
  }
  let body = tuning.to_json().stringify()
  assert_eq(save(body).status, 409)
  assert_true(pool.tuning() == routing)
  assert_true(writes.is_empty())
  for target in pool.selected_targets() {
    let heartbeat = customer_machine_test_heartbeat(@async.now())
    store.put_heartbeat({
      ..heartbeat,
      node_id: target.node_id,
      inventory: {
        ..heartbeat.inventory,
        node_id: target.node_id,
        labels: {
          "lunanexa.io/verified-artifact-digests": Json([artifact_digest]).stringify(),
        },
      },
    })
  }
  reject_second_write.val = true
  assert_eq(save(body).status, 409)
  assert_true(pool.tuning() == tuning)
  assert_eq(writes.map(write => write.0), ["node-0", "node-1"])
  writes.clear()
  reject_second_write.val = false
  let mtp = async fn(tokens : Int32) {
    let body : Json = { "speculative_tokens": tokens }
    service.handle(
      Post,
      "/v1/model-pool:speculative",
      { "Authorization": "Bearer operator" },
      body.stringify(),
    )
  }
  assert_eq(mtp(6).status, 409)
  assert_true(writes.is_empty())
  assert_eq(pool.speculative_tokens(), 0)
  let response = mtp(2)
  assert_eq(response.status, 200, msg=response.body)
  assert_eq(writes.map(write => write.0), ["node-0", "node-1"])
  assert_eq(pool.speculative_tokens(), 2)
  let first_args : Array[String] = @json.from_json(arguments["node-0"])
  let second_args : Array[String] = @json.from_json(arguments["node-1"])
  assert_true(first_args.contains("--speculative-config"))
  assert_true(second_args.contains("--speculative-config"))
  assert_true(first_args.contains("--max-num-batched-tokens"))
  assert_false(second_args.contains("--max-num-batched-tokens"))
  assert_eq(deployments.services(), before)
  writes.clear()
  let response = save(body)
  assert_eq(response.status, 200, msg=response.body)
  assert_eq(writes.map(write => write.0), ["node-1"])
  assert_true(
    writes[0].1
    is [
      { "op": "test", "path": "/metadata/uid", "value": "node-1", .. },
      { "op": "test", "path": "/metadata/resourceVersion", "value": "1", .. },
      { "op": "replace", "path": "/spec/template/spec/containers/0/args", .. },
    ],
  )
  assert_eq(arguments["node-0"], arguments["node-1"])
  assert_true(
    arguments["node-0"].stringify().contains("--max-num-batched-tokens"),
  )
  assert_eq(deployments.services(), before)
}
