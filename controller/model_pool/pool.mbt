///|
pub type Transport = async (String, String, Json?) -> (Int32, Json)

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct Target {
  deployment : String
  node_id : String
  kube_node : String
  cache_root : String
}

///|
pub extend Target with Eq::{equal, not_equal}

///|
pub extend Target with ToJson::{to_json}

///|
pub extend Target with FromJson::{from_json}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct Selection {
  model_id : String
  version : String
  model_alias : String
  served_model : String
  artifact : @contracts.ArtifactRef
}

///|
pub extend Selection with Eq::{equal, not_equal}

///|
pub extend Selection with ToJson::{to_json}

///|
pub extend Selection with FromJson::{from_json}

///|
#derive(ToJson, FromJson)
struct SavedReplica {
  target : Target
  uid : String
  spec : Json
}

///|
pub extend SavedReplica with ToJson::{to_json}

///|
pub extend SavedReplica with FromJson::{from_json}

///|
#derive(ToJson, FromJson)
struct Journal {
  replicas : Array[SavedReplica]
  selection : Selection?
  generation : Int64
  switched : Array[String]
  active : Bool?
  speculative_tokens : Int32?
  tuning : Tuning?
  selected_nodes : Array[String]?
  node_names : Map[String, String]?
}

///|
pub extend Journal with ToJson::{to_json}

///|
pub extend Journal with FromJson::{from_json}

///|
#derive(Debug, Eq)
pub(all) suberror PoolError {
  InvalidConfiguration
  InvalidDeployment
  OutsideScope
  NotAdopted
  Conflict
  Unavailable
}

///|
pub extend PoolError with Debug::{to_repr}

///|
pub extend PoolError with Eq::{equal, not_equal}

///|
pub struct Pool {
  transport : Transport
  namespace_name : String
  targets : Array[Target]
  path : String
  runtime_image : String
  profiles : Array[RuntimeProfile]
  mut journal : Journal
  mutex : @async.Mutex
}

///|
pub(all) struct ReplicaIntent {
  node_id : String
  desired_running : Bool
  changes_runtime : Bool
}

///|
fn resource_name(value : String) -> Bool {
  value != "" &&
  value.length() <= 253 &&
  value.all(c => c is ('a'..<='z' | '0'..<='9' | '-' | '.'))
}

///|
pub async fn Pool::open(
  transport : Transport,
  namespace_name : String,
  targets : Array[Target],
  path : String,
  runtime_image~ : String = "",
  profiles~ : Array[RuntimeProfile] = [],
) -> Pool {
  let nodes : Map[String, Bool] = Map([])
  let names : Map[String, Bool] = Map([])
  if !resource_name(namespace_name) ||
    targets.is_empty() ||
    !path.has_prefix("/") ||
    path.contains("..") {
    raise PoolError::InvalidConfiguration
  }
  for target in targets {
    if !resource_name(target.deployment) ||
      !resource_name(target.kube_node) ||
      !@contracts.valid_identifier(target.node_id, maximum_length=128) ||
      nodes.contains(target.node_id) ||
      names.contains(target.deployment) ||
      !target.cache_root.has_prefix("/") ||
      target.cache_root == "/" ||
      target.cache_root.contains("..") ||
      target.cache_root.has_suffix("/") {
      raise PoolError::InvalidConfiguration
    }
    nodes[target.node_id] = true
    names[target.deployment] = true
  }
  let journal : Journal = if @fs.exists(path) {
    @json.from_json(@json.parse(@fs.read_file(path).text()))
  } else {
    {
      replicas: [],
      selection: None,
      generation: 0L,
      switched: [],
      active: None,
      speculative_tokens: None,
      tuning: None,
      selected_nodes: None,
      node_names: None,
    }
  }
  if !journal.replicas.is_empty() &&
    journal.replicas.map(r => r.target) != targets {
    raise PoolError::Conflict
  }
  if journal.selected_nodes is Some(nodes) &&
    (
      nodes.is_empty() ||
      targets.count_if(t => nodes.contains(t.node_id)) != nodes.length()
    ) {
    raise PoolError::InvalidConfiguration
  }
  {
    transport,
    namespace_name,
    targets,
    path,
    runtime_image,
    profiles,
    journal,
    mutex: Mutex(),
  }
}

