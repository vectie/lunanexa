///|
#derive(FromJson)
priv struct AnnouncementIntent {
  announcement_id : String
  tenant_ref : String
  title : String
  body : String
  expires_unix_ms : Int64
}

///|
async fn ApiService::publish_announcement(
  self : ApiService,
  headers : Map[String, String],
  body : String,
  now : Int64,
) -> HttpReply {
  guard self.operator_identity(headers) is Some(operator_id) else {
    return api_error(
      401, "Unauthorized", "operator authorization is required", false,
    )
  }
  let intent : AnnouncementIntent = @json.from_json(@json.parse(body)) catch {
    _ =>
      return api_error(
        400, "InvalidRequest", "valid announcement is required", false,
      )
  }
  guard self.notification_store is Some(store) &&
    self.portal_store is Some(portal) else {
    return api_error(
      503, "Unavailable", "notification authority is unavailable", true,
    )
  }
  if !@contracts.valid_identifier(intent.announcement_id) ||
    !portal.snapshot().memberships.any(membership => {
      membership.active && membership.tenant_ref == intent.tenant_ref
    }) ||
    intent.expires_unix_ms <= now ||
    intent.expires_unix_ms - now > 2592000000L {
    return api_error(
      400, "InvalidRequest", "an active tenant and bounded future expiry are required",
      false,
    )
  }
  let audience = @notifications.NotificationAudience::TenantUsers(
    tenant_ref=intent.tenant_ref,
  )
  let key = "announcement-\{intent.announcement_id}"
  if store.snapshot().records.any(record => {
      record.event.notification_id == key && record.event.audience != audience
    }) {
    return api_error(
      409, "AnnouncementConflict", "announcement identifiers are immutable", false,
    )
  }
  if store.record_by_deduplication_key(key, audience) is Some(existing) {
    if existing.event.parameters.get("title") != Some(intent.title) ||
      existing.event.parameters.get("body") != Some(intent.body) ||
      existing.event.expires_unix_ms != Some(intent.expires_unix_ms) {
      return api_error(
        409, "AnnouncementConflict", "announcement identifiers are immutable", false,
      )
    }
    return json_reply(200, existing.to_json())
  }
  let event : @notifications.NotificationEvent = {
    version: @notifications.contract_version,
    notification_id: key,
    deduplication_key: key,
    source_receipt: "announcement:\{intent.announcement_id}:\{operator_id}",
    topic: Announcement,
    code: "PlatformAnnouncement",
    severity: Information,
    audience,
    title_key: "notifications.PlatformAnnouncement.title",
    body_key: "notifications.PlatformAnnouncement.body",
    parameters: { "title": intent.title, "body": intent.body },
    created_unix_ms: now,
    expires_unix_ms: Some(intent.expires_unix_ms),
  }
  // Existing notification validation permits bounded printable plain text only.
  json_reply(201, store.enqueue(event).to_json()) catch {
    error => notification_error_reply(error)
  }
}

