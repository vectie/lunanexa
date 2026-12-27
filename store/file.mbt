///|
#derive(Debug, Eq)
pub(all) suberror DurableStoreError {
  InvalidState(String)
}

///|
pub extend DurableStoreError with Debug::{to_repr}

///|
pub extend DurableStoreError with Eq::{not_equal, equal}

///|
enum StorePersistence {
  StoreFile(String)
  StorePostgres(@database.PostgresDatabase, String, Int64)
}

///|
pub struct FileStore {
  persistence : StorePersistence
  mut state : MemoryStore
  mutex : @async.Mutex
  requires_epoch_advance : Bool
  mut controller_fenced : Bool
  mut leadership_lost : Bool
}

///|
async fn read_snapshot(path : String) -> MemoryStore {
  if !@fs.exists(path) {
    return MemoryStore::new()
  }
  let text = @fs.read_file(path).text()
  MemoryStore::restore(text) catch {
    error => raise DurableStoreError::InvalidState("\{Repr(error)}")
  }
}

///|
async fn write_snapshot(path : String, snapshot : String) -> Unit {
  let temporary = "\{path}.next"
  @fs.write_file(
    temporary,
    snapshot,
    create_mode=CreateOrTruncate,
    permission=0o600,
    sync=Full,
  )
  @fs.rename(temporary, path, replace=true)
}

///|
pub async fn FileStore::open(path : String) -> FileStore {
  let existed = @fs.exists(path)
  let state = read_snapshot(path)
  let store : FileStore = {
    persistence: StoreFile(path),
    state,
    mutex: Mutex(),
    requires_epoch_advance: existed,
    controller_fenced: false,
    leadership_lost: false,
  }
  if !existed {
    write_snapshot(path, state.snapshot())
  }
  store
}

///|
pub async fn FileStore::open_postgres(
  database : @database.PostgresDatabase,
  holder_id : String,
  fencing_token : Int64,
) -> FileStore {
  if !database.controller_leadership_is_current(holder_id, fencing_token) {
    raise DurableStoreError::InvalidState(
      "controller PostgreSQL leadership is not current",
    )
  }
  let payload = database.load_snapshot("control", "lunanexa.store.v1")
  let state = match payload {
    Some(snapshot) =>
      MemoryStore::restore(snapshot) catch {
        error => raise DurableStoreError::InvalidState("\{Repr(error)}")
      }
    None => MemoryStore::new()
  }
  let store : FileStore = {
    persistence: StorePostgres(database, holder_id, fencing_token),
    state,
    mutex: Mutex(),
    requires_epoch_advance: payload is Some(_),
    controller_fenced: false,
    leadership_lost: false,
  }
  if payload is None {
    database.save_opaque_snapshot(
      "control",
      "lunanexa.store.v1",
      state.snapshot(),
    )
  }
  store
}

///|
priv enum ControlWrite {
  Checkpoint
  AppendAudit(@contracts.AuditEvent)
  ReplaceHeartbeat(@contracts.NodeHeartbeat)
  CommitReceipt(WorkloadResultRecord, @contracts.AuditEvent)
}

///|
async fn FileStore::persist(
  self : FileStore,
  next : MemoryStore,
  write~ : ControlWrite = Checkpoint,
) -> Unit {
  if self.leadership_lost {
    raise DurableStoreError::InvalidState(
      "controller leadership was permanently lost",
    )
  }
  match self.persistence {
    StoreFile(path) => {
      let lock_file = @fs.open(
        "\{path}.lock",
        mode=ReadWrite,
        create_mode=OpenOrCreate,
        permission=0o600,
      )
      defer lock_file.close()
      lock_file.lock(Exclusive)
      defer lock_file.unlock()
      let durable = read_snapshot(path)
      if durable.controller_epoch() > next.controller_epoch() {
        self.state = durable
        self.leadership_lost = true
        raise DurableStoreError::InvalidState(
          "controller was fenced by a newer durable epoch",
        )
      }
      write_snapshot(path, next.snapshot())
    }
    StorePostgres(database, holder_id, fencing_token) => {
      if !database.controller_leadership_is_current(holder_id, fencing_token) {
        self.leadership_lost = true
        raise DurableStoreError::InvalidState(
          "controller PostgreSQL leadership was lost",
        )
      }
      match write {
        Checkpoint =>
          database.save_opaque_snapshot(
            "control",
            "lunanexa.store.v1",
            next.snapshot(),
          )
        AppendAudit(event) =>
          database.commit_control_audit(fencing_token, Json(event).stringify())
        ReplaceHeartbeat(heartbeat) =>
          database.commit_control_heartbeat(
            fencing_token,
            Json(heartbeat).stringify(),
          )
        CommitReceipt(record, audit) =>
          database.commit_control_workload(
            fencing_token,
            record.response.workload_id,
            Json(record).stringify(),
            Json(audit).stringify(),
          )
      }
    }
  }
}

