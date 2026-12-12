///|
fn route_fixture() -> LunaFluxRouteManifest {
  {
    schema_version: "lunanexa.lunaflux.node-route.v1",
    node_id: "node-1",
    model_alias: "deployment-alias",
    served_model: "tiny-bf16",
    request: promotion_verification_request(),
  }
}

///|
fn promoted_fixture() -> OpenAiTextRuntime raise {
  let manifest = route_fixture()
  let policy = verifier_test_policy(manifest.rollout_digest())
  let key = verifier_test_secret()
  let receipts = verifier_test_receipts(manifest.request, policy, key)
  let verifier = LunaFluxPromotionVerifier::new(policy, key[:])
  defer verifier.close()
  let wire_manifest : LunaFluxRouteManifest = @json.from_json(
    @json.parse(manifest.to_json().stringify()),
  )
  let wire_receipts : Array[LunaFluxSignedEvidenceApproval] = @json.from_json(
    @json.parse(ToJson::to_json(receipts).stringify()),
  )
  verifier.bind_route(wire_manifest, wire_receipts, "fixture-credential")
}

///|
test "deployment route checks every signed target dimension and resists mutation" {
  let manifest = route_fixture()
  let policy = verifier_test_policy(manifest.rollout_digest())
  let key = verifier_test_secret()
  let receipts = verifier_test_receipts(manifest.request, policy, key)
  let verifier = LunaFluxPromotionVerifier::new(policy, key[:])
  defer verifier.close()
  for
    changed in [
      { ..manifest, model_alias: "other-alias", },
      { ..manifest, node_id: "other-node", },
      { ..manifest, served_model: "other-model", },
      {
        ..manifest,
        request: {
          ..manifest.request,
          serving: {
            ..manifest.request.serving,
            listener_origin: "https://substitute.invalid:8443",
          },
        },
      },
    ] {
    try verifier.bind_route(changed, receipts, "fixture-credential") catch {
      InvalidNodeRouting(_) => ()
      e => raise e
    } noraise {
      _ => fail("accepted changed route")
    }
  }
  let runtime = verifier.bind_route(manifest, receipts, "fixture-credential")
  let spec = manifest.request.candidate.runtime
  assert_true(
    runtime.allows_managed_target(spec, manifest.model_alias, "nvidia-sm120"),
  )
  assert_false(
    runtime.allows_managed_target(spec, "other-model", "nvidia-sm120"),
  )
  assert_false(
    runtime.allows_managed_target(
      spec,
      manifest.model_alias,
      "other-architecture",
    ),
  )
  assert_true(runtime.uses_direct_node_routing())
  assert_true(runtime.has_node_endpoint("node-1"))
  assert_false(runtime.has_node_endpoint("node-2"))
  assert_eq(
    runtime.endpoint,
    "https://lunaflux.runtime.invalid:8443/v1/responses",
  )
  assert_eq(
    runtime.artifact_digest(),
    manifest.request.candidate.model_artifact_digest,
  )
  assert_eq(runtime.runtime_version(), spec.version)
  assert_eq(runtime.image_digest(), spec.image_digest)
  spec.architectures[0] = "changed"
  assert_false(
    runtime.allows_managed_target(spec, manifest.model_alias, "nvidia-sm120"),
  )
  try
    runtime.with_node_endpoints([
      { node_id: "node-1", endpoint: "https://other.invalid/v1/responses", },
    ])
  catch {
    InvalidNodeRouting(_) => ()
    e => raise e
  } noraise {
    _ => fail("replaced endpoint after verification")
  }
}

///|
test "protocol selection, invalid key, replay or unsigned input cannot promote a route" {
  let route = route_fixture()
  let spec = route.request.candidate.runtime
  let untrusted = OpenAiTextRuntime::new(
    "https://lunaflux.runtime.invalid:8443/v1/responses",
    "fixture-credential",
    spec.version,
    spec.image_digest,
    route.request.candidate.model_artifact_digest,
  ).with_lunaflux_streaming_responses()
  assert_false(
    untrusted.allows_managed_target(spec, route.model_alias, "nvidia-sm120"),
  )
  let policy = verifier_test_policy(route.rollout_digest())
  let verifier = LunaFluxPromotionVerifier::new(
    policy,
    verifier_test_secret()[:],
  )
  defer verifier.close()
  let invalid = verifier_test_receipts(
    route.request,
    policy,
    @utf8.encode("wrong-key"),
  )
  let other_policy = verifier_test_policy(catalog_test_digest('e'))
  let replay = verifier_test_receipts(
    route.request,
    other_policy,
    verifier_test_secret(),
  )
  for approvals in [invalid, replay, []] {
    try verifier.bind_route(route, approvals, "fixture-credential") catch {
      InvalidNodeRouting(_) => ()
      e => raise e
    } noraise {
      _ => fail("untrusted route was promoted")
    }
  }
}

