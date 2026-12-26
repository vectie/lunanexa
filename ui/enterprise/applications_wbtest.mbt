///|
test "app artwork stays local and can be versioned independently of the JS" {
  assert_eq(
    app_icon_path("example", "ab12cd34ef567890"),
    Some("./apps/example.ab12cd34ef567890.svg"),
  )
  assert_eq(app_icon_path("example", ""), None)
  assert_eq(app_icon_path("../example", "ab12cd34ef567890"), None)
  assert_eq(
    app_icon_path("moonrobo", "../external"),
    Some("./apps/moonrobo.svg"),
  )
}

///|
#warnings("-alert_unstable")
test "application launcher shows authorized applications without unavailable placeholders" {
  let base = demo_state()
  let desktop = base.desktop_client.unwrap()
  let state = { ..base, route: DesktopIde, desktop_clients: [desktop], }
  let cards = application_cards(state, None).render_to_string()
  assert_eq(cards.split("<article ").to_array().length(), 2)
  assert_true(cards.contains("src=\"./apps/moondesk.svg\""))
  assert_true(cards.contains("Open " + desktop.display_name))
  assert_false(cards.contains("Open MoonRobo"))
  assert_false(cards.contains("Not configured"))
  assert_false(cards.contains("MoonTown"))
  let robo = { ..desktop, client_id: "moonrobo", display_name: "MoonRobo", }
  let configured = render({ ..state, desktop_clients: [desktop, robo], })
  assert_true(configured.contains("Open MoonRobo"))
  let busy = application_cards({ ..state, loading: true, }, None).render_to_string()
  assert_eq(busy.split(" disabled").to_array().length(), 3)
}

///|
#warnings("-alert_unstable")
test "company developer workbench opens separately from the application cards" {
  let base = demo_state()
  let client = base.desktop_client.unwrap()
  let state = {
    ..base,
    route: DesktopIde,
    locale: ChineseSimplified,
    desktop_clients: [
      client,
      { ..client, client_id: "comfyui", display_name: "ComfyUI", },
      { ..client, client_id: "moonrobo", display_name: "MoonRobo", },
      { ..client, client_id: "moontown", display_name: "MoonTown", },
    ],
  }
  let cards = application_cards(state, None).render_to_string()
  assert_eq(cards.split("<article ").to_array().length(), 5)
  assert_false(cards.contains("/user/workbench/"))
  let page = enterprise_view(state, None, true).render_to_string()
  assert_true(page.contains("打开开发工作台"))
  assert_true(
    page.contains("href=\"/user/workbench/?organization=org-northstar\""),
  )
  assert_false(
    enterprise_view(state, None, false)
    .render_to_string()
    .contains("/user/workbench/?organization="),
  )
  assert_false(
    enterprise_view({ ..state, route: Models, }, None, true)
    .render_to_string()
    .contains("/user/workbench/?organization="),
  )
}

///|
#warnings("-alert_unstable")
test "workbench link follows the settled company and developer permission" {
  let base = { ..demo_state(), route: DesktopIde, }
  let first = base.organizations[0]
  let membership = {
    ..first.membership,
    membership_id: "membership-second",
    organization_id: "org:second",
    tenant_ref: "tenant-second",
    roles: [Developer],
  }
  let second = {
    ..first,
    organization: {
      ..first.organization,
      organization_id: membership.organization_id,
    },
    membership,
  }
  let before = { ..base, organizations: [first, second], }
  let selected = before.update(SelfService(SelectOrganization("org:second")))
  let link = fn(state, enabled) {
    company_workbench_action(state, enabled).render_to_string()
  }
  assert_true(link(before, true).contains("organization=org-northstar"))
  assert_false(link(selected, false).contains("href="))
  assert_true(
    link(selected, true).contains(
      "href=\"/user/workbench/?organization=org%3Asecond\"",
    ),
  )
  assert_false(link(selected, true).contains("org-northstar"))
  assert_true(
    link(
      {
        ..selected,
        membership: Some({ ..membership, roles: [OrganizationAdministrator], }),
      },
      true,
    ).contains("href="),
  )
  for
    blocked in [
      { ..selected, account: None, },
      { ..selected, loading: true, },
      { ..selected, selected_organization_id: None, },
      { ..selected, membership: Some(first.membership), },
      {
        ..selected,
        membership: Some({ ..membership, roles: [BillingViewer], }),
      },
      { ..selected, membership: Some({ ..membership, active: false, }), },
      {
        ..selected,
        organizations: [
          first,
          {
            ..second,
            membership: { ..membership, membership_id: "different-membership", },
          },
        ],
      },
      {
        ..selected,
        organizations: [
          first,
          {
            ..second,
            organization: { ..second.organization, state: PendingVerification, },
          },
        ],
      },
    ] {
    assert_false(link(blocked, true).contains("href="))
  }
}

