///|
enum PortalPersistence {
  PortalFile(String)
  PortalPostgres(@database.PostgresDatabase)
}

///|
pub struct FilePortalStore {
  persistence : PortalPersistence
  mut memberships : Map[String, @portal.EnterpriseMembership]
  mut agreements : Map[String, @portal.PortalAgreement]
  mut lease_requests : Map[String, @portal.EnterpriseLeaseRequest]
  mutex : @async.Mutex
}

///|
fn sorted_memberships(
  values : Map[String, @portal.EnterpriseMembership],
) -> Array[@portal.EnterpriseMembership] {
  let result = values.values().to_array()
  result.sort_by_key(value => value.membership_id)
  result
}

///|
fn sorted_agreements(
  values : Map[String, @portal.PortalAgreement],
) -> Array[@portal.PortalAgreement] {
  let result = values.values().to_array()
  result.sort_by_key(value => value.agreement_id)
  result
}

///|
fn sorted_requests(
  values : Map[String, @portal.EnterpriseLeaseRequest],
) -> Array[@portal.EnterpriseLeaseRequest] {
  let result = values.values().to_array()
  result.sort_by_key(value => value.submission.request_id)
  result
}

///|
fn FilePortalStore::snapshot_unlocked(
  self : FilePortalStore,
) -> @portal.PortalSnapshot {
  {
    schema_version: @portal.snapshot_schema_version,
    memberships: sorted_memberships(self.memberships),
    agreements: sorted_agreements(self.agreements),
    lease_requests: sorted_requests(self.lease_requests),
  }
}

///|
async fn write_snapshot(
  path : String,
  snapshot : @portal.PortalSnapshot,
) -> Unit {
  let temporary = "\{path}.next"
  @fs.write_file(
    temporary,
    snapshot.to_json().stringify(),
    create_mode=CreateOrTruncate,
    permission=0o600,
    sync=Full,
  )
  @fs.rename(temporary, path, replace=true)
}

///|
fn FilePortalStore::restore_snapshot(
  self : FilePortalStore,
  snapshot : @portal.PortalSnapshot,
) -> Unit raise {
  if snapshot.schema_version != @portal.snapshot_schema_version {
    raise @portal.PortalError::InvalidInput("unsupported portal snapshot")
  }
  let membership_scopes : Map[(String, String), Bool] = Map([])
  let organization_tenants : Map[String, String] = Map([])
  for membership in snapshot.memberships {
    @portal.validate_membership(membership)
    if self.memberships.contains(membership.membership_id) {
      raise @portal.PortalError::InvalidInput("duplicate portal membership")
    }
    let scope = (membership.subject_ref, membership.organization_id)
    let active = membership_scopes.get(scope).unwrap_or(false)
    if membership.active && active {
      raise @portal.PortalError::InvalidInput(
        "duplicate active portal organization membership",
      )
    }
    membership_scopes[scope] = membership.active || active
    match organization_tenants.get(membership.organization_id) {
      Some(tenant_ref) if tenant_ref != membership.tenant_ref =>
        raise @portal.PortalError::InvalidInput(
          "portal organization crosses tenant boundaries",
        )
      Some(_) => ()
      None =>
        organization_tenants[membership.organization_id] = membership.tenant_ref
    }
    self.memberships[membership.membership_id] = membership
  }
  for agreement in snapshot.agreements {
    @portal.validate_agreement(agreement)
    if self.agreements.contains(agreement.agreement_id) {
      raise @portal.PortalError::InvalidInput("duplicate portal agreement")
    }
    self.agreements[agreement.agreement_id] = agreement
  }
  let scoped_idempotency : Map[String, Unit] = Map([])
  for request in snapshot.lease_requests {
    @portal.validate_submission(request.submission)
    if !@contracts.valid_identifier(request.subject_ref) ||
      request.generation <= 0L ||
      request.updated_unix_ms < request.created_unix_ms ||
      self.lease_requests.contains(request.submission.request_id) {
      raise @portal.PortalError::InvalidInput("invalid portal lease request")
    }
    let organization_id = request.submission.organization_id
    // A revoked membership still establishes ownership of its historical requests.
    guard membership_scopes.contains((request.subject_ref, organization_id)) else {
      raise @portal.PortalError::InvalidInput(
        "portal lease request subject has no matching membership",
      )
    }
    if organization_tenants.get(organization_id) !=
      Some(request.submission.tenant_ref) {
      raise @portal.PortalError::InvalidInput(
        "portal lease request crosses its membership boundary",
      )
    }
    let scope = "\{request.submission.tenant_ref}|\{request.subject_ref}|\{request.submission.idempotency_key}"
    if scoped_idempotency.contains(scope) {
      raise @portal.PortalError::InvalidInput(
        "duplicate scoped portal idempotency key",
      )
    }
    scoped_idempotency[scope] = ()
    self.lease_requests[request.submission.request_id] = request
  }
}

