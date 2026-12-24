///|
/// Deployment-owned runtime binding supplied by the host, never by a browser.
#derive(FromJson)
priv struct AdoptedModelService {
  service_id : String
  model_alias : String
  artifact_digest : String
  owner : @deployment.ServiceOwner
  node_ids : Array[String]
  runtime_kind : @deployment.ServiceRuntimeKind
  binding_ref : String
}

///|
fn runtime_state(raw : String) -> @deployment.ServiceRuntimeState {
  match raw {
    "Running" => Running
    "Stopped" => Stopped
    "Partial" => Partial
    _ => Unknown
  }
}

///|
/// All lifecycle writers hold resource_mutex while checking and committing.
/// Reservations remain the authority for company delivery budgets.
async fn ApiService::check_service_reservations(
  self : ApiService,
  candidate : @deployment.ModelServiceInstance,
) -> Unit {
  let now = @async.now()
  for node in candidate.node_ids {
    if self.exclusive_lease_store is Some(leases) &&
      leases.node_blocks_managed_placement(node) {
      raise @deployment.DeploymentError::InvalidState(
        "node belongs to an exclusive lease",
      )
    }
    if self.scheduler is Some(scheduler) && scheduler.node_is_reserved(node) {
      guard candidate.owner.reservation_id is Some(id) &&
        scheduler.node_reservation(id) is Some(reservation) &&
        reservation.state == Reserved &&
        reservation.request.tenant_ref == candidate.owner.tenant_ref &&
        reservation.request.organization_id == candidate.owner.organization_id &&
        reservation.request.node_ids.contains(node) &&
        reservation.request.starts_unix_ms <= now &&
        reservation.request.expires_unix_ms > now else {
        raise @deployment.DeploymentError::InvalidState(
          "node belongs to another resource reservation",
        )
      }
    } else if candidate.owner.reservation_id is Some(_) {
      raise @deployment.DeploymentError::InvalidState(
        "service reservation is unavailable",
      )
    }
  }
}

///|
async fn ApiService::check_service_resources(
  self : ApiService,
  candidate : @deployment.ModelServiceInstance,
) -> Unit {
  self.check_service_reservations(candidate)
  if self.deployment_store is Some(store) {
    for current in store.services() {
      if @deployment.service_conflicts(candidate, current) {
        raise @deployment.DeploymentError::InvalidState(
          "node belongs to another model service",
        )
      }
    }
  }
}

///|
async fn ApiService::node_has_service_allocation(
  self : ApiService,
  node : String,
) -> Bool {
  match self.deployment_store {
    Some(store) =>
      store
      .services()
      .any(s => {
        s.node_ids.contains(node) &&
        (s.holds_resources() || s.reserves_company_node())
      })
    None => false
  }
}

///|
async fn ApiService::register_assignment_service(
  self : ApiService,
  assignment : @contracts.DesiredAssignment,
  owner : @deployment.ServiceOwner,
) -> Unit {
  // Cache preparation does not create a model runtime or reserve GPU capacity.
  if assignment.runtime.name == "lunanexa-artifact-preparation" {
    return
  }
  let value : @deployment.ModelServiceInstance = {
    service_id: assignment.assignment_id,
    model_alias: assignment.deployment_id,
    artifact_digest: assignment.artifact.digest,
    owner,
    node_ids: [assignment.node_id],
    runtime_kind: NodeAssignment,
    binding_ref: assignment.assignment_id,
    // Shared placement is available only inside an explicit company budget.
    // Platform deployments claim the whole node, including while pending.
    exclusive: owner.reservation_id is None,
    generation: 1L,
    desired_running: true,
    observed: Unknown,
    updated_unix_ms: @async.now(),
  }
  self.check_service_resources(value)
  if self.deployment_store is Some(store) {
    store.adopt_service(value)
    let current = store.service(value.service_id).unwrap()
    if !current.desired_running {
      ignore(
        store.set_service_desired(
          current.service_id,
          current.generation,
          true,
          @async.now(),
        ),
      )
    }
  }
}

///|
async fn ApiService::retire_assignment_service(
  self : ApiService,
  id : String,
) -> Unit {
  if self.deployment_store is Some(store) &&
    store.service(id) is Some(current) &&
    current.desired_running {
    ignore(
      store.set_service_desired(id, current.generation, false, @async.now()),
    )
  }
}

