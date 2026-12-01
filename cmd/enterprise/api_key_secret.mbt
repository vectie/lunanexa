///|
#derive(FromJson)
priv struct SavedApiKeySecret {
  key_id : String
  secret : String
}

///|
async fn AppModel::read_api_key_secret(
  self : AppModel,
  key_id : String,
  timeout_ms~ : Int32 = 0,
) -> String {
  let reply = self.request(
    "POST",
    "/v1/portal/self/api-keys/" + key_id + ":secret",
    body="{}",
    timeout_ms~,
  )
  let value : SavedApiKeySecret = @json.from_json(@json.parse(reply))
  guard value.key_id == key_id &&
    value.secret.has_prefix("lnx_") &&
    value.secret.length() == 68 else {
    raise Failure("Invalid key response")
  }
  value.secret
}

///|
fn saved_api_key_secret_command(
  model : AppModel,
  key_id : String,
  purpose : KeySecretPurpose,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  let generation = model.session_generation
  let nonce = model.portal.api_key_secret_generation
  @rabbita.perform(result => emit(scoped_outcome(model, result)), async fn() noraise {
    try {
      let secret = model.read_api_key_secret(key_id)
      ApiKeySecretLoaded(generation, nonce, key_id, secret, purpose)
    } catch {
      _ => ApiKeySecretLoadFailed(generation, nonce)
    }
  })
}
