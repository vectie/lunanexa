///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct ActiveAdmission {
  workload_id : String
  tenant_ref : String
  accepted_unix_ms : Int64
  deadline_unix_ms : Int64
  priority : @contracts.Priority
  started_unix_ms : Int64?
}

///|
pub extend ActiveAdmission with Debug::{to_repr}

///|
pub extend ActiveAdmission with Eq::{not_equal, equal}

///|
pub extend ActiveAdmission with ToJson::{to_json}

///|
pub extend ActiveAdmission with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct TenantUsage {
  tenant_ref : String
  accelerator_ms : Int64
  completed_workloads : Int64
  window_started_unix_ms : Int64
}

///|
pub extend TenantUsage with Debug::{to_repr}

///|
pub extend TenantUsage with Eq::{not_equal, equal}

///|
pub extend TenantUsage with ToJson::{to_json}

///|
pub extend TenantUsage with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct SchedulerSnapshot {
  schema_version : String
  capacity : Int32
  quotas : Array[TenantQuota]
  active : Array[ActiveAdmission]
  usage : Array[TenantUsage]
  decisions : Array[PlacementDecision]
  queued_count : Int32?
  running_count : Int32?
  node_reservations : Array[NodeReservation]?
}

///|
pub extend SchedulerSnapshot with Debug::{to_repr}

///|
pub extend SchedulerSnapshot with Eq::{not_equal, equal}

///|
pub extend SchedulerSnapshot with ToJson::{to_json}

///|
pub extend SchedulerSnapshot with FromJson::{from_json}

///|
#derive(Debug, Eq)
pub(all) suberror SchedulerStateError {
  InvalidSchedulerState(String)
}

///|
pub extend SchedulerStateError with Debug::{to_repr}

///|
pub extend SchedulerStateError with Eq::{not_equal, equal}

///|
enum SchedulerPersistence {
  SchedulerFile(String)
  SchedulerPostgres(@database.PostgresDatabase)
}

///|
pub struct FileScheduler {
  persistence : SchedulerPersistence
  mut capacity : Int32
  decision_history_limit : Int32
  background_capacity_percent : Int32
  normal_capacity_percent : Int32
  quotas : Map[String, TenantQuota]
  active : Map[String, ActiveAdmission]
  usage : Map[String, TenantUsage]
  decisions : Array[PlacementDecision]
  node_reservations : Map[String, NodeReservation]
  mutex : @async.Mutex
}

///|
fn FileScheduler::snapshot_unlocked(self : FileScheduler) -> SchedulerSnapshot {
  let active = [ for _, value in self.active => value ]
  {
    schema_version: "lunanexa.scheduler.v2",
    capacity: self.capacity,
    quotas: [
      for _, value in self.quotas => value
    ],
    active,
    usage: [
      for _, value in self.usage => value
    ],
    decisions: self.decisions.copy(),
    queued_count: Some(active.count_if(value => value.started_unix_ms is None)),
    running_count: Some(
      active.count_if(value => value.started_unix_ms is Some(_)),
    ),
    node_reservations: Some([ for _, value in self.node_reservations => value ]),
  }
}

///|
fn FileScheduler::restore_unlocked(
  self : FileScheduler,
  snapshot : SchedulerSnapshot,
) -> Unit {
  self.quotas.clear()
  for value in snapshot.quotas {
    self.quotas[value.tenant_ref] = value
  }
  self.active.clear()
  for value in snapshot.active {
    self.active[value.workload_id] = value
  }
  self.usage.clear()
  for value in snapshot.usage {
    self.usage[value.tenant_ref] = value
  }
  self.decisions.clear()
  self.decisions.push_iter(snapshot.decisions.iter())
  self.node_reservations.clear()
  for value in snapshot.node_reservations.unwrap_or([]) {
    self.node_reservations[value.request.reservation_id] = value
  }
}

