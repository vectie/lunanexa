///|
pub struct CredentialIssuerReadinessSource {
  priv path : String
  priv verification_key : String
}

///|
/// Validate static configuration independently from the mounted document.
pub fn CredentialIssuerReadinessSource::from_config(
  path : String?,
  verification_key : String?,
) -> CredentialIssuerReadinessSource? raise @credential.CredentialHandoffError {
  match (path, verification_key) {
    (None, None) | (Some(""), None) | (None, Some("")) => None
    (Some(path), Some(verification_key)) => {
      guard path.has_prefix("/") &&
        path.rev_find("/") is Some(separator) &&
        separator > 0 &&
        separator < path.length() - 1 &&
        verification_key.length() >= 32 &&
        verification_key.length() <= 4096 else {
        raise InvalidInput(
          "credential issuer readiness configuration is invalid",
        )
      }
      Some({ path, verification_key, })
    }
    _ =>
      raise InvalidInput(
        "credential issuer readiness path and secret must be configured together",
      )
  }
}

///|
/// Creates the signature used by the deployment evidence producer. Production
/// evidence must be emitted only after the deployment-owned issuer check succeeds.
pub fn issuer_readiness_signature(
  evidence : @credential.CredentialIssuerReadinessEvidence,
  secret : String,
) -> String {
  if secret.length() < 32 || secret.length() > 4096 {
    return ""
  }
  let material = { ..evidence, signature: "", }.to_json().stringify()
  @crypto.bytes_to_hex_string(
    @crypto.hmac(
      @crypto.SHA256::new(),
      @utf8.encode(secret).exact_view(),
      @utf8.encode(material).exact_view(),
    ),
  )
}

///|
async fn read_issuer_readiness_bytes(path : String) -> Bytes {
  let file = @fs.open(path, mode=ReadOnly)
  defer file.close()
  let limit = 16384
  let buffer = FixedArray::make(limit + 1, b'\x00')
  for size = 0 {
    let read = file.read(buffer, offset=size, max_len=limit + 1 - size)
    let next = size + read
    guard next <= limit && next > 0 else {
      raise @credential.CredentialHandoffError::InvalidInput(
        "credential issuer readiness document size is invalid",
      )
    }
    if read == 0 {
      return Bytes::from_array(buffer[:size])
    }
    continue next
  }
}

///|
/// Accept projected Secret links only when they resolve inside the mount.
async fn CredentialIssuerReadinessSource::load(
  self : CredentialIssuerReadinessSource,
  now_unix_ms : Int64,
) -> @credential.CredentialIssuerReadinessEvidence {
  let resolved = @fs.realpath(self.path)
  let separator = self.path.rev_find("/").unwrap()
  let configured_directory = @fs.realpath(self.path[:separator])
  guard resolved.has_prefix("\{configured_directory}/") &&
    @fs.kind(resolved, follow_symlink=true) == Regular else {
    raise @credential.CredentialHandoffError::InvalidInput(
      "credential issuer readiness must resolve inside its configured directory",
    )
  }
  let bytes = read_issuer_readiness_bytes(resolved)
  let evidence : @credential.CredentialIssuerReadinessEvidence = @json.from_json(
    @json.parse(@utf8.decode(bytes)),
  ) catch {
    _ =>
      raise @credential.CredentialHandoffError::InvalidInput(
        "credential issuer readiness document is malformed",
      )
  }
  let expected = issuer_readiness_signature(evidence, self.verification_key)
  guard @credential.credential_issuer_evidence_ready(evidence, now_unix_ms) &&
    expected.length() == evidence.signature.length() else {
    raise @credential.CredentialHandoffError::InvalidInput(
      "credential issuer readiness evidence is invalid or expired",
    )
  }
  let mut difference = 0
  for index in 0..<expected.length() {
    difference = difference |
      (expected[index].to_int() ^ evidence.signature[index].to_int())
  }
  guard difference == 0 else {
    raise @credential.CredentialHandoffError::InvalidInput(
      "credential issuer readiness signature is invalid",
    )
  }
  evidence
}

///|
pub async fn load_issuer_readiness_evidence(
  path : String?,
  secret : String?,
  now_unix_ms : Int64,
) -> @credential.CredentialIssuerReadinessEvidence? {
  match CredentialIssuerReadinessSource::from_config(path, secret) {
    Some(source) => Some(source.load(now_unix_ms))
    None => None
  }
}

///|
priv struct IssuerReceiptWindow {
  checked_unix_ms : Int64
  expires_unix_ms : Int64
}

///|
fn IssuerReceiptWindow::contains(
  self : IssuerReceiptWindow,
  time : Int64,
) -> Bool {
  self.checked_unix_ms <= time && time < self.expires_unix_ms
}

///|
priv struct RetainedIssuerReceiptWindow {
  window : IssuerReceiptWindow
  request_deadline_unix_ms : Int64
}

