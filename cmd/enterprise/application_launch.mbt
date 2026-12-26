///|
#derive(Eq)
priv enum ApplicationLaunchKind {
  DesktopApplication
  WorkspaceControls
  DeliveredWorkspace(Int64)
}

///|
fn AppModel::cancel_application_launch(self : AppModel) -> AppModel {
  guard self.pending_application_launch is Some((_, kind)) else { return self }
  let portal = self.portal
  let portal = match kind {
    DeliveredWorkspace(generation) if generation ==
      portal.deliveries.poll_generation =>
      { ..portal, deliveries: { ..portal.deliveries, loading: false, }, }
    DesktopApplication | WorkspaceControls if portal.desktop_connect_phase ==
      IssuingHandoff =>
      { ..portal, loading: false, desktop_connect_phase: NotStarted, }
    _ => portal
  }
  { ..self, pending_application_launch: None, portal, }
}

///|
fn complete_application_launch(
  model : AppModel,
  request_id : String,
  result : Result[DesktopClientHandoffLaunch, String],
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.pending_application_launch is Some((pending_id, kind)) &&
    pending_id == request_id else {
    return (model, @rabbita.none)
  }
  let next = model.cancel_application_launch()
  let portal = next.portal
  if kind is DeliveredWorkspace(generation) &&
    generation != portal.deliveries.poll_generation {
    return (next, @rabbita.none)
  }
  // A fresh shared cookie can recover the session without replaying the launch.
  if model.token.has_prefix("lnxs_") &&
    result is Err(message) &&
    message.contains("HTTP 401") {
    let recovering = { ..signed_out_model(next), connecting: true, }
    return (
      recovering,
      bootstrap_command(recovering, emit, rejected_token=model.token),
    )
  }
  let result = match result {
    Ok(launch) if launch.handoff_expires_unix_ms <= current_unix_ms() =>
      Err(
        portal_copy(
          portal.locale,
          "The access link expired. Open the app again.",
          "访问链接已过期，请重新打开应用。",
        ),
      )
    result => result
  }
  match result {
    Ok(launch) => {
      let success_message = Some(
        portal_copy(
          portal.locale,
          "Continue in \{launch.display_name}.",
          "请在 \{launch.display_name} 中继续。",
        ),
      )
      let next = {
        ..next,
        portal: {
          ..portal,
          success_message,
          error_message: None,
          desktop_connect_phase: if kind is DeliveredWorkspace(_) {
            portal.desktop_connect_phase
          } else {
            ClientOpened
          },
        },
      }
      // Keep browser navigation outside the HTTP task. Only a response still
      // matching the user's current launch intent can schedule it.
      let cmd = @nav.load(
        desktop_client_target(
          launch.launch_uri,
          launch.client_id,
          launch.handoff_code,
          kind == WorkspaceControls,
        ),
      )
      (next, cmd)
    }
    Err(error) => {
      let error = Some(
        if error.contains("Request timed out") {
          portal_copy(
            portal.locale,
            "Opening the application timed out. Try opening it again.",
            "打开应用超时，请重试。",
          )
        } else {
          portal_failure_message(portal.locale, error)
        },
      )
      let portal = if kind is DeliveredWorkspace(_) {
        {
          ..portal,
          success_message: None,
          error_message: None,
          deliveries: { ..portal.deliveries, error, },
        }
      } else {
        {
          ..portal,
          success_message: None,
          error_message: error,
          desktop_connect_phase: ConnectFailed,
        }
      }
      ({ ..next, portal, }, @rabbita.none)
    }
  }
}

///|
async fn request_application_clients(
  model : AppModel,
  timeout_ms~ : Int32 = delivery_read_timeout_ms,
) -> Array[DesktopClientResponse] {
  let clients : Array[DesktopClientResponse] = @json.from_json(
    @json.parse(model.request("GET", "/v1/portal/self/clients", timeout_ms~)),
  )
  published_clients(clients, @web.meta("lunanexa-unpublished-clients"))
}

///|
/// A site can withdraw a launch entry before its controller reloads the
/// catalog. Only narrow the server's list, including on background refresh.
fn published_clients(
  clients : Array[DesktopClientResponse],
  unpublished : String,
) -> Array[DesktopClientResponse] {
  if unpublished == "" {
    return clients
  }
  clients.filter(client => {
    !unpublished.split(",").any(id => id.trim() == client.client_id[:])
  })
}

///|
fn DesktopClientResponse::application_view(
  self : DesktopClientResponse,
) -> @enterprise_ui.EnterpriseDesktopClient {
  {
    client_id: self.client_id,
    display_name: self.display_name,
    launch_uri: self.launch_uri,
    handoff_lifetime_ms: self.handoff_lifetime_ms,
    connected_handoffs: self.handoffs.length(),
    contract_ready: self.contract_ready,
    workspace_ready: self.workspace_ready,
    models_ready: self.models_ready,
    models_pending: self.models_pending.unwrap_or(false),
    ready: self.ready,
    blocker_codes: self.blocker_codes,
    approved_model_aliases: self.approved_model_aliases,
  }
}
