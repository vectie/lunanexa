///|
fn access_onboarding_path(path : String) -> Bool {
  path == "/v1/onboarding/access-packages" ||
  path == "/v1/onboarding/access-packages/options" ||
  path == "/v1/onboarding/access-packages/operations" ||
  (
    path.has_prefix("/v1/onboarding/access-packages/") &&
    path.has_suffix(":enable")
  )
}

///|
#derive(FromJson)
priv struct WebIdeAccessPackageIntent {
  identity_issuer : String
  identity_subject : String
  display_name : String
  email : String
  organization_id : String
  tenant_ref : String
  template_id : String
  lifetime_days : Int32
  lifetime_minutes : Int32?
  identity_verified : Bool
}

///|
/// Legacy day-based callers remain unchanged. A sub-day preset is explicit;
/// zero days by itself is never an unlimited or valid access lifetime.
fn WebIdeAccessPackageIntent::duration_ms(
  self : WebIdeAccessPackageIntent,
) -> Int64 {
  match (self.lifetime_days, self.lifetime_minutes) {
    (0, Some(60)) => 3600000L
    (days, None) if days > 0 && days <= 365 => days.to_int64() * 86400000L
    _ => 0L
  }
}

///|
fn decode_webide_access_package(body : String) -> WebIdeAccessPackageIntent? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn webide_access_package_fingerprint(
  issuer : String,
  subject : String,
) -> String {
  @identity.subject_fingerprint(issuer, subject)
}

///|
fn access_onboarding_intent(
  operator_id : String,
  request : WebIdeAccessPackageIntent,
  now : Int64,
) -> @onboarding.AccessOnboardingIntent {
  let fingerprint = webide_access_package_fingerprint(
    request.identity_issuer,
    request.identity_subject,
  )
  let account_id = "account-\{fingerprint}"
  {
    operation_id: "access-\{account_id}",
    fingerprint,
    requested_by: operator_id,
    account_id,
    subject_ref: "subject-\{fingerprint}",
    identity_issuer: request.identity_issuer,
    identity_subject_sha256: @account.identity_subject_digest(
      request.identity_issuer,
      request.identity_subject,
    ),
    display_name: request.display_name,
    email: request.email,
    organization_id: request.organization_id,
    tenant_ref: request.tenant_ref,
    membership_id: "membership-\{fingerprint}",
    user_id: "user-\{fingerprint}",
    grant_id: "grant-\{fingerprint}",
    lease_id: "lease-\{fingerprint}",
    identity_receipt: "oidc-verified-\{fingerprint}",
    expires_unix_ms: now + request.duration_ms(),
    enterprise_gpu_capabilities: None,
  }
}

///|
fn valid_access_onboarding_request(intent : WebIdeAccessPackageIntent) -> Bool {
  intent.identity_verified &&
  intent.template_id == "webide-developer" &&
  intent.duration_ms() > 0L &&
  safe_identity_value(intent.identity_issuer, 512) &&
  safe_identity_value(intent.identity_subject, 1024) &&
  safe_identity_value(intent.display_name, 128) &&
  safe_identity_value(intent.email, 320) &&
  @contracts.valid_identifier(intent.organization_id) &&
  @contracts.valid_identifier(intent.tenant_ref)
}

///|
fn same_access_onboarding_terms(
  request : WebIdeAccessPackageIntent,
  record : @onboarding.AccessOnboardingRecord,
) -> Bool {
  let intent = record.intent
  intent.fingerprint ==
  webide_access_package_fingerprint(
    request.identity_issuer,
    request.identity_subject,
  ) &&
  intent.identity_issuer == request.identity_issuer &&
  intent.identity_subject_sha256 ==
  @account.identity_subject_digest(
    request.identity_issuer,
    request.identity_subject,
  ) &&
  intent.display_name == request.display_name &&
  intent.email == request.email &&
  intent.organization_id == request.organization_id &&
  intent.tenant_ref == request.tenant_ref &&
  intent.expires_unix_ms - record.created_unix_ms == request.duration_ms()
}

///|
async fn ApiService::create_webide_access_package(
  self : ApiService,
  operator_id : String,
  request : WebIdeAccessPackageIntent,
) -> HttpReply {
  if !valid_access_onboarding_request(request) {
    return api_error(
      400, "InvalidRequest", "verified identity, organization, tenant, template and access period are required",
      false,
    )
  }
  guard self.access_onboarding_store is Some(journal) else {
    return api_error(
      503, "AccessOnboardingUnavailable", "a durable onboarding journal is required",
      true,
    )
  }
  let now = @async.now()
  let candidate = access_onboarding_intent(operator_id, request, now)
  let record = match journal.record(candidate.operation_id) {
    Some(existing) => {
      if !same_access_onboarding_terms(request, existing) {
        return api_error(
          409, "AccessPackageConflict", "the onboarding identity was replayed with different access terms",
          false,
        )
      }
      existing
    }
    None =>
      try journal.begin(candidate, now) catch {
        @onboarding.AccessOnboardingError::IdempotencyConflict(_) =>
          return api_error(
            409, "AccessPackageConflict", "the onboarding identity was replayed with different access terms",
            false,
          )
        _ =>
          return api_error(
            503, "AccessOnboardingJournalUnavailable", "the onboarding intent could not be committed",
            true,
          )
      } noraise {
        value => value
      }
  }
  self.resume_access_package(record)
}

