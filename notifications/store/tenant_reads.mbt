///|
let tenant_read_domain = "notification_reads"

///|
let tenant_read_schema = "lunanexa.notification-reads.v1"

///|
#derive(FromJson, ToJson)
priv struct TenantNotificationRead {
  notification_id : String
  tenant_ref : String
  subject_ref : String
  event_created_unix_ms : Int64
  read_unix_ms : Int64
}

///|
#derive(FromJson, ToJson)
priv struct TenantReadSnapshot {
  schema_version : String
  receipts : Array[TenantNotificationRead]
}

///|
fn TenantNotificationRead::matches_event(
  self : TenantNotificationRead,
  event : @notifications.NotificationEvent,
) -> Bool {
  event.notification_id == self.notification_id &&
  event.audience == TenantUsers(tenant_ref=self.tenant_ref) &&
  event.created_unix_ms == self.event_created_unix_ms &&
  event.expires_unix_ms.map_or(true, expiry => self.read_unix_ms < expiry)
}

///|
async fn NotificationStore::load_tenant_reads(self : NotificationStore) -> Unit {
  let payload = match self.persistence {
    NotificationFile(path) => {
      let reads_path = path + ".reads"
      if @fs.exists(reads_path) {
        Some(@fs.read_file(reads_path).text())
      } else {
        None
      }
    }
    NotificationPostgres(database) =>
      database.load_snapshot(tenant_read_domain, tenant_read_schema)
  }
  guard payload is Some(payload) else { return }
  let snapshot : TenantReadSnapshot = @json.from_json(@json.parse(payload)) catch {
    _ =>
      raise @notifications.NotificationError::InvalidInput(
        "invalid member read snapshot",
      )
  }
  guard snapshot.schema_version == tenant_read_schema else {
    raise @notifications.NotificationError::InvalidInput(
      "unsupported member read snapshot",
    )
  }
  for receipt in snapshot.receipts {
    let key = (receipt.notification_id, receipt.subject_ref)
    if !@contracts.valid_identifier(receipt.notification_id) ||
      !@contracts.valid_identifier(receipt.tenant_ref) ||
      !@contracts.valid_identifier(receipt.subject_ref) ||
      receipt.event_created_unix_ms <= 0L ||
      receipt.read_unix_ms < receipt.event_created_unix_ms ||
      self.tenant_reads.contains(key) {
      raise @notifications.NotificationError::InvalidInput(
        "invalid member read receipt",
      )
    }
    if self.records.get(receipt.notification_id) is Some(record) &&
      receipt.matches_event(record.event) {
      self.tenant_reads[key] = receipt
    }
  }
}

///|
fn NotificationStore::member_notification(
  self : NotificationStore,
  record : @notifications.NotificationRecord,
  subject_ref : String,
  membership_created_unix_ms : Int64,
) -> @notifications.NotificationRecord {
  guard record.event.audience is TenantUsers(_) &&
    record.lifecycle is (Unread | Read) else {
    return record
  }
  if self.tenant_reads.get((record.event.notification_id, subject_ref))
    is Some(receipt) &&
    receipt.matches_event(record.event) {
    {
      ..record,
      lifecycle: Read,
      generation: record.generation + 1L,
      updated_unix_ms: receipt.read_unix_ms,
    }
  } else if record.lifecycle == Read &&
    membership_created_unix_ms > record.updated_unix_ms {
    // Old snapshots stored a single shared read time. Earlier members retain
    // the legacy view. A later member starts from the original unread event.
    {
      ..record,
      lifecycle: Unread,
      updated_unix_ms: record.event.created_unix_ms,
    }
  } else {
    record
  }
}

///|
async fn NotificationStore::write_tenant_read_unlocked(
  self : NotificationStore,
  record : @notifications.NotificationRecord,
  tenant_ref : String,
  subject_ref : String,
  read_unix_ms : Int64,
) -> Unit {
  let reads : Map[(String, String), TenantNotificationRead] = Map([])
  for key, receipt in self.tenant_reads {
    if self.records.get(receipt.notification_id) is Some(current) &&
      receipt.matches_event(current.event) &&
      current.event.expires_unix_ms.map_or(true, expiry => expiry > read_unix_ms) {
      reads[key] = receipt
    }
  }
  let notification_id = record.event.notification_id
  reads[(notification_id, subject_ref)] = {
    notification_id,
    tenant_ref,
    subject_ref,
    event_created_unix_ms: record.event.created_unix_ms,
    read_unix_ms,
  }
  let receipts = reads.values().to_array()
  receipts.sort_by((left, right) => {
    let event_order = left.notification_id.compare(right.notification_id)
    if event_order != 0 {
      event_order
    } else {
      left.subject_ref.compare(right.subject_ref)
    }
  })
  let snapshot : TenantReadSnapshot = {
    schema_version: tenant_read_schema,
    receipts,
  }
  let payload = Json(snapshot).stringify()
  match self.persistence {
    NotificationFile(path) => write_snapshot_file(path + ".reads", payload)
    NotificationPostgres(database) =>
      database.save_opaque_snapshot(
        tenant_read_domain, tenant_read_schema, payload,
      )
  }
  self.tenant_reads = reads
}
