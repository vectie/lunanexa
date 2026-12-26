///|
/// A deployment-owned, organization-scoped description of shared trial
/// capacity. It does not reserve a node. Text offerings authorize unlimited
/// organization-scoped keys only while the exact trial model binding remains.
#derive(FromJson)
pub(all) struct SharedTrialOffering {
  organization_id : String
  tenant_ref : String
  node_id : String
  node_label : String
  model_alias : String
  model_name : String
  kind : String
  health_url : String
  public_url : String
}

///|
pub extend SharedTrialOffering with FromJson::{from_json}

///|
fn shared_trial_offering_visible(
  offering : SharedTrialOffering,
  organization_id : String,
  tenant_ref : String,
) -> Bool {
  offering.organization_id == organization_id &&
  offering.tenant_ref == tenant_ref
}

///|
async fn ApiService::managed_shared_trial_operation(
  self : ApiService,
  node : String,
  model~ : String? = None,
) -> @deployment.DeploymentOperation? {
  guard self.company_text_runtime_route is Some(_) &&
    self.deployment_store is Some(store) else {
    return None
  }
  let mut selected : @deployment.DeploymentOperation? = None
  for operation in store.operations() {
    if operation.plan.intent.target_node_id == Some(node) &&
      operation.plan.template is Some(template) &&
      template.capability == TextGenerate &&
      operation.plan.replicas is [replica] &&
      replica.node_id == node &&
      model.map_or(operation.state == Ready, value => {
        value == template.model_selector
      }) &&
      selected.map_or(true, previous => {
        operation.created_unix_ms > previous.created_unix_ms
      }) {
      selected = Some(operation)
    }
  }
  selected
}

///|
async fn ApiService::managed_shared_trial_route(
  self : ApiService,
  offering : SharedTrialOffering,
  operation : @deployment.DeploymentOperation,
) -> ExternalTextRoute? {
  if offering.kind != "Text" {
    return None
  }
  self.managed_public_text_route(
    offering.node_id,
    offering.tenant_ref,
    operation,
  )
}

///|
async fn ApiService::managed_public_text_route(
  self : ApiService,
  node_id : String,
  tenant_ref : String,
  operation : @deployment.DeploymentOperation,
) -> ExternalTextRoute? {
  let now = @async.now()
  guard operation.state == Ready &&
    self.company_text_runtime_route is Some(policy) &&
    self.shared_trial_node_online(node_id, now) &&
    self.deployment_store is Some(store) &&
    operation.plan.template is Some(template) &&
    template.capability == TextGenerate &&
    operation.assignment_ids is [id] &&
    store.service(id) is Some(instance) &&
    instance.desired_running &&
    instance.owner.tenant_ref == "" &&
    instance.owner.organization_id == "" &&
    self.store.assignment(id) is Some(assignment) &&
    assignment.reservation is None &&
    assignment.node_id == node_id &&
    assignment.deployment_id == operation.deployment_id &&
    assignment.controller_epoch == self.store.controller_epoch() &&
    assignment.artifact.digest == template.artifact.digest &&
    assignment.runtime == template.runtime else {
    return None
  }
  self
  .attested_text_assignment_route(
    policy,
    assignment,
    tenant_ref,
    template.model_selector,
    now,
  )
  .map(value => { ..value.0, revision: Some(public_release(operation)), })
}

///|
async fn ApiService::shared_trial_text_offering(
  self : ApiService,
  organization_id : String,
  tenant_ref : String,
  model_alias : String,
) -> SharedTrialOffering? {
  for offering in self.shared_trial_offerings {
    guard offering.kind == "Text" &&
      shared_trial_offering_visible(offering, organization_id, tenant_ref) else {
      continue
    }
    if self.managed_shared_trial_operation(offering.node_id) is Some(operation) &&
      operation.plan.template is Some(template) {
      if template.model_selector != model_alias {
        continue
      }
      return Some({
        ..offering,
        model_alias,
        model_name: template.display_name,
      })
    }
    if offering.model_alias == model_alias {
      return Some(offering)
    }
  }
  None
}

///|
async fn ApiService::shared_trial_text_key_scope(
  self : ApiService,
  organization_id : String,
  tenant_ref : String,
  models : Array[String],
) -> Bool {
  for model in models {
    if self.shared_trial_text_offering(organization_id, tenant_ref, model)
      is None {
      return false
    }
  }
  !models.is_empty()
}

///|
/// Each explicitly selected model must be covered by one of the current
/// organization grants. A shared offering does not grant company access.
async fn ApiService::unmetered_company_key_scope(
  self : ApiService,
  organization_id : String,
  tenant_ref : String,
  models : Array[String],
  private_access~ : Bool,
  company_models~ : Array[String],
  subject~ : String = "",
) -> Bool {
  for model in models {
    if private_access &&
      (
        self.private_model_key_scope(tenant_ref, [model], company_models~) ||
        private_chat_allowed(tenant_ref, organization_id, subject, model)
      ) {
      continue
    }
    if self.shared_trial_text_offering(organization_id, tenant_ref, model)
      is None {
      return false
    }
  }
  !models.is_empty()
}

///|
fn shared_trial_node_matches(
  offering : SharedTrialOffering?,
  node_id : String,
) -> Bool {
  offering.map_or(true, value => value.node_id == node_id)
}

