///|
/// One active member in one project is one integration, across rotated keys.
/// Keep subject and credential identifiers inside the controller.
priv struct RecentIntegration {
  project : String
  grants : Map[String, Unit]
  uncertain : Map[String, Unit]
  mut known : Bool
}

///|
fn recent_integrations(
  usage : Iter[@commercial.UsageObservation],
  organization : String,
  nodes : Array[String],
  calls : Map[String, Unit],
  now : Int64,
) -> Map[(String, String), RecentIntegration] {
  let rows = Map([])
  let since = now - 7L * 86400000L
  for item in usage {
    guard item.organization_id == organization &&
      item.meter == "accelerator-second" &&
      calls.contains(item.workload_id) &&
      item.ended_unix_ms >= since &&
      item.ended_unix_ms <= now &&
      nodes.contains(item.node_id) else {
      continue
    }
    let id = (item.project_id, item.actor_ref)
    if !rows.contains(id) {
      rows[id] = RecentIntegration::{
        project: item.project_id,
        grants: Map([]),
        uncertain: Map([]),
        known: false,
      }
    }
  }
  rows
}

///|
/// A machine may have served several models in one week. Join the admitted
/// client workload to metered company usage before counting any members.
fn recent_model_calls(
  events : Array[@contracts.AuditEvent],
  model : String,
  now : Int64,
) -> Map[String, Unit] {
  let calls = Map([])
  let since = now - 7L * 86400000L
  for event in events {
    guard event.target == model &&
      event.timestamp_unix_ms >= since &&
      event.timestamp_unix_ms <= now &&
      event.correlation_receipt.split(":").to_array() is [kind, id, _] &&
      id.has_prefix("openai-client-") &&
      successful_invocation(event, kind) else {
      continue
    }
    calls[id.to_owned()] = ()
  }
  calls
}

///|
#derive(ToJson)
priv struct ProjectImpact {
  project : String
  mut covered : Int32
  mut missing : Int32
  mut unknown : Int32
}

///|
fn impact_summary(rows : Array[RecentIntegration], model : String) -> Json {
  let projects : Map[String, ProjectImpact] = Map([])
  let mut covered = 0
  let mut missing = 0
  for row in rows {
    let group = projects.get_or_init(row.project, () => {
      project: row.project,
      covered: 0,
      missing: 0,
      unknown: 0,
    })
    if row.grants.contains(model) {
      covered += 1
      group.covered += 1
    } else if row.known && !row.uncertain.contains(model) {
      missing += 1
      group.missing += 1
    } else {
      group.unknown += 1
    }
  }
  let summaries = projects.values().to_array()
  summaries.sort_by((a, b) => a.project.compare(b.project))
  {
    "covered": Json(covered),
    "missing": Json(missing),
    "unknown": Json(rows.length() - covered - missing),
    "projects": Json(summaries),
  }
}

///|
fn RecentIntegration::observe_key(
  self : RecentIntegration,
  key : @access.ApiCredentialView,
  now : Int64,
) -> Bool {
  self.known = true
  key.revoked_unix_ms is None &&
  key.expires_unix_ms > now &&
  key.issued_unix_ms <= now &&
  key.scopes.contains(Inference) &&
  (key.maximum_requests == 0L || key.consumed_requests < key.maximum_requests)
}

///|
/// Advisory key coverage only. Never fetch a secret or reserve quota. Recheck
/// membership and private authority for the keys that intersect active use.
async fn ApiService::company_impact(
  self : ApiService,
  service : @deployment.ModelServiceInstance,
  active_model : String,
  targets : Array[String],
) -> Json {
  guard !targets.is_empty() &&
    self.access_store is Some(access) &&
    self.management_database is Some(_) else {
    return {}
  }
  let org = service.owner.organization_id
  let tenant = service.owner.tenant_ref
  let now = @async.now()
  let calls = recent_model_calls(self.store.audit_events(), active_model, now)
  guard !calls.is_empty() else { return {} }
  let recent = {
    self.commercial_mutex.acquire()
    defer self.commercial_mutex.release()
    recent_integrations(
      self.commercial_store.usage_observations(),
      org,
      service.node_ids,
      calls,
      now,
    )
  }
  guard !recent.is_empty() else { return {} }
  let aliases = self
    .company_active_models(tenant, org)
    .filter_map(pair => {
      if pair.0.service_id == service.service_id {
        None
      } else {
        Some(pair.1.model_alias)
      }
    })
  for key in access.views() {
    guard key.tenant_ref == tenant &&
      key.organization_id == Some(org) &&
      key.project_id is Some(project) &&
      recent.get((project, key.subject_ref)) is Some(row) &&
      row.observe_key(key, now) else {
      continue
    }
    let relevant = key.allowed_models.filter(model => {
      targets.contains(model) &&
      !row.grants.contains(model) &&
      key.model_sources.bind(pins => pins.get(model)) != Some("shared")
    })
    guard !relevant.is_empty() &&
      access.credential(key.key_id) is Some(current) &&
      self.credential_account_active(key.subject_ref) &&
      self.credential_membership_active(
        key.subject_ref,
        tenant,
        org,
        current.membership_id,
      ) &&
      self.commercial_project_exists(org, project) &&
      self.delivery_key_binding(key.key_id) is None else {
      continue
    }
    let private_access = self.private_workspace_key_authorized(
      key.key_id,
      tenant,
      key.subject_ref,
      now,
    )
    for target in relevant {
      if !private_access ||
        aliases.contains(target) ||
        (
          key.maximum_requests == 0L &&
          key.model_sources.bind(pins => pins.get(target)) != Some("company") &&
          self.shared_trial_text_offering(org, tenant, target) is Some(_)
        ) {
        row.uncertain[target] = ()
      } else if key.maximum_requests > 0L ||
        self.unmetered_company_key_scope(
          org,
          tenant,
          key.allowed_models,
          private_access~,
          company_models=aliases + [target],
        ) {
        row.grants[target] = ()
      }
    }
  }
  let rows = recent.values().to_array()
  let result = Map([])
  for target in targets {
    if !result.contains(target) {
      result[target] = impact_summary(rows, target)
    }
  }
  Json::object(result)
}
