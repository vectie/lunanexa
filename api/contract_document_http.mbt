///|
fn contract_document_path(path : String) -> Bool {
  path == "/v1/contract-documents" || path.has_prefix("/v1/contract-documents/")
}

///|
#derive(FromJson)
priv struct ContractPacketIntent {
  template_id : String?
  packet_id : String
  idempotency_key : String
  order_ref : String
  preceding_packet_ref : String?
  active_forms : Array[@contractdoc.ContractFormKind]
}

///|
#derive(FromJson)
priv struct ContractRenewalIntent {
  packet_id : String
  idempotency_key : String
}

///|
#derive(FromJson)
priv struct ContractInformationUpdate {
  expected_revision : Int64
  changes : Array[@contractdoc.ContractFieldValue]
}

///|
#derive(FromJson)
priv struct ContractRevisionAction {
  expected_revision : Int64
  expected_values_sha256 : String?
}

///|
#derive(FromJson)
priv struct ContractPreviewIntent {
  expected_revision : Int64
  form : @contractdoc.ContractFormKind
  changes : Array[@contractdoc.ContractFieldValue]
}

///|
#derive(FromJson)
priv struct ContractGenerationResult {
  packet_id : String
  expected_revision : Int64
  docx : @contractdoc.ContractGeneratedArtifact
  pdf : @contractdoc.ContractGeneratedArtifact
  worker_receipt : String
  docx_storage : @offline_store.ContractArchiveObject?
  pdf_storage : @offline_store.ContractArchiveObject?
}

///|
#derive(FromJson)
priv struct ContractGenerationFailure {
  packet_id : String
  expected_revision : Int64
  reason : String
  worker_receipt : String
}

///|
/// The operator registers evidence of the offline signed-and-stamped packet.
/// `registered_by` is fixed server-side to the operator authority; browsers
/// never supply actor identities.
#derive(FromJson)
priv struct ContractExecutionRegistration {
  expected_revision : Int64
  evidence_sha256 : String
  signed_on : String
}

///|
#derive(FromJson)
priv struct ContractClosureIntent {
  expected_revision : Int64
  kind : @contractdoc.ContractClosureKind
  reason : String
}

///|
#derive(FromJson)
priv struct ContractSupersessionIntent {
  expected_revision : Int64
  successor_ref : String
  reason : String
}

///|
#derive(FromJson)
priv struct ContractApprovalDecision {
  reason : String
}

///|
fn closure_kind_name(kind : @contractdoc.ContractClosureKind) -> String {
  match kind {
    Expired => "Expired"
    EarlyTermination => "EarlyTermination"
    Settled => "Settled"
  }
}

///|
fn contract_packet_id(path : String, suffix : String) -> String? {
  let prefix = "/v1/contract-documents/self/"
  if !path.has_prefix(prefix) || !path.has_suffix(suffix) {
    return None
  }
  let packet_id = path[prefix.length():path.length() - suffix.length()].to_owned()
  if @contracts.valid_identifier(packet_id) {
    Some(packet_id)
  } else {
    None
  }
}

///|
fn operator_contract_packet_id(path : String, suffix : String) -> String? {
  let prefix = "/v1/contract-documents/operator/packets/"
  if !path.has_prefix(prefix) || !path.has_suffix(suffix) {
    return None
  }
  let packet_id = path[prefix.length():path.length() - suffix.length()].to_owned()
  if @contracts.valid_identifier(packet_id) {
    Some(packet_id)
  } else {
    None
  }
}

///|
fn operator_approval_id(path : String, suffix : String) -> String? {
  let prefix = "/v1/contract-documents/operator/approvals/"
  if !path.has_prefix(prefix) || !path.has_suffix(suffix) {
    return None
  }
  let approval_id = path[prefix.length():path.length() - suffix.length()].to_owned()
  if @contracts.valid_identifier(approval_id) {
    Some(approval_id)
  } else {
    None
  }
}

///|
fn self_approval_id(path : String, suffix : String) -> String? {
  let prefix = "/v1/contract-documents/self/approvals/"
  if !path.has_prefix(prefix) || !path.has_suffix(suffix) {
    return None
  }
  let approval_id = path[prefix.length():path.length() - suffix.length()].to_owned()
  if @contracts.valid_identifier(approval_id) {
    Some(approval_id)
  } else {
    None
  }
}

///|
/// Whether the packet's `lease.total_rent` strictly exceeds the configured
/// four-eyes threshold. An unparseable or missing amount fails safe and
/// counts as over threshold; an unset threshold keeps the direct behavior.
fn ApiService::contract_approval_required(
  self : ApiService,
  packet : @contractdoc.ContractPacket,
) -> Bool {
  guard self.contract_approval_threshold_minor_units is Some(threshold) else {
    return false
  }
  match packet.value("lease.total_rent") {
    Some(raw) =>
      match @contractdoc.parse_cny_minor_units(raw) {
        Some(amount) => amount > threshold
        None => true
      }
    None => true
  }
}

///|
/// Records a durable pending approval instead of applying the transition and
/// answers 202. The requesting operator is audited as the initiator and the
/// platform operators are notified so a second pair of eyes decides.
async fn ApiService::request_contract_approval(
  self : ApiService,
  store : @contractdoc_store.ContractDocumentStore,
  packet : @contractdoc.ContractPacket,
  initiator : String,
  action : String,
  expected_revision : Int64,
  payload : @contractdoc.ContractApprovalPayload,
) -> HttpReply {
  let now = @async.now()
  let frozen_payload : @contractdoc.ContractApprovalPayload = {
    ..payload,
    amount_minor_units: match packet.value("lease.total_rent") {
      Some(value) => @contractdoc.parse_cny_minor_units(value)
      None => None
    },
    packet_values_sha256: packet.values_sha256,
  }
  let approval : @contractdoc.ContractApproval = {
    approval_id: "contract-approval-\{packet.packet_id}-\{now}",
    packet_id: packet.packet_id,
    action,
    expected_revision,
    payload: frozen_payload,
    initiator,
    created_unix_ms: now,
    status: Pending,
    decided_by: None,
    decided_unix_ms: None,
    decision_reason: None,
  }
  let created = try store.create_approval(approval) catch {
    error => return contract_document_error(error)
  } noraise {
    value => value
  }
  self.operator_audit_as(
    initiator,
    "contract.approval.requested",
    packet.packet_id,
    "approval:\{created.approval_id}:action:\{action}",
  )
  self.notify_contract_approval_requested(created, now)
  json_reply(202, created.to_json())
}

