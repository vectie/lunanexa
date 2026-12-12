///|
/// Match the existing four-node event policy. Every runtime must have been
/// admitted independently. A model switch requires a new set of approvals.
pub fn validate_lunaflux_event_pool(
  replicas : ArrayView[OpenAiTextRuntime],
) -> Unit raise RemoteRuntimeError {
  guard replicas.length() == 4 && replicas[0].lunaflux_route is Some(first) else {
    raise InvalidNodeRouting("four signed LunaFlux chat replicas are required")
  }
  let nodes : Map[String, Unit] = Map([])
  let origins : Map[String, Unit] = Map([])
  for runtime in replicas {
    guard runtime.lunaflux_chat_replica()
      is Some((node, origin, selector, model)) &&
      runtime.lunaflux_route is Some(route) &&
      route.runtime_spec == first.runtime_spec &&
      route.invocation_digest == first.invocation_digest &&
      runtime.artifact_digest == replicas[0].artifact_digest &&
      selector == first.model_alias &&
      model == first.served_model &&
      !nodes.contains(node) &&
      !origins.contains(origin.to_lower()) else {
      raise InvalidNodeRouting(
        "LunaFlux replicas differ in model or duplicate a node or listener",
      )
    }
    nodes[node] = ()
    origins[origin.to_lower()] = ()
  }
}
