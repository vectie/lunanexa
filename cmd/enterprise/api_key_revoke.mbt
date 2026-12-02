///|
/// Accept both the controller's legacy Option encoding and nullable JSON.
/// Only a matching key and nonzero timestamp confirm a revocation.
impl @json.FromJson for PortalApiKeyRevokeView with fn from_json(value, path) {
  guard value is { "key_id": key_id, .. } else {
    raise JsonDecodeError((path, "expected revoked API key"))
  }
  let revoked_unix_ms : Int64? = match value {
    { "revoked_unix_ms": Array([timestamp]), .. } =>
      Some(@json.from_json(timestamp, path=path.add_key("revoked_unix_ms")))
    { "revoked_unix_ms": Null | Array([]), .. } => None
    { "revoked_unix_ms": timestamp, .. } =>
      Some(@json.from_json(timestamp, path=path.add_key("revoked_unix_ms")))
    _ => None
  }
  {
    key_id: @json.from_json(key_id, path=path.add_key("key_id")),
    revoked_unix_ms,
  }
}

///|
priv enum ApiKeyRevocationResult {
  RevokedKey(Int64)
  KeyNotRevoked
  KeyNotInCatalog
  KeyRevocationUnavailable
  KeyRevocationSessionExpired
}

///|
fn api_key_identity(
  key : @enterprise_ui.ApiCredentialView,
) -> (String, String, String, String?) {
  (key.key_id, key.tenant_ref, key.subject_ref, key.organization_id)
}

///|
fn preserve_confirmed_key_revocations(
  current : Array[@enterprise_ui.ApiCredentialView],
  fetched : Array[@enterprise_ui.ApiCredentialView],
) -> Array[@enterprise_ui.ApiCredentialView] {
  let revoked = Map([])
  for key in current {
    if key.revoked_unix_ms is Some(time) {
      revoked[api_key_identity(key)] = time
    }
  }
  if revoked.is_empty() {
    return fetched
  }
  fetched.map(key => {
    if key.revoked_unix_ms is None &&
      revoked.get(api_key_identity(key)) is Some(time) {
      { ..key, revoked_unix_ms: Some(time), }
    } else {
      key
    }
  })
}

///|
async fn request_api_key_revocation(
  model : AppModel,
  key : @enterprise_ui.ApiCredentialView,
  submit~ : Bool,
) -> ApiKeyRevocationResult noraise {
  if submit {
    try {
      let response = model.request(
        "POST",
        "/v1/portal/self/api-keys/\{key.key_id}:revoke",
        body="{}",
        timeout_ms=15000,
      )
      let receipt : PortalApiKeyRevokeView = @json.from_json(
        @json.parse(response),
      )
      if receipt.key_id == key.key_id &&
        receipt.revoked_unix_ms is Some(time) &&
        time > 0L {
        return RevokedKey(time)
      }
    } catch {
      error if error.to_string().contains("HTTP 401") =>
        return KeyRevocationSessionExpired
      _ => ()
    }
  }
  try {
    let keys : Array[@enterprise_ui.ApiCredentialView] = @json.from_json(
      @json.parse(
        model.request("GET", "/v1/portal/self/api-keys", timeout_ms=8000),
      ),
    )
    match
      keys
      .iter()
      .find_first(candidate => {
        api_key_identity(candidate) == api_key_identity(key)
      }) {
      Some({ revoked_unix_ms: Some(time), .. }) if time > 0L => RevokedKey(time)
      Some({ revoked_unix_ms: None, .. }) => KeyNotRevoked
      Some(_) => KeyRevocationUnavailable
      None => KeyNotInCatalog
    }
  } catch {
    error if error.to_string().contains("HTTP 401") =>
      KeyRevocationSessionExpired
    _ => KeyRevocationUnavailable
  }
}

