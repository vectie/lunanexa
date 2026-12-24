///|
test "GPU leader reports memory, stale samples remain unknown, and no clients is distinct" {
  let top : @operator_read.GpuLeader = {
    service: "Text",
    memory_mib: 52759,
    available: true,
  }
  assert_eq(gpu_leader_text(English, top, true), "Text · 51.5 GiB")
  assert_eq(gpu_leader_text(English, top, false), "Unavailable")
  assert_eq(
    gpu_leader_text(English, { ..top, available: false, }, true),
    "Unavailable",
  )
  assert_eq(
    gpu_leader_text(English, { ..top, service: "", memory_mib: -1, }, true),
    "No GPU service",
  )
}