///|
test "promoted listener validation rejects ambiguous authorities" {
  for
    host in [
      "host:443", "host\tname", "host\\path", "%40other", "..", "a..b", "-foo", "[bad]",
    ] {
    assert_false(valid_listener_origin("https://\{host}:8443", 8443))
  }
  assert_true(valid_listener_origin("https://[::1]:8443", 8443))
}

///|
fn promoted_request() -> @contracts.WorkloadEnvelope {
  {
    version: @contracts.contract_version,
    idempotency_key: "private-idempotency-key",
    workload_id: "private-workload",
    tenant_ref: "private-tenant",
    credential_scope: "private-scope",
    capability: TextGenerate,
    model_selector: "deployment-alias",
    payload: {
      "messages": [
        { "role": "user", "content": [{ "type": "text", "text": "你好" }] },
      ],
      "temperature": 0,
      "stop": ["end"],
      "seed": 42,
    },
    data_policy: {
      classification: Confidential,
      retention: Ephemeral,
      allow_cache: false,
      allow_training_reuse: false,
    },
    deadline_unix_ms: 120000L,
    priority: Interactive,
    latency_class: Realtime,
    resource_ceiling: {
      max_input_units: 100,
      max_output_units: 2,
      max_runtime_ms: 1000L,
      max_accelerator_memory_mib: 1000,
    },
    stream: false,
    output_format: "text",
    trace_token: "private-trace",
  }
}

///|
async test "signed route refuses missing node, alias substitution and wire changes before transport" {
  let runtime = promoted_fixture()
  let request = promoted_request()
  for
    (client, request, node) in [
      (runtime, request, ""),
      (runtime, request, "node-2"),
      (runtime, { ..request, model_selector: "other", }, "node-1"),
      (runtime.with_text_chat_completions(), request, "node-1"),
      (runtime.with_prefix_cache_isolation(), request, "node-1"),
      (runtime.with_served_model_name("other"), request, "node-1"),
    ] {
    try client.invoke_at(request, node) catch {
      InvalidNodeRouting(_) => ()
      e => raise e
    } noraise {
      _ => fail("unauthorized invocation")
    }
  }
}

