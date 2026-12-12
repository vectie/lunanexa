///|
/// Preserve event admission, policy windows, node health and load rotation.
/// The deployment authority owns model selection. No workload can alter a
/// verified replica or give it a generic provider credential.
pub fn ApiService::with_lunaflux_event_pool(
  self : ApiService,
  replicas : Array[@runtimes.OpenAiTextRuntime],
) -> ApiService raise {
  guard self.event_text_routes.is_empty() && self.model_pool is None else {
    raise Failure("event text pool is already configured")
  }
  @runtimes.validate_lunaflux_event_pool(replicas)
  let routes : Array[ExternalTextRoute] = []
  for runtime in replicas {
    guard runtime.lunaflux_chat_replica()
      is Some((node_id, origin, model_alias, served_model)) else {
      raise Failure("event text route must be a verified LunaFlux Chat replica")
    }
    routes.push({
      node_id,
      origin,
      model_alias,
      served_model,
      runtime,
      tenant_ref: "event-pool",
      credential: "",
      assignment_backed: false,
      revision: None,
    })
  }
  { ..self, event_text_routes: routes, }
}
