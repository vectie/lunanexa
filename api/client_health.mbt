///|
/// One listener has a fixed set of upstream routes. Only those routes can
/// allocate entries. Never cache a membership, authorization or client list.
priv struct CatalogHealth {
  group : @async.TaskGroup[Unit]
  observations : Map[CatalogProbe, CatalogSample]
}

///|
#derive(Eq, Hash)
priv enum CatalogProbe {
  Media(String, Int64)
  ExternalText
  PrivateText(String)
  SharedText(String, String)
}

///|
priv struct CatalogSample {
  mut checked_at : Int64
  mut ready : Bool
  mut running : Bool
}

///|
/// Catalog GETs start at most one check per route and never await its network
/// I/O. Recheck on demand after 10s. A sample older than 30s cannot say ready.
/// Handoffs and other authority checks do not pass a pending list.
async fn ApiService::client_probe(
  self : ApiService,
  pending : Array[String]?,
  key : CatalogProbe,
  model : String,
  check : async () -> Bool,
) -> Bool {
  guard pending is Some(waiting) && self.catalog_health is Some(health) else {
    return check()
  }
  let sample = health.observations.get_or_init(key, () => {
    checked_at: 0L,
    ready: false,
    running: false,
  })
  let age = @async.now() - sample.checked_at
  let fresh = sample.checked_at > 0L && age >= 0L && age < 30000L
  if !sample.running && (!fresh || age >= 10000L) {
    sample.running = true
    health.group.spawn_bg(no_wait=true, () => {
      defer {
        sample.running = false
      }
      sample.ready = check() catch { _ => false }
      sample.checked_at = @async.now()
    })
  }
  if !fresh {
    waiting.push(model)
  }
  fresh && sample.ready
}
