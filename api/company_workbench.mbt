///|
#derive(FromJson)
priv struct CompanyWorkbenchInvocation {
  key_id : String
  workload : @contracts.WorkloadEnvelope
}

///|
fn company_workbench_key_denied() -> HttpReply {
  api_error(
    403, "WorkbenchKeyDenied", "select a usable text key for this company", false,
  )
}

///|
async fn ApiService::company_workbench_model_memory(
  self : ApiService,
  membership : @portal.EnterpriseMembership,
  key_id : String,
  model_alias : String,
) -> Int32? {
  guard !self.is_hosted_model(model_alias) &&
    self.access_store is Some(access) &&
    access.credential(key_id) is Some(key) &&
    key.project_id is Some(project_id) else {
    return None
  }
  let authority : @access.ApiAuthorization = {
    key_id,
    tenant_ref: membership.tenant_ref,
    subject_ref: membership.subject_ref,
    organization_id: membership.organization_id,
    project_id,
  }
  match self.text_source(authority, model_alias) {
    Company(Published(service, revision)) =>
      return if self.company_revision_route(service, revision) is Some(_) {
        Some(1)
      } else {
        None
      }
    Company(Original) | Default | Bound => ()
    _ => return None
  }
  let external = self.external_text_route.filter(route => {
    route.tenant_ref == membership.tenant_ref &&
    route.model_alias == model_alias
  })
  if external is Some(_) || self.scheduler is None {
    // An explicitly bound key must use its own scheduled deployment.
    if (
        self.machine_commerce_store is Some(orders) &&
        orders.order_for_access_key(key_id) is Some(_)
      ) ||
      self.delivery_key_binding(key_id) is Some(_) {
      return None
    }
  }
  if external is Some(route) {
    // Direct external text admission validates the pinned service rather
    // than allocating accelerator memory in the managed scheduler.
    return if self.external_route_model_approved(route) {
      Some(1)
    } else {
      None
    }
  }
  match self.registry {
    Some(registry) =>
      registry
      .scheduling_target(
        model_alias,
        TextGenerate,
        adapter_image=self.runtime.image_digest(),
        lunaflux=self.runtime.uses_signed_lunaflux(),
      )
      .map(target => target.model.minimum_memory_mib.max(1))
    None => None
  }
}

///|
async fn ApiService::company_workbench_key_headers(
  self : ApiService,
  membership : @portal.EnterpriseMembership,
  key_id : String,
  now : Int64,
) -> Map[String, String]? {
  guard self.access_store is Some(access) else { return None }
  let secret = access.secret_for_subject(
    key_id,
    membership.tenant_ref,
    membership.subject_ref,
    now,
    organization_id=membership.organization_id,
  ) catch {
    _ => return None
  }
  // The subject assertion is constructed inside the controller after the
  // portal session and its selected membership have both been verified.
  Some({
    "Authorization": "Bearer \{secret}",
    "X-LunaNexa-Subject": membership.subject_ref,
  })
}

///|
async fn ApiService::company_workbench_keys(
  self : ApiService,
  membership : @portal.EnterpriseMembership,
  now : Int64,
) -> Array[Json] {
  guard self.access_store is Some(access) else { return [] }
  let keys : Array[Json] = []
  for
    key in access.views_for_subject(
      membership.tenant_ref,
      membership.subject_ref,
      organization_id=membership.organization_id,
      membership_id=membership.membership_id,
      include_unbound=true,
    ) {
    guard workspace_model_key_visible(key, now) &&
      !key.allowed_models.is_empty() &&
      key.project_id is Some(project_id) &&
      self.commercial_store.project_for_organization(
        membership.organization_id,
        project_id,
      )
      is Some(project) else {
      continue
    }
    let authority : @access.ApiAuthorization = {
      key_id: key.key_id,
      tenant_ref: membership.tenant_ref,
      subject_ref: membership.subject_ref,
      organization_id: membership.organization_id,
      project_id,
    }
    let allowed_models : Array[String] = []
    let model_memory_mib : Map[String, Int32] = Map([])
    for model in key.allowed_models {
      if self.company_workbench_model_memory(membership, key.key_id, model)
        is Some(memory) &&
        self.review_key_access(access, authority, Inference, Some(model), now)
        is KeyAuthorized(_) {
        allowed_models.push(model)
        model_memory_mib[model] = memory
      }
    }
    if !allowed_models.is_empty() {
      keys.push({
        "key_id": key.key_id,
        "display_name": key.display_name,
        "project_id": project.project_id,
        "project_name": project.display_name,
        "allowed_models": Json(allowed_models),
        "model_memory_mib": Json(model_memory_mib),
      })
    }
  }
  keys
}