///|
fn assignment_service_observation(
  instance : @deployment.ModelServiceInstance,
  assignment : @contracts.DesiredAssignment?,
  heartbeat : @contracts.NodeHeartbeat?,
  now : Int64,
  timing : @settings.ControlTimingSettings,
) -> @deployment.ServiceRuntimeState {
  if assignment is None &&
    !instance.desired_running &&
    instance.observed == Stopped {
    // Termination was already established. An idle node can stop reporting
    // later, and a new assignment can legitimately reuse its deployment name.
    return Stopped
  }
  guard heartbeat is Some(heartbeat) &&
    event_heartbeat_time_blocker(heartbeat.timestamp_unix_ms, now, timing)
    is None else {
    return Unknown
  }
  match assignment {
    Some(assignment) if heartbeat.controller_epoch ==
      assignment.controller_epoch &&
      heartbeat.observed_generation >= assignment.generation &&
      heartbeat.running_deployments.contains(assignment.deployment_id) =>
      Running
    None if !instance.desired_running &&
      heartbeat.timestamp_unix_ms >= instance.updated_unix_ms &&
      heartbeat.timestamp_unix_ms <= now &&
      !heartbeat.running_deployments.contains(instance.model_alias) => Stopped
    _ => Unknown
  }
}

///|
/// Recover unchanged public assignments and observe services without replaying user actions.
pub async fn ApiService::reconcile_model_services(self : ApiService) -> Unit {
  guard self.deployment_store is Some(store) else { return }
  let (assignments, instances) = {
    self.resource_mutex.acquire()
    defer self.resource_mutex.release()
    let assignments = self.store.assignments()
    let epoch = self.store.controller_epoch()
    for i, assignment in assignments {
      if assignment.controller_epoch < epoch {
        assignments[i] = self.recover_public_assignment_locked(
          assignment, epoch,
        ) catch {
          _ => assignment
        }
      }
    }
    let company_rollouts = store.company_model_rollouts()
    for rollout in company_rollouts {
      if store.service(rollout.service_id) is Some(service) &&
        service.reserves_company_node() {
        if rollout.retiring is Some(revision) {
          try {
            self.retire_company_revision(revision)
            if rollout.restore_requested_unix_ms is None {
              store.save_company_model_rollout(Some(rollout), {
                ..rollout,
                retiring: None,
              })
            }
          } catch {
            _ => ()
          }
        }
        if rollout.active is Some(revision) {
          self.reconcile_company_model_assignment(service, revision, true) catch {
            _ => ()
          }
        }
        if rollout.candidate is Some(revision) {
          self.reconcile_company_model_assignment(service, revision, false) catch {
            _ => ()
          }
        }
      }
    }
    let assignment_by_id = Map::from_array(
      assignments.map(assignment => (assignment.assignment_id, assignment)),
    )
    for assignment in assignments {
      let fixed_company = assignment.reservation is None &&
        company_rollouts.any(rollout => {
          [rollout.active, rollout.candidate, rollout.retiring].any(revision => {
            revision.map_or(false, revision => {
              revision.assignment_ids().contains(assignment.assignment_id)
            })
          })
        })
      if store.service(assignment.assignment_id) is Some(instance) &&
        instance.runtime_kind == NodeAssignment &&
        instance.binding_ref == assignment.assignment_id &&
        instance.node_ids == [assignment.node_id] &&
        (
          fixed_company ||
          (
            instance.owner.reservation_id ==
            assignment.reservation.map(value => value.reservation_id) &&
            instance.owner.tenant_ref ==
            assignment.reservation.map_or("", value => value.tenant_ref)
          )
        ) {
        // Already-published work must remain observable during drain. New
        // publication still checks reservation, ownership and conflicts.
        // Do not undo a durable stop if assignment removal was interrupted.
        continue
      }
      let owner : @deployment.ServiceOwner = match
        (assignment.reservation, self.scheduler) {
        (Some(authority), Some(scheduler)) => {
          guard scheduler.node_reservation(authority.reservation_id) is Some(r) else {
            continue
          }
          {
            tenant_ref: r.request.tenant_ref,
            organization_id: r.request.organization_id,
            reservation_id: Some(authority.reservation_id),
          }
        }
        _ => { tenant_ref: "", organization_id: "", reservation_id: None, }
      }
      self.register_assignment_service(assignment, owner)
    }
    for instance in store.services() {
      if instance.runtime_kind == NodeAssignment &&
        instance.desired_running &&
        !assignment_by_id.contains(instance.binding_ref) {
        self.retire_assignment_service(instance.service_id)
      }
    }
    (assignment_by_id, store.services())
  }
  let heartbeats = Map::from_array(
    self.store.heartbeats().map(heartbeat => (heartbeat.node_id, heartbeat)),
  )
  // Read-only adapter calls never hold global resource admission hostage.
  // Generation guards discard an observation overtaken by a new intent.
  for instance in instances {
    let observed : @deployment.ServiceRuntimeState = if instance.runtime_kind ==
      NodeAssignment {
      assignment_service_observation(
        instance,
        assignments.get(instance.binding_ref),
        instance.node_ids.get(0).bind(node => heartbeats.get(node)),
        @async.now(),
        self.global_settings.control_timing,
      )
    } else {
      runtime_state(
        self.observe_service_binding(
          instance.runtime_kind,
          instance.binding_ref,
        ) catch {
          _ => "Unknown"
        },
      )
    }
    try
      store.observe_service(
        instance.service_id,
        instance.generation,
        observed,
        @async.now(),
      )
    catch {
      @deployment.DeploymentError::InvalidState(_) => ()
      error => raise error
    } noraise {
      _ => {
        // External routes wait for the existing endpoint readiness probe.
        let ready = observed == Running &&
          !self.external_text_route.map_or(false, route => {
            route.service_scope_matches(instance)
          })
        ignore(self.model_service_transition({ ..instance, observed, }, ready))
      }
    }
  }
  for rollout in store.company_model_rollouts() {
    if rollout.restore_requested_unix_ms is Some(requested) &&
      rollout.retiring is Some(revision) &&
      self.company_revision_stopped(store, revision) {
      ignore(
        self.apply_model_service_action(
          rollout.service_id,
          "start",
          restore_request=requested,
        ),
      ) catch {
        _ => ()
      }
    }
  }
}

