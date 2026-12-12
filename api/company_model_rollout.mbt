///|
pub fn ApiService::with_company_text_runtime_route(
  self : ApiService,
  policy : @contracts.RuntimeRoutePolicy,
) -> ApiService raise {
  guard policy.valid() else { raise Failure("invalid company runtime route") }
  { ..self, company_text_runtime_route: Some(policy), }
}

///|
#derive(FromJson)
priv struct CompanyModelPreparation {
  node_id : String
  template : @deployment.TemplateRef
}

///|
fn company_model_intent(
  template : @deployment.ModelServiceTemplate,
  key : String,
) -> @deployment.ModelServiceIntent {
  {
    version: @contracts.contract_version,
    idempotency_key: key,
    deployment_id: key,
    template: { template_id: template.template_id, version: template.version, },
    replicas: 1,
    data_class: template.data_policy.classification,
    lease_duration_ms: 86400000L,
    promote_when_ready: false,
    topology_profile: None,
    target_node_id: None,
  }
}

///|
async fn ApiService::company_model_prepare(
  self : ApiService,
  service_id : String,
  request : CompanyModelPreparation,
  actor : String,
) -> @deployment.CompanyModelRollout {
  self.resource_mutex.acquire()
  defer self.resource_mutex.release()
  guard self.company_text_runtime_route is Some(_) &&
    self.deployment_store is Some(store) &&
    store.service(service_id) is Some(service) &&
    service.reserves_company_node() &&
    service.node_ids.contains(request.node_id) &&
    store.template(request.template) is Some(template) &&
    template.capability == TextGenerate &&
    self.company_alias_approved(
      template.model_selector,
      template.artifact.digest,
    ) &&
    !self.is_hosted_model(template.model_selector) else {
    raise Failure("company node or text template unavailable")
  }
  let now = @async.now()
  let previous = store.company_model_rollout(service_id)
  let rollout = previous.unwrap_or({
    service_id,
    active: None,
    candidate: None,
    retiring: None,
    restore_requested_unix_ms: None,
  })
  guard rollout.retiring is None && rollout.restore_requested_unix_ms is None else {
    raise Failure("previous model is stopping")
  }
  let identity = match rollout.candidate {
    Some(candidate) if candidate.node_id == request.node_id &&
      candidate.template == request.template => {
      if self.store.assignment(candidate.assignment_id) is Some(_) {
        return rollout
      }
      candidate.created_unix_ms
    }
    Some(_) => raise Failure("a candidate is already staged")
    None => now
  }
  let suffix = provider_request_digest(
    service_id,
    "\{request.node_id}:\{request.template.template_id}:\{request.template.version}:\{identity}",
  )
  let key = "company-\{suffix[0:32]}"
  let intent = company_model_intent(template, key)
  let context = self.planning_evidence(now)
  guard self.store
    .heartbeats()
    .iter()
    .find_first(beat => beat.node_id == request.node_id)
    is Some(heartbeat) else {
    raise Failure("company node heartbeat unavailable")
  }
  let samples = self.telemetry.map_or([], telemetry => {
    telemetry.snapshot().samples
  })
  let timing = self.global_settings.control_timing
  let node = management_node(
    heartbeat,
    now,
    timing.heartbeat_timeout_ms,
    observed_available_memory_mib=observed_available_memory_mib(
      samples,
      request.node_id,
      now,
      timing.heartbeat_timeout_ms,
    ),
  )
  let plan = @deployment.preflight_on_node(
    [template],
    intent,
    { ..context, nodes: [node], },
    request.node_id,
  )
  let generation = heartbeat.observed_generation + 1L
  guard @deployment.desired_assignments(
      plan,
      self.store.controller_epoch(),
      generation,
      now,
    )
    is [assignment] else {
    raise Failure("company model placement unavailable")
  }
  let claim : @deployment.ModelServiceInstance = {
    service_id: assignment.assignment_id,
    model_alias: template.model_selector,
    artifact_digest: template.artifact.digest,
    owner: service.owner,
    node_ids: [assignment.node_id],
    runtime_kind: NodeAssignment,
    binding_ref: assignment.assignment_id,
    exclusive: true,
    generation,
    desired_running: true,
    observed: Unknown,
    updated_unix_ms: now,
  }
  if service.desired_running &&
    service.observed == Stopped &&
    self.observe_service_binding(service.runtime_kind, service.binding_ref) ==
    "Stopped" {
    // Confirm an out-of-band stop before clearing the stale legacy intent.
    let stopped = store.set_service_desired(
      service_id,
      service.generation,
      false,
      now,
    )
    store.observe_service(service_id, stopped.generation, Stopped, now)
    self.operator_audit_as(
      actor,
      "company-model.confirm-previous-stop",
      service_id,
      "\{service_id}:confirmed-stopped:\{now}",
    )
  }
  self.check_service_resources(claim)
  let next = {
    ..rollout,
    candidate: Some({
      assignment_id: assignment.assignment_id,
      node_id: request.node_id,
      template: request.template,
      model_alias: template.model_selector,
      artifact_digest: template.artifact.digest,
      created_unix_ms: identity,
      verified_instance_id: None,
    }),
  }
  if previous != Some(next) {
    store.save_company_model_rollout(previous, next)
  }
  self.publish_planned_assignment_locked(
    assignment,
    actor~,
    fixed_company_service=service,
  )
  next
}