///|
pub async fn FilePortalStore::open(path : String) -> FilePortalStore {
  if path.trim() == "" {
    raise @portal.PortalError::InvalidInput("portal store path is empty")
  }
  let store : FilePortalStore = {
    persistence: PortalFile(path),
    memberships: Map([]),
    agreements: Map([]),
    lease_requests: Map([]),
    mutex: Mutex(),
  }
  if @fs.exists(path) {
    let snapshot : @portal.PortalSnapshot = @json.from_json(
      @json.parse(@fs.read_file(path).text()),
    ) catch {
      error =>
        raise @portal.PortalError::InvalidInput(
          "invalid portal snapshot: \{Repr(error)}",
        )
    }
    store.restore_snapshot(snapshot)
  } else {
    write_snapshot(path, store.snapshot_unlocked())
  }
  store
}

///|
pub async fn FilePortalStore::open_postgres(
  database : @database.PostgresDatabase,
) -> FilePortalStore {
  let store : FilePortalStore = {
    persistence: PortalPostgres(database),
    memberships: Map([]),
    agreements: Map([]),
    lease_requests: Map([]),
    mutex: Mutex(),
  }
  match
    database.load_snapshot("enterprise_portal", @portal.snapshot_schema_version) {
    Some(payload) => {
      let snapshot : @portal.PortalSnapshot = @json.from_json(
        @json.parse(payload),
      ) catch {
        error =>
          raise @portal.PortalError::InvalidInput(
            "invalid database portal snapshot: \{Repr(error)}",
          )
      }
      store.restore_snapshot(snapshot)
    }
    None => database.save_portal_snapshot(store.snapshot_unlocked())
  }
  store
}

///|
async fn FilePortalStore::persist(self : FilePortalStore) -> Unit {
  match self.persistence {
    PortalFile(path) => write_snapshot(path, self.snapshot_unlocked())
    PortalPostgres(database) =>
      database.save_portal_snapshot(self.snapshot_unlocked())
  }
}

///|
fn FilePortalStore::membership_for_organization_unlocked(
  self : FilePortalStore,
  subject_ref : String,
  organization_id : String,
) -> @portal.EnterpriseMembership? {
  self.memberships
  .values()
  .find_first(value => {
    value.subject_ref == subject_ref &&
    value.organization_id == organization_id &&
    value.active
  })
}

///|
pub async fn FilePortalStore::memberships_for_subject(
  self : FilePortalStore,
  subject_ref : String,
) -> Array[@portal.EnterpriseMembership] {
  self.mutex.acquire()
  let memberships = sorted_memberships(self.memberships).filter(value => {
    value.subject_ref == subject_ref && value.active
  })
  self.mutex.release()
  memberships
}

///|
fn FilePortalStore::executed_agreement_unlocked(
  self : FilePortalStore,
  tenant_ref : String,
  organization_id : String,
) -> Bool {
  self.agreements
  .values()
  .any(value => {
    value.tenant_ref == tenant_ref &&
    value.organization_id == organization_id &&
    value.state == Executed
  })
}

///|
pub async fn FilePortalStore::snapshot(
  self : FilePortalStore,
) -> @portal.PortalSnapshot {
  self.mutex.acquire()
  let snapshot = self.snapshot_unlocked()
  self.mutex.release()
  snapshot
}

///|
pub async fn FilePortalStore::self_view(
  self : FilePortalStore,
  subject_ref : String,
) -> @portal.EnterpriseSelfView {
  self.mutex.acquire()
  defer self.mutex.release()
  let memberships = sorted_memberships(self.memberships).filter(value => {
    value.subject_ref == subject_ref && value.active
  })
  if memberships.length() > 1 {
    raise @portal.PortalError::OrganizationSelectionRequired
  }
  guard memberships.get(0) is Some(membership) else {
    raise @portal.PortalError::Unauthorized("enterprise membership required")
  }
  let view = self.self_view_for_membership_unlocked(subject_ref, membership)
  view
}

