///|
pub let node_observations_path : String = "/v1/operator/node-observations"

///|
/// Service with the largest observed GPU memory allocation on a compute node.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct GpuLeader {
  service : String
  memory_mib : Int32
  available : Bool
}

///|
/// Control-plane liveness alongside the original signed node evidence.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct NodeObservation {
  heartbeat : @contracts.NodeHeartbeat
  observed_state : @contracts.NodeState
  gpu_leader : GpuLeader?
}

///|
/// All node states and heartbeat ages share this controller clock sample.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct NodeObservationSnapshot {
  observed_unix_ms : Int64
  gpu_alert_revision : String?
  heartbeat_timeout_ms : Int64
  nodes : Array[NodeObservation]
}
