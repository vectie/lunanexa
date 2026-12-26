///|
/// One page load owns its reads. A different account, a reload, or a refresh
/// after a mutation starts a new batch, even for an identical endpoint.
priv struct ConsoleReads {
  pending : Map[String, @js.Promise[@js.Value]]
}

///|
fn start_console_reads(
  endpoint : String,
  token : String,
  paths : Array[String],
) -> ConsoleReads {
  let reads : ConsoleReads = { pending: Map([]), }
  for path in paths {
    reads.start(
      endpoint,
      token,
      path,
      timeout_ms=if path == "/v1/commercial/organizations/pending" {
        8000
      } else {
        0
      },
    )
  }
  reads
}

///|
fn ConsoleReads::start(
  self : ConsoleReads,
  endpoint : String,
  token : String,
  path : String,
  timeout_ms~ : Int32 = 0,
  read_post~ : Bool = false,
) -> Unit {
  if self.pending.contains(path) {
    return
  }
  let base = @web.portal_base(endpoint)
  let pending = request_promise(
    if read_post {
      "POST"
    } else {
      "GET"
    },
    base + path,
    token,
    "",
    if read_post {
      "{}"
    } else {
      ""
    },
    timeout_ms,
  )
  @web.ignore_rejection(@web.value(pending))
  self.pending[path] = pending
}

///|
async fn ConsoleReads::read(self : ConsoleReads, path : String) -> String {
  guard self.pending.get(path) is Some(pending) else {
    fail("missing console read " + path)
  }
  pending.wait().cast()
}

///|
fn console_core_paths(session : Bool) -> Array[String] {
  let paths = [
    @operator_read.node_observations_path,
    "/v1/storage-nodes",
    "/v1/registry",
    "/v1/scheduler",
    "/v1/telemetry",
    "/v1/catalog/templates",
    ..console_read_group_paths(AlertsReads, ""),
  ]
  if session {
    paths.push("/v1/auth/self")
    paths.push("/v1/auth/sessions")
  }
  paths
}
