///|
async test "deployment catalog and operations restore from PostgreSQL" {
  guard @env.get_env_var("LUNANEXA_TEST_DATABASE_URL") is Some(url) else {
    return
  }
  let database = @database.PostgresDatabase::open(url)
  let store = @store.FileDeploymentStore::open_postgres(
    database, "postgres-deployment-signing-secret",
  )
  assert_eq(store.snapshot().schema_version, "lunanexa.deployments.v2")
  let service : @deployment.ModelServiceInstance = {
    service_id: "company-postgres",
    model_alias: "text.previous",
    artifact_digest: "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    owner: {
      tenant_ref: "tenant-a",
      organization_id: "org-a",
      reservation_id: None,
    },
    node_ids: ["company-node"],
    runtime_kind: ProcessGroup,
    binding_ref: "company-process-group",
    exclusive: true,
    generation: 1L,
    desired_running: false,
    observed: Stopped,
    updated_unix_ms: 1L,
  }
  store.adopt_service(service)
  let rollout : @deployment.CompanyModelRollout = {
    service_id: service.service_id,
    active: None,
    candidate: Some({
      assignment_id: "company-candidate",
      node_id: "company-node",
      template: { template_id: "text-template", version: "v1", },
      model_alias: "text.candidate",
      artifact_digest: service.artifact_digest,
      created_unix_ms: 2L,
      verified_instance_id: None,
      peer: None,
    }),
    retiring: None,
    restore_requested_unix_ms: None,
    cutover: Some({
      previous_model: "prior",
      model: "next",
      revision: "0123456789abcdef",
      started_unix_ms: 3L,
    }),
  }
  store.save_company_model_rollout(
    store.company_model_rollout(service.service_id),
    rollout,
  )
  let reopened = @store.FileDeploymentStore::open_postgres(
    database, "postgres-deployment-signing-secret",
  )
  assert_eq(reopened.snapshot(), store.snapshot())
  assert_eq(reopened.company_model_rollout(service.service_id), Some(rollout))
  database.close()
}