///|
async fn ApiService::resume_access_package(
  self : ApiService,
  record : @onboarding.AccessOnboardingRecord,
) -> HttpReply {
  guard self.access_onboarding_store is Some(journal) else {
    return api_error(
      503, "AccessOnboardingUnavailable", "onboarding journal unavailable", true,
    )
  }
  let now = @async.now()
  let intent = record.intent
  if record.status == Conflicted {
    return api_error(
      409, "AccessPackageConflict", "the onboarding operation requires explicit operator recovery",
      false,
    )
  }
  if record.status == RecoverableFailure {
    ignore(journal.retry(intent.operation_id, now)) catch {
      _ =>
        return api_error(
          503, "AccessOnboardingJournalUnavailable", "the onboarding retry could not be committed",
          true,
        )
    }
  }
  let reply = try self.execute_webide_access_package(intent, now) catch {
    _ => {
      ignore(
        journal.fail(
          intent.operation_id,
          "StepUnavailable",
          "an onboarding dependency was unavailable; reconciliation will retry",
          false,
          @async.now(),
        ),
      ) catch {
        _ => ()
      }
      return api_error(
        503, "AccessOnboardingStepFailed", "onboarding will resume from its durable checkpoint",
        true,
      )
    }
  } noraise {
    value => value
  }
  if reply.status == 409 {
    ignore(
      journal.fail(
        intent.operation_id,
        "ResourceConflict",
        "a derived onboarding resource conflicts with authoritative state",
        true,
        @async.now(),
      ),
    ) catch {
      _ => ()
    }
  } else if reply.status >= 500 {
    ignore(
      journal.fail(
        intent.operation_id,
        "StepUnavailable",
        "an onboarding dependency was unavailable; reconciliation will retry",
        false,
        @async.now(),
      ),
    ) catch {
      _ => ()
    }
  }
  reply
}

///|
async fn access_package_approved_aliases(
  registry : @registry.FileRegistry?,
) -> Array[String] {
  guard registry is Some(registry) else { return [] }
  let snapshot = registry.snapshot()
  [
    for model_alias in snapshot.aliases if snapshot.models.any(model => {
      model.model_id == model_alias.model_id &&
      model.version == model_alias.version &&
      model.state == Approved
    }) => model_alias.name
  ]
}

///|
fn access_package_state(
  account_active : Bool,
  membership_ready : Bool,
  contract_ready : Bool,
  workspace_user_ready : Bool,
  grant_ready : Bool,
  lease_state : @workspace.WorkspaceLeaseState?,
  lease_can_enable : Bool,
  models_ready : Bool,
) -> String {
  if !account_active ||
    !membership_ready ||
    !workspace_user_ready ||
    !grant_ready {
    "AttentionRequired"
  } else if !contract_ready {
    "ContractRequired"
  } else if !models_ready {
    "ModelRequired"
  } else {
    match lease_state {
      Some(Active) => "Ready"
      Some(Requested) if lease_can_enable => "ReadyToEnable"
      _ => "AttentionRequired"
    }
  }
}

///|
fn access_package_lease_current(
  lease : @workspace.WorkspaceLease,
  membership : @portal.EnterpriseMembership,
  now : Int64,
) -> Bool {
  lease.subject_ref == membership.subject_ref &&
  lease.tenant_ref == membership.tenant_ref &&
  lease.access == Developer &&
  lease.starts_unix_ms <= now &&
  lease.expires_unix_ms > now &&
  (lease.state == Requested || lease.state == Active)
}

///|
fn access_package_record_matches(
  record : @onboarding.AccessOnboardingRecord,
  account : @account.AccountView,
  membership : @portal.EnterpriseMembership,
  now : Int64,
) -> Bool {
  (record.step == Prepared || record.step == Enabled) &&
  record.intent.account_id == account.account_id &&
  record.intent.subject_ref == account.subject_ref &&
  record.intent.organization_id == membership.organization_id &&
  record.intent.tenant_ref == membership.tenant_ref &&
  record.intent.expires_unix_ms > now
}

