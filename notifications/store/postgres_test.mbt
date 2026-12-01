///|
async test "notification snapshot persists lifecycle and delivery through PostgreSQL" {
  guard @env.get_env_var("LUNANEXA_TEST_DATABASE_URL") is Some(url) else {
    return
  }
  let database = @database.PostgresDatabase::open(url)
  defer database.close()
  let unique = @async.now()
  // Isolate this test from any snapshot written by another package in the same
  // integration database.
  database.save_opaque_snapshot(
    "notifications",
    @notifications.snapshot_schema_version,
    @notifications.NotificationSnapshot::{
      schema_version: @notifications.snapshot_schema_version,
      records: [],
      deliveries: [],
      preferences: [],
      worker_health: {
        generation: 0L,
        last_heartbeat_unix_ms: None,
        last_attempt_unix_ms: None,
        last_success_unix_ms: None,
        last_failure_unix_ms: None,
        consecutive_failures: 0,
        last_error_code: None,
      },
      redrive_audit: [],
    }
    .to_json()
    .stringify(),
  )
  let store = @store.NotificationStore::open_postgres(database)
  let now = unique
  let event : @notifications.NotificationEvent = {
    version: @notifications.contract_version,
    notification_id: "postgres-notice-\{now}",
    deduplication_key: "postgres-lease-\{now}",
    source_receipt: "postgres-test:\{now}",
    topic: LeaseLifecycle,
    code: "LeaseExpiring",
    severity: Warning,
    audience: Subject(
      tenant_ref="tenant-postgres",
      subject_ref="subject-postgres",
    ),
    title_key: "notifications.lease_expiring.title",
    body_key: "notifications.lease_expiring.body",
    parameters: { "lease_ref": "lease-postgres" },
    created_unix_ms: now,
    expires_unix_ms: None,
  }
  ignore(store.enqueue(event))
  ignore(
    store.mark_read_for_subject("tenant-postgres", "subject-postgres", {
      notification_id: event.notification_id,
      expected_generation: 1L,
      actor_ref: "subject-postgres",
      now_unix_ms: now + 1L,
    }),
  )
  let reopened = @store.NotificationStore::open_postgres(database)
  let restored = reopened.records_for_subject(
    "tenant-postgres",
    "subject-postgres",
    now + 2L,
  )
  assert_eq(restored.length(), 1)
  assert_eq(restored[0].lifecycle, Read)
  assert_eq(reopened.snapshot().deliveries.length(), 1)

  let shared = reopened.enqueue({
    ..event,
    notification_id: "postgres-shared-notice-\{now}",
    deduplication_key: "postgres-shared-lease-\{now}",
    source_receipt: "postgres-shared-test:\{now}",
    audience: TenantUsers(tenant_ref="tenant-postgres"),
  })
  let canonical = reopened.snapshot()
  let canonical_payload = database.load_snapshot(
    "notifications", @notifications.snapshot_schema_version,
  )
  let private_payload = database.load_snapshot(
    "notification_reads", "lunanexa.notification-reads.v1",
  )
  let action : @notifications.NotificationAction = {
    notification_id: shared.event.notification_id,
    expected_generation: shared.generation,
    actor_ref: "postgres-reader-a",
    now_unix_ms: now + 3L,
  }
  let first = reopened.mark_read_for_subject(
    "tenant-postgres", "postgres-reader-a", action,
  )
  assert_eq(
    reopened.records_for_subject(
      "tenant-postgres",
      "postgres-reader-b",
      now + 4L,
    ),
    [shared],
  )
  let second = reopened.mark_read_for_subject(
    "tenant-postgres",
    "postgres-reader-b",
    { ..action, actor_ref: "postgres-reader-b", now_unix_ms: now + 5L, },
  )
  assert_eq(first.lifecycle, Read)
  assert_eq(second.lifecycle, Read)
  assert_eq(first.generation, shared.generation + 1L)
  assert_eq(second.generation, shared.generation + 1L)
  let saved_receipts = database.load_snapshot(
    "notification_reads", "lunanexa.notification-reads.v1",
  )
  assert_true(saved_receipts is Some(_))
  assert_not_eq(saved_receipts, private_payload)
  assert_eq(
    database.load_snapshot(
      "notifications", @notifications.snapshot_schema_version,
    ),
    canonical_payload,
  )

  let receipts_reopened = @store.NotificationStore::open_postgres(database)
  assert_eq(
    receipts_reopened.records_for_subject(
      "tenant-postgres",
      "postgres-reader-a",
      now + 6L,
    ),
    [first],
  )
  assert_eq(
    receipts_reopened.records_for_subject(
      "tenant-postgres",
      "postgres-reader-b",
      now + 6L,
    ),
    [second],
  )

  // An older controller writes only the original public snapshot domain.
  database.save_opaque_snapshot(
    "notifications",
    @notifications.snapshot_schema_version,
    canonical.to_json().stringify(),
  )
  assert_eq(
    database.load_snapshot(
      "notification_reads", "lunanexa.notification-reads.v1",
    ),
    saved_receipts,
  )
  let after_rollout = @store.NotificationStore::open_postgres(database)
  assert_eq(after_rollout.snapshot(), canonical)
  assert_eq(
    after_rollout.records_for_subject(
      "tenant-postgres",
      "postgres-reader-a",
      now + 7L,
    ),
    [first],
  )
  assert_eq(
    after_rollout.records_for_subject(
      "tenant-postgres",
      "postgres-reader-b",
      now + 7L,
    ),
    [second],
  )
  assert_eq(
    after_rollout.records_for_subject(
      "tenant-postgres",
      "postgres-reader-c",
      now + 7L,
    ),
    [shared],
  )
}
