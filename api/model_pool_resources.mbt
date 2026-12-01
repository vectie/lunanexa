///|
/// The Kubernetes pool is an execution adapter, not a resource authority.
/// Its historical API delegates admission to the same service ledger used by
/// portal lifecycle actions and signed node assignments.
async fn ApiService::claim_pool_services(
  self : ApiService,
  pool : @model_pool.Pool,
  intents : Array[@model_pool.ReplicaIntent],
) -> Unit {
  if intents.is_empty() {
    return
  }
  guard self.deployment_store is Some(store) else {
    raise Failure("model service authority unavailable")
  }
  let services = self.pool_service_authority(
    pool,
    intents.map(intent => intent.node_id),
    false,
  )
  // Validate the complete set before recording any desired state or adapter
  // mutation. A partial external write still retains all requested claims.
  for index, intent in intents {
    if intent.desired_running {
      self.check_service_resources(services[index])
    }
  }
  for index, intent in intents {
    let service = services[index]
    if intent.changes_runtime ||
      service.desired_running != intent.desired_running {
      ignore(
        store.set_service_desired(
          service.service_id,
          service.generation,
          intent.desired_running,
          @async.now(),
          observe_pending_stop=!intent.desired_running,
        ),
      )
    }
  }
}

///|
async fn ApiService::pool_service_authority(
  self : ApiService,
  pool : @model_pool.Pool,
  nodes : Array[String],
  require_resources : Bool,
) -> Array[@deployment.ModelServiceInstance] {
  guard self.deployment_store is Some(store) else {
    raise Failure("model service authority unavailable")
  }
  let services = store.services()
  let selected : Array[@deployment.ModelServiceInstance] = []
  for node in nodes {
    guard pool.targets().iter().find_first(t => t.node_id == node)
      is Some(target) &&
      services
      .iter()
      .find_first(s => {
        s.runtime_kind == Kubernetes &&
        s.binding_ref == target.deployment &&
        s.node_ids == [node]
      })
      is Some(service) else {
      raise Failure("existing runtime must be adopted before deployment")
    }
    if require_resources {
      self.check_service_resources(service)
    }
    selected.push(service)
  }
  selected
}
