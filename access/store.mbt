///|
enum AccessPersistence {
  AccessFile(String)
  AccessPostgres(@database.PostgresDatabase)
}

///|
/// Keep the v1 durable record readable by previous controllers. Public views
/// expose zero; authorization treats this ceiling as unbounded, including when
/// the saturating usage counter reaches it.
let unlimited_request_ceiling : Int64 = 9223372036854775807L

///|
fn public_request_limit(limit : Int64) -> Int64 {
  if limit == unlimited_request_ceiling {
    0L
  } else {
    limit
  }
}

///|
pub struct AccessStore {
  persistence : AccessPersistence
  issuer_secret : String
  mut credentials : Map[String, ApiCredential]
  mutex : @async.Mutex
}

///|
fn digest_secret(secret : String) -> String {
  "sha256:\{@crypto.bytes_to_hex_string(@crypto.sha256(@utf8.encode(secret)))}"
}

///|
fn constant_time_equal(left : String, right : String) -> Bool {
  if left.length() != right.length() {
    return false
  }
  let mut difference = 0
  for index in 0..<left.length() {
    difference = difference | (left[index].to_int() ^ right[index].to_int())
  }
  difference == 0
}

///|
fn valid_text(value : String, maximum : Int32) -> Bool {
  value.length() > 0 &&
  value.length() <= maximum &&
  value.all(character => {
    character.is_printable() && character != '<' && character != '>'
  })
}

///|
fn valid_billing_attribution(
  organization_id : String?,
  project_id : String?,
) -> Bool {
  match (organization_id, project_id) {
    (None, None) => true
    (Some(organization), Some(project)) =>
      @contracts.valid_identifier(organization) &&
      @contracts.valid_identifier(project)
    _ => false
  }
}

///|
pub fn validate_api_key_intent(
  intent : ApiKeyIssueIntent,
  now_unix_ms : Int64,
) -> Unit raise AccessError {
  if !@contracts.valid_identifier(intent.key_id) ||
    !@contracts.valid_identifier(intent.tenant_ref) ||
    !@contracts.valid_identifier(intent.subject_ref) ||
    !@contracts.valid_identifier(intent.organization_id) ||
    !@contracts.valid_identifier(intent.project_id) ||
    !valid_text(intent.display_name, 128) ||
    intent.scopes.length() == 0 ||
    intent.scopes.length() > 2 ||
    intent.scopes.any(scope => intent.scopes.count(scope) != 1) ||
    intent.allowed_models.length() > 128 ||
    intent.allowed_models.any(model => !@contracts.valid_identifier(model)) ||
    intent.allowed_models.any(model => intent.allowed_models.count(model) != 1) ||
    intent.expires_unix_ms <= now_unix_ms ||
    intent.expires_unix_ms - now_unix_ms > 31536000000L ||
    intent.maximum_requests < 0L ||
    intent.maximum_requests > 1000000000L {
    raise InvalidInput("invalid API key intent")
  }
}

///|
fn sorted_credentials(
  values : Map[String, ApiCredential],
) -> Array[ApiCredential] {
  let result = values.values().to_array()
  result.sort_by_key(value => value.key_id)
  result
}

///|
fn AccessStore::snapshot_unlocked(self : AccessStore) -> AccessSnapshot {
  {
    schema_version: snapshot_schema_version,
    credentials: sorted_credentials(self.credentials),
  }
}

///|
async fn write_file(path : String, snapshot : AccessSnapshot) -> Unit {
  let temporary = "\{path}.next"
  @fs.write_file(
    temporary,
    ToJson::to_json(snapshot).stringify(),
    create_mode=CreateOrTruncate,
    permission=0o600,
    sync=Full,
  )
  @fs.rename(temporary, path, replace=true)
}