///|
async fn write_scheduler(path : String, snapshot : SchedulerSnapshot) -> Unit {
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
pub async fn FileScheduler::open(
  path : String,
  capacity : Int32,
  decision_history_limit~ : Int32 = 1024,
  background_capacity_percent~ : Int32 = 75,
  normal_capacity_percent~ : Int32 = 90,
) -> FileScheduler {
  if decision_history_limit <= 0 || decision_history_limit > 65536 {
    raise InvalidSchedulerState(
      "decision history limit must be positive and bounded",
    )
  }
  if background_capacity_percent <= 0 ||
    background_capacity_percent > normal_capacity_percent ||
    normal_capacity_percent > 100 {
    raise InvalidSchedulerState("priority capacity percentages are invalid")
  }
  let scheduler : FileScheduler = {
    persistence: SchedulerFile(path),
    capacity: capacity.max(1),
    decision_history_limit,
    background_capacity_percent,
    normal_capacity_percent,
    quotas: Map([]),
    active: Map([]),
    usage: Map([]),
    decisions: [],
    node_reservations: Map([]),
    mutex: Mutex(),
  }
  let mut pruned = false
  if @fs.exists(path) {
    let snapshot : SchedulerSnapshot = @json.from_json(
      @json.parse(@fs.read_file(path).text()),
    ) catch {
      error => raise InvalidSchedulerState("\{Repr(error)}")
    }
    if snapshot.schema_version != "lunanexa.scheduler.v2" ||
      snapshot.capacity <= 0 {
      raise InvalidSchedulerState("unsupported or invalid scheduler snapshot")
    }
    scheduler.capacity = snapshot.capacity
    for value in snapshot.node_reservations.unwrap_or([]) {
      scheduler.node_reservations[value.request.reservation_id] = value
    }
    for quota in snapshot.quotas {
      scheduler.quotas[quota.tenant_ref] = quota
    }
    for admission in snapshot.active {
      if admission.deadline_unix_ms > @async.now() {
        scheduler.active[admission.workload_id] = admission
      } else {
        pruned = true
      }
    }
    for usage in snapshot.usage {
      scheduler.usage[usage.tenant_ref] = usage
    }
    scheduler.decisions.push_iter(snapshot.decisions.iter())
    while scheduler.decisions.length() > decision_history_limit {
      ignore(scheduler.decisions.remove(0))
      pruned = true
    }
    if pruned {
      write_scheduler(path, scheduler.snapshot_unlocked())
    }
  } else {
    write_scheduler(path, scheduler.snapshot_unlocked())
  }
  scheduler
}

///|
pub async fn FileScheduler::open_postgres(
  database : @database.PostgresDatabase,
  capacity : Int32,
  decision_history_limit~ : Int32 = 1024,
  background_capacity_percent~ : Int32 = 75,
  normal_capacity_percent~ : Int32 = 90,
) -> FileScheduler {
  if decision_history_limit <= 0 || decision_history_limit > 65536 {
    raise InvalidSchedulerState(
      "decision history limit must be positive and bounded",
    )
  }
  if background_capacity_percent <= 0 ||
    background_capacity_percent > normal_capacity_percent ||
    normal_capacity_percent > 100 {
    raise InvalidSchedulerState("priority capacity percentages are invalid")
  }
  let scheduler : FileScheduler = {
    persistence: SchedulerPostgres(database),
    capacity: capacity.max(1),
    decision_history_limit,
    background_capacity_percent,
    normal_capacity_percent,
    quotas: Map([]),
    active: Map([]),
    usage: Map([]),
    decisions: [],
    node_reservations: Map([]),
    mutex: Mutex(),
  }
  let payload = database.load_snapshot("scheduler", "lunanexa.scheduler.v2")
  match payload {
    Some(raw) => {
      let snapshot : SchedulerSnapshot = @json.from_json(@json.parse(raw)) catch {
        error => raise InvalidSchedulerState("\{Repr(error)}")
      }
      if snapshot.schema_version != "lunanexa.scheduler.v2" ||
        snapshot.capacity <= 0 {
        raise InvalidSchedulerState("unsupported or invalid scheduler snapshot")
      }
      scheduler.capacity = snapshot.capacity
      for value in snapshot.node_reservations.unwrap_or([]) {
        scheduler.node_reservations[value.request.reservation_id] = value
      }
      for quota in snapshot.quotas {
        scheduler.quotas[quota.tenant_ref] = quota
      }
      for admission in snapshot.active {
        if admission.deadline_unix_ms > @async.now() {
          scheduler.active[admission.workload_id] = admission
        }
      }
      for usage in snapshot.usage {
        scheduler.usage[usage.tenant_ref] = usage
      }
      scheduler.decisions.push_iter(snapshot.decisions.iter())
      while scheduler.decisions.length() > decision_history_limit {
        ignore(scheduler.decisions.remove(0))
      }
      scheduler.persist()
    }
    None => scheduler.persist()
  }
  scheduler
}

///|
async fn FileScheduler::persist(self : FileScheduler) -> Unit {
  let snapshot = self.snapshot_unlocked()
  match self.persistence {
    SchedulerFile(path) => write_scheduler(path, snapshot)
    SchedulerPostgres(database) =>
      database.save_opaque_snapshot(
        "scheduler",
        "lunanexa.scheduler.v2",
        ToJson::to_json(snapshot).stringify(),
      )
  }
}

///|
pub async fn FileScheduler::set_quota(
  self : FileScheduler,
  quota : TenantQuota,
) -> Unit {
  if quota.tenant_ref == "" ||
    quota.max_inflight <= 0 ||
    quota.max_accelerator_ms <= 0L ||
    quota.window_ms <= 0L {
    raise InvalidSchedulerState("tenant quota must have positive limits")
  }
  self.mutex.acquire()
  defer self.mutex.release()
  let previous = self.snapshot_unlocked()
  errdefer self.restore_unlocked(previous)
  self.quotas[quota.tenant_ref] = quota
  self.persist()
}

///|
pub async fn FileScheduler::admit(
  self : FileScheduler,
  request : @contracts.WorkloadEnvelope,
  now_unix_ms : Int64,
) -> AdmissionResult {
  self.mutex.acquire()
  defer self.mutex.release()
  let previous = self.snapshot_unlocked()
  errdefer self.restore_unlocked(previous)
  if self.active.contains(request.workload_id) {
    return Rejected(reason=WorkloadAlreadyActive)
  }
  if request.deadline_unix_ms <= now_unix_ms {
    return Rejected(reason=DeadlineImpossible)
  }
  guard self.quotas.get(request.tenant_ref) is Some(quota) else {
    return Rejected(reason=QuotaExceeded)
  }
  let tenant_inflight = self.active
    .values()
    .filter(admission => admission.tenant_ref == request.tenant_ref)
    .count()
  let current_usage = self.usage
    .get(request.tenant_ref)
    .unwrap_or({
      tenant_ref: request.tenant_ref,
      accelerator_ms: 0L,
      completed_workloads: 0L,
      window_started_unix_ms: now_unix_ms,
    })
  let current_usage = if now_unix_ms >=
    current_usage.window_started_unix_ms + quota.window_ms {
    {
      tenant_ref: request.tenant_ref,
      accelerator_ms: 0L,
      completed_workloads: 0L,
      window_started_unix_ms: now_unix_ms,
    }
  } else {
    current_usage
  }
  let consumed = current_usage.accelerator_ms
  if tenant_inflight >= quota.max_inflight ||
    consumed >= quota.max_accelerator_ms {
    return Rejected(reason=QuotaExceeded)
  }
  if self.active.length() >=
    priority_capacity_limit_with_policy(
      self.capacity,
      request.priority,
      self.background_capacity_percent,
      self.normal_capacity_percent,
    ) {
    return Rejected(reason=AdmissionCapacityExceeded)
  }
  let queue_position = self.active.length()
  self.usage[request.tenant_ref] = current_usage
  self.active[request.workload_id] = {
    workload_id: request.workload_id,
    tenant_ref: request.tenant_ref,
    accepted_unix_ms: now_unix_ms,
    deadline_unix_ms: request.deadline_unix_ms,
    priority: request.priority,
    started_unix_ms: None,
  }
  self.persist()
  Accepted(queue_position~)
}

///|
pub async fn FileScheduler::mark_started(
  self : FileScheduler,
  workload_id : String,
  started_unix_ms : Int64,
) -> Unit {
  self.mutex.acquire()
  defer self.mutex.release()
  let previous = self.snapshot_unlocked()
  errdefer self.restore_unlocked(previous)
  guard self.active.get(workload_id) is Some(admission) else { return }
  self.active[workload_id] = {
    ..admission,
    started_unix_ms: Some(started_unix_ms),
  }
  self.persist()
}

///|
pub async fn FileScheduler::complete(
  self : FileScheduler,
  workload_id : String,
  accelerator_ms : Int64,
) -> Unit {
  self.mutex.acquire()
  defer self.mutex.release()
  let previous = self.snapshot_unlocked()
  errdefer self.restore_unlocked(previous)
  guard self.active.get(workload_id) is Some(admission) else { return }
  ignore(self.active.remove(workload_id))
  let current = self.usage
    .get(admission.tenant_ref)
    .unwrap_or({
      tenant_ref: admission.tenant_ref,
      accelerator_ms: 0L,
      completed_workloads: 0L,
      window_started_unix_ms: admission.accepted_unix_ms,
    })
  self.usage[admission.tenant_ref] = {
    ..current,
    accelerator_ms: current.accelerator_ms + accelerator_ms.max(0L),
    completed_workloads: current.completed_workloads + 1L,
  }
  self.persist()
}

///|
pub async fn FileScheduler::cancel(
  self : FileScheduler,
  workload_id : String,
) -> Bool {
  self.mutex.acquire()
  defer self.mutex.release()
  let previous = self.snapshot_unlocked()
  errdefer self.restore_unlocked(previous)
  let removed = self.active.contains(workload_id)
  if removed {
    ignore(self.active.remove(workload_id))
    self.persist()
  }
  removed
}

///|
pub async fn FileScheduler::place(
  self : FileScheduler,
  nodes : Array[NodeSnapshot],
  requirements : PlacementRequirements,
  policy : ScorePolicy,
) -> PlacementDecision {
  self.mutex.acquire()
  defer self.mutex.release()
  let decision = place(
    nodes.filter(node => !self.node_held_unlocked(node.node_id)),
    requirements,
    policy,
  )
  let previous = self.snapshot_unlocked()
  errdefer self.restore_unlocked(previous)
  self.decisions.push(decision)
  while self.decisions.length() > self.decision_history_limit {
    ignore(self.decisions.remove(0))
  }
  self.persist()
  decision
}

///|
pub async fn FileScheduler::snapshot(self : FileScheduler) -> SchedulerSnapshot {
  self.mutex.acquire()
  let snapshot = self.snapshot_unlocked()
  self.mutex.release()
  snapshot
}

///|
pub async fn FileScheduler::admission(
  self : FileScheduler,
  workload_id : String,
) -> ActiveAdmission? {
  self.mutex.acquire()
  let admission = self.active.get(workload_id)
  self.mutex.release()
  admission
}
