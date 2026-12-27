///|
async test "workspace drain waits for old pods and rejects incomplete listings" {
  let calls = Ref(0)
  let mode = Ref(0)
  let host : WorkspaceHost = {
    require_exclusive: false,
    observation_token: "",
    config: host_config(),
    locks: {},
    kubernetes_override: Some((_, path, _) => {
      assert_true(
        path.contains(
          "/pods?labelSelector=lunanexa.io%2Fworkspace%3Dwebide-test",
        ),
      )
      calls.val += 1
      if mode.val == 2 {
        (200, { "items": [], "metadata": { "continue": "more" } })
      } else if calls.val == 1 {
        if mode.val == 0 {
          (
            200,
            {
              "items": [
                { "metadata": { "deletionTimestamp": "2026-09-15T00:00:00Z" } },
              ],
            },
          )
        } else {
          (200, { "items": [{ "metadata": { "name": "live" } }] })
        }
      } else {
        (200, { "items": [] })
      }
    }),
  }
  host.wait_for_workspace_pods("webide-test", terminating_only=true)
  assert_eq(calls.val, 2)
  calls.val = 0
  mode.val = 1
  host.wait_for_workspace_pods("webide-test", terminating_only=true)
  assert_eq(calls.val, 1)
  calls.val = 0
  host.wait_for_workspace_pods("webide-test", terminating_only=false)
  assert_eq(calls.val, 2)
  mode.val = 2
  try host.wait_for_workspace_pods("webide-test", terminating_only=true) catch {
    HostError::WorkspaceUnavailable => ()
    _ => fail("unexpected pod list failure")
  } noraise {
    _ => fail("partial pod list accepted")
  }
}

///|
async test "gateway restart reads desired replica state instead of assuming old pods are active" {
  let value : Ref[Json] = Ref({ "items": [] })
  let host : WorkspaceHost = {
    require_exclusive: false,
    observation_token: "",
    config: host_config(),
    locks: {},
    kubernetes_override: Some((_, path, _) => {
      assert_true(path.contains("/deployments?labelSelector="))
      (200, value.val)
    }),
  }
  assert_false(host.workspace_scaled_down("webide-test"))
  value.val = {
    "items": [
      { "metadata": { "name": "webide-test" }, "spec": { "replicas": 0 } },
    ],
  }
  assert_true(host.workspace_scaled_down("webide-test"))
  value.val = {
    "items": [
      { "metadata": { "name": "webide-test" }, "spec": { "replicas": 1 } },
    ],
  }
  assert_false(host.workspace_scaled_down("webide-test"))
  value.val = {
    "items": [{ "metadata": { "name": "other" }, "spec": { "replicas": 0 } }],
  }
  try host.workspace_scaled_down("webide-test") catch {
    HostError::WorkspaceUnavailable => ()
    _ => fail("unexpected deployment state error")
  } noraise {
    _ => fail("unrelated deployment accepted")
  }
}

///|
test "finished workspace pods do not delay a relaunch, live writers still block" {
  for phase in ["Failed", "Succeeded"] {
    let pod : Json = {
      "status": { "phase": phase },
      "metadata": { "deletionTimestamp": "now" },
    }
    assert_false(pod_blocks_launch(pod, terminating_only=false))
    assert_false(pod_blocks_launch(pod, terminating_only=true))
  }
  for phase in ["Running", "Pending", "Unknown"] {
    let pod : Json = { "status": { "phase": phase } }
    assert_true(pod_blocks_launch(pod, terminating_only=false))
    assert_false(pod_blocks_launch(pod, terminating_only=true))
  }
}

///|
test "an observed empty Recreate deployment can be requeued without touching its template or scale" {
  let make = (desired, observed, status : Json) => {
    let result : Json = {
      "metadata": {
        "annotations": { "lunanexa.io/workspace-id": "id" },
        "resourceVersion": "120",
        "generation": 9,
      },
      "spec": { "strategy": { "type": "Recreate" }, "replicas": Json(desired) },
      "status": status,
    }
    if status is Object(fields) {
      fields["observedGeneration"] = Json(observed)
    }
    result
  }
  let empty = make(1, 9, {})
  guard empty_recreate_patch(empty, "id")
    is Some(
      [
        {
          "op": "test",
          "path": "/metadata/resourceVersion",
          "value": "120",
          ..
        },
        {
          "op": "add",
          "path": "/metadata/annotations/lunanexa.io~1reconcile-at",
          "value": "120",
          ..
        },
      ],
    ) else {
    fail("expected a conditional metadata-only reconcile")
  }
  assert_true(empty_recreate_patch(empty, "other") is None)
  assert_true(empty_recreate_patch(make(1, 8, {}), "id") is None)
  assert_true(empty_recreate_patch(make(0, 9, {}), "id") is None)
  assert_true(empty_recreate_patch(make(1, 9, { "replicas": 1 }), "id") is None)
}