///|
fn AccessStore::restore(
  self : AccessStore,
  snapshot : AccessSnapshot,
) -> Unit raise AccessError {
  if snapshot.schema_version != snapshot_schema_version {
    raise InvalidSnapshot("unsupported access snapshot")
  }
  for credential in snapshot.credentials {
    if self.credentials.contains(credential.key_id) ||
      !@contracts.valid_identifier(credential.key_id) ||
      !@contracts.valid_identifier(credential.tenant_ref) ||
      !@contracts.valid_identifier(credential.subject_ref) ||
      !valid_billing_attribution(
        credential.organization_id,
        credential.project_id,
      ) ||
      credential.membership_id.map_or(false, id => {
        !@contracts.valid_identifier(id) || credential.organization_id is None
      }) ||
      credential.secret_sha256.length() != 71 ||
      !credential.secret_sha256.has_prefix("sha256:") ||
      credential.issued_unix_ms <= 0L ||
      credential.expires_unix_ms <= credential.issued_unix_ms ||
      credential.maximum_requests < 0L ||
      credential.consumed_requests < 0L ||
      (
        credential.maximum_requests > 0L &&
        credential.consumed_requests > credential.maximum_requests
      ) {
      raise InvalidSnapshot("invalid API credential")
    }
    self.credentials[credential.key_id] = credential
  }
}

///|
pub async fn AccessStore::open(
  path : String,
  issuer_secret : String,
) -> AccessStore {
  if path.trim() == "" || issuer_secret.length() < 32 {
    raise InvalidInput("access store path is empty")
  }
  let store : AccessStore = {
    persistence: AccessFile(path),
    issuer_secret,
    credentials: Map([]),
    mutex: Mutex(),
  }
  if @fs.exists(path) {
    let snapshot : AccessSnapshot = @json.from_json(
      @json.parse(@fs.read_file(path).text()),
    ) catch {
      error => raise InvalidSnapshot("\{Repr(error)}")
    }
    store.restore(snapshot)
  } else {
    write_file(path, store.snapshot_unlocked())
  }
  store
}

///|
pub async fn AccessStore::open_postgres(
  database : @database.PostgresDatabase,
  issuer_secret : String,
) -> AccessStore {
  if issuer_secret.length() < 32 {
    raise InvalidInput("API key issuer authority is too short")
  }
  let store : AccessStore = {
    persistence: AccessPostgres(database),
    issuer_secret,
    credentials: Map([]),
    mutex: Mutex(),
  }
  match database.load_snapshot("access_keys", snapshot_schema_version) {
    Some(payload) => {
      let snapshot : AccessSnapshot = @json.from_json(@json.parse(payload)) catch {
        error => raise InvalidSnapshot("\{Repr(error)}")
      }
      store.restore(snapshot)
    }
    None =>
      database.save_opaque_snapshot(
        "access_keys",
        snapshot_schema_version,
        ToJson::to_json(store.snapshot_unlocked()).stringify(),
      )
  }
  store
}

///|
async fn AccessStore::persist(self : AccessStore) -> Unit {
  let snapshot = self.snapshot_unlocked()
  match self.persistence {
    AccessFile(path) => write_file(path, snapshot)
    AccessPostgres(database) =>
      database.save_opaque_snapshot(
        "access_keys",
        snapshot_schema_version,
        ToJson::to_json(snapshot).stringify(),
      )
  }
}

///|
fn AccessStore::issue_secret(
  self : AccessStore,
  intent : ApiKeyIssueIntent,
  now_unix_ms : Int64,
) -> String {
  let key = @utf8.encode(self.issuer_secret)
  let material = @utf8.encode(
    "lunanexa.api-key.v2|\{intent.key_id}|\{intent.tenant_ref}|\{intent.subject_ref}|\{intent.organization_id}|\{intent.project_id}|\{now_unix_ms}",
  )
  "lnx_\{@crypto.bytes_to_hex_string(@crypto.hmac(@crypto.SHA256::new(), key.exact_view(), material.exact_view()))}"
}

