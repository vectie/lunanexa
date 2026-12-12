///|
/// Only status reads share this short-lived observation. Request admission,
/// verification and promotion always recheck current authority and instance.
priv struct ModelObservation {
  mutex : @async.Mutex
  mut stamp : Int64
  mut result : (Bool, Int32?)
}

///|
fn ModelObservation::fresh(self : ModelObservation, now : Int64) -> Bool {
  self.stamp > 0L && now >= self.stamp && now - self.stamp < 3000L
}

///|
async fn ApiService::observe_model_status(
  self : ApiService,
  route : ExternalTextRoute,
  revision : String,
) -> (Bool, Int32?) {
  guard self.external_route_model_approved(route) else { return (false, None) }
  let key = Json([
    route.tenant_ref,
    route.node_id,
    route.model_alias,
    route.served_model,
    route.origin,
    route.runtime.artifact_digest(),
    revision,
  ]).stringify()
  let observations = self.model_observations
  if observations.length() >= 256 && !observations.contains(key) {
    let now = @async.now()
    for id in observations.keys().to_array() {
      if observations.get(id) is Some(entry) &&
        entry.stamp > 0L &&
        !entry.fresh(now) {
        observations.remove(id)
      }
    }
    if observations.length() >= 256 {
      return self.external_route_observation(route)
    }
  }
  let observation = observations.get_or_init(key, () => {
    mutex: Mutex(),
    stamp: 0L,
    result: (false, None),
  })
  observation.mutex.acquire()
  defer observation.mutex.release()
  if !observation.fresh(@async.now()) {
    observation.result = self.external_route_observation(route)
    observation.stamp = @async.now()
  }
  observation.result
}

///|
async fn ApiService::company_revision_readiness(
  self : ApiService,
  service : @deployment.ModelServiceInstance,
  revision : @deployment.CompanyModelRevision,
) -> (Bool, Int32?) {
  guard self.company_revision_route(service, revision)
    is Some((route, identity)) else {
    return (false, None)
  }
  self.observe_model_status(route, revision.assignment_id + ":" + identity)
}