///|
fn contract_document_error(error : Error) -> HttpReply {
  match error {
    @contractdoc.ContractDocumentError::NotFound(_) =>
      api_error(
        404, "ContractPacketNotFound", "contract packet was not found", false,
      )
    @contractdoc.ContractDocumentError::StaleRevision =>
      api_error(
        409, "StaleContractRevision", "contract packet changed; refresh before retrying",
        true,
      )
    @contractdoc.ContractDocumentError::MissingRequiredFields(_) =>
      api_error(
        409, "ContractInformationIncomplete", "required source fields are incomplete",
        false,
      )
    @contractdoc.ContractDocumentError::ConfirmationMismatch =>
      api_error(
        409, "ContractConfirmationMismatch", "confirmed information changed", false,
      )
    @contractdoc.ContractDocumentError::InvalidTransition(_) =>
      api_error(
        409, "ContractTransitionRejected", "contract packet is not in the required state",
        false,
      )
    @contractdoc.ContractDocumentError::AlreadyExists(_)
    | @contractdoc.ContractDocumentError::IdempotencyConflict(_) =>
      api_error(
        409, "ContractPacketConflict", "contract packet already exists with different content",
        false,
      )
    @contractdoc.ContractDocumentError::ForbiddenSecret(_) =>
      api_error(
        400, "ContractSecretRejected", "this source field must be completed offline",
        false,
      )
    @contractdoc.ContractDocumentError::ContractNotEffective(_) =>
      api_error(
        409, "ContractPredecessorNotEffective", "the preceding contract packet is not effective",
        false,
      )
    @contractdoc.ContractDocumentError::ContractNotRenewable(_) =>
      api_error(
        409, "ContractRenewalRejected", "contract packet is not in a renewable state",
        false,
      )
    @contractdoc.ContractDocumentError::InvalidEvidence(_) =>
      api_error(
        400, "ContractEvidenceRejected", "contract execution evidence is invalid",
        false,
      )
    @contractdoc.ContractDocumentError::InvalidExecutionDate(_) =>
      api_error(
        400, "ContractExecutionDateRejected", "the signing date must be a YYYY-MM-DD calendar date",
        false,
      )
    @contractdoc.ContractDocumentError::SettlementMismatch(detail) =>
      api_error(409, "ContractSettlementMismatch", detail, false)
    @contractdoc.ContractDocumentError::ContractApprovalNotFound(_) =>
      api_error(
        404, "ContractApprovalNotFound", "contract approval was not found", false,
      )
    @contractdoc.ContractDocumentError::ContractApprovalSelfDecision(_) =>
      api_error(
        409, "ContractApprovalSelfDecision", "a second operator must decide the approval",
        false,
      )
    @contractdoc.ContractDocumentError::ContractApprovalAlreadyDecided(_) =>
      api_error(
        409, "ContractApprovalAlreadyDecided", "contract approval was already decided",
        false,
      )
    _ =>
      api_error(
        400, "ContractDocumentRejected", "contract document request was rejected",
        false,
      )
  }
}

///|
fn contract_preview_template_path(
  manifest : @contractdoc.ContractTemplateManifest,
  assets_root? : String,
) -> String {
  let root = assets_root
    .unwrap_or(
      @env.get_env_var("LUNANEXA_CONTRACT_ASSETS_ROOT").unwrap_or(
        "assets/contracts",
      ),
    )
    .trim_end(chars="/")
    .to_owned()
  match manifest.template_id {
    "youthpolicy-device-undertaking-ofl-v2" =>
      "\{root}/youthpolicy/undertaking-ofl-v2/\{manifest.fillable_filename}"
    "youthpolicy-device-undertaking-v1" =>
      "\{root}/youthpolicy/undertaking-v1/\{manifest.fillable_filename}"
    _ =>
      @env.get_env_var("LUNANEXA_CONTRACT_TEMPLATE_PATH").unwrap_or(
        "\{root}/youthpolicy/v1/\{manifest.fillable_filename}",
      )
  }
}

///|
/// Catalog retains immutable legacy manifests for existing packets.
fn contract_document_catalog() -> Array[@contractdoc.ContractTemplateManifest] {
  [
    @contractdoc.youthpolicy_remote_lease_manifest(),
    @contractdoc.undertaking_ofl_manifest(),
    @contractdoc.undertaking_manifest(),
  ]
}

///|
/// Known immutable quote terms cannot silently change typography/template
/// edition. Unknown historical digests retain their existing admission rules.
fn undertaking_quote_matches_template(
  order : @offline.CommercialOrder,
  manifest : @contractdoc.ContractTemplateManifest,
) -> Bool {
  guard order.quote is Some(quote) else { return false }
  let old_digest = @contractdoc.undertaking_manifest().sha256
  let new_digest = @contractdoc.undertaking_ofl_manifest().sha256
  if quote.terms_digest == old_digest || quote.terms_digest == new_digest {
    quote.terms_digest == manifest.sha256
  } else {
    true
  }
}

///|
async fn moonleaf_contract_preview(
  manifest : @contractdoc.ContractTemplateManifest,
  packet : @contractdoc.ContractPacket,
  actor : @contractdoc.ContractFieldOwner,
  request : ContractPreviewIntent,
) -> HttpReply {
  if request.expected_revision != packet.revision {
    return api_error(
      409, "StaleContractRevision", "contract packet changed; refresh before previewing",
      true,
    )
  }
  let template_path = contract_preview_template_path(manifest)
  let template = try
    @fs.read_file(template_path).binary().to_fixedarray()
  catch {
    _ =>
      return api_error(
        503, "ContractTemplateUnavailable", "the MoonLeaf contract template is unavailable",
        true,
      )
  } noraise {
    value => value
  }
  let preview = try
    @contract_preview.render(
      template,
      manifest,
      packet,
      actor,
      request.form,
      request.changes,
    )
  catch {
    _ =>
      return api_error(
        400, "ContractPreviewRejected", "MoonLeaf rejected the contract preview request",
        false,
      )
  } noraise {
    value => value
  }
  json_reply(200, preview.to_json())
}