///|
pub fn ApiService::with_runtime_controls(
  self : ApiService,
  controls : Map[String, async (String) -> String],
) -> ApiService {
  { ..self, runtime_controls: controls, }
}

///|
pub async fn ApiService::adopt_model_services_json(
  self : ApiService,
  raw : String?,
) -> ApiService {
  guard raw is Some(raw) else { return self }
  guard self.deployment_store is Some(store) else {
    raise Failure("model service deployment store unavailable")
  }
  let bindings : Array[AdoptedModelService] = @json.from_json(@json.parse(raw))
  self.resource_mutex.acquire()
  defer self.resource_mutex.release()
  for binding in bindings {
    guard binding.runtime_kind != NodeAssignment &&
      (binding.owner.tenant_ref == "") == (binding.owner.organization_id == "") &&
      @contracts.valid_identifier(binding.service_id) &&
      @contracts.valid_identifier(binding.model_alias) &&
      binding.node_ids.length() > 0 &&
      binding.node_ids.all(n => @contracts.valid_identifier(n)) else {
      raise Failure("invalid adopted model service binding")
    }
    // A restart never issues start/stop. Status failure holds an unknown claim.
    let observed = runtime_state(
      self.observe_service_binding(binding.runtime_kind, binding.binding_ref) catch {
        _ => "Unknown"
      },
    )
    let value : @deployment.ModelServiceInstance = {
      service_id: binding.service_id,
      model_alias: binding.model_alias,
      artifact_digest: binding.artifact_digest,
      owner: binding.owner,
      node_ids: binding.node_ids,
      runtime_kind: binding.runtime_kind,
      binding_ref: binding.binding_ref,
      exclusive: true,
      generation: 1L,
      desired_running: observed != Stopped,
      observed,
      updated_unix_ms: @async.now(),
    }
    if store.service(value.service_id) is None {
      // Stopped platform bindings can coexist with another owner's allocation;
      // only a later start may acquire that resource.
      if value.holds_resources() {
        self.check_service_resources(value)
      }
      store.adopt_service(value)
    } else {
      store.adopt_service(value)
      let current = store.service(value.service_id).unwrap()
      store.observe_service(
        current.service_id,
        current.generation,
        observed,
        @async.now(),
      )
    }
  }
  self
}