///|
priv struct IssuerReadinessHistory {
  latest : @credential.CredentialIssuerReadinessEvidence
  receipt_window : IssuerReceiptWindow
  previous_windows : Array[RetainedIssuerReceiptWindow]
}

///|
fn IssuerReadinessHistory::first(
  evidence : @credential.CredentialIssuerReadinessEvidence,
) -> IssuerReadinessHistory {
  {
    latest: evidence,
    receipt_window: {
      checked_unix_ms: evidence.checked_unix_ms,
      expires_unix_ms: evidence.expires_unix_ms,
    },
    previous_windows: [],
  }
}

///|
/// Installs initial deployment-owned health evidence for the external issuer.
/// The evidence is intentionally kept out of customer handoff persistence.
pub fn CredentialHandoffStore::with_issuer_readiness(
  self : CredentialHandoffStore,
  evidence : @credential.CredentialIssuerReadinessEvidence,
) -> CredentialHandoffStore raise @credential.CredentialHandoffError {
  guard @credential.credential_issuer_evidence_ready(
    evidence,
    evidence.checked_unix_ms,
  ) else {
    raise InvalidInput("credential issuer readiness evidence is invalid")
  }
  { ..self, issuer_readiness: Some(IssuerReadinessHistory::first(evidence)), }
}

///|
pub fn CredentialHandoffStore::issuer_adapter_ready(
  self : CredentialHandoffStore,
  now_unix_ms : Int64,
) -> Bool {
  self.issuer_readiness is Some(history) &&
  @credential.credential_issuer_evidence_ready(history.latest, now_unix_ms)
}

///|
pub fn CredentialHandoffStore::issuer_redirect_ready(
  self : CredentialHandoffStore,
  redirect_url : String,
  now_unix_ms : Int64,
) -> Bool {
  self.issuer_readiness is Some(history) &&
  @credential.credential_issuer_evidence_ready(history.latest, now_unix_ms) &&
  @credential.credential_issuer_origin_matches(history.latest, redirect_url)
}

///|
fn CredentialHandoffStore::issuer_receipt_covered(
  self : CredentialHandoffStore,
  receipt : @credential.CredentialIssuerDispatchReceipt,
  request : @credential.CredentialIssuerRequest,
  received_unix_ms : Int64,
) -> Bool {
  guard self.issuer_readiness is Some(history) &&
    self.issuer_redirect_ready(receipt.issuer_redirect_url, received_unix_ms) else {
    return false
  }
  history.receipt_window.contains(receipt.accepted_unix_ms) ||
  (
    received_unix_ms < request.expires_unix_ms &&
    history.previous_windows.any(previous => {
      received_unix_ms < previous.request_deadline_unix_ms &&
      previous.window.contains(receipt.accepted_unix_ms)
    })
  )
}

///|
/// Refresh from the mounted document. A failed update leaves the last verified
/// proof subject to its original expiry. Only the file task performs I/O.
pub async fn CredentialHandoffStore::refresh_issuer_readiness(
  self : CredentialHandoffStore,
  source : CredentialIssuerReadinessSource,
  now_unix_ms : Int64,
) -> Unit {
  let evidence = @async.with_timeout(5000, () => source.load(now_unix_ms)) catch {
    _ => return
  }
  if self.issuer_readiness is Some(history) &&
    evidence.checked_unix_ms <= history.latest.checked_unix_ms {
    return
  }
  self.mutex.acquire()
  defer self.mutex.release()
  guard self.issuer_readiness is Some(history) else {
    self.issuer_readiness = Some(IssuerReadinessHistory::first(evidence))
    return
  }
  guard evidence.checked_unix_ms > history.latest.checked_unix_ms &&
    evidence.adapter_id == history.latest.adapter_id &&
    @credential.credential_issuer_origin_matches(
      history.latest,
      evidence.health_endpoint,
    ) else {
    return
  }
  let previous_windows = history.previous_windows.filter(previous => {
    now_unix_ms < previous.request_deadline_unix_ms
  })
  let receipt_window = if evidence.checked_unix_ms <=
    history.receipt_window.expires_unix_ms {
    {
      checked_unix_ms: history.receipt_window.checked_unix_ms,
      expires_unix_ms: history.receipt_window.expires_unix_ms.max(
        evidence.expires_unix_ms,
      ),
    }
  } else {
    // Only a request already queued before this interval closed can use it.
    let deadline = self.issuer_requests
      .values()
      .fold(init=0L, (deadline, r) => {
        if r.issuer_redirect_url is None &&
          r.created_unix_ms < history.receipt_window.expires_unix_ms {
          deadline.max(r.expires_unix_ms)
        } else {
          deadline
        }
      })
    if now_unix_ms < deadline {
      previous_windows.push({
        window: history.receipt_window,
        request_deadline_unix_ms: deadline,
      })
    }
    {
      checked_unix_ms: evidence.checked_unix_ms,
      expires_unix_ms: evidence.expires_unix_ms,
    }
  }
  self.issuer_readiness = Some({
    latest: evidence,
    receipt_window,
    previous_windows,
  })
}