///|
fn linked_order_values(
  packet : @contractdoc.ContractPacket,
) -> Array[@contractdoc.ContractFieldValue] {
  if packet.active_forms.contains(AccessConfirmation) {
    [{ field_id: "access.order_number", value: packet.order_ref, }]
  } else {
    []
  }
}

///|
/// Applies platform-derived linked values on the creation write path. Reads
/// (`GET`) never mutate the store; the order reference is fixed at creation,
/// so synchronizing here and on idempotent replays keeps the value durable.
async fn synchronize_linked_contract_values(
  store : @contractdoc_store.ContractDocumentStore,
  manifest : @contractdoc.ContractTemplateManifest,
  packet : @contractdoc.ContractPacket,
) -> @contractdoc.ContractPacket {
  let changes = linked_order_values(packet).filter(item => {
    packet.value(item.field_id) != Some(item.value)
  })
  if changes.length() == 0 {
    packet
  } else {
    store.update_information(
      manifest,
      packet.packet_id,
      packet.revision,
      changes,
      PlatformDerived,
      "contract-system",
      "linked-order:\{packet.order_ref}",
      @async.now(),
    )
  }
}

///|
async fn ApiService::handle_contract_documents(
  self : ApiService,
  verb : ApiMethod,
  path : String,
  headers : Map[String, String],
  body : String,
  allow_asserted_subject : Bool,
) -> HttpReply {
  guard self.contract_document_store is Some(store) else {
    return api_error(
      503, "ContractDocumentStoreUnavailable", "durable contract-document authority is unavailable",
      true,
    )
  }
  let mut manifest = @contractdoc.youthpolicy_remote_lease_manifest()
  for
    suffix in [
      ":information", ":preview", ":confirm", ":generate", ":execute", ":undertaking-submit",
      ":revise",
    ] {
    let packet_id = match operator_contract_packet_id(path, suffix) {
      Some(id) => Some(id)
      None => contract_packet_id(path, suffix)
    }
    if packet_id is Some(id) && store.packet(id) is Some(packet) {
      manifest = @contractdoc.manifest_for_template_id(packet.template_id)
    }
  }
  if verb == Get &&
    path == "/v1/contract-documents/manifest/catalog" &&
    self.operator_authorized(headers) {
    return json_reply(200, Json(contract_document_catalog()))
  }
  if verb == Get &&
    path == "/v1/contract-documents/manifest" &&
    self.operator_authorized(headers) {
    return json_reply(200, manifest.to_json())
  }
  if path == "/v1/contract-documents/operator/snapshot" ||
    path == "/v1/contract-documents/operator/packets" ||
    path.has_prefix("/v1/contract-documents/operator/packets/") {
    guard self.operator_identity(headers) is Some(operator_id) else {
      return api_error(
        401, "Unauthenticated", "operator authority is required", false,
      )
    }
    return match (verb, path) {
      (Get, "/v1/contract-documents/operator/snapshot") =>
        json_reply(200, store.snapshot().to_json())
      (Get, "/v1/contract-documents/operator/packets") =>
        json_reply(200, Json(store.snapshot().packets))
      (Put, _) if operator_contract_packet_id(path, ":information")
        is Some(packet_id) => {
        let decoded : ContractInformationUpdate? = Some(
          @json.from_json(@json.parse(body)),
        ) catch {
          _ => None
        }
        guard decoded is Some(request) && store.packet(packet_id) is Some(_) else {
          return api_error(
            404, "ContractPacketNotFound", "contract packet was not found", false,
          )
        }
        let updated = try
          store.update_information(
            manifest,
            packet_id,
            request.expected_revision,
            request.changes,
            ManagerOperator,
            operator_id,
            "operator-console",
            @async.now(),
          )
        catch {
          error => return contract_document_error(error)
        } noraise {
          value => value
        }
        json_reply(200, updated.to_json())
      }
      (Post, _) if operator_contract_packet_id(path, ":preview")
        is Some(packet_id) => {
        let decoded : ContractPreviewIntent? = Some(
          @json.from_json(@json.parse(body)),
        ) catch {
          _ => None
        }
        guard decoded is Some(request) &&
          store.packet(packet_id) is Some(packet) else {
          return api_error(
            404, "ContractPacketNotFound", "contract packet was not found", false,
          )
        }
        moonleaf_contract_preview(manifest, packet, ManagerOperator, request)
      }
      (Post, _) if operator_contract_packet_id(path, ":execute")
        is Some(packet_id) => {
        let decoded : ContractExecutionRegistration? = Some(
          @json.from_json(@json.parse(body)),
        ) catch {
          _ => None
        }
        guard decoded is Some(request) &&
          store.packet(packet_id) is Some(packet) else {
          return api_error(
            404, "ContractPacketNotFound", "contract packet was not found", false,
          )
        }
        if @contractdoc.is_undertaking_template(packet.template_id) {
          return api_error(
            409, "UndertakingApprovalRequired", "the user must submit signed evidence for manager approval",
            false,
          )
        }
        if self.contract_approval_required(packet) {
          return self.request_contract_approval(
            store,
            packet,
            operator_id,
            "execute",
            request.expected_revision,
            {
              evidence_sha256: Some(request.evidence_sha256),
              signed_on: Some(request.signed_on),
              kind: None,
              reason: None,
              amount_minor_units: None,
              packet_values_sha256: None,
            },
          )
        }
        let evidence : @contractdoc.ContractExecution = {
          evidence_sha256: request.evidence_sha256,
          signed_on: request.signed_on,
          registered_by: operator_id,
          registered_unix_ms: @async.now(),
        }
        let updated = try
          store.register_execution(
            packet_id,
            request.expected_revision,
            evidence,
            @async.now(),
          )
        catch {
          error => return contract_document_error(error)
        } noraise {
          value => value
        }
        json_reply(200, updated.to_json())
      }
      (Post, _) if operator_contract_packet_id(path, ":close")
        is Some(packet_id) => {
        let decoded : ContractClosureIntent? = Some(
          @json.from_json(@json.parse(body)),
        ) catch {
          _ => None
        }
        guard decoded is Some(request) &&
          store.packet(packet_id) is Some(packet) else {
          return api_error(
            404, "ContractPacketNotFound", "contract packet was not found", false,
          )
        }
        let now = @async.now()
        // Early termination is gated on the settlement ledger: the effective
        // settlement amount due must match the organization's commercial
        // ledger before the contract relationship may close.
        let settlement_check : SettlementLedgerCheck? = if request.kind ==
          EarlyTermination {
          self.check_settlement_against_ledger(packet, now)
        } else {
          None
        }
        match settlement_check {
          Some(Mismatched(detail)) =>
            return contract_document_error(
              @contractdoc.ContractDocumentError::SettlementMismatch(detail),
            )
          _ => ()
        }
        if self.contract_approval_required(packet) {
          return self.request_contract_approval(
            store,
            packet,
            operator_id,
            "close:\{closure_kind_name(request.kind)}",
            request.expected_revision,
            {
              evidence_sha256: None,
              signed_on: None,
              kind: Some(request.kind),
              reason: Some(request.reason),
              amount_minor_units: None,
              packet_values_sha256: None,
            },
          )
        }
        let updated = try
          store.close_packet(
            packet_id,
            request.expected_revision,
            request.kind,
            request.reason,
            operator_id,
            now,
          )
        catch {
          error => return contract_document_error(error)
        } noraise {
          value => value
        }
        match settlement_check {
          Some(Matched(settlement_ref~, minor_units~)) =>
            self.operator_audit_as(
              operator_id,
              "contract.settlement.reconciled",
              updated.packet_id,
              "settlement:\{settlement_ref}:amount-cny:\{@contractdoc.format_cny_minor_units(minor_units)}:ledger-matched",
            )
          Some(LedgerUnused(settlement_ref~)) =>
            self.operator_audit_as(
              operator_id,
              "contract.settlement.ledger-unused",
              updated.packet_id,
              "settlement:\{settlement_ref}:ledger-not-in-use",
            )
          _ => ()
        }
        // Closing a master lease ends the access relationship; the shared
        // closure effects revoke the subject's still-active API credentials.
        // Superseded packets deliberately do NOT trigger revocation: the
        // successor packet continues the relationship, so the `:supersede`
        // branch stays untouched.
        self.apply_master_lease_closure_effects(updated, operator_id, now)
        json_reply(200, updated.to_json())
      }
      (Post, _) if operator_contract_packet_id(path, ":supersede")
        is Some(packet_id) => {
        let decoded : ContractSupersessionIntent? = Some(
          @json.from_json(@json.parse(body)),
        ) catch {
          _ => None
        }
        guard decoded is Some(request) && store.packet(packet_id) is Some(_) else {
          return api_error(
            404, "ContractPacketNotFound", "contract packet was not found", false,
          )
        }
        let updated = try
          store.supersede_packet(
            packet_id,
            request.expected_revision,
            request.successor_ref,
            request.reason,
            operator_id,
            @async.now(),
          )
        catch {
          error => return contract_document_error(error)
        } noraise {
          value => value
        }
        json_reply(200, updated.to_json())
      }
      (Post, _) if operator_contract_packet_id(path, ":renew")
        is Some(source_packet_id) => {
        let decoded : ContractRenewalIntent? = Some(
          @json.from_json(@json.parse(body)),
        ) catch {
          _ => None
        }
        guard decoded is Some(intent) &&
          @contracts.valid_identifier(intent.packet_id) &&
          @contracts.valid_identifier(intent.idempotency_key) &&
          store.packet(source_packet_id) is Some(_) else {
          return api_error(
            404, "ContractPacketNotFound", "contract packet was not found", false,
          )
        }
        let renewed = try
          store.renew_packet(
            source_packet_id,
            intent.packet_id,
            intent.idempotency_key,
            operator_id,
            @async.now(),
          )
        catch {
          error => return contract_document_error(error)
        } noraise {
          value => value
        }
        json_reply(201, renewed.to_json())
      }
      _ => api_error(404, "NotFound", "route was not found", false)
    }
  }
  if path == "/v1/contract-documents/operator/approvals" ||
    path.has_prefix("/v1/contract-documents/operator/approvals?") ||
    path.has_prefix("/v1/contract-documents/operator/approvals/") {
    guard self.operator_identity(headers) is Some(operator_id) else {
      return api_error(
        401, "Unauthenticated", "operator authority is required", false,
      )
    }
    return match (verb, path) {
      (Get, _) if path == "/v1/contract-documents/operator/approvals" ||
        path.has_prefix("/v1/contract-documents/operator/approvals?") => {
        let status : @contractdoc.ContractApprovalStatus? = if path.contains(
            "status=pending",
          ) {
          Some(Pending)
        } else if path.contains("status=approved") {
          Some(Approved)
        } else if path.contains("status=applied") {
          Some(Applied)
        } else if path.contains("status=rejected") {
          Some(Rejected)
        } else {
          None
        }
        json_reply(200, Json(store.list_approvals(status)))
      }
      (Post, _) if operator_approval_id(path, ":approve") is Some(approval_id) => {
        guard store.get_approval(approval_id) is Some(approval) else {
          return api_error(
            404, "ContractApprovalNotFound", "contract approval was not found", false,
          )
        }
        if approval.status == Rejected {
          return api_error(
            409, "ContractApprovalAlreadyDecided", "contract approval was already decided",
            false,
          )
        }
        if approval.status == Pending && operator_id == approval.initiator {
          return api_error(
            409, "ContractApprovalSelfDecision", "a second operator must approve the request",
            false,
          )
        }
        let now = @async.now()
        guard store.packet(approval.packet_id) is Some(packet) else {
          return api_error(
            404, "ContractPacketNotFound", "contract packet was not found", false,
          )
        }
        if approval.action == "undertaking:execute" {
          guard self.offline_commerce_store is Some(commerce) &&
            approval.payload.evidence_sha256 is Some(digest) &&
            undertaking_evidence_valid(
              commerce.snapshot(),
              packet,
              digest,
              true,
              now,
            ) else {
            return api_error(
              409, "UndertakingEvidenceRequired", "current signed undertaking and full prepayment must be independently reviewed for the matching live order",
              false,
            )
          }
        }
        let settlement_check : SettlementLedgerCheck? = match
          approval.payload.kind {
          Some(EarlyTermination) =>
            self.check_settlement_against_ledger(packet, now)
          _ => None
        }
        match settlement_check {
          Some(Mismatched(detail)) =>
            return contract_document_error(
              @contractdoc.ContractDocumentError::SettlementMismatch(detail),
            )
          _ => ()
        }
        let (decided, updated) = try
          store.decide_and_apply_approval(
            approval_id,
            operator_id,
            settlement_check is Some(Matched(_)) ||
            settlement_check is Some(LedgerUnused(_)),
            now,
          )
        catch {
          error => return contract_document_error(error)
        } noraise {
          value => value
        }
        if approval.action.has_prefix("close:") {
          self.apply_master_lease_closure_effects(
            updated,
            approval.initiator,
            now,
          )
        }
        self.operator_audit_as(
          operator_id,
          "contract.approval.approved",
          approval.packet_id,
          "approval:\{approval.approval_id}:action:\{approval.action}",
        )
        json_reply(200, decided.to_json())
      }
      (Post, _) if operator_approval_id(path, ":reject") is Some(approval_id) => {
        let decoded : ContractApprovalDecision? = Some(
          @json.from_json(@json.parse(body)),
        ) catch {
          _ => None
        }
        guard decoded is Some(decision) && decision.reason.trim() != "" else {
          return api_error(
            400, "InvalidRequest", "a rejection reason is required", false,
          )
        }
        let decided = try
          store.decide_approval(
            approval_id,
            false,
            operator_id,
            Some(decision.reason),
            @async.now(),
          )
        catch {
          error => return contract_document_error(error)
        } noraise {
          value => value
        }
        self.operator_audit_as(
          operator_id,
          "contract.approval.rejected",
          decided.packet_id,
          "approval:\{approval_id}:action:\{decided.action}:reason:\{decision.reason}",
        )
        json_reply(200, decided.to_json())
      }
      _ => api_error(404, "NotFound", "route was not found", false)
    }
  }
  if path == "/v1/contract-documents/worker/pending" ||
    path == "/v1/contract-documents/worker/results" ||
    path == "/v1/contract-documents/worker/failures" {
    guard self.contract_document_worker_token != "" &&
      bearer_authorized(headers, self.contract_document_worker_token) else {
      return api_error(
        401, "Unauthenticated", "contract renderer identity is required", false,
      )
    }
    return match (verb, path) {
      (Get, "/v1/contract-documents/worker/pending") =>
        json_reply(200, Json(store.pending_generation_packets()))
      (Post, "/v1/contract-documents/worker/results") => {
        let decoded : ContractGenerationResult? = Some(
          @json.from_json(@json.parse(body)),
        ) catch {
          _ => None
        }
        guard decoded is Some(result) &&
          @contracts.valid_identifier(result.worker_receipt) else {
          return api_error(
            400, "InvalidRequest", "invalid contract generation result", false,
          )
        }
        guard store.packet(result.packet_id) is Some(packet) else {
          return api_error(
            404, "ContractPacketNotFound", "contract packet was not found", false,
          )
        }
        if @contractdoc.is_undertaking_template(packet.template_id) {
          guard self.offline_commerce_store is Some(commerce) &&
            result.docx_storage is Some(docx_storage) &&
            result.pdf_storage is Some(pdf_storage) else {
            return api_error(
              409, "ContractArchiveRequired", "verified stored DOCX and PDF evidence is required",
              false,
            )
          }
          for pair in [(result.docx, docx_storage), (result.pdf, pdf_storage)] {
            if pair.0.artifact_id != pair.1.artifact_id ||
              pair.0.sha256 != pair.1.sha256 ||
              pair.0.byte_count != pair.1.byte_count ||
              pair.0.media_type != pair.1.media_type ||
              pair.0.generated_unix_ms > pair.1.stored_unix_ms ||
              pair.1.stored_unix_ms > @async.now() {
              return api_error(
                409, "ContractArchiveMismatch", "stored artifact differs from rendered result",
                false,
              )
            }
          }
          // Validate the packet transition BEFORE publishing download authority.
          // An already completed exact callback can safely recover a lost reply.
          let replay = packet.state == Generated &&
            packet.revision == result.expected_revision + 1L &&
            packet.artifacts.contains(result.docx) &&
            packet.artifacts.contains(result.pdf)
          if !replay {
            ignore(
              packet.complete_generation(
                result.expected_revision,
                result.docx,
                result.pdf,
                @async.now(),
              ),
            ) catch {
              error => return contract_document_error(error)
            }
          }
          ignore(
            commerce.archive_contract_generation(
              tenant_ref=packet.tenant_ref,
              organization_id=packet.organization_id,
              subject_ref=packet.subject_ref,
              order_id=packet.order_ref,
              packet_id=packet.packet_id,
              packet_revision=result.expected_revision,
              template_id=packet.template_id,
              template_version=packet.template_version,
              locale=@contractdoc.manifest_for_template_id(packet.template_id).locale,
              now_unix_ms=@async.now(),
              docx=docx_storage,
              pdf=pdf_storage,
            ),
          ) catch {
            error => return offline_error_reply(error)
          }
          if replay {
            return json_reply(200, packet.to_json())
          }
        }
        let completed = try
          store.complete_generation(
            result.packet_id,
            result.expected_revision,
            result.docx,
            result.pdf,
            "contract-renderer",
            @async.now(),
          )
        catch {
          error => return contract_document_error(error)
        } noraise {
          value => value
        }
        json_reply(200, completed.to_json())
      }
      (Post, "/v1/contract-documents/worker/failures") => {
        let decoded : ContractGenerationFailure? = Some(
          @json.from_json(@json.parse(body)),
        ) catch {
          _ => None
        }
        guard decoded is Some(failure) &&
          @contracts.valid_identifier(failure.worker_receipt) else {
          return api_error(
            400, "InvalidRequest", "invalid contract generation failure", false,
          )
        }
        let failed = try
          store.fail_generation(
            failure.packet_id,
            failure.expected_revision,
            failure.reason,
            "contract-renderer",
            @async.now(),
          )
        catch {
          error => return contract_document_error(error)
        } noraise {
          value => value
        }
        json_reply(200, failed.to_json())
      }
      _ => api_error(404, "NotFound", "route was not found", false)
    }
  }
  guard self.portal_store is Some(portal) &&
    self.portal_subject(headers, allow_asserted_subject) is Some(subject_ref) else {
    return api_error(
      401, "Unauthenticated", "verified enterprise identity is required", false,
    )
  }
  let view = try portal_view_for_request(portal, subject_ref, headers) catch {
    error => return portal_error_reply(error)
  } noraise {
    value => value
  }
  let scoped_packets = store
    .packets_for_subject(subject_ref)
    .filter(packet => {
      packet.tenant_ref == view.membership.tenant_ref &&
      packet.organization_id == view.membership.organization_id
    })
  match (verb, path) {
    (Get, "/v1/contract-documents/manifest/catalog") =>
      json_reply(200, Json(contract_document_catalog()))
    (Get, "/v1/contract-documents/manifest") =>
      json_reply(200, manifest.to_json())
    (Get, "/v1/contract-documents/self") =>
      json_reply(200, Json(scoped_packets))
    (Get, "/v1/contract-documents/self/events") => {
      let packet_ids : Map[String, Unit] = Map([])
      for packet in scoped_packets {
        packet_ids[packet.packet_id] = ()
      }
      json_reply(
        200,
        Json(
          store.snapshot().events.filter(event => {
            packet_ids.contains(event.packet_id)
          }),
        ),
      )
    }
    (Get, "/v1/contract-documents/self/governance") => {
      let packet_ids : Map[String, Unit] = Map([])
      for packet in scoped_packets {
        packet_ids[packet.packet_id] = ()
      }
      let snapshot = store.snapshot()
      json_reply(200, {
        "approvals": Json(
          snapshot.approvals.filter(value => {
            packet_ids.contains(value.packet_id)
          }),
        ),
        "obligations": Json(
          snapshot.obligations.filter(value => {
            packet_ids.contains(value.packet_id)
          }),
        ),
        "amendments": Json(
          snapshot.amendments.filter(value => {
            packet_ids.contains(value.packet_id)
          }),
        ),
        "closure_proposals": Json(
          snapshot.closure_proposals.filter(value => {
            packet_ids.contains(value.packet_id)
          }),
        ),
        "numbers": Json(
          snapshot.numbers.filter(value => packet_ids.contains(value.packet_id)),
        ),
      })
    }
    (Post, _) if self_approval_id(path, ":nudge") is Some(approval_id) => {
      let packets = scoped_packets
      let packet_ids : Map[String, Unit] = Map([])
      for packet in packets {
        packet_ids[packet.packet_id] = ()
      }
      guard store.get_approval(approval_id) is Some(approval) &&
        packet_ids.contains(approval.packet_id) &&
        (approval.status == Pending || approval.status == Approved) else {
        return api_error(404, "NotFound", "approval was not found", false)
      }
      guard self.notification_store is Some(notifications) else {
        return api_error(
          503, "NotificationStoreUnavailable", "approval reminder delivery is unavailable",
          true,
        )
      }
      let now = @async.now()
      ignore(
        notifications.enqueue({
          version: @notifications.contract_version,
          notification_id: "contract-approval-nudge-\{approval.approval_id}-\{now / 3600000L}",
          deduplication_key: "contract-approval-nudge-\{approval.approval_id}-\{now / 3600000L}",
          source_receipt: "contract-document:approval:\{approval.approval_id}:customer-nudge",
          topic: CommercialAction,
          code: "ContractApprovalNudged",
          severity: Information,
          audience: PlatformOperators,
          title_key: "alerts.contract_approval_nudged.title",
          body_key: "alerts.contract_approval_nudged.body",
          parameters: {
            "approval_ref": approval.approval_id,
            "packet_ref": approval.packet_id,
          },
          created_unix_ms: now,
          expires_unix_ms: Some(now + 86400000L),
        }),
      )
      json_reply(202, {
        "approval_id": approval.approval_id,
        "status": "ReminderQueued",
      })
    }
    (Post, _) if contract_packet_id(path, ":undertaking-submit")
      is Some(packet_id) => {
      let request : UndertakingSubmission = @json.from_json(@json.parse(body)) catch {
        _ =>
          return api_error(
            400, "InvalidRequest", "signed undertaking artifact and date are required",
            false,
          )
      }
      guard scoped_packets
        .filter(packet => packet.packet_id == packet_id)
        .get(0)
        is Some(packet) &&
        @contractdoc.is_undertaking_template(packet.template_id) else {
        return api_error(
          404, "ContractPacketNotFound", "undertaking was not found", false,
        )
      }
      if !@portal.role_allows(view.membership.roles, LegalSigner) {
        return api_error(
          403, "Forbidden", "legal signer authority is required to submit an undertaking",
          false,
        )
      }
      let now = @async.now()
      guard packet.state == Generated &&
        packet.revision == request.expected_revision &&
        packet.value("undertaking.signed_date") == Some(request.signed_on) &&
        @contractdoc.days_until(request.signed_on, now).map_or(false, days => {
          days <= 0L
        }) &&
        self.offline_commerce_store is Some(commerce) else {
        return api_error(
          409, "UndertakingSubmissionRejected", "a current generated and signed undertaking is required",
          false,
        )
      }
      let snapshot = commerce.snapshot()
      guard snapshot.artifacts
        .filter(artifact => artifact.artifact_id == request.evidence_artifact_id)
        .get(0)
        is Some(artifact) &&
        undertaking_evidence_valid(
          snapshot,
          packet,
          artifact.sha256,
          false,
          now,
        ) else {
        return api_error(
          409, "UndertakingEvidenceRequired", "upload a scanned signed undertaking for this current document and order",
          false,
        )
      }
      let approval_id = "undertaking-\{packet.packet_id}-\{packet.revision}"
      if store.get_approval(approval_id) is Some(existing) {
        if existing.payload.evidence_sha256 == Some(artifact.sha256) &&
          existing.payload.signed_on == Some(request.signed_on) &&
          existing.status == Pending {
          return json_reply(202, existing.to_json())
        }
        return api_error(
          409, "UndertakingSubmissionConflict", "revise before submitting another decision",
          false,
        )
      }
      if store.snapshot().approvals.any(approval => {
          approval.packet_id == packet_id &&
          approval.action == "undertaking:execute" &&
          approval.payload.evidence_sha256 == Some(artifact.sha256)
        }) {
        return api_error(
          409, "UndertakingSignatureReused", "a revised document requires newly signed evidence",
          false,
        )
      }
      let approval : @contractdoc.ContractApproval = {
        approval_id,
        packet_id,
        action: "undertaking:execute",
        expected_revision: packet.revision,
        payload: {
          evidence_sha256: Some(artifact.sha256),
          signed_on: Some(request.signed_on),
          kind: None,
          reason: None,
          amount_minor_units: match packet.value("lease.total_rent") {
            Some(value) => @contractdoc.parse_cny_minor_units(value)
            None => None
          },
          packet_values_sha256: packet.values_sha256,
        },
        initiator: subject_ref,
        created_unix_ms: now,
        status: Pending,
        decided_by: None,
        decided_unix_ms: None,
        decision_reason: None,
      }
      let created = try store.create_approval(approval) catch {
        error => return contract_document_error(error)
      } noraise {
        value => value
      }
      self.notify_contract_approval_requested(created, now)
      json_reply(202, created.to_json())
    }
    (Post, _) if self_approval_id(path, ":withdraw") is Some(approval_id) => {
      let request : ContractApprovalDecision = @json.from_json(
        @json.parse(body),
      ) catch {
        _ =>
          return api_error(
            400, "InvalidRequest", "withdrawal reason is required", false,
          )
      }
      guard request.reason.trim() != "" &&
        request.reason.length() <= 512 &&
        store.get_approval(approval_id) is Some(approval) &&
        approval.action == "undertaking:execute" &&
        approval.initiator == subject_ref &&
        scoped_packets.any(packet => packet.packet_id == approval.packet_id) else {
        return api_error(
          404, "NotFound", "undertaking submission was not found", false,
        )
      }
      let withdrawn = try
        store.decide_approval(
          approval_id,
          false,
          subject_ref,
          Some(request.reason),
          @async.now(),
        )
      catch {
        error => return contract_document_error(error)
      } noraise {
        value => value
      }
      json_reply(200, withdrawn.to_json())
    }
    (Post, _) if contract_packet_id(path, ":revise") is Some(packet_id) => {
      let request : ContractRevisionAction = @json.from_json(@json.parse(body)) catch {
        _ =>
          return api_error(
            400, "InvalidRequest", "expected revision is required", false,
          )
      }
      guard scoped_packets.any(packet => packet.packet_id == packet_id) else {
        return api_error(
          404, "ContractPacketNotFound", "undertaking was not found", false,
        )
      }
      let revised = try
        store.revise_undertaking(
          packet_id,
          request.expected_revision,
          subject_ref,
          @async.now(),
        )
      catch {
        error => return contract_document_error(error)
      } noraise {
        value => value
      }
      json_reply(200, revised.to_json())
    }
    (Post, "/v1/contract-documents/self") => {
      let decoded : ContractPacketIntent? = Some(
        @json.from_json(@json.parse(body)),
      ) catch {
        _ => None
      }
      guard decoded is Some(intent) else {
        return api_error(
          400, "InvalidRequest", "invalid contract packet intent", false,
        )
      }
      if intent.template_id is Some(template_id) {
        manifest = @contractdoc.manifest_for_template_id(template_id)
        if manifest.template_id != template_id {
          return api_error(
            400, "InvalidContractTemplate", "unknown contract template", false,
          )
        }
      }
      let now = @async.now()
      if @contractdoc.is_undertaking_template(manifest.template_id) {
        guard intent.active_forms == [MasterLease] &&
          intent.preceding_packet_ref is None &&
          self.offline_commerce_store is Some(commerce) &&
          commerce.snapshot().orders.any(order => {
            order.order_id == intent.order_ref &&
            order.tenant_ref == view.membership.tenant_ref &&
            order.organization_id == view.membership.organization_id &&
            order.purchaser_subject_ref == subject_ref &&
            undertaking_order_live(order, now) &&
            undertaking_quote_matches_template(order, manifest) &&
            @offline.undertaking_quote_term(order) is Some(_)
          }) else {
          return api_error(
            409, "UndertakingOrderRequired", "a live own order with an eligible fixed-tariff quote matching this template edition is required",
            false,
          )
        }
        if scoped_packets
          .filter(packet => packet.packet_id == intent.packet_id)
          .get(0)
          is Some(existing) &&
          existing.idempotency_key == intent.idempotency_key &&
          existing.template_id == manifest.template_id &&
          existing.order_ref == intent.order_ref &&
          existing.active_forms == intent.active_forms {
          return json_reply(200, existing.to_json())
        }
      }
      let packet = try
        @contractdoc.new_packet(
          manifest,
          intent.packet_id,
          intent.idempotency_key,
          view.membership.tenant_ref,
          view.membership.organization_id,
          subject_ref,
          intent.order_ref,
          intent.preceding_packet_ref,
          intent.active_forms,
          now,
        )
      catch {
        error => return contract_document_error(error)
      } noraise {
        value => value
      }
      let persisted = try store.create_packet(packet, subject_ref) catch {
        error => return contract_document_error(error)
      } noraise {
        value => value
      }
      let synchronized = try
        synchronize_linked_contract_values(store, manifest, persisted)
      catch {
        error => return contract_document_error(error)
      } noraise {
        value => value
      }
      json_reply(201, synchronized.to_json())
    }
    (Post, _) if contract_packet_id(path, ":renew") is Some(source_packet_id) => {
      let decoded : ContractRenewalIntent? = Some(
        @json.from_json(@json.parse(body)),
      ) catch {
        _ => None
      }
      guard decoded is Some(intent) &&
        @contracts.valid_identifier(intent.packet_id) &&
        @contracts.valid_identifier(intent.idempotency_key) &&
        store.packet(source_packet_id) is Some(source) &&
        source.subject_ref == subject_ref &&
        source.tenant_ref == view.membership.tenant_ref &&
        source.organization_id == view.membership.organization_id else {
        return api_error(
          404, "ContractPacketNotFound", "contract packet was not found", false,
        )
      }
      let renewed = try
        store.renew_packet(
          source_packet_id,
          intent.packet_id,
          intent.idempotency_key,
          subject_ref,
          @async.now(),
        )
      catch {
        error => return contract_document_error(error)
      } noraise {
        value => value
      }
      json_reply(201, renewed.to_json())
    }
    (Put, _) if contract_packet_id(path, ":information") is Some(packet_id) => {
      let decoded : ContractInformationUpdate? = Some(
        @json.from_json(@json.parse(body)),
      ) catch {
        _ => None
      }
      guard decoded is Some(request) &&
        store.packet(packet_id) is Some(packet) &&
        packet.subject_ref == subject_ref &&
        packet.tenant_ref == view.membership.tenant_ref &&
        packet.organization_id == view.membership.organization_id else {
        return api_error(
          404, "ContractPacketNotFound", "contract packet was not found", false,
        )
      }
      let updated = try
        store.update_information(
          manifest,
          packet_id,
          request.expected_revision,
          request.changes,
          CustomerMessenger,
          subject_ref,
          "enterprise-portal",
          @async.now(),
        )
      catch {
        error => return contract_document_error(error)
      } noraise {
        value => value
      }
      json_reply(200, updated.to_json())
    }
    (Post, _) if contract_packet_id(path, ":preview") is Some(packet_id) => {
      let decoded : ContractPreviewIntent? = Some(
        @json.from_json(@json.parse(body)),
      ) catch {
        _ => None
      }
      guard decoded is Some(request) &&
        store.packet(packet_id) is Some(packet) &&
        packet.subject_ref == subject_ref &&
        packet.tenant_ref == view.membership.tenant_ref &&
        packet.organization_id == view.membership.organization_id else {
        return api_error(
          404, "ContractPacketNotFound", "contract packet was not found", false,
        )
      }
      moonleaf_contract_preview(manifest, packet, CustomerMessenger, request)
    }
    (Post, _) if contract_packet_id(path, ":confirm") is Some(packet_id) => {
      let decoded : ContractRevisionAction? = Some(
        @json.from_json(@json.parse(body)),
      ) catch {
        _ => None
      }
      guard decoded is Some(request) &&
        store.packet(packet_id) is Some(packet) &&
        packet.subject_ref == subject_ref &&
        packet.tenant_ref == view.membership.tenant_ref &&
        packet.organization_id == view.membership.organization_id else {
        return api_error(
          404, "ContractPacketNotFound", "contract packet was not found", false,
        )
      }
      let digest = "sha256:\{@crypto.bytes_to_hex_string(@crypto.sha256(@utf8.encode(packet.canonical_values_material())))}"
      let updated = try
        store.confirm_information(
          manifest,
          packet_id,
          request.expected_revision,
          digest,
          subject_ref,
          @async.now(),
        )
      catch {
        error => return contract_document_error(error)
      } noraise {
        value => value
      }
      json_reply(200, updated.to_json())
    }
    (Post, _) if contract_packet_id(path, ":generate") is Some(packet_id) => {
      let decoded : ContractRevisionAction? = Some(
        @json.from_json(@json.parse(body)),
      ) catch {
        _ => None
      }
      guard decoded is Some(request) &&
        request.expected_values_sha256 is Some(digest) &&
        store.packet(packet_id) is Some(packet) &&
        packet.subject_ref == subject_ref &&
        packet.tenant_ref == view.membership.tenant_ref &&
        packet.organization_id == view.membership.organization_id else {
        return api_error(
          404, "ContractPacketNotFound", "contract packet was not found", false,
        )
      }
      let bridge = self.offline_template_approvals is Some(_) ||
        self.offline_commerce_store is Some(_)
      if bridge &&
        self.offline_contract_generation_gate(packet, @async.now())
        is Some(denied) {
        return denied
      }
      // A previous cross-store enqueue may have lost its response. Recover the
      // exact confirmed revision without issuing a second generation revision.
      if bridge &&
        packet.state == GenerationRequested &&
        packet.revision == request.expected_revision + 1L &&
        packet.values_sha256 == Some(digest) {
        self.enqueue_offline_contract_packet(packet) catch {
          _ =>
            return api_error(
              503, "ContractGenerationEnqueuePending", "generation was retained and will resume automatically",
              true,
            )
        }
        return json_reply(202, packet.to_json())
      }
      let updated = try
        store.request_generation(
          packet_id,
          request.expected_revision,
          digest,
          subject_ref,
          @async.now(),
        )
      catch {
        error => return contract_document_error(error)
      } noraise {
        value => value
      }
      if bridge {
        self.enqueue_offline_contract_packet(updated) catch {
          _ =>
            return api_error(
              503, "ContractGenerationEnqueuePending", "generation was retained and will resume automatically",
              true,
            )
        }
      }
      json_reply(202, updated.to_json())
    }
    _ => api_error(404, "NotFound", "route was not found", false)
  }
}
