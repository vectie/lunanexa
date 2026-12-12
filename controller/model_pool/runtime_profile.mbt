///|
/// Reviewed runtime data binds artifacts to an architecture. Launch options
/// are immutable inputs to the signed deployment.
#derive(Eq, ToJson, FromJson)
pub(all) struct RuntimeProfile {
  artifact_digests : Array[String]
  architecture : String
}

///|
pub extend RuntimeProfile with Eq::{equal, not_equal}

///|
pub extend RuntimeProfile with ToJson::{to_json}

///|
pub extend RuntimeProfile with FromJson::{from_json}

///|
pub fn Pool::supports_artifact(
  self : Pool,
  digest : String,
  architectures : Array[String],
) -> Bool {
  self.profiles.any(p => {
    p.artifact_digests.contains(digest) &&
    architectures.contains(p.architecture)
  })
}
