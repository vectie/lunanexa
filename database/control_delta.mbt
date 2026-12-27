///|
/// All three writers share the checkpoint lock and the same epoch fence. Only
/// the changed record crosses the wire. Acknowledgement waits for the commit.
async fn PostgresDatabase::commit_control_delta(
  self : PostgresDatabase,
  epoch : Int64,
  statement : String,
  values : Array[String?],
) -> Unit {
  let connection = self.begin_operation()
  defer connection.release()
  let fence =
    #|WITH current_epoch AS (
    #|  SELECT 1 FROM lunanexa.snapshots
    #|  WHERE domain = 'control' AND schema_version = 'lunanexa.store.v1'
    #|    AND (payload->>'controller_epoch')::bigint = $1::bigint
    #|  FOR UPDATE
    #|)
  let result = run(
    connection,
    fence + " " + statement,
    parameters=[Some(epoch.to_string()), ..values],
  )
  if result.row_count() != 1 {
    raise QueryFailed(
      "control snapshot epoch changed or snapshot is unavailable",
    )
  }
}

///|
pub async fn PostgresDatabase::commit_control_workload(
  self : PostgresDatabase,
  epoch : Int64,
  workload_id : String,
  record : String,
  audit : String,
) -> Unit {
  self.commit_control_delta(
    epoch,
    (
      #|INSERT INTO lunanexa.control_workload_commits(audit_sequence, workload_id, record, audit)
      #|SELECT ($4::jsonb->>'sequence')::bigint, $2, $3::jsonb, $4::jsonb FROM current_epoch
      #|RETURNING audit_sequence
    ),
    [Some(workload_id), Some(record), Some(audit)],
  )
}

///|
pub async fn PostgresDatabase::commit_control_audit(
  self : PostgresDatabase,
  epoch : Int64,
  audit : String,
) -> Unit {
  self.commit_control_delta(
    epoch,
    (
      #|INSERT INTO lunanexa.control_audit_commits(audit_sequence, audit)
      #|SELECT ($2::jsonb->>'sequence')::bigint, $2::jsonb FROM current_epoch
      #|RETURNING audit_sequence
    ),
    [Some(audit)],
  )
}

///|
pub async fn PostgresDatabase::commit_control_heartbeat(
  self : PostgresDatabase,
  epoch : Int64,
  heartbeat : String,
) -> Unit {
  self.commit_control_delta(
    epoch,
    (
      #|INSERT INTO lunanexa.control_heartbeat_latest(node_id, heartbeat)
      #|SELECT $2::jsonb->>'node_id', $2::jsonb FROM current_epoch
      #|ON CONFLICT (node_id) DO UPDATE SET heartbeat = EXCLUDED.heartbeat
      #|RETURNING node_id
    ),
    [Some(heartbeat)],
  )
}

///|
/// One consistent read across checkpoint and journals. Keep the two kinds of
/// audit in their original chain order. Heartbeats replace one node at a time.
let control_snapshot_query : String =
  #|WITH commits AS MATERIALIZED (
  #|  SELECT * FROM lunanexa.control_workload_commits
  #|), latest AS (
  #|  SELECT DISTINCT ON (workload_id) workload_id, record, audit_sequence
  #|  FROM commits ORDER BY workload_id, audit_sequence DESC
  #|), events AS (
  #|  SELECT audit_sequence, audit FROM commits
  #|  UNION ALL SELECT audit_sequence, audit FROM lunanexa.control_audit_commits
  #|), beats AS (
  #|  SELECT node_id, heartbeat FROM lunanexa.control_heartbeat_latest
  #|)
  #|SELECT schema_version, (payload || (
  #|  CASE WHEN NOT EXISTS (SELECT 1 FROM commits) THEN '{}'::jsonb
  #|  ELSE jsonb_build_object('workload_results',
  #|    COALESCE((SELECT jsonb_agg(item) FROM jsonb_array_elements(payload->'workload_results') AS item
  #|      WHERE NOT EXISTS (SELECT 1 FROM latest WHERE workload_id = item->'response'->>'workload_id')), '[]'::jsonb)
  #|    || (SELECT jsonb_agg(record ORDER BY audit_sequence) FROM latest)) END
  #|  || CASE WHEN NOT EXISTS (SELECT 1 FROM events) THEN '{}'::jsonb
  #|  ELSE jsonb_build_object('audits', (payload->'audits')
  #|    || (SELECT jsonb_agg(audit ORDER BY audit_sequence) FROM events)) END
  #|  || CASE WHEN NOT EXISTS (SELECT 1 FROM beats) THEN '{}'::jsonb
  #|  ELSE jsonb_build_object('heartbeats',
  #|    COALESCE((SELECT jsonb_agg(item) FROM jsonb_array_elements(payload->'heartbeats') AS item
  #|      WHERE NOT EXISTS (SELECT 1 FROM beats WHERE node_id = item->>'node_id')), '[]'::jsonb)
  #|    || (SELECT jsonb_agg(heartbeat ORDER BY node_id) FROM beats)) END
  #|))::text FROM lunanexa.snapshots WHERE domain = $1
