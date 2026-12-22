///|
/// Re-authorize only an unchanged, controller-planned public text replica.
/// The caller holds resource_mutex. Never replay a start, extend a lease or
/// change the rollout generation. The node must attest the new epoch before
/// the normal public route can open again.
async fn ApiService::recover_public_assignment_locked(
  self : ApiService,
  previous : @contracts.DesiredAssignment,
  epoch : Int64,
) -> @contracts.DesiredAssignment {
  let now = @async.now()
  guard previous.controller_epoch < epoch &&
    previous.reservation is None &&
    previous.group is None &&
    valid_assignment_shape(previous, now) &&
    self.assignment_signing_secret != "" &&
    self.deployment_store is Some(store) &&
    self.registry is Some(registry) &&
    store.service(previous.assignment_id) is Some(instance) &&
    instance.runtime_kind == NodeAssignment &&
    instance.desired_running &&
    instance.exclusive &&
    instance.binding_ref == previous.assignment_id &&
    instance.node_ids == [previous.node_id] &&
    instance.model_alias == previous.deployment_id &&
    instance.artifact_digest == previous.artifact.digest &&
    instance.owner ==
    { tenant_ref: "", organization_id: "", reservation_id: None, } &&
    @node.SharedSecretAssignmentVerifier::new(self.assignment_signing_secret).verify(
      previous,
    ) else {
    return previous
  }
  guard store
    .operations()
    .iter()
    .find_first(op => {
      op.deployment_id == previous.deployment_id &&
      op.generation == previous.generation
    })
    is Some(op) &&
    (
      op.state == Ready ||
      op.state == Reconciling ||
      (
        op.state == Degraded &&
        op.message == "runtime readiness lost or assignment lease expired"
      )
    ) &&
    op.assignment_ids == [previous.assignment_id] &&
    op.plan.intent.target_node_id == Some(previous.node_id) &&
    op.plan.template is Some(template) &&
    template.capability == TextGenerate &&
    @controller.deployment_assignments(
      op,
      previous.controller_epoch,
      previous.lease_expires_unix_ms - op.plan.intent.lease_duration_ms,
    ) ==
    [{ ..previous, signature: "", }] &&
    registry.deployment_allowed(previous.artifact.digest, previous.runtime) else {
    return previous
  }
  self.check_service_resources(instance)
  let next = { ..previous, controller_epoch: epoch, signature: "", }
  guard self.lunaflux_placement_allowed(next, now) else { return previous }
  let signed = {
    ..next,
    signature: @node.assignment_signature(next, self.assignment_signing_secret),
  }
  self.with_audit_lock(() => {
    guard self.store.current_epoch_is_durable() &&
      self.store.controller_epoch() == epoch &&
      self.store.assignment(previous.assignment_id) == Some(previous) &&
      store.operation(op.operation_id) == Some(op) &&
      store.service(instance.service_id) == Some(instance) &&
      previous.lease_expires_unix_ms > @async.now() else {
      return previous
    }
    let audit = self.next_audit(
      "management-plane",
      "assignment.reauthorize",
      previous.assignment_id,
      previous.controller_epoch.to_string(),
      epoch.to_string(),
      "accepted",
      "reauthorize:\{previous.assignment_id}:\{previous.generation}:\{epoch}",
      @async.now(),
    )
    self.store.commit_assignment(signed, audit)
    signed
  })
}
