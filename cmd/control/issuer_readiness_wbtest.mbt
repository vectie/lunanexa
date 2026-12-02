///|
async test "controller issuer refresh recovers an expired broker without reopening it" {
  let directory = @fs.tmpdir(prefix="lunanexa-issuer-refresh-")
  defer @fs.rmdir(directory, recursive=true)
  let path = directory + "/issuer.json"
  let key = "fixture-control-issuer-verifier-more-than-32-bytes"
  let source = @credential_store.CredentialIssuerReadinessSource::from_config(
    Some(path),
    Some(key),
  ).unwrap()
  let store = @credential_store.CredentialHandoffStore::open(
    directory + "/handoff.json",
    key,
  )
  let now = Ref(1000000L)
  let expired : @credential.CredentialIssuerReadinessEvidence = {
    version: @credential.issuer_readiness_contract_version,
    adapter_id: "fixture-ssh-issuer",
    health_endpoint: "https://issuer.example/healthz",
    evidence_ref: "fixture-issuer-refresh",
    checked_unix_ms: now.val - 10L,
    expires_unix_ms: now.val,
    healthy: true,
    signature: "",
  }
  async fn publish(evidence : @credential.CredentialIssuerReadinessEvidence) {
    let signed = {
      ..evidence,
      signature: @credential_store.issuer_readiness_signature(evidence, key),
    }
    @fs.write_file(path, signed.to_json().stringify())
  }
  async fn wait_ready() {
    @async.with_timeout(5000, () => {
      while !store.issuer_adapter_ready(now.val) {
        @async.sleep(1)
      }
    })
  }
  publish(expired)
  store.refresh_issuer_readiness(source, now.val)
  assert_false(store.issuer_adapter_ready(now.val))
  @async.with_task_group <| group => {
    group.spawn_bg(no_wait=true) <| () => {
      run_issuer_readiness_refresh(store, source, interval_ms=2, clock=() => {
        now.val
      })
    }
    publish({
      ..expired,
      checked_unix_ms: now.val,
      expires_unix_ms: now.val + 10L,
    })
    wait_ready()
    now.val += 10L
    assert_false(store.issuer_adapter_ready(now.val))
    @fs.write_file(path, "invalid document")
    store.refresh_issuer_readiness(source, now.val)
    assert_false(store.issuer_adapter_ready(now.val))
    publish({
      ..expired,
      checked_unix_ms: now.val,
      expires_unix_ms: now.val + 10L,
    })
    wait_ready()
  }
}