///|
fn ApiService::restorable_company_binding(
  self : ApiService,
  service : @deployment.ModelServiceInstance,
) -> Bool {
  service.reserves_company_node() &&
  self.runtime_controls.contains(service.binding_ref) &&
  self.external_text_route.map_or(false, route => {
    route.service_scope_matches(service) &&
    route.runtime.artifact_digest() == service.artifact_digest
  })
}

///|
async fn ApiService::request_company_model_restore(
  self : ApiService,
  service_id : String,
  expected_model : String,
  expected_revision : String,
  actor : String,
) -> Unit {
  self.resource_mutex.acquire()
  defer self.resource_mutex.release()
  guard self.deployment_store is Some(store) &&
    store.service(service_id) is Some(service) &&
    self.restorable_company_binding(service) &&
    store.company_model_rollout(service_id) is Some(rollout) else {
    fail("company binding unavailable")
  }
  if rollout.restore_requested_unix_ms is Some(_) &&
    rollout.retiring.map_or(false, revision => {
      revision.model_alias == expected_model &&
      company_release(revision.assignment_id) == expected_revision
    }) {
    return
  }
  guard rollout.active is Some(active) &&
    active.model_alias == expected_model &&
    company_release(active.assignment_id) == expected_revision &&
    rollout.candidate is None &&
    rollout.retiring is None else {
    fail("the serving revision changed")
  }
  let now = @async.now()
  store.save_company_model_rollout(Some(rollout), {
    ..rollout,
    active: None,
    retiring: Some(active),
    restore_requested_unix_ms: Some(now),
  })
  self.operator_audit_as(
    actor,
    "company-model.restore",
    service_id,
    "\{active.assignment_id}:restore:\{now}",
  )
}

///|
async fn ApiService::company_revision_route(
  self : ApiService,
  service : @deployment.ModelServiceInstance,
  revision : @deployment.CompanyModelRevision,
) -> (ExternalTextRoute, String)? {
  let now = @async.now()
  guard self.company_text_runtime_route is Some(policy) &&
    service.node_ids.contains(revision.node_id) &&
    self.deployment_store is Some(store) &&
    store.service(revision.assignment_id) is Some(instance) &&
    instance.owner == service.owner &&
    instance.desired_running &&
    self.store.assignment(revision.assignment_id) is Some(assignment) &&
    assignment.controller_epoch == self.store.controller_epoch() &&
    assignment.node_id == revision.node_id &&
    assignment.artifact.digest == revision.artifact_digest else {
    return None
  }
  self.attested_text_assignment_route(
    policy,
    assignment,
    service.owner.tenant_ref,
    revision.model_alias,
    now,
  )
}

