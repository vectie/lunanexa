///|
fn organization_recovery_fixture() -> AppModel {
  let portal = @enterprise_ui.demo_state()
  let first = portal.organizations[0]
  let second = {
    ..first,
    organization: {
      ..first.organization,
      organization_id: "company-b",
      display_name: "Company B",
    },
    membership: {
      ..first.membership,
      organization_id: "company-b",
      tenant_ref: "tenant-b",
    },
    default_project_id: Some("company-b-project"),
  }
  {
    ..gateway_auth_test_model(),
    token: "lnxs_fixture",
    csrf_token: "csrf-fixture",
    session_generation: 7L,
    portal: { ..portal, route: AccountAccess, organizations: [first, second], },
  }
}

///|
#warnings("-alert_unstable")
test "membership denial immediately retires A, preserves the session and asks before entering B" {
  let model = organization_recovery_fixture()
  let organization_id = model.portal.selected_organization_id.unwrap()
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let revoked = scoped_outcome(
    model,
    OrganizationMembershipDenied(organization_id),
  )
  let (recovering, _) = update(model, revoked, emit)
  assert_true(recovering.connecting)
  assert_eq(recovering.token, model.token)
  assert_eq(recovering.csrf_token, model.csrf_token)
  assert_eq(recovering.portal.account, model.portal.account)
  assert_eq(recovering.session_generation, 8L)
  assert_eq(recovering.portal.membership, None)
  assert_true(recovering.portal.api_keys.is_empty())
  assert_true(recovering.portal.machine_access.machines.is_empty())
  assert_true(recovering.portal.contract_documents.packets.is_empty())
  assert_eq(recovering.portal.project_id, "")
  assert_eq(
    @enterprise_ui.selected_organization_header(recovering.portal),
    None,
  )
  let polling = { ..model, portal: { ..model.portal, route: LeaseRequests, }, }
  assert_true(waiting_for_lease_approval(polling))
  let (poll_recovering, _) = apply_rental_wait(
    polling,
    polling.contract_poll_generation,
    organization_id,
    5,
    Ok(MembershipDenied(organization_id)),
    emit,
  )
  assert_eq(poll_recovering.portal.route, SelfService)
  assert_eq(poll_recovering.portal.membership, None)
  assert_true(poll_recovering.portal.lease_requests.is_empty())
  let (late_poll, cmd) = apply_rental_wait(
    poll_recovering,
    polling.contract_poll_generation,
    organization_id,
    5,
    Ok(MembershipDenied(organization_id)),
    emit,
  )
  assert_true(late_poll == poll_recovering)
  debug_inspect(cmd, content="[]")
  let (waiting, cmd) = update(recovering, Portal(Navigate(Models)), emit)
  assert_eq(waiting.portal.route, SelfService)
  assert_eq(@enterprise_ui.selected_organization_header(waiting.portal), None)
  debug_inspect(cmd, content="[]")
  let (old, cmd) = update(recovering, revoked, emit)
  assert_true(old == recovering)
  debug_inspect(cmd, content="[]")
  let (failed, _) = update(
    recovering,
    scoped_outcome(recovering, Failed(English, "HTTP 503 ServiceUnavailable")),
    emit,
  )
  assert_false(failed.connecting)
  assert_eq(failed.portal.membership, None)
  assert_true(
    app_view(failed, emit).render_to_string().contains("Reload company access"),
  )
  let (retry, _) = update(
    failed,
    Portal(SelfService(RefreshOrganizations)),
    emit,
  )
  assert_true(retry.connecting)
  let second = model.portal.organizations[1]
  let recovered = scoped_outcome(
    recovering,
    OrganizationsLoaded(
      recovering.session_generation,
      [second],
      Some(organization_id),
      model.portal.account,
    ),
  )
  let (chooser, _) = update(recovering, recovered, emit)
  assert_eq(chooser.portal.route, SelfService)
  assert_eq(chooser.portal.selected_organization_id, None)
  assert_eq(chooser.portal.membership, None)
  assert_true(chooser.portal.organizations == [second])
  assert_true(app_view(chooser, emit).render_to_string().contains("Company B"))
  let (unchanged, cmd) = update(chooser, Portal(Navigate(Models)), emit)
  assert_eq(unchanged.portal.route, SelfService)
  assert_eq(unchanged.portal.selected_organization_id, None)
  assert_true(unchanged.portal.error_message is Some(_))
  debug_inspect(cmd, content="[]")
  let (selected, _) = update(
    chooser,
    Portal(SelfService(SelectOrganization("company-b"))),
    emit,
  )
  assert_eq(selected.portal.selected_organization_id, Some("company-b"))
  assert_eq(selected.portal.project_id, "company-b-project")
  let (late, cmd) = update(selected, recovered, emit)
  assert_true(late == selected)
  debug_inspect(cmd, content="[]")
}

