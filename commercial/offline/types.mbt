///|
pub let contract_version : String = "lunanexa.offline-commerce.v1"

///|
pub let snapshot_schema_version : String = "lunanexa.offline-commerce.snapshot.v6"

///|
#derive(Debug, Eq)
pub(all) suberror OfflineCommerceError {
  InvalidInput(String)
  NotFound(String)
  AlreadyExists(String)
  IdempotencyConflict(String)
  TenantMismatch
  Unauthorized
  StaleGeneration
  InvalidTransition(String)
  SeparationOfDuties
  EvidenceMissing(Array[OfflineEvidenceKind])
  ArtifactUnavailable(String)
}

///|
pub extend OfflineCommerceError with Debug::{to_repr}

///|
pub extend OfflineCommerceError with Eq::{not_equal, equal}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum OfflineOrderState {
  Draft
  Quoted
  PendingInternalApproval
  PendingOfflineExecution
  PendingEvidenceUpload
  UnderReconciliation
  FulfillmentPending
  Fulfilled
  ReversalPending
  ReversalManualIntervention
  Revoked
  NeedsCorrection
  Rejected
  Cancelled
  Expired
}

///|
pub extend OfflineOrderState with Debug::{to_repr}

///|
pub extend OfflineOrderState with Eq::{not_equal, equal}

///|
pub extend OfflineOrderState with ToJson::{to_json}

///|
pub extend OfflineOrderState with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum OfflineCommerceReadinessStatus {
  OfflineCommerceAdaptersPending
  OfflineCommerceReady
}

///|
pub extend OfflineCommerceReadinessStatus with Debug::{to_repr}

///|
pub extend OfflineCommerceReadinessStatus with Eq::{not_equal, equal}

///|
pub extend OfflineCommerceReadinessStatus with ToJson::{to_json}

///|
pub extend OfflineCommerceReadinessStatus with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum OfflineCommerceCapability {
  ApprovedLegalTemplates
  ObjectStorage
  MalwareScanner
  OoxmlWorker
  PdfRenderer
  SpreadsheetFormulaEngine
  CjkFonts
  MachineCallbackIdentity
  EntitlementAuthority
  FinanceLegalPolicy
}

///|
pub extend OfflineCommerceCapability with Debug::{to_repr}

///|
pub extend OfflineCommerceCapability with Eq::{not_equal, equal}

///|
pub extend OfflineCommerceCapability with ToJson::{to_json}

///|
pub extend OfflineCommerceCapability with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct OfflineCommerceCapabilityEvidence {
  capability : OfflineCommerceCapability
  configured : Bool
  verified : Bool
  evidence_ref : String?
}

///|
pub extend OfflineCommerceCapabilityEvidence with Debug::{to_repr}

///|
pub extend OfflineCommerceCapabilityEvidence with Eq::{not_equal, equal}

///|
pub extend OfflineCommerceCapabilityEvidence with ToJson::{to_json}

///|
pub extend OfflineCommerceCapabilityEvidence with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct OfflineCommerceReadiness {
  status : OfflineCommerceReadinessStatus
  capabilities : Array[OfflineCommerceCapabilityEvidence]
  blocker_codes : Array[String]
  evaluated_unix_ms : Int64
}

///|
pub extend OfflineCommerceReadiness with Debug::{to_repr}

///|
pub extend OfflineCommerceReadiness with Eq::{not_equal, equal}

///|
pub extend OfflineCommerceReadiness with ToJson::{to_json}

///|
pub extend OfflineCommerceReadiness with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum EntitlementKind {
  CapacityCommitment
  WorkspaceLease
  ExclusiveMachineLease
}

///|
pub extend EntitlementKind with Debug::{to_repr}

///|
pub extend EntitlementKind with Eq::{not_equal, equal}

///|
pub extend EntitlementKind with ToJson::{to_json}

///|
pub extend EntitlementKind with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum EntitlementActivationState {
  EntitlementActivationRequested
  EntitlementActivationConfirmed
  EntitlementActivationRejected
}

///|
pub extend EntitlementActivationState with Debug::{to_repr}

///|
pub extend EntitlementActivationState with Eq::{not_equal, equal}

///|
pub extend EntitlementActivationState with ToJson::{to_json}

