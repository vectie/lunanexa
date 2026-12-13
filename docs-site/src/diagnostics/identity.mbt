///|
#module("node:crypto")
extern "js" fn create_hmac(algorithm : String, key : V) -> V = "createHmac"

///|
#module("node:crypto")
extern "js" fn create_hash(algorithm : String) -> V = "createHash"

///|
#module("node:crypto")
extern "js" fn timing_safe_equal(left : V, right : V) -> Bool = "timingSafeEqual"

///|
fn hash(parts : Array[String]) -> String {
  let digest = create_hash("sha256")
  for part in parts {
    @web.invoke(digest, "update", [v(part)])
  }
  let hex : String = digest.apply_with_string("digest", ["hex"])
  hex[:20].to_owned()
}

///|
fn header(headers : V, name : String) -> String {
  if !@web.exists(headers) {
    return ""
  }
  if @web.exists(get(headers, "get")) {
    let value = @web.call(headers, "get", [v(name)])
    return if truthy(value) { string(value) } else { "" }
  }
  for key in keys(headers) {
    if key.to_lower() == name {
      return text(headers, key)
    }
  }
  ""
}

///|
#export_name("adminAuthPayload")
pub fn auth_payload(identity : V) -> String {
  [
    text(identity, "method", fallback="GET").to_upper(),
    text(identity, "pathname", fallback="/"),
    string(get(identity, "actor")),
    string(get(identity, "role")),
    string(get(identity, "timestamp")),
  ].join("\n")
}

///|
#export_name("signAdminIdentity")
pub fn sign_identity(identity : V, key : V) -> String {
  let mac = create_hmac("sha256", key)
  @web.invoke(mac, "update", [v(auth_payload(identity))])
  mac.apply_with_string("digest", ["hex"])
}

///|
#export_name("verifyAdminIdentity")
pub fn verify_identity(options : V) -> V {
  let key = get(options, "key")
  guard key.is_string() && bytes(string(key)) >= 32 else { return absent }
  let headers = get(options, "headers")
  let actor = header(headers, "x-lunanexa-actor")
  let role = header(headers, "x-lunanexa-role").to_lower()
  let timestamp = number(v(header(headers, "x-lunanexa-auth-timestamp")))
  let signature = header(headers, "x-lunanexa-auth-signature").to_lower()
  let skew = get(options, "maximumSkewMs")
  let bound = if safe_number(skew) &&
    number(skew) >= 1000.0 &&
    number(skew) <= 300000.0 {
    number(skew)
  } else {
    60000.0
  }
  guard valid(actor, "^[A-Za-z0-9][A-Za-z0-9._:@/-]{0,127}$") &&
    ["operator", "administrator"].contains(role) &&
    safe_number(v(timestamp)) &&
    (now(options) - timestamp).abs() <= bound &&
    valid(signature, "^[a-f0-9]{64}$") else {
    return absent
  }
  let identity = obj([
    ("method", get(options, "method")),
    ("pathname", get(options, "pathname")),
    ("actor", v(actor)),
    ("role", v(role)),
    ("timestamp", v(timestamp)),
  ])
  let expected = sign_identity(identity, key)
  let left = @web.call(@web.global("Buffer"), "from", [v(signature), v("hex")])
  let right = @web.call(@web.global("Buffer"), "from", [v(expected), v("hex")])
  guard timing_safe_equal(left, right) else { return absent }
  obj([("actor_ref", v(hash([actor]))), ("role", v(role))])
}