///|
async fn ApiService::observe_service_binding(
  self : ApiService,
  kind : @deployment.ServiceRuntimeKind,
  binding : String,
) -> String {
  guard kind != NodeAssignment else {
    raise Failure("assignment observation uses node receipts")
  }
  guard self.runtime_controls.get(binding) is Some(control) else {
    raise Failure("runtime adapter unavailable")
  }
  // Startup adopts existing instances using the same bounded read as the
  // periodic reconciler. An unreachable adapter must not stall startup.
  @async.with_timeout(5000, () => control("status"))
}

///|
// Use the existing process-group control window, distinct from readiness.
let model_service_control_timeout_ms : Int32 = 150000

///|
async fn ApiService::apply_model_service_action(
  self : ApiService,
  id : String,
  action : String,
  control_timeout_ms~ : Int32 = model_service_control_timeout_ms,
  restore_request? : Int64,
) -> @deployment.ModelServiceInstance {
  guard self.deployment_store is Some(store) &&
    store.service(id) is Some(current) else {
    raise @deployment.DeploymentError::InvalidState("model service not found")
  }
  guard action == "start" || action == "stop" else {
    raise Failure("unsupported model service action")
  }
  self.resource_mutex.acquire()
  defer self.resource_mutex.release()
  // Always re-read after acquiring the resource lock.
  let current = store.service(current.service_id).unwrap()
  guard current.runtime_kind != NodeAssignment else {
    raise Failure(
      "use the deployment operation for signed assignment lifecycle",
    )
  }
  let rollout = store.company_model_rollout(id)
  if rollout is Some({ active: Some(_), .. }) {
    raise Failure("the company model is managed by its rollout")
  }
  if restore_request is Some(requested) {
    guard action == "start" &&
      rollout is Some(restore) &&
      restore.restore_requested_unix_ms == Some(requested) &&
      restore.retiring is Some(revision) &&
      self.company_revision_stopped(store, revision) else {
      fail("the previous workload is still retiring")
    }
    if current.desired_running {
      // A restart may interrupt dispatch after durable intent was written.
      // Reconciliation observes the result and leaves retry to the owner.
      store.save_company_model_rollout(rollout, {
        ..restore,
        retiring: None,
        cutover: restored_cutover(restore, current),
        restore_requested_unix_ms: None,
      })
      return current
    }
  } else if rollout is Some({ restore_requested_unix_ms: Some(_), .. }) {
    fail("company model restore is in progress")
  }
  let kind : @deployment.ServiceTransitionKind = if action == "start" {
    Starting
  } else {
    Stopping
  }
  if self.model_service_transitions.get(id) is Some(tracked) &&
    tracked.generation == current.generation &&
    tracked.progress.kind == kind &&
    tracked.progress.is_active(@async.now()) {
    return current
  }
  if action == "start" {
    self.check_service_resources(current)
  }
  let desired = store.set_service_desired(
    id,
    current.generation,
    action == "start",
    @async.now(),
  )
  if restore_request is Some(_) && rollout is Some(restore) {
    store.save_company_model_rollout(rollout, {
      ..restore,
      retiring: None,
      cutover: restored_cutover(restore, desired),
      restore_requested_unix_ms: None,
    })
  }
  errdefer @async.protect_from_cancel(() => {
    store.observe_service(id, desired.generation, Unknown, @async.now())
  })
  guard self.runtime_controls.get(current.binding_ref) is Some(control) else {
    raise Failure("runtime adapter unavailable")
  }
  // A stalled adapter must release the cluster's shared admission lock. The
  // generation-fenced cleanup above retains the claim if dispatch is uncertain.
  let (state, already_satisfied) = @async.with_timeout(control_timeout_ms, () => {
    let before = self.observe_service_binding(
      current.runtime_kind,
      current.binding_ref,
    )
    let already_satisfied = (action == "start" && before == "Running") ||
      (action == "stop" && before == "Stopped")
    (
      if already_satisfied {
        before
      } else {
        control(action)
      },
      already_satisfied,
    )
  })
  let observed = runtime_state(state)
  store.observe_service(id, desired.generation, observed, @async.now())
  guard observed != Unknown else { raise Failure("runtime state unavailable") }
  if !already_satisfied && !(kind == Stopping && observed == Stopped) {
    self.model_service_transitions[id] = {
      generation: desired.generation,
      progress: {
        kind,
        deadline_unix_ms: @async.now() + model_service_progress_window_ms,
      },
    }
  } else {
    self.model_service_transitions.remove(id)
  }
  store.service(id).unwrap()
}