///|
pub extend EntitlementActivationState with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct EntitlementActivation {
  activation_id : String
  idempotency_key : String
  order_id : String
  organization_id : String
  purchaser_subject_ref : String
  kind : EntitlementKind
  authority_target_ref : String
  expected_order_generation : Int64
  state : EntitlementActivationState
  entitlement_ref : String?
  authority_receipt : String?
  reason_code : String?
  requested_by : String
  requested_unix_ms : Int64
  completed_unix_ms : Int64?
}

///|
pub extend EntitlementActivation with Debug::{to_repr}

///|
pub extend EntitlementActivation with Eq::{not_equal, equal}

///|
pub extend EntitlementActivation with ToJson::{to_json}

///|
pub extend EntitlementActivation with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum CommercialReversalReason {
  CustomerCancellation
  ContractExpired
  PaymentRefunded
  PaymentVoided
  InvoiceVoided
  PolicyRevoked
}

///|
pub extend CommercialReversalReason with Debug::{to_repr}

///|
pub extend CommercialReversalReason with Eq::{not_equal, equal}

///|
pub extend CommercialReversalReason with ToJson::{to_json}

///|
pub extend CommercialReversalReason with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum CommercialReversalState {
  ReversalRequested
  ReversalConfirmed
  ReversalFailed
}

///|
pub extend CommercialReversalState with Debug::{to_repr}

///|
pub extend CommercialReversalState with Eq::{not_equal, equal}

///|
pub extend CommercialReversalState with ToJson::{to_json}

///|
pub extend CommercialReversalState with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct CommercialReversal {
  reversal_id : String
  idempotency_key : String
  order_id : String
  organization_id : String
  entitlement_ref : String
  reason : CommercialReversalReason
  expected_order_generation : Int64
  state : CommercialReversalState
  authority_receipt : String?
  reason_code : String?
  requested_by : String
  requested_unix_ms : Int64
  completed_unix_ms : Int64?
}

///|
pub extend CommercialReversal with Debug::{to_repr}

///|
pub extend CommercialReversal with Eq::{not_equal, equal}

///|
pub extend CommercialReversal with ToJson::{to_json}

///|
pub extend CommercialReversal with FromJson::{from_json}

///|
/// Operator decision after an authenticated entitlement authority failure.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum ReversalRecoveryDecision {
  RetryReversal
  ConfirmRevoked
  ConfirmStillActive
}

///|
pub extend ReversalRecoveryDecision with Debug::{to_repr}

///|
pub extend ReversalRecoveryDecision with Eq::{not_equal, equal}

///|
pub extend ReversalRecoveryDecision with ToJson::{to_json}

///|
pub extend ReversalRecoveryDecision with FromJson::{from_json}

///|
/// Durable, generation-fenced evidence for resolving manual intervention.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct ReversalRecovery {
  recovery_id : String
  idempotency_key : String
  order_id : String
  organization_id : String
  failed_reversal_id : String
  expected_order_generation : Int64
  decision : ReversalRecoveryDecision
  replacement_reversal_id : String?
  authority_receipt : String
  reason_code : String
  recovered_by : String
  recovered_unix_ms : Int64
}

///|
pub extend ReversalRecovery with Debug::{to_repr}

///|
pub extend ReversalRecovery with Eq::{not_equal, equal}

///|
pub extend ReversalRecovery with ToJson::{to_json}

///|
pub extend ReversalRecovery with FromJson::{from_json}

///| Provider-neutral, browser-safe byte-transfer authority. The token is

///| opaque and one-time; object-store routing and provider credentials remain

///|
/// behind the deployment adapter.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum OfflineTransferDirection {
  UploadTransfer
  DownloadTransfer
}

///|
pub extend OfflineTransferDirection with Debug::{to_repr}

///|
pub extend OfflineTransferDirection with Eq::{not_equal, equal}

///|
pub extend OfflineTransferDirection with ToJson::{to_json}

///|
pub extend OfflineTransferDirection with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum OfflineTransferState {
  TransferIssued
  TransferConsumed
  TransferExpired
}

///|
pub extend OfflineTransferState with Debug::{to_repr}

///|
pub extend OfflineTransferState with Eq::{not_equal, equal}

///|
pub extend OfflineTransferState with ToJson::{to_json}

