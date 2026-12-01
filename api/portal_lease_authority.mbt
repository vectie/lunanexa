///|
let portal_lease_idempotency_prefix = "portal-approval-"

///|
let unapproved_portal_release_receipt = "controller:portal-reservation-unapproved"

///|
fn portal_lease_request_id(
  intent : @nodelease.ExclusiveNodeLeaseIntent,
) -> String? {
  if intent.idempotency_key.has_prefix(portal_lease_idempotency_prefix) {
    Some(
      intent.idempotency_key[portal_lease_idempotency_prefix.length():].to_owned(),
    )
  } else {
    None
  }
}

///|
fn portal_lease_request_matches(
  request : @portal.EnterpriseLeaseRequest,
  lease : @nodelease.ExclusiveNodeLease,
) -> Bool {
  let submitted = request.submission
  let intent = lease.intent
  portal_lease_request_id(intent) == Some(submitted.request_id) &&
  intent.lease_id == "exclusive-" + submitted.request_id &&
  intent.subject_ref == request.subject_ref &&
  intent.unix_username == submitted.unix_username &&
  intent.starts_unix_ms == submitted.starts_unix_ms &&
  intent.expires_unix_ms == submitted.expires_unix_ms
}

///|
async fn ApiService::matching_portal_lease_request(
  self : ApiService,
  lease : @nodelease.ExclusiveNodeLease,
) -> @portal.EnterpriseLeaseRequest? {
  guard self.portal_store is Some(portal) &&
    portal_lease_request_id(lease.intent) is Some(request_id) else {
    return None
  }
  portal
  .lease_request(request_id)
  .filter(request => portal_lease_request_matches(request, lease))
}

///|
fn portal_lease_is_approved(
  request : @portal.EnterpriseLeaseRequest,
  lease : @nodelease.ExclusiveNodeLease,
) -> Bool {
  request.state == Approved &&
  request.assigned_node_id == Some(lease.intent.node_id) &&
  request.exclusive_lease_id == Some(lease.intent.lease_id)
}

///|
async fn ApiService::exclusive_lease_has_portal_authority(
  self : ApiService,
  lease : @nodelease.ExclusiveNodeLease,
) -> Bool {
  portal_lease_request_id(lease.intent) is None ||
  self
  .matching_portal_lease_request(lease)
  .map_or(false, request => portal_lease_is_approved(request, lease))
}

///|
/// Cleanup remains reachable if an older controller already delivered access.
fn exclusive_lease_offers_access(lease : @nodelease.ExclusiveNodeLease) -> Bool {
  lease.state is (Requested | Reserved | Provisioning | Active)
}

///|
/// The caller holds resource_mutex so a portal approval cannot race release.
async fn ApiService::cancel_undelivered_portal_lease(
  self : ApiService,
  leases : @nodelease_store.FileExclusiveLeaseStore,
  request : @portal.EnterpriseLeaseRequest,
  lease : @nodelease.ExclusiveNodeLease,
  now : Int64,
) -> Unit {
  guard lease.state == Reserved &&
    portal_lease_request_matches(request, lease) &&
    (
      request.state == Rejected ||
      (request.state == Submitted && lease.intent.expires_unix_ms <= now)
    ) &&
    request.assigned_node_id is None &&
    request.exclusive_lease_id is None else {
    return
  }
  let prefix = "exclusive-lease:\{lease.intent.lease_id}:"
  if self.store.node_directive(lease.intent.node_id) is Some(directive) &&
    directive.receipt.has_prefix(prefix) {
    return
  }
  ignore(
    leases.transition(
      lease.intent.lease_id,
      {
        expected_generation: lease.generation,
        state: Cancelled,
        evidence_receipt: unapproved_portal_release_receipt,
      },
      now,
    ),
  ) catch {
    _ => ()
  }
}

///|
/// Ordinary polling checks only expired portal reservations. The scheduled
/// pass also retries a failed release after a durable rejection.
async fn ApiService::reconcile_portal_lease_reservations(
  self : ApiService,
  leases : @nodelease_store.FileExclusiveLeaseStore,
  before : Array[@nodelease.ExclusiveNodeLease],
  now : Int64,
  recover_rejections : Bool,
) -> Set[String] {
  let approved_expirations : Set[String] = Set([])
  let candidates = before.filter(lease => {
    lease.state == Reserved &&
    (recover_rejections || lease.intent.expires_unix_ms <= now) &&
    portal_lease_request_id(lease.intent) is Some(_)
  })
  guard !candidates.is_empty() else { return approved_expirations }
  self.resource_mutex.acquire()
  defer self.resource_mutex.release()
  for lease in candidates {
    guard self.matching_portal_lease_request(lease) is Some(request) else {
      continue
    }
    if portal_lease_is_approved(request, lease) {
      approved_expirations.insert(lease.intent.lease_id)
    } else {
      self.cancel_undelivered_portal_lease(leases, request, lease, now)
    }
  }
  approved_expirations
}