///|
async fn ApiService::access_package_view_for_membership(
  self : ApiService,
  account : @account.AccountView,
  membership : @portal.EnterpriseMembership,
  workspace : @workspace.WorkspaceDirectorySnapshot,
  now : Int64,
  organization_label? : String,
) -> Json {
  let user = workspace.users
    .iter()
    .find_first(value => value.subject_ref == account.subject_ref)
  let grant = match user {
    Some(user) =>
      workspace.access_grants
      .iter()
      .find_first(value => {
        value.user_id == user.user_id &&
        value.tenant_ref == membership.tenant_ref &&
        value.access == Developer &&
        value.state == GrantActive &&
        value.starts_unix_ms <= now &&
        value.expires_unix_ms > now
      })
    None => None
  }
  let lease = workspace.leases
    .iter()
    .find_first(value => access_package_lease_current(value, membership, now))
  // Directly granted active access remains visible. A requested lease only
  // offers this action when it belongs to this membership's onboarding journal.
  let prepared_lease = match (lease, self.access_onboarding_store) {
    (Some({ state: Requested, .. }), Some(journal)) =>
      journal
      .record("access-\{account.account_id}")
      .filter(record => {
        access_package_record_matches(record, account, membership, now)
      })
      .bind(record => {
        workspace.leases
        .iter()
        .find_first(value => {
          value.lease_id == record.intent.lease_id &&
          access_package_lease_current(value, membership, now)
        })
      })
    _ => None
  }
  let lease = if prepared_lease is Some(_) { prepared_lease } else { lease }
  let contract_ready = self.private_cloud_workspace_access ||
    (match self.contract_document_store {
      Some(contracts) =>
        self.has_effective_rental_authority(
          contracts,
          membership.tenant_ref,
          account.subject_ref,
          now,
          organization_id=membership.organization_id,
        )
      None => false
    })
  let pending : Array[String] = []
  let aliases = self.serving_client_model_aliases(
    access_package_approved_aliases(self.registry),
    tenant_ref=membership.tenant_ref,
    organization_id=membership.organization_id,
    pending=Some(pending),
  )
  let account_active = account.state == Active &&
    @account.role_allows(account.roles, EnterpriseUser)
  let membership_ready = membership.active &&
    @portal.role_allows(membership.roles, Developer)
  let workspace_user_ready = user.map_or(false, value => {
    value.state == UserActive
  })
  let grant_ready = grant is Some(_)
  let lease_state = lease.map(value => value.state)
  let models_ready = aliases.length() > 0
  let state = access_package_state(
    account_active,
    membership_ready,
    contract_ready,
    workspace_user_ready,
    grant_ready,
    lease_state,
    prepared_lease is Some(_),
    models_ready,
  )
  let fields : Map[String, Json] = {
    "package_id": "access-\{account.account_id}",
    "account_id": account.account_id,
    "subject_ref": account.subject_ref,
    "display_name": account.display_name,
    "email": account.email,
    "organization_id": membership.organization_id,
    "tenant_ref": membership.tenant_ref,
    "user_id": user.map(value => value.user_id).unwrap_or(""),
    "membership_id": membership.membership_id,
    "membership": membership.to_json(),
    // These four are optional. They must be a scalar or null, never a bare
    // Option: `ToJson for Option` renders Some(x) as the one-element array [x],
    // and the console decodes them as String?/Int64?, so an array throws and
    // takes the whole access-read block down with it.
    "grant_id": match grant {
      Some(value) => Json(value.grant_id)
      None => Json::null()
    },
    "lease_id": match lease {
      Some(value) => Json(value.lease_id)
      None => Json::null()
    },
    "lease_state": match lease_state {
      Some(value) => value.to_json()
      None => Json::null()
    },
    "expires_unix_ms": match lease {
      Some(value) => Json(value.expires_unix_ms)
      None => Json::null()
    },
    "approved_model_aliases": Json(aliases),
    "account_ready": account_active,
    "membership_ready": membership_ready,
    "contract_required": !self.private_cloud_workspace_access,
    "contract_ready": contract_ready,
    "workspace_ready": workspace_user_ready && grant_ready,
    "models_ready": models_ready,
    "ready": state == "Ready",
    "can_enable": state == "ReadyToEnable",
    "state": if state == "ModelRequired" && !pending.is_empty() {
      "ModelStatusPending"
    } else {
      state
    },
  }
  if organization_label is Some(label) {
    fields["organization_label"] = Json(label)
  }
  Json::object(fields)
}

