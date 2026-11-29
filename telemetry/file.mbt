///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct TelemetrySnapshot {
  schema_version : String
  samples : Array[@contracts.TelemetrySample]
  benchmark_runs : Array[BenchmarkRun]
  benchmark_summaries : Array[BenchmarkSummary]
}

///|
pub extend TelemetrySnapshot with Debug::{to_repr}

///|
pub extend TelemetrySnapshot with Eq::{not_equal, equal}

///|
pub extend TelemetrySnapshot with ToJson::{to_json}

///|
pub extend TelemetrySnapshot with FromJson::{from_json}

///|
#derive(Debug, Eq)
pub(all) suberror TelemetryError {
  PayloadMetricRejected
  InvalidTelemetryState(String)
}

///|
pub extend TelemetryError with Debug::{to_repr}

///|
pub extend TelemetryError with Eq::{not_equal, equal}

///|
enum TelemetryPersistence {
  TelemetryFile(String)
  TelemetryPostgres(@database.PostgresDatabase)
}

///|
pub struct FileTelemetry {
  persistence : TelemetryPersistence
  sample_history_limit : Int32
  benchmark_history_limit : Int32
  safety_limits : @settings.TelemetrySafetySettings
  samples : Array[@contracts.TelemetrySample]
  benchmark_runs : Array[BenchmarkRun]
  benchmark_summaries : Array[BenchmarkSummary]
  /// The copy readers observe. A writer replaces it once its persistence
  /// succeeded, so a reader never waits behind a disk or database write.
  /// Without this, every reader queued on the mutex that `record` holds across
  /// `persist`, and a burst of reads all returned together when it released.
  mut published : TelemetrySnapshot
  mutex : @async.Mutex
}

///|
fn FileTelemetry::snapshot_unlocked(self : FileTelemetry) -> TelemetrySnapshot {
  {
    schema_version: "lunanexa.telemetry.v1",
    samples: self.samples.copy(),
    benchmark_runs: self.benchmark_runs.copy(),
    benchmark_summaries: self.benchmark_summaries.copy(),
  }
}

///|
/// Make the committed history visible to readers. Called by a writer only after
/// its persistence succeeded, so published state never runs ahead of storage.
fn FileTelemetry::publish(self : FileTelemetry) -> Unit {
  self.published = self.snapshot_unlocked()
}

///|
fn empty_telemetry_snapshot() -> TelemetrySnapshot {
  {
    schema_version: "lunanexa.telemetry.v1",
    samples: [],
    benchmark_runs: [],
    benchmark_summaries: [],
  }
}

///|
async fn write_telemetry(path : String, snapshot : TelemetrySnapshot) -> Unit {
  let temporary = "\{path}.next"
  @fs.write_file(
    temporary,
    ToJson::to_json(snapshot).stringify(),
    create_mode=CreateOrTruncate,
    permission=0o600,
    sync=Full,
  )
  @fs.rename(temporary, path, replace=true)
}

///|
pub async fn FileTelemetry::open(
  path : String,
  sample_history_limit~ : Int32 = 10000,
  benchmark_history_limit~ : Int32 = 256,
  safety_limits~ : @settings.TelemetrySafetySettings = @settings.default_global_admin_settings().telemetry_safety,
) -> FileTelemetry {
  if sample_history_limit <= 0 ||
    sample_history_limit > 1000000 ||
    benchmark_history_limit <= 0 ||
    benchmark_history_limit > 65536 {
    raise InvalidTelemetryState("history limits must be positive and bounded")
  }
  let telemetry : FileTelemetry = {
    persistence: TelemetryFile(path),
    sample_history_limit,
    benchmark_history_limit,
    safety_limits,
    samples: [],
    benchmark_runs: [],
    benchmark_summaries: [],
    published: empty_telemetry_snapshot(),
    mutex: Mutex(),
  }
  if @fs.exists(path) {
    let snapshot : TelemetrySnapshot = @json.from_json(
      @json.parse(@fs.read_file(path).text()),
    ) catch {
      error => raise InvalidTelemetryState("\{Repr(error)}")
    }
    if snapshot.schema_version != "lunanexa.telemetry.v1" {
      raise InvalidTelemetryState("unsupported telemetry snapshot")
    }
    telemetry.samples.push_iter(snapshot.samples.iter())
    telemetry.benchmark_runs.push_iter(snapshot.benchmark_runs.iter())
    telemetry.benchmark_summaries.push_iter(snapshot.benchmark_summaries.iter())
    let mut pruned = false
    while telemetry.samples.length() > sample_history_limit {
      ignore(telemetry.samples.remove(0))
      pruned = true
    }
    while telemetry.benchmark_runs.length() > benchmark_history_limit {
      ignore(telemetry.benchmark_runs.remove(0))
      ignore(telemetry.benchmark_summaries.remove(0))
      pruned = true
    }
    if pruned {
      write_telemetry(path, telemetry.snapshot_unlocked())
    }
  } else {
    write_telemetry(path, telemetry.snapshot_unlocked())
  }
  telemetry.publish()
  telemetry
}