///|
async fn ApiService::attested_text_assignment_route(
  self : ApiService,
  policy : @contracts.RuntimeRoutePolicy,
  assignment : @contracts.DesiredAssignment,
  tenant_ref : String,
  model : String,
  now : Int64,
) -> (ExternalTextRoute, String)? {
  guard self.registry is Some(registry) &&
    registry.deployment_allowed(assignment.artifact.digest, assignment.runtime) &&
    self.delivery_runtime_observed(assignment, now) &&
    self.store
    .heartbeats()
    .iter()
    .find_first(beat => beat.node_id == assignment.node_id)
    is Some(heartbeat) &&
    heartbeat.runtime_endpoints
    .unwrap_or([])
    .iter()
    .find_first(endpoint => {
      endpoint.matches(assignment, now) && policy.allows(endpoint)
    })
    is Some(endpoint) else {
    return None
  }
  let adapter = @runtimes.OpenAiTextRuntime::attested_chat(
    policy, endpoint, assignment, model, now,
  )
  Some(
    (
      {
        model_alias: model,
        tenant_ref,
        node_id: assignment.node_id,
        origin: "http://\{endpoint.address}:\{endpoint.port}",
        served_model: model,
        credential: "",
        runtime: adapter,
        assignment_backed: true,
        revision: Some(company_release(assignment.assignment_id)),
      },
      endpoint.instance_id,
    ),
  )
}

///|
async fn ApiService::company_alias_approved(
  self : ApiService,
  selector : String,
  digest : String,
) -> Bool {
  guard self.registry is Some(registry) else { return false }
  let snapshot = registry.snapshot()
  guard snapshot.aliases.iter().find_first(value => value.name == selector)
    is Some(selected) else {
    return false
  }
  snapshot.models.any(model => {
    model.state == Approved &&
    model.artifact.digest == digest &&
    model.model_id == selected.model_id &&
    model.version == selected.version
  })
}

///|
async fn ApiService::reconcile_company_model_assignment(
  self : ApiService,
  service : @deployment.ModelServiceInstance,
  revision : @deployment.CompanyModelRevision,
  active : Bool,
) -> Unit {
  guard self.store.assignment(revision.assignment_id) is Some(current) else {
    return
  }
  let now = @async.now()
  let epoch = self.store.controller_epoch()
  let renew = active && current.lease_expires_unix_ms <= now + 3600000L
  let observed_generation = self.store
    .heartbeats()
    .iter()
    .find_first(beat => beat.node_id == current.node_id)
    .map_or(0L, beat => beat.observed_generation)
  guard current.controller_epoch != epoch ||
    current.generation < observed_generation ||
    renew else {
    return
  }
  let expires = if renew {
    now + 2592000000L
  } else {
    current.lease_expires_unix_ms
  }
  guard expires > now else { return }
  let next = {
    ..current,
    controller_epoch: epoch,
    generation: current.generation.max(observed_generation) + 1L,
    lease_expires_unix_ms: expires,
    signature: "",
  }
  self.publish_planned_assignment_locked(next, fixed_company_service=service)
}

///|
async fn ApiService::company_model_verify(
  self : ApiService,
  service : @deployment.ModelServiceInstance,
  candidate : @deployment.CompanyModelRevision,
  template : @deployment.ModelServiceTemplate,
) -> String {
  guard self.company_revision_route(service, candidate)
    is Some((route, instance_id)) &&
    self.external_route_observation(route).0 else {
    raise Failure("candidate is not ready")
  }
  let now = @async.now()
  let request : @contracts.WorkloadEnvelope = {
    version: @contracts.contract_version,
    idempotency_key: "\{candidate.assignment_id}-verify-\{now}",
    workload_id: "\{candidate.assignment_id}-verify",
    tenant_ref: service.owner.tenant_ref,
    credential_scope: "company-model-verification",
    capability: TextGenerate,
    model_selector: candidate.model_alias,
    payload: { "input": Json(verification_prompt), "temperature": 0 },
    data_policy: template.data_policy,
    deadline_unix_ms: now + 30000L,
    priority: Background,
    latency_class: Standard,
    resource_ceiling: {
      max_input_units: 128,
      max_output_units: 256,
      max_runtime_ms: 30000L,
      max_accelerator_memory_mib: template.resources.accelerator_memory_mib,
    },
    stream: false,
    output_format: "text",
    trace_token: candidate.assignment_id,
  }
  let result = @async.with_timeout(30000, () => route.runtime.invoke(request))
  guard result.artifact_digest == candidate.artifact_digest &&
    verified_candidate_output(result.output) else {
    raise Failure("candidate answer incomplete or incorrect")
  }
  instance_id
}

