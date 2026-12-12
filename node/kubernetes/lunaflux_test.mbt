///|
test "LunaFlux node probe uses the fixed HTTPS readiness path and verified runtime port" {
  let base = runtime_assignment()
  let assignment = {
    ..base,
    runtime: { ..base.runtime, name: "lunaflux", capabilities: [TextGenerate], },
    health: { ..base.health, readiness_path: "/readyz", },
  }
  let resources = @kubernetes.render_runtime(
    runtime_settings(),
    assignment,
    "/var/lib/lunanexa/models/model",
    assignment.artifact.digest,
    5L,
    1000L,
  )
  assert_true(
    resources.pod
    is {
      "spec": {
        "containers": [
          {
            "readinessProbe": {
              "httpGet": {
                "path": "/readyz",
                "scheme": "HTTPS",
                "port": 8080,
                ..
              },
              ..
            },
            ..
          },
        ],
        ..
      },
      ..
    },
  )
  for
    changed in [
      { ..assignment, health: base.health, },
      {
        ..assignment,
        runtime: { ..assignment.runtime, supports_batching: true, },
      },
      {
        ..assignment,
        runtime: { ..assignment.runtime, supports_multi_node: true, },
      },
      {
        ..assignment,
        runtime: { ..assignment.runtime, capabilities: [VideoGenerate], },
      },
    ] {
    let attempt = Some(
      @kubernetes.render_runtime(
        runtime_settings(),
        changed,
        "/var/lib/lunanexa/models/model",
        changed.artifact.digest,
        5L,
        1000L,
      ),
    ) catch {
      _ => None
    }
    assert_true(attempt is None)
  }
}
