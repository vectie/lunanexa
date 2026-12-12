///|
fn fixture_runtime_profile() -> RuntimeProfile {
  {
    artifact_digests: ["sha256:" + "a".repeat(64)],
    architecture: "nvidia-sm121",
  }
}