///|
#warnings("-alert_unstable")
test "the generic trial remains on the trial workbench entry" {
  let base = demo_state()
  let membership = base.membership.unwrap()
  let trial : TrialEntitlementView = {
    consumed_requests: None,
    max_output_tokens: None,
    trial_id: "active-trial",
    organization_id: membership.organization_id,
    tenant_ref: membership.tenant_ref,
    project_id: base.project_id,
    allowed_models: ["text.trial"],
    maximum_requests: 100L,
    starts_unix_ms: base.machine_access.now_unix_ms - 1L,
    expires_unix_ms: base.machine_access.now_unix_ms + 1000L,
    api_key_id: None,
    revoked_unix_ms: None,
  }
  let trial_portal = { ..base, trial: Some(trial), }
  let overview = enterprise_view(trial_portal, None, true).render_to_string()
  assert_true(overview.contains("href=\"/user/workbench/?trial=1\""))
  let app_page = enterprise_view(
    { ..trial_portal, route: DesktopIde, },
    None,
    true,
  ).render_to_string()
  assert_false(app_page.contains("/user/workbench/?organization="))
}

///|
#warnings("-alert_unstable")
test "additional application cards come only from the authorized catalog" {
  let base = demo_state()
  let client = {
    ..base.desktop_client.unwrap(),
    client_id: "document-tool",
    display_name: "Document tool",
    launch_uri: "https://platform.example/user/business/tool/connect",
  }
  let with_client = { ..base, route: DesktopIde, desktop_clients: [client], }
  assert_true(render(with_client).contains("Document tool"))
  let named = { ..client, display_name: "采购请示生成器", }
  let cards = application_cards(
    { ..with_client, desktop_clients: [named], },
    None,
  ).render_to_string()
  assert_true(cards.contains(">采购</span>"))
  assert_false(cards.contains("document-tool.svg"))
  assert_false(
    render({ ..with_client, desktop_clients: [], }).contains("Document tool"),
  )
  assert_eq(
    application_choices({ ..with_client, desktop_clients: [client, client], })
    .filter(item => item.0 == "document-tool")
    .length(),
    1,
  )
}

