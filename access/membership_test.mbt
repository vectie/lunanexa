///|
async test "membership bindings persist while scoped public key operations retain legacy keys" {
  let root = @fs.tmpdir(prefix="lunanexa-api-key-membership-")
  defer @fs.rmdir(root, recursive=true)
  let path = root + "/keys.json"
  let issuer = "membership-fixture-secret-more-than-32-bytes"
  let initial = @access.AccessStore::open(path, issuer)
  let intent : @access.ApiKeyIssueIntent = {
    key_id: "legacy-key",
    tenant_ref: "tenant-shared",
    subject_ref: "subject-shared",
    organization_id: "organization-a",
    project_id: "project-a",
    display_name: "Organization API",
    scopes: [Inference],
    allowed_models: [],
    expires_unix_ms: 200000L,
    maximum_requests: 10L,
  }
  let legacy = initial.issue(intent, 100000L)
  let old_snapshot = @json.parse(@fs.read_file(path).text())
  guard old_snapshot is { "credentials": [Object(fields)], .. } else {
    fail("expected the legacy credential")
  }
  fields.remove("membership_id")
  @fs.write_file(path, old_snapshot.stringify(), create_mode=CreateOrTruncate)

  let store = @access.AccessStore::open(path, issuer)
  assert_eq(store.credential("legacy-key"), Some(legacy.credential))
  assert_eq(store.credential("missing"), None)
  let current = store.issue(
    { ..intent, key_id: "current-key", maximum_requests: 0L, },
    100001L,
    membership_id="membership-current",
  )
  ignore(
    store.issue(
      { ..intent, key_id: "former-key", },
      100002L,
      membership_id="membership-former",
    ),
  )
  let other = store.issue(
    {
      ..intent,
      key_id: "other-key",
      organization_id: "organization-b",
      project_id: "project-b",
    },
    100003L,
    membership_id="membership-other",
  )
  let observed = Ref(false)
  try {
    ignore(
      store.issue(
        { ..intent, key_id: "invalid-key", },
        100004L,
        reserve_binding=() => observed.val = true,
        membership_id="invalid/member",
      ),
    )
    fail("invalid membership bound to an API key")
  } catch {
    @access.AccessError::InvalidInput(_) => ()
    error => raise error
  }
  assert_false(observed.val)
  assert_eq(store.credential("invalid-key"), None)
  let reopened = @access.AccessStore::open(path, issuer)
  assert_eq(
    reopened.credential("current-key").unwrap().membership_id,
    Some("membership-current"),
  )
  assert_eq(reopened.credential("legacy-key").unwrap().membership_id, None)
  let unscoped = reopened.views_for_subject(
    intent.tenant_ref,
    intent.subject_ref,
  )
  assert_eq(unscoped, reopened.views())
  assert_eq(unscoped.length(), 4)
  assert_eq(
    reopened
    .views_for_subject(
      intent.tenant_ref,
      intent.subject_ref,
      organization_id=intent.organization_id,
      membership_id="membership-current",
    )
    .map(row => row.key_id),
    ["current-key"],
  )
  let scoped = reopened.views_for_subject(
    intent.tenant_ref,
    intent.subject_ref,
    organization_id=intent.organization_id,
    membership_id="membership-current",
    include_unbound=true,
  )
  assert_eq(
    scoped,
    unscoped.filter(row => {
      row.key_id == "current-key" || row.key_id == "legacy-key"
    }),
  )
  assert_true(
    reopened
    .views_for_subject(
      intent.tenant_ref,
      intent.subject_ref,
      membership_id="invalid/member",
      include_unbound=true,
    )
    .is_empty(),
  )
  let current_view = scoped
    .iter()
    .find_first(row => row.key_id == "current-key")
    .unwrap()
  assert_eq(current_view, current.credential.public_view())
  assert_eq(current_view.maximum_requests, 0L)
  assert_false(
    current.public_view().to_json().stringify().contains("membership_id"),
  )
  assert_false(Json(scoped).stringify().contains("membership_id"))
  assert_false(Json(scoped).stringify().contains("secret_sha256"))
  assert_eq(
    reopened.secret_for_subject(
      "legacy-key",
      intent.tenant_ref,
      intent.subject_ref,
      100005L,
      organization_id=intent.organization_id,
    ),
    legacy.secret,
  )
  assert_eq(
    reopened.secret_for_subject(
      "current-key",
      intent.tenant_ref,
      intent.subject_ref,
      100005L,
      organization_id=intent.organization_id,
    ),
    current.secret,
  )
  try {
    ignore(
      reopened.secret_for_subject(
        "other-key",
        intent.tenant_ref,
        intent.subject_ref,
        100005L,
        organization_id=intent.organization_id,
      ),
    )
    fail("secret revealed across organizations sharing a tenant")
  } catch {
    @access.AccessError::Unauthorized => ()
    error => raise error
  }
  try {
    ignore(
      reopened.revoke_for_subject(
        "other-key",
        intent.tenant_ref,
        intent.subject_ref,
        100005L,
        organization_id=intent.organization_id,
      ),
    )
    fail("key revoked across organizations sharing a tenant")
  } catch {
    @access.AccessError::NotFound(_) => ()
    error => raise error
  }
  let revoked = reopened.revoke_for_subject(
    "current-key",
    intent.tenant_ref,
    intent.subject_ref,
    100005L,
    organization_id=intent.organization_id,
  )
  assert_eq(revoked.revoked_unix_ms, Some(100005L))
  let persisted = @access.AccessStore::open(path, issuer)
  assert_eq(persisted.credential("current-key"), Some(revoked))
  assert_eq(persisted.credential("other-key"), Some(other.credential))
  let corrupt = @json.parse(@fs.read_file(path).text())
  guard corrupt is { "credentials": Array(credentials), .. } &&
    credentials[0] is Object(fields) else {
    fail("expected the persisted credential")
  }
  fields["membership_id"] = Json(Some("invalid/member"))
  @fs.write_file(path, corrupt.stringify(), create_mode=CreateOrTruncate)
  try {
    ignore(@access.AccessStore::open(path, issuer))
    fail("invalid membership restored from key snapshot")
  } catch {
    @access.AccessError::InvalidSnapshot(_) => ()
    error => raise error
  }
}
