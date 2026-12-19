///|
test "a private extension is scoped to exactly one key in the named tenant and org" {
  let g : PrivateChatGrant = {
    key_id: "key-a",
    tenant_ref: "tenant-a",
    organization_id: "org-a",
    entitlement: "model-a",
    model: "model-b",
    origin: "http://127.0.0.1:18914",
  }
  let a : @access.ApiAuthorization = {
    key_id: "key-a",
    tenant_ref: "tenant-a",
    organization_id: "org-a",
    subject_ref: "subject-a",
    project_id: "project-a",
  }
  assert_true(g.matches(a))
  assert_false(g.matches({ ..a, key_id: "key-b", }))
  assert_false(g.matches({ ..a, tenant_ref: "tenant-b", }))
  assert_false(g.matches({ ..a, organization_id: "org-b", }))
}