///|
#warnings("-alert_unstable")
test "trial video cards preserve an explicit text model or paid order until the user changes source" {
  let base = demo_state()
  let desktop = base.desktop_client.unwrap()
  let model = base.model_catalog[0].alias_name.unwrap()
  let comfy = {
    ..desktop,
    client_id: "comfyui",
    display_name: "ComfyUI",
    launch_uri: "https://platform.example/comfyui/connect",
    approved_model_aliases: ["video.shared"],
  }
  let state = { ..base, route: DesktopIde, desktop_clients: [desktop, comfy], }
  let direct = application_cards(state, None).render_to_string()
  assert_true(direct.contains("Open ComfyUI"))
  let from_models = state.update(UseModelInApplication(model))
  let cards = application_cards(from_models, None).render_to_string()
  assert_false(cards.contains("Open ComfyUI"))
  assert_true(cards.contains("View model source"))
  assert_false(render(from_models).contains("Use all authorized models"))
  let incompatible = from_models.update(SelectWebIde("comfyui"))
  assert_eq(incompatible.webide_model_alias, Some(model))
  assert_true(webide_launch_selection(incompatible) is None)
  assert_true(render(incompatible).contains("Use all authorized models"))
  let authorized = incompatible.update(SelectWebIdeOrder(""))
  assert_eq(authorized.webide_model_alias, None)
  assert_eq(
    webide_launch_selection(authorized),
    Some((None, base.project_id, ["video.shared"])),
  )
  let order = {
    ..state.self_service.order.unwrap(),
    status: ActiveOrder,
    model_selector: Some(model),
  }
  let paid = {
    ..state,
    self_service: { ..state.self_service, orders: [order], order: Some(order), },
  }.update(SelectWebIdeOrder(order.order_id))
  let paid_selection = webide_launch_selection(paid).unwrap()
  assert_eq(paid_selection.0, Some(order.order_id))
  assert_eq(paid_selection.2, [order.model_selector.unwrap()])
  let incompatible = paid.update(SelectWebIde("comfyui"))
  assert_eq(incompatible.webide_order_id, Some(order.order_id))
  assert_true(webide_launch_selection(incompatible) is None)
  assert_true(render(incompatible).contains("Use all authorized models"))
  let supported = incompatible.update(SelectWebIde(desktop.client_id))
  assert_eq(webide_launch_selection(supported), Some(paid_selection))
}

///|
test "hosted ComfyUI launches from its card while legacy direct GPU pages require delivery" {
  let base = demo_state()
  let client = {
    ..base.desktop_client.unwrap(),
    client_id: "comfyui",
    display_name: "ComfyUI",
    launch_uri: "https://platform.example/comfyui/connect",
  }
  let hosted = {
    ..base,
    route: DesktopIde,
    desktop_client: Some(client),
    desktop_clients: [client],
  }
  assert_true(webide_launch_selection(hosted) is Some(_))
  assert_eq(
    personal_webide_control_uri(client),
    Some("https://platform.example/comfyui/workspace-control"),
  )
  let page = render(hosted)
  assert_true(page.contains("Open ComfyUI"))
  assert_false(page.contains("Set up a GPU workspace below"))
  let legacy = {
    ..hosted,
    desktop_client: Some({ ..client, launch_uri: "http://198.51.100.1:5005/", }),
  }
  assert_true(webide_launch_selection(legacy) is None)
  let revoked = {
    ..hosted,
    desktop_client: Some({ ..client, ready: false, workspace_ready: false, }),
  }
  assert_true(webide_launch_selection(revoked) is None)
  assert_false(render(revoked).contains("Set up a GPU workspace below"))
}

///|
#warnings("-alert_unstable")
test "catalog only links to an application that can use this alias now" {
  let base = demo_state()
  let ready = base.desktop_client.unwrap()
  let model_name = ready.approved_model_aliases[0]
  let unavailable = { ..ready, client_id: "offline", ready: false, }
  let portal = {
    ..base,
    desktop_client: Some(unavailable),
    desktop_clients: [unavailable, ready],
  }
  let card = (state, name) => {
    model_card(state, None, name, name, true).render_to_string()
  }
  let action = "Use in an application"
  assert_true(card(portal, model_name).contains(action))
  assert_eq(
    portal.open_model_application(model_name).desktop_client,
    Some(ready),
  )
  assert_false(card(portal, "embedding.default").contains(action))
  assert_false(
    card({ ..portal, desktop_clients: [unavailable], }, model_name).contains(
      action,
    ),
  )
  assert_false(
    card({ ..portal, catalog_status: CatalogUnavailable, }, model_name).contains(
      action,
    ),
  )
  assert_true(card(portal, "embedding.default").contains("Create API key"))
}