///|
async fn ApiService::access_package_views(self : ApiService) -> Array[Json] {
  guard self.account_store is Some(accounts) &&
    self.portal_store is Some(portal) &&
    self.workspace_directory is Some(directory) else {
    return []
  }
  let now = @async.now()
  let account_views = accounts.views()
  let portal_snapshot = portal.snapshot()
  let workspace = directory.snapshot(now)
  let output : Array[Json] = []
  for membership in portal_snapshot.memberships {
    match
      account_views
      .iter()
      .find_first(account => account.subject_ref == membership.subject_ref) {
      Some(account) if @account.role_allows(account.roles, EnterpriseUser) =>
        output.push(
          self.access_package_view_for_membership(
            account, membership, workspace, now,
          ),
        )
      _ => ()
    }
  }
  output
}

///|
async fn ApiService::execute_webide_access_package(
  self : ApiService,
  intent : @onboarding.AccessOnboardingIntent,
  now : Int64,
) -> HttpReply {
  guard self.account_store is Some(accounts) &&
    self.portal_store is Some(portal) &&
    self.workspace_directory is Some(directory) &&
    self.access_onboarding_store is Some(journal) else {
    return api_error(
      503, "AccessOnboardingUnavailable", "account, portal, workspace and onboarding journal authorities are required",
      true,
    )
  }
  let operator_id = intent.requested_by
  let fingerprint = intent.fingerprint
  let account_id = intent.account_id
  let subject_ref = intent.subject_ref
  let membership_id = intent.membership_id
  let user_id = intent.user_id
  let grant_id = intent.grant_id
  let lease_id = intent.lease_id
  let identity_receipt = intent.identity_receipt
  let expires = intent.expires_unix_ms
  let selected_capabilities : Array[@workspace.WorkspaceCapability] = if intent.enterprise_gpu_capabilities ==
    Some(true) {
    [TextGenerate, EmbeddingCreate, ImageGenerate, VideoGenerate, AudioGenerate]
  } else {
    [TextGenerate]
  }
  let lease_capabilities : Array[@workspace.CapabilityLimit] = selected_capabilities.map(capability => {
      capability,
      max_concurrent_requests: 2,
      max_requests_per_hour: 100,
      max_input_units_per_request: 65536,
      max_output_units_per_request: 8192,
    },
  )
  match
    accounts.views().iter().find_first(value => value.account_id == account_id) {
    Some(existing) => {
      if existing.subject_ref != subject_ref ||
        existing.identity_issuer != intent.identity_issuer ||
        existing.email != intent.email ||
        !@account.role_allows(existing.roles, EnterpriseUser) {
        return api_error(
          409, "AccessPackageConflict", "the derived account identity is already bound to different access",
          false,
        )
      }
      if existing.state == Invited {
        ignore(accounts.set_state(account_id, Active, now)) catch {
          _ =>
            return api_error(
              409, "AccessPackageConflict", "the existing account cannot be activated",
              false,
            )
        }
      } else if existing.state != Active {
        return api_error(
          409, "AccessPackageConflict", "a suspended or revoked account requires explicit operator recovery",
          false,
        )
      }
    }
    None => {
      ignore(
        accounts.create({
          version: @account.contract_version,
          account_id,
          subject_ref,
          identity_issuer: intent.identity_issuer,
          identity_subject_sha256: intent.identity_subject_sha256,
          display_name: intent.display_name,
          email: intent.email,
          identity_receipt,
          roles: [EnterpriseUser],
          state: Active,
          created_unix_ms: now,
          updated_unix_ms: now,
        }),
      ) catch {
        _ =>
          return api_error(
            503, "AccessOnboardingStepFailed", "account persistence is temporarily unavailable",
            true,
          )
      }
      self.operator_audit_as(
        operator_id, "access-package.account.created", account_id, identity_receipt,
      )
    }
  }
  if self.access_onboarding_fail_after_step == Some(AccountReady) {
    return api_error(
      503, "InjectedOnboardingFailure", "injected failure after account persistence",
      true,
    )
  }
  ignore(journal.advance(intent.operation_id, AccountReady, now)) catch {
    _ =>
      return api_error(
        503, "AccessOnboardingJournalUnavailable", "the account checkpoint could not be committed",
        true,
      )
  }
  let portal_snapshot = portal.snapshot()
  let derived_membership = portal_snapshot.memberships
    .iter()
    .find_first(value => value.membership_id == membership_id)
  let existing_membership = match derived_membership {
    Some(value) => Some(value)
    None =>
      portal_snapshot.memberships
      .iter()
      .find_first(value => {
        value.subject_ref == subject_ref &&
        value.organization_id == intent.organization_id &&
        value.active
      })
  }
  let resolved_membership_id = match existing_membership {
    Some(existing) => existing.membership_id
    None => membership_id
  }
  match existing_membership {
    Some(existing) =>
      if existing.subject_ref != subject_ref ||
        existing.tenant_ref != intent.tenant_ref ||
        existing.organization_id != intent.organization_id ||
        !existing.active ||
        !@portal.role_allows(existing.roles, Developer) {
        return api_error(
          409, "AccessPackageConflict", "the derived membership is already bound to different access",
          false,
        )
      }
    None => {
      ignore(
        portal.put_membership({
          membership_id,
          tenant_ref: intent.tenant_ref,
          organization_id: intent.organization_id,
          subject_ref,
          roles: [Developer],
          active: true,
          created_unix_ms: now,
        }),
      ) catch {
        _ =>
          return api_error(
            503, "AccessOnboardingStepFailed", "membership persistence is temporarily unavailable",
            true,
          )
      }
      self.operator_audit_as(
        operator_id,
        "access-package.membership.created",
        membership_id,
        "access-package:\{fingerprint}:membership",
      )
    }
  }
  if self.access_onboarding_fail_after_step == Some(MembershipReady) {
    return api_error(
      503, "InjectedOnboardingFailure", "injected failure after membership persistence",
      true,
    )
  }
  ignore(journal.advance(intent.operation_id, MembershipReady, now)) catch {
    _ =>
      return api_error(
        503, "AccessOnboardingJournalUnavailable", "the membership checkpoint could not be committed",
        true,
      )
  }
  let initial_workspace = directory.snapshot(now)
  let existing_user = match
    initial_workspace.users.iter().find_first(value => value.user_id == user_id) {
    Some(user) => Some(user)
    None =>
      initial_workspace.users
      .iter()
      .find_first(value => value.subject_ref == subject_ref)
  }
  let user_id = match existing_user {
    Some(user) => user.user_id
    None => user_id
  }
  match existing_user {
    Some(existing) => {
      if existing.subject_ref != subject_ref || existing.email != intent.email {
        return api_error(
          409, "AccessPackageConflict", "the derived workspace user is already bound to another identity",
          false,
        )
      }
      if existing.state == UserInvited {
        ignore(directory.activate_user(user_id, now)) catch {
          _ =>
            return api_error(
              409, "AccessPackageConflict", "the existing workspace user cannot be activated",
              false,
            )
        }
      } else if existing.state != UserActive {
        return api_error(
          409, "AccessPackageConflict", "a suspended or revoked workspace user requires explicit operator recovery",
          false,
        )
      }
    }
    None => {
      ignore(
        directory.create_user({
          version: @workspace.contract_version,
          user_id,
          subject_ref,
          display_name: intent.display_name,
          email: intent.email,
          state: UserActive,
          created_unix_ms: now,
          last_active_unix_ms: None,
          identity_receipt,
        }),
      ) catch {
        _ =>
          return api_error(
            503, "AccessOnboardingStepFailed", "workspace-user persistence is temporarily unavailable",
            true,
          )
      }
      self.operator_audit_as(
        operator_id, "access-package.workspace-user.created", user_id, identity_receipt,
      )
    }
  }
  if self.access_onboarding_fail_after_step == Some(WorkspaceUserReady) {
    return api_error(
      503, "InjectedOnboardingFailure", "injected failure after workspace-user persistence",
      true,
    )
  }
  ignore(journal.advance(intent.operation_id, WorkspaceUserReady, now)) catch {
    _ =>
      return api_error(
        503, "AccessOnboardingJournalUnavailable", "the workspace-user checkpoint could not be committed",
        true,
      )
  }
  let workspace_after_user = directory.snapshot(now)
  match
    workspace_after_user.access_grants
    .iter()
    .find_first(value => value.grant_id == grant_id) {
    Some(existing) =>
      if existing.user_id != user_id ||
        existing.tenant_ref != intent.tenant_ref ||
        existing.access != Developer ||
        existing.state != GrantActive ||
        existing.expires_unix_ms <= now {
        return api_error(
          409, "AccessPackageConflict", "the derived Developer grant is unavailable",
          false,
        )
      }
    None => {
      ignore(
        directory.issue_access_grant(
          {
            version: @workspace.contract_version,
            grant_id,
            user_id,
            tenant_ref: intent.tenant_ref,
            access: Developer,
            starts_unix_ms: now,
            expires_unix_ms: expires,
            state: GrantActive,
            policy_receipt: "access-package-\{fingerprint}",
          },
          now,
        ),
      ) catch {
        _ =>
          return api_error(
            503, "AccessOnboardingStepFailed", "Developer grant persistence is temporarily unavailable",
            true,
          )
      }
      self.operator_audit_as(
        operator_id,
        "access-package.grant.created",
        grant_id,
        "access-package:\{fingerprint}:grant",
      )
    }
  }
  if self.access_onboarding_fail_after_step == Some(GrantReady) {
    return api_error(
      503, "InjectedOnboardingFailure", "injected failure after grant persistence",
      true,
    )
  }
  ignore(journal.advance(intent.operation_id, GrantReady, now)) catch {
    _ =>
      return api_error(
        503, "AccessOnboardingJournalUnavailable", "the grant checkpoint could not be committed",
        true,
      )
  }
  let workspace_after_grant = directory.snapshot(now)
  match
    workspace_after_grant.leases
    .iter()
    .find_first(value => value.lease_id == lease_id) {
    Some(existing) =>
      if existing.subject_ref != subject_ref ||
        existing.tenant_ref != intent.tenant_ref ||
        existing.access != Developer ||
        existing.expires_unix_ms <= now ||
        (
          intent.enterprise_gpu_capabilities == Some(true) &&
          !lease_capabilities.all(expected => {
            existing.limits.capabilities.any(actual => {
              actual.capability == expected.capability
            })
          })
        ) ||
        (existing.state != Requested && existing.state != Active) {
        return api_error(
          409, "AccessPackageConflict", "the derived workspace lease is unavailable",
          false,
        )
      }
    None => {
      ignore(
        directory.issue_lease(
          {
            version: @workspace.contract_version,
            lease_id,
            tenant_ref: intent.tenant_ref,
            subject_ref,
            access: Developer,
            limits: {
              max_active_sessions: 2,
              max_session_duration_ms: 3600000L,
              capabilities: lease_capabilities,
            },
            starts_unix_ms: now,
            expires_unix_ms: expires,
            state: Requested,
            policy_receipt: "access-package-\{fingerprint}",
          },
          now,
        ),
      ) catch {
        _ =>
          return api_error(
            503, "AccessOnboardingStepFailed", "workspace-lease persistence is temporarily unavailable",
            true,
          )
      }
      self.operator_audit_as(
        operator_id,
        "access-package.lease.requested",
        lease_id,
        "access-package:\{fingerprint}:lease",
      )
    }
  }
  if self.access_onboarding_fail_after_step == Some(LeaseReady) {
    return api_error(
      503, "InjectedOnboardingFailure", "injected failure after lease persistence",
      true,
    )
  }
  ignore(journal.advance(intent.operation_id, LeaseReady, now)) catch {
    _ =>
      return api_error(
        503, "AccessOnboardingJournalUnavailable", "the lease checkpoint could not be committed",
        true,
      )
  }
  let already_prepared = match journal.record(intent.operation_id) {
    Some(record) => record.step == Prepared || record.step == Enabled
    None => false
  }
  ignore(journal.advance(intent.operation_id, Prepared, now)) catch {
    _ =>
      return api_error(
        503, "AccessOnboardingJournalUnavailable", "the prepared checkpoint could not be committed",
        true,
      )
  }
  if !already_prepared {
    self.operator_audit_as(
      operator_id,
      "access-package.prepared",
      account_id,
      "access-package:\{fingerprint}:prepared",
    )
  }
  let membership = portal.snapshot().memberships
    .iter()
    .find_first(value => value.membership_id == resolved_membership_id)
    .unwrap()
  let account = accounts
    .views()
    .iter()
    .find_first(value => value.account_id == account_id)
    .unwrap()
  json_reply(
    201,
    self.access_package_view_for_membership(
      account,
      membership,
      directory.snapshot(now),
      now,
    ),
  )
}

