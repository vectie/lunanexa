///|
fn account_path(path : String) -> Bool {
  path == "/v1/auth/session:exchange" ||
  path == "/v1/auth/register" ||
  path == "/v1/auth/self" ||
  path == "/v1/auth/trial" ||
  path == "/v1/auth/event-trial:redeem" ||
  path == "/v1/auth/wifi-trial:redeem" ||
  path == "/v1/auth/sessions" ||
  path == "/v1/auth/sessions:revoke-all" ||
  path == "/v1/auth/logout" ||
  path.has_prefix("/v1/auth/sessions/") ||
  path == "/v1/accounts" ||
  path == "/v1/account-invitations" ||
  path.has_prefix("/v1/accounts/")
}

///|
#derive(FromJson)
priv struct SessionExchangeIntent {
  lifetime_ms : Int64
}

///|
#derive(FromJson)
priv struct RegistrationIntent {
  invitation_secret : String?
  lifetime_ms : Int64
}

///|
#derive(FromJson)
priv struct AccountInvitationIssueIntent {
  invitation_id : String
  email : String
  organization_id : String
  tenant_ref : String
  project_id : String
  expires_unix_ms : Int64
}

///|
#derive(FromJson)
priv struct AccountCreateIntent {
  account_id : String
  subject_ref : String
  identity_issuer : String
  identity_subject : String
  display_name : String
  email : String
  identity_receipt : String
  roles : Array[@account.AccountRole]
  state : @account.AccountState
}

///|
#derive(FromJson)
priv struct AccountRolesIntent {
  roles : Array[@account.AccountRole]
}

///|
fn decode_session_exchange(body : String) -> SessionExchangeIntent? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_registration(body : String) -> RegistrationIntent? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_account_invitation(body : String) -> AccountInvitationIssueIntent? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_account_create(body : String) -> AccountCreateIntent? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn account_expectation(value : Json) -> @account.AccountView? raise {
  match value {
    { "expected_account": expected, .. } => Some(@json.from_json(expected))
    _ => None
  }
}

///|
priv suberror AccountCredentialError {
  AccountCredentialRevocationFailed
}

///|
async fn ApiService::revoke_account_credentials(
  self : ApiService,
  subject_ref : String,
  now : Int64,
) -> Unit {
  if self.access_store is Some(access) {
    ignore(access.revoke_subject(subject_ref, now)) catch {
      _ => raise AccountCredentialRevocationFailed
    }
  }
}

///|
/// These two operations acquire the account and access stores in opposite
/// orders. Take a common outer lock before either operation takes a store lock.
async fn[A] ApiService::with_trial_account_lock(
  self : ApiService,
  changes_credentials : Bool,
  operation : async () -> A,
) -> A {
  if !changes_credentials {
    return operation()
  }
  self.trial_account_mutex.acquire()
  defer self.trial_account_mutex.release()
  operation()
}

///|
fn valid_account_roles(roles : Array[@account.AccountRole]) -> Bool {
  roles.length() > 0 &&
  roles.length() <= 3 &&
  roles.all(role => roles.count(role) == 1)
}

///|
fn safe_identity_value(value : String, maximum : Int32) -> Bool {
  value.trim() != "" &&
  value.length() <= maximum &&
  value.all(character => {
    character.is_printable() && character != '\n' && character != '\r'
  })
}

