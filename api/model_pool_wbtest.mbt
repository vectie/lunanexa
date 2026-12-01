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
  let transport : @model_pool.Transport = (verb, path, _) => {
    let target = targets
      .iter()
      .find_first(t => path.has_suffix("/" + t.deployment))
      .unwrap()
    if verb == "PATCH" {
      writes.push(target.node_id)
      return (200, {})
    }
    (
      200,
      {
        "metadata": {
          "name": target.deployment,
          "uid": target.node_id,
          "resourceVersion": "1",
        },
        "spec": {
          "replicas": 1,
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
      desired_running: true,
      observed: Running,
      updated_unix_ms: @async.now(),
    })
  }
  assert_eq(
    service.event_trial_router.reserve("live", ["node-2"], 0),
    Some("node-2"),
  )
  let body : Json = {
    "node_ids": ["node-0", "node-1"],
    "names": { "node-0": "176", "node-1": "177" },
  }
  let first = service.handle(
    Post,
    "/v1/model-pool:scope",
    { "Authorization": "Bearer operator" },
    body.stringify(),
  )
  assert_eq(first.status, 409)
  assert_true(first.body.contains("不会中断回答"))
  assert_true(writes.is_empty())
  assert_eq(service.active_event_routes().map(r => r.node_id), [
    "node-0", "node-1",
  ])
  service.event_trial_router.release("live")
  let retry = service.handle(
    Post,
    "/v1/model-pool:scope",
    { "Authorization": "Bearer operator" },
    body.stringify(),
  )
  assert_eq(retry.status, 200)
  assert_eq(writes, ["node-2", "node-3"])
  assert_true(retry.body.contains("177"))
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