///|
pub extend OfflineTransferState with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct OfflineTransferSession {
  session_id : String
  idempotency_key : String
  session_token_sha256 : String
  organization_id : String
  subject_ref : String
  order_id : String
  artifact_id : String
  direction : OfflineTransferDirection
  media_types : Array[String]
  maximum_byte_count : Int64
  expected_sha256 : String?
  state : OfflineTransferState
  issued_unix_ms : Int64
  expires_unix_ms : Int64
  consumed_unix_ms : Int64?
}

///|
pub extend OfflineTransferSession with Debug::{to_repr}

///|
pub extend OfflineTransferSession with Eq::{not_equal, equal}

///|
pub extend OfflineTransferSession with ToJson::{to_json}

///|
pub extend OfflineTransferSession with FromJson::{from_json}

///| Only this projection may cross into a browser. It exposes a same-origin

///|
/// route and raw one-time token, never the object-store key.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct OfflineTransferGrant {
  session_id : String
  transfer_path : String
  session_token : String
  direction : OfflineTransferDirection
  media_types : Array[String]
  maximum_byte_count : Int64
  expected_sha256 : String?
  expires_unix_ms : Int64
}

///|
pub extend OfflineTransferGrant with Debug::{to_repr}

///|
pub extend OfflineTransferGrant with Eq::{not_equal, equal}

///|
pub extend OfflineTransferGrant with ToJson::{to_json}

///|
pub extend OfflineTransferGrant with FromJson::{from_json}

///| Provider-neutral, byte-bound completion evidence. The raw one-time token

///|
/// is deliberately absent.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct OfflineTransferEvidence {
  session_id : String
  media_type : String
  byte_count : Int64
  sha256 : String
  provider_receipt : String
  completed_unix_ms : Int64
}

///|
pub extend OfflineTransferEvidence with Debug::{to_repr}

///|
pub extend OfflineTransferEvidence with Eq::{not_equal, equal}

///|
pub extend OfflineTransferEvidence with ToJson::{to_json}

///|
pub extend OfflineTransferEvidence with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum InvoiceTiming {
  InvoiceBeforeFulfillment
  InvoiceAfterFulfillment
  InvoiceNotRequired
}

///|
pub extend InvoiceTiming with Debug::{to_repr}

///|
pub extend InvoiceTiming with Eq::{not_equal, equal}

///|
pub extend InvoiceTiming with ToJson::{to_json}

///|
pub extend InvoiceTiming with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct FulfillmentPolicy {
  require_executed_agreement : Bool
  require_payment : Bool
  invoice_timing : InvoiceTiming
  require_identity_verification : Bool
  require_internal_approval : Bool
}

///|
pub extend FulfillmentPolicy with Debug::{to_repr}

///|
pub extend FulfillmentPolicy with Eq::{not_equal, equal}

///|
pub extend FulfillmentPolicy with ToJson::{to_json}

///|
pub extend FulfillmentPolicy with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct QuoteLine {
  line_id : String
  description : String
  quantity : Int64
  unit : String
  unit_price : @commercial.FixedMoney
  line_total : @commercial.FixedMoney
}

///|
pub extend QuoteLine with Debug::{to_repr}

///|
pub extend QuoteLine with Eq::{not_equal, equal}

///|
pub extend QuoteLine with ToJson::{to_json}

///|
pub extend QuoteLine with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct ImmutableQuote {
  quote_id : String
  version : String
  service_code : String
  sla_code : String
  currency : String
  lines : Array[QuoteLine]
  subtotal : @commercial.FixedMoney
  tax : @commercial.FixedMoney
  total : @commercial.FixedMoney
  valid_until_unix_ms : Int64
  terms_digest : String
  created_unix_ms : Int64
}

///|
pub extend ImmutableQuote with Debug::{to_repr}

///|
pub extend ImmutableQuote with Eq::{not_equal, equal}

///|
pub extend ImmutableQuote with ToJson::{to_json}

///|
pub extend ImmutableQuote with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum DocumentTemplateKind {
  ContractTemplate
  QuoteScheduleTemplate
}

///|
pub extend DocumentTemplateKind with Debug::{to_repr}

///|
pub extend DocumentTemplateKind with Eq::{not_equal, equal}

///|
pub extend DocumentTemplateKind with ToJson::{to_json}

///|
pub extend DocumentTemplateKind with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct DocumentTemplate {
  template_id : String
  version : String
  kind : DocumentTemplateKind
  locale : String
  media_type : String
  object_ref : String
  sha256 : String
  byte_count : Int64
  active_content_allowed : Bool
  created_unix_ms : Int64
  superseded_unix_ms : Int64?
}