///|
async test "authenticated Responses transport emits bounded fixed-length requests and retains final tail" {
  let admitted = promoted_fixture()
  let server = @http.Server(@socket.Addr::parse("127.0.0.1:0"))
  defer server.close()
  // White-box transport double for a signed TLS origin. There is no loopback
  // option on the production route constructor.
  let runtime = { ..admitted, endpoint: "http://\{server.addr}/v1/responses", }
  @async.with_task_group <| group => {
    group.spawn_bg(no_wait=true) <| () => {
      server.run_forever() <| ((req, body, conn) => {
        let bytes = body.read_all().binary()
        assert_eq(
          req.headers.get("Content-Length"),
          Some(bytes.length().to_string()),
        )
        assert_eq(req.headers.get("Transfer-Encoding"), None)
        assert_eq(
          req.headers.get("Authorization"),
          Some("Bearer fixture-credential"),
        )
        assert_eq(req.headers.get("Idempotency-Key"), None)
        assert_eq(req.headers.get("X-LunaNexa-Target-Node"), None)
        assert_eq(@json.parse(@utf8.decode(bytes)), {
          "input": "你好",
          "model": "tiny-bf16",
          "stream": true,
          "max_output_tokens": 2,
          "temperature": 0,
          "seed": 42,
          "stop": ["end"],
        })
        conn.send_response(200, "OK", extra_headers={
          "Content-Type": "text/event-stream",
        })
        conn.write_string(
          "data: {\"type\":\"response.created\",\"response\":{\"id\":\"resp_42\",\"object\":\"response\",\"model\":\"tiny-bf16\",\"status\":\"in_progress\"}}\n\n",
        )
        conn.write_string(
          "data: {\"type\":\"response.output_text.delta\",\"response_id\":\"resp_42\",\"output_index\":0,\"content_index\":0,\"delta\":\"你好\"}\n\n",
        )
        conn.write_string(
          "data: {\"type\":\"response.usage\",\"response_id\":\"resp_42\",\"usage\":{\"input_tokens\":3,\"cached_input_tokens\":1,\"output_tokens\":2,\"total_tokens\":5}}\n\n",
        )
        conn.write_string(
          "data: {\"type\":\"response.completed\",\"response\":{\"id\":\"resp_42\",\"object\":\"response\",\"model\":\"tiny-bf16\",\"status\":\"completed\",\"finish_reason\":\"stop\",\"output_text\":\"!\",\"usage\":{\"input_tokens\":3,\"cached_input_tokens\":1,\"output_tokens\":2,\"total_tokens\":5}}}\n\ndata: [DONE]\n\n",
        )
        conn.end_response()
      })
    }
    let chunks : Array[Json] = []
    let request = promoted_request()
    let cache_allowed = {
      ..request,
      data_policy: { ..request.data_policy, allow_cache: true, },
    }
    let result = runtime.invoke_stream_at(cache_allowed, "node-1", value => {
      chunks.push(value)
    })
    assert_eq(chunks, [{ "text_delta": "你好" }, { "text_delta": "!" }])
    assert_eq(result.output, {
      "output_text": "你好!",
      "finish_reason": "stop",
      "chunks": chunks,
      "cached_input_tokens": 1,
    })
    assert_eq(result.input_units, 3)
    assert_eq(result.output_units, 2)
    assert_eq(result.artifact_digest, runtime.artifact_digest())
    assert_eq(runtime.invoke_at(cache_allowed, "node-1"), result)
    try runtime.invoke_at(request, "node-1") catch {
      InvalidUpstreamResponse(_) => ()
      e => raise e
    } noraise {
      _ => fail("accepted cache reuse for a no-cache request")
    }
  }
}

///|
test "LunaFlux stream rejects uncorrelated, truncated, cancelled and over-budget events" {
  for
    line in [
      "data: [DONE]", "data: {\"type\":\"response.output_text.delta\",\"response_id\":\"resp_43\",\"output_index\":0,\"content_index\":0,\"delta\":\"bad\"}",
      "data: {\"type\":\"response.completed\",\"response\":{\"id\":\"resp_42\",\"model\":\"tiny-bf16\",\"status\":\"completed\",\"finish_reason\":\"cancelled\",\"output_text\":\"\",\"usage\":{\"input_tokens\":3,\"cached_input_tokens\":1,\"output_tokens\":2,\"total_tokens\":5}}}",
      "data: {\"type\":\"response.usage\",\"response_id\":\"resp_42\",\"usage\":{\"input_tokens\":3,\"cached_input_tokens\":4,\"output_tokens\":2,\"total_tokens\":5}}",
      "data: {\"type\":\"response.usage\",\"response_id\":\"resp_42\",\"usage\":{\"input_tokens\":3,\"cached_input_tokens\":1,\"output_tokens\":3,\"total_tokens\":6}}",
      "data: {\"type\":\"response.completed\",\"response\":{\"id\":\"resp_42\",\"model\":\"wrong\",\"status\":\"completed\",\"finish_reason\":\"stop\",\"output_text\":\"\",\"usage\":{\"input_tokens\":3,\"cached_input_tokens\":1,\"output_tokens\":2,\"total_tokens\":5}}}",
    ] {
    let state = LunaFluxStream::new("tiny-bf16", 2)
    ignore(
      state.consume(
        b"data: {\"type\":\"response.created\",\"response\":{\"id\":\"resp_42\",\"model\":\"tiny-bf16\",\"status\":\"in_progress\"}}",
      ),
    )
    try state.consume(@utf8.encode(line)) catch {
      InvalidUpstreamResponse(_) | UpstreamFailed(_) => ()
      e => raise e
    } noraise {
      _ => fail("invalid event accepted")
    }
  }
}
