///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum StreamEvent {
  Opened
  Chunk(sequence~ : Int32, output~ : Json)
  Usage(@contracts.Usage)
  Completed(receipt~ : String)
  Failed(@contracts.PublicError)
  Cancelled
}

///|
pub extend StreamEvent with Debug::{to_repr}

///|
pub extend StreamEvent with Eq::{not_equal, equal}

///|
pub extend StreamEvent with ToJson::{to_json}

///|
pub extend StreamEvent with FromJson::{from_json}

///|
#derive(Debug, Eq)
pub(all) suberror StreamError {
  Backpressure
  StreamClosed
}

///|
pub extend StreamError with Debug::{to_repr}

///|
pub extend StreamError with Eq::{not_equal, equal}

///|
pub struct StreamSession {
  workload_id : String
  capacity : Int32
  events : Array[StreamEvent]
  mut closed : Bool
  mut cancelled : Bool
}

///|
pub fn StreamSession::new(
  workload_id : String,
  capacity : Int32,
) -> StreamSession {
  {
    workload_id,
    capacity: capacity.max(1),
    events: [Opened],
    closed: false,
    cancelled: false,
  }
}

///|
pub fn StreamSession::workload_id(self : StreamSession) -> String {
  self.workload_id
}

///|
pub fn StreamSession::push(
  self : StreamSession,
  event : StreamEvent,
) -> Unit raise StreamError {
  if self.closed {
    raise StreamClosed
  }
  if self.events.length() >= self.capacity {
    raise Backpressure
  }
  self.events.push(event)
  match event {
    Completed(_) | Failed(_) | Cancelled => self.closed = true
    _ => ()
  }
}

///|
pub fn StreamSession::next(self : StreamSession) -> StreamEvent? {
  if self.events.length() == 0 {
    None
  } else {
    Some(self.events.remove(0))
  }
}

///|
pub fn StreamSession::cancel(self : StreamSession) -> Unit {
  if !self.closed {
    self.cancelled = true
    self.events.push(Cancelled)
    self.closed = true
  }
}

///|
pub fn StreamSession::is_cancelled(self : StreamSession) -> Bool {
  self.cancelled
}
