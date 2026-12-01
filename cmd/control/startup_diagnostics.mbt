///|
/// libpq does not expose a structured failure code for opening a connection.
/// Recognize a small set of common messages and keep the default generic.
/// Never emit the message itself: it may contain connection details.
fn postgres_connection_failure_reason(message : String) -> String? {
  let detail = message.to_lower()
  if detail.contains("database connection url is invalid") ||
    detail.contains("invalid uri query parameter") ||
    detail.contains("invalid connection option") {
    Some("invalid_connection_parameters")
  } else if detail.contains("could not translate host name") ||
    detail.contains("temporary failure in name resolution") {
    Some("dns_resolution")
  } else if detail.contains("password authentication failed") ||
    detail.contains("no password supplied") ||
    detail.contains("no pg_hba.conf entry") {
    Some("authentication")
  } else if detail.contains("certificate verify failed") ||
    detail.contains("root certificate file") ||
    detail.contains("server does not support ssl") {
    Some("tls")
  } else if detail.contains("too many clients already") ||
    detail.contains("remaining connection slots are reserved") ||
    detail.contains("too many connections for role") {
    Some("connection_capacity")
  } else if detail.contains("database system is starting up") ||
    detail.contains("database system is shutting down") ||
    detail.contains("database system is in recovery mode") {
    Some("database_not_ready")
  } else if detail.contains("timeout expired") ||
    detail.contains("connection timed out") ||
    detail == "database statement timed out" {
    Some("timeout")
  } else if detail.contains("connection refused") {
    Some("connection_refused")
  } else if detail.contains("no route to host") ||
    detail.contains("network is unreachable") {
    Some("network_unreachable")
  } else {
    None
  }
}

///|
fn database_startup_failure_reason(error : Error) -> String {
  match error {
    @database.DatabaseError::ConnectionUnavailable(message) =>
      match message {
        "database pool started no workers"
        | "database completion pipe is unavailable"
        | "database pool is unavailable"
        | "database pool is closed" => "worker_pool_unavailable"
        _ =>
          postgres_connection_failure_reason(message).unwrap_or(
            "connection_unavailable",
          )
      }
    @database.DatabaseError::MigrationFailed(_) => "schema_migration_failed"
    // The pooled driver's rejected-statement error can also contain a libpq
    // connection failure when establishing a worker's first connection.
    @database.DatabaseError::QueryFailed(message) =>
      postgres_connection_failure_reason(message).unwrap_or("query_failed")
    _ => "unexpected_failure"
  }
}

///|
async fn[A] open_database_with_retry(
  open : () -> A raise,
  wait : async (Int32) -> Unit noraise,
) -> A {
  for attempt = 1, delay_ms = 250; ; attempt = attempt + 1, delay_ms = delay_ms *
        2 {
    try open() catch {
      error => {
        let reason = database_startup_failure_reason(error)
        eprintln(
          "[startup] PostgreSQL phase=open reason=\{reason} attempt=\{attempt}",
        )
        match (error, reason) {
          (
            @database.DatabaseError::ConnectionUnavailable(_),
            "connection_refused"
            | "database_not_ready"
            | "connection_capacity"
            | "network_unreachable"
            | "timeout",
          ) if attempt < 5 => wait(delay_ms)
          _ => raise Failure("PostgreSQL startup failed: \{reason}")
        }
      }
    } noraise {
      database => return database
    }
  }
}
