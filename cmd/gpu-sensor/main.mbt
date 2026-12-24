///|
extern "c" fn sample() -> Bytes = "ln_gpu_sample"

///|
extern "c" fn identity(pid : Int32) -> Bytes = "ln_gpu_identity"

///|
#derive(FromJson)
priv struct Rule {
  service : String
  role : String
  uid : String
  executable : String
  comm : String
  cgroup : String
  sha256 : String
}

///|
#derive(FromJson)
priv struct Policy {
  node : String
  rules : Array[Rule]
}

///|
priv struct Client {
  service : String
  reason : String
  pid : Int32
  key : String
  mib : Int32
}

///|
priv struct Cache {
  fingerprint : Bytes
  digest : String
}

///|
fn classify(
  rules : Array[Rule],
  id : Array[String],
  digest : String,
  graphics : Bool,
) -> (String, String) {
  guard id.length() == 6 else { return ("Unknown", "Unverified") }
  let name = if @gpu.identifier(id[2]) { id[2] } else { "Unknown" }
  for r in rules {
    if r.cgroup == id[4] &&
      r.uid == id[1] &&
      r.executable == id[3] &&
      r.comm == id[2] &&
      @gpu.identifier(r.service) {
      if r.sha256.length() != 64 || r.sha256 != digest {
        return (name, "Changed")
      }
      return match r.role {
        "graphics" if graphics => (r.service, "OS")
        "llm" => (r.service, "LLM")
        _ => (r.service, "Unapproved")
      }
    }
  }
  (name, if id[3].has_suffix(" (deleted)") { "Changed" } else { "Unapproved" })
}

///|
async fn hash_exe(pid : Int32, fingerprint : Bytes) -> String {
  let (rc, data, _) = @async.with_timeout(2000, () => {
    @process.collect_output(
      "/usr/bin/sha256sum",
      ["/proc/\{pid}/exe"],
      inherit_env=false,
    )
  })
  guard rc == 0 && identity(pid) == fingerprint else { return "" }
  data.text().split(" ").to_array()[0].to_owned()
}

///|
async fn clients(
  policy : Policy,
  boot : String,
  cache : Map[Int32, Cache],
) -> Array[Client] {
  let lines = @utf8.decode(sample())
  if lines == "error" {
    raise Failure("NVML sample unavailable")
  }
  let seen : Map[String, Bool] = Map([])
  let current : Map[Int32, Cache] = Map([])
  let result : Array[Client] = []
  for line in lines.split("\n") {
    if line == "" {
      continue
    }
    let row = line.split(" ").to_array()
    guard row.length() == 4 else { raise Failure("NVML sample invalid") }
    let pid = @string.parse_int(row[1])
    let mib = @string.parse_int(row[2])
    // A CUDA + graphics client occurs in both lists. Compute is enumerated first.
    let pair = "\{row[0]}-\{pid}"
    if seen.contains(pair) {
      continue
    }
    seen[pair] = true
    let raw = identity(pid)
    let fields = @utf8.decode(raw) catch { _ => "" }
    let id = fields.split("\t").map(s => s.to_owned()).to_array()
    let digest = match cache.get(pid) {
      Some(c) if c.fingerprint == raw => c.digest
      _ if id.length() == 6 &&
        policy.rules.any(r => r.executable == id[3] && r.cgroup == id[4]) =>
        hash_exe(pid, raw) catch {
          _ => ""
        }
      _ => ""
    }
    if digest != "" {
      current[pid] = { fingerprint: raw, digest, }
    }
    let (service, reason) = classify(policy.rules, id, digest, row[3] == "G")
    let start = if id.length() == 6 { id[0] } else { "0" }
    result.push({
      service,
      reason,
      pid,
      key: "\{boot}-\{pair}-\{start}-\{reason}",
      mib,
    })
  }
  cache.clear()
  for k, v in current {
    cache[k] = v
  }
  result
}

