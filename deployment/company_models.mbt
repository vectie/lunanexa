///|
/// A reviewed model deployment on a node already owned by the company.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct CompanyModelRevision {
  assignment_id : String
  node_id : String
  template : TemplateRef
  model_alias : String
  artifact_digest : String
  created_unix_ms : Int64
  verified_instance_id : String?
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
}