///|
async fn ApiService::shared_trial_grant(
  self : ApiService,
  authority : @access.ApiAuthorization,
  model_alias : String,
) -> SharedTrialOffering? {
  let access_key = match self.access_store {
    Some(access) =>
      access
      .credential(authority.key_id)
      .filter(key => {
        key.tenant_ref == authority.tenant_ref &&
        key.subject_ref == authority.subject_ref
      })
      .map(key => key.public_view())
    None => None
  }
  let handoff_key = match self.client_handoff_store {
    Some(handoffs) =>
      handoffs.snapshot().credentials
      .iter()
      .find_first(key => {
        key.key_id == authority.key_id &&
        key.tenant_ref == authority.tenant_ref &&
        key.subject_ref == authority.subject_ref &&
        key.organization_id == Some(authority.organization_id) &&
        key.maximum_requests == 0L
      })
    None => None
  }
  if access_key is Some(key) &&
    key.maximum_requests == 0L &&
    key.organization_id == Some(authority.organization_id) &&
    key.project_id == Some(authority.project_id) &&
    key.allowed_models.contains(model_alias) {
    return self.shared_trial_text_offering(
      authority.organization_id,
      authority.tenant_ref,
      model_alias,
    )
  }
  if handoff_key is Some(key) &&
    key.allowed_models.contains(model_alias) &&
    self.client_text_scope(
      authority.organization_id,
      authority.tenant_ref,
      authority.subject_ref,
      key.client_id,
      key.allowed_models,
    ) {
    return self.shared_trial_text_offering(
      authority.organization_id,
      authority.tenant_ref,
      model_alias,
    )
  }
  None
}

///|
async fn ApiService::shared_trial_node_online(
  self : ApiService,
  node_id : String,
  _request_started_unix_ms : Int64,
) -> Bool {
  let heartbeats = self.store.heartbeats()
  // Membership/contract reads can span a new heartbeat. Compare this snapshot
  // with its observation time, not with the older request start time.
  let now = @async.now()
  heartbeats.any(heartbeat => {
    heartbeat.node_id == node_id &&
    heartbeat.state == Active &&
    // These signed heartbeats already passed admission's replay-window check.
    // Use that same clock-skew bound rather than declaring an accepted node
    // offline whenever its clock is a few seconds ahead of the controller.
    heartbeat.timestamp_unix_ms <=
    now + self.global_settings.control_timing.heartbeat_replay_window_ms &&
    now - heartbeat.timestamp_unix_ms <=
    self.global_settings.control_timing.heartbeat_timeout_ms &&
    heartbeat.inventory.labels.get(machine_usage_pool_label) == Some("trial")
  })
}

///|
pub fn ApiService::with_shared_trial_offerings(
  self : ApiService,
  offerings : Array[SharedTrialOffering],
) -> ApiService raise {
  let seen : Map[String, Unit] = Map([])
  let text_models : Map[String, Unit] = Map([])
  for offering in offerings {
    let identity = "\{offering.organization_id}|\{offering.node_id}"
    let text_identity = "\{offering.organization_id}|\{offering.tenant_ref}|\{offering.model_alias}"
    if offering.organization_id == "" ||
      offering.tenant_ref == "" ||
      offering.node_id == "" ||
      offering.node_label == "" ||
      offering.model_alias == "" ||
      offering.model_name == "" ||
      !["Video", "Text"].contains(offering.kind) ||
      (
        offering.kind == "Text" &&
        !@contracts.valid_identifier(offering.model_alias)
      ) ||
      !offering.health_url.has_prefix("http://") ||
      !offering.public_url.has_prefix("https://") ||
      seen.contains(identity) ||
      (offering.kind == "Text" && text_models.contains(text_identity)) {
      raise Failure::Failure("invalid shared trial offering configuration")
    }
    seen[identity] = ()
    if offering.kind == "Text" {
      text_models[text_identity] = ()
    }
  }
  { ..self, shared_trial_offerings: offerings, }
}

///|
async fn ApiService::shared_trial_offering_view(
  self : ApiService,
  offering : SharedTrialOffering,
  now : Int64,
  limits~ : (Int32, Int32)? = None,
) -> Json {
  let node_online = self.shared_trial_node_online(offering.node_id, now)
  let operation = if offering.kind == "Text" {
    self.managed_shared_trial_operation(offering.node_id)
  } else {
    None
  }
  let mut context = None
  let mut features = text_features
  let (model_alias, model_name, service_responding) = if operation
    is Some(operation) &&
    operation.plan.template is Some(template) {
    let ready = if node_online &&
      self.managed_shared_trial_route(offering, operation) is Some(route) {
      let (ready, window) = self.observe_model_status(
        route,
        operation.deployment_id,
      )
      context = window
      if ready {
        features = verified_features(self.recipe_evidence, template)
      }
      ready
    } else {
      false
    }
    (template.model_selector, template.display_name, ready)
  } else {
    let ready = node_online &&
      (try
        @async.with_timeout(2000, () => {
          let (response, _) = @http.get(offering.health_url)
          response.code == 200
        })
      catch {
        _ => false
      } noraise {
        value => value
      })
    (offering.model_alias, offering.model_name, ready)
  }
  add_connection_profile(
    {
      "node_id": offering.node_id,
      "node_label": offering.node_label,
      "model_alias": model_alias,
      "model_name": model_name,
      "kind": offering.kind,
      "node_online": node_online,
      "service_responding": service_responding,
      "public_url": offering.public_url,
      "shared": true,
      "request_limit": "none",
    },
    limits,
    features,
    context,
    revision=operation.map(public_release),
  )
}