///|
fn aggregate(
  node : String,
  now : Int64,
  healthy : Bool,
  rows : Array[Client],
  previous : Array[@gpu.Finding],
) -> @gpu.Frame {
  let events : Array[@gpu.Finding] = []
  let totals : Map[String, Int32] = Map([])
  let keys : Map[String, Bool] = Map([])
  for row in rows {
    if row.reason == "OS" {
      continue
    }
    let old = totals.get(row.service).unwrap_or(0)
    totals[row.service] = if old < 0 || row.mib < 0 {
      -1
    } else {
      old + row.mib
    }
    if row.reason != "LLM" {
      keys[row.key] = true
      if events.length() < 128 {
        events.push({
          key: row.key,
          pid: row.pid,
          service: row.service,
          reason: row.reason,
          mib: row.mib,
          seen: now,
        })
      }
    }
  }
  for f in previous {
    if !keys.contains(f.key) &&
      f.seen >= now - 300000L &&
      f.seen <= now &&
      events.length() < 128 {
      events.push(f)
    }
  }
  let mut leader = ""
  let mut mib = -1
  for service, amount in totals {
    if amount < 0 {
      leader = "Unknown"
      mib = -1
      break
    }
    if amount > mib || (mib == amount && service < leader) {
      leader = service
      mib = amount
    }
  }
  {
    node,
    at: now,
    healthy: healthy && keys.length() <= 128,
    leader,
    mib,
    findings: events,
  }
}

///|
async fn publish(path : String, value : @gpu.Frame) -> Unit {
  let raw = Json(value).stringify()
  if raw.length() > 64000 {
    raise Failure("frame too large")
  }
  @fs.write_file(
    path + ".next",
    raw,
    create_mode=CreateOrTruncate,
    permission=0o640,
  )
  @fs.rename(path + ".next", path, replace=true)
}

///|
async fn run_sensor(config : String, path : String, once : Bool) -> Unit {
  let policy : Policy = @json.from_json(
    @json.parse(@fs.read_file(config).text()),
  )
  guard @gpu.identifier(policy.node) && policy.rules.length() <= 256 else {
    raise Failure("invalid sensor configuration")
  }
  let boot = @fs.read_file("/proc/sys/kernel/random/boot_id")
    .text()
    .trim()
    .to_owned()
  let cache = Map([])
  let mut previous = []
  for ;; {
    let rows = Some(clients(policy, boot, cache)) catch { _ => None }
    let frame = aggregate(
      policy.node,
      @async.now(),
      rows is Some(_),
      rows.unwrap_or([]),
      previous,
    )
    if once {
      println(Json(frame).stringify())
      return
    }
    publish(path, frame)
    previous = frame.findings
    @async.sleep(2000)
  }
}

///|
/// Poll the fixed read-only path through the management account's existing
/// host-key-pinned SSH channel. No credentials are transmitted to collectors.
async fn receive(node : String, target : String, path : String) -> Unit {
  guard @gpu.identifier(node) &&
    !target.has_prefix("-") &&
    target.split("@").to_array().length() == 2 &&
    target.split("@").all(s => @gpu.identifier(s.to_owned())) else {
    raise Failure("invalid peer")
  }
  let control = "/run/lunanexa-gpu-ssh/peer-%C"
  for ;; {
    try {
      let (rc, out, _) = @async.with_timeout(8000, () => {
        @process.collect_output("/usr/bin/ssh", [
          "-T", "-n", "-a", "-x", "-o", "BatchMode=yes", "-o", "StrictHostKeyChecking=yes",
          "-o", "ClearAllForwardings=yes", "-o", "ConnectTimeout=4", "-o", "ControlMaster=auto",
          "-o", "ControlPersist=30", "-o", "ServerAliveInterval=5", "-o", "ServerAliveCountMax=2",
          "-S", control, target, "/usr/bin/head", "-c", "64001", "/run/lunanexa-gpu/frame.json",
        ])
      })
      if rc == 0 && out.text().length() <= 64000 {
        let frame : @gpu.Frame = @json.from_json(@json.parse(out.text()))
        if frame.valid(node, @async.now()) {
          publish(path, frame)
        }
      }
    } catch {
      _ => () // The controller detects a missing or expired snapshot independently.
    }
    @async.sleep(2000)
  }
}

///|
async fn main {
  match @env.args() {
    [_, "collect", config, path] => run_sensor(config, path, false)
    [_, "inspect", config] => run_sensor(config, "", true)
    [_, "receive", node, target, path] => receive(node, target, path)
    _ => raise Failure("expected collect, inspect, or receive")
  }
}