///|
/// Repair an interrupted checkpoint from its already-active lease. A
/// prepared intent by itself never authorizes the reconciler to enable access.
async fn ApiService::observe_access_package_enabled(
  self : ApiService,
  journal : @onboarding.AccessOnboardingStore,
  record : @onboarding.AccessOnboardingRecord,
  now : Int64,
) -> Bool {
  let intent = record.intent
  guard self.workspace_directory is Some(directory) &&
    directory.observe_lease(intent.lease_id) is Some(lease) &&
    lease.state == Active &&
    lease.subject_ref == intent.subject_ref &&
    lease.tenant_ref == intent.tenant_ref &&
    lease.access == Developer &&
    lease.starts_unix_ms <= now &&
    lease.expires_unix_ms == intent.expires_unix_ms &&
    lease.expires_unix_ms > now &&
    lease.policy_receipt == "access-package-\{intent.fingerprint}" &&
    self.account_store is Some(accounts) &&
    self.portal_store is Some(portal) &&
    accounts
    .views()
    .iter()
    .find_first(account => account.account_id == intent.account_id)
    is Some(account) &&
    account.state == Active &&
    @account.role_allows(account.roles, EnterpriseUser) else {
    return false
  }
  let membership = portal.self_view_for_organization(
      intent.subject_ref,
      intent.organization_id,
    ).membership catch {
      _ => return false
    }
  guard access_package_record_matches(record, account, membership, now) &&
    @portal.role_allows(membership.roles, Developer) else {
    return false
  }
  let completed = journal.advance(intent.operation_id, Enabled, now) catch {
    _ => return false
  }
  completed.status == Completed
}