///|
#warnings("-alert_unstable")
test "all models waits for the application scope while an explicit ready model can open" {
  let base = demo_state()
  let model_name = base.model_catalog[0].alias_name.unwrap()
  let partial = {
    ..base.desktop_client.unwrap(),
    models_pending: true,
    approved_model_aliases: [model_name],
  }
  let apps = {
    ..base,
    route: DesktopIde,
    desktop_client: Some(partial),
    desktop_clients: [partial],
  }
  let label = "Open " + partial.display_name
  let view = application_cards(apps, None).render_to_string()
  assert_true(view.contains("Checking models"))
  assert_false(view.contains(label))
  assert_true(webide_launch_selection(apps) is None)
  let explicit = apps.update(SelectWebIdeOrder("model:" + model_name))
  assert_eq(
    webide_launch_selection(explicit),
    Some((None, base.project_id, [model_name])),
  )
  let complete = {
    ..partial,
    models_pending: false,
    approved_model_aliases: [model_name, "company.private"],
  }
  let ready = {
    ..apps,
    desktop_client: Some(complete),
    desktop_clients: [complete],
  }
  assert_true(application_cards(ready, None).render_to_string().contains(label))
  assert_eq(
    webide_launch_selection(ready),
    Some((None, base.project_id, [model_name, "company.private"])),
  )
}

///|
#warnings("-alert_unstable")
test "application cards honor stopped company models outside the selected MaaS service" {
  let base = demo_state()
  let stopped_alias = base.model_catalog[0].alias_name.unwrap()
  let running : ExternalModelServiceView = {
    service_id: "company-running",
    model_alias: "company.running",
    state: "Running",
    can_stop: true,
    ready: true,
    context_window_tokens: None,
    connection: None,
    can_switch: false,
    restore: None,
    transition: None,
  }
  let stopped = {
    ..running,
    service_id: "company-stopped",
    model_alias: stopped_alias,
    state: "Stopped",
    ready: false,
  }
  let client = {
    ..base.desktop_client.unwrap(),
    approved_model_aliases: [running.model_alias, stopped_alias],
  }
  let state = {
    ..base,
    route: DesktopIde,
    desktop_client: Some(client),
    desktop_clients: [client],
    deliveries: {
      ..base.deliveries,
      external_model: Some(running),
      shared_models: [running, stopped],
    },
  }
  assert_eq(
    webide_launch_selection(state),
    Some((None, base.project_id, [running.model_alias])),
  )
  let label = "Open " + client.display_name
  assert_true(application_cards(state, None).render_to_string().contains(label))
  let selected = state.update(SelectWebIdeOrder("model:" + stopped_alias))
  assert_eq(selected.webide_model_alias, Some(stopped_alias))
  assert_true(webide_launch_selection(selected) is None)
  assert_false(
    application_cards(selected, None).render_to_string().contains(label),
  )
  let restored = {
    ..selected,
    model_catalog: [],
    deliveries: {
      ..selected.deliveries,
      shared_models: [running, { ..stopped, state: "Running", ready: true, }],
    },
  }
  assert_eq(
    webide_launch_selection(restored),
    Some((None, base.project_id, [stopped_alias])),
  )
  assert_true(
    application_cards(restored, None).render_to_string().contains(label),
  )
}

