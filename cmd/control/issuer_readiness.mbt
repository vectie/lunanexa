///|
async fn run_issuer_readiness_refresh(
  store : @credential_store.CredentialHandoffStore,
  source : @credential_store.CredentialIssuerReadinessSource,
  interval_ms~ : Int32 = 30000,
  clock~ : () -> Int64 = @async.now,
) -> Unit {
  for ;; {
    @async.sleep(interval_ms)
    store.refresh_issuer_readiness(source, clock())
  }
}