///|
pub async fn FileTelemetry::open_postgres(
  database : @database.PostgresDatabase,
  sample_history_limit~ : Int32 = 10000,
  benchmark_history_limit~ : Int32 = 256,
  safety_limits~ : @settings.TelemetrySafetySettings = @settings.default_global_admin_settings().telemetry_safety,
) -> FileTelemetry {
  if sample_history_limit <= 0 ||
    sample_history_limit > 1000000 ||
    benchmark_history_limit <= 0 ||
    benchmark_history_limit > 65536 {
    raise InvalidTelemetryState("history limits must be positive and bounded")
  }
  let telemetry : FileTelemetry = {
    persistence: TelemetryPostgres(database),
    sample_history_limit,
    benchmark_history_limit,
    safety_limits,
    samples: [],
    benchmark_runs: [],
    benchmark_summaries: [],
    published: empty_telemetry_snapshot(),
    mutex: Mutex(),
  }
  let payload = database.load_snapshot("telemetry", "lunanexa.telemetry.v1")
  match payload {
    Some(raw) => {
      let snapshot : TelemetrySnapshot = @json.from_json(@json.parse(raw)) catch {
        error => raise InvalidTelemetryState("\{Repr(error)}")
      }
      if snapshot.schema_version != "lunanexa.telemetry.v1" {
        raise InvalidTelemetryState("unsupported telemetry snapshot")
      }
      telemetry.samples.push_iter(snapshot.samples.iter())
      telemetry.benchmark_runs.push_iter(snapshot.benchmark_runs.iter())
      telemetry.benchmark_summaries.push_iter(
        snapshot.benchmark_summaries.iter(),
      )
      while telemetry.samples.length() > sample_history_limit {
        ignore(telemetry.samples.remove(0))
      }
      while telemetry.benchmark_runs.length() > benchmark_history_limit {
        ignore(telemetry.benchmark_runs.remove(0))
        ignore(telemetry.benchmark_summaries.remove(0))
      }
      telemetry.persist()
    }
    None => telemetry.persist()
  }
  telemetry.publish()
  telemetry
}

///|
async fn FileTelemetry::persist(self : FileTelemetry) -> Unit {
  let snapshot = self.snapshot_unlocked()
  match self.persistence {
    TelemetryFile(path) => write_telemetry(path, snapshot)
    TelemetryPostgres(database) =>
      database.save_opaque_snapshot(
        "telemetry",
        "lunanexa.telemetry.v1",
        ToJson::to_json(snapshot).stringify(),
      )
  }
}

///|
pub async fn FileTelemetry::record_sample(
  self : FileTelemetry,
  sample : @contracts.TelemetrySample,
) -> Unit {
  if !bounded_metric_with_settings(sample, self.safety_limits) {
    raise PayloadMetricRejected
  }
  self.mutex.acquire()
  defer self.mutex.release()
  let previous = self.samples.copy()
  let mut committed = false
  defer (if !committed {
    self.samples.clear()
    self.samples.push_iter(previous.iter())
  })
  self.samples.push(sample)
  while self.samples.length() > self.sample_history_limit {
    ignore(self.samples.remove(0))
  }
  self.persist()
  committed = true
  self.publish()
}

///|
pub async fn FileTelemetry::record_benchmark(
  self : FileTelemetry,
  run : BenchmarkRun,
) -> BenchmarkSummary {
  let summary = summarize(run)
  self.mutex.acquire()
  defer self.mutex.release()
  let previous_runs = self.benchmark_runs.copy()
  let previous_summaries = self.benchmark_summaries.copy()
  let mut committed = false
  defer (if !committed {
    self.benchmark_runs.clear()
    self.benchmark_runs.push_iter(previous_runs.iter())
    self.benchmark_summaries.clear()
    self.benchmark_summaries.push_iter(previous_summaries.iter())
  })
  self.benchmark_runs.push(run)
  self.benchmark_summaries.push(summary)
  while self.benchmark_runs.length() > self.benchmark_history_limit {
    ignore(self.benchmark_runs.remove(0))
    ignore(self.benchmark_summaries.remove(0))
  }
  self.persist()
  committed = true
  self.publish()
  summary
}

///|
/// The last committed history. The returned value is the published copy, so a
/// reader never takes the mutex and never waits behind a writer's persistence.
pub fn FileTelemetry::snapshot(self : FileTelemetry) -> TelemetrySnapshot {
  self.published
}