///|
/// Reserve a required external binding while the unused key ID is locked. The
/// callback may leave a reusable reference if key persistence fails, and must
/// not call back into this store. Membership binding is resolved by the caller
/// from server authority rather than from the public issuance intent.
pub async fn AccessStore::issue(
  self : AccessStore,
  intent : ApiKeyIssueIntent,
  now_unix_ms : Int64,
  reserve_binding? : async () -> Unit,
  membership_id? : String,
  model_sources? : Map[String, String],
) -> IssuedApiKey {
  validate_api_key_intent(intent, now_unix_ms)
  if model_sources is Some(sources) {
    for model, source in sources {
      guard intent.allowed_models.contains(model) &&
        source is ("company" | "shared") else {
        raise InvalidInput("invalid model source")
      }
    }
  }
  if membership_id.map_or(false, id => !@contracts.valid_identifier(id)) {
    raise InvalidInput("invalid API credential membership")
  }
  let secret = self.issue_secret(intent, now_unix_ms)
  self.mutex.acquire()
  defer self.mutex.release()
  if self.credentials.contains(intent.key_id) {
    raise AlreadyExists(intent.key_id)
  }
  if reserve_binding is Some(reserve) {
    reserve()
  }
  let previous = self.credentials.copy()
  let mut committed = false
  defer (if !committed { self.credentials = previous })
  let credential : ApiCredential = {
    key_id: intent.key_id,
    tenant_ref: intent.tenant_ref,
    subject_ref: intent.subject_ref,
    organization_id: Some(intent.organization_id),
    project_id: Some(intent.project_id),
    membership_id,
    display_name: intent.display_name,
    secret_sha256: digest_secret(secret),
    model_sources: model_sources.map(values => values.copy()),
    scopes: intent.scopes,
    allowed_models: intent.allowed_models,
    issued_unix_ms: now_unix_ms,
    expires_unix_ms: intent.expires_unix_ms,
    maximum_requests: if intent.maximum_requests == 0L {
      unlimited_request_ceiling
    } else {
      intent.maximum_requests
    },
    consumed_requests: 0L,
    revoked_unix_ms: None,
  }
  self.credentials[intent.key_id] = credential
  self.persist()
  committed = true
  { credential, secret, }
}

///|
/// Resolve a legacy, explicitly scoped key once. The caller has verified
/// access to both services. Never broaden an allow-list or repoint a key.
pub async fn AccessStore::bind_model_source(
  self : AccessStore,
  reviewed : ApiCredential,
  model : String,
  source : String,
  now : Int64,
) -> ApiCredentialView {
  self.mutex.acquire()
  defer self.mutex.release()
  guard self.credentials.get(reviewed.key_id) is Some(current) &&
    current.tenant_ref == reviewed.tenant_ref &&
    current.subject_ref == reviewed.subject_ref &&
    current.organization_id == reviewed.organization_id &&
    current.membership_id == reviewed.membership_id &&
    current.project_id == reviewed.project_id &&
    current.allowed_models.contains(model) &&
    source is ("company" | "shared") &&
    current.revoked_unix_ms is None &&
    current.expires_unix_ms > now else {
    raise Unauthorized
  }
  let sources = current.model_sources.map_or(Map([]), previous => {
    previous.copy()
  })
  if sources.get(model) is Some(existing) {
    guard existing == source else { raise Unauthorized }
    return current.public_view()
  }
  sources[model] = source
  let changed = { ..current, model_sources: Some(sources), }
  self.credentials[current.key_id] = changed
  errdefer self.credentials.set(current.key_id, current)
  self.persist()
  changed.public_view()
}

///|
pub async fn AccessStore::revoke(
  self : AccessStore,
  key_id : String,
  now_unix_ms : Int64,
) -> ApiCredential {
  self.mutex.acquire()
  defer self.mutex.release()
  guard self.credentials.get(key_id) is Some(current) else {
    raise NotFound(key_id)
  }
  self.revoke_unlocked(current, now_unix_ms)
}