///|
async fn ApiService::handle_company_workbench(
  self : ApiService,
  verb : ApiMethod,
  path : String,
  headers : Map[String, String],
  body : String,
) -> HttpReply {
  let read = verb == Get && path == "/v1/portal/self/workbench"
  let send = verb == Post && path == "/v1/portal/self/workbench/workloads"
  guard read || send else {
    return api_error(405, "MethodNotAllowed", "method is not allowed", false)
  }
  guard self.account_session_authorization(headers, EnterpriseUser)
    is Some(session) else {
    return api_error(
      401, "Unauthenticated", "a valid enterprise account session is required", false,
    )
  }
  guard header(headers, "X-LunaNexa-Organization") is Some(organization_id) &&
    @contracts.valid_identifier(organization_id) else {
    return api_error(
      409, "OrganizationSelectionRequired", "select an active company before using the workbench",
      false,
    )
  }
  guard self.portal_store is Some(portal) &&
    self.account_store is Some(accounts) &&
    self.workspace_directory is Some(directory) &&
    self.require_workspace_lease else {
    return api_error(
      503, "WorkspaceUnavailable", "company workspace authority is unavailable",
      true,
    )
  }
  let subject_ref = session.account.subject_ref
  let selected = portal.self_view_for_organization(subject_ref, organization_id) catch {
    error => return portal_error_reply(error)
  }
  let membership = selected.membership
  let personal_trial = accounts.trial_for_account(session.account.account_id)
  guard membership.active &&
    @portal.role_allows(membership.roles, Developer) &&
    !membership.tenant_ref.has_prefix("trial-tenant-") &&
    !membership.membership_id.has_prefix("trial-membership-") &&
    !personal_trial.map_or(false, trial => {
      trial.tenant_ref == membership.tenant_ref
    }) else {
    return api_error(
      403, "PortalAccessDenied", "current company Developer access is required",
      false,
    )
  }
  let now = @async.now()
  if read {
    let projection = directory.self_view_for_tenant_capability(
      subject_ref,
      membership.tenant_ref,
      TextGenerate,
      now,
    ) catch {
      @workspace.WorkspaceDirectoryError::RecordNotFound(_) =>
        return api_error(
          403, "WorkspaceAccessDenied", "this account has no company workspace profile",
          false,
        )
      _ =>
        return api_error(
          503, "WorkspaceUnavailable", "company workspace could not be loaded", true,
        )
    }
    let value = projection.to_json()
    guard value is Object(fields) else {
      return api_error(
        500, "InvalidProjection", "workspace projection is unavailable", false,
      )
    }
    let keys = if projection.authorized {
      self.company_workbench_keys(membership, now)
    } else {
      []
    }
    fields["keys"] = Json(keys)
    return json_reply(200, value)
  }
  let intent : CompanyWorkbenchInvocation = @json.from_json(@json.parse(body)) catch {
    _ =>
      return api_error(
        400, "InvalidRequest", "a key ID and canonical text workload are required",
        false,
      )
  }
  let request = intent.workload
  @contracts.validate_workload(request) catch {
    _ =>
      return api_error(
        400, "InvalidRequest", "invalid canonical workload", false,
      )
  }
  guard @contracts.valid_identifier(intent.key_id) &&
    request.capability == TextGenerate &&
    !request.stream &&
    ephemeral_only(request) else {
    return api_error(
      400, "InvalidRequest", "the workbench accepts ephemeral non-streaming text workloads",
      false,
    )
  }
  guard request.tenant_ref == membership.tenant_ref &&
    self.access_store is Some(access) &&
    access.credential(intent.key_id) is Some(key) &&
    key.organization_id == Some(organization_id) &&
    key.subject_ref == subject_ref &&
    key.tenant_ref == membership.tenant_ref &&
    key.scopes.contains(Inference) &&
    key.allowed_models.contains(request.model_selector) &&
    self.company_workbench_model_memory(
      membership,
      key.key_id,
      request.model_selector,
    )
    is Some(_) &&
    key.project_id is Some(project_id) &&
    self.commercial_store.project_for_organization(organization_id, project_id)
    is Some(_) &&
    self.company_workbench_key_headers(membership, key.key_id, now)
    is Some(key_headers) else {
    return company_workbench_key_denied()
  }
  // Canonical replay groups by tenant and credential_scope. Bind the latter
  // to the reviewed membership and key before any workload is admitted.
  let scope = digest_hex(
    "\{membership.membership_id}\n\{organization_id}\n\{subject_ref}\n\{project_id}\n\{key.key_id}",
  )
  let reply = self.invoke_canonical_workload(
    { ..request, credential_scope: "workbench-\{scope}", },
    key_headers,
    true,
    sync_trial=false,
  )
  if reply.status == 401 {
    company_workbench_key_denied()
  } else {
    reply
  }
}
