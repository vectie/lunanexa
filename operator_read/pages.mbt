///|
/// Read-only operator pagination. Cursors are positions, never credentials.
/// Every request is independently authorized by the controller.
#derive(ToJson, FromJson, Eq)
pub(all) struct PageQuery {
  list : String
  query : String
  account_id : String
  cursor : String
}

///|
pub extend PageQuery with ToJson::{to_json}

///|
pub extend PageQuery with FromJson::{from_json}

///|
pub extend PageQuery with Eq::{equal, not_equal}

///|
/// One approved model release in the controller's bounded timing window.
#derive(Eq, ToJson, FromJson)
pub(all) struct ReleaseTiming {
  model : String
  revision : String
  counts : Map[String, Int32]
}

///|
/// Items use the existing list's public read projection. Only the selected
/// window is projected; counts describe the full filtered result.
#derive(ToJson, FromJson)
pub(all) struct ReadPage {
  release_timings : Array[ReleaseTiming]?
  items : Array[Json]
  total : Int32
  page : Int32
  previous_cursor : String
  next_cursor : String
  summary : Map[String, Int32]
}

///|
pub extend ReadPage with ToJson::{to_json}

///|
pub extend ReadPage with FromJson::{from_json}