///|
async fn ApiService::company_model_action(
  self : ApiService,
  service_id : String,
  action : String,
  body : String,
  actor : String,
) -> Unit {
  if action == "prepare" {
    let request : CompanyModelPreparation = @json.from_json(@json.parse(body))
    ignore(self.company_model_prepare(service_id, request, actor))
    return
  }
  guard self.deployment_store is Some(store) &&
    store.service(service_id) is Some(service) &&
    service.reserves_company_node() &&
    store.company_model_rollout(service_id) is Some(rollout) &&
    rollout.candidate is Some(candidate) else {
    raise Failure("no candidate")
  }
  // Bind every mutation to the candidate the administrator actually saw.
  guard @json.parse(body) is { "candidate_ref": String(expected), .. } &&
    expected == company_candidate_ref(service_id, candidate) else {
    raise Failure("candidate changed")
  }
  let proof = if action == "verify" {
    guard store.template(candidate.template) is Some(template) else {
      raise Failure("candidate template unavailable")
    }
    Some(self.company_model_verify(service, candidate, template))
  } else {
    candidate.verified_instance_id
  }
  self.resource_mutex.acquire()
  defer self.resource_mutex.release()
  guard store.company_model_rollout(service_id) == Some(rollout) else {
    raise Failure("candidate changed")
  }
  let next = match action {
    "verify" | "promote" => {
      guard proof is Some(instance_id) &&
        self.company_revision_route(service, candidate) is Some((_, current)) &&
        current == instance_id else {
        raise Failure("candidate instance has not passed inference")
      }
      if action == "verify" {
        {
          ..rollout,
          candidate: Some({ ..candidate, verified_instance_id: proof, }),
        }
      } else {
        {
          ..rollout,
          active: Some(candidate),
          candidate: None,
          retiring: rollout.active,
        }
      }
    }
    "discard" => {
      if self.store.assignment(candidate.assignment_id) is Some(assignment) {
        self.remove_deployment_assignments(assignment.deployment_id)
      } else {
        self.retire_assignment_service(candidate.assignment_id)
      }
      { ..rollout, candidate: None, }
    }
    _ => raise Failure("unknown candidate action")
  }
  store.save_company_model_rollout(Some(rollout), next)
  self.operator_audit_as(
    actor,
    "company-model." + action,
    service_id,
    "\{candidate.assignment_id}:\{action}:\{@async.now()}",
  )
}