///|
fn install_company_self_fetch(
  organization_id : String,
  self_response : String,
  organizations_response : String,
  denied : Bool,
) -> () -> Unit {
  let restore = @fixture.save(["fetch"])

  fn fetch(url : String, options : @js.Value) -> @js.Value {
    let target = @web.url(url)
    let route = @web.field(target, "pathname")
    let verb = @web.field(options, "method")
    let headers = @web.get(options, "headers")
    let signal = @web.opt(options, "signal")
    let scope = @web.field(headers, "X-LunaNexa-Organization")
    let bounded = @web.exists(signal)
    guard verb == "GET" else { return @fixture.reject("Unexpected write") }
    let refusal = "{\"error\":{\"code\":\"PortalAccessDenied\",\"message\":\"enterprise role is insufficient\"}}"
    if route.has_suffix("/v1/portal/self/organizations") {
      guard scope == "" && bounded else {
        return @fixture.reject(
          "Expected an unscoped, bounded organization read",
        )
      }
      return @fixture.reply(200, organizations_response)
    }
    guard scope == organization_id else {
      return @fixture.reject("Wrong selected organization")
    }
    if route.has_suffix("/v1/portal/self") {
      return if denied {
        @fixture.reply(403, refusal)
      } else {
        @fixture.reply(200, self_response)
      }
    }
    if route.has_suffix("/v1/auth/trial") {
      return @fixture.reply(200, "null")
    }
    if route.has_suffix("/v1/auth/sessions") {
      return @fixture.reply(200, "[]")
    }
    if route.has_suffix("/v1/portal/self/api-keys") {
      return @fixture.reply(403, refusal)
    }
    @fixture.reject("Unexpected test request")
  }
  @fixture.set("fetch", @web.value(fetch))
  restore
}

///|
fn organization_projection_fixture(
  entry : @enterprise_ui.SelfServiceOrganizationView,
) -> Json {
  {
    "organization": {
      "organization_id": Json(entry.organization.organization_id),
      "display_name": Json(entry.organization.display_name),
      "state": Json(entry.organization.state),
    },
    "membership": Json(entry.membership),
    "default_project_id": Json(entry.default_project_id.unwrap_or("")),
  }
}

///|
async test "only the authoritative membership read reconciles, with one bounded account-level list" {
  let model = organization_recovery_fixture()
  let organization_id = model.portal.selected_organization_id.unwrap()
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let view : @portal.EnterpriseSelfView = {
    version: @portal.contract_version,
    membership: model.portal.membership.unwrap(),
    agreements: [],
    lease_requests: [],
    can_sign: true,
    can_request_lease: true,
  }
  let organizations : Json = {
    "version": @portal.contract_version,
    "organizations": Json(
      model.portal.organizations.map(organization_projection_fixture),
    ),
  }
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  let result = {
    let restore = install_company_self_fetch(
      organization_id,
      "",
      organizations.stringify(),
      true,
    )
    defer restore()
    let denied = load_self_outcome(model)
    guard denied is OrganizationMembershipDenied(id) else {
      fail("expected a membership denial")
    }
    assert_eq(id, organization_id)
    let (recovering, _) = update(model, scoped_outcome(model, denied), emit)
    load_organizations_outcome(recovering, Some(organization_id))
  }
  if result is Failed(_, message) {
    fail(message)
  }
  guard result is OrganizationsLoaded(_, [remaining], Some(previous), _) else {
    fail("expected filtered recovery")
  }
  assert_eq(previous, organization_id)
  assert_eq(remaining.organization.organization_id, "company-b")
  let restore = install_company_self_fetch(
    organization_id,
    view.to_json().stringify(),
    "",
    false,
  )
  defer restore()
  let rejected = load_self_outcome(model)
  guard rejected is Failed(_, message) else {
    fail("expected the ordinary load failure")
  }
  assert_true(message.contains("HTTP 403 PortalAccessDenied"))
  let (still_selected, _) = update(model, scoped_outcome(model, rejected), emit)
  assert_eq(still_selected.portal.membership, model.portal.membership)
  assert_eq(
    still_selected.portal.selected_organization_id,
    Some(organization_id),
  )
  assert_true(still_selected.portal.api_keys == model.portal.api_keys)
}