///|
fn FilePortalStore::self_view_for_membership_unlocked(
  self : FilePortalStore,
  subject_ref : String,
  membership : @portal.EnterpriseMembership,
) -> @portal.EnterpriseSelfView {
  let agreements = sorted_agreements(self.agreements).filter(value => {
    value.tenant_ref == membership.tenant_ref &&
    value.organization_id == membership.organization_id
  })
  let organization_admin = @portal.role_allows(
    membership.roles,
    OrganizationAdministrator,
  )
  let requests = self.lease_requests
    .values()
    .filter(value => {
      value.submission.tenant_ref == membership.tenant_ref &&
      value.submission.organization_id == membership.organization_id &&
      (organization_admin || value.subject_ref == subject_ref)
    })
    .to_array()
  requests.sort_by_key(value => value.submission.request_id)
  {
    version: @portal.contract_version,
    membership,
    agreements,
    lease_requests: requests,
    can_sign: @portal.role_allows(membership.roles, LegalSigner),
    can_request_lease: @portal.role_allows(membership.roles, LeaseRequester),
  }
}

///|
pub async fn FilePortalStore::self_view_for_organization(
  self : FilePortalStore,
  subject_ref : String,
  organization_id : String,
) -> @portal.EnterpriseSelfView {
  if !@contracts.valid_identifier(organization_id) {
    raise @portal.PortalError::InvalidInput("invalid organization identity")
  }
  self.mutex.acquire()
  defer self.mutex.release()
  guard self.membership_for_organization_unlocked(subject_ref, organization_id)
    is Some(membership) else {
    raise @portal.PortalError::Unauthorized(
      "active organization membership required",
    )
  }
  let view = self.self_view_for_membership_unlocked(subject_ref, membership)
  view
}

///|
pub async fn FilePortalStore::put_membership(
  self : FilePortalStore,
  membership : @portal.EnterpriseMembership,
) -> @portal.EnterpriseMembership {
  @portal.validate_membership(membership)
  self.mutex.acquire()
  defer self.mutex.release()
  let previous = self.memberships.copy()
  errdefer {
    self.memberships = previous
  }
  if self.memberships.contains(membership.membership_id) {
    raise @portal.PortalError::AlreadyExists(membership.membership_id)
  }
  if self.memberships
    .values()
    .any(value => {
      value.subject_ref == membership.subject_ref &&
      value.organization_id == membership.organization_id &&
      value.active
    }) {
    raise @portal.PortalError::AlreadyExists(
      "\{membership.subject_ref}:\{membership.organization_id}",
    )
  }
  if self.memberships
    .values()
    .any(value => {
      value.organization_id == membership.organization_id &&
      value.tenant_ref != membership.tenant_ref
    }) {
    raise @portal.PortalError::TenantMismatch
  }
  self.memberships[membership.membership_id] = membership
  self.persist()
  membership
}

///|
pub async fn FilePortalStore::membership(
  self : FilePortalStore,
  membership_id : String,
) -> @portal.EnterpriseMembership? {
  self.mutex.acquire()
  defer self.mutex.release()
  self.memberships.get(membership_id)
}

///|
/// Resolves the current membership for a new credential in this exact scope.
pub async fn FilePortalStore::developer_membership(
  self : FilePortalStore,
  subject_ref : String,
  tenant_ref : String,
  organization_id : String,
) -> @portal.EnterpriseMembership? {
  self.mutex.acquire()
  defer self.mutex.release()
  self
  .membership_for_organization_unlocked(subject_ref, organization_id)
  .filter(membership => {
    membership.tenant_ref == tenant_ref &&
    @portal.role_allows(membership.roles, Developer)
  })
}

///|
/// An explicit membership cannot be replaced by a later grant. Without an
/// issuance binding, only a scope with one active grant and no history is safe.
pub async fn FilePortalStore::credential_membership_active(
  self : FilePortalStore,
  subject_ref : String,
  tenant_ref : String,
  organization_id : String,
  membership_id : String?,
) -> Bool {
  self.mutex.acquire()
  defer self.mutex.release()
  let matches_scope = (membership : @portal.EnterpriseMembership) => {
    membership.subject_ref == subject_ref &&
    membership.tenant_ref == tenant_ref &&
    membership.organization_id == organization_id
  }
  if membership_id is Some(id) {
    return self.memberships
      .get(id)
      .map_or(false, membership => {
        matches_scope(membership) &&
        membership.active &&
        @portal.role_allows(membership.roles, Developer)
      })
  }
  let mut found = false
  for membership in self.memberships.values() {
    if matches_scope(membership) {
      if found ||
        !membership.active ||
        !@portal.role_allows(membership.roles, Developer) {
        return false
      }
      found = true
    }
  }
  found
}

