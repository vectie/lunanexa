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
