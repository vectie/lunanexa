-- Only on rollback to schema-7 readers after the controller has stopped.
BEGIN;
SET LOCAL lock_timeout = '5s';
DO $guard$
BEGIN
IF NOT pg_try_advisory_xact_lock(5496452340495695181::bigint) THEN RAISE EXCEPTION 'controller still active'; END IF;
IF NOT EXISTS(SELECT FROM lunanexa.snapshots WHERE domain='control' AND schema_version='lunanexa.store.v1' FOR UPDATE) THEN RAISE EXCEPTION 'no control row'; END IF;
END
$guard$;
WITH restored(ver, merged) AS (
WITH commits AS MATERIALIZED (
  SELECT * FROM lunanexa.control_workload_commits
), latest AS (
  SELECT DISTINCT ON (workload_id) workload_id, record, audit_sequence
  FROM commits ORDER BY workload_id, audit_sequence DESC
), events AS (
  SELECT audit_sequence, audit FROM commits
  UNION ALL SELECT audit_sequence, audit FROM lunanexa.control_audit_commits
), beats AS (
  SELECT node_id, heartbeat FROM lunanexa.control_heartbeat_latest
)
SELECT schema_version, (payload || (
  CASE WHEN NOT EXISTS (SELECT 1 FROM commits) THEN '{}'::jsonb
  ELSE jsonb_build_object('workload_results',
    COALESCE((SELECT jsonb_agg(item) FROM jsonb_array_elements(payload->'workload_results') AS item
      WHERE NOT EXISTS (SELECT 1 FROM latest WHERE workload_id = item->'response'->>'workload_id')), '[]'::jsonb)
    || (SELECT jsonb_agg(record ORDER BY audit_sequence) FROM latest)) END
  || CASE WHEN NOT EXISTS (SELECT 1 FROM events) THEN '{}'::jsonb
  ELSE jsonb_build_object('audits', (payload->'audits')
    || (SELECT jsonb_agg(audit ORDER BY audit_sequence) FROM events)) END
  || CASE WHEN NOT EXISTS (SELECT 1 FROM beats) THEN '{}'::jsonb
  ELSE jsonb_build_object('heartbeats',
    COALESCE((SELECT jsonb_agg(item) FROM jsonb_array_elements(payload->'heartbeats') AS item
      WHERE NOT EXISTS (SELECT 1 FROM beats WHERE node_id = item->>'node_id')), '[]'::jsonb)
    || (SELECT jsonb_agg(heartbeat ORDER BY node_id) FROM beats)) END
))::text FROM lunanexa.snapshots WHERE domain = 'control'

)
UPDATE lunanexa.snapshots SET payload=merged::jsonb,revision=revision+1,updated_at=now() FROM restored WHERE domain='control' AND schema_version=ver;
DELETE FROM lunanexa.control_workload_commits;
DELETE FROM lunanexa.control_audit_commits;
DELETE FROM lunanexa.control_heartbeat_latest;
COMMIT;