///|
fn start_api_key_revocation(
  model : AppModel,
  key_id : String,
  submit~ : Bool,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let portal = model.portal
  guard !model.connecting &&
    !model.demo_mode &&
    model.token != "" &&
    portal.route == AccountAccess else {
    return (model, @rabbita.none)
  }
  let key = if submit {
    guard portal.api_key_revoke_id == Some(key_id) else {
      return (model, @rabbita.none)
    }
    @enterprise_ui.revocable_api_key(portal, key_id)
  } else {
    guard portal.api_key_revocation == RevokeUnconfirmed(key_id) else {
      return (model, @rabbita.none)
    }
    portal.api_keys.iter().find_first(key => key.key_id == key_id)
  }
  guard key is Some(key) else { return (model, @rabbita.none) }
  let request_id = random_identifier("revoke-key")
  let next = {
    ..model,
    portal: {
      ..portal,
      api_key_revoke_id: None,
      api_key_revocation: RevokeChecking(key_id, request_id),
      revealed_api_key: portal.revealed_api_key.filter(value => {
        value.key_id != key_id
      }),
      api_key_secret_request: portal.api_key_secret_request.filter(id => {
        id != key_id
      }),
      one_time_api_key_secret: portal.one_time_api_key_secret.filter(value => {
        value.key_id != key_id
      }),
      model_connection_import: portal.model_connection_import.filter(value => {
        value.key_id != Some(key_id)
      }),
      error_message: None,
      success_message: None,
    },
  }
  let cmd = @rabbita.perform(
    result => {
      emit(scoped_outcome(model, ApiKeyRevocationChecked(request_id, result)))
    },
    async fn() noraise { request_api_key_revocation(model, key, submit~) },
  )
  (next, cmd)
}

///|
fn apply_api_key_revocation(
  model : AppModel,
  request_id : String,
  result : ApiKeyRevocationResult,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let portal = model.portal
  guard portal.api_key_revocation is RevokeChecking(key_id, pending_id) &&
    pending_id == request_id else {
    return (model, @rabbita.none)
  }
  if result is KeyRevocationSessionExpired && model.token.has_prefix("lnxs_") {
    return update(model, Outcome(Failed(portal.locale, "HTTP 401")), emit)
  }
  let known_revocation = portal.api_keys
    .iter()
    .find_first(key => key.key_id == key_id && key.revoked_unix_ms is Some(_))
    .bind(key => key.revoked_unix_ms)
  let (api_keys, status, notice) = match (result, known_revocation) {
    (RevokedKey(time), _) | (_, Some(time)) =>
      (
        portal.api_keys.map(key => {
          if key.key_id == key_id {
            { ..key, revoked_unix_ms: Some(time), }
          } else {
            key
          }
        }),
        @enterprise_ui.RevokeReady,
        portal_copy(portal.locale, "API key revoked.", "API 密钥已撤销。"),
      )
    (KeyNotRevoked, _) =>
      (
        portal.api_keys,
        RevokeReady,
        portal_copy(
          portal.locale,
          "The key has not been revoked. Try again if needed.",
          "密钥仍未撤销，可以重新操作。",
        ),
      )
    (KeyNotInCatalog, _) =>
      (
        portal.api_keys.filter(key => key.key_id != key_id),
        RevokeReady,
        portal_copy(
          portal.locale,
          "This key is no longer available.",
          "这把密钥已无法访问。",
        ),
      )
    _ => (portal.api_keys, RevokeUnconfirmed(key_id), "")
  }
  let notice = if portal.route == AccountAccess && notice != "" {
    Some(notice)
  } else {
    None
  }
  let confirmed = result is RevokedKey(_) || known_revocation is Some(_)
  (
    {
      ..model,
      portal: {
        ..portal,
        api_keys,
        api_key_revocation: status,
        success_message: if confirmed && notice is Some(_) {
          notice
        } else {
          portal.success_message
        },
        error_message: if !confirmed && notice is Some(_) {
          notice
        } else {
          portal.error_message
        },
      },
    },
    @rabbita.none,
  )
}