///|
async fn ApiService::company_rollout_view(
  self : ApiService,
  service : @deployment.ModelServiceInstance,
  store : @deployment_store.FileDeploymentStore,
  include_impact~ : Bool = true,
) -> Json {
  let rollout = store.company_model_rollout(service.service_id)
  let candidate = rollout.bind(value => value.candidate)
  let active = rollout.bind(value => value.active)
  let candidate_state = match candidate {
    Some(revision) =>
      match self.company_revision_route(service, revision) {
        Some((_, instance_id)) if revision.verified_instance_id ==
          Some(instance_id) => "Verified"
        Some(_) => "ReadyForTest"
        None =>
          if @async.now() - revision.created_unix_ms >
            model_service_progress_window_ms {
            "Delayed"
          } else {
            "Starting"
          }
      }
    None => "Empty"
  }
  let templates = []
  let catalog = if candidate is None { store.templates() } else { [] }
  for template in catalog {
    if template.capability == TextGenerate &&
      self.company_alias_approved(
        template.model_selector,
        template.artifact.digest,
      ) &&
      !self.is_hosted_model(template.model_selector) {
      templates.push(template)
    }
  }
  let claims = store.services()
  let previews = if templates.is_empty() {
    Map([])
  } else {
    self.company_placement_previews(service, templates, claims)
  }
  let occupied = service.node_ids.filter(node => {
    claims.any(current => {
      current.holds_resources() && current.node_ids.contains(node)
    })
  })
  let active_model = active.map_or(service.model_alias, revision => {
    revision.model_alias
  })
  let impact = if !include_impact {
    ({} : Json)
  } else {
    match candidate {
      Some(revision) if candidate_state == "Verified" =>
        self.company_impact(service, active_model, [revision.model_alias])
      Some(_) => ({} : Json)
      None =>
        self.company_impact(
          service,
          active_model,
          templates.map(t => t.model_selector),
        )
    }
  }
  {
    "impact": impact,
    "service_id": Json(service.service_id),
    "node_ids": Json(service.node_ids),
    "occupied": Json(occupied),
    "retiring": Json(
      rollout.map_or(false, current => {
        current.retiring is Some(_) ||
        current.restore_requested_unix_ms is Some(_)
      }),
    ),
    "can_restore": Json(self.restorable_company_binding(service)),
    "active_model": Json(active_model),
    "candidate": candidate.map_or(Json::null(), revision => {
      (
        {
          "candidate_ref": Json(
            company_candidate_ref(service.service_id, revision),
          ),
          "model_alias": Json(revision.model_alias),
          "node_id": Json(revision.node_id),
          "created_unix_ms": Json(revision.created_unix_ms),
        } : Json)
    }),
    "candidate_state": Json(candidate_state),
    "templates": Json(
      templates.map(template => {
        (
          {
            "template_id": Json(template.template_id),
            "version": Json(template.version),
            "model_alias": Json(template.model_selector),
            "targets": Json(
              previews
              .get((template.template_id, template.version))
              .unwrap_or([]),
            ),
            "memory_mib": Json(template.resources.accelerator_memory_mib),
            "artifact_bytes": Json(template.artifact.size_bytes),
          } : Json)
      }),
    ),
  }
}

///|
async fn ApiService::company_active_models(
  self : ApiService,
  tenant_ref : String,
  organization_id : String,
) -> Array[(@deployment.ModelServiceInstance, @deployment.CompanyModelRevision)] {
  let models = []
  guard tenant_ref != "" &&
    organization_id != "" &&
    self.deployment_store is Some(store) else {
    return models
  }
  for rollout in store.company_model_rollouts() {
    if rollout.active is Some(revision) &&
      store.service(rollout.service_id) is Some(service) &&
      service.reserves_company_node() &&
      service.owner.tenant_ref == tenant_ref &&
      service.owner.organization_id == organization_id {
      models.push((service, revision))
    }
  }
  models
}

///|
async fn ApiService::company_inference_service(
  self : ApiService,
  authority : @access.ApiAuthorization,
  model : String,
) -> (ApiService, HttpReply?) {
  if self.delivery_key_binding(authority.key_id) is Some(_) ||
    (
      self.machine_commerce_store is Some(commerce) &&
      commerce.order_for_access_key(authority.key_id) is Some(_)
    ) {
    return (self, None)
  }
  for
    (service, revision) in self.company_active_models(
      authority.tenant_ref,
      authority.organization_id,
    ) {
    if revision.model_alias == model {
      guard self.company_revision_route(service, revision) is Some((route, _)) else {
        return (
          self,
          Some(
            api_error(
              503, "CompanyModelUnavailable", "the company model is not serving",
              true,
            ),
          ),
        )
      }
      return ({ ..self, external_text_route: Some(route), }, None)
    }
    if service.model_alias == model {
      return (
        self,
        Some(
          api_error(
            404, "CompanyModelReplaced", "the company model was replaced", false,
          ),
        ),
      )
    }
  }
  if self.shared_trial_authorized_key(authority, model) is Some(offering) &&
    self.managed_shared_trial_operation(offering.node_id, model=Some(model))
    is Some(operation) {
    guard self.managed_shared_trial_route(offering, operation) is Some(route) else {
      return (
        self,
        Some(
          api_error(
            503, "SharedTrialModelUnavailable", "the shared trial model is not serving",
            true,
          ),
        ),
      )
    }
    return ({ ..self, shared_trial_text_route: Some(route), }, None)
  }
  (self, None)
}

///|
fn company_candidate_ref(
  service_id : String,
  candidate : @deployment.CompanyModelRevision,
) -> String {
  provider_request_digest(service_id, candidate.assignment_id)
}