///|
async fn ApiService::trial_summary(self : ApiService, now : Int64) -> Json {
  guard self.account_store is Some(accounts) else {
    return Json((None : String?))
  }
  let trials = accounts.snapshot().trials.unwrap_or([])
  let memberships = match self.portal_store {
    Some(portal) => portal.snapshot().memberships
    None => []
  }
  let account_views = accounts.views()
  let policies = accounts.snapshot().events.unwrap_or([])
  let observations = self.commercial_store.durable_snapshot().commercial.usage_observations
  let usages = self.store.workload_usages()
  let participants : Array[Json] = []
  for trial in trials {
    if !policies.any(p => {
        p.expires_unix_ms == 0L && trial.event_id == Some(p.event_id)
      }) {
      continue
    }
    let person = account_views
      .iter()
      .find_first(a => a.account_id == trial.account_id)
    let seen : Map[String, Unit] = Map([])
    let mut input_units = 0L
    let mut output_units = 0L
    let mut accelerator_ms = 0L
    for o in observations {
      if o.organization_id == trial.organization_id &&
        o.project_id == trial.project_id &&
        person.map_or(false, a => a.subject_ref == o.actor_ref) &&
        !seen.contains(o.workload_id) {
        if usages.get(o.workload_id) is Some(usage) {
          seen[o.workload_id] = ()
          input_units += usage.input_units.to_int64()
          output_units += usage.output_units.to_int64()
          accelerator_ms += usage.accelerator_ms
        }
      }
    }
    participants.push({
      "account_id": trial.account_id,
      "display_name": person
      .map(a => a.display_name)
      .unwrap_or(trial.account_id),
      "starts_unix_ms": Json(trial.starts_unix_ms),
      "expires_unix_ms": Json(trial.expires_unix_ms),
      "requests": Json(trial.consumed_requests.unwrap_or(0L)),
      "metered_requests": seen.length(),
      "input_units": Json(input_units),
      "output_units": Json(output_units),
      "accelerator_ms": Json(accelerator_ms),
    })
  }
  let converted = trials.count_if(trial => {
    trial.revoked_unix_ms is Some(_) &&
    account_views.any(account => {
      account.account_id == trial.account_id &&
      memberships.any(membership => {
        membership.subject_ref == account.subject_ref &&
        membership.active &&
        membership.organization_id != trial.organization_id &&
        @portal.role_allows(membership.roles, Developer)
      })
    })
  })
  {
    "registered_trials": Json(trials.length()),
    "active_trials": Json(
      trials.count_if(t => {
        t.revoked_unix_ms is None &&
        t.starts_unix_ms <= now &&
        t.expires_unix_ms > now
      }),
    ),
    "expired_trials": Json(
      trials.count_if(t => t.revoked_unix_ms is None && t.expires_unix_ms <= now),
    ),
    "converted_trials": Json(converted),
    "generated_unix_ms": Json(now),
    "participants": Json(participants),
  }
}

///|
async fn ApiService::invoke_trial_session(
  self : ApiService,
  headers : Map[String, String],
  body : String,
) -> HttpReply {
  let now = @async.now()
  guard self.enterprise_session_subject(headers) is Some(subject) &&
    self.account_store is Some(accounts) &&
    accounts.active_trial_for_subject(subject, now) is Some(trial) else {
    return api_error(
      403, "TrialRequired", "an active signed-in trial is required", false,
    )
  }
  guard decode_workload(body) is Some(request) &&
    ephemeral_only(request) &&
    request.tenant_ref == trial.tenant_ref &&
    trial.allowed_models.contains(request.model_selector) &&
    request.capability == TextGenerate &&
    self.require_workspace_lease else {
    return api_error(
      403, "TrialScopeDenied", "request must remain within the trial model and tenant scope",
      false,
    )
  }
  guard self.portal_store is Some(portal) else {
    return api_error(
      503, "Unavailable", "membership authority is unavailable", true,
    )
  }
  let membership = portal.self_view_for_organization(
    subject,
    trial.organization_id,
  ) catch {
    _ =>
      return api_error(
        403, "TrialScopeDenied", "active trial membership is required", false,
      )
  }
  if !membership.membership.active ||
    !@portal.role_allows(membership.membership.roles, Developer) ||
    membership.membership.tenant_ref != trial.tenant_ref {
    return api_error(
      403, "TrialScopeDenied", "active trial membership is required", false,
    )
  }
  let internal_headers = { "X-LunaNexa-Subject": subject }
  let (rejected, reserved) = self.workspace_admit(
    internal_headers, request, true,
  )
  if rejected is Some(reply) {
    return reply
  }
  defer @async.protect_from_cancel(() => {
    self.release_workspace_admission(request, reserved)
  })
  let legacy_consumed = match self.access_store {
    Some(access) =>
      access
      .views_for_subject(
        trial.tenant_ref,
        subject,
        organization_id=trial.organization_id,
      )
      .filter(value => Some(value.key_id) == trial.api_key_id)
      .get(0)
      .map(value => value.consumed_requests)
      .unwrap_or(0L)
    None => 0L
  }
  if reserved &&
    !accounts.consume_trial_request(trial.trial_id, legacy_consumed, now) {
    return api_error(
      429, "QuotaExceeded", "trial request quota is exhausted", false,
    )
  }
  self.invoke_workload(request, {
    key_id: "trial-session-\{trial.trial_id}",
    tenant_ref: trial.tenant_ref,
    subject_ref: subject,
    organization_id: trial.organization_id,
    project_id: trial.project_id,
  })
}
