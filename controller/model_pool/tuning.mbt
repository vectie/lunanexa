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
