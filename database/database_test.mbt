///|
/// Tests share the migration tables and snapshot domains. Some fixtures open
/// another blocking migration connection while another test could hold a row.
let postgres_fixture_lock : @async.Mutex = Mutex()

///|
/// The database these tests write to must be a disposable one. They overwrite
/// snapshot rows and truncate projection tables, so pointing them at a live
/// deployment silently destroys its state: that is exactly how the production
/// `accounts`, `commercial`, `commercial_integrations` and `client_handoffs`
/// snapshots were replaced with fixtures and the control plane refused to start.
///
/// Set `LUNANEXA_TEST_DATABASE_URL` to a database whose name ends in `_test`.
/// A URL that does not is refused loudly rather than damaging the deployment.
fn test_database_url() -> String? {
  let url = @env.get_env_var("LUNANEXA_TEST_DATABASE_URL")
  match url {
    None => None
    Some(value) => {
      // Database name: the last path segment, before any query string.
      let mut name = ""
      for segment in value.split("/") {
        name = segment.to_owned()
      }
      let mut base = ""
      let mut first = true
      for part in name.split("?") {
        if first {
          base = part.to_owned()
          first = false
        }
      }
      if !base.has_suffix("_test") {
        abort(
          "LUNANEXA_TEST_DATABASE_URL must name a *_test database; refusing to run against \{base}",
        )
      }
      Some(value)
    }
  }
}

///|
async test "related opaque snapshots commit and restore as one database operation" {
  guard test_database_url() is Some(url) else { return }
  postgres_fixture_lock.acquire()
  defer postgres_fixture_lock.release()
  let database = @database.PostgresDatabase::open(url)
  database.save_opaque_snapshots([
    ("commercial", "commercial-test-v1", "{\"revision\":1}"),
    (
      "commercial_integrations", "integration-test-v1", "{\"callback\":\"verified\"}",
    ),
  ])
  assert_eq(
    database.load_snapshot("commercial", "commercial-test-v1"),
    Some("{\"revision\": 1}"),
  )
  assert_eq(
    database.load_snapshot("commercial_integrations", "integration-test-v1"),
    Some("{\"callback\": \"verified\"}"),
  )
  database.close()
}

///|
async test "production account and client handoff snapshots are allowlisted" {
  guard test_database_url() is Some(url) else { return }
  postgres_fixture_lock.acquire()
  defer postgres_fixture_lock.release()
  let database = @database.PostgresDatabase::open(url)
  database.save_opaque_snapshot(
    "accounts", "account-test-v1", "{\"accounts\":[],\"sessions\":[]}",
  )
  database.save_opaque_snapshot(
    "client_handoffs", "client-handoff-test-v1", "{\"handoffs\":[],\"credentials\":[]}",
  )
  assert_eq(
    database.load_snapshot("accounts", "account-test-v1"),
    Some("{\"accounts\": [], \"sessions\": []}"),
  )
  assert_eq(
    database.load_snapshot("client_handoffs", "client-handoff-test-v1"),
    Some("{\"handoffs\": [], \"credentials\": []}"),
  )
  database.close()
}

///|
async test "controller startup snapshot domains load from a restored PostgreSQL database" {
  guard test_database_url() is Some(url) else { return }
  postgres_fixture_lock.acquire()
  defer postgres_fixture_lock.release()
  let database = @database.PostgresDatabase::open(url)
  defer database.close()
  let domains = [
    ("control", "lunanexa.store.v1"),
    ("model_registry", "lunanexa.registry.v1"),
    ("node_enrollment", "lunanexa.enrollment.v2"),
    ("scheduler", "lunanexa.scheduler.v2"),
    ("telemetry", "lunanexa.telemetry.v1"),
    ("workspace_directory", "lunanexa.workspace.directory.v1"),
    ("workspace_admissions", "lunanexa.workspace.admissions.v1"),
    ("deployments", "lunanexa.deployments.v2"),
    ("company_models", "lunanexa.company-models.v1"),
    ("exclusive_deliveries", "lunanexa.exclusive-deliveries.v1"),
  ]
  for entry in domains {
    let (domain, version) = entry
    ignore(database.load_snapshot(domain, version))
  }
}

///|
async test "exclusive delivery snapshot survives database reopen" {
  guard test_database_url() is Some(url) else { return }
  postgres_fixture_lock.acquire()
  defer postgres_fixture_lock.release()
  let database = @database.PostgresDatabase::open(url)
  database.save_opaque_snapshot(
    "exclusive_deliveries", "lunanexa.exclusive-deliveries.v1", "{\"operations\":[]}",
  )
  database.close()
  let reopened = @database.PostgresDatabase::open(url)
  defer reopened.close()
  assert_eq(
    reopened.load_snapshot(
      "exclusive_deliveries", "lunanexa.exclusive-deliveries.v1",
    ),
    Some("{\"operations\": []}"),
  )
}

///|
async test "failed PostgreSQL batch rolls back and releases its mutex" {
  guard test_database_url() is Some(url) else { return }
  postgres_fixture_lock.acquire()
  defer postgres_fixture_lock.release()
  let database = @database.PostgresDatabase::open(url)
  defer database.close()
  database.save_opaque_snapshot(
    "media_jobs", "rollback-test", "{\"revision\":1}",
  )
  let failed = try {
    database.save_opaque_snapshots([
      ("media_jobs", "rollback-test", "{\"revision\":2}"),
      // JSON permits an escaped NUL; PostgreSQL jsonb rejects it after BEGIN.
      ("accounts", "rollback-test", "{\"invalid\":\"\\u0000\"}"),
    ])
    false
  } catch {
    _ => true
  }
  assert_true(failed)
  assert_eq(
    database.load_snapshot("media_jobs", "rollback-test"),
    Some("{\"revision\": 1}"),
  )
  database.save_opaque_snapshot(
    "media_jobs", "rollback-test", "{\"revision\":3}",
  )
  assert_eq(
    database.load_snapshot("media_jobs", "rollback-test"),
    Some("{\"revision\": 3}"),
  )
}

///|
async test "PostgreSQL leadership is exclusive and transfers after connection close" {
  guard test_database_url() is Some(url) else { return }
  postgres_fixture_lock.acquire()
  defer postgres_fixture_lock.release()
  let first = @database.PostgresDatabase::open(url)
  let second = @database.PostgresDatabase::open(url)
  defer second.close()
  guard first.try_acquire_controller_leadership("media-test-first")
    is Some(token) else {
    fail("initial controller could not acquire the fixture lock")
  }
  assert_true(first.controller_leadership_is_current("media-test-first", token))
  assert_eq(second.try_acquire_controller_leadership("media-test-second"), None)
  first.close()
  // Closing the local socket precedes the server releasing its session lock.
  // Keep the exclusivity assertion above immediate. Wait only after close.
  let next = @async.with_timeout(5000, () => {
    for ;; {
      if second.try_acquire_controller_leadership("media-test-second")
        is Some(epoch) {
        break epoch
      }
      @async.sleep(10)
    }
  })
  assert_true(next > token)
  assert_true(
    second.controller_leadership_is_current("media-test-second", next),
  )
}