///|
// The candidate owns independent maps. Readers cannot observe a mutation until
// its snapshot is durable, and cancellation always releases the process lock.
async fn FileStore::update(
  self : FileStore,
  change : async (MemoryStore) -> Unit,
  write~ : ControlWrite = Checkpoint,
) -> Unit {
  self.mutex.acquire()
  defer self.mutex.release()
  let next = self.state.candidate()
  change(next)
  self.persist(next, write~)
  self.state = next
}

///|
pub async fn FileStore::put_assignment(
  self : FileStore,
  assignment : @contracts.DesiredAssignment,
) -> Unit {
  self.update(next => next.put_assignment(assignment))
}

///|
pub async fn FileStore::controller_epoch(self : FileStore) -> Int64 {
  self.mutex.acquire()
  let epoch = self.state.controller_epoch()
  self.mutex.release()
  epoch
}

///|
pub async fn FileStore::current_epoch_is_durable(self : FileStore) -> Bool {
  self.mutex.acquire()
  defer self.mutex.release()
  if self.leadership_lost {
    return false
  }
  match self.persistence {
    StoreFile(path) => {
      let lock_file = @fs.open(
        "\{path}.lock",
        mode=ReadWrite,
        create_mode=OpenOrCreate,
        permission=0o600,
      )
      defer lock_file.close()
      lock_file.lock(Exclusive)
      defer lock_file.unlock()
      let durable = read_snapshot(path)
      durable.controller_epoch() == self.state.controller_epoch()
    }
    StorePostgres(database, holder_id, fencing_token) =>
      database.controller_leadership_is_current(holder_id, fencing_token) &&
      fencing_token == self.state.controller_epoch()
  }
}

///|
pub async fn FileStore::fence_controller(
  self : FileStore,
  epoch : Int64,
) -> Unit {
  self.mutex.acquire()
  defer self.mutex.release()
  if self.leadership_lost ||
    self.controller_fenced ||
    epoch <= 0L ||
    epoch < self.state.controller_epoch() ||
    (self.requires_epoch_advance && epoch <= self.state.controller_epoch()) {
    raise DurableStoreError::InvalidState("controller epoch is stale")
  }
  if epoch > self.state.controller_epoch() {
    let next = self.state.candidate()
    next.set_controller_epoch(epoch)
    self.persist(next)
    self.state = next
  }
  self.controller_fenced = true
}

///|
pub async fn FileStore::put_node_directive(
  self : FileStore,
  directive : @contracts.NodeDirective,
) -> Unit {
  self.update(next => next.put_node_directive(directive))
}

///|
pub async fn FileStore::node_directive(
  self : FileStore,
  node_id : String,
) -> @contracts.NodeDirective? {
  self.mutex.acquire()
  let directive = self.state.node_directive(node_id)
  self.mutex.release()
  directive
}

///|
pub async fn FileStore::commit_node_directive(
  self : FileStore,
  directive : @contracts.NodeDirective,
  audit : @contracts.AuditEvent,
) -> Unit {
  self.update(next => {
    next.put_node_directive(directive)
    next.append_audit(audit)
  })
}

///|
pub async fn FileStore::commit_assignment(
  self : FileStore,
  assignment : @contracts.DesiredAssignment,
  audit : @contracts.AuditEvent,
  peer? : @contracts.DesiredAssignment,
) -> Unit {
  self.update(next => {
    next.put_assignment(assignment)
    if peer is Some(worker) {
      next.put_assignment(worker)
    }
    next.append_audit(audit)
  })
}

///|
pub async fn FileStore::commit_assignment_removal(
  self : FileStore,
  assignment_id : String,
  audit : @contracts.AuditEvent,
  peer_id? : String,
) -> Bool {
  self.mutex.acquire()
  defer self.mutex.release()
  let next = self.state.candidate()
  let other_removed = peer_id.map_or(false, id => next.remove_assignment(id))
  let removed = next.remove_assignment(assignment_id) || other_removed
  if !removed {
    return false
  }
  next.append_audit(audit)
  self.persist(next)
  self.state = next
  true
}

///|
pub async fn FileStore::append_audit(
  self : FileStore,
  event : @contracts.AuditEvent,
) -> Unit {
  self.update(next => next.append_audit(event), write=AppendAudit(event))
}