///|
#warnings("-alert_unstable")
test "a shared ComfyUI outage never launches a reserved GPU delivery" {
  let base = demo_state()
  let client = {
    ..base.desktop_client.unwrap(),
    client_id: "comfyui",
    display_name: "ComfyUI",
    launch_uri: "https://platform.example/comfyui/connect",
    ready: false,
    models_ready: false,
    approved_model_aliases: [],
  }
  let state = {
    ..base,
    desktop_client: Some(client),
    desktop_clients: [client],
    deliveries: {
      ..base.deliveries,
      options: {
        ..base.deliveries.options,
        templates: [
          {
            template_id: "h3",
            template_version: "1",
            kind: "Workspace",
            label: "H3",
            model_selector: "video.h3",
            client_id: Some("comfyui"),
          },
        ],
      },
      operations: [
        {
          operation_id: "reserved-delivery",
          project_id: base.project_id,
          kind: "Workspace",
          template_id: "h3",
          template_version: "1",
          node_count: 2,
          stage: "Ready",
          generation: 1L,
          cache_hit: true,
          transferred_bytes: 0L,
          total_bytes: None,
          failure_code: None,
          expires_at_ms: 9223372036854775807L,
          can_manage: true,
        },
      ],
    },
  }
  let cards = application_cards(state, None).render_to_string()
  assert_false(cards.contains("Open ComfyUI"))
  assert_true(cards.contains("View access requirements"))
  let reserved = {
    ..state,
    desktop_client: None,
    desktop_clients: [],
    webide_model_alias: None,
    webide_order_id: None,
  }
  assert_true(
    application_cards(reserved, None)
    .render_to_string()
    .contains("Open ComfyUI"),
  )
  let stale = {
    ..reserved,
    deliveries: { ..reserved.deliveries, operations_stale: true, },
  }
  let stale_cards = application_cards(stale, None).render_to_string()
  assert_true(stale_cards.contains("Workspace status unavailable"))
  assert_true(stale_cards.contains(">Refresh status</button>"))
  assert_false(stale_cards.contains("Open ComfyUI"))
  assert_true(
    stale.deliveries.update(OpenWorkspace("reserved-delivery")) ==
    stale.deliveries,
  )
}

///|
#warnings("-alert_unstable")
test "a pending or failed application request never impersonates an empty organization" {
  let base = demo_state()
  let apps = {
    ..base,
    route: DesktopIde,
    desktop_clients: [],
    desktop_client: None,
  }
  let pending = render({ ..apps, catalog_status: CatalogLoading("read"), })
  assert_true(pending.contains("Loading applications"))
  assert_false(pending.contains("No applications have been enabled"))
  let unavailable = render({ ..apps, catalog_status: CatalogUnavailable, })
  assert_true(unavailable.contains("Could not load applications"))
  assert_true(unavailable.contains(">Retry<"))
  assert_false(unavailable.contains("No applications have been enabled"))
  assert_true(render(apps).contains("No applications have been enabled"))
}

///|
#warnings("-alert_unstable")
test "first model read and machine refresh do not present premature empty states" {
  let base = demo_state()
  let panel = { ..default_delivery_panel(), loading: true, }
  let portal = {
    ..base,
    route: Models,
    trial: None,
    deliveries: panel,
    model_desk: initial_desk(),
  }
  let html = models_view(portal, None).render_to_string()
  assert_true(html.contains("Checking model status"))
  assert_false(html.contains("Shared model catalog"))
  let compute = {
    ..portal,
    route: MachineAccess,
    deliveries: { ..panel, loaded: true, },
  }
  let view = delivery_panel_view(compute, None, "GpuContainer").render_to_string()
  assert_false(view.contains("No active exclusive resource authorization"))
  assert_false(view.contains(">Rent machines<"))
  assert_eq(
    notification_code_label(base.locale, "OfflineOrderCancelled"),
    "Order cancelled",
  )
}

///|
test "online rental needs terms or an agreement and must not block offline rental" {
  let base = demo_state()
  let state = {
    ..base,
    agreements: [],
    self_service: {
      ..base.self_service,
      offerings_loaded: true,
      terms: None,
      terms_accepted: false,
    },
  }
  assert_true(online_rental_blocked(state))
  let view = product_choices(state, None, false).render_to_string()
  assert_true(view.contains("Rent with offline payment"))
  assert_false(view.contains("Order with online payment"))
  assert_false(
    online_rental_blocked({
      ..state,
      self_service: { ..state.self_service, terms_accepted: true, },
    }),
  )
}
