///|
/// Resolve a route only. A link can never trigger a launch, a test, a purchase
/// or a mutation, and a selected item must occur in the fresh scoped response.
fn primary_destination(name : String) -> @enterprise_ui.EnterpriseRoute? {
  match name {
    "compute" => Some(MachineAccess)
    "models" | "maas" => Some(Models)
    "apps" => Some(DesktopIde)
    _ => None
  }
}

///|
/// Only an undecided first visit may need leases to choose a section.
/// A remembered section, a task link, or a model catalog already settles it.
fn landing_needs_machines(
  requested : @enterprise_ui.EnterpriseRoute?,
  previous : String,
  has_models : Bool,
) -> Bool {
  requested is None && primary_destination(previous) is None && !has_models
}

///|
fn linked_destination(name : String) -> @enterprise_ui.EnterpriseRoute? {
  match name {
    "overview" => Some(Overview)
    "orders" => Some(OfflineCommerce)
    "contracts" => Some(ContractDocuments)
    "agreements" => Some(Agreements)
    "requests" => Some(LeaseRequests)
    "notifications" => Some(Notifications)
    "costs" => Some(Costs)
    "account" => Some(AccountAccess)
    "start" => Some(SelfService)
    _ => primary_destination(name)
  }
}

///|
fn portal_parameter(name : String) -> String {
  let url = @web.url(@web.location("href"))
  if @web.field(url, "pathname") == "/user/" &&
    @web.exists(url) &&
    @web.call(@web.get(url, "searchParams"), "getAll", [@web.value("view")]).get_with_string(
      "length",
    ) ==
    1 {
    @web.param(url, name, unique=true)
  } else {
    ""
  }
}

///|
fn clear_task_link() -> Unit {
  let url = @web.url(@web.location("href"))
  guard @web.field(url, "pathname") == "/user/" else { return }
  let params = @web.get(url, "searchParams")
  guard @web.truth(@web.call(params, "has", [@web.value("view")])) else {
    return
  }
  for key in ["view", "organization", "order", "app"] {
    @web.invoke(params, "delete", [@web.value(key)])
  }
  let history = @web.global("history")
  @web.attempt(() => {
    @web.call(history, "replaceState", [
      @web.get(history, "state"),
      @web.value(""),
      url,
    ])
  })
  |> ignore
}

///|
fn read_destination(key : String) -> String {
  @web.preference(key)
}

///|
fn remember_destination(key : String, value : String) -> Unit {
  @web.persist(key, value)
}

///|
fn company_preference(subject : String) -> String {
  "lunanexa.company." + sha256_label(subject)
}

///|
fn section_preference(membership : @portal.EnterpriseMembership) -> String {
  "lunanexa.section." +
  sha256_label(
    Json([
      Json(membership.subject_ref),
      Json(membership.tenant_ref),
      Json(membership.organization_id),
      Json(membership.membership_id),
    ]).stringify(),
  )
}

///|
/// Remember only an authenticated subject's selected company and one of the
/// three primary sections. Never persist record selectors or session data.
fn remember_portal_section(previous : AppModel, next : AppModel) -> Unit {
  guard !next.demo_mode &&
    next.token.has_prefix("lnxs_") &&
    !next.connecting &&
    next.portal.membership is Some(membership) &&
    membership.active &&
    @enterprise_ui.selected_organization_header(next.portal) ==
    Some(membership.organization_id) else {
    return
  }
  let scope_changed = previous.connecting ||
    previous.portal.membership.map(v => v.membership_id) !=
    Some(membership.membership_id) ||
    previous.portal.selected_organization_id !=
    next.portal.selected_organization_id
  if scope_changed {
    remember_destination(
      company_preference(membership.subject_ref),
      membership.organization_id,
    )
  }
  if scope_changed || previous.portal.route != next.portal.route {
    let section = match next.portal.route {
      MachineAccess => "compute"
      Models => "models"
      DesktopIde => "apps"
      _ => return
    }
    remember_destination(section_preference(membership), section)
  }
}

///|
fn resolve_entry(
  portal : @enterprise_ui.EnterpriseState,
  requested : @enterprise_ui.EnterpriseRoute?,
  previous : String,
  order : String,
  app : String,
) -> @enterprise_ui.EnterpriseState {
  guard portal.membership is Some(membership) &&
    membership.active &&
    @enterprise_ui.selected_organization_header(portal) ==
    Some(membership.organization_id) &&
    portal.organizations
    .iter()
    .find_first(entry => {
      entry.organization.organization_id == membership.organization_id &&
      entry.membership.active &&
      entry.membership.membership_id == membership.membership_id &&
      entry.membership.subject_ref == membership.subject_ref &&
      entry.membership.tenant_ref == membership.tenant_ref
    })
    is Some(company) else {
    return portal
  }
  if company.organization.state != Active {
    return portal.update(Navigate(SelfService))
  }
  let route = match (requested, primary_destination(previous)) {
    (Some(route), _) | (None, Some(route)) => route
    _ => portal.first_destination()
  }
  let selected = portal.update(Navigate(route))
  if selected.route == OfflineCommerce && order != "" {
    // The order page normally preselects the first result. Never present that
    // unrelated order as the target of a stale link.
    guard selected.offline_commerce.orders.any(item => {
      item.order_id == order &&
      item.tenant_ref == membership.tenant_ref &&
      item.organization_id == membership.organization_id
    }) else {
      return {
        ..selected.update(Navigate(Overview)),
        error_message: Some(
          portal_copy(
            portal.locale,
            "Order unavailable. Choose an order in the company menu.",
            "订单不可用，请从企业菜单重新选择。",
          ),
        ),
      }
    }
    selected.update(OfflineCommerce(SelectOrder(order)))
  } else if selected.route == DesktopIde &&
    app != "" &&
    selected.catalog_status == CatalogReady {
    guard selected.desktop_clients.any(client => client.client_id == app) else {
      return {
        ..selected,
        desktop_client: None,
        error_message: Some(
          portal_copy(
            portal.locale,
            "Application unavailable. Choose another application.",
            "应用不可用，请选择其他应用。",
          ),
        ),
      }
    }
    selected.update(SelectWebIde(app))
  } else {
    selected
  }
}

///|
fn authenticated_landing(
  portal : @enterprise_ui.EnterpriseState,
  initial_route : @enterprise_ui.EnterpriseRoute?,
) -> @enterprise_ui.EnterpriseState {
  guard initial_route == Some(portal.route) &&
    portal.membership is Some(membership) else {
    return portal
  }
  let organization = portal_parameter("organization")
  guard organization == "" || organization == membership.organization_id else {
    return portal
  }
  let requested = linked_destination(portal_parameter("view"))
  resolve_entry(
    portal,
    requested,
    read_destination(section_preference(membership)),
    if requested == Some(OfflineCommerce) {
      portal_parameter("order")
    } else {
      ""
    },
    if requested == Some(DesktopIde) {
      portal_parameter("app")
    } else {
      ""
    },
  )
}
