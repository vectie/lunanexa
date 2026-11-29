///|
/// Server-owned policy. The public origin is never inferred from forwarded
/// headers. Bind the listener behind a TLS ingress, or to loopback for testing.
#derive(Debug, Eq)
pub(all) struct BridgeConfig {
  client_id : String
  public_origin : String
  maximum_sessions : Int32
  maximum_request_bytes : Int32
  maximum_socket_message_bytes : Int32
  request_timeout_ms : Int32
  authorization_interval_ms : Int32
}

///|
pub extend BridgeConfig with Debug::{to_repr}

///|
pub extend BridgeConfig with Eq::{not_equal, equal}

///|
/// A secret-bearing result from the configured controller, never from a browser.
/// Intentionally has no Debug/ToJson derivation.
pub(all) struct Grant {
  delivery_id : String?
  client_id : String
  tenant_ref : String
  subject_ref : String
  organization_id : String
  project_id : String
  api_secret : String
  allowed_models : Array[String]
  expires_unix_ms : Int64
}

///|
/// The provisioner must return only an isolated, operator-owned workspace.
pub(all) struct Backend {
  http_url : String
  websocket_url : String
}

///|
#derive(Debug, Eq)
pub(all) suberror BridgeError {
  InvalidConfiguration
  InvalidGrant
  Unauthorized
  RequestTooLarge
  CapacityExceeded
  UpstreamUnavailable
  AuthorityUnavailable
  StorageBusy
  StorageMigrationRequired
  StorageNotConfigured
}

///|
pub extend BridgeError with Debug::{to_repr}

///|
pub extend BridgeError with Eq::{not_equal, equal}

///|
struct Session {
  grant : Grant
  backend : Backend
}

///|
struct AuthorizationFlight {
  gate : @async.Mutex
  mut result : Bool?
}

///|
pub struct Bridge {
  allow_model_free_workspace : Bool
  config : BridgeConfig
  public_base_path : String
  redeem : async (String) -> Grant
  authorize : async (Grant) -> Bool
  provision : async (String, Grant) -> Backend
  stop : (async (String) -> Unit)?
  authorize_browser : (async (Grant, String) -> Bool)?
  handle_authorized : (async (Grant, @http.Request, @http.ServerConnection) -> Bool)?
  sessions : Map[String, Session]
  challenges : Map[String, Int64]
  authorizations : Map[String, AuthorizationFlight]
  mutex : @async.Mutex
}