///|
fn model_services_path(path : String) -> Bool {
  path == "/v1/model-services" ||
  path.has_prefix("/v1/model-services/") ||
  path == "/v1/portal/self/model-services" ||
  path.has_prefix("/v1/portal/self/model-services/")
}

///|
async fn ApiService::handle_model_services(
  self : ApiService,
  verb : ApiMethod,
  path : String,
  headers : Map[String, String],
  body : String,
  allow_asserted_subject : Bool,
) -> HttpReply {
  guard self.deployment_store is Some(store) else {
    return api_error(
      503, "ServiceUnavailable", "deployment store unavailable", true,
    )
  }
  let customer = path.has_prefix("/v1/portal/")
  let prefix = if customer {
    "/v1/portal/self/model-services"
  } else {
    "/v1/model-services"
  }
  let mut tenant : String? = None
  let mut organization : String? = None
  let mut can_manage = false
  let mut actor = ""
  let mut client_subject = ""
  if customer {
    guard self.portal_store is Some(portal) &&
      self.portal_subject(headers, allow_asserted_subject) is Some(subject) else {
      return api_error(
        401, "Unauthenticated", "enterprise sign-in is required", false,
      )
    }
    let view = portal_view_for_request(portal, subject, headers) catch {
      error => return portal_error_reply(error)
    }
    tenant = Some(view.membership.tenant_ref)
    organization = Some(view.membership.organization_id)
    can_manage = view.membership.roles.contains(OrganizationAdministrator)
    client_subject = subject
    actor = "portal:" + subject
  } else {
    if !self.operator_authorized(headers) {
      return api_error(
        401, "Unauthenticated", "operator authority required", false,
      )
    }
    can_manage = true
    actor = self.operator_identity(headers).unwrap()
  }
  let visible = store
    .services()
    .filter(s => {
      !customer ||
      (
      // Personal delivery replicas keep their project/lease-scoped API.
        s.runtime_kind != NodeAssignment &&
        tenant == Some(s.owner.tenant_ref) &&
        organization == Some(s.owner.organization_id)
      )
    })
  if path.has_prefix(prefix + "/") && path.contains("/rollout") {
    let target = path[prefix.length() + 1:].to_owned().split("/").to_array()
    guard target is [id, command] &&
      store.service(id.to_owned()) is Some(service) &&
      service.reserves_company_node() &&
      visible.any(s => s.service_id == service.service_id) &&
      self.company_text_runtime_route is Some(_) else {
      return api_error(
        404, "NotFound", "company model rollout unavailable", false,
      )
    }
    if verb == Get && command == "rollout" && can_manage {
      return json_reply(
        200,
        self.company_rollout_view(service, store, include_impact=customer),
      )
    }
    if !customer || !can_manage {
      return api_error(
        403, "OrganizationAdministratorRequired", "company administrator permission required",
        false,
      )
    }
    if verb == Post && command == "rollout:restore" {
      let payload = @json.parse(body) catch { _ => Json::null() }
      guard payload is { "expected_model": String(model), .. } else {
        return api_error(
          400, "InvalidRequest", "the displayed model is required", false,
        )
      }
      guard payload is { "expected_revision": String(revision), .. } else {
        return api_error(
          409, "CompanyRolloutConflict", "refresh the current release before restoring",
          false,
        )
      }
      self.request_company_model_restore(
        service.service_id,
        model,
        revision,
        actor,
      ) catch {
        _ =>
          return api_error(
            409, "CompanyRolloutConflict", "the release changed. Review the current model before restoring",
            false,
          )
      }
      return json_reply(
        202,
        self.model_service_portal_view(service, can_manage),
      )
    }
    let action = match command {
      "rollout:prepare" => "prepare"
      "rollout:verify" => "verify"
      "rollout:promote" => "promote"
      "rollout:discard" => "discard"
      _ => ""
    }
    guard verb == Post && action != "" else {
      return api_error(
        405, "MethodNotAllowed", "unsupported rollout action", false,
      )
    }
    self.company_model_action(service.service_id, action, body, actor) catch {
      _ =>
        return api_error(
          409,
          "CompanyRolloutConflict",
          match action {
            "prepare" =>
              "无法暂存候选。请核对节点在线状态、剩余内存及资源占用，再刷新重试。"
            "verify" => "推理未通过，请等待候选就绪后重试。"
            "promote" => "需要先验证当前候选实例的推理。"
            _ => "候选状态已变更，请刷新后重试。"
          },
          true,
        )
    }
    return json_reply(200, self.company_rollout_view(service, store))
  }
  if verb == Get && path == prefix {
    return if customer {
      let limits = self.client_limits(client_subject, tenant.unwrap_or(""))
      let services = [
        for s in visible => {
          self.model_service_portal_view(s, can_manage, limits~)
        }
      ]
      if private_chat_grant() is Some(grant) &&
        grant.allows_subject(
          tenant.unwrap_or(""),
          organization.unwrap_or(""),
          client_subject,
        ) &&
        !services.any(s => {
          s is { "model_alias": String(id), .. } && id == grant.model
        }) &&
        self.private_workspace_authorized(
          grant.tenant_ref,
          client_subject,
          @async.now(),
        ) {
        let budgets = self.global_settings.request_budgets
        services.push(
          grant
          .serving(budgets.openai_max_output_units)
          .portal_model(
            budgets.openai_max_input_units.min(
              budgets.maximum_request_body_bytes,
            ),
          ),
        )
      }
      json_reply(200, Json(services))
    } else {
      json_reply(
        200,
        Json(
          [
            for instance in visible => {
              self.model_service_operator_view(instance)
            }
          ],
        ),
      )
    }
  }
  let action = if path.has_suffix(":start") {
    "start"
  } else if path.has_suffix(":stop") {
    "stop"
  } else {
    ""
  }
  guard path.has_prefix(prefix + "/") &&
    action != "" &&
    path.length() > prefix.length() + action.length() + 2 else {
    return api_error(404, "NotFound", "model service not found", false)
  }
  let id = path[prefix.length() + 1:path.length() - action.length() - 1].to_owned()
  guard visible.any(s => s.service_id == id) else {
    return api_error(404, "NotFound", "model service not found", false)
  }
  if !customer &&
    visible.any(s => s.service_id == id && s.reserves_company_node()) {
    return api_error(
      403, "OrganizationAdministratorRequired", "company administrator permission required",
      false,
    )
  }
  if verb != Post {
    return api_error(
      405, "MethodNotAllowed", "unsupported service action", false,
    )
  }
  if !can_manage {
    return api_error(
      403, "OrganizationAdministratorRequired", "company administrator permission required",
      false,
    )
  }
  let result = self.apply_model_service_action(id, action) catch {
    _ =>
      return api_error(
        409, "ServiceConflict", "资源归属冲突或运行状态尚未确认，请刷新后重试",
        true,
      )
  }
  self.operator_audit_as(
    actor,
    "model-service." + action,
    id,
    "service:\{id}:\{result.generation}",
  )
  json_reply(
    200,
    if customer {
      self.model_service_portal_view(result, can_manage)
    } else {
      self.model_service_operator_view(result)
    },
  )
}