///|
pub extend DocumentTemplate with Debug::{to_repr}

///|
pub extend DocumentTemplate with Eq::{not_equal, equal}

///|
pub extend DocumentTemplate with ToJson::{to_json}

///|
pub extend DocumentTemplate with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum DocumentArtifactKind {
  EditableContractDocx
  QuoteScheduleXlsx
  PrintReadyContractPdf
  ExecutedContractScan
  PaymentReceipt
  IssuedInvoice
  InternalApprovalEvidence
  IdentityVerificationEvidence
}

///|
pub extend DocumentArtifactKind with Debug::{to_repr}

///|
pub extend DocumentArtifactKind with Eq::{not_equal, equal}

///|
pub extend DocumentArtifactKind with ToJson::{to_json}

///|
pub extend DocumentArtifactKind with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum ArtifactGenerationState {
  GenerationRequested
  ArtifactGenerated
  GenerationFailed
  UserUploaded
}

///|
pub extend ArtifactGenerationState with Debug::{to_repr}

///|
pub extend ArtifactGenerationState with Eq::{not_equal, equal}

///|
pub extend ArtifactGenerationState with ToJson::{to_json}

///|
pub extend ArtifactGenerationState with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum ArtifactScanState {
  AwaitingScan
  ScanPassed
  ScanRejected
}

///|
pub extend ArtifactScanState with Debug::{to_repr}

///|
pub extend ArtifactScanState with Eq::{not_equal, equal}

///|
pub extend ArtifactScanState with ToJson::{to_json}

///|
pub extend ArtifactScanState with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum ArtifactReviewState {
  ReviewNotRequired
  AwaitingReview
  ReviewAccepted
  ReviewRejected
}

///|
pub extend ArtifactReviewState with Debug::{to_repr}

///|
pub extend ArtifactReviewState with Eq::{not_equal, equal}

///|
pub extend ArtifactReviewState with ToJson::{to_json}

///|
pub extend ArtifactReviewState with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct DocumentArtifact {
  artifact_id : String
  order_id : String
  organization_id : String
  kind : DocumentArtifactKind
  revision : Int32
  template_id : String?
  template_version : String?
  locale : String
  media_type : String
  byte_count : Int64
  sha256 : String
  object_ref : String
  generation_state : ArtifactGenerationState
  scan_state : ArtifactScanState
  review_state : ArtifactReviewState
  submitted_by : String
  creator_receipt : String
  created_unix_ms : Int64
}

///|
pub extend DocumentArtifact with Debug::{to_repr}

///|
pub extend DocumentArtifact with Eq::{not_equal, equal}

///|
pub extend DocumentArtifact with ToJson::{to_json}

///|
pub extend DocumentArtifact with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct ArtifactGenerationRequest {
  request_id : String
  order_id : String
  organization_id : String
  artifact_id : String
  kind : DocumentArtifactKind
  template_id : String
  template_version : String
  locale : String
  expected_object_ref : String
  input_snapshot_sha256 : String
  requested_by : String
  requested_unix_ms : Int64
}

///|
pub extend ArtifactGenerationRequest with Debug::{to_repr}

///|
pub extend ArtifactGenerationRequest with Eq::{not_equal, equal}

///|
pub extend ArtifactGenerationRequest with ToJson::{to_json}

///|
pub extend ArtifactGenerationRequest with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum OfflineWorkerKind {
  ArtifactDispatcher
  EntitlementDispatcher
}

///|
pub extend OfflineWorkerKind with Debug::{to_repr}

///|
pub extend OfflineWorkerKind with Eq::{not_equal, equal}

///|
pub extend OfflineWorkerKind with ToJson::{to_json}

///|
pub extend OfflineWorkerKind with FromJson::{from_json}

///| A durable, retry-bounded claim. Re-polling before `retry_after_unix_ms`

///|
/// never creates a second attempt, and a terminal callback completes it.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct OfflineWorkClaim {
  work_id : String
  worker_kind : OfflineWorkerKind
  expected_order_generation : Int64
  attempt : Int32
  claimed_unix_ms : Int64
  retry_after_unix_ms : Int64
  completed_unix_ms : Int64?
}

