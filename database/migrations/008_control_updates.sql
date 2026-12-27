BEGIN;
CREATE TABLE IF NOT EXISTS lunanexa.control_audit_commits (
  audit_sequence bigint PRIMARY KEY CHECK (audit_sequence > 0),
  audit jsonb NOT NULL
);
CREATE TABLE IF NOT EXISTS lunanexa.control_heartbeat_latest (
  node_id text PRIMARY KEY,
  heartbeat jsonb NOT NULL
);
INSERT INTO lunanexa.schema_migrations(version) VALUES (8)
ON CONFLICT (version) DO NOTHING;
COMMIT;
