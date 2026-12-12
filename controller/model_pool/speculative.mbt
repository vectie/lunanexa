///|
pub fn Pool::speculative_tokens(self : Pool) -> Int32 {
  self.journal.speculative_tokens.unwrap_or(0)
}

///|
pub fn Pool::runtime_image(self : Pool) -> String {
  self.runtime_image
}

///|
#derive(Eq, ToJson)
pub(all) struct ReplicaConfiguration {
  speculative_tokens : Int32
  ready : Bool
}

///|
pub extend ReplicaConfiguration with Eq::{equal, not_equal}

///|
pub extend ReplicaConfiguration with ToJson::{to_json}

///|
/// Reading old journal state never grants deployment authority. Only observe
/// a digest-pinned immutable controller deployment without command overrides.
pub async fn Pool::configuration(
  self : Pool,
  node_id : String,
) -> ReplicaConfiguration {
  let target = self.target(node_id)
  let value = self.read(target)
  let ready = self.selection() is Some(selection) &&
    self.runtime_image.has_prefix("lunaflux@sha256:") &&
    value
    is {
      "spec": {
        "template": {
          "metadata": {
            "annotations": {
              "lunanexa.io/model-artifact-digest": String(artifact),
              ..
            },
            ..
          },
          "spec": { "containers": [Object(container)], .. },
          ..
        },
        ..
      },
      ..
    } &&
    artifact == selection.artifact.digest &&
    container.get("image") == Some(Json(self.runtime_image)) &&
    !container.contains("args") &&
    !container.contains("command") &&
    deployment_single_replica_ready(value)
  { speculative_tokens: 0, ready, }
}
