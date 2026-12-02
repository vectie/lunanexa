///|
fn selected_membership_fixture() -> ConsoleState {
  let state = demo_state()
  let row = state.access_packages[0]
  let membership = row.membership.unwrap()
  {
    ..state,
    route: Users,
    locale: English,
    operator_authenticated: true,
    access_record_account: row.account_id,
    access_packages: [
      {
        ..row,
        membership: Some({ ..membership, roles: [BillingViewer, LegalSigner], }),
        membership_ready: false,
        ready: false,
      },
    ],
    remote_list_pages: Map([
      (
        AccessRecords,
        {
          total: 1,
          page: 0,
          cursor: "",
          previous_cursor: "",
          next_cursor: "",
          generation: 1L,
          loading: false,
          failed: false,
        },
      ),
    ]),
  }
}

///|
test "company access records decode both legacy and typed membership wire formats" {
  let state = selected_membership_fixture()
  let expected = state.access_packages[0].membership.unwrap()
  let payload : Json = {
    "package_id": "access-account-alice",
    "account_id": "account-alice",
    "subject_ref": "subject-alice",
    "display_name": "Alice Chen",
    "email": "alice@example.test",
    "organization_id": "org-northstar",
    "tenant_ref": "tenant-northstar",
    "membership_id": "membership-alice",
    "approved_model_aliases": [],
    "account_ready": true,
    "membership_ready": false,
    "contract_required": false,
    "contract_ready": true,
    "workspace_ready": false,
    "models_ready": false,
    "ready": false,
    "can_enable": false,
    "state": "MembershipRequired",
  }
  let legacy : AccessPackageView = @json.from_json(payload)
  assert_true(legacy.membership is None)
  assert_true(legacy.organization_label is None)
  guard payload is Object(fields) else { fail("expected object") }
  fields["membership"] = expected.to_json()
  fields["organization_label"] = Json("Northstar Research")
  let typed : AccessPackageView = @json.from_json(payload)
  assert_true(typed.membership == Some(expected))
  assert_eq(typed.organization_label, Some("Northstar Research"))
}

///|
test "membership revocation reviews the selected company's role-only membership" {
  let state = selected_membership_fixture()
  let row = state.access_packages[0]
  let target = membership_revoke_target(state, row).unwrap()
  let confirmation = membership_confirmation(state.locale, target)
  let review = {
    ..state,
    membership_check: MembershipReviewing(target),
    confirmation: Some(confirmation),
  }
  let html = render(state)
  assert_true(html.contains("Membership active"))
  assert_true(html.contains("Revoke company membership…"))
  assert_false(html.contains("open this person's membership"))
  assert_true(
    confirmation.action is RevokeEnterpriseMembership("membership-alice"),
  )
  let review_html = render(review)
  assert_true(
    review_html.contains(
      "Alice Chen · alice@example.test · Northstar Research · Billing viewer, Legal signer",
    ),
  )
  assert_true(
    review_html.contains(
      "Their previously issued API keys and app connection codes for this company will stop working. They can still access their other companies.",
    ),
  )
  let chinese = render({
    ..review,
    locale: ChineseSimplified,
    confirmation: Some(membership_confirmation(ChineseSimplified, target)),
  })
  assert_true(
    chinese.contains(
      "此前为该企业签发的 API 密钥和应用连接码将失效。该人员仍可访问所属的其他企业。",
    ),
  )
  assert_true(
    chinese.contains(
      "Alice Chen · alice@example.test · Northstar Research · 账单查看者、签约人",
    ),
  )
  assert_true(membership_confirmation_ready(review))
  assert_false(
    membership_confirmation_ready({
      ..review,
      access_record_account: "another-person",
    }),
  )
}

///|
test "membership review retains the company name when onboarding options disappear" {
  let state = selected_membership_fixture()
  let row = {
    ..state.access_packages[0],
    organization_label: Some("Northstar Research"),
  }
  let state = { ..state, access_organizations: [], access_packages: [row], }
  let target = membership_revoke_target(state, row).unwrap()
  assert_eq(target.organization_label, "Northstar Research")
}

///|
test "membership revocation requires a fresh exact account and company row" {
  let state = selected_membership_fixture()
  let row = state.access_packages[0]
  assert_true(
    membership_revoke_target({ ..state, route: Policies, }, row) is None,
  )
  assert_true(
    membership_revoke_target({ ..state, operator_authenticated: false, }, row)
    is None,
  )
  assert_true(
    membership_revoke_target({ ..state, remote_list_pages: Map([]), }, row)
    is None,
  )
  assert_true(
    membership_revoke_target({ ..state, access_packages: [], }, row) is None,
  )
  let page = state.remote_list_pages[AccessRecords]
  for status in [{ ..page, loading: true, }, { ..page, failed: true, }] {
    assert_true(
      membership_revoke_target(
        { ..state, remote_list_pages: Map([(AccessRecords, status)]), },
        row,
      )
      is None,
    )
  }
  for
    changed in [
      { ..row, membership: None, },
      { ..row, subject_ref: "wrong-subject", },
      { ..row, tenant_ref: "wrong-tenant", },
      { ..row, organization_id: "wrong-company", },
      { ..row, membership_id: "wrong-membership", },
    ] {
    assert_true(
      membership_revoke_target(
        { ..state, access_packages: [changed], },
        changed,
      )
      is None,
    )
  }
}

///|
test "membership revocation shows a status check until it confirms removal" {
  let state = selected_membership_fixture()
  let row = state.access_packages[0]
  let target = membership_revoke_target(state, row).unwrap()
  let checking = render({
    ..state,
    membership_check: MembershipChecking(target, "request"),
  })
  assert_true(checking.contains("Checking membership revocation"))
  assert_false(checking.contains("Revoke company membership…"))
  assert_false(checking.contains("Check status"))
  let unconfirmed = render({
    ..state,
    access_record_account: "",
    membership_check: MembershipUnconfirmed(target),
  })
  assert_true(unconfirmed.contains("Membership revocation unconfirmed"))
  assert_true(unconfirmed.contains("Check status"))
  assert_false(unconfirmed.contains("Revoke company membership…"))
  let revoked = render({
    ..state,
    access_packages: [
      { ..row, membership: Some({ ..target.membership, active: false, }), },
    ],
  })
  assert_true(revoked.contains("Membership revoked"))
  assert_false(revoked.contains("Revoke company membership…"))
  assert_false(revoked.contains("Manage GPU resources"))
  assert_false(revoked.contains("open this person's membership"))
}
