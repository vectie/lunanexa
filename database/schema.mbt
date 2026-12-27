///|
pub let schema_version : Int32 = 8

///|
pub let schema_sql : String =
  #|BEGIN;
  #|CREATE SCHEMA IF NOT EXISTS lunanexa;
  #|CREATE TABLE IF NOT EXISTS lunanexa.schema_migrations (
  #|  version integer PRIMARY KEY,
  #|  applied_at timestamptz NOT NULL DEFAULT now()
  #|);
  #|CREATE TABLE IF NOT EXISTS lunanexa.snapshots (
  #|  domain text PRIMARY KEY,
  #|  schema_version text NOT NULL,
  #|  revision bigint NOT NULL DEFAULT 1 CHECK (revision > 0),
  #|  payload jsonb NOT NULL,
  #|  updated_at timestamptz NOT NULL DEFAULT now()
  #|);
  #|ALTER TABLE lunanexa.snapshots ALTER COLUMN payload SET COMPRESSION lz4;
  #|CREATE TABLE IF NOT EXISTS lunanexa.control_workload_commits (
  #|  audit_sequence bigint PRIMARY KEY CHECK (audit_sequence > 0),
  #|  workload_id text NOT NULL,
  #|  record jsonb NOT NULL,
  #|  audit jsonb NOT NULL
  #|);
  #|CREATE TABLE IF NOT EXISTS lunanexa.controller_leadership (
  #|  singleton boolean PRIMARY KEY DEFAULT true CHECK (singleton),
  #|  fencing_token bigint NOT NULL CHECK (fencing_token > 0),
  #|  holder_id text NOT NULL CHECK (length(holder_id) BETWEEN 1 AND 256),
  #|  backend_pid integer NOT NULL CHECK (backend_pid > 0),
  #|  acquired_at timestamptz NOT NULL DEFAULT now()
  #|);
  #|CREATE TABLE IF NOT EXISTS lunanexa.enterprise_memberships (
  #|  membership_id text PRIMARY KEY,
  #|  tenant_ref text NOT NULL,
  #|  organization_id text NOT NULL,
  #|  subject_ref text NOT NULL,
  #|  active boolean NOT NULL,
  #|  created_unix_ms bigint NOT NULL CHECK (created_unix_ms > 0),
  #|  payload jsonb NOT NULL
  #|);
  #|DROP INDEX IF EXISTS lunanexa.enterprise_memberships_active_subject;
  #|CREATE UNIQUE INDEX IF NOT EXISTS enterprise_memberships_active_subject_organization
  #|  ON lunanexa.enterprise_memberships(subject_ref, organization_id) WHERE active;
  #|CREATE INDEX IF NOT EXISTS enterprise_memberships_tenant_org
  #|  ON lunanexa.enterprise_memberships(tenant_ref, organization_id);
  #|CREATE TABLE IF NOT EXISTS lunanexa.portal_agreements (
  #|  agreement_id text PRIMARY KEY,
  #|  tenant_ref text NOT NULL,
  #|  organization_id text NOT NULL,
  #|  state text NOT NULL,
  #|  generation bigint NOT NULL CHECK (generation > 0),
  #|  signer_subject_ref text,
  #|  updated_unix_ms bigint NOT NULL CHECK (updated_unix_ms > 0),
  #|  payload jsonb NOT NULL
  #|);
  #|CREATE INDEX IF NOT EXISTS portal_agreements_tenant_org_state
  #|  ON lunanexa.portal_agreements(tenant_ref, organization_id, state);
  #|CREATE TABLE IF NOT EXISTS lunanexa.portal_lease_requests (
  #|  request_id text PRIMARY KEY,
  #|  idempotency_key text NOT NULL UNIQUE,
  #|  tenant_ref text NOT NULL,
  #|  organization_id text NOT NULL,
  #|  subject_ref text NOT NULL,
  #|  state text NOT NULL,
  #|  generation bigint NOT NULL CHECK (generation > 0),
  #|  assigned_node_id text,
  #|  updated_unix_ms bigint NOT NULL CHECK (updated_unix_ms > 0),
  #|  payload jsonb NOT NULL
  #|);
  #|CREATE INDEX IF NOT EXISTS portal_lease_requests_tenant_org_state
  #|  ON lunanexa.portal_lease_requests(tenant_ref, organization_id, state);
  #|CREATE INDEX IF NOT EXISTS portal_lease_requests_subject
  #|  ON lunanexa.portal_lease_requests(subject_ref, updated_unix_ms DESC);
  #|ALTER TABLE lunanexa.portal_lease_requests
  #|  DROP CONSTRAINT IF EXISTS portal_lease_requests_idempotency_key_key;
  #|CREATE UNIQUE INDEX IF NOT EXISTS portal_lease_requests_scoped_idempotency
  #|  ON lunanexa.portal_lease_requests(tenant_ref, subject_ref, idempotency_key);
  #|CREATE TABLE IF NOT EXISTS lunanexa.workspace_users (
  #|  user_id text PRIMARY KEY,
  #|  subject_ref text NOT NULL UNIQUE,
  #|  email text NOT NULL,
  #|  state text NOT NULL,
  #|  created_unix_ms bigint NOT NULL CHECK (created_unix_ms > 0),
  #|  payload jsonb NOT NULL
  #|);
  #|CREATE INDEX IF NOT EXISTS workspace_users_email ON lunanexa.workspace_users(email);
  #|CREATE TABLE IF NOT EXISTS lunanexa.workspace_access_grants (
  #|  grant_id text PRIMARY KEY,
  #|  user_id text NOT NULL REFERENCES lunanexa.workspace_users(user_id),
  #|  tenant_ref text NOT NULL,
  #|  state text NOT NULL,
  #|  expires_unix_ms bigint NOT NULL,
  #|  payload jsonb NOT NULL
  #|);
  #|CREATE INDEX IF NOT EXISTS workspace_access_grants_user_state
  #|  ON lunanexa.workspace_access_grants(user_id, state, expires_unix_ms);
  #|CREATE TABLE IF NOT EXISTS lunanexa.workspace_leases (
  #|  lease_id text PRIMARY KEY,
  #|  tenant_ref text NOT NULL,
  #|  subject_ref text NOT NULL REFERENCES lunanexa.workspace_users(subject_ref),
  #|  state text NOT NULL,
  #|  starts_unix_ms bigint NOT NULL,
  #|  expires_unix_ms bigint NOT NULL,
  #|  payload jsonb NOT NULL
  #|);
  #|CREATE INDEX IF NOT EXISTS workspace_leases_subject_state
  #|  ON lunanexa.workspace_leases(subject_ref, state, expires_unix_ms);
  #|CREATE TABLE IF NOT EXISTS lunanexa.operational_events (
  #|  event_id text PRIMARY KEY,
  #|  timestamp_unix_ms bigint NOT NULL CHECK (timestamp_unix_ms > 0),
  #|  payload jsonb NOT NULL
  #|);
  #|CREATE INDEX IF NOT EXISTS operational_events_timestamp
  #|  ON lunanexa.operational_events(timestamp_unix_ms);
  #|INSERT INTO lunanexa.schema_migrations(version) VALUES (1)
  #|ON CONFLICT (version) DO NOTHING;
  #|INSERT INTO lunanexa.schema_migrations(version) VALUES (2)
  #|ON CONFLICT (version) DO NOTHING;
  #|INSERT INTO lunanexa.schema_migrations(version) VALUES (3)
  #|ON CONFLICT (version) DO NOTHING;
  #|INSERT INTO lunanexa.schema_migrations(version) VALUES (4)
  #|ON CONFLICT (version) DO NOTHING;
  #|INSERT INTO lunanexa.schema_migrations(version) VALUES (5)
  #|ON CONFLICT (version) DO NOTHING;
  #|INSERT INTO lunanexa.schema_migrations(version) VALUES (6)
  #|ON CONFLICT (version) DO NOTHING;
  #|INSERT INTO lunanexa.schema_migrations(version) VALUES (7)
  #|ON CONFLICT (version) DO NOTHING;
  #|CREATE TABLE IF NOT EXISTS lunanexa.control_audit_commits (
  #|  audit_sequence bigint PRIMARY KEY CHECK (audit_sequence > 0),
  #|  audit jsonb NOT NULL
  #|);
  #|CREATE TABLE IF NOT EXISTS lunanexa.control_heartbeat_latest (
  #|  node_id text PRIMARY KEY,
  #|  heartbeat jsonb NOT NULL
  #|);
  #|INSERT INTO lunanexa.schema_migrations(version) VALUES (8)
  #|ON CONFLICT (version) DO NOTHING;
  #|COMMIT;

///|
pub let projection_table_names : Array[String] = [
  "enterprise_memberships", "portal_agreements", "portal_lease_requests", "workspace_users",
  "workspace_access_grants", "workspace_leases",
]