///|
pub fn Pool::targets(self : Pool) -> Array[Target] {
  self.targets.copy()
}

///|
pub fn Pool::selection(self : Pool) -> Selection? {
  self.journal.selection
}

///|
pub fn Pool::generation(self : Pool) -> Int64 {
  self.journal.generation
}

///|
pub fn Pool::adopted(self : Pool) -> Bool {
  self.journal.replicas.length() == 4
}

///|
pub fn Pool::switched(self : Pool) -> Array[String] {
  self.journal.switched.copy()
}

///|
pub fn Pool::active(self : Pool) -> Bool {
  self.journal.active == Some(true)
}

///|
pub async fn Pool::activate(self : Pool) -> Unit {
  self.mutex.acquire()
  defer self.mutex.release()
  if !self
    .selected_targets()
    .all(t => self.journal.switched.contains(t.node_id)) {
    raise PoolError::Conflict
  }
  self.save({ ..self.journal, active: Some(true), })
}

///|
fn Pool::target(self : Pool, node_id : String) -> Target raise PoolError {
  self.targets
  .iter()
  .find_first(t => t.node_id == node_id)
  .unwrap_or_else(() => raise OutsideScope)
}

///|
fn Pool::resource_path(self : Pool, target : Target) -> String {
  "/apis/apps/v1/namespaces/\{self.namespace_name}/deployments/\{target.deployment}"
}

///|
async fn Pool::save(self : Pool, next : Journal) -> Unit {
  let partial = self.path + ".partial"
  @fs.write_file(
    partial,
    Json(next).stringify(),
    create_mode=CreateOrTruncate,
    permission=0o600,
    sync=Full,
  )
  @fs.rename(partial, self.path, replace=true)
  self.journal = next
}

///|
async fn Pool::read(self : Pool, target : Target) -> Json {
  let (status, value) = (self.transport)(
    "GET",
    self.resource_path(target),
    None,
  )
  if status != 200 {
    raise PoolError::Unavailable
  }
  guard value
    is {
      "metadata": {
        "name": String(name),
        "uid": String(_),
        "resourceVersion": String(_),
        ..
      },
      "spec": {
        "template": {
          "spec": {
            "nodeSelector": { "kubernetes.io/hostname": String(node), .. },
            ..
          },
          ..
        },
        ..
      },
      ..
    } &&
    name == target.deployment &&
    node == target.kube_node else {
    raise PoolError::InvalidDeployment
  }
  value
}

///|
/// Capture original specs once. Repeating adoption never replaces rollback data.
pub async fn Pool::adopt(self : Pool) -> Unit {
  self.mutex.acquire()
  defer self.mutex.release()
  if self.adopted() {
    return
  }
  let replicas : Array[SavedReplica] = []
  for target in self.targets {
    guard self.read(target)
      is { "metadata": { "uid": String(uid), .. }, "spec": spec, .. } else {
      raise PoolError::InvalidDeployment
    }
    replicas.push({ target, uid, spec, })
  }
  self.save({ ..self.journal, replicas, })
}

///|
pub async fn Pool::select(self : Pool, selection : Selection) -> Unit {
  self.mutex.acquire()
  defer self.mutex.release()
  if !self.adopted() {
    raise PoolError::NotAdopted
  }
  if !@contracts.valid_sha256_digest(selection.artifact.digest) ||
    !selection.artifact.uri.has_prefix("modelstore://") ||
    !@contracts.valid_identifier(selection.served_model, maximum_length=128) ||
    selection.artifact.size_bytes <= 0L {
    raise PoolError::InvalidConfiguration
  }
  if self.journal.selection == Some(selection) {
    return
  }
  if !self.journal.switched.is_empty() {
    raise PoolError::Conflict
  }
  self.save({
    ..self.journal,
    selection: Some(selection),
    generation: self.journal.generation + 1L,
  })
}

///|
async fn Pool::patch_deployment(
  self : Pool,
  target : Target,
  patch : Json,
) -> Unit {
  let (status, _) = (self.transport)(
    "PATCH",
    self.resource_path(target),
    Some(patch),
  )
  if status < 200 || status >= 300 {
    raise PoolError::Unavailable
  }
}
