///|
#derive(FromJson)
priv struct Bundle {
  label : String
  binary : String
  manifests : Array[String]
  min_free_mib : Int64
  max_output_tokens : Int32?
}

///|
#derive(FromJson)
priv struct PairPlan {
  baseline : Bundle
  candidate : Bundle
  nodes : String
  lanes : Int32
  context_tokens : Int32
  shared_kv : Bool
}

///|
#derive(FromJson)
priv struct Change {
  current : String
  target : String
  operation : String
  issued : UInt64
}

///|
fn PairPlan::version(self : PairPlan, next : Bool) -> Bundle {
  if next {
    self.candidate
  } else {
    self.baseline
  }
}

///|
fn PairPlan::valid(self : PairPlan, c : Change, now : UInt64) -> Bool {
  let next = c.operation == "switch"
  (next || c.operation == "rollback") &&
  now >= c.issued &&
  now - c.issued <= 30000UL &&
  c.current == self.version(!next).label &&
  c.target == self.version(next).label
}

///|
async fn PairPlan::publish(
  self : PairPlan,
  dir : String,
  next : Bool,
  phase : String,
) -> Unit {
  let state : Json = {
    "current": Json(self.version(next).label),
    "alternate": Json(self.version(!next).label),
    "phase": Json(phase),
    "nodes": Json(self.nodes),
    "lanes": Json(self.lanes),
    "context_tokens": Json(self.context_tokens),
    "shared_kv": Json(self.shared_kv),
    "operation": Json(
      if phase != "ready" && phase != "restored" {
        "none"
      } else if next {
        "rollback"
      } else {
        "switch"
      },
    ),
    "updated": Json(@env.now()),
  }
  if self.version(next).max_output_tokens is Some(limit) &&
    state is Object(fields) {
    fields["max_output_tokens"] = Json(limit)
  }
  @fs.write_file(dir + "/state.next", state.stringify(), permission=0o600)
  @fs.rename(dir + "/state.next", dir + "/state.json", replace=true)
}

///|
/// Only signed-off, host-owned manifests are selectable. No browser string
/// is included in the remote command or used as a filesystem path.
async fn release_command(t : NativeTarget, command : String) -> String {
  @async.with_timeout(14000, () => {
    native_remote(t, [
      "set -eu; u=\{t.unit}; cd ~/.config/lunanexa-release; " + command,
    ])
  })
  .trim()
  .to_owned()
}

///|
fn sha_digest(s : String) -> Bool {
  s.length() == 64 && s.all(c => c is ('0'..<='9' | 'a'..<='f'))
}

///|
async fn PairPlan::observe(self : PairPlan) -> Bool? {
  let mut running = None
  for rank, t in native_targets() {
    let marker = if rank == 0 {
      "first-stage ready parallel=\{self.lanes} "
    } else {
      "TP2 RoCE ready rank=1"
    }
    let query =
      $|p=$(systemctl --user show "$u" -p MainPID --value)
      $|test "$p" -gt 1
      $|journalctl --user -u "$u" _PID="$p" -b -o cat | grep -qF '\{marker}'
      $|sha256sum "/proc/$p/exe" | cut -d' ' -f1
    let hash = release_command(
      t,
      query +
      "\ntest \"$p\" = \"$(systemctl --user show $u -p MainPID --value)\"",
    ) catch {
      _ => return None
    }
    let candidate = hash == self.candidate.binary
    if hash != self.version(candidate).binary ||
      (rank > 0 && running != Some(candidate)) {
      return None
    }
    running = Some(candidate)
  }
  running
}

///|
fn verify_bundle(v : Bundle, rank : Int32, next : Bool) -> String {
  let slot = if next { "dense" } else { "baseline" }
  (
    $|echo '\{v.manifests[rank]}  \{slot}.sha256' | sha256sum -c --quiet -
    $|sha256sum -c --quiet \{slot}.sha256
  )
}

///|
async fn PairPlan::check(self : PairPlan, next : Bool) -> Unit {
  for rank, t in native_targets() {
    let free = release_command(
      t,
      verify_bundle(self.baseline, rank, false) +
      "\n" +
      verify_bundle(self.candidate, rank, true) +
      "\ncat /proc/meminfo",
    )
    guard mem_available_kib(free) >= self.version(next).min_free_mib * 1024L else {
      raise Failure("insufficient memory for requested plan")
    }
  }
}

