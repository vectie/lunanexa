///|
/// Controller input. Every identity below is authenticated by the verifier's
/// independently mounted rollout digest and the ten signed approvals.
#derive(FromJson, ToJson)
pub(all) struct LunaFluxRouteManifest {
  schema_version : String
  node_id : String
  model_alias : String
  served_model : String
  request : LunaFluxPromotionVerificationRequest
}

///|
pub extend LunaFluxRouteManifest with FromJson::{from_json}

///|
pub extend LunaFluxRouteManifest with ToJson::{to_json}

///|
/// Canonical rollout identity for receipt issuers. This digest is public
/// signing material and cannot authorize a deployment on its own.
pub fn LunaFluxRouteManifest::rollout_digest(self : Self) -> String {
  lunaflux_promotion_sha256(
    "lunanexa.lunaflux.node-route.v1",
    self.to_json().stringify(),
  )
}

///|
/// Keep a private snapshot independent of caller-owned manifest arrays.
priv struct LunaFluxRoute {
  node_id : String
  model_alias : String
  served_model : String
  architecture : String
  origin : String
  chat : Bool
  invocation_digest : String
  runtime_spec : @contracts.RuntimeSpec
}

///|
/// Accept one signed node route. The verifier is never retained by the runtime.
/// The caller closes the verifier immediately after constructing its routes.
pub fn LunaFluxPromotionVerifier::bind_route(
  self : Self,
  manifest : LunaFluxRouteManifest,
  receipts : ArrayView[LunaFluxSignedEvidenceApproval],
  credential : String,
) -> OpenAiTextRuntime raise RemoteRuntimeError {
  guard manifest.schema_version == "lunanexa.lunaflux.node-route.v1" &&
    valid_node_id(manifest.node_id) &&
    @contracts.valid_identifier(manifest.model_alias) &&
    @contracts.valid_identifier(manifest.served_model) &&
    self.policy.rollout_digest == manifest.rollout_digest() else {
    raise InvalidNodeRouting("LunaFlux route does not match deployment policy")
  }
  let report = self.verify(manifest.request, receipts)
  guard report.routable && report.authority is Some(authority) else {
    raise InvalidNodeRouting("LunaFlux rollout approvals rejected")
  }
  let runtime = authority.bound_transport(credential)
  let route : LunaFluxRoute = {
    node_id: manifest.node_id,
    model_alias: manifest.model_alias,
    served_model: manifest.served_model,
    architecture: manifest.request.serving.target_architecture,
    origin: manifest.request.serving.listener_origin,
    chat: manifest.request.serving.invocation_protocol == OpenAiChatNoCacheV1,
    invocation_digest: manifest.request.serving.invocation_contract_digest,
    runtime_spec: {
      ..authority.runtime,
      architectures: authority.runtime.architectures.copy(),
      capabilities: authority.runtime.capabilities.copy(),
    },
  }
  {
    ..runtime,
    lunaflux_route: Some(route),
    direct_node_routing: true,
    node_endpoints: Map([(manifest.node_id, runtime.endpoint)]),
  }
}

///|
/// Only a verified deployment can supply LunaFlux registry targets.
pub fn OpenAiTextRuntime::uses_signed_lunaflux(self : Self) -> Bool {
  self.lunaflux_route is Some(_)
}

///|
/// Check deployment identity before scheduling or accepting a readiness probe.
/// Selecting an SSE codec alone can never admit a named LunaFlux deployment.
pub fn OpenAiTextRuntime::allows_managed_target(
  self : Self,
  runtime : @contracts.RuntimeSpec,
  model_selector : String,
  architecture : String,
) -> Bool {
  match self.lunaflux_route {
    None => runtime.name != "lunaflux"
    Some(route) =>
      route.model_alias == model_selector &&
      route.architecture == architecture &&
      runtime == route.runtime_spec
  }
}

///|
/// Filter preflight advertisements before the planner chooses a node.
pub fn OpenAiTextRuntime::allows_lunaflux_node(
  self : Self,
  node_id : String,
  architecture : String,
) -> Bool {
  self.lunaflux_route is Some(route) &&
  route.node_id == node_id &&
  route.architecture == architecture
}

///|
/// The controller evaluates this before issuing a node assignment. A new
/// deployment cannot be required to appear in the running list yet.
pub fn OpenAiTextRuntime::allows_lunaflux_placement(
  self : Self,
  assignment : @contracts.DesiredAssignment,
  heartbeat : @contracts.NodeHeartbeat,
  epoch : Int64,
) -> Bool {
  guard self.lunaflux_route is Some(route) else { return false }
  assignment.runtime == route.runtime_spec &&
  assignment.artifact.digest == self.artifact_digest &&
  assignment.health.readiness_path == "/readyz" &&
  assignment.group is None &&
  assignment.node_id == route.node_id &&
  assignment.controller_epoch == epoch &&
  heartbeat.controller_epoch == epoch &&
  heartbeat.node_id == route.node_id &&
  heartbeat.inventory.node_id == route.node_id &&
  heartbeat.inventory.runtime_names.contains("lunaflux") &&
  heartbeat.state == Active &&
  assignment.devices.length() == assignment.resources.accelerator_count &&
  !assignment.devices.is_empty() &&
  assignment.devices.all(id => {
    heartbeat.inventory.accelerators.any(device => {
      device.healthy &&
      device.architecture == route.architecture &&
      device.device_id == id
    })
  })
}

///|
/// Invocation additionally requires the current signed generation to be live.
pub fn OpenAiTextRuntime::allows_managed_assignment(
  self : Self,
  assignment : @contracts.DesiredAssignment,
  model_selector : String,
  heartbeat : @contracts.NodeHeartbeat,
  epoch : Int64,
) -> Bool {
  match self.lunaflux_route {
    None => assignment.runtime.name != "lunaflux"
    Some(route) =>
      self.allows_lunaflux_placement(assignment, heartbeat, epoch) &&
      assignment.signature != "" &&
      heartbeat.observed_generation >= assignment.generation &&
      heartbeat.running_deployments.contains(assignment.deployment_id) &&
      model_selector == route.model_alias
  }
}

///|
/// An attested company or trial endpoint must be the very HTTPS listener
/// covered by the signed rollout. A different pod needs a new approval.
pub fn OpenAiTextRuntime::matches_lunaflux_endpoint(
  self : Self,
  endpoint : @contracts.RuntimeEndpoint,
) -> Bool {
  self.lunaflux_route is Some(route) &&
  route.origin == "https://\{endpoint.address}:\{endpoint.port}"
}

///|
/// None means the caller should use its ordinary runtime observation path.
/// Failures on a signed route are terminal for this probe.
pub async fn OpenAiTextRuntime::lunaflux_readiness(self : Self) -> Bool? {
  guard self.lunaflux_route is Some(route) else { return None }
  let ready = @async.with_timeout(5000, () => {
    probe_lunaflux_control_endpoint(
      route.origin + "/healthz",
      "{\"status\":\"healthy\"}\n",
    )
    probe_lunaflux_control_endpoint(
      route.origin + "/readyz",
      "{\"status\":\"ready\"}\n",
    )
    true
  }) catch {
    _ => false
  }
  Some(ready)
}
