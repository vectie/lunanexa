///|
pub let node_observations_path : String = "/v1/operator/node-observations"

///|
/// Control-plane liveness alongside the original signed node evidence.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct NodeObservation {
  heartbeat : @contracts.NodeHeartbeat
  observed_state : @contracts.NodeState
}

///|
/// All node states and heartbeat ages share this controller clock sample.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct NodeObservationSnapshot {
  observed_unix_ms : Int64
  heartbeat_timeout_ms : Int64
  nodes : Array[NodeObservation]
}