///|
fn constant_time_identity_equal(left : String, right : String) -> Bool {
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
fn parse_identity_time(value : String) -> Int64? {
  Some(@string.parse_int64(value)) catch {
    _ => None
  }
}

///|
/// A browser cannot assert its own network. Only the trusted gateway may sign
/// the authenticated session after checking the ingress-supplied client IP.
fn ApiService::trusted_wifi_trial_assertion(
  self : ApiService,
  headers : Map[String, String],
  now : Int64,
) -> Bool {
  guard self.identity_assertion_secret.length() >= 32 &&
    bearer_secret(headers) is Some(bearer) &&
    header(headers, "X-LunaNexa-Wifi-Trial-Issued-At") is Some(issued_raw) &&
    header(headers, "X-LunaNexa-Wifi-Trial-Signature") is Some(signature) &&
    parse_identity_time(issued_raw) is Some(issued) else {
    return false
  }
  if issued > now + 5000L || issued < now - 30000L {
    return false
  }
  let canonical = "lunanexa.wifi-trial.v1\n\{bearer}\n\{issued_raw}"
  let digest = @crypto.bytes_to_hex_string(
    @crypto.hmac(
      @crypto.SHA256::new(),
      @utf8.encode(self.identity_assertion_secret).exact_view(),
      @utf8.encode(canonical).exact_view(),
    ),
  )
  constant_time_identity_equal(signature, "sha256:\{digest}")
}

///|
priv struct TrustedIdentityAssertion {
  issuer : String
  subject : String
  replay_key : String
}

///|
/// Registration claims are signed separately from login assertions because
/// email and display name become durable account identity. A browser cannot
/// add or alter either value after the gateway has verified the OIDC claims.
priv struct TrustedRegistrationAssertion {
  issuer : String
  subject : String
  email : String
  display_name : String
  replay_key : String
}

///|
// The legacy email assertion slot is a registered contact identifier. Phone
// contacts come only from verified provider userinfo, never browser headers.
fn valid_registration_phone_contact(value : String) -> Bool {
  value.length() == 14 &&
  value.has_prefix("+861") &&
  value[3:].iter().all(c => c is ('0'..<='9'))
}

///|
fn ApiService::trusted_registration_assertion(
  self : ApiService,
  headers : Map[String, String],
  now_unix_ms : Int64,
) -> TrustedRegistrationAssertion? {
  if self.identity_assertion_secret.length() < 32 {
    return None
  }
  guard header(headers, "X-LunaNexa-Identity-Issuer") is Some(issuer) &&
    header(headers, "X-LunaNexa-Identity-Subject") is Some(subject) &&
    header(headers, "X-LunaNexa-Identity-Email") is Some(email) &&
    header(headers, "X-LunaNexa-Identity-Display-Name") is Some(display_name) &&
    header(headers, "X-LunaNexa-Identity-Nonce") is Some(nonce) &&
    header(headers, "X-LunaNexa-Identity-Issued-At") is Some(issued_raw) &&
    header(headers, "X-LunaNexa-Identity-Expires-At") is Some(expires_raw) &&
    header(headers, "X-LunaNexa-Identity-Signature") is Some(signature) &&
    parse_identity_time(issued_raw) is Some(issued_unix_ms) &&
    parse_identity_time(expires_raw) is Some(expires_unix_ms) else {
    return None
  }
  if !safe_identity_value(issuer, 512) ||
    !safe_identity_value(subject, 1024) ||
    !safe_identity_value(email, 320) ||
    !safe_identity_value(display_name, 128) ||
    (!email.contains("@") && !valid_registration_phone_contact(email)) ||
    !@contracts.valid_identifier(nonce) ||
    issued_unix_ms > now_unix_ms + 5000L ||
    issued_unix_ms < now_unix_ms - 30000L ||
    expires_unix_ms <= now_unix_ms ||
    expires_unix_ms <= issued_unix_ms ||
    expires_unix_ms - issued_unix_ms > 30000L {
    return None
  }
  let canonical = "lunanexa.identity.registration.v1\n\{issuer}\n\{subject}\n\{email}\n\{display_name}\n\{issued_raw}\n\{expires_raw}\n\{nonce}"
  let signature_hex = @crypto.bytes_to_hex_string(
    @crypto.hmac(
      @crypto.SHA256::new(),
      @utf8.encode(self.identity_assertion_secret).exact_view(),
      @utf8.encode(canonical).exact_view(),
    ),
  )
  if !constant_time_identity_equal(signature, "sha256:\{signature_hex}") {
    return None
  }
  Some({
    issuer,
    subject,
    email,
    display_name,
    replay_key: "lunanexa.identity.registration-nonce.v1\n\{issuer}\n\{nonce}",
  })
}

///|
/// Verifies the exact assertion emitted by the external identity gateway.
/// Roles and tenant scope are intentionally absent: both come only from
/// LunaNexa's durable account/portal/workspace stores.
fn ApiService::trusted_identity_assertion(
  self : ApiService,
  headers : Map[String, String],
  now_unix_ms : Int64,
) -> TrustedIdentityAssertion? {
  if self.identity_assertion_secret.length() < 32 {
    return None
  }
  guard header(headers, "X-LunaNexa-Identity-Issuer") is Some(issuer) &&
    header(headers, "X-LunaNexa-Identity-Subject") is Some(subject) &&
    header(headers, "X-LunaNexa-Identity-Nonce") is Some(nonce) &&
    header(headers, "X-LunaNexa-Identity-Issued-At") is Some(issued_raw) &&
    header(headers, "X-LunaNexa-Identity-Expires-At") is Some(expires_raw) &&
    header(headers, "X-LunaNexa-Identity-Signature") is Some(signature) &&
    parse_identity_time(issued_raw) is Some(issued_unix_ms) &&
    parse_identity_time(expires_raw) is Some(expires_unix_ms) else {
    return None
  }
  if !safe_identity_value(issuer, 512) ||
    !safe_identity_value(subject, 1024) ||
    !@contracts.valid_identifier(nonce) ||
    issued_unix_ms > now_unix_ms + 5000L ||
    issued_unix_ms < now_unix_ms - 30000L ||
    expires_unix_ms <= now_unix_ms ||
    expires_unix_ms <= issued_unix_ms ||
    expires_unix_ms - issued_unix_ms > 30000L {
    return None
  }
  let canonical = "lunanexa.identity.assertion.v1\n\{issuer}\n\{subject}\n\{issued_raw}\n\{expires_raw}\n\{nonce}"
  let signature_hex = @crypto.bytes_to_hex_string(
    @crypto.hmac(
      @crypto.SHA256::new(),
      @utf8.encode(self.identity_assertion_secret).exact_view(),
      @utf8.encode(canonical).exact_view(),
    ),
  )
  let expected = "sha256:\{signature_hex}"
  if !constant_time_identity_equal(signature, expected) {
    return None
  }
  Some({
    issuer,
    subject,
    replay_key: "lunanexa.identity.nonce.v1\n\{issuer}\n\{nonce}",
  })
}

///|
fn account_error(error : Error) -> HttpReply {
  match error {
    @account.AccountError::AlreadyExists(_) =>
      api_error(409, "AlreadyExists", "account identity already exists", false)
    @account.AccountError::NotFound(_) =>
      api_error(404, "NotFound", "account record was not found", false)
    @account.AccountError::Changed(_) =>
      api_error(
        409, "AccountChanged", "account changed; refresh before retrying", true,
      )
    @account.AccountError::InvalidTransition(_) =>
      api_error(
        409, "InvalidTransition", "account transition was rejected", false,
      )
    @account.AccountError::AssertionReplayed =>
      api_error(
        409, "AssertionReplayed", "identity assertion was already consumed", false,
      )
    @account.AccountError::Unauthorized =>
      api_error(
        401, "Unauthenticated", "account session is not authorized", false,
      )
    AccountCredentialRevocationFailed =>
      api_error(
        500, "AccountCredentialRevocationFailed", "credential revocation failed; retry the account change",
        true,
      )
    _ =>
      api_error(400, "AccountRejected", "account request was rejected", false)
  }
}

///|
/// Provisions the shared, quota-bounded trial plane. Every identifier is
/// derived from the account, so a retry resumes instead of duplicating access.
/// No exclusive-node lease or credential-handoff record is created here.
async fn ApiService::ensure_open_trial(
  self : ApiService,
  account : @account.AccountView,
  now : Int64,
  lifetime_ms : Int64,
  maximum_requests : Int64,
  allowed_models : Array[String],
  event? : @event_trial.Policy,
  operator_enrollment~ : Bool = false,
) -> @account.TrialEntitlement? {
  if lifetime_ms == 0L {
    return None
  }
  guard self.account_store is Some(accounts) &&
    self.portal_store is Some(portal) &&
    self.workspace_directory is Some(directory) else {
    raise Failure::Failure("trial authorities are unavailable")
  }
  let account_fingerprint = account.account_id["account-".length():].to_owned()
  let fingerprint = match event {
    Some(policy) => {
      let existing = accounts.snapshot().trials
        .unwrap_or([])
        .iter()
        .find_first(t => {
          t.account_id == account.account_id &&
          t.event_id == Some(policy.event_id)
        })
      match existing {
        Some(t) => t.trial_id["trial-".length():].to_owned()
        None =>
          if accounts.trial_for_account(account.account_id) is None {
            account_fingerprint
          } else {
            @account.identity_subject_digest(
              account.account_id,
              policy.event_id,
            )[7:39].to_owned()
          }
      }
    }
    None => account_fingerprint
  }
  let trial = accounts.ensure_trial(
    {
      trial_id: "trial-\{fingerprint}",
      account_id: account.account_id,
      organization_id: "trial-org-\{fingerprint}",
      tenant_ref: "trial-tenant-\{fingerprint}",
      project_id: "trial-project-\{fingerprint}",
      allowed_models,
      maximum_requests,
      expires_unix_ms: now + lifetime_ms,
    },
    now,
    event_id?=event.map(e => e.event_id),
    operator_enrollment~,
  )
  let membership_id = "trial-membership-\{fingerprint}"
  // A later operator invitation gets its own tenant and grant. Retire only
  // this account's older trial membership, leaving company access untouched.
  if operator_enrollment {
    for previous in portal.snapshot().memberships {
      if previous.subject_ref == account.subject_ref &&
        previous.active &&
        previous.membership_id.has_prefix("trial-membership-") &&
        previous.membership_id != membership_id {
        ignore(portal.revoke_membership(previous.membership_id))
      }
    }
  }
  match
    portal.snapshot().memberships
    .iter()
    .find_first(value => value.membership_id == membership_id) {
    Some(existing) =>
      if existing.subject_ref != account.subject_ref ||
        existing.tenant_ref != trial.tenant_ref ||
        existing.organization_id != trial.organization_id ||
        !existing.active ||
        !@portal.role_allows(existing.roles, Developer) {
        raise Failure::Failure("trial membership conflicts with durable state")
      }
    None =>
      ignore(
        portal.put_membership({
          membership_id,
          tenant_ref: trial.tenant_ref,
          organization_id: trial.organization_id,
          subject_ref: account.subject_ref,
          roles: [Developer],
          active: true,
          created_unix_ms: trial.starts_unix_ms,
        }),
      )
  }
  let user_id = "trial-user-\{account_fingerprint}"
  let grant_id = "trial-grant-\{fingerprint}"
  let lease_id = "trial-lease-\{fingerprint}"
  let workspace = directory.snapshot(now)
  match workspace.users.iter().find_first(value => value.user_id == user_id) {
    Some(existing) =>
      if existing.subject_ref != account.subject_ref ||
        existing.email.to_lower() != account.email.to_lower() ||
        existing.state != UserActive {
        raise Failure::Failure(
          "trial workspace user conflicts with durable state",
        )
      }
    None =>
      ignore(
        directory.create_user({
          version: @workspace.contract_version,
          user_id,
          subject_ref: account.subject_ref,
          display_name: account.display_name,
          email: account.email,
          state: UserActive,
          created_unix_ms: trial.starts_unix_ms,
          last_active_unix_ms: None,
          identity_receipt: "trial:\{trial.trial_id}",
        }),
      )
  }
  let after_user = directory.snapshot(now)
  match
    after_user.access_grants
    .iter()
    .find_first(value => value.grant_id == grant_id) {
    Some(existing) =>
      if existing.user_id != user_id ||
        existing.tenant_ref != trial.tenant_ref ||
        existing.access != Developer ||
        existing.state != GrantActive ||
        existing.expires_unix_ms != trial.expires_unix_ms {
        raise Failure::Failure(
          "trial workspace grant conflicts with durable state",
        )
      }
    None =>
      ignore(
        directory.issue_access_grant(
          {
            version: @workspace.contract_version,
            grant_id,
            user_id,
            tenant_ref: trial.tenant_ref,
            access: Developer,
            starts_unix_ms: trial.starts_unix_ms,
            expires_unix_ms: trial.expires_unix_ms,
            state: GrantActive,
            policy_receipt: "trial:\{trial.trial_id}",
          },
          now,
        ),
      )
  }
  let after_grant = directory.snapshot(now)
  match
    after_grant.leases.iter().find_first(value => value.lease_id == lease_id) {
    Some(existing) =>
      if existing.subject_ref != account.subject_ref ||
        existing.tenant_ref != trial.tenant_ref ||
        existing.access != Developer ||
        existing.state != Active ||
        existing.expires_unix_ms != trial.expires_unix_ms {
        raise Failure::Failure(
          "trial workspace lease conflicts with durable state",
        )
      }
    None =>
      ignore(
        directory.issue_lease(
          {
            version: @workspace.contract_version,
            lease_id,
            tenant_ref: trial.tenant_ref,
            subject_ref: account.subject_ref,
            access: Developer,
            limits: {
              max_active_sessions: 1,
              max_session_duration_ms: 1800000L,
              capabilities: [
                {
                  capability: TextGenerate,
                  max_concurrent_requests: 1,
                  max_requests_per_hour: if event is Some(e) {
                    e.maximum_requests.to_int()
                  } else {
                    20
                  },
                  max_input_units_per_request: if event is Some(e) {
                    e.input_budget()
                  } else {
                    16384
                  },
                  max_output_units_per_request: if event is Some(e) {
                    e.output_budget()
                  } else {
                    2048
                  },
                },
              ],
            },
            starts_unix_ms: trial.starts_unix_ms,
            expires_unix_ms: trial.expires_unix_ms,
            state: Active,
            policy_receipt: "trial:\{trial.trial_id}",
          },
          now,
        ),
      )
  }
  if self.management_database is Some(_) {
    self.commercial_mutex.acquire()
    defer self.commercial_mutex.release()
    let before = self.commercial_store.durable_snapshot()
    errdefer ignore(self.commercial_store.replace_from_durable_snapshot(before))
    if self.commercial_store.organization(trial.organization_id) is None {
      self.commercial_store.add_organization({
        organization_id: trial.organization_id,
        display_name: "Trial — \{account.display_name}",
        state: Active,
        verification_ref: Some("trial:\{trial.trial_id}"),
        legal_profile: None,
        created_unix_ms: trial.starts_unix_ms,
      })
    }
    let cost_center_id = "trial-cost-\{fingerprint}"
    let commercial = self.commercial_store.durable_snapshot().commercial
    if !commercial.cost_centers.any(value => {
        value.cost_center_id == cost_center_id
      }) {
      self.commercial_store.add_cost_center({
        cost_center_id,
        organization_id: trial.organization_id,
        parent_cost_center_id: None,
        display_name: "Free trial",
        created_unix_ms: trial.starts_unix_ms,
      })
    }
    if self.commercial_store.project_for_organization(
        trial.organization_id,
        trial.project_id,
      )
      is None {
      self.commercial_store.add_project({
        project_id: trial.project_id,
        organization_id: trial.organization_id,
        cost_center_id,
        display_name: "Free trial",
        created_unix_ms: trial.starts_unix_ms,
      })
    }
    self.persist_commercial_state()
  }
  if event is Some(_) && self.scheduler is Some(scheduler) {
    scheduler.set_quota({
      tenant_ref: trial.tenant_ref,
      max_inflight: 1,
      max_accelerator_ms: trial.expires_unix_ms - trial.starts_unix_ms,
      window_ms: trial.expires_unix_ms - trial.starts_unix_ms,
    })
  }
  Some(trial)
}

///|
async fn ApiService::current_account_session(
  self : ApiService,
  headers : Map[String, String],
) -> @account.AccountAuthorization? {
  guard self.account_store is Some(accounts) &&
    bearer_secret(headers) is Some(secret) &&
    secret.has_prefix("lnxs_") else {
    return None
  }
  Some(accounts.authorize(secret, @async.now())) catch {
    _ => None
  }
}

///|
fn path_identifier(path : String, prefix : String, suffix : String) -> String? {
  if !path.has_prefix(prefix) ||
    !path.has_suffix(suffix) ||
    path.length() <= prefix.length() + suffix.length() {
    return None
  }
  let value = path[prefix.length():path.length() - suffix.length()].to_owned()
  if @contracts.valid_identifier(value) {
    Some(value)
  } else {
    None
  }
}

///|
async fn ApiService::handle_accounts(
  self : ApiService,
  verb : ApiMethod,
  path : String,
  headers : Map[String, String],
  body : String,
  allow_asserted_subject : Bool,
) -> HttpReply {
  guard self.account_store is Some(accounts) else {
    return api_error(
      503, "AccountStoreUnavailable", "durable human-account authority is unavailable",
      true,
    )
  }
  if verb == Post && path == "/v1/auth/register" {
    let now = @async.now()
    guard allow_asserted_subject &&
      decode_registration(body) is Some(intent) &&
      self.trusted_registration_assertion(headers, now) is Some(assertion) else {
      return api_error(
        401, "IdentityAssertionRejected", "a fresh gateway-signed registration identity is required",
        false,
      )
    }
    match intent.invitation_secret {
      None => {
        let registered = try
          accounts.register_open(
            assertion.issuer,
            assertion.subject,
            assertion.replay_key,
            assertion.display_name,
            assertion.email,
            intent.lifetime_ms,
            now,
          )
        catch {
          error => return account_error(error)
        } noraise {
          value => value
        }
        let trial = try
          self.ensure_registration_trial(
            registered.account,
            now,
            self.open_trial_lifetime_ms,
            self.open_trial_maximum_requests,
            self.open_trial_allowed_models,
          )
        catch {
          _ =>
            return api_error(
              503, "TrialProvisioningPending", "the account is registered; retry sign-in to finish the bounded trial workspace",
              true,
            )
        } noraise {
          value => value
        }
        self.operator_audit_as(
          registered.account.subject_ref,
          "account.open-register",
          registered.account.account_id,
          "oidc-registration:verified",
        )
        return json_reply(201, {
          "account": registered.account.to_json(),
          "session": registered.session.to_json(),
          "trial": match trial {
            Some(value) => value.to_json()
            None => Json::null()
          },
        })
      }
      Some(invitation_secret) => {
        guard self.portal_store is Some(portal) else {
          return api_error(
            503, "PortalStoreUnavailable", "invited registration requires the portal membership authority",
            true,
          )
        }
        let registered = try
          accounts.register_with_invitation(
            invitation_secret,
            assertion.issuer,
            assertion.subject,
            assertion.email,
            assertion.replay_key,
            assertion.display_name,
            intent.lifetime_ms,
            now,
          )
        catch {
          error => return account_error(error)
        } noraise {
          value => value
        }
        let fingerprint = registered.account.account_id["account-".length():].to_owned()
        let membership_id = "membership-\{fingerprint}"
        match
          portal.snapshot().memberships
          .iter()
          .find_first(membership => membership.membership_id == membership_id) {
          Some(existing) =>
            if existing.subject_ref != registered.account.subject_ref ||
              existing.organization_id != registered.invitation.organization_id ||
              existing.tenant_ref != registered.invitation.tenant_ref ||
              !existing.active ||
              !@portal.role_allows(existing.roles, Developer) {
              return api_error(
                409, "RegistrationConflict", "the invited enterprise membership conflicts with existing access",
                false,
              )
            }
          None => {
            let membership : @portal.EnterpriseMembership = {
              membership_id,
              tenant_ref: registered.invitation.tenant_ref,
              organization_id: registered.invitation.organization_id,
              subject_ref: registered.account.subject_ref,
              roles: [Developer],
              active: true,
              created_unix_ms: now,
            }
            try {
              match accounts.trial_for_account(registered.account.account_id) {
                Some(_) => {
                  ignore(
                    portal.replace_trial_membership(
                      "trial-membership-\{fingerprint}",
                      membership,
                    ),
                  )
                  ignore(
                    accounts.revoke_trial_for_account(
                      registered.account.account_id,
                      now,
                    ),
                  )
                  match self.workspace_directory {
                    Some(directory) => {
                      ignore(
                        directory.revoke_access_grant(
                          "trial-grant-\{fingerprint}",
                          now,
                        ),
                      ) catch {
                        _ => ()
                      }
                      ignore(
                        directory.revoke_lease(
                          "trial-lease-\{fingerprint}",
                          now,
                        ),
                      ) catch {
                        _ => ()
                      }
                    }
                    None => ()
                  }
                }
                None => ignore(portal.put_membership(membership))
              }
            } catch {
              _ =>
                return api_error(
                  503, "PortalMembershipPersistenceFailed", "registration was recorded; retry with a fresh identity assertion to complete membership",
                  true,
                )
            }
          }
        }
        self.operator_audit_as(
          registered.account.subject_ref,
          "account.invited-register",
          registered.account.account_id,
          "invitation:\{registered.invitation.invitation_id}",
        )
        return json_reply(201, registered.to_json())
      }
    }
  }
  if verb == Post && path == "/v1/auth/session:exchange" {
    guard allow_asserted_subject &&
      decode_session_exchange(body) is Some(intent) &&
      self.trusted_identity_assertion(headers, @async.now()) is Some(assertion) else {
      return api_error(
        401, "IdentityAssertionRejected", "a fresh signed identity assertion is required",
        false,
      )
    }
    let issued = try
      accounts.issue_session(
        assertion.issuer,
        assertion.subject,
        assertion.replay_key,
        intent.lifetime_ms,
        @async.now(),
      )
    catch {
      error => return account_error(error)
    } noraise {
      value => value
    }
    return json_reply(201, issued.to_json())
  }
  if path.has_prefix("/v1/auth/") {
    guard self.current_account_session(headers) is Some(authorization) else {
      return api_error(
        401, "Unauthenticated", "a valid account session is required", false,
      )
    }
    match (verb, path) {
      (Post, "/v1/auth/event-trial:redeem") => {
        let now = @async.now()
        let trial = self.ensure_registration_trial(
          authorization.account,
          now,
          0L,
          0L,
          [],
        ) catch {
          _ =>
            return api_error(
              409, "EventTrialUnavailable", "event registration is closed, full, not ready, or this account already has different access",
              true,
            )
        }
        return match trial {
          Some(value) if value.event_id is Some(_) &&
            value.revoked_unix_ms is None &&
            now < value.expires_unix_ms => json_reply(200, value.to_json())
          Some(_) =>
            api_error(
              409, "EventTrialUnavailable", "existing access cannot be replaced or extended by event redemption",
              false,
            )
          None =>
            api_error(
              409, "EventTrialUnavailable", "no event is accepting registrations",
              false,
            )
        }
      }
      (Post, "/v1/auth/wifi-trial:redeem") => {
        if self.wifi_trial_maximum_requests == 0L {
          return api_error(
            503, "WifiTrialUnavailable", "visitor trial is not configured", false,
          )
        }
        let now = @async.now()
        if !self.trusted_wifi_trial_assertion(headers, now) {
          return api_error(
            403, "WifiTrialNetworkRequired", "connect to the approved guest Wi-Fi and retry",
            false,
          )
        }
        match accounts.trial_for_account(authorization.account.account_id) {
          Some(existing) => {
            if existing.event_id is Some(_) ||
              existing.expires_unix_ms - existing.starts_unix_ms != 3600000L {
              return api_error(
                409, "TrialAlreadyUsed", "this account already has a different trial",
                false,
              )
            }
            return json_reply(200, existing.to_json())
          }
          None => ()
        }
        let trial = try
          self.ensure_open_trial(
            authorization.account,
            now,
            3600000L,
            self.wifi_trial_maximum_requests,
            self.wifi_trial_allowed_models,
          )
        catch {
          _ =>
            return api_error(
              503, "WifiTrialProvisioningPending", "trial provisioning is pending; retry while on guest Wi-Fi",
              true,
            )
        } noraise {
          value => value
        }
        guard trial is Some(value) else {
          return api_error(
            503, "WifiTrialUnavailable", "visitor trial is not configured", false,
          )
        }
        self.operator_audit_as(
          authorization.account.subject_ref,
          "account.wifi-trial-redeem",
          value.trial_id,
          "guest-network:gateway-attested",
        )
        return json_reply(201, value.to_json())
      }
      (Get, "/v1/auth/trial") => {
        let trial = accounts.trial_for_account(authorization.account.account_id)
        let projection = Json(trial)
        let projection = if trial is Some(value) {
          let event = accounts.event_for_tenant(value.tenant_ref)
          trial_budget_projection(
            projection,
            event.map_or(8192, e => e.input_budget()),
            event.map_or(2048, e => e.output_budget()),
          )
        } else {
          projection
        }
        return json_reply(200, projection)
      }
      (Get, "/v1/auth/self") =>
        return json_reply(200, authorization.account.to_json())
      (Get, "/v1/auth/sessions") =>
        return json_reply(
          200,
          Json(accounts.sessions_for_account(authorization.account.account_id)),
        )
      (Post, "/v1/auth/logout") => {
        let revoked = accounts.revoke_session(
          authorization.session_id,
          authorization.account.account_id,
          @async.now(),
        )
        return json_reply(200, revoked.to_json())
      }
      (Post, "/v1/auth/sessions:revoke-all") => {
        let count = accounts.revoke_all_sessions(
          authorization.account.account_id,
          @async.now(),
        )
        return json_reply(200, { "revoked_sessions": count })
      }
      (Post, _) => {
        guard path_identifier(path, "/v1/auth/sessions/", ":revoke")
          is Some(session_id) else {
          return api_error(404, "NotFound", "route was not found", false)
        }
        let revoked = try
          accounts.revoke_session(
            session_id,
            authorization.account.account_id,
            @async.now(),
          )
        catch {
          error => return account_error(error)
        } noraise {
          value => value
        }
        return json_reply(200, revoked.to_json())
      }
      _ => return api_error(404, "NotFound", "route was not found", false)
    }
  }
  guard self.operator_identity(headers) is Some(operator_id) else {
    return api_error(
      401, "Unauthenticated", "valid operator authority is required", false,
    )
  }
  match (verb, path) {
    (Get, "/v1/accounts/event-trials") =>
      json_reply(200, Json(self.event_trial_views(@async.now())))
    (Post, "/v1/accounts/event-trials") =>
      self.save_event_trial(operator_id, body, @async.now())
    (Post, _) if path.has_prefix("/v1/accounts/event-trials/") &&
      path.has_suffix("/participants") => {
      guard path_identifier(path, "/v1/accounts/event-trials/", "/participants")
        is Some(event_id) else {
        return api_error(
          400, "InvalidRequest", "invalid event identifier", false,
        )
      }
      self.enroll_event_participant(operator_id, event_id, body, @async.now())
    }
    (Get, "/v1/accounts/trial-summary") =>
      json_reply(200, self.trial_summary(@async.now()))
    (Get, "/v1/account-invitations") =>
      json_reply(200, Json(accounts.invitation_views()))
    (Post, "/v1/account-invitations") => {
      guard decode_account_invitation(body) is Some(intent) else {
        return api_error(
          400, "InvalidRequest", "invalid account invitation intent", false,
        )
      }
      if self.management_database is Some(_) &&
        !self.commercial_project_exists(
          intent.organization_id,
          intent.project_id,
        ) {
        return api_error(
          409, "CommercialProjectRequired", "the invitation must reference a project owned by the organization",
          false,
        )
      }
      let issued = try
        accounts.issue_invitation(
          {
            invitation_id: intent.invitation_id,
            email: intent.email,
            organization_id: intent.organization_id,
            tenant_ref: intent.tenant_ref,
            project_id: intent.project_id,
            created_by: operator_id,
            expires_unix_ms: intent.expires_unix_ms,
          },
          @async.now(),
        )
      catch {
        error => return account_error(error)
      } noraise {
        value => value
      }
      self.operator_audit_as(
        operator_id,
        "account.invitation.issue",
        issued.invitation.invitation_id,
        "account-invitation:issued",
      )
      json_reply(201, issued.to_json())
    }
    (Get, "/v1/accounts") => json_reply(200, Json(accounts.views()))
    (Get, _) if path.has_prefix("/v1/accounts/") && path.has_suffix("/view") => {
      guard path_identifier(path, "/v1/accounts/", "/view") is Some(account_id) &&
        accounts.view(account_id) is Some(account) else {
        return api_error(404, "NotFound", "account record was not found", false)
      }
      json_reply(200, account.to_json())
    }
    (Post, "/v1/accounts") => {
      guard decode_account_create(body) is Some(intent) else {
        return api_error(400, "InvalidRequest", "invalid account intent", false)
      }
      let now = @async.now()
      let created = try
        accounts.create({
          version: @account.contract_version,
          account_id: intent.account_id,
          subject_ref: intent.subject_ref,
          identity_issuer: intent.identity_issuer,
          identity_subject_sha256: @account.identity_subject_digest(
            intent.identity_issuer,
            intent.identity_subject,
          ),
          display_name: intent.display_name,
          email: intent.email,
          identity_receipt: intent.identity_receipt,
          roles: intent.roles,
          state: intent.state,
          created_unix_ms: now,
          updated_unix_ms: now,
        })
      catch {
        error => return account_error(error)
      } noraise {
        value => value
      }
      self.operator_audit_as(
        operator_id,
        "account.create",
        created.account_id,
        "account-created:\{created.account_id}",
      )
      json_reply(201, created.to_json())
    }
    (Post, _) => {
      let transition : (@account.AccountState, String)? = if path.has_suffix(
          ":activate",
        ) {
        Some((Active, ":activate"))
      } else if path.has_suffix(":suspend") {
        Some((Suspended, ":suspend"))
      } else if path.has_suffix(":revoke") {
        Some((Revoked, ":revoke"))
      } else {
        None
      }
      match transition {
        Some((state, suffix)) => {
          guard path_identifier(path, "/v1/accounts/", suffix)
            is Some(account_id) else {
            return api_error(404, "NotFound", "route was not found", false)
          }
          let expected_account = try {
            if body.trim() == "" {
              None
            } else {
              account_expectation(@json.parse(body))
            }
          } catch {
            _ =>
              return api_error(
                400, "InvalidRequest", "invalid account expectation", false,
              )
          }
          let now = @async.now()
          let revokes_keys = state == Suspended || state == Revoked
          let updated = try
            self.with_trial_account_lock(revokes_keys, () => {
              accounts.set_state(account_id, state, now, expected_account?, before_commit=current => {
                if revokes_keys {
                  self.revoke_account_credentials(current.subject_ref, now)
                }
              })
            })
          catch {
            error => return account_error(error)
          } noraise {
            value => value
          }
          self.operator_audit_as(
            operator_id,
            "account.state.change",
            account_id,
            "account-state:\{account_id}:\{Repr(state)}",
          )
          json_reply(200, updated.to_json())
        }
        None => {
          guard path_identifier(path, "/v1/accounts/", ":set-roles")
            is Some(account_id) else {
            return api_error(404, "NotFound", "route was not found", false)
          }
          let (intent, expected_account) = try {
            let value = @json.parse(body)
            let intent : AccountRolesIntent = @json.from_json(value)
            (intent, account_expectation(value))
          } catch {
            _ =>
              return api_error(
                400, "InvalidRequest", "invalid account role intent", false,
              )
          }
          if !valid_account_roles(intent.roles) {
            return api_error(
              400, "InvalidRequest", "invalid account role intent", false,
            )
          }
          let now = @async.now()
          let removes_access = !@account.role_allows(
            intent.roles,
            EnterpriseUser,
          )
          let updated = try
            self.with_trial_account_lock(removes_access, () => {
              accounts.set_roles(
                account_id,
                intent.roles,
                now,
                expected_account?,
                before_commit=current => {
                  if removes_access &&
                    @account.role_allows(current.roles, EnterpriseUser) {
                    self.revoke_account_credentials(current.subject_ref, now)
                  }
                },
              )
            })
          catch {
            error => return account_error(error)
          } noraise {
            value => value
          }
          self.operator_audit_as(
            operator_id,
            "account.roles.change",
            account_id,
            "account-roles:\{account_id}",
          )
          json_reply(200, updated.to_json())
        }
      }
    }
    _ => api_error(404, "NotFound", "route was not found", false)
  }
}

///|
// Keep the deployed optional-value wire shape while adding current policy
// budgets. Supported toolchains encode Some as either an object or [object].
fn trial_budget_projection(
  projection : Json,
  input_bytes : Int32,
  output_tokens : Int32,
) -> Json {
  match projection {
    Object(fields) | Array([Object(fields)]) => {
      fields["max_input_bytes"] = Json(input_bytes)
      fields["max_output_tokens"] = Json(output_tokens)
    }
    _ => ()
  }
  projection
}
