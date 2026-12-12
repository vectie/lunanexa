///|
priv struct TrackedServiceTransition {
  generation : Int64
  progress : @deployment.ServiceTransition
}

///|
// The observed Qwen startup can take over six minutes. This is a UI deadline.
let model_service_progress_window_ms : Int64 = 600000L

///|
fn ApiService::model_service_transition(
  self : ApiService,
  instance : @deployment.ModelServiceInstance,
  ready : Bool,
) -> @deployment.ServiceTransition? {
  guard self.model_service_transitions.get(instance.service_id) is Some(tracked) else {
    return None
  }
  if tracked.generation < instance.generation {
    self.model_service_transitions.remove(instance.service_id)
    return None
  }
  // The endpoint readiness read can finish after a newer command accepted.
  if tracked.generation > instance.generation {
    return None
  }
  let settled = match tracked.progress.kind {
    Starting => ready || instance.observed == Stopped
    Stopping => instance.observed == Stopped
  }
  if settled {
    self.model_service_transitions.remove(instance.service_id)
    None
  } else {
    Some(tracked.progress)
  }
}