///|
async fn ApiService::model_service_portal_view(
  self : ApiService,
  instance : @deployment.ModelServiceInstance,
  can_manage : Bool,
  limits~ : (Int32, Int32)? = None,
) -> Json {
  let can_switch = can_manage &&
    instance.reserves_company_node() &&
    self.company_text_runtime_route is Some(_)
  if self.deployment_store is Some(store) &&
    store.company_model_rollout(instance.service_id)
    is Some({ restore_requested_unix_ms: Some(requested), .. }) {
    let transition = company_restore_transition(requested)
    return {
      "service_id": Json(instance.service_id),
      "model_alias": Json(instance.model_alias),
      "state": "Stopped",
      "can_stop": false,
      "ready": false,
      "transition": Json(transition),
    }
  }
  if self.deployment_store is Some(store) &&
    store.company_model_rollout(instance.service_id)
    is Some({ active: Some(revision), candidate, retiring, .. }) {
    let (ready, context) = self.company_revision_readiness(instance, revision)
    let released = company_release(revision.assignment_id)
    let restore = can_manage &&
      candidate is None &&
      retiring is None &&
      self.restorable_company_binding(instance)
    return add_connection_profile(
      {
        "service_id": Json(instance.service_id),
        "can_switch": Json(can_switch),
        "model_alias": Json(revision.model_alias),
        "state": if ready {
          "Running"
        } else {
          "Unavailable"
        },
        "can_stop": false,
        "ready": Json(ready),
        "context_window_tokens": Json(context),
        "restore_revision": if restore {
          Json(released)
        } else {
          Json::null()
        },
        "restore_model_alias": if restore {
          Json(instance.model_alias)
        } else {
          Json::null()
        },
      },
      limits,
      if ready && store.template(revision.template) is Some(template) {
        verified_features(self.recipe_evidence, template)
      } else {
        text_features
      },
      context,
      revision=Some(released),
    )
  }
  let (ready, context) = self.model_service_readiness(instance)
  let fields : Map[String, Json] = {
    "service_id": instance.service_id,
    "model_alias": instance.model_alias,
    "state": match instance.observed {
      Running => "Running"
      Stopped => "Stopped"
      Partial => "Partial"
      Unknown => "Unavailable"
    },
    "can_stop": can_manage && instance.runtime_kind != NodeAssignment,
    "can_switch": Json(can_switch),
    "ready": ready,
    "context_window_tokens": Json(context),
  }
  if self.model_service_transition(instance, ready) is Some(transition) {
    fields["transition"] = Json(transition)
  }
  add_connection_profile(
    Json(fields),
    limits,
    text_features,
    context,
    revision=Some(binding_release(instance)),
  )
}