///|
pub async fn FileStore::assignment(
  self : FileStore,
  assignment_id : String,
) -> @contracts.DesiredAssignment? {
  self.mutex.acquire()
  let value = self.state.get_assignment(assignment_id)
  self.mutex.release()
  value
}

///|
pub async fn FileStore::assignments(
  self : FileStore,
) -> Array[@contracts.DesiredAssignment] {
  self.mutex.acquire()
  let values = self.state.assignments()
  self.mutex.release()
  values
}

///|
pub async fn FileStore::audit_events(
  self : FileStore,
  limit? : Int32,
) -> Array[@contracts.AuditEvent] {
  self.mutex.acquire()
  defer self.mutex.release()
  let records = self.state.audits
  match limit {
    Some(count) => records[(records.length() - count.max(0)).max(0):].to_owned()
    None => self.state.audit_events()
  }
}

///|
pub async fn FileStore::put_heartbeat(
  self : FileStore,
  heartbeat : @contracts.NodeHeartbeat,
) -> Unit {
  self.update(
    next => next.put_heartbeat(heartbeat),
    write=ReplaceHeartbeat(heartbeat),
  )
}

///|
pub async fn FileStore::heartbeats(
  self : FileStore,
) -> Array[@contracts.NodeHeartbeat] {
  self.mutex.acquire()
  let values = self.state.heartbeats()
  self.mutex.release()
  values
}

///|
pub async fn FileStore::put_workload_result(
  self : FileStore,
  idempotency_key : String,
  response : @contracts.WorkloadResponse,
) -> Unit {
  self.update(next => next.put_workload_result(idempotency_key, response))
}

///|
pub async fn FileStore::commit_workload(
  self : FileStore,
  idempotency_key : String,
  response : @contracts.WorkloadResponse,
  audit : @contracts.AuditEvent,
  hosted_terms? : HostedApiChargeTerms,
) -> Unit {
  self.mutex.acquire()
  defer self.mutex.release()
  let next = self.state.candidate()
  let record : WorkloadResultRecord = {
    idempotency_key,
    response,
    hosted_terms,
  }
  next.put_workload_record(record)
  next.append_audit(audit)
  self.persist(next, write=CommitReceipt(record, audit))
  self.state = next
}

///|
pub async fn FileStore::workload_result(
  self : FileStore,
  workload_id : String,
) -> @contracts.WorkloadResponse? {
  self.mutex.acquire()
  let value = self.state.workload_result(workload_id)
  self.mutex.release()
  value
}

///|
/// Metering-only projection: no prompt, output, or credential material.
pub async fn FileStore::workload_usages(
  self : FileStore,
) -> Map[String, @contracts.Usage] {
  self.mutex.acquire()
  defer self.mutex.release()
  Map::from_array(
    self.state
    .workload_results()
    .map(record => (record.response.workload_id, record.response.usage)),
  )
}

///|
pub async fn FileStore::idempotent_result(
  self : FileStore,
  idempotency_key : String,
) -> @contracts.WorkloadResponse? {
  self.mutex.acquire()
  let value = self.state.idempotent_result(idempotency_key)
  self.mutex.release()
  value
}

///|
pub async fn FileStore::idempotent_record(
  self : FileStore,
  idempotency_key : String,
) -> WorkloadResultRecord? {
  self.mutex.acquire()
  defer self.mutex.release()
  self.state.idempotent_record(idempotency_key)
}

///|
/// Reads the durable hosted receipt needed to resolve one budget reservation.
pub async fn FileStore::hosted_charge_receipt(
  self : FileStore,
  workload_id : String,
) -> WorkloadResultRecord? {
  self.mutex.acquire()
  defer self.mutex.release()
  self.state.workload_by_id.get(workload_id).filter(is_hosted_charge_receipt)
}

///|
fn is_hosted_charge_receipt(record : WorkloadResultRecord) -> Bool {
  record.hosted_terms is Some(_) &&
  record.response.state == Succeeded &&
  record.response.error is None
}

///|
/// Rebuilds the hosted billing queue at controller startup from successful receipts.
pub async fn FileStore::hosted_charge_receipts(
  self : FileStore,
) -> Array[WorkloadResultRecord] {
  self.mutex.acquire()
  defer self.mutex.release()
  self.state.workload_by_id.values().filter(is_hosted_charge_receipt).to_array()
}

///|
pub async fn FileStore::backup_snapshot(self : FileStore) -> String {
  self.mutex.acquire()
  let value = self.state.snapshot()
  self.mutex.release()
  value
}