///|
async fn PairPlan::activate(
  self : PairPlan,
  dir : String,
  next : Bool,
  recovering : Bool,
) -> Unit {
  let ts = native_targets()
  let group = runtime_group()
  self.publish(dir, !next, if recovering { "recovering" } else { "stopping" })
  for i in group.stop_order {
    ignore(release_command(ts[i], "systemctl --user stop --no-block $u"))
  }
  for _ in 0..<24 {
    if native_state(native_observe()) == "Stopped" {
      break
    }
    @async.sleep(1000)
  }
  guard native_state(native_observe()) == "Stopped" else {
    raise Failure("stop timed out")
  }
  let slot = if next { "dense" } else { "baseline" }
  for rank, t in ts {
    let install =
      $|d="$HOME/.config/systemd/user/$u.d"
      $|install -m 600 \{slot}.conf "$d/zzz-release.new"
      $|mv "$d/zzz-release.new" "$d/zzz-release.conf"
      $|systemctl --user daemon-reload
      $|systemctl --user reset-failed "$u" 2>/dev/null || true
    ignore(
      release_command(
        t,
        verify_bundle(self.version(next), rank, next) + "\n" + install,
      ),
    )
  }
  self.publish(dir, !next, if recovering { "recovering" } else { "loading" })
  for i in group.start_order {
    ignore(release_command(ts[i], "systemctl --user start --no-block $u"))
  }
  self.wait_ready(dir, next, recovering, @env.now())
}

///|
async fn PairPlan::wait_ready(
  self : PairPlan,
  dir : String,
  next : Bool,
  recovering : Bool,
  start : UInt64,
) -> Unit {
  let ts = native_targets()
  while @env.now() >= start && @env.now() - start < 300000UL {
    @async.sleep(5000)
    self.publish(dir, !next, if recovering { "recovering" } else { "checking" })
    if self.observe() == Some(next) {
      for t in ts {
        let free = mem_available_kib(release_command(t, "cat /proc/meminfo"))
        guard free >= 1536L * 1024L else {
          raise Failure("low memory after load")
        }
      }
      return
    }
  }
  raise Failure("pair readiness timed out")
}

///|
#derive(FromJson)
priv struct Progress {
  phase : String
  current : String
  alternate : String
  updated : UInt64
}

///|
/// A request file alone never grants permission to execute a stale command.
/// Only resume a transition that published its first phase for this intent.
fn Progress::matches(p : Progress, c : Change) -> Bool {
  guard p.updated >= c.issued else { return false }
  if p.phase == "recovering" {
    p.current == c.target && p.alternate == c.current
  } else {
    ["checking", "loading", "stopping"].contains(p.phase) &&
    p.current == c.current &&
    p.alternate == c.target
  }
}

///|
async fn PairPlan::change(self : PairPlan, dir : String, c : Change) -> String {
  let next = c.operation == "switch"
  guard self.valid(c, c.issued) else { return "failed" }
  let prior : Progress? = Some(
    @json.from_json(@json.parse(@fs.read_file(dir + "/state.json").text())),
  ) catch {
    _ => None
  }
  if prior is Some(p) && p.matches(c) {
    // A supervisor restart while loading must neither resubmit the change
    // nor strand the pair half installed. Wait for this attempt before undoing.
    if p.phase == "recovering" {
      self.wait_ready(dir, !next, true, p.updated) catch {
        _ => self.activate(dir, !next, true)
      }
      return "restored"
    }
    if p.phase != "stopping" {
      self.wait_ready(dir, next, false, c.issued) catch {
        _ => {
          self.activate(dir, !next, true)
          return "restored"
        }
      }
      return "ready"
    }
    self.activate(dir, !next, true)
    return "restored"
  }
  guard self.valid(c, @env.now()) && self.observe() == Some(!next) else {
    return "failed"
  }
  self.check(next) catch {
    _ => {
      println("preflight rejected")
      return "restored"
    }
  }
  self.activate(dir, next, false) catch {
    _ => {
      println("candidate unavailable, restoring previous pair")
      self.activate(dir, !next, true)
      return "restored"
    }
  }
  "ready"
}

///|
async fn release_watch(dir : String) -> Unit {
  let plan : PairPlan = @json.from_json(
    @json.parse(required("LUNANEXA_RELEASE_PLAN")),
  )
  guard native_pair_enabled() &&
    native_targets().length() == 2 &&
    plan.candidate.binary != plan.baseline.binary &&
    plan.candidate.label != plan.baseline.label &&
    [plan.baseline, plan.candidate].all(b => {
      sha_digest(b.binary) &&
      b.manifests.length() == 2 &&
      b.manifests.all(sha_digest) &&
      b.min_free_mib >= 0L &&
      b.max_output_tokens.map_or(true, n => n > 0)
    }) else {
    raise Failure("invalid pair plan")
  }
  let mut phase = "ready"
  let mut current = false
  let mut last = 0UL
  while true {
    let intent : Change? = Some(
      @json.from_json(@json.parse(@fs.read_file(dir + "/request.json").text())),
    ) catch {
      _ => None
    }
    if intent is Some(c) {
      phase = plan.change(dir, c) catch { _ => "failed" }
      @fs.rename(dir + "/request.json", dir + "/last.json", replace=true)
      last = 0UL
    }
    if @env.now() >= last + 10000UL {
      match plan.observe() {
        Some(actual) => {
          current = actual
          plan.publish(
            dir,
            current,
            if phase == "restored" {
              phase
            } else {
              "ready"
            },
          )
        }
        None =>
          plan.publish(
            dir,
            current,
            if phase == "failed" {
              phase
            } else {
              "offline"
            },
          )
      }
      last = @env.now()
    }
    @async.sleep(750)
  }
}