///|
async fn AccessStore::revoke_unlocked(
  self : AccessStore,
  current : ApiCredential,
  now_unix_ms : Int64,
) -> ApiCredential {
  let previous = self.credentials.copy()
  let mut committed = false
  defer (if !committed { self.credentials = previous })
  let revoked = { ..current, revoked_unix_ms: Some(now_unix_ms), }
  self.credentials[current.key_id] = revoked
  self.persist()
  committed = true
  revoked
}

///|
/// Revokes every active personal API credential owned by one durable subject.
/// This is intentionally one-way: reactivating an account never resurrects a
/// credential that was invalidated by an account suspension or revocation.
pub async fn AccessStore::revoke_subject(
  self : AccessStore,
  subject_ref : String,
  now_unix_ms : Int64,
) -> Int32 {
  if !@contracts.valid_identifier(subject_ref) || now_unix_ms <= 0L {
    raise InvalidInput("invalid API-key subject revocation")
  }
  self.mutex.acquire()
  defer self.mutex.release()
  let previous = self.credentials.copy()
  let mut committed = false
  defer (if !committed { self.credentials = previous })
  let mut revoked_count = 0
  for key_id, credential in self.credentials {
    if credential.subject_ref == subject_ref &&
      credential.revoked_unix_ms is None {
      self.credentials[key_id] = {
        ..credential,
        revoked_unix_ms: Some(now_unix_ms),
      }
      revoked_count += 1
    }
  }
  if revoked_count > 0 {
    self.persist()
  }
  committed = true
  revoked_count
}

///|
/// The optional unlimited policy is supplied only by a trusted caller after
/// checking current private-model authority. Scope, revocation and expiry are
/// always enforced. Consumption persists the effective policy for old keys.
pub async fn AccessStore::authorize(
  self : AccessStore,
  secret : String,
  scope : ApiKeyScope,
  tenant_ref? : String,
  model? : String,
  now_unix_ms : Int64,
  consume : Bool,
  reserve_quota? : async (Int64) -> Bool,
  unlimited_requests~ : Bool = false,
) -> ApiAuthorization {
  if secret.length() != 68 || !secret.has_prefix("lnx_") {
    raise Unauthorized
  }
  let digest = digest_secret(secret)
  self.mutex.acquire()
  defer self.mutex.release()
  let previous = self.credentials.copy()
  let mut committed = false
  defer (if !committed { self.credentials = previous })
  let mut matched : ApiCredential? = None
  for value in self.credentials.values() {
    if constant_time_equal(value.secret_sha256, digest) {
      matched = Some(value)
    }
  }
  guard matched is Some(current) else { raise Unauthorized }
  guard current.organization_id is Some(organization_id) &&
    current.project_id is Some(project_id) else {
    raise Unauthorized
  }
  if current.revoked_unix_ms is Some(_) ||
    current.expires_unix_ms <= now_unix_ms ||
    !current.scopes.contains(scope) ||
    tenant_ref.map(value => value != current.tenant_ref).unwrap_or(false) ||
    model
    .map(value => {
      current.allowed_models.length() > 0 &&
      !current.allowed_models.contains(value)
    })
    .unwrap_or(false) {
    raise Unauthorized
  }
  if consume &&
    !unlimited_requests &&
    current.maximum_requests > 0L &&
    current.maximum_requests != unlimited_request_ceiling &&
    current.consumed_requests >= current.maximum_requests {
    raise QuotaExceeded
  }
  if consume {
    // Validate the live credential while holding its mutex before reserving any
    // shared entitlement. The callback must not re-enter this AccessStore.
    // The two durable stores are not one transaction: a
    // failure after reservation may conservatively consume shared quota, but
    // exhausted/revoked credentials never consume it and no retry gets free use.
    if reserve_quota is Some(reserve) && !reserve(current.consumed_requests) {
      raise QuotaExceeded
    }
    self.credentials[current.key_id] = {
      ..current,
      maximum_requests: if unlimited_requests {
        unlimited_request_ceiling
      } else {
        current.maximum_requests
      },
      consumed_requests: if current.consumed_requests == 9223372036854775807L {
        current.consumed_requests
      } else {
        current.consumed_requests + 1L
      },
    }
    self.persist()
  }
  committed = true
  {
    key_id: current.key_id,
    tenant_ref: current.tenant_ref,
    subject_ref: current.subject_ref,
    organization_id,
    project_id,
  }
}