///|
pub extend OfflineWorkClaim with Debug::{to_repr}

///|
pub extend OfflineWorkClaim with Eq::{not_equal, equal}

///|
pub extend OfflineWorkClaim with ToJson::{to_json}

///|
pub extend OfflineWorkClaim with FromJson::{from_json}

///| Durable worker evidence used by production readiness. Configuration flags

///|
/// cannot synthesize any of these timestamps.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct OfflineWorkerHealth {
  artifact_dispatcher_heartbeat_unix_ms : Int64?
  artifact_dispatcher_success_unix_ms : Int64?
  entitlement_dispatcher_heartbeat_unix_ms : Int64?
  entitlement_dispatcher_success_unix_ms : Int64?
  reconciler_attempt_unix_ms : Int64?
  reconciler_success_unix_ms : Int64?
  reconciler_failure_code : String?
}

///|
pub extend OfflineWorkerHealth with Debug::{to_repr}

///|
pub extend OfflineWorkerHealth with Eq::{not_equal, equal}

///|
pub extend OfflineWorkerHealth with ToJson::{to_json}

///|
pub extend OfflineWorkerHealth with FromJson::{from_json}

///|
pub fn empty_offline_worker_health() -> OfflineWorkerHealth {
  {
    artifact_dispatcher_heartbeat_unix_ms: None,
    artifact_dispatcher_success_unix_ms: None,
    entitlement_dispatcher_heartbeat_unix_ms: None,
    entitlement_dispatcher_success_unix_ms: None,
    reconciler_attempt_unix_ms: None,
    reconciler_success_unix_ms: None,
    reconciler_failure_code: None,
  }
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct OfflineAuthorityWorkBatch {
  activations : Array[EntitlementActivation]
  reversals : Array[CommercialReversal]
  claims : Array[OfflineWorkClaim]
  heartbeat_unix_ms : Int64
}

///|
pub extend OfflineAuthorityWorkBatch with Debug::{to_repr}

///|
pub extend OfflineAuthorityWorkBatch with Eq::{not_equal, equal}

///|
pub extend OfflineAuthorityWorkBatch with ToJson::{to_json}

///|
pub extend OfflineAuthorityWorkBatch with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct ArtifactGenerationResult {
  /// Actual independently rasterized page count; absent legacy results cannot
  /// complete the contract-document bridge.
  page_count : Int32?
  request_id : String
  artifact_id : String
  expected_object_ref : String
  media_type : String
  byte_count : Int64
  sha256 : String
  worker_receipt : String
  verified : Bool
  active_content_detected : Bool
  moonleaf_verified : Bool
  render_verified : Bool
  formula_error_count : Int32
  visual_evidence_sha256 : String
  completed_unix_ms : Int64
}

///|
pub extend ArtifactGenerationResult with Debug::{to_repr}

///|
pub extend ArtifactGenerationResult with Eq::{not_equal, equal}

///|
pub extend ArtifactGenerationResult with ToJson::{to_json}

///|
pub extend ArtifactGenerationResult with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum UploadGrantState {
  UploadGranted
  UploadCompleted
  UploadExpired
  UploadRejected
}

///|
pub extend UploadGrantState with Debug::{to_repr}

///|
pub extend UploadGrantState with Eq::{not_equal, equal}

///|
pub extend UploadGrantState with ToJson::{to_json}

///|
pub extend UploadGrantState with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct EvidenceUploadGrant {
  grant_id : String
  idempotency_key : String
  order_id : String
  organization_id : String
  subject_ref : String
  artifact_id : String
  kind : DocumentArtifactKind
  revision : Int32
  expected_object_ref : String
  allowed_media_types : Array[String]
  maximum_byte_count : Int64
  expires_unix_ms : Int64
  state : UploadGrantState
  created_unix_ms : Int64
}

///|
pub extend EvidenceUploadGrant with Debug::{to_repr}

///|
pub extend EvidenceUploadGrant with Eq::{not_equal, equal}

///|
pub extend EvidenceUploadGrant with ToJson::{to_json}

///|
pub extend EvidenceUploadGrant with FromJson::{from_json}

///| Browser-safe projection. Object-store routing, caller identity, and

///|
/// idempotency authority remain management-plane details.
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct OfflineUploadGrantView {
  grant_id : String
  order_id : String
  artifact_id : String
  kind : DocumentArtifactKind
  revision : Int32
  allowed_media_types : Array[String]
  maximum_byte_count : Int64
  expires_unix_ms : Int64
  state : UploadGrantState
  created_unix_ms : Int64
}

///|
pub extend OfflineUploadGrantView with Debug::{to_repr}

///|
pub extend OfflineUploadGrantView with Eq::{not_equal, equal}

///|
pub extend OfflineUploadGrantView with ToJson::{to_json}

///|
pub extend OfflineUploadGrantView with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct EvidenceUploadCallback {
  callback_id : String
  grant_id : String
  expected_object_ref : String
  media_type : String
  byte_count : Int64
  sha256 : String
  scan_passed : Bool
  active_content_detected : Bool
  scanner_receipt : String
  verified : Bool
  completed_unix_ms : Int64
}

///|
pub extend EvidenceUploadCallback with Debug::{to_repr}

///|
pub extend EvidenceUploadCallback with Eq::{not_equal, equal}

///|
pub extend EvidenceUploadCallback with ToJson::{to_json}

///|
pub extend EvidenceUploadCallback with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum OfflineEvidenceKind {
  ExecutedAgreementEvidence
  PaymentEvidence
  InvoiceEvidence
  InternalApproval
  IdentityVerification
}

///|
pub extend OfflineEvidenceKind with Debug::{to_repr}

///|
pub extend OfflineEvidenceKind with Eq::{not_equal, equal}

///|
pub extend OfflineEvidenceKind with ToJson::{to_json}

///|
pub extend OfflineEvidenceKind with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct EvidenceReview {
  review_id : String
  order_id : String
  artifact_id : String
  expected_artifact_sha256 : String
  reviewer_ref : String
  accepted : Bool
  reason_code : String
  audit_receipt : String
  reviewed_unix_ms : Int64
}

///|
pub extend EvidenceReview with Debug::{to_repr}

///|
pub extend EvidenceReview with Eq::{not_equal, equal}

///|
pub extend EvidenceReview with ToJson::{to_json}

///|
pub extend EvidenceReview with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct CommercialOrder {
  order_id : String
  idempotency_key : String
  tenant_ref : String
  organization_id : String
  project_id : String
  purchaser_subject_ref : String
  selected_service_code : String
  selected_sla_code : String
  policy : FulfillmentPolicy
  quote : ImmutableQuote?
  agreement_ref : String?
  artifact_ids : Array[String]
  entitlement_ref : String?
  /// The tier the customer asked for, or None for a negotiated quote. It is
  /// carried on the order so both sides read the same selection: the portal
  /// records it, the operator's tariff picker defaults to it, and the quote the
  /// operator freezes is what actually prices the order.
  requested_undertaking_term : String?
  technical_acceptance_waiver : TechnicalAcceptanceWaiver?
  state : OfflineOrderState
  generation : Int64
  created_unix_ms : Int64
  updated_unix_ms : Int64
  expires_unix_ms : Int64
}

///|
pub extend CommercialOrder with Debug::{to_repr}

///|
pub extend CommercialOrder with Eq::{not_equal, equal}

///|
pub extend CommercialOrder with ToJson::{to_json}

///|
pub extend CommercialOrder with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct OfflineCommerceSnapshot {
  schema_version : String
  templates : Array[DocumentTemplate]
  orders : Array[CommercialOrder]
  artifacts : Array[DocumentArtifact]
  generation_requests : Array[ArtifactGenerationRequest]
  generation_plans : Map[String, String]
  upload_grants : Array[EvidenceUploadGrant]
  upload_callbacks : Array[EvidenceUploadCallback]
  reviews : Array[EvidenceReview]
  entitlement_activations : Array[EntitlementActivation]
  reversals : Array[CommercialReversal]
  reversal_recoveries : Array[ReversalRecovery]
  transfer_sessions : Array[OfflineTransferSession]
  transfer_evidence : Array[OfflineTransferEvidence]
  work_claims : Array[OfflineWorkClaim]
  worker_health : OfflineWorkerHealth
}

///|
pub extend OfflineCommerceSnapshot with Debug::{to_repr}

///|
pub extend OfflineCommerceSnapshot with Eq::{not_equal, equal}

///|
pub extend OfflineCommerceSnapshot with ToJson::{to_json}

///|
pub extend OfflineCommerceSnapshot with FromJson::{from_json}