///|
async fn ApiService::model_service_readiness(
  self : ApiService,
  instance : @deployment.ModelServiceInstance,
) -> (Bool, Int32?) {
  if instance.observed != Running {
    return (false, None)
  }
  if self.external_text_route is Some(route) &&
    route.service_scope_matches(instance) {
    if instance.artifact_digest == route.runtime.artifact_digest() {
      self.observe_model_status(
        route,
        instance.service_id + ":" + instance.generation.to_string(),
      )
    } else {
      (false, None)
    }
  } else {
    (true, None)
  }
}

///|
async fn ApiService::model_service_operator_view(
  self : ApiService,
  instance : @deployment.ModelServiceInstance,
) -> Json {
  guard Json(instance) is Object(fields) else {
    fail("expected service object")
  }
  if self.deployment_store is Some(store) &&
    store.company_model_rollout(instance.service_id)
    is Some({ restore_requested_unix_ms: Some(requested), .. }) {
    fields["ready"] = false
    fields["observed"] = "Stopped"
    fields["desired_running"] = true
    fields["transition"] = Json(company_restore_transition(requested))
    return Json(fields)
  }
  if self.deployment_store is Some(store) &&
    store.company_model_rollout(instance.service_id)
    is Some({ active: Some(revision), .. }) {
    let (ready, context) = self.company_revision_readiness(instance, revision)
    fields["context_window_tokens"] = Json(context)
    fields["model_alias"] = Json(revision.model_alias)
    fields["artifact_digest"] = Json(revision.artifact_digest)
    fields["desired_running"] = true
    fields["observed"] = if ready { Json("Running") } else { Json("Unknown") }
    fields["ready"] = Json(ready)
    fields["rollout_active"] = true
    return Json(fields)
  }
  let (ready, _) = self.model_service_readiness(instance)
  fields["ready"] = Json(ready)
  if self.model_service_transition(instance, ready) is Some(transition) {
    fields["transition"] = Json(transition)
  }
  Json(fields)
}

///|
fn company_restore_transition(
  requested : Int64,
) -> @deployment.ServiceTransition {
  {
    kind: Starting,
    deadline_unix_ms: requested + model_service_progress_window_ms,
  }
}