///|
/// Revokes one exact membership; repeating the request is idempotent.
pub async fn FilePortalStore::revoke_membership(
  self : FilePortalStore,
  membership_id : String,
  expected_membership? : @portal.EnterpriseMembership,
) -> @portal.EnterpriseMembership {
  self.mutex.acquire()
  defer self.mutex.release()
  guard self.memberships.get(membership_id) is Some(membership) else {
    raise @portal.PortalError::NotFound(membership_id)
  }
  if expected_membership is Some(expected) {
    // An accepted revoke changes only active. A replay can match that
    // inactive receipt, while an inactive review cannot revoke an active row.
    let reviewed = if membership.active {
      expected
    } else {
      { ..expected, active: false, }
    }
    if reviewed != membership {
      raise @portal.PortalError::StaleGeneration
    }
  }
  if !membership.active {
    return membership
  }
  let previous = self.memberships.copy()
  errdefer {
    self.memberships = previous
  }
  let revoked = { ..membership, active: false, }
  self.memberships[membership_id] = revoked
  self.persist()
  revoked
}

///|
/// Atomically replaces a known active trial membership with an enterprise
/// membership. An arbitrary active membership can never be overwritten.
pub async fn FilePortalStore::replace_trial_membership(
  self : FilePortalStore,
  trial_membership_id : String,
  membership : @portal.EnterpriseMembership,
) -> @portal.EnterpriseMembership {
  @portal.validate_membership(membership)
  if !membership.active || membership.membership_id == trial_membership_id {
    raise @portal.PortalError::InvalidInput("invalid membership replacement")
  }
  self.mutex.acquire()
  defer self.mutex.release()
  let previous = self.memberships.copy()
  errdefer {
    self.memberships = previous
  }
  guard self.memberships.get(trial_membership_id) is Some(trial) &&
    trial.active &&
    trial.subject_ref == membership.subject_ref &&
    trial_membership_id.has_prefix("trial-membership-") else {
    raise @portal.PortalError::Unauthorized("trial membership is unavailable")
  }
  match self.memberships.get(membership.membership_id) {
    Some(existing) if existing == membership => return existing
    Some(_) =>
      raise @portal.PortalError::AlreadyExists(membership.membership_id)
    None => ()
  }
  self.memberships[trial_membership_id] = { ..trial, active: false, }
  self.memberships[membership.membership_id] = membership
  self.persist()
  membership
}

///|
pub async fn FilePortalStore::publish_agreement(
  self : FilePortalStore,
  agreement : @portal.PortalAgreement,
) -> @portal.PortalAgreement {
  @portal.validate_agreement(agreement)
  if agreement.state != ReviewRequired || agreement.generation != 1L {
    raise @portal.PortalError::InvalidInput(
      "new portal agreements must require review",
    )
  }
  self.mutex.acquire()
  defer self.mutex.release()
  let previous = self.agreements.copy()
  errdefer {
    self.agreements = previous
  }
  if self.agreements.contains(agreement.agreement_id) {
    raise @portal.PortalError::AlreadyExists(agreement.agreement_id)
  }
  if !self.memberships
    .values()
    .any(value => {
      value.tenant_ref == agreement.tenant_ref &&
      value.organization_id == agreement.organization_id &&
      value.active
    }) {
    raise @portal.PortalError::NotFound("enterprise organization membership")
  }
  self.agreements[agreement.agreement_id] = agreement
  self.persist()
  agreement
}

///|
pub async fn FilePortalStore::request_signature(
  self : FilePortalStore,
  subject_ref : String,
  request : @portal.SignatureRequest,
  now_unix_ms : Int64,
) -> @portal.PortalAgreement {
  self.mutex.acquire()
  defer self.mutex.release()
  let previous = self.agreements.copy()
  errdefer {
    self.agreements = previous
  }
  guard self.agreements.get(request.agreement_id) is Some(agreement) else {
    raise @portal.PortalError::NotFound(request.agreement_id)
  }
  guard self.membership_for_organization_unlocked(
      subject_ref,
      agreement.organization_id,
    )
    is Some(membership) else {
    raise @portal.PortalError::Unauthorized("enterprise membership required")
  }
  if !@portal.role_allows(membership.roles, LegalSigner) {
    raise @portal.PortalError::Unauthorized("legal signer role required")
  }
  if agreement.tenant_ref != membership.tenant_ref ||
    agreement.organization_id != membership.organization_id {
    raise @portal.PortalError::TenantMismatch
  }
  if !@contracts.valid_identifier(request.idempotency_key) {
    raise @portal.PortalError::InvalidInput("invalid idempotency key")
  }
  let receipt = "portal-signature:\{request.idempotency_key}"
  if agreement.state == SignatureRequested &&
    agreement.signer_subject_ref == Some(subject_ref) &&
    agreement.signature_request_receipt == Some(receipt) {
    return agreement
  }
  let updated = agreement.request_signature(
    subject_ref,
    receipt,
    request.expected_generation,
    now_unix_ms,
  )
  self.agreements[request.agreement_id] = updated
  self.persist()
  updated
}

