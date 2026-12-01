///|
/// Omitted fields preserve the pinned runtime's defaults, including old journals.
#derive(Eq, ToJson, FromJson)
pub(all) struct Tuning {
  prefix_caching : Bool?
  cache_aware_routing : Bool
  chunked_prefill : Bool?
  max_num_batched_tokens : Int32
}

///|
pub extend Tuning with Eq::{equal, not_equal}

///|
pub extend Tuning with ToJson::{to_json}

///|
pub extend Tuning with FromJson::{from_json}

///|
pub fn default_tuning() -> Tuning {
  {
    prefix_caching: None,
    cache_aware_routing: false,
    chunked_prefill: None,
    max_num_batched_tokens: 0,
  }
}

///|
pub fn Pool::tuning(self : Pool) -> Tuning {
  self.journal.tuning.unwrap_or_else(default_tuning)
}

///|
pub async fn Pool::set_tuning(self : Pool, tuning : Tuning) -> Unit {
  self.mutex.acquire()
  defer self.mutex.release()
  if ![0, 512, 1024, 2048, 4096, 8192, 16384].contains(
      tuning.max_num_batched_tokens,
    ) ||
    (tuning.cache_aware_routing && tuning.prefix_caching != Some(true)) ||
    (tuning.max_num_batched_tokens > 0 && tuning.chunked_prefill != Some(true)) ||
    tuning.chunked_prefill == Some(false) {
    raise PoolError::InvalidConfiguration
  }
  if !self.adopted() || self.selection() is None {
    raise PoolError::NotAdopted
  }
  if self.tuning() != tuning {
    self.save({
      ..self.journal,
      tuning: Some(tuning),
      generation: self.journal.generation + 1L,
    })
  }
}

///|
fn append_tuning_args(args : Array[String], tuning : Tuning) -> Unit {
  if tuning.prefix_caching is Some(enabled) {
    args.push(
      if enabled {
        "--enable-prefix-caching"
      } else {
        "--no-enable-prefix-caching"
      },
    )
  }
  if tuning.chunked_prefill == Some(true) {
    args.push("--enable-chunked-prefill")
  }
  if tuning.max_num_batched_tokens > 0 {
    args.push("--max-num-batched-tokens")
    args.push(tuning.max_num_batched_tokens.to_string())
  }
}

///|
fn managed_tuning_suffix(args : ArrayView[String]) -> Bool {
  let args = match args {
    ["--enable-prefix-caching" | "--no-enable-prefix-caching", .. rest] => rest
    _ => args
  }
  let args = match args {
    ["--enable-chunked-prefill", .. rest] => rest
    _ => args
  }
  args is ([] | ["--max-num-batched-tokens", _])
}

///|
pub(all) enum ReplicaSettingsChange {
  Tune(Tuning)
  SetSpeculativeTokens(Int32)
}

///|
async fn Pool::replica_settings_patch(
  self : Pool,
  node_id : String,
  change : ReplicaSettingsChange,
) -> (Target, Json)? {
  guard self.selected_targets().any(target => target.node_id == node_id) else {
    raise PoolError::OutsideScope
  }
  // A prepared selection keeps its tuning in the journal until explicit
  // switch adopts that selection on the replica.
  guard self.journal.switched.contains(node_id) else { return None }
  guard self.selection() is Some(selection) else { raise PoolError::NotAdopted }
  let target = self.target(node_id)
  guard self.read(target)
    is {
      "metadata": { "uid": String(uid), "resourceVersion": String(version), .. },
      "spec": {
        "template": { "spec": { "containers": Array(containers), .. }, .. },
        ..
      },
      ..
    } &&
    self.journal.replicas.any(replica => {
      replica.target == target && replica.uid == uid
    }) else {
    raise PoolError::InvalidDeployment
  }
  for index, container in containers {
    if container
      is { "name": "vllm", "command": ["vllm"], "args": Array(raw), .. } {
      let actual : Array[String] = @json.from_json(Json(raw))
      let profile = self.runtime_profile(selection.artifact.digest)
      let tokens = observed_speculative_tokens(actual)
      let base = runtime_args(selection, tokens, profile~)
      let extent = base.length()
      guard tokens >= 0 &&
        actual.length() >= extent &&
        actual[:extent] == base[:] &&
        managed_tuning_suffix(actual[extent:]) else {
        raise PoolError::InvalidDeployment
      }
      let desired = match change {
        Tune(tuning) => {
          append_tuning_args(base, tuning)
          base
        }
        SetSpeculativeTokens(tokens) => {
          let desired = runtime_args(selection, tokens, profile~)
          for arg in actual[extent:] {
            desired.push(arg)
          }
          desired
        }
      }
      if actual == desired {
        return None
      }
      let patch : Json = [
        { "op": "test", "path": "/metadata/uid", "value": uid },
        { "op": "test", "path": "/metadata/resourceVersion", "value": version },
        {
          "op": "replace",
          "path": "/spec/template/spec/containers/\{index}/args",
          "value": Json(desired),
        },
      ]
      return Some((target, patch))
    }
  }
  raise PoolError::InvalidDeployment
}

///|
/// A stopped or rolling replica can already have the correct configuration.
pub async fn Pool::replica_settings_need_update(
  self : Pool,
  node_id : String,
  change : ReplicaSettingsChange,
) -> Bool {
  self.replica_settings_patch(node_id, change) is Some(_)
}

///|
/// Update only the adopted template's managed runtime arguments. The caller
/// verifies resource authority and cached weights before applying the change.
pub async fn Pool::apply_replica_settings(
  self : Pool,
  node_id : String,
  change : ReplicaSettingsChange,
) -> Unit {
  self.mutex.acquire()
  defer self.mutex.release()
  let matches_intent = match change {
    Tune(tuning) => self.tuning() == tuning
    SetSpeculativeTokens(tokens) => self.speculative_tokens() == tokens
  }
  guard matches_intent else { raise PoolError::Conflict }
  guard self.replica_settings_patch(node_id, change) is Some((target, patch)) else {
    return
  }
  let (status, _) = (self.transport)(
    "PATCH",
    self.resource_path(target),
    Some(patch),
  )
  if status < 200 || status >= 300 {
    raise PoolError::Unavailable
  }
}
