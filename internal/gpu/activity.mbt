///|
/// Private, bounded data between infrastructure telemetry and operator reads.
#derive(Eq, ToJson, FromJson)
pub(all) struct Finding {
  key : String
  pid : Int32
  service : String
  reason : String
  mib : Int32
  seen : Int64
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) struct Frame {
  node : String
  at : Int64
  healthy : Bool
  leader : String
  mib : Int32
  findings : Array[Finding]
}

///|
pub fn identifier(s : String) -> Bool {
  s.length() > 0 &&
  s.length() <= 96 &&
  s != "." &&
  s != ".." &&
  s.all(c => {
    (c >= 'A' && c <= 'Z') ||
    (c >= 'a' && c <= 'z') ||
    (c >= '0' && c <= '9') ||
    c == '-' ||
    c == '.' ||
    c == '_'
  })
}

///|
/// Reject stale, misrouted or malformed samples before any operator projection.
pub fn Frame::valid(self : Frame, node : String, now : Int64) -> Bool {
  self.node == node &&
  identifier(node) &&
  self.at >= now - 30000L &&
  self.at <= now + 15000L &&
  (self.leader == "" || identifier(self.leader)) &&
  self.mib >= -1 &&
  self.findings.length() <= 128 &&
  self.findings.all(f => {
    identifier(f.key) &&
    identifier(f.service) &&
    f.pid > 0 &&
    f.mib >= -1 &&
    f.seen <= self.at &&
    f.seen >= self.at - 300000L &&
    (
      f.reason == "Unapproved" ||
      f.reason == "Changed" ||
      f.reason == "Unverified"
    )
  })
}