///|
pub async fn FilePortalStore::record_execution(
  self : FilePortalStore,
  execution : @portal.AgreementExecution,
  now_unix_ms : Int64,
) -> @portal.PortalAgreement {
  self.mutex.acquire()
  defer self.mutex.release()
  let previous = self.agreements.copy()
  errdefer {
    self.agreements = previous
  }
  guard self.agreements.get(execution.agreement_id) is Some(agreement) else {
    raise @portal.PortalError::NotFound(execution.agreement_id)
  }
  let updated = agreement.record_execution(execution, now_unix_ms)
  self.agreements[execution.agreement_id] = updated
  self.persist()
  updated
}

///|
fn FilePortalStore::request_by_idempotency_unlocked(
  self : FilePortalStore,
  tenant_ref : String,
  subject_ref : String,
  idempotency_key : String,
) -> @portal.EnterpriseLeaseRequest? {
  self.lease_requests
  .values()
  .find_first(value => {
    value.submission.tenant_ref == tenant_ref &&
    value.subject_ref == subject_ref &&
    value.submission.idempotency_key == idempotency_key
  })
}

///|
pub async fn FilePortalStore::submit_lease_request(
  self : FilePortalStore,
  subject_ref : String,
  submission : @portal.LeaseRequestSubmission,
  now_unix_ms : Int64,
) -> @portal.EnterpriseLeaseRequest {
  @portal.validate_submission(submission)
  if now_unix_ms >= submission.expires_unix_ms {
    raise @portal.PortalError::InvalidInput("lease request already expired")
  }
  self.mutex.acquire()
  defer self.mutex.release()
  let previous = self.lease_requests.copy()
  errdefer {
    self.lease_requests = previous
  }
  guard self.membership_for_organization_unlocked(
      subject_ref,
      submission.organization_id,
    )
    is Some(membership) else {
    raise @portal.PortalError::Unauthorized("enterprise membership required")
  }
  if !@portal.role_allows(membership.roles, LeaseRequester) {
    raise @portal.PortalError::Unauthorized("lease requester role required")
  }
  if submission.tenant_ref != membership.tenant_ref ||
    submission.organization_id != membership.organization_id {
    raise @portal.PortalError::TenantMismatch
  }
  match
    self.request_by_idempotency_unlocked(
      submission.tenant_ref,
      subject_ref,
      submission.idempotency_key,
    ) {
    Some(existing) if existing.subject_ref == subject_ref &&
      existing.submission == submission => return existing
    Some(_) =>
      raise @portal.PortalError::IdempotencyConflict(submission.idempotency_key)
    None => ()
  }
  if self.lease_requests.contains(submission.request_id) {
    raise @portal.PortalError::AlreadyExists(submission.request_id)
  }
  if !self.executed_agreement_unlocked(
      submission.tenant_ref,
      submission.organization_id,
    ) {
    raise @portal.PortalError::AgreementRequired
  }
  let request : @portal.EnterpriseLeaseRequest = {
    submission,
    subject_ref,
    state: Submitted,
    generation: 1L,
    assigned_node_id: None,
    exclusive_lease_id: None,
    decision_receipt: None,
    created_unix_ms: now_unix_ms,
    updated_unix_ms: now_unix_ms,
  }
  self.lease_requests[submission.request_id] = request
  self.persist()
  request
}

///|
pub async fn FilePortalStore::lease_request(
  self : FilePortalStore,
  request_id : String,
) -> @portal.EnterpriseLeaseRequest? {
  self.mutex.acquire()
  let request = self.lease_requests.get(request_id)
  self.mutex.release()
  request
}

///|
pub async fn FilePortalStore::review_lease_request(
  self : FilePortalStore,
  review : @portal.LeaseReview,
  exclusive_lease_id : String?,
  now_unix_ms : Int64,
) -> @portal.EnterpriseLeaseRequest {
  self.mutex.acquire()
  defer self.mutex.release()
  let previous = self.lease_requests.copy()
  errdefer {
    self.lease_requests = previous
  }
  guard self.lease_requests.get(review.request_id) is Some(request) else {
    raise @portal.PortalError::NotFound(review.request_id)
  }
  let updated = request.review(review, exclusive_lease_id, now_unix_ms)
  self.lease_requests[review.request_id] = updated
  self.persist()
  updated
}