///|
pub async fn AccessStore::snapshot(self : AccessStore) -> AccessSnapshot {
  self.mutex.acquire()
  let snapshot = self.snapshot_unlocked()
  self.mutex.release()
  snapshot
}

///|
pub async fn AccessStore::views(self : AccessStore) -> Array[ApiCredentialView] {
  self.snapshot().credentials.map(value => value.public_view())
}

///|
/// Read one persisted key for controller authorization.
pub async fn AccessStore::credential(
  self : AccessStore,
  key_id : String,
) -> ApiCredential? {
  self.mutex.acquire()
  defer self.mutex.release()
  self.credentials.get(key_id)
}

///|
pub fn ApiCredential::public_view(self : ApiCredential) -> ApiCredentialView {
  {
    key_id: self.key_id,
    tenant_ref: self.tenant_ref,
    subject_ref: self.subject_ref,
    organization_id: self.organization_id,
    project_id: self.project_id,
    display_name: self.display_name,
    scopes: self.scopes,
    allowed_models: self.allowed_models,
    model_sources: self.model_sources.map(values => values.copy()),
    issued_unix_ms: self.issued_unix_ms,
    expires_unix_ms: self.expires_unix_ms,
    maximum_requests: public_request_limit(self.maximum_requests),
    consumed_requests: self.consumed_requests,
    revoked_unix_ms: self.revoked_unix_ms,
  }
}

///|
pub fn IssuedApiKey::public_view(self : IssuedApiKey) -> IssuedApiKeyView {
  { credential: self.credential.public_view(), secret: self.secret, }
}

///|
fn ApiCredential::matches_subject_scope(
  self : ApiCredential,
  tenant_ref : String,
  subject_ref : String,
  organization_id : String?,
) -> Bool {
  self.tenant_ref == tenant_ref &&
  self.subject_ref == subject_ref &&
  organization_id.map_or(true, id => self.organization_id == Some(id))
}

///|
pub async fn AccessStore::views_for_subject(
  self : AccessStore,
  tenant_ref : String,
  subject_ref : String,
  organization_id? : String,
  membership_id? : String,
  include_unbound~ : Bool = false,
) -> Array[ApiCredentialView] {
  if membership_id.map_or(false, id => !@contracts.valid_identifier(id)) {
    return []
  }
  self.mutex.acquire()
  defer self.mutex.release()
  let matched = self.credentials
    .values()
    .filter(value => {
      value.matches_subject_scope(tenant_ref, subject_ref, organization_id) &&
      membership_id.map_or(true, id => {
        value.membership_id == Some(id) ||
        (include_unbound && value.membership_id is None)
      })
    })
    .to_array()
  matched.sort_by_key(value => value.key_id)
  matched.map(value => value.public_view())
}

///|
pub async fn AccessStore::revoke_for_subject(
  self : AccessStore,
  key_id : String,
  tenant_ref : String,
  subject_ref : String,
  now_unix_ms : Int64,
  organization_id? : String,
) -> ApiCredential {
  self.mutex.acquire()
  defer self.mutex.release()
  guard self.credentials.get(key_id) is Some(current) &&
    current.matches_subject_scope(tenant_ref, subject_ref, organization_id) else {
    raise NotFound(key_id)
  }
  self.revoke_unlocked(current, now_unix_ms)
}
