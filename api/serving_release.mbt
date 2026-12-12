///|
/// Per invocation, never shared with another request or filled in on replay.
/// Capture the route once, before yielding to the runtime. A published release
/// can have several healthy processes over its lifetime.
priv struct DispatchEvidence {
  mut revision : String?
}

///|
fn company_release(assignment : String) -> String {
  digest_hex("assignment/" + assignment)[:16].to_owned()
}

///|
fn public_release(op : @deployment.DeploymentOperation) -> String {
  digest_hex("public/" + op.deployment_id + "/" + op.generation.to_string())[:16].to_owned()
}

///|
fn binding_release(instance : @deployment.ModelServiceInstance) -> String {
  digest_hex(
    "binding/" + instance.service_id + "/" + instance.generation.to_string(),
  )[:16].to_owned()
}

///|
async fn ApiService::dispatch_text_route(
  self : ApiService,
  request : @contracts.WorkloadEnvelope,
  routing_nodes : Array[String],
  evidence : DispatchEvidence,
) -> ExternalTextRoute? {
  if self.external_event_route(request, routing_nodes) is Some(route) {
    evidence.revision = route.revision
    return Some(route)
  }
  if self.shared_trial_text_route is Some(route) &&
    request.model_selector == route.model_alias &&
    request.tenant_ref == route.tenant_ref &&
    routing_nodes is [node] &&
    node == route.node_id {
    guard self.external_route_observation(route).0 else {
      fail("shared trial model became unavailable")
    }
    evidence.revision = route.revision
    return Some(route)
  }
  guard self.external_text_route is Some(route) &&
    request.model_selector == route.model_alias &&
    request.tenant_ref == route.tenant_ref else {
    return None
  }
  guard self.external_text_ready() else {
    fail("external model became unavailable")
  }
  evidence.revision = route.revision
  if !route.assignment_backed && self.deployment_store is Some(store) {
    // Legacy host adapters have no assignment. Never guess a version from
    // the alias alone or from an ambiguous deployment.
    if store
      .services()
      .filter(s => {
        route.service_scope_matches(s) &&
        s.observed == Running &&
        s.artifact_digest == route.runtime.artifact_digest()
      })
      is [service] {
      evidence.revision = Some(binding_release(service))
    }
  }
  Some(route)
}

///|
fn with_release(value : Json, revision : String?) -> Json {
  if value is Object(fields) && revision is Some(tag) {
    fields["system_fingerprint"] = Json(tag)
  }
  value
}
