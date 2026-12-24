///|
async test "GPU alerts deduplicate through restart and only have operator in-app delivery" {
  let dir = @fs.tmpdir(prefix="lunanexa-gpu-")
  let path = "\{dir}/events.json"
  let s = @notification_store.NotificationStore::open(path)
  let f : @gpu.Finding = {
    key: "boot-0-123-888",
    pid: 123,
    service: "Image",
    reason: "Unapproved",
    mib: 8123,
    seen: 10000L,
  }
  assert_eq(gpu_alert_revision(s, 10000L), None)
  report_gpu_event(s, "node-a", f, 10001L)
  let rev = gpu_alert_revision(s, 10001L)
  assert_true(rev is Some(_))
  report_gpu_event(s, "node-a", { ..f, mib: 8210, }, 10002L)
  let reopened = @notification_store.NotificationStore::open(path)
  report_gpu_event(reopened, "node-a", f, 10003L)
  let alerts = reopened.records_for_operators(10004L)
  assert_eq(gpu_alert_revision(reopened, 10004L), rev)
  assert_eq(alerts.length(), 1)
  assert_true(alerts[0].event.audience == PlatformOperators)
  assert_eq(alerts[0].event.parameters["service"], "Image")
  let snapshot = reopened.snapshot()
  assert_eq(snapshot.deliveries.length(), 1)
  assert_true(snapshot.deliveries[0].channel == InApp)
  gpu_gap(reopened, "node-a", true, 10005L)
  let outage = gpu_alert_revision(reopened, 10005L)
  assert_true(outage != rev)
  gpu_gap(reopened, "node-a", true, 10006L)
  gpu_gap(reopened, "node-a", false, 10007L)
  assert_true(gpu_alert_revision(reopened, 10007L) != outage)
  assert_eq(reopened.records_for_operators(10008L).length(), 2)
  assert_eq(
    reopened
    .records_for_operators(10008L)
    .count_if(r => r.lifecycle == Resolved),
    1,
  )
  assert_true(reopened.snapshot().deliveries.all(d => d.channel == InApp))
}
