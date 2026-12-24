///|
/// Only the pair supervisor publishes these fields. The control plane
/// never accepts executable paths, remote commands or deployment flags.
#derive(FromJson, ToJson)
priv struct ReleaseView {
  current : String
  alternate : String
  operation : String
  phase : String
  nodes : String
  context_tokens : Int32
  max_output_tokens : Int32?
  lanes : Int32
  shared_kv : Bool
  updated : UInt64
}

///|
#derive(FromJson)
priv struct ReleaseIntent {
  current : String
  target : String
  operation : String
}

///|
fn ReleaseView::accepts(view : ReleaseView, req : ReleaseIntent) -> Bool {
  (view.phase == "ready" || view.phase == "restored") &&
  (req.operation == "switch" || req.operation == "rollback") &&
  req.operation == view.operation &&
  req.current == view.current &&
  req.target == view.alternate &&
  req.target != req.current &&
  !req.target.is_empty()
}

///|
async fn read_release(dir : String) -> ReleaseView? {
  let state : ReleaseView = @json.from_json(
    @json.parse(@fs.read_file(dir + "/state.json").text()),
  ) catch {
    _ => return None
  }
  if @env.now() > state.updated + 45000UL {
    return Some({ ..state, phase: "offline", operation: "none", })
  }
  Some(state)
}

///|
async fn ChatQueue::draining(q : ChatQueue) -> Bool {
  if q.publishing {
    return true
  }
  guard q.maintenance && @env.get_env_var("LUNANEXA_RELEASE_DIR") is Some(dir) else {
    return false
  }
  if read_release(dir) is Some(v) &&
    (
      v.phase == "ready" ||
      v.phase == "restored" ||
      v.phase == "offline" ||
      v.phase == "failed"
    ) &&
    !(try {
      ignore(@fs.read_file(dir + "/request.json"))
      true
    } catch {
      _ => false
    }) {
    q.maintenance = false
  }
  q.publishing || q.maintenance
}

///|
async fn ApiService::inference_release(
  self : ApiService,
  verb : ApiMethod,
  headers : Map[String, String],
  body : String,
) -> HttpReply {
  guard self.operator_identity(headers) is Some(operator) else {
    return api_error(
      401, "Unauthenticated", "valid operator authority is required", false,
    )
  }
  guard @env.get_env_var("LUNANEXA_RELEASE_DIR") is Some(dir) &&
    read_release(dir) is Some(view) else {
    return api_error(503, "Unavailable", "release supervisor unavailable", true)
  }
  if verb == Get {
    return json_reply(200, Json(view))
  }
  guard verb == Post &&
    (Some(@json.from_json(@json.parse(body))) catch { _ => None }) is Some(req) &&
    view.accepts(req) else {
    return api_error(
      409, "ReleaseChanged", "refresh the running version before switching", false,
    )
  }
  let q = self.chat_queue
  guard !q.publishing && q.waiting.is_empty() && q.active.is_empty() else {
    return api_error(
      409, "InferenceBusy", "wait for active requests to finish", true,
    )
  }
  q.publishing = true
  defer {
    q.publishing = false
  }
  let intent : Json = {
    "current": Json(req.current),
    "target": Json(req.target),
    "operation": Json(req.operation),
    "issued": Json(@env.now()),
  }
  try {
    @fs.write_file(dir + "/request.new", intent.stringify(), permission=0o600)
    @fs.rename(dir + "/request.new", dir + "/request.json", replace=false)
  } catch {
    _ =>
      return api_error(
        409, "ReleasePending", "release request unavailable or already pending",
        true,
      )
  }
  q.maintenance = true
  self.operator_audit_as(
    operator,
    "inference_release",
    req.target,
    req.operation,
  )
  json_reply(202, { "accepted": true })
}
