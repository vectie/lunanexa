///|
// Only requests and stream reads are wrapped as network failures. Never turn
// local I/O errors, operator cancellations or integrity errors into retries.
priv suberror TransferInterruption {
  Transport
  HttpStatus(Int32)
  ShortRead
  RoutePending
}

///|
fn temporary_status(status : Int32) -> Bool {
  status == 408 || status == 429 || (status >= 500 && status <= 599)
}

///|
async fn[T] network_io(f : async () -> T) -> T {
  @async.with_timeout(45000, f) catch {
    _ => raise Transport
  }
}

///|
async fn[T] resume_transfer(
  cancelled : async () -> Bool,
  attempt : async () -> T,
) -> T {
  let mut delay = 1000
  for retries = 0; ; retries = retries + 1 {
    if cancelled() {
      raise ImportCancelled
    }
    try attempt() catch {
      err => {
        let reason = match err {
          TransferInterruption::Transport => "transport"
          TransferInterruption::ShortRead => "short-read"
          TransferInterruption::HttpStatus(code) => "http-\{code}"
          TransferInterruption::RoutePending => "route-pending"
          _ => raise err
        }
        if retries >= 8 && !(err is TransferInterruption::RoutePending) {
          println("[model-source] retries exhausted: \{reason}")
          raise UpstreamRejected
        }
        println(
          "[model-source] retry \{retries + 1}: \{reason}, delay_ms=\{delay}",
        )
        for remaining = delay; remaining > 0; remaining = remaining - 500 {
          if cancelled() {
            raise ImportCancelled
          }
          @async.sleep(500)
        }
        delay = (delay * 2).min(60000)
      }
    } noraise {
      result => return result
    }
  }
}

///|
async fn verified_file(
  path : String,
  expected : String,
  cancelled : async () -> Bool,
) -> Bool {
  // No shell interpretation, no inherited credentials. The Linux image
  // includes coreutils. Non-Linux developer builds keep the portable check.
  if @fs.exists("/usr/bin/sha256sum") {
    let output = @shell.Cmd(
      "/usr/bin/sha256sum",
      ["--", path],
      inherit_env=false,
    ).output()
    output.check()
    if cancelled() {
      raise ImportCancelled
    }
    return output.stdout().has_prefix(expected + "  ")
  }
  let file = @fs.open(path, mode=ReadOnly)
  defer file.close()
  let check = @crypto.SHA256::new()
  while file.read_some(max_len=1048576) is Some(chunk) {
    if cancelled() {
      raise ImportCancelled
    }
    check.update(chunk)
  }
  @crypto.bytes_to_hex_string(check.finalize()) == expected
}

///|
// A host observer issues a short-lived receipt for this particular pod after
// checking both the actual route and its terminal no-fallback rule.
fn current_route(receipt : String, uid : String, now_ms : Int64) -> Bool {
  guard receipt.trim().split(" ").collect() is [identity, seconds] &&
    identity == uid &&
    uid != "" else {
    return false
  }
  let stamp = @string.parse_int64(seconds) catch { _ => return false }
  let age = now_ms / 1000L - stamp
  age >= 0L && age < 45L
}

///|
async fn check_download_route() -> Unit {
  let path = @env.get_env_var("LUNANEXA_MODEL_SOURCE_ROUTE_FILE")
  let uid = @env.get_env_var("LUNANEXA_MODEL_SOURCE_ROUTE_UID")
  if path is None && uid is None {
    return
  }
  guard path is Some(path) && uid is Some(uid) else { raise RoutePending }
  let receipt = @fs.read_file(path).text() catch { _ => raise RoutePending }
  if !current_route(receipt, uid, @async.now()) {
    raise RoutePending
  }
}
