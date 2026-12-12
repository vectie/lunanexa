///|
/// A second rank shares the reviewed recipe, owner and lifecycle.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct CompanyPeer {
  assignment_id : String
  node_id : String
}

///|
/// The head serves inference only after the whole group is ready.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct CompanyModelRevision {
  peer : CompanyPeer?
  assignment_id : String
  node_id : String
  template : TemplateRef
  model_alias : String
  artifact_digest : String
  created_unix_ms : Int64
  verified_instance_id : String?
}

///|
pub fn CompanyModelRevision::assignment_ids(
  self : CompanyModelRevision,
) -> Array[String] {
  match self.peer {
    Some(peer) => [self.assignment_id, peer.assignment_id]
    None => [self.assignment_id]
  }
}

///|
pub fn CompanyModelRevision::owned_by(
  self : CompanyModelRevision,
  service : ModelServiceInstance,
) -> Bool {
  service.node_ids.contains(self.node_id) &&
  self.peer.map_or(true, peer => {
    peer.node_id != self.node_id &&
    peer.assignment_id != self.assignment_id &&
    service.node_ids.contains(peer.node_id)
  })
}

///|
/// Only the most recent transition is compared. Membership remains in the
/// controller's existing usage receipts, outside the deployment manifest.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct CompanyCutover {
  previous_model : String
  model : String
  revision : String
  started_unix_ms : Int64
}

///|
/// Staging and serving are separate. Starting a replacement never moves the
/// company's public inference route.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct CompanyModelRollout {
  service_id : String
  active : CompanyModelRevision?
  candidate : CompanyModelRevision?
  retiring : CompanyModelRevision?
  restore_requested_unix_ms : Int64?
  cutover : CompanyCutover?
}
