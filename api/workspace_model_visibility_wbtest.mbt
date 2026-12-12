///|
test "unbounded company model key stays visible to the workbench" {
  let key : @access.ApiCredentialView = {
    key_id: "key-a",
    tenant_ref: "tenant-a",
    subject_ref: "subject-a",
    organization_id: Some("organization-a"),
    project_id: Some("project-a"),
    display_name: "shared model",
    scopes: [Inference],
    allowed_models: ["text.glm"],
    issued_unix_ms: 1L,
    expires_unix_ms: 100L,
    maximum_requests: 0L,
    model_sources: None,
    consumed_requests: 42L,
    revoked_unix_ms: None,
  }
  assert_true(workspace_model_key_visible(key, 50L))
  assert_false(
    workspace_model_key_visible({ ..key, maximum_requests: 42L, }, 50L),
  )
  assert_false(
    workspace_model_key_visible({ ..key, revoked_unix_ms: Some(40L), }, 50L),
  )
  assert_false(workspace_model_key_visible(key, 100L))
}

///|
async test "workbench model choices follow current credential memberships within a shared tenant" {
  let directory = @fs.tmpdir(prefix="lunanexa-workspace-key-scope-")
  defer @fs.rmdir(directory, recursive=true)
  let portal = @portal_store.FilePortalStore::open(directory + "/portal.json")
  let access = @access.AccessStore::open(
    directory + "/access.json",
    "workspace-model-visibility-test-secret",
  )
  let durable = @store.FileStore::open(directory + "/state.json")
  let service = ApiService::new(
      durable,
      @runtimes.OpenAiTextRuntime::new(
        "http://127.0.0.1:1/v1/responses",
        "fixture-runtime-token",
        "runtime-v1",
        "sha256:" + "b".repeat(64),
        "sha256:" + "a".repeat(64),
        allow_http_loopback=true,
      ),
      "operator-token",
      "session-token",
      "node-token",
      "test",
    )
    .with_access_store(access)
    .with_portal_store(portal)
  let a : @portal.EnterpriseMembership = {
    membership_id: "membership-a",
    tenant_ref: "shared-workspace-tenant",
    subject_ref: "workspace-subject",
    organization_id: "company-a",
    roles: [Developer],
    active: true,
    created_unix_ms: 1L,
  }
  let b = { ..a, membership_id: "membership-b", organization_id: "company-b", }
  ignore(portal.put_membership(a))
  ignore(portal.put_membership(b))
  let issue = async fn(
    membership : @portal.EnterpriseMembership,
    model_alias : String,
    membership_id : String?,
  ) {
    ignore(
      access.issue(
        {
          key_id: model_alias,
          tenant_ref: membership.tenant_ref,
          subject_ref: membership.subject_ref,
          organization_id: membership.organization_id,
          project_id: "project-" + membership.organization_id,
          display_name: model_alias,
          scopes: [Inference],
          allowed_models: [model_alias],
          expires_unix_ms: 100L,
          maximum_requests: 1L,
        },
        5L,
        membership_id?,
      ),
    )
  }
  issue(a, "former-a", Some(a.membership_id))
  issue(a, "legacy-a", None)
  issue(b, "current-b", Some(b.membership_id))
  let aliases = async fn() {
    service.workspace_credential_model_aliases(a.tenant_ref, a.subject_ref, 50L)
  }
  let initial = aliases()
  assert_eq(initial.length(), 3)
  assert_true(
    ["current-b", "former-a", "legacy-a"].all(model => initial.contains(model)),
  )
  ignore(portal.revoke_membership(a.membership_id))
  assert_eq(aliases(), ["current-b"])
  let rejoined = {
    ..a,
    membership_id: "membership-a-rejoined",
    created_unix_ms: 4L,
  }
  ignore(portal.put_membership(rejoined))
  assert_eq(aliases(), ["current-b"])
  issue(rejoined, "current-a", Some(rejoined.membership_id))
  let current = aliases()
  assert_eq(current.length(), 2)
  assert_true(["current-a", "current-b"].all(model => current.contains(model)))
}