///|
/// Resumes every non-terminal access onboarding operation from its last
/// durable checkpoint. Deterministic resource identifiers make a crash after
/// a resource write but before its journal write safe to replay.
pub async fn ApiService::reconcile_access_onboarding(
  self : ApiService,
  now_unix_ms : Int64,
) -> Int32 {
  guard self.access_onboarding_store is Some(journal) else { return 0 }
  let pending = journal.pending(observe_enablements_at=now_unix_ms)
  let mut completed = 0
  for record in pending {
    if record.status == PreparedForEnablement {
      if self.observe_access_package_enabled(journal, record, now_unix_ms) {
        completed += 1
      }
      continue
    }
    if record.intent.expires_unix_ms <= now_unix_ms {
      ignore(
        journal.fail(
          record.intent.operation_id,
          "OnboardingExpired",
          "the requested access window expired before provisioning completed",
          true,
          now_unix_ms,
        ),
      ) catch {
        _ => ()
      }
      continue
    }
    let resumed = try
      journal.retry(record.intent.operation_id, now_unix_ms)
    catch {
      _ => continue
    } noraise {
      value => value
    }
    let reply = try
      self.execute_webide_access_package(resumed.intent, now_unix_ms)
    catch {
      _ => {
        ignore(
          journal.fail(
            resumed.intent.operation_id,
            "StepUnavailable",
            "an onboarding dependency was unavailable; reconciliation will retry",
            false,
            now_unix_ms,
          ),
        ) catch {
          _ => ()
        }
        continue
      }
    } noraise {
      value => value
    }
    if reply.status < 300 {
      completed += 1
    } else if reply.status == 409 {
      ignore(
        journal.fail(
          resumed.intent.operation_id,
          "ResourceConflict",
          "a derived onboarding resource conflicts with authoritative state",
          true,
          now_unix_ms,
        ),
      ) catch {
        _ => ()
      }
    } else {
      ignore(
        journal.fail(
          resumed.intent.operation_id,
          "StepUnavailable",
          "an onboarding dependency was unavailable; reconciliation will retry",
          false,
          now_unix_ms,
        ),
      ) catch {
        _ => ()
      }
    }
  }
  completed
}

