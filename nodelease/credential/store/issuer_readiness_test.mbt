///|
fn renewal_evidence(
  checked_unix_ms : Int64,
  expires_unix_ms : Int64,
) -> @credential.CredentialIssuerReadinessEvidence {
  {
    version: @credential.issuer_readiness_contract_version,
    adapter_id: "fixture-ssh-ca",
    health_endpoint: "https://ssh-ca.example/healthz",
    evidence_ref: "fixture-issuer-renewal",
    checked_unix_ms,
    expires_unix_ms,
    healthy: true,
    signature: "",
  }
}

///|
async fn publish_renewal_evidence(
  path : String,
  key : String,
  evidence : @credential.CredentialIssuerReadinessEvidence,
) -> Unit {
  let signed = {
    ..evidence,
    signature: @store.issuer_readiness_signature(evidence, key),
  }
  @fs.write_file(path, signed.to_json().stringify())
}

///|
async fn queue_renewal_request(
  store : @store.CredentialHandoffStore,
  lease : @nodelease.ExclusiveNodeLease,
  now : Int64,
) -> @credential.CredentialIssuerDispatchReceipt {
  let issue = issue_intent()
  let request = store.queue_issuer_request(
    {
      request_id: "request-" + lease.intent.lease_id,
      lease_id: lease.intent.lease_id,
      expected_generation: lease.generation,
      host_alias: issue.host_alias,
      ssh_port: issue.ssh_port,
      host_key_fingerprint: issue.host_key_fingerprint,
    },
    lease,
    now,
  )
  {
    request_id: request.request_id,
    issuer_redirect_url: issue.issuer_redirect_url,
    accepted_unix_ms: now,
  }
}

///|
async fn reject_renewal_receipt(
  store : @store.CredentialHandoffStore,
  lease : @nodelease.ExclusiveNodeLease,
  receipt : @credential.CredentialIssuerDispatchReceipt,
  received_unix_ms : Int64,
) -> Unit {
  try store.accept_issuer_dispatch(receipt, lease, received_unix_ms~) catch {
    @credential.CredentialHandoffError::InvalidInput(_) => ()
    error => raise error
  } noraise {
    _ => fail("issuer receipt was accepted outside its verified window")
  }
}

///|
async test "issuer renewal preserves signed receipt intervals without authorizing a gap" {
  let directory = @fs.tmpdir(prefix="lunanexa-credential-renewal-")
  defer @fs.rmdir(directory, recursive=true)
  let path = directory + "/evidence.json"
  let state_path = directory + "/handoff.json"
  let key = "fixture-issuer-renewal-verifier-more-than-32-bytes"
  let source = @store.CredentialIssuerReadinessSource::from_config(
    Some(path),
    Some(key),
  ).unwrap()
  let store = @store.CredentialHandoffStore::open(state_path, key)
  let time = 1000000L
  store.refresh_issuer_readiness(source, time)
  assert_false(store.issuer_adapter_ready(time))
  let first = renewal_evidence(time, time + 1000L)
  publish_renewal_evidence(path, key, first)
  store.refresh_issuer_readiness(source, time)
  assert_true(store.issuer_adapter_ready(time))
  let lease = active_lease(time)
  let other = { ..lease, intent: { ..lease.intent, lease_id: "other-lease", }, }
  let old = queue_renewal_request(store, lease, time + 100L)
  let delayed = queue_renewal_request(store, other, time + 200L)

  let overlapping = renewal_evidence(time + 400L, time + 1300L)
  publish_renewal_evidence(path, key, overlapping)
  store.refresh_issuer_readiness(source, time + 450L)
  let (_, first_handoff) = store.accept_issuer_dispatch(
    old,
    lease,
    received_unix_ms=time + 500L,
  )
  assert_eq(first_handoff.created_unix_ms, old.accepted_unix_ms)
  @fs.write_file(path, "x".repeat(16385))
  store.refresh_issuer_readiness(source, time + 1200L)
  assert_true(store.issuer_adapter_ready(time + 1200L))
  assert_false(store.issuer_adapter_ready(time + 1300L))
  reject_renewal_receipt(store, other, delayed, time + 1350L)

  let after_gap = renewal_evidence(time + 1500L, time + 2000L)
  publish_renewal_evidence(path, key, after_gap)
  store.refresh_issuer_readiness(source, time + 1500L)
  assert_true(store.issuer_adapter_ready(time + 1500L))
  reject_renewal_receipt(
    store,
    other,
    { ..delayed, accepted_unix_ms: time + 1400L, },
    time + 1550L,
  )
  reject_renewal_receipt(
    store,
    other,
    { ..delayed, accepted_unix_ms: time + 199L, },
    time + 1550L,
  )
  let (_, delayed_handoff) = store.accept_issuer_dispatch(
    { ..delayed, accepted_unix_ms: time + 1200L, },
    other,
    received_unix_ms=time + 1550L,
  )
  assert_eq(delayed_handoff.created_unix_ms, time + 1200L)

  let alternate = renewal_evidence(time + 1600L, time + 3000L)
  for
    evidence in [
      { ..alternate, health_endpoint: "https://ssh-ca.example:444/healthz", },
      { ..alternate, adapter_id: "alternate-issuer", },
      renewal_evidence(time + 1450L, time + 3000L),
    ] {
    publish_renewal_evidence(path, key, evidence)
    store.refresh_issuer_readiness(source, time + 1600L)
    assert_false(store.issuer_adapter_ready(time + 2000L))
  }
  // Restarting intentionally pins the new trusted origin. Handoffs issued
  // before that restart remain unavailable while their old origin differs.
  publish_renewal_evidence(path, key, {
    ..alternate,
    health_endpoint: "https://next-ca.example/healthz",
  })
  let reopened = @store.CredentialHandoffStore::open(state_path, key)
  reopened.refresh_issuer_readiness(source, time + 2100L)
  assert_true(reopened.issuer_adapter_ready(time + 2100L))
  assert_eq(
    reopened.handoff_progress_for_lease(
      lease,
      time + 2100L,
      issuer_requests_enabled=true,
    ),
    (Pending, Some(IssuerUnavailable)),
  )
}
