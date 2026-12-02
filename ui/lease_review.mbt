///|
#derive(Eq)
pub(all) enum EnterpriseLeaseReview {
  LeaseReviewIdle
  LeaseReviewChecking(EnterpriseLeaseRequestRow, String)
  LeaseReviewUnconfirmed(EnterpriseLeaseRequestRow)
}

///|
pub fn enterprise_lease_node_available(
  state : ConsoleState,
  node_id : String,
) -> Bool {
  !state.cluster_snapshot_stale &&
  node_id != "" &&
  state.nodes.any(node => {
    node.node_id == node_id && node.available_for_enterprise_lease()
  })
}

///|
fn NodeRow::available_for_enterprise_lease(self : NodeRow) -> Bool {
  self.state == Active &&
  self.workloads == 0 &&
  self.lease_holder == "" &&
  self.active_assignment == ""
}