///|
async fn ApiService::enable_webide_access_package(
  self : ApiService,
  operator_id : String,
  account_id : String,
  organization_id? : String,
) -> HttpReply {
  guard self.account_store is Some(accounts) &&
    self.portal_store is Some(portal) &&
    self.workspace_directory is Some(directory) &&
    self.access_onboarding_store is Some(journal) else {
    return api_error(
      503, "AccessOnboardingUnavailable", "account, portal, workspace and onboarding journal authorities are required",
      true,
    )
  }
  guard accounts
    .views()
    .iter()
    .find_first(value => value.account_id == account_id)
    is Some(account) else {
    return api_error(404, "NotFound", "access package was not found", false)
  }
  let operation_id = "access-\{account_id}"
  guard journal.record(operation_id) is Some(record) &&
    (record.step == Prepared || record.step == Enabled) else {
    return api_error(
      409, "AccessPackageNotReady", "the onboarding journal is not prepared for enablement",
      false,
    )
  }
  if organization_id is Some(selected) &&
    selected != record.intent.organization_id {
    return api_error(
      409, "AccessPackageScopeChanged", "the prepared access package belongs to a different organization",
      false,
    )
  }
  let membership = try
    portal.self_view_for_organization(
      account.subject_ref,
      record.intent.organization_id,
    ).membership
  catch {
    _ =>
      return api_error(
        409, "AccessPackageNotReady", "an active Developer membership is required",
        false,
      )
  } noraise {
    value => value
  }
  let now = @async.now()
  guard access_package_record_matches(record, account, membership, now) else {
    return api_error(
      409, "AccessPackageNotReady", "the onboarding journal no longer matches an active access scope",
      false,
    )
  }
  guard account.state == Active &&
    @account.role_allows(account.roles, EnterpriseUser) &&
    membership.active &&
    @portal.role_allows(membership.roles, Developer) else {
    return api_error(
      409, "AccessPackageNotReady", "account and Developer membership must be active",
      false,
    )
  }
  guard self.private_cloud_workspace_access ||
    (
      self.contract_document_store is Some(contracts) &&
      self.has_effective_rental_authority(
        contracts,
        membership.tenant_ref,
        account.subject_ref,
        now,
        organization_id=membership.organization_id,
      )
    ) else {
    return api_error(
      409, "MasterLeaseRequired", "complete the MasterLease before enabling WebIDE access",
      false,
    )
  }
  if self
    .serving_client_model_aliases(
      access_package_approved_aliases(self.registry),
      tenant_ref=membership.tenant_ref,
      organization_id=membership.organization_id,
    )
    .length() ==
    0 {
    return api_error(
      409, "ApprovedModelRequired", "at least one approved model alias is required",
      false,
    )
  }
  let workspace = directory.snapshot(now)
  guard workspace.users
    .iter()
    .any(user => {
      user.subject_ref == account.subject_ref && user.state == UserActive
    }) &&
    workspace.access_grants
    .iter()
    .any(grant => {
      grant.tenant_ref == membership.tenant_ref &&
      grant.access == Developer &&
      grant.state == GrantActive &&
      grant.starts_unix_ms <= now &&
      grant.expires_unix_ms > now &&
      workspace.users
      .iter()
      .any(user => {
        user.user_id == grant.user_id && user.subject_ref == account.subject_ref
      })
    }) else {
    return api_error(
      409, "AccessPackageNotReady", "an active workspace user and Developer grant are required",
      false,
    )
  }
  guard workspace.leases
    .iter()
    .find_first(lease => {
      lease.lease_id == record.intent.lease_id &&
      access_package_lease_current(lease, membership, now)
    })
    is Some(lease) else {
    return api_error(
      409, "AccessPackageNotReady", "a requested workspace lease is required", false,
    )
  }
  if lease.state == Requested {
    ignore(directory.activate_lease(lease.lease_id, now)) catch {
      _ =>
        return api_error(
          409, "AccessPackageNotReady", "the workspace lease could not be activated",
          false,
        )
    }
    self.operator_audit_as(
      operator_id,
      "access-package.enabled",
      account_id,
      "access-package:\{account_id}:lease:\{lease.lease_id}",
    )
  }
  ignore(journal.advance(operation_id, Enabled, now)) catch {
    _ =>
      return api_error(
        503, "AccessOnboardingJournalUnavailable", "WebIDE access is active but its completion checkpoint must be reconciled",
        true,
      )
  }
  json_reply(
    200,
    self.access_package_view_for_membership(
      account,
      membership,
      directory.snapshot(now),
      now,
    ),
  )
}

///|
async fn ApiService::handle_access_onboarding(
  self : ApiService,
  verb : ApiMethod,
  path : String,
  headers : Map[String, String],
  body : String,
) -> HttpReply {
  guard self.operator_identity(headers) is Some(operator_id) else {
    return api_error(
      401, "Unauthenticated", "valid operator authority is required", false,
    )
  }
  guard self.account_store is Some(_) &&
    self.portal_store is Some(_) &&
    self.workspace_directory is Some(_) else {
    return api_error(
      503, "AccessOnboardingUnavailable", "account, portal and workspace authorities are required",
      true,
    )
  }
  match (verb, path) {
    (Get, "/v1/onboarding/access-packages/operations") =>
      match self.access_onboarding_store {
        Some(journal) => json_reply(200, Json(journal.snapshot().operations))
        None =>
          api_error(
            503, "AccessOnboardingUnavailable", "a durable onboarding journal is required",
            true,
          )
      }
    (Get, "/v1/onboarding/access-packages") =>
      json_reply(200, Json(self.access_package_views()))
    (Get, "/v1/onboarding/access-packages/options") =>
      json_reply(200, self.access_organization_options())
    (Post, "/v1/onboarding/access-packages") => {
      if (@json.parse(body) catch { _ => Json::null() })
        is { "account_id": String(_), .. } {
        return self.prepare_registered_access(operator_id, body)
      }
      guard decode_webide_access_package(body) is Some(intent) else {
        return api_error(
          400, "InvalidRequest", "invalid WebIDE access package", false,
        )
      }
      self.create_webide_access_package(operator_id, intent)
    }
    (Post, _) => {
      guard path_identifier(path, "/v1/onboarding/access-packages/", ":enable")
        is Some(account_id) else {
        return api_error(404, "NotFound", "route was not found", false)
      }
      let scope = if body.trim().is_empty() {
        None
      } else {
        match (@json.parse(body) catch { _ => Json::null() }) {
          { "organization_id": String(value), .. } if @contracts.valid_identifier(
              value,
            ) => Some(value)
          Object(fields) if !fields.contains("organization_id") => None
          _ =>
            return api_error(
              400, "InvalidRequest", "a valid organization identifier is required",
              false,
            )
        }
      }
      self.enable_webide_access_package(
        operator_id,
        account_id,
        organization_id?=scope,
      )
    }
    _ => api_error(405, "MethodNotAllowed", "method is not allowed", false)
  }
}
