///|
#derive(Debug, Eq)
pub(all) enum ApiMethod {
  Get
  Post
  Put
  Delete
}

///|
pub extend ApiMethod with Debug::{to_repr}

///|
pub extend ApiMethod with Eq::{not_equal, equal}

///|
#derive(Debug, Eq)
pub(all) struct HttpReply {
  status : Int32
  body : String
  content_type : String
}

///|
pub extend HttpReply with Debug::{to_repr}

///|
pub extend HttpReply with Eq::{not_equal, equal}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct CancellationReceipt {
  workload_id : String
  accepted : Bool
  receipt : String
}

///|
pub extend CancellationReceipt with Debug::{to_repr}

///|
pub extend CancellationReceipt with Eq::{not_equal, equal}

///|
pub extend CancellationReceipt with ToJson::{to_json}

///|
pub extend CancellationReceipt with FromJson::{from_json}

///|
pub struct ApiService {
  offline_template_approvals : Array[OfflineTemplateApproval]?
  media : MediaService?
  global_settings : @settings.GlobalAdminSettings
  store : @store.FileStore
  account_store : @account.AccountStore?
  access_onboarding_store : @onboarding.AccessOnboardingStore?
  access_onboarding_fail_after_step : @onboarding.AccessOnboardingStep?
  identity_assertion_secret : String
  open_trial_lifetime_ms : Int64
  open_trial_maximum_requests : Int64
  open_trial_allowed_models : Array[String]
  wifi_trial_maximum_requests : Int64
  wifi_trial_allowed_models : Array[String]
  priv chat_queue : ChatQueue
  event_trial_router : @event_trial.Router
  event_text_routes : Array[ExternalTextRoute]
  model_pool : @model_pool.Pool?
  model_benchmark : ModelBenchmark?
  access_store : @access.AccessStore?
  trial_account_mutex : @async.Mutex
  allow_legacy_unbound_access : Bool
  private_cloud_workspace_access : Bool
  management_database : @database.PostgresDatabase?
  technical_store : @technical_store.TechnicalStore?
  commercial_store : @commercial.CommercialStore
  commercial_integrations : @commercial_integrations.IntegrationStore
  commercial_mutex : @async.Mutex
  inference_rate_card : @commercial.RateCard?
  offline_commerce_store : @offline_store.OfflineCommerceStore?
  machine_commerce_store : @machinecommerce_store.MachineCommerceStore?
  contract_document_store : @contractdoc_store.ContractDocumentStore?
  contract_document_worker_token : String
  // Four-eyes approval threshold in CNY minor units: operator execute/close on
  // a packet whose `lease.total_rent` exceeds it requires a second operator.
  contract_approval_threshold_minor_units : Int64?
  deployment_store : @deployment_store.FileDeploymentStore?
  delivery_store : @delivery.DeliveryStore?
  workspace_gateway_observation_token : String
  exclusive_lease_store : @nodelease_store.FileExclusiveLeaseStore?
  credential_handoff_store : @credential_store.CredentialHandoffStore?
  credential_issuer_adapter_token : String?
  client_handoff_store : @client_handoff_store.ClientHandoffStore?
  client_launch_config : @client_handoff.ClientLaunchConfig?
  additional_client_launch_configs : Array[@client_handoff.ClientLaunchConfig]
  personal_desktop_launches : Array[PersonalDesktopLaunch]
  lease_helper_receipt_secret : String
  machine_helper_adapter_evidence : @nodelease.MachineHelperAdapterReadinessEvidence?
  guide_diagnostics_token : String
  portal_store : @portal_store.FilePortalStore?
  notification_store : @notification_store.NotificationStore?
  observability_store : @observability.ObservabilityStore?
  notification_delivery_adapter_configured : Bool
  external_observability_collector_configured : Bool
  external_export_proof_token : String
  available_secret_refs : Array[String]
  registry : @registry.FileRegistry?
  enrollment : @node.FileEnrollmentService?
  scheduler : @scheduler.FileScheduler?
  telemetry : @telemetry.FileTelemetry?
  workspace_directory : @directory.FileWorkspaceDirectory?
  require_workspace_lease : Bool
  signature_verifier : @registry.CosignVerifier?
  reconciliation_only : Bool
  runtime : @runtimes.OpenAiTextRuntime
  external_text_route : ExternalTextRoute?
  company_text_runtime_route : @contracts.RuntimeRoutePolicy?
  hosted_api : HostedApiServing?
  pending_hosted_charges : Map[String, @store.WorkloadResultRecord]
  priv selected_source : TextSource?
  shared_trial_text_route : ExternalTextRoute?
  shared_trial_offerings : Array[SharedTrialOffering]
  external_media_providers : Array[ExternalMediaProvider]
  priv catalog_health : CatalogHealth?
  client_model_policies : Map[String, Array[String]]
  runtime_controls : Map[String, async (String) -> String]
  priv model_service_transitions : Map[String, TrackedServiceTransition]
  operator_token : String
  retire_bootstrap_operator_token : Bool
  // Token → operator identity map for contract-document operator routes,
  // where every mutation is attributed to the authenticated operator.
  operator_tokens : Map[String, String]
  inference_token : String
  audit_token : String
  monitoring_token : String
  assignment_signing_secret : String
  artifact_root : String?
  exclusive_lease_unit_price : @commercial.FixedMoney
  provider_callback_secrets : Map[String, String]
  commercial_provider_adapter_token : String?
  commercial_provider_name : String?
  commercial_provider_environment : String?
  commercial_provider_action_origin : String?
  artifact_worker_callback_token : String?
  technical_acceptance_authorization : @offline.TechnicalAcceptanceAuthorization?
  artifact_scanner_callback_token : String?
  entitlement_authority_callback_token : String?
  offline_transfer_adapter_endpoint : String?
  offline_transfer_adapter_token : String?
  model_source_adapter_endpoint : String?
  model_source_adapter_token : String?
  offline_transfer_session_secret : String
  offline_commerce_capabilities : Array[
    @offline.OfflineCommerceCapabilityEvidence,
  ]
  offline_commerce_capabilities_expires_unix_ms : Int64
  node_token : String
  version : String
  active : Map[String, @async.Task[(@runtimes.RuntimeInvocationResult, String)]]
  active_mutex : @async.Mutex
  pending_workload_results : Map[String, Unit]
  response_cache : Map[String, @contracts.WorkloadResponse]
  priv stream_replay_cache : StreamReplayCache
  priv model_observations : Map[String, ModelObservation]
  priv client_window : ClientWindow
  priv recipe_evidence : Map[(String, String), RecipeEvidence]
  audit_mutex : @async.Mutex
  resource_mutex : @async.Mutex
  reservation_host : @reservation_host.ReservationHost?
  gpu_container_offering : GpuContainerOffering?
  reservation_node_names : Map[String, String]
  execution_slots : @async.Semaphore?
}

///|
pub fn ApiService::new(
  store : @store.FileStore,
  runtime : @runtimes.OpenAiTextRuntime,
  operator_token : String,
  inference_token : String,
  node_token : String,
  version : String,
) -> ApiService {
  {
    global_settings: @settings.default_global_admin_settings(),
    store,
    account_store: None,
    access_onboarding_store: None,
    access_onboarding_fail_after_step: None,
    identity_assertion_secret: "",
    open_trial_lifetime_ms: 0L,
    open_trial_maximum_requests: 0L,
    open_trial_allowed_models: [],
    wifi_trial_maximum_requests: 0L,
    wifi_trial_allowed_models: [],
    chat_queue: ChatQueue::new(),
    event_trial_router: @event_trial.Router::new(),
    event_text_routes: [],
    model_pool: None,
    model_benchmark: None,
    access_store: None,
    allow_legacy_unbound_access: false,
    private_cloud_workspace_access: false,
    management_database: None,
    technical_store: None,
    commercial_store: @commercial.CommercialStore::new(),
    commercial_integrations: @commercial_integrations.IntegrationStore::new(),
    commercial_mutex: Mutex(),
    inference_rate_card: None,
    offline_commerce_store: None,
    machine_commerce_store: None,
    media: None,
    contract_document_store: None,
    contract_document_worker_token: "",
    contract_approval_threshold_minor_units: None,
    deployment_store: None,
    delivery_store: None,
    workspace_gateway_observation_token: "",
    exclusive_lease_store: None,
    credential_handoff_store: None,
    credential_issuer_adapter_token: None,
    client_handoff_store: None,
    client_launch_config: None,
    additional_client_launch_configs: [],
    personal_desktop_launches: [],
    lease_helper_receipt_secret: "",
    machine_helper_adapter_evidence: None,
    guide_diagnostics_token: "",
    portal_store: None,
    notification_store: None,
    observability_store: None,
    notification_delivery_adapter_configured: false,
    external_observability_collector_configured: false,
    external_export_proof_token: "",
    available_secret_refs: [],
    registry: None,
    enrollment: None,
    scheduler: None,
    telemetry: None,
    workspace_directory: None,
    require_workspace_lease: false,
    signature_verifier: None,
    reconciliation_only: false,
    runtime,
    external_text_route: None,
    company_text_runtime_route: None,
    hosted_api: None,
    pending_hosted_charges: Map([]),
    selected_source: None,
    shared_trial_text_route: None,
    shared_trial_offerings: [],
    external_media_providers: [],
    catalog_health: None,
    client_model_policies: Map([]),
    runtime_controls: Map([]),
    model_service_transitions: Map([]),
    operator_token,
    retire_bootstrap_operator_token: false,
    operator_tokens: Map([(operator_token, "operator")]),
    inference_token,
    audit_token: operator_token,
    monitoring_token: operator_token,
    assignment_signing_secret: node_token,
    artifact_root: None,
    exclusive_lease_unit_price: { minor_units: 0L, currency: "CNY", scale: 2, },
    provider_callback_secrets: Map([]),
    commercial_provider_adapter_token: None,
    commercial_provider_name: None,
    commercial_provider_environment: None,
    commercial_provider_action_origin: None,
    artifact_worker_callback_token: None,
    technical_acceptance_authorization: None,
    artifact_scanner_callback_token: None,
    entitlement_authority_callback_token: None,
    offline_transfer_adapter_endpoint: None,
    offline_transfer_adapter_token: None,
    model_source_adapter_endpoint: None,
    model_source_adapter_token: None,
    offline_transfer_session_secret: "",
    offline_template_approvals: None,
    offline_commerce_capabilities: [],
    offline_commerce_capabilities_expires_unix_ms: 0L,
    node_token,
    version,
    active: Map([]),
    active_mutex: Mutex(),
    pending_workload_results: Map([]),
    response_cache: Map([]),
    stream_replay_cache: { retained: Map([]), units: 0, },
    model_observations: Map([]),
    client_window: ClientWindow::new(),
    recipe_evidence: Map([]),
    audit_mutex: Mutex(),
    resource_mutex: Mutex(),
    trial_account_mutex: Mutex(),
    reservation_host: None,
    gpu_container_offering: None,
    reservation_node_names: Map([]),
    execution_slots: None,
  }
}

///|
pub fn ApiService::with_registry(
  store : @store.FileStore,
  registry : @registry.FileRegistry,
  runtime : @runtimes.OpenAiTextRuntime,
  operator_token : String,
  inference_token : String,
  node_token : String,
  version : String,
) -> ApiService {
  {
    global_settings: @settings.default_global_admin_settings(),
    store,
    account_store: None,
    access_onboarding_store: None,
    access_onboarding_fail_after_step: None,
    identity_assertion_secret: "",
    open_trial_lifetime_ms: 0L,
    open_trial_maximum_requests: 0L,
    open_trial_allowed_models: [],
    wifi_trial_maximum_requests: 0L,
    wifi_trial_allowed_models: [],
    chat_queue: ChatQueue::new(),
    event_trial_router: @event_trial.Router::new(),
    event_text_routes: [],
    model_pool: None,
    model_benchmark: None,
    access_store: None,
    allow_legacy_unbound_access: false,
    private_cloud_workspace_access: false,
    management_database: None,
    technical_store: None,
    commercial_store: @commercial.CommercialStore::new(),
    commercial_integrations: @commercial_integrations.IntegrationStore::new(),
    commercial_mutex: Mutex(),
    inference_rate_card: None,
    offline_commerce_store: None,
    machine_commerce_store: None,
    media: None,
    contract_document_store: None,
    contract_document_worker_token: "",
    contract_approval_threshold_minor_units: None,
    deployment_store: None,
    delivery_store: None,
    workspace_gateway_observation_token: "",
    exclusive_lease_store: None,
    credential_handoff_store: None,
    credential_issuer_adapter_token: None,
    client_handoff_store: None,
    client_launch_config: None,
    additional_client_launch_configs: [],
    personal_desktop_launches: [],
    lease_helper_receipt_secret: "",
    machine_helper_adapter_evidence: None,
    guide_diagnostics_token: "",
    portal_store: None,
    notification_store: None,
    observability_store: None,
    notification_delivery_adapter_configured: false,
    external_observability_collector_configured: false,
    external_export_proof_token: "",
    available_secret_refs: [],
    registry: Some(registry),
    enrollment: None,
    scheduler: None,
    telemetry: None,
    workspace_directory: None,
    require_workspace_lease: false,
    signature_verifier: None,
    reconciliation_only: false,
    runtime,
    external_text_route: None,
    company_text_runtime_route: None,
    hosted_api: None,
    pending_hosted_charges: Map([]),
    selected_source: None,
    shared_trial_text_route: None,
    shared_trial_offerings: [],
    external_media_providers: [],
    catalog_health: None,
    client_model_policies: Map([]),
    runtime_controls: Map([]),
    model_service_transitions: Map([]),
    operator_token,
    retire_bootstrap_operator_token: false,
    operator_tokens: Map([(operator_token, "operator")]),
    inference_token,
    audit_token: operator_token,
    monitoring_token: operator_token,
    assignment_signing_secret: node_token,
    artifact_root: None,
    exclusive_lease_unit_price: { minor_units: 0L, currency: "CNY", scale: 2, },
    provider_callback_secrets: Map([]),
    commercial_provider_adapter_token: None,
    commercial_provider_name: None,
    commercial_provider_environment: None,
    commercial_provider_action_origin: None,
    artifact_worker_callback_token: None,
    technical_acceptance_authorization: None,
    artifact_scanner_callback_token: None,
    entitlement_authority_callback_token: None,
    offline_transfer_adapter_endpoint: None,
    offline_transfer_adapter_token: None,
    model_source_adapter_endpoint: None,
    model_source_adapter_token: None,
    offline_transfer_session_secret: "",
    offline_template_approvals: None,
    offline_commerce_capabilities: [],
    offline_commerce_capabilities_expires_unix_ms: 0L,
    node_token,
    version,
    active: Map([]),
    active_mutex: Mutex(),
    pending_workload_results: Map([]),
    response_cache: Map([]),
    stream_replay_cache: { retained: Map([]), units: 0, },
    model_observations: Map([]),
    client_window: ClientWindow::new(),
    recipe_evidence: Map([]),
    audit_mutex: Mutex(),
    resource_mutex: Mutex(),
    trial_account_mutex: Mutex(),
    reservation_host: None,
    gpu_container_offering: None,
    reservation_node_names: Map([]),
    execution_slots: None,
  }
}

///|
pub fn ApiService::with_services(
  store : @store.FileStore,
  registry : @registry.FileRegistry,
  enrollment : @node.FileEnrollmentService,
  runtime : @runtimes.OpenAiTextRuntime,
  operator_token : String,
  inference_token : String,
  node_token : String,
  version : String,
) -> ApiService {
  {
    global_settings: @settings.default_global_admin_settings(),
    store,
    account_store: None,
    access_onboarding_store: None,
    access_onboarding_fail_after_step: None,
    identity_assertion_secret: "",
    open_trial_lifetime_ms: 0L,
    open_trial_maximum_requests: 0L,
    open_trial_allowed_models: [],
    wifi_trial_maximum_requests: 0L,
    wifi_trial_allowed_models: [],
    chat_queue: ChatQueue::new(),
    event_trial_router: @event_trial.Router::new(),
    event_text_routes: [],
    model_pool: None,
    model_benchmark: None,
    access_store: None,
    allow_legacy_unbound_access: false,
    private_cloud_workspace_access: false,
    management_database: None,
    technical_store: None,
    commercial_store: @commercial.CommercialStore::new(),
    commercial_integrations: @commercial_integrations.IntegrationStore::new(),
    commercial_mutex: Mutex(),
    inference_rate_card: None,
    offline_commerce_store: None,
    machine_commerce_store: None,
    media: None,
    contract_document_store: None,
    contract_document_worker_token: "",
    contract_approval_threshold_minor_units: None,
    deployment_store: None,
    delivery_store: None,
    workspace_gateway_observation_token: "",
    exclusive_lease_store: None,
    credential_handoff_store: None,
    credential_issuer_adapter_token: None,
    client_handoff_store: None,
    client_launch_config: None,
    additional_client_launch_configs: [],
    personal_desktop_launches: [],
    lease_helper_receipt_secret: "",
    machine_helper_adapter_evidence: None,
    guide_diagnostics_token: "",
    portal_store: None,
    notification_store: None,
    observability_store: None,
    notification_delivery_adapter_configured: false,
    external_observability_collector_configured: false,
    external_export_proof_token: "",
    available_secret_refs: [],
    registry: Some(registry),
    enrollment: Some(enrollment),
    scheduler: None,
    telemetry: None,
    workspace_directory: None,
    require_workspace_lease: false,
    signature_verifier: None,
    reconciliation_only: false,
    runtime,
    external_text_route: None,
    company_text_runtime_route: None,
    hosted_api: None,
    pending_hosted_charges: Map([]),
    selected_source: None,
    shared_trial_text_route: None,
    shared_trial_offerings: [],
    external_media_providers: [],
    catalog_health: None,
    client_model_policies: Map([]),
    runtime_controls: Map([]),
    model_service_transitions: Map([]),
    operator_token,
    retire_bootstrap_operator_token: false,
    operator_tokens: Map([(operator_token, "operator")]),
    inference_token,
    audit_token: operator_token,
    monitoring_token: operator_token,
    assignment_signing_secret: node_token,
    artifact_root: None,
    exclusive_lease_unit_price: { minor_units: 0L, currency: "CNY", scale: 2, },
    provider_callback_secrets: Map([]),
    commercial_provider_adapter_token: None,
    commercial_provider_name: None,
    commercial_provider_environment: None,
    commercial_provider_action_origin: None,
    artifact_worker_callback_token: None,
    technical_acceptance_authorization: None,
    artifact_scanner_callback_token: None,
    entitlement_authority_callback_token: None,
    offline_transfer_adapter_endpoint: None,
    offline_transfer_adapter_token: None,
    model_source_adapter_endpoint: None,
    model_source_adapter_token: None,
    offline_transfer_session_secret: "",
    offline_template_approvals: None,
    offline_commerce_capabilities: [],
    offline_commerce_capabilities_expires_unix_ms: 0L,
    node_token,
    version,
    active: Map([]),
    active_mutex: Mutex(),
    pending_workload_results: Map([]),
    response_cache: Map([]),
    stream_replay_cache: { retained: Map([]), units: 0, },
    model_observations: Map([]),
    client_window: ClientWindow::new(),
    recipe_evidence: Map([]),
    audit_mutex: Mutex(),
    resource_mutex: Mutex(),
    trial_account_mutex: Mutex(),
    reservation_host: None,
    gpu_container_offering: None,
    reservation_node_names: Map([]),
    execution_slots: None,
  }
}

///|
pub fn ApiService::with_control_plane(
  store : @store.FileStore,
  registry : @registry.FileRegistry,
  enrollment : @node.FileEnrollmentService,
  scheduler : @scheduler.FileScheduler,
  telemetry : @telemetry.FileTelemetry,
  runtime : @runtimes.OpenAiTextRuntime,
  operator_token : String,
  inference_token : String,
  node_token : String,
  version : String,
) -> ApiService {
  {
    global_settings: @settings.default_global_admin_settings(),
    store,
    account_store: None,
    access_onboarding_store: None,
    access_onboarding_fail_after_step: None,
    identity_assertion_secret: "",
    open_trial_lifetime_ms: 0L,
    open_trial_maximum_requests: 0L,
    open_trial_allowed_models: [],
    wifi_trial_maximum_requests: 0L,
    wifi_trial_allowed_models: [],
    chat_queue: ChatQueue::new(),
    event_trial_router: @event_trial.Router::new(),
    event_text_routes: [],
    model_pool: None,
    model_benchmark: None,
    access_store: None,
    allow_legacy_unbound_access: false,
    private_cloud_workspace_access: false,
    management_database: None,
    technical_store: None,
    commercial_store: @commercial.CommercialStore::new(),
    commercial_integrations: @commercial_integrations.IntegrationStore::new(),
    commercial_mutex: Mutex(),
    inference_rate_card: None,
    offline_commerce_store: None,
    machine_commerce_store: None,
    media: None,
    contract_document_store: None,
    contract_document_worker_token: "",
    contract_approval_threshold_minor_units: None,
    deployment_store: None,
    delivery_store: None,
    workspace_gateway_observation_token: "",
    exclusive_lease_store: None,
    credential_handoff_store: None,
    credential_issuer_adapter_token: None,
    client_handoff_store: None,
    client_launch_config: None,
    additional_client_launch_configs: [],
    personal_desktop_launches: [],
    lease_helper_receipt_secret: "",
    machine_helper_adapter_evidence: None,
    guide_diagnostics_token: "",
    portal_store: None,
    notification_store: None,
    observability_store: None,
    notification_delivery_adapter_configured: false,
    external_observability_collector_configured: false,
    external_export_proof_token: "",
    available_secret_refs: [],
    registry: Some(registry),
    enrollment: Some(enrollment),
    scheduler: Some(scheduler),
    telemetry: Some(telemetry),
    workspace_directory: None,
    require_workspace_lease: false,
    signature_verifier: None,
    reconciliation_only: false,
    runtime,
    external_text_route: None,
    company_text_runtime_route: None,
    hosted_api: None,
    pending_hosted_charges: Map([]),
    selected_source: None,
    shared_trial_text_route: None,
    shared_trial_offerings: [],
    external_media_providers: [],
    catalog_health: None,
    client_model_policies: Map([]),
    runtime_controls: Map([]),
    model_service_transitions: Map([]),
    operator_token,
    retire_bootstrap_operator_token: false,
    operator_tokens: Map([(operator_token, "operator")]),
    inference_token,
    audit_token: operator_token,
    monitoring_token: operator_token,
    assignment_signing_secret: node_token,
    artifact_root: None,
    exclusive_lease_unit_price: { minor_units: 0L, currency: "CNY", scale: 2, },
    provider_callback_secrets: Map([]),
    commercial_provider_adapter_token: None,
    commercial_provider_name: None,
    commercial_provider_environment: None,
    commercial_provider_action_origin: None,
    artifact_worker_callback_token: None,
    technical_acceptance_authorization: None,
    artifact_scanner_callback_token: None,
    entitlement_authority_callback_token: None,
    offline_transfer_adapter_endpoint: None,
    offline_transfer_adapter_token: None,
    model_source_adapter_endpoint: None,
    model_source_adapter_token: None,
    offline_transfer_session_secret: "",
    offline_template_approvals: None,
    offline_commerce_capabilities: [],
    offline_commerce_capabilities_expires_unix_ms: 0L,
    node_token,
    version,
    active: Map([]),
    active_mutex: Mutex(),
    pending_workload_results: Map([]),
    response_cache: Map([]),
    stream_replay_cache: { retained: Map([]), units: 0, },
    model_observations: Map([]),
    client_window: ClientWindow::new(),
    recipe_evidence: Map([]),
    audit_mutex: Mutex(),
    resource_mutex: Mutex(),
    trial_account_mutex: Mutex(),
    reservation_host: None,
    gpu_container_offering: None,
    reservation_node_names: Map([]),
    execution_slots: None,
  }
}

///|
/// Installs the token → operator-identity map used by every operator route,
/// replacing the legacy single-token check when the map is non-empty. The
/// default constructor seeds the map from the legacy token, so an empty list
/// leaves existing deployments compatible.
pub fn ApiService::with_operator_tokens(
  self : ApiService,
  tokens : Array[(String, String)],
) -> ApiService {
  if tokens.length() == 0 {
    self
  } else {
    let operator_tokens : Map[String, String] = Map([])
    for pair in tokens {
      operator_tokens[pair.1] = pair.0
    }
    { ..self, operator_tokens, }
  }
}

///|
/// Makes the deployment bootstrap token unusable after the first durable
/// PlatformOperator account has been created. Other explicitly configured
/// operator identities are unaffected.
pub fn ApiService::with_retired_bootstrap_operator_token(
  self : ApiService,
  enabled : Bool,
) -> ApiService {
  { ..self, retire_bootstrap_operator_token: enabled, }
}

///|
/// Enables externally authenticated human accounts and short-lived browser
/// sessions. Passwords and upstream IdP tokens remain outside LunaNexa.
pub fn ApiService::with_account_store(
  self : ApiService,
  account_store : @account.AccountStore,
  identity_assertion_secret : String,
) -> ApiService {
  { ..self, account_store: Some(account_store), identity_assertion_secret, }
}

///|
/// Installs the durable journal that makes cross-store access onboarding
/// observable and restart-recoverable.
pub fn ApiService::with_access_onboarding_store(
  self : ApiService,
  store : @onboarding.AccessOnboardingStore,
) -> ApiService {
  { ..self, access_onboarding_store: Some(store), }
}

///|
/// Enables a one-time, per-account shared-inference trial. This policy cannot
/// create exclusive-node leases or machine credentials.
pub fn ApiService::with_open_registration_trial(
  self : ApiService,
  lifetime_ms : Int64,
  maximum_requests : Int64,
  allowed_models : Array[String],
) -> ApiService raise Failure {
  if self.wifi_trial_maximum_requests != 0L ||
    lifetime_ms < 3600000L ||
    lifetime_ms > 2592000000L ||
    maximum_requests <= 0L ||
    maximum_requests > 10000L ||
    allowed_models.length() == 0 ||
    allowed_models.length() > 16 ||
    allowed_models.any(model => !@contracts.valid_identifier(model)) ||
    allowed_models.any(model => allowed_models.count(model) != 1) {
    raise Failure("invalid open-registration trial policy")
  }
  {
    ..self,
    open_trial_lifetime_ms: lifetime_ms,
    open_trial_maximum_requests: maximum_requests,
    open_trial_allowed_models: allowed_models,
  }
}

///|
/// Enables a separate, one-hour visitor entitlement. Redemption also requires
/// a fresh assertion from the trusted browser gateway about guest Wi-Fi origin.
pub fn ApiService::with_wifi_trial(
  self : ApiService,
  maximum_requests : Int64,
  allowed_models : Array[String],
) -> ApiService raise Failure {
  if self.open_trial_lifetime_ms != 0L ||
    maximum_requests <= 0L ||
    maximum_requests > 10000L ||
    allowed_models.length() == 0 ||
    allowed_models.length() > 16 ||
    allowed_models.any(model => !@contracts.valid_identifier(model)) ||
    allowed_models.any(model => allowed_models.count(model) != 1) {
    raise Failure("invalid Wi-Fi trial policy")
  }
  {
    ..self,
    wifi_trial_maximum_requests: maximum_requests,
    wifi_trial_allowed_models: allowed_models,
  }
}

///|
/// Enables durable workspace administration and, when requested, requires a
/// trusted-ingress subject assertion with an active grant and lease before a
/// new workload can be admitted.
pub fn ApiService::with_workspace_directory(
  self : ApiService,
  directory : @directory.FileWorkspaceDirectory,
  require_workspace_lease : Bool,
) -> ApiService {
  { ..self, workspace_directory: Some(directory), require_workspace_lease, }
}

///|
/// Enables durable, hashed, tenant-scoped northbound API credentials. The
/// external identity provider still owns interactive authentication.
pub fn ApiService::with_access_store(
  self : ApiService,
  access_store : @access.AccessStore,
) -> ApiService {
  { ..self, access_store: Some(access_store), }
}

///|
/// Explicit compatibility escape hatch for isolated localhost tests and
/// migrations that predate account, membership, and contract authorities.
/// Production composition must remain fail closed and never enable this.
pub fn ApiService::with_legacy_unbound_access_for_local_testing(
  self : ApiService,
) -> ApiService {
  { ..self, allow_legacy_unbound_access: true, }
}

///|
/// Installs restart-restored commercial stores and their transactional
/// PostgreSQL persistence boundary.
pub fn ApiService::with_commercial_persistence(
  self : ApiService,
  commercial_store : @commercial.CommercialStore,
  commercial_integrations : @commercial_integrations.IntegrationStore,
  management_database : @database.PostgresDatabase,
) -> ApiService {
  {
    ..self,
    commercial_store,
    commercial_integrations,
    management_database: Some(management_database),
  }
}

///|
/// Installs the immutable deployment rate used to turn every completed
/// inference receipt into an exactly-once commercial ledger entry.
pub fn ApiService::with_inference_rate_card(
  self : ApiService,
  rate_card : @commercial.RateCard,
) -> ApiService raise Failure {
  if rate_card.meter != "accelerator-second" ||
    rate_card.unit != "second" ||
    rate_card.unit_price.minor_units < 0L ||
    rate_card.effective_from_unix_ms <= 0L ||
    rate_card.effective_until_unix_ms <= rate_card.effective_from_unix_ms {
    raise Failure("invalid inference rate card")
  }
  { ..self, inference_rate_card: Some(rate_card), }
}

///|
/// Enables the durable hybrid digital-to-offline order and evidence authority.
pub fn ApiService::with_offline_commerce_store(
  self : ApiService,
  offline_commerce_store : @offline_store.OfflineCommerceStore,
) -> ApiService {
  { ..self, offline_commerce_store: Some(offline_commerce_store), }
}

///|
/// Enables the durable machine catalog, quote, payment and order authority.
pub fn ApiService::with_machine_commerce_store(
  self : ApiService,
  machine_commerce_store : @machinecommerce_store.MachineCommerceStore,
) -> ApiService {
  { ..self, machine_commerce_store: Some(machine_commerce_store), }
}

///|
/// Enables the durable, source-template-bound contract document authority.
pub fn ApiService::with_contract_document_store(
  self : ApiService,
  contract_document_store : @contractdoc_store.ContractDocumentStore,
) -> ApiService {
  { ..self, contract_document_store: Some(contract_document_store), }
}

///|
/// Installs the four-eyes approval threshold (CNY minor units). Operator
/// execute/close transitions on packets above it become durable approval
/// requests that a second operator must decide.
pub fn ApiService::with_contract_approval_threshold(
  self : ApiService,
  threshold_minor_units : Int64,
) -> ApiService {
  {
    ..self,
    contract_approval_threshold_minor_units: Some(threshold_minor_units),
  }
}

///| Installs a machine-only contract renderer identity. Human portal and

///|
/// operator tokens are never accepted on worker routes.
pub fn ApiService::with_contract_document_worker_token(
  self : ApiService,
  token : String,
) -> ApiService {
  if token.length() < 32 ||
    token == self.operator_token ||
    token == self.inference_token {
    self
  } else {
    { ..self, contract_document_worker_token: token, }
  }
}

///|
/// Installs distinct machine identities for artifact-worker completion and
/// object-store/scanner callbacks. Human operator and customer tokens are never
/// accepted on those callback routes.
pub fn ApiService::with_offline_artifact_callback_tokens(
  self : ApiService,
  artifact_worker_callback_token : String,
  artifact_scanner_callback_token : String,
) -> ApiService {
  if artifact_worker_callback_token.length() < 32 ||
    artifact_scanner_callback_token.length() < 32 ||
    artifact_worker_callback_token == artifact_scanner_callback_token ||
    artifact_worker_callback_token == self.operator_token ||
    artifact_worker_callback_token == self.inference_token ||
    artifact_scanner_callback_token == self.operator_token ||
    artifact_scanner_callback_token == self.inference_token {
    self
  } else {
    {
      ..self,
      artifact_worker_callback_token: Some(artifact_worker_callback_token),
      artifact_scanner_callback_token: Some(artifact_scanner_callback_token),
    }
  }
}

///| Installs the separate machine identity used by the typed entitlement

///|
/// authority. Invalid or reused identities leave the authority unavailable.
pub fn ApiService::with_entitlement_authority_callback_token(
  self : ApiService,
  token : String,
) -> ApiService {
  if token.length() < 32 ||
    token == self.operator_token ||
    token == self.inference_token ||
    self.artifact_worker_callback_token == Some(token) ||
    self.artifact_scanner_callback_token == Some(token) {
    self
  } else {
    { ..self, entitlement_authority_callback_token: Some(token), }
  }
}

///|
fn offline_decimal_port(value : String) -> Bool {
  if value == "" ||
    value.length() > 5 ||
    !value.all(character => character >= '0' && character <= '9') {
    return false
  }
  let port = @string.parse_int64(value) catch { _ => return false }
  port > 0L && port <= 65535L
}

///|
fn offline_safe_host(value : String) -> Bool {
  value != "" &&
  value.length() <= 253 &&
  value.all(character => {
    (character >= 'a' && character <= 'z') ||
    (character >= 'A' && character <= 'Z') ||
    (character >= '0' && character <= '9') ||
    character == '.' ||
    character == '-'
  }) &&
  !value.has_prefix(".") &&
  !value.has_suffix(".") &&
  !value.contains("..") &&
  value
  .split(".")
  .all(label => label != "" && !label.has_prefix("-") && !label.has_suffix("-"))
}

///|
fn offline_safe_https_authority(authority : String) -> Bool {
  if authority == "" ||
    authority.contains("@") ||
    authority.contains("[") ||
    authority.contains("]") {
    return false
  }
  match authority.rev_find(":") {
    Some(colon) =>
      offline_safe_host(authority[:colon].to_owned()) &&
      offline_decimal_port(authority[colon + 1:].to_owned())
    None => offline_safe_host(authority)
  }
}

///|
fn offline_safe_loopback_authority(authority : String) -> Bool {
  if authority.has_prefix("127.0.0.1:") {
    offline_decimal_port(authority[10:].to_owned())
  } else if authority.has_prefix("localhost:") {
    offline_decimal_port(authority[10:].to_owned())
  } else if authority.has_prefix("[::1]:") {
    offline_decimal_port(authority[6:].to_owned())
  } else {
    false
  }
}

///|
fn safe_offline_transfer_endpoint(endpoint : String) -> Bool {
  if endpoint == "" ||
    endpoint != endpoint.trim().to_owned() ||
    endpoint.length() > 512 ||
    endpoint.contains("@") ||
    endpoint.contains("?") ||
    endpoint.contains("#") ||
    endpoint.contains("\\") ||
    endpoint.any(character => character.is_whitespace()) {
    return false
  }
  let (remainder, secure) = if endpoint.has_prefix("https://") {
    (endpoint[8:].to_owned(), true)
  } else if endpoint.has_prefix("http://") {
    (endpoint[7:].to_owned(), false)
  } else {
    return false
  }
  guard remainder.find("/") is Some(slash) else { return false }
  let authority = remainder[:slash].to_owned()
  let path = remainder[slash:].to_owned()
  path == "/v1/offline-transfers" &&
  (if secure {
    offline_safe_https_authority(authority)
  } else {
    offline_safe_loopback_authority(authority)
  })
}

///| Configures the provider-neutral object-transfer boundary. Invalid or

///|
/// partial input leaves it unavailable; cmd/control rejects partial startup.
pub fn ApiService::with_offline_transfer_adapter(
  self : ApiService,
  endpoint : String,
  adapter_token : String,
  session_secret : String,
) -> ApiService raise {
  if !safe_offline_transfer_endpoint(endpoint) ||
    adapter_token.length() < 32 ||
    adapter_token.length() > 4096 ||
    session_secret.length() < 32 ||
    session_secret.length() > 4096 ||
    adapter_token == session_secret ||
    adapter_token == self.operator_token ||
    adapter_token == self.inference_token ||
    session_secret == self.operator_token ||
    session_secret == self.inference_token {
    raise Failure::Failure("offline transfer adapter configuration is invalid")
  } else {
    {
      ..self,
      offline_transfer_adapter_endpoint: Some(endpoint),
      offline_transfer_adapter_token: Some(adapter_token),
      offline_transfer_session_secret: session_secret,
    }
  }
}

///|
pub fn ApiService::with_model_source_adapter(
  self : ApiService,
  endpoint : String,
  token : String,
) -> ApiService raise Failure {
  let trusted = endpoint == "http://lunanexa-model-source:8090" ||
    endpoint.has_prefix("http://127.0.0.1:") ||
    endpoint.has_prefix("http://localhost:")
  if !trusted ||
    endpoint.contains("?") ||
    endpoint.contains("#") ||
    endpoint.has_suffix("/") ||
    token.length() < 32 ||
    token.length() > 4096 {
    raise Failure("model-source adapter configuration is invalid")
  }
  {
    ..self,
    model_source_adapter_endpoint: Some(endpoint),
    model_source_adapter_token: Some(token),
  }
}

///| Supplies deployment-owned, retained verification evidence. The API never

///|
/// infers production readiness from the mere presence of repository code.
pub fn ApiService::with_offline_commerce_capabilities(
  self : ApiService,
  capabilities : Array[@offline.OfflineCommerceCapabilityEvidence],
  expires_unix_ms : Int64,
) -> ApiService {
  {
    ..self,
    offline_commerce_capabilities: capabilities,
    offline_commerce_capabilities_expires_unix_ms: expires_unix_ms,
  }
}

///|
pub fn ApiService::with_technical_store(
  self : ApiService,
  technical_store : @technical_store.TechnicalStore,
) -> ApiService {
  { ..self, technical_store: Some(technical_store), }
}

///|
/// Enables the durable management-plane catalog and deployment-intent API.
pub fn ApiService::with_deployment_store(
  self : ApiService,
  deployment_store : @deployment_store.FileDeploymentStore,
  available_secret_refs~ : Array[String] = [],
) -> ApiService {
  { ..self, deployment_store: Some(deployment_store), available_secret_refs, }
}

///|
/// Enables durable exclusive-node lease authority. A non-terminal lease is an
/// immediate managed-placement fence, independent of heartbeat propagation.
pub fn ApiService::with_exclusive_lease_store(
  self : ApiService,
  exclusive_lease_store : @nodelease_store.FileExclusiveLeaseStore,
) -> ApiService {
  { ..self, exclusive_lease_store: Some(exclusive_lease_store), }
}

///|
/// Enables restart-safe, one-time, subject-bound SSH credential handoffs.
pub fn ApiService::with_credential_handoff_store(
  self : ApiService,
  credential_handoff_store : @credential_store.CredentialHandoffStore,
) -> ApiService {
  { ..self, credential_handoff_store: Some(credential_handoff_store), }
}

///|
/// Installs the independent machine identity used by the external credential
/// issuer to pull and acknowledge durable lease-bound requests.
pub fn ApiService::with_credential_issuer_adapter_token(
  self : ApiService,
  token : String,
) -> ApiService raise Failure {
  if token.length() < 32 || token.length() > 4096 {
    raise Failure(
      "credential issuer adapter token must contain 32 to 4096 bytes",
    )
  }
  { ..self, credential_issuer_adapter_token: Some(token), }
}

///|
/// Enables provider-neutral desktop workspace handoffs. Product-specific
/// provider binding remains the responsibility of the local client adapter.
pub fn ApiService::with_client_handoff_store(
  self : ApiService,
  client_handoff_store : @client_handoff_store.ClientHandoffStore,
  client_launch_config : @client_handoff.ClientLaunchConfig,
  allowed_http_launch_origins~ : Array[String] = [],
  allowed_http_api_origins~ : Array[String] = [],
) -> ApiService raise Failure {
  if !@client_handoff.valid_client_launch_config(
      client_launch_config,
      allowed_http_launch_origins~,
      allowed_http_api_origins~,
    ) {
    raise Failure("client launch configuration is invalid")
  }
  {
    ..self,
    client_handoff_store: Some(client_handoff_store),
    client_launch_config: Some(client_launch_config),
    additional_client_launch_configs: [],
    personal_desktop_launches: [],
  }
}

///|
/// Configures multiple approved WebIDE launch bridges while preserving the
/// first entry as the legacy /self/client default.
pub fn ApiService::with_client_launch_catalog(
  self : ApiService,
  configs : Array[@client_handoff.ClientLaunchConfig],
  allowed_http_launch_origins~ : Array[String] = [],
  allowed_http_api_origins~ : Array[String] = [],
) -> ApiService raise Failure {
  guard self.client_handoff_store is Some(_) &&
    @client_handoff.valid_client_launch_catalog(
      configs,
      allowed_http_launch_origins~,
      allowed_http_api_origins~,
    ) &&
    configs.get(0) is Some(first) else {
    raise Failure(
      "client launch catalog is invalid or handoff store is missing",
    )
  }
  {
    ..self,
    client_launch_config: Some(first),
    additional_client_launch_configs: configs[1:].to_owned(),
  }
}

///|
/// A hosted desktop address is bound to a verified subject, never selected by
/// a browser-supplied account name or by the first catalog entry.
#derive(FromJson, ToJson)
pub(all) struct PersonalDesktopLaunch {
  subject_ref : String
  launch_uri : String
}

///|
pub extend PersonalDesktopLaunch with @json.FromJson::{from_json}

///|
pub extend PersonalDesktopLaunch with ToJson::{to_json}

///|
pub fn ApiService::with_personal_desktop_launches(
  self : ApiService,
  launches : Array[PersonalDesktopLaunch],
  allowed_http_launch_origins~ : Array[String] = [],
) -> ApiService raise Failure {
  if launches.is_empty() {
    return { ..self, personal_desktop_launches: [], }
  }
  guard self.client_launch_config is Some(first) else {
    raise Failure("personal desktop launch requires a desktop catalog entry")
  }
  let configs = [first, ..self.additional_client_launch_configs]
  guard configs
    .iter()
    .find_first(config => config.client_id == "desktop-workspace")
    is Some(desktop) else {
    raise Failure("personal desktop launch requires a desktop catalog entry")
  }
  let seen : Map[String, Bool] = Map([])
  for launch in launches {
    if launch.subject_ref == "" ||
      seen.get(launch.subject_ref) is Some(_) ||
      !@client_handoff.valid_client_launch_config(
        { ..desktop, launch_uri: launch.launch_uri, },
        allowed_http_launch_origins~,
      ) {
      raise Failure("personal desktop launch configuration is invalid")
    }
    seen[launch.subject_ref] = true
  }
  { ..self, personal_desktop_launches: launches, }
}

///|
/// Installs the independent root-helper receipt verifier. It is deliberately
/// distinct from operator, node-auth, assignment and lease-authority secrets.
pub fn ApiService::with_lease_helper_receipt_secret(
  self : ApiService,
  secret : String,
) -> ApiService raise Failure {
  if secret.length() < 32 {
    raise Failure("lease helper receipt secret must contain at least 32 bytes")
  }
  { ..self, lease_helper_receipt_secret: secret, }
}

///|
/// Records the expiry of retained, deployment-owned proof that the node-side
/// privileged helper adapter is installed and was exercised successfully.
pub fn ApiService::with_machine_helper_adapter_evidence(
  self : ApiService,
  evidence : @nodelease.MachineHelperAdapterReadinessEvidence,
) -> ApiService raise Failure {
  if !@nodelease.machine_helper_adapter_evidence_ready(
      evidence,
      evidence.checked_unix_ms,
    ) {
    raise Failure("machine helper adapter evidence is invalid")
  }
  { ..self, machine_helper_adapter_evidence: Some(evidence), }
}

///|
/// Installs a read-only token scoped to the aggregate guide diagnostics route.
pub fn ApiService::with_guide_diagnostics_token(
  self : ApiService,
  token : String,
) -> ApiService raise Failure {
  if token.length() < 32 {
    raise Failure("guide diagnostics token must contain at least 32 bytes")
  }
  { ..self, guide_diagnostics_token: token, }
}

///|
/// Enables the centralized enterprise portal authority used by both the
/// customer-facing site and the operator approval workflow.
pub fn ApiService::with_portal_store(
  self : ApiService,
  portal_store : @portal_store.FilePortalStore,
) -> ApiService {
  { ..self, portal_store: Some(portal_store), }
}

///|
/// Enables the durable operator alert center and tenant notification inbox.
pub fn ApiService::with_notification_store(
  self : ApiService,
  notification_store : @notification_store.NotificationStore,
) -> ApiService {
  { ..self, notification_store: Some(notification_store), }
}

///|
/// Enables bounded structured operational events and aggregate metrics.
pub fn ApiService::with_observability_store(
  self : ApiService,
  observability_store : @observability.ObservabilityStore,
) -> ApiService {
  { ..self, observability_store: Some(observability_store), }
}

///|
/// Installs only deployment evidence, never an adapter credential.
pub fn ApiService::with_notification_delivery_adapter_configured(
  self : ApiService,
  configured : Bool,
) -> ApiService {
  { ..self, notification_delivery_adapter_configured: configured, }
}

///| Marks the external collector configured only after deployment explicitly

///|
/// attests that the collector/export path is installed.
pub fn ApiService::with_external_observability_collector_configured(
  self : ApiService,
  configured : Bool,
) -> ApiService {
  { ..self, external_observability_collector_configured: configured, }
}

///| Installs the single-purpose collector-to-sink proof authority. Metrics and

///|
/// audit readers cannot use their role tokens to forge production readiness.
pub fn ApiService::with_external_export_proof_token(
  self : ApiService,
  token : String,
) -> ApiService {
  if token.length() < 32 || token.length() > 4096 {
    return self
  }
  { ..self, external_export_proof_token: token, }
}

///|
pub fn ApiService::with_signature_verifier(
  self : ApiService,
  verifier : @registry.CosignVerifier,
) -> ApiService {
  { ..self, signature_verifier: Some(verifier), }
}

///|
pub fn ApiService::with_reconciliation_only(
  self : ApiService,
  enabled : Bool,
) -> ApiService {
  { ..self, reconciliation_only: enabled, }
}

///|
pub fn ApiService::with_role_tokens(
  self : ApiService,
  audit_token : String,
  monitoring_token : String,
) -> ApiService {
  { ..self, audit_token, monitoring_token, }
}

///|
pub fn ApiService::with_assignment_signing_secret(
  self : ApiService,
  secret : String,
) -> ApiService {
  { ..self, assignment_signing_secret: secret, }
}

///|
/// Enables the management-node artifact gateway. The root is deployment owned
/// and every network read is additionally bound to a live signed assignment.
pub fn ApiService::with_artifact_root(
  self : ApiService,
  artifact_root : String,
) -> ApiService {
  { ..self, artifact_root: Some(artifact_root), }
}

///| Configures the fixed price per exclusive machine-second used for the

///| budget estimate at lease admission. The ledger remains the billing source

///|
/// of truth after observed usage is rated.
pub fn ApiService::with_exclusive_lease_unit_price(
  self : ApiService,
  unit_price : @commercial.FixedMoney,
) -> ApiService raise {
  if unit_price.minor_units < 0L {
    raise Failure::Failure("exclusive lease unit price cannot be negative")
  }
  ignore(
    @commercial.money(
      unit_price.minor_units,
      unit_price.currency,
      unit_price.scale,
    ),
  )
  { ..self, exclusive_lease_unit_price: unit_price, }
}

///| Installs transport-authentication secrets keyed by `provider|environment`.

///|
/// Secrets remain deployment references and are never included in snapshots.
pub fn ApiService::with_provider_callback_secrets(
  self : ApiService,
  secrets : Map[String, String],
) -> ApiService raise {
  for key, secret in secrets {
    if !valid_provider_callback_secret_entry(key, secret) {
      raise Failure::Failure("invalid provider callback secret configuration")
    }
  }
  { ..self, provider_callback_secrets: secrets, }
}

///|
pub fn ApiService::with_runtime_concurrency(
  self : ApiService,
  concurrency : Int32,
) -> ApiService raise {
  if concurrency < 0 || concurrency > 4096 {
    raise Failure::Failure(
      "runtime concurrency must be zero (no extra cap) or a positive bounded operator limit",
    )
  }
  let scheduler = {
    ..self.global_settings.scheduler,
    runtime_concurrency: concurrency,
  }
  {
    ..self,
    global_settings: { ..self.global_settings, scheduler, },
    execution_slots: if concurrency == 0 {
      None
    } else {
      Some(Semaphore(concurrency))
    },
  }
}

///|
/// Installs the management-node policy after validating every administrator
/// value against LunaNexa's non-configurable safety ceilings.
pub fn ApiService::with_global_admin_settings(
  self : ApiService,
  global_settings : @settings.GlobalAdminSettings,
) -> ApiService raise {
  @settings.validate_global_admin_settings(global_settings)
  {
    ..self,
    // A legacy limit at or above total admission cannot constrain admitted work.
    // Treat it as redundant when the durable scheduler enforces that budget.
    execution_slots: if global_settings.scheduler.runtime_concurrency == 0 ||
      (
        self.scheduler is Some(_) &&
        global_settings.scheduler.runtime_concurrency >=
        global_settings.scheduler.admission_capacity
      ) {
      None
    } else {
      Some(Semaphore(global_settings.scheduler.runtime_concurrency))
    },
    global_settings,
  }
}

///|
async fn[X] ApiService::with_audit_lock(
  self : ApiService,
  operation : async () -> X,
) -> X {
  self.audit_mutex.acquire()
  defer self.audit_mutex.release()
  operation()
}

///|
async fn ApiService::claim_workload_result(
  self : ApiService,
  idempotency_key : String,
) -> Bool {
  self.active_mutex.acquire()
  defer self.active_mutex.release()
  if self.pending_workload_results.contains(idempotency_key) {
    return false
  }
  self.pending_workload_results[idempotency_key] = ()
  true
}

///|
async fn ApiService::release_workload_result(
  self : ApiService,
  idempotency_key : String,
) -> Unit {
  self.active_mutex.acquire()
  defer self.active_mutex.release()
  self.pending_workload_results.remove(idempotency_key)
}

///|
fn workload_result_pending() -> HttpReply {
  api_error(
    409, "WorkloadAlreadyActive", "a request with this idempotency key is still in progress",
    true,
  )
}

///|
async fn ApiService::cached_result(
  self : ApiService,
  idempotency_key : String,
  openai_replay~ : Bool = false,
) -> @contracts.WorkloadResponse? {
  self.active_mutex.acquire()
  let result = self.response_cache.get(idempotency_key)
  let stream = self.stream_replay_cache.retained.get(idempotency_key)
  self.active_mutex.release()
  match (result, stream) {
    (Some(response), Some(payload)) =>
      Some({
        ..response,
        output: Some(
          if openai_replay {
            payload.output
          } else {
            payload.native_output()
          },
        ),
      })
    _ => result
  }
}

///|
async fn ApiService::cache_result(
  self : ApiService,
  idempotency_key : String,
  response : @contracts.WorkloadResponse,
  stream_replay~ : StreamReplayPayload? = None,
) -> Unit {
  self.active_mutex.acquire()
  defer self.active_mutex.release()
  self.response_cache[idempotency_key] = response
  self.stream_replay_cache.remove(idempotency_key)
  if stream_replay is Some(payload) {
    self.stream_replay_cache.insert(idempotency_key, payload)
  }
  while self.response_cache.length() >
        self.global_settings.request_budgets.response_cache_entries {
    guard self.response_cache.keys().next() is Some(oldest) else { break }
    self.response_cache.remove(oldest)
    self.stream_replay_cache.remove(oldest)
  }
}

///|
/// Keeps the execution target in the durable internal receipt for metering and
/// reconciliation while removing topology from every customer-facing reply.
fn topology_free_workload_response(
  response : @contracts.WorkloadResponse,
) -> @contracts.WorkloadResponse {
  { ..response, execution_node_id: None, }
}

///|
#derive(FromJson)
priv struct PromotionRequest {
  alias_name : String
  model_id : String
  version : String
  stage : @registry.RolloutStage
  actor : String
}

///|
#derive(FromJson)
priv struct RollbackRequest {
  alias_name : String
  actor : String
}

///|
#derive(FromJson)
priv struct ApprovalRequest {
  model_id : String
  version : String
}

///|
#derive(FromJson)
priv struct TokenIssueRequest {
  token_id : String
  secret : String
  expires_unix_ms : Int64
}

///|
#derive(FromJson)
priv struct EnrollmentRequest {
  node_id : String
  token_id : String
  secret : String
  node_auth_secret : String
  public_key_ref : String
}

///|
#derive(FromJson)
priv struct RotationRequest {
  node_id : String
  public_key_ref : String
  current_serial : Int64
}

///|
fn valid_public_key_ref(value : String) -> Bool {
  value != "" &&
  value.length() <= 512 &&
  !value.contains_char('\r') &&
  !value.contains_char('\n')
}

///|
#derive(FromJson)
priv struct CapacityRequest {
  instance_memory_mib : Int32
}

///|
#derive(FromJson)
priv struct VerificationRequest {
  kind : String
  subject : String
  signature_path : String?
  digest : String
  provenance_verified : Bool
}

///|
fn json_reply(status : Int32, value : Json) -> HttpReply {
  { status, body: value.stringify(), content_type: "application/json", }
}

///|
fn api_error(
  status : Int32,
  code : String,
  message : String,
  retryable : Bool,
) -> HttpReply {
  json_reply(status, {
    "error": { "code": code, "message": message, "retryable": retryable },
  })
}

///|
fn header(headers : Map[String, String], name : String) -> String? {
  let wanted = name.to_lower()
  for key, value in headers {
    if key.to_lower() == wanted {
      return Some(value)
    }
  }
  None
}

///|
fn bearer_authorized(headers : Map[String, String], expected : String) -> Bool {
  expected != "" &&
  header(headers, "Authorization") == Some("Bearer \{expected}")
}

///|
/// Resolves the authenticated operator identity from the bearer token through
/// the token → identity map, or returns `None` when the credential is absent
/// or unknown. Contract-document operator routes attribute every store
/// mutation and audit entry to the resolved identity.
async fn ApiService::account_session_authorization(
  self : ApiService,
  headers : Map[String, String],
  required_role : @account.AccountRole,
) -> @account.AccountAuthorization? {
  guard self.account_store is Some(accounts) &&
    bearer_secret(headers) is Some(secret) &&
    secret.has_prefix("lnxs_") else {
    return None
  }
  Some(accounts.authorize(secret, @async.now(), required_role~)) catch {
    _ => None
  }
}

///|
async fn ApiService::operator_identity(
  self : ApiService,
  headers : Map[String, String],
) -> String? {
  guard header(headers, "Authorization") is Some(value) &&
    value.has_prefix("Bearer ") else {
    return self
      .account_session_authorization(headers, PlatformOperator)
      .map(value => value.account.subject_ref)
  }
  match self.operator_tokens.get(value["Bearer ".length():].to_owned()) {
    Some(identity) => {
      let supplied = value["Bearer ".length():].to_owned()
      let operator_created = match self.account_store {
        Some(accounts) =>
          accounts
          .views()
          .any(account => @account.role_allows(account.roles, PlatformOperator))
        None => false
      }
      let bootstrap_retired = self.retire_bootstrap_operator_token &&
        supplied == self.operator_token &&
        operator_created
      if bootstrap_retired {
        None
      } else {
        Some(identity)
      }
    }
    None =>
      self
      .account_session_authorization(headers, PlatformOperator)
      .map(value => value.account.subject_ref)
  }
}

///|
/// All operator authorities use the same token-to-identity map. The default
/// constructor seeds the legacy token as `operator`, so existing deployments
/// remain compatible while multi-operator deployments gain one boundary.
async fn ApiService::operator_authorized(
  self : ApiService,
  headers : Map[String, String],
) -> Bool {
  self.operator_identity(headers) is Some(_)
}

///|
async fn ApiService::audit_authorized(
  self : ApiService,
  headers : Map[String, String],
) -> Bool {
  bearer_authorized(headers, self.audit_token) ||
  self.account_session_authorization(headers, AuditReader) is Some(_)
}

///|
async fn ApiService::enterprise_session_subject(
  self : ApiService,
  headers : Map[String, String],
) -> String? {
  self
  .account_session_authorization(headers, EnterpriseUser)
  .map(value => value.account.subject_ref)
}

///|
fn shared_node_authorized(
  headers : Map[String, String],
  expected_token : String,
  node_id : String,
) -> Bool {
  expected_token != "" &&
  header(headers, "Authorization") == Some("Node \{expected_token}") &&
  header(headers, "X-LunaNexa-Node-Id") == Some(node_id)
}

///|
fn node_credential(headers : Map[String, String]) -> String? {
  guard header(headers, "Authorization") is Some(value) &&
    value.has_prefix("Node ") else {
    return None
  }
  Some(value["Node ".length():].to_owned())
}

///|
async fn ApiService::node_authorized(
  self : ApiService,
  headers : Map[String, String],
  node_id : String,
) -> Bool {
  guard header(headers, "X-LunaNexa-Node-Id") == Some(node_id) &&
    node_credential(headers) is Some(credential) &&
    credential != "" else {
    return false
  }
  match self.enrollment {
    Some(enrollment) => enrollment.authorized(node_id, credential, @async.now())
    None => shared_node_authorized(headers, self.node_token, node_id)
  }
}

///|
fn digest_hex(value : String) -> String {
  @crypto.bytes_to_hex_string(@crypto.sha256(@utf8.encode(value)))
}

///|
fn idempotency_scope(request : @contracts.WorkloadEnvelope) -> String {
  digest_hex(
    "lunanexa.idempotency.v1|\{request.tenant_ref}|\{request.credential_scope}|\{request.idempotency_key}",
  )
}

///|
fn ephemeral_only(request : @contracts.WorkloadEnvelope) -> Bool {
  request.data_policy.retention is Ephemeral &&
  !request.data_policy.allow_cache &&
  !request.data_policy.allow_training_reuse
}

///|
async fn ApiService::next_audit(
  self : ApiService,
  actor : String,
  action : String,
  target : String,
  prior_state : String,
  next_state : String,
  result : String,
  receipt : String,
  now_unix_ms : Int64,
) -> @contracts.AuditEvent {
  let events = self.store.audit_events()
  let sequence = events.length() + 1
  let previous_hash = events
    .last()
    .map(event => event.event_hash)
    .unwrap_or("genesis")
  let material = "\{previous_hash}|\{sequence}|\{now_unix_ms}|\{actor}|\{action}|\{target}|\{prior_state}|\{next_state}|\{result}|\{receipt}"
  let event : @contracts.AuditEvent = {
    sequence: sequence.to_int64(),
    event_id: "audit:\{sequence}:\{digest_hex(material)}",
    timestamp_unix_ms: now_unix_ms,
    actor,
    policy_version: "policy-v1",
    action,
    target,
    prior_state,
    next_state,
    result,
    correlation_receipt: receipt,
    previous_hash,
    event_hash: "",
  }
  { ..event, event_hash: @store.audit_event_hash(event), }
}

///|
fn decode_assignment(body : String) -> @contracts.DesiredAssignment? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_heartbeat(body : String) -> @contracts.NodeHeartbeat? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_node_directive(body : String) -> @contracts.NodeDirective? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_workload(body : String) -> @contracts.WorkloadEnvelope? {
  try @contracts.decode_workload(body) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn label_values(labels : Map[String, String], name : String) -> Array[String] {
  match labels.get(name) {
    None => []
    Some(value) =>
      value.split(",").map(part => part.trim().to_owned()).collect()
  }
}

///|
fn numeric_label(
  labels : Map[String, String],
  name : String,
  fallback : Int32,
) -> Int32 {
  guard labels.get(name) is Some(value) else { return fallback }
  @string.parse_int64(value).to_int() catch {
    _ => fallback
  }
}

///|
fn data_classes(labels : Map[String, String]) -> Array[@contracts.DataClass] {
  let classes : Array[@contracts.DataClass] = []
  for value in label_values(labels, "lunanexa.data-classes") {
    match value {
      "Public" => classes.push(Public)
      "Internal" => classes.push(Internal)
      "Confidential" => classes.push(Confidential)
      "Restricted" => classes.push(Restricted)
      _ => ()
    }
  }
  classes
}

///|
fn scheduler_node(
  heartbeat : @contracts.NodeHeartbeat,
  now_unix_ms : Int64,
  heartbeat_timeout_ms : Int64,
  ready_models~ : Array[String]? = None,
) -> @scheduler.NodeSnapshot {
  let accelerators : Array[@contracts.AcceleratorInventory] = []
  for accelerator in heartbeat.inventory.accelerators {
    if accelerator.healthy {
      accelerators.push(accelerator)
    }
  }
  let mut memory_free_mib = 0
  for accelerator in accelerators {
    memory_free_mib += accelerator.memory_free_mib
  }
  let licensed_models = label_values(
    heartbeat.inventory.labels,
    "lunanexa.models",
  )
  {
    node_id: heartbeat.node_id,
    // The CX7 peer a node names, if any. Placement only admits a pair when the
    // two nodes name each other, so a node that overstates this gets nowhere.
    cx7_peer: label_values(
      heartbeat.inventory.labels,
      @contracts.cx7_peer_label,
    )
    .get(0)
    .unwrap_or(""),
    state: if now_unix_ms - heartbeat.timestamp_unix_ms > heartbeat_timeout_ms {
      Unreachable
    } else {
      heartbeat.state
    },
    architecture: accelerators
    .get(0)
    .map(value => value.architecture)
    .unwrap_or(""),
    memory_free_mib,
    runtimes: heartbeat.inventory.runtime_names,
    licensed_models,
    ready_models: ready_models.unwrap_or(licensed_models),
    allowed_data_classes: data_classes(heartbeat.inventory.labels),
    warm_models: label_values(
      heartbeat.inventory.labels,
      "lunanexa.warm-models",
    ),
    queue_depth: numeric_label(
      heartbeat.inventory.labels,
      "lunanexa.queue-depth",
      0,
    ),
    reliability_per_mille: numeric_label(
      heartbeat.inventory.labels,
      "lunanexa.reliability-per-mille",
      1000,
    ),
    accelerator_utilization_per_mille: numeric_label(
      heartbeat.inventory.labels,
      "lunanexa.accelerator-utilization-per-mille",
      0,
    ),
  }
}

///|
async fn ApiService::managed_scheduler_node(
  self : ApiService,
  heartbeat : @contracts.NodeHeartbeat,
  now_unix_ms : Int64,
  ready_models~ : Array[String]? = None,
) -> @scheduler.NodeSnapshot {
  let snapshot = scheduler_node(
    heartbeat,
    now_unix_ms,
    self.global_settings.control_timing.heartbeat_timeout_ms,
    ready_models~,
  )
  match self.exclusive_lease_store {
    Some(leases) if leases.node_blocks_managed_placement(heartbeat.node_id) =>
      { ..snapshot, state: Cordoned, }
    _ => snapshot
  }
}

///|
fn score_policy(
  settings : @settings.SchedulerPolicySettings,
) -> @scheduler.ScorePolicy {
  {
    version: "placement-v1",
    warm_model_weight: settings.warm_model_weight,
    headroom_weight: settings.headroom_weight,
    queue_weight: settings.queue_weight,
    reliability_weight: settings.reliability_weight,
    utilization_weight: settings.utilization_weight,
    validated_topology_profiles: [],
  }
}

///|
/// A request's maximum runtime is a safety ceiling, not an execution-time
/// prediction. Until a scheduling target carries a measured estimate, using
/// that ceiling as the estimate makes every generated OpenAI deadline
/// impossible after even one millisecond of admission work.
fn placement_runtime_estimate_ms(
  maximum_runtime_ms : Int64,
  measured_estimate_ms : Int64?,
) -> Int64 {
  match measured_estimate_ms {
    Some(value) => value.max(0L).min(maximum_runtime_ms)
    None => 0L
  }
}

///|
async fn ApiService::schedule_and_admit(
  self : ApiService,
  request : @contracts.WorkloadEnvelope,
  required_deployment_id : String?,
  authority? : @access.ApiAuthorization,
) -> (HttpReply?, Array[String]) {
  let now = @async.now()
  let event = match self.account_store {
    Some(accounts) => accounts.event_for_tenant(request.tenant_ref)
    None => None
  }
  let event_nodes = match event {
    Some(policy) => {
      if !policy.within_window(now) ||
        !policy.allowed_models.contains(request.model_selector) ||
        request.capability != TextGenerate ||
        !self.require_workspace_lease ||
        self.scheduler is None {
        return (
          Some(
            api_error(
              403, "EventScopeDenied", "request exceeds the event window or model scope",
              false,
            ),
          ),
          [],
        )
      }
      // Valid credentials with an oversized request are not an auth failure.
      // OpenAI clients classify 401/403 as an invalid key, hiding the remedy.
      if request.resource_ceiling.max_input_units > policy.input_budget() ||
        request.resource_ceiling.max_output_units > policy.output_budget() {
        return (
          Some(
            api_error(
              400,
              "TrialRequestBudgetExceeded",
              request_limit_message(
                request.resource_ceiling,
                policy.input_budget(),
                policy.output_budget(),
                "Trial",
              ),
              false,
            ),
          ),
          [],
        )
      }
      let ready = self.event_trial_ready_nodes(policy, now)
      if ready.is_empty() {
        return (
          Some(
            api_error(
              503, "EventCapacityNotReady", "no event replica is ready", true,
            ),
          ),
          [],
        )
      }
      ready
    }
    None => []
  }
  let (delivery, delivery_error) = match authority {
    Some(value) => self.delivery_binding(value)
    None => (None, None)
  }
  if delivery_error is Some(reply) {
    return (Some(reply), [])
  }
  let required_deployment_id = match delivery {
    Some(operation) =>
      match operation.model_service_id {
        Some(id) =>
          match self.delivery_store {
            Some(deliveries) if deliveries.model_service(id) is Some(_) =>
              Some(id)
            _ => Some(operation.operation_id)
          }
        None => Some(operation.operation_id)
      }
    None => required_deployment_id
  }
  let shared_trial = match authority {
    Some(value) =>
      self.shared_trial_authorized_key(value, request.model_selector)
    None => None
  }
  let budgets = self.global_settings.request_budgets
  if request.deadline_unix_ms > now + budgets.openai_max_deadline_ms ||
    request.resource_ceiling.max_runtime_ms > budgets.openai_max_deadline_ms ||
    request.resource_ceiling.max_input_units > budgets.openai_max_input_units ||
    request.resource_ceiling.max_output_units > budgets.openai_max_output_units ||
    request.resource_ceiling.max_accelerator_memory_mib >
    budgets.openai_max_accelerator_memory_mib {
    return (
      Some(
        api_error(
          400,
          "RequestBudgetExceeded",
          policy_limit_message(request, budgets, now),
          false,
        ),
      ),
      [],
    )
  }
  guard self.scheduler is Some(scheduler) else {
    return if delivery is Some(_) {
      (
        Some(
          api_error(
            503, "DeliveryUnavailable", "reserved placement is unavailable", true,
          ),
        ),
        [],
      )
    } else {
      (None, [])
    }
  }
  guard self.registry is Some(registry) else {
    return (
      Some(
        api_error(
          503, "RegistryUnavailable", "durable registry is unavailable", true,
        ),
      ),
      [],
    )
  }
  if event is Some(policy) &&
    (
      !self.event_text_routes.is_empty() ||
      !self.managed_event_operations(policy).is_empty()
    ) {
    return self.admit_external_event(
      request,
      policy,
      event_nodes,
      required_deployment_id,
      delivery is Some(_),
    )
  }
  if self.shared_trial_text_route is Some(route) &&
    request.model_selector == route.model_alias &&
    request.tenant_ref == route.tenant_ref &&
    request.capability == TextGenerate &&
    required_deployment_id is None &&
    delivery is None {
    guard shared_trial is Some(offering) &&
      offering.node_id == route.node_id &&
      self.shared_trial_node_online(offering.node_id, @async.now()) else {
      return (
        Some(
          api_error(
            403, "SharedTrialAccessDenied", "this model requires an active organization trial credential",
            false,
          ),
        ),
        [],
      )
    }
    let (ready, context) = self.external_route_observation(route)
    if !ready {
      return (
        Some(
          api_error(
            503, "SharedTrialModelUnavailable", "the shared trial model is not serving",
            true,
          ),
        ),
        [],
      )
    }
    if context_limit_reply(request.resource_ceiling.max_output_units, context)
      is Some(reply) {
      return (Some(reply), [])
    }
    return (None, [route.node_id])
  }
  // An externally operated text instance is not a managed Deployment. It is
  // admitted only for its exact approved alias while its live endpoint proves
  // both health and the pinned served model. Dedicated paid orders still need
  // their own Ready managed deployment.
  if self.external_text_route is Some(route) &&
    request.model_selector == route.model_alias &&
    request.tenant_ref == route.tenant_ref &&
    request.capability == TextGenerate &&
    required_deployment_id is None &&
    delivery is None {
    if !shared_trial_node_matches(shared_trial, route.node_id) {
      return (
        Some(
          api_error(
            503, "SharedTrialPlacementMismatch", "the shared model route is not on its trial machine",
            false,
          ),
        ),
        [],
      )
    }
    let (ready, context) = if route.assignment_backed {
      (true, None)
    } else {
      self.external_text_observation()
    }
    if !ready {
      return (
        Some(
          api_error(
            503, "ExternalModelUnavailable", "external model is not serving", true,
          ),
        ),
        [],
      )
    }
    if context_limit_reply(request.resource_ceiling.max_output_units, context)
      is Some(reply) {
      return (Some(reply), [])
    }
    return (None, [route.node_id])
  }
  guard registry.scheduling_target(
      request.model_selector,
      request.capability,
      adapter_image=self.runtime.image_digest(),
      lunaflux=self.runtime.uses_signed_lunaflux(),
    )
    is Some(target) else {
    return (
      Some(
        api_error(
          409, "NoPlacement", "model selector has no approved schedulable target",
          false,
        ),
      ),
      [],
    )
  }
  if required_deployment_id is Some(_) &&
    !self.runtime.uses_direct_node_routing() {
    return (
      Some(
        api_error(
          503, "DedicatedRoutingUnavailable", "the serving adapter cannot enforce dedicated deployment routing",
          false,
        ),
      ),
      [],
    )
  }
  if target.model.artifact.digest != self.runtime.artifact_digest() ||
    target.runtime.version != self.runtime.runtime_version() ||
    target.runtime.image_digest != self.runtime.image_digest() {
    return (
      Some(
        api_error(
          409, "NoPlacement", "approved target does not match the configured serving adapter",
          false,
        ),
      ),
      [],
    )
  }
  guard target.model.compatible_architectures
    .iter()
    .find_first(architecture => {
      self.runtime.allows_managed_target(
        target.runtime,
        request.model_selector,
        architecture,
      )
    })
    is Some(architecture) else {
    return (
      Some(
        api_error(
          409, "NoPlacement", "approved model has no compatible serving target",
          false,
        ),
      ),
      [],
    )
  }
  if target.model.minimum_memory_mib >
    request.resource_ceiling.max_accelerator_memory_mib {
    return (
      Some(
        api_error(
          409, "NoPlacement", "approved model exceeds the request accelerator-memory ceiling",
          false,
        ),
      ),
      [],
    )
  }
  let assignments = self.store.assignments()
  let flux_epoch = if target.runtime.name == "lunaflux" {
    self.store.controller_epoch()
  } else {
    0L
  }
  let nodes = [
    for heartbeat in self.store.heartbeats() if (
      event is None || event_nodes.contains(heartbeat.node_id)
    ) &&
    shared_trial_node_matches(shared_trial, heartbeat.node_id) => {
      let ready_models = if self.runtime.uses_direct_node_routing() {
        if self.runtime.has_node_endpoint(heartbeat.node_id) &&
          assignments.any(assignment => {
            assignment.node_id == heartbeat.node_id &&
            assignment.artifact.digest == target.model.artifact.digest &&
            self.runtime.allows_managed_assignment(
              assignment,
              request.model_selector,
              heartbeat,
              flux_epoch,
            ) &&
            assignment.runtime.name == target.runtime.name &&
            assignment.runtime.version == target.runtime.version &&
            assignment.runtime.image_digest == target.runtime.image_digest &&
            required_deployment_id.map_or(true, required => {
              assignment.deployment_id == required
            }) &&
            assignment.lease_expires_unix_ms > now &&
            heartbeat.running_deployments.any(deployment_id => {
              deployment_id == assignment.deployment_id
            })
          }) {
          [target.model_key]
        } else {
          []
        }
      } else {
        label_values(heartbeat.inventory.labels, "lunanexa.models")
      }
      self.managed_scheduler_node(
        heartbeat,
        now,
        ready_models=Some(ready_models),
      )
    }
  ]
  let requirements : @scheduler.PlacementRequirements = {
    workload_id: request.workload_id,
    model_key: target.model_key,
    architecture,
    // The request value is an upper safety ceiling, not memory demand. Once
    // the model is proven to fit below it, placement needs only the model's
    // approved minimum resident memory.
    memory_mib: target.model.minimum_memory_mib,
    runtime: target.runtime.name,
    data_class: request.data_policy.classification,
    deadline_unix_ms: request.deadline_unix_ms,
    now_unix_ms: now,
    estimated_runtime_ms: placement_runtime_estimate_ms(
      request.resource_ceiling.max_runtime_ms,
      None,
    ),
    multi_node: false,
    topology_profile: None,
  }
  let decision = match delivery {
    Some(operation) =>
      scheduler.place_reserved(
        nodes,
        requirements,
        score_policy(self.global_settings.scheduler),
        operation.reservation_id.unwrap(),
        operation.intent.tenant_id,
        now,
      )
    None =>
      scheduler.place(
        nodes,
        requirements,
        score_policy(self.global_settings.scheduler),
      )
  }
  guard decision.selected_node_id is Some(_) else {
    if event is Some(_) {
      return (
        Some(
          api_error(
            503, "EventCapacityNotReady", "no event replica satisfies this request",
            true,
          ),
        ),
        [],
      )
    }
    return (
      Some(
        json_reply(409, {
          "error": {
            "code": "NoPlacement",
            "message": "no node satisfies the workload requirements",
            "retryable": true,
          },
          "placement": decision,
        }),
      ),
      [],
    )
  }
  match scheduler.admit(request, now) {
    Rejected(reason~) => {
      if event is Some(_) {
        return (
          Some(
            api_error(
              if reason == WorkloadAlreadyActive {
                409
              } else {
                429
              },
              "EventAdmissionRejected",
              "event request admission was rejected; retry within the event limits",
              true,
            ),
          ),
          [],
        )
      }
      (
        Some(
          json_reply(if reason == WorkloadAlreadyActive { 409 } else { 429 }, {
            "error": {
              "code": "\{Repr(reason)}",
              "message": "workload admission was rejected",
              "retryable": reason == WorkloadAlreadyActive ||
              reason == QuotaExceeded ||
              reason == AdmissionCapacityExceeded,
            },
            "placement": decision,
          }),
        ),
        [],
      )
    }
    Accepted(_) => {
      let candidates = [
        for candidate in decision.candidates => candidate.node_id
      ]
      match event {
        Some(policy) =>
          match
            self.event_trial_router.reserve(
              request.workload_id,
              candidates,
              policy.per_node_concurrency,
            ) {
            Some(node) => (None, [node])
            None => {
              scheduler.complete(request.workload_id, 0L)
              (
                Some(
                  api_error(
                    429, "EventCapacityBusy", "event replicas are busy; retry shortly",
                    true,
                  ),
                ),
                [],
              )
            }
          }
        None => (None, candidates)
      }
    }
  }
}

///|
async fn ApiService::complete_admission(
  self : ApiService,
  workload_id : String,
  accelerator_ms : Int64,
) -> Unit {
  self.event_trial_router.release(workload_id)
  if self.scheduler is Some(scheduler) {
    scheduler.complete(workload_id, accelerator_ms)
  }
}

///|
fn retryable_runtime_error(error : Error) -> Bool {
  match error {
    @runtimes.RemoteRuntimeError::UpstreamRejected(status~, body=_) =>
      status >= 500
    @runtimes.RemoteRuntimeError::UpstreamFailed(code=_, retryable~) =>
      retryable
    @runtimes.RemoteRuntimeError::UnsupportedCapability
    | @runtimes.RemoteRuntimeError::InvalidUpstreamResponse(_)
    | @runtimes.RemoteRuntimeError::InsecureEndpoint(_)
    | @runtimes.RemoteRuntimeError::InvalidNodeRouting(_) => false
    _ => true
  }
}

///|
async fn ApiService::invoke_with_bounded_retry(
  self : ApiService,
  request : @contracts.WorkloadEnvelope,
  routing_nodes : Array[String],
  evidence : DispatchEvidence,
) -> (@runtimes.RuntimeInvocationResult, String) {
  if self.dispatch_text_route(request, routing_nodes, evidence) is Some(route) {
    let node = if route.runtime.uses_direct_node_routing() {
      route.node_id
    } else {
      ""
    }
    return (route.runtime.invoke_at(request, node), route.node_id)
  }
  let primary = routing_nodes.get(0).unwrap_or("")
  let alternate = routing_nodes.get(1).unwrap_or(primary)
  let primary_id = if primary == "" { "runtime-default" } else { primary }
  let alternate_id = if alternate == "" { "runtime-default" } else { alternate }
  try self.runtime.invoke_at(request, primary) catch {
    error => {
      if !retryable_runtime_error(error) ||
        !@scheduler.retry_allowed(
          request.idempotency_key,
          1,
          self.global_settings.scheduler.retry_attempts,
          true,
        ) {
        raise error
      }
      (self.runtime.invoke_at(request, alternate), alternate_id)
    }
  } noraise {
    result => (result, primary_id)
  }
}

///|
async fn ApiService::invoke_stream_with_bounded_retry(
  self : ApiService,
  request : @contracts.WorkloadEnvelope,
  routing_nodes : Array[String],
  evidence : DispatchEvidence,
  on_chunk : async (Json) -> Unit,
) -> (@runtimes.RuntimeInvocationResult, String) {
  if self.dispatch_text_route(request, routing_nodes, evidence) is Some(route) {
    let node = if route.runtime.uses_direct_node_routing() {
      route.node_id
    } else {
      ""
    }
    return (
      route.runtime.invoke_stream_at(request, node, on_chunk),
      route.node_id,
    )
  }
  let primary = routing_nodes.get(0).unwrap_or("")
  let alternate = routing_nodes.get(1).unwrap_or(primary)
  let primary_id = if primary == "" { "runtime-default" } else { primary }
  let alternate_id = if alternate == "" { "runtime-default" } else { alternate }
  let mut emitted = false
  try
    self.runtime.invoke_stream_at(request, primary, output => {
      emitted = true
      on_chunk(output)
    })
  catch {
    error => {
      if !retryable_runtime_error(error) ||
        !@scheduler.retry_allowed(
          request.idempotency_key,
          1,
          self.global_settings.scheduler.retry_attempts,
          !emitted,
        ) {
        raise error
      }
      (
        self.runtime.invoke_stream_at(request, alternate, output => {
          emitted = true
          on_chunk(output)
        }),
        alternate_id,
      )
    }
  } noraise {
    result => (result, primary_id)
  }
}

///|
fn decode_model(body : String) -> @contracts.ModelRecord? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_runtime_spec(body : String) -> @contracts.RuntimeSpec? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn valid_assignment_shape(
  assignment : @contracts.DesiredAssignment,
  now : Int64,
) -> Bool {
  @contracts.valid_identifier(assignment.assignment_id, maximum_length=96) &&
  @contracts.valid_identifier(assignment.deployment_id, maximum_length=96) &&
  @contracts.valid_identifier(assignment.node_id, maximum_length=128) &&
  assignment.generation > 0L &&
  assignment.controller_epoch > 0L &&
  assignment.lease_expires_unix_ms > now &&
  @contracts.valid_sha256_digest(assignment.artifact.digest) &&
  assignment.artifact.signature_ref != "" &&
  @contracts.valid_sha256_digest(assignment.runtime.image_digest) &&
  assignment.resources.accelerator_count > 0 &&
  assignment.resources.accelerator_memory_mib > 0 &&
  assignment.resources.cpu_millis > 0 &&
  assignment.resources.memory_mib > 0 &&
  assignment.network.allowed_egress.length() == 0 &&
  (
    !assignment.data_policy.allow_training_reuse ||
    assignment.data_policy.retention is EvaluationCapture(_)
  )
}

///|
fn decode_license(body : String) -> @registry.LicenseRecord? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_verification_request(body : String) -> VerificationRequest? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_evaluation(body : String) -> @registry.EvaluationRecord? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_promotion(body : String) -> PromotionRequest? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_rollback(body : String) -> RollbackRequest? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_approval(body : String) -> ApprovalRequest? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_token_issue(body : String) -> TokenIssueRequest? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_enrollment(body : String) -> EnrollmentRequest? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_rotation(body : String) -> RotationRequest? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_quota(body : String) -> @scheduler.TenantQuota? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_capacity(body : String) -> CapacityRequest? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_telemetry(body : String) -> @contracts.TelemetrySample? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
fn decode_benchmark(body : String) -> @telemetry.BenchmarkRun? {
  try @json.from_json(@json.parse(body)) catch {
    _ => None
  } noraise {
    value => Some(value)
  }
}

///|
async fn ApiService::operator_audit(
  self : ApiService,
  action : String,
  target : String,
  receipt : String,
) -> Unit {
  self.operator_audit_as("operator", action, target, receipt)
}

///|
/// Records an operator audit event under an explicit operator identity so
/// multi-operator consoles keep per-operator attribution.
async fn ApiService::operator_audit_as(
  self : ApiService,
  operator : String,
  action : String,
  target : String,
  receipt : String,
) -> Unit {
  self.with_audit_lock(() => {
    let event = self.next_audit(
      operator,
      action,
      target,
      "previous",
      "updated",
      "accepted",
      receipt,
      @async.now(),
    )
    self.store.append_audit(event)
  })
}

///|
async fn ApiService::operator_transition_audit(
  self : ApiService,
  action : String,
  target : String,
  prior_state : String,
  next_state : String,
  receipt : String,
) -> Unit {
  self.with_audit_lock(() => {
    let event = self.next_audit(
      "operator",
      action,
      target,
      prior_state,
      next_state,
      "accepted",
      receipt,
      @async.now(),
    )
    self.store.append_audit(event)
  })
}

///|
async fn ApiService::stop_assignment(
  self : ApiService,
  assignment_id : String,
) -> HttpReply {
  self.resource_mutex.acquire()
  defer self.resource_mutex.release()
  if assignment_id == "" || self.store.assignment(assignment_id) is None {
    return api_error(404, "NotFound", "desired assignment was not found", false)
  }
  if self.deployment_store is Some(store) &&
    store.service(assignment_id) is Some(instance) &&
    instance.owner.tenant_ref != "" &&
    instance.owner.reservation_id is None {
    return api_error(
      403, "OrganizationAdministratorRequired", "company administrator permission required",
      false,
    )
  }
  let receipt = "assignment-stop:\{assignment_id}:\{@async.now()}"
  self.retire_assignment_service(assignment_id)
  let removed = self.with_audit_lock(() => {
    let audit = self.next_audit(
      "operator",
      "assignment.stop",
      assignment_id,
      "desired",
      "stopped",
      "accepted",
      receipt,
      @async.now(),
    )
    self.store.commit_assignment_removal(assignment_id, audit)
  })
  if !removed {
    return api_error(409, "Conflict", "assignment changed before removal", true)
  }
  json_reply(202, { "accepted": true, "receipt": receipt })
}

///|
async fn ApiService::invoke_canonical_workload(
  self : ApiService,
  request : @contracts.WorkloadEnvelope,
  headers : Map[String, String],
  allow_asserted_subject : Bool,
  sync_trial~ : Bool = true,
) -> HttpReply {
  if !ephemeral_only(request) {
    return api_error(
      503, "RetentionUnavailable", "this deployment has no configured encrypted retention provider",
      false,
    )
  }
  let (workspace_error, reserved) = self.workspace_admit(
    headers,
    request,
    allow_asserted_subject,
    sync_trial~,
  )
  if workspace_error is Some(reply) {
    return reply
  }
  defer @async.protect_from_cancel(() => {
    self.release_workspace_admission(request, reserved)
  })
  let authority : @access.ApiAuthorization = if bearer_authorized(
      headers,
      self.inference_token,
    ) {
    {
      key_id: "static-inference-authority",
      tenant_ref: request.tenant_ref,
      subject_ref: "static-inference-subject",
      organization_id: header(headers, "x-lunanexa-organization").unwrap_or(
        "default-organization",
      ),
      project_id: header(headers, "x-lunanexa-project").unwrap_or(
        "default-project",
      ),
    }
  } else {
    match
      self.api_key_check(
        headers,
        Inference,
        Some(request.tenant_ref),
        Some(request.model_selector),
        !(self.require_workspace_lease && !reserved),
      ) {
      KeyAuthorized(value) => value
      KeyQuotaExceeded =>
        return api_error(
          429, "QuotaExceeded", "API key request quota is exhausted", false,
        )
      KeyDenied =>
        return api_error(
          401, "Unauthenticated", "valid tenant-scoped inference authority is required",
          false,
        )
    }
  }
  self.invoke_workload(request, authority)
}

///|
async fn ApiService::invoke_workload(
  self : ApiService,
  request : @contracts.WorkloadEnvelope,
  authority : @access.ApiAuthorization,
  openai_replay~ : Bool = false,
  evidence~ : DispatchEvidence = { revision: None, },
  hosted_headers? : Map[String, String],
) -> HttpReply {
  let (self, company_error) = self.company_inference_service(
    authority,
    request.model_selector,
  )
  if company_error is Some(reply) {
    return self.admission_rejection(request, reply, "service")
  }
  let hosted_model = self.is_hosted_model(request.model_selector)
  if hosted_model && !openai_replay {
    return api_error(404, "NotFound", "workload route was not found", false)
  }
  if !hosted_model &&
    self.inference_billing_preflight(
      authority,
      request.model_selector,
      @async.now(),
    )
    is Some(reply) {
    return reply
  }
  let idempotency_key = self.workload_result_key(request)
  guard self.claim_workload_result(idempotency_key) else {
    return workload_result_pending()
  }
  defer @async.protect_from_cancel(() => {
    self.release_workload_result(idempotency_key)
  })
  match self.cached_result(idempotency_key, openai_replay~) {
    Some(response) => {
      if self.bill_or_retry_reply(request, response, authority) is Some(reply) {
        return reply
      }
      return json_reply(
        200,
        topology_free_workload_response(response).to_json(),
      )
    }
    None => ()
  }
  match self.store.idempotent_result(idempotency_key) {
    Some(response) => {
      if self.bill_or_retry_reply(request, response, authority) is Some(reply) {
        return reply
      }
      return json_reply(
        200,
        topology_free_workload_response(response).to_json(),
      )
    }
    None => ()
  }
  let (admission_error, routing_nodes, hosted) = self.admit_workload_route(
    request, authority,
  )
  if admission_error is Some(reply) {
    return self.admission_rejection(request, reply, "admission")
  }
  defer @async.protect_from_cancel(() => {
    if hosted is Some(_) {
      self.release_hosted_api(request.workload_id)
    }
  })
  if hosted is Some(_) &&
    self.consume_hosted_api_quota(hosted_headers, request, authority)
    is Some(reply) {
    return reply
  }
  let hosted_terms = hosted.map(execution => execution.terms)
  let accepted = hosted.map_or(@async.now(), execution => {
    execution.admission.now_unix_ms
  })
  let mut started = 0L
  let (runtime_result, execution_node_id) = try
    @async.with_task_group(group => {
      self.active_mutex.acquire()
      if self.active.contains(request.workload_id) {
        self.active_mutex.release()
        raise Failure::Failure("duplicate active workload")
      }
      let task = group.spawn(() => {
        let queue_deadline = (request.deadline_unix_ms - accepted)
          .clamp(min=1L, max=86400000L)
          .to_int()
        @async.with_timeout(queue_deadline, () => {
          if self.execution_slots is Some(slots) {
            slots.acquire()
          }
          defer (if self.execution_slots is Some(slots) { slots.release() })
          started = @async.now()
          if self.scheduler is Some(scheduler) {
            scheduler.mark_started(request.workload_id, started)
          }
          @async.with_timeout(
            request.resource_ceiling.max_runtime_ms.to_int(),
            () => {
              match hosted {
                Some(execution) => (execution.runtime.invoke(request), "")
                None =>
                  self.invoke_with_bounded_retry(
                    request, routing_nodes, evidence,
                  )
              }
            },
          )
        })
      })
      self.active[request.workload_id] = task
      self.active_mutex.release()
      defer @async.protect_from_cancel(() => {
        self.active_mutex.acquire()
        defer self.active_mutex.release()
        ignore(self.active.remove(request.workload_id))
      })
      task.wait()
    })
  catch {
    error => {
      let completed = @async.now()
      let effective_started = if started == 0L { completed } else { started }
      let timed_out = error is @async.TimeoutError
      let cancelled = error is @async.WaitedTaskAlreadyCancelled
      let retryable = !timed_out && !cancelled && retryable_runtime_error(error)
      self.record_runtime_failure(
        error,
        request.workload_id,
        accepted,
        completed,
      )
      let receipt = if cancelled {
        "cancel:\{request.workload_id}:\{digest_hex(request.workload_id)}"
      } else if timed_out {
        "deadline:\{request.workload_id}:\{digest_hex(request.idempotency_key)}"
      } else {
        "failed:\{request.workload_id}:\{digest_hex(request.idempotency_key)}"
      }
      let response : @contracts.WorkloadResponse = {
        version: @contracts.contract_version,
        workload_id: request.workload_id,
        state: if cancelled {
          Cancelled
        } else {
          Failed
        },
        output: None,
        error: Some({
          code: if cancelled {
            CancelledByCaller
          } else if timed_out {
            DeadlineExceeded
          } else {
            RuntimeUnavailable
          },
          message: if cancelled {
            "workload cancelled by caller"
          } else if timed_out {
            "workload deadline or runtime ceiling was exceeded"
          } else {
            "the selected runtime could not complete the request · " +
            runtime_reference(request.workload_id)
          },
          retryable,
          correlation_receipt: receipt,
        }),
        usage: {
          input_units: 0,
          output_units: 0,
          accelerator_ms: if hosted is Some(_) {
            0L
          } else {
            completed - effective_started
          },
          queue_ms: effective_started - accepted,
        },
        artifact_digest: if hosted is Some(_) {
          ""
        } else {
          self.runtime.artifact_digest()
        },
        runtime_version: hosted.map_or(self.runtime.runtime_version(), value => {
          value.terms.offer_version
        }),
        execution_node_id: routing_nodes.get(0),
        timing: {
          accepted_unix_ms: accepted,
          started_unix_ms: effective_started,
          first_output_unix_ms: 0L,
          completed_unix_ms: completed,
        },
        retryable,
        audit_receipt: receipt,
      }
      self.with_audit_lock(() => {
        let audit = self.next_audit(
          "credential-scope:\{request.credential_scope}",
          if cancelled {
            "workload.cancel"
          } else if timed_out {
            "workload.deadline"
          } else {
            "workload.fail"
          },
          request.model_selector,
          evidence.dispatch_state(
            if started == 0L {
              "queued"
            } else {
              "running"
            },
          ),
          if cancelled {
            "cancelled"
          } else {
            "failed"
          },
          "accepted",
          receipt,
          completed,
        )
        self.store.commit_workload(
          idempotency_key,
          { ..response, output: None, },
          audit,
          hosted_terms?,
        )
      })
      self.cache_result(idempotency_key, response)
      if hosted is None {
        self.complete_admission(
          request.workload_id,
          completed - effective_started,
        )
      }
      self.record_client_timing(request, response, evidence)
      if self.bill_or_retry_reply(request, response, authority) is Some(reply) {
        return reply
      }
      return json_reply(
        200,
        topology_free_workload_response(response).to_json(),
      )
    }
  } noraise {
    value => value
  }
  let completed = @async.now()
  let effective_started = if started == 0L { accepted } else { started }
  let receipt = "workload:\{request.workload_id}:\{digest_hex(request.idempotency_key)}"
  let response : @contracts.WorkloadResponse = {
    version: @contracts.contract_version,
    workload_id: request.workload_id,
    state: Succeeded,
    output: Some(runtime_result.output),
    error: None,
    usage: {
      input_units: runtime_result.input_units,
      output_units: runtime_result.output_units,
      accelerator_ms: if hosted is Some(_) {
        0L
      } else {
        completed - effective_started
      },
      queue_ms: effective_started - accepted,
    },
    artifact_digest: runtime_result.artifact_digest,
    runtime_version: runtime_result.runtime_version,
    execution_node_id: if hosted is Some(_) {
      None
    } else {
      Some(execution_node_id)
    },
    timing: {
      accepted_unix_ms: accepted,
      started_unix_ms: effective_started,
      first_output_unix_ms: completed,
      completed_unix_ms: completed,
    },
    retryable: false,
    audit_receipt: receipt,
  }
  self.with_audit_lock(() => {
    let audit = self.next_audit(
      "credential-scope:\{request.credential_scope}",
      "workload.invoke",
      request.model_selector,
      evidence.dispatch_state("admitted"),
      "succeeded",
      "accepted",
      receipt,
      completed,
    )
    self.store.commit_workload(
      idempotency_key,
      { ..response, output: None, },
      audit,
      hosted_terms?,
    )
  })
  self.cache_result(idempotency_key, response)
  if hosted is None {
    self.complete_admission(request.workload_id, completed - effective_started)
  }
  self.record_client_timing(request, response, evidence)
  if self.bill_or_retry_reply(request, response, authority) is Some(reply) {
    return reply
  }
  json_reply(200, topology_free_workload_response(response).to_json())
}

///|
async fn send_stream_event(
  connection : @http.ServerConnection,
  event : @contracts.WorkloadStreamEvent,
) -> Unit {
  connection.write_string("data: \{event.to_json().stringify()}\n\n")
  connection.flush()
}

///|
priv struct OpenAiStreamContext {
  id : String
  model : String
  created_unix_seconds : Int64
  chunks : Array[Json]
  mut remaining_replay_units : Int32?
  mut tool_call_seen : Bool
}

///|
let stream_replay_entry_units = 2097152

///|
let stream_replay_total_units = 8388608

///|
priv struct StreamReplayPayload {
  output : Json
  native_has_chunks : Bool
  native_finish_reason : String?
  units : Int32
}

///|
priv struct StreamReplayCache {
  retained : Map[String, StreamReplayPayload]
  mut units : Int32
}

///|
fn StreamReplayCache::remove(self : Self, idempotency_key : String) -> Unit {
  if self.retained.remove_and_get(idempotency_key) is Some(payload) {
    self.units -= payload.units
  }
}

///|
fn StreamReplayCache::insert(
  self : Self,
  idempotency_key : String,
  payload : StreamReplayPayload,
) -> Unit {
  while self.units + payload.units > stream_replay_total_units {
    guard self.retained.keys().next() is Some(oldest) else { return }
    self.remove(oldest)
  }
  self.retained[idempotency_key] = payload
  self.units += payload.units
}

///|
fn StreamReplayPayload::native_output(self : Self) -> Json {
  let chunks = compatible_stream_chunks(Some(self.output))
  let text = StringBuilder()
  for chunk in chunks {
    if chunk is { "text_delta": String(value), .. } {
      text.write_string(value)
    }
  }
  let output : Map[String, Json] = {
    "output_text": Json::string(text.to_string()),
  }
  if self.native_has_chunks {
    output["chunks"] = Json::array(chunks)
  }
  if self.native_finish_reason is Some(reason) {
    output["finish_reason"] = Json::string(reason)
  }
  if self.output is { "cached_input_tokens": count, .. } {
    output["cached_input_tokens"] = count
  }
  Json::object(output)
}

///|
fn compatible_stream_delta(output : Json) -> Json {
  if output is { "reasoning_delta": String(text), .. } {
    return { "reasoning_content": text }
  }
  match output {
    Object(fields) =>
      match fields.get("text_delta") {
        Some(String(value)) => Json::object({ "content": Json::string(value) })
        _ =>
          match fields.get("tool_call_delta") {
            Some(value) => Json::object({ "tool_calls": Json::array([value]) })
            None =>
              Json::object({ "content": Json::string(output.stringify()) })
          }
      }
    String(value) => Json::object({ "content": Json::string(value) })
    value => Json::object({ "content": Json::string(value.stringify()) })
  }
}

///|
fn compatible_stream_chunks(output : Json?) -> Array[Json] {
  guard output is Some(Object(fields)) &&
    fields.get("chunks") is Some(Array(chunks)) else {
    return []
  }
  chunks
}

///|
fn compatible_replay_chunks(output : Json?) -> Array[Json] {
  if output is Some({ "chunks": Array(chunks), .. }) {
    return chunks
  }
  let (text, tools) = openai_chat_message_from_runtime(output)
  let chunks : Array[Json] = []
  if text != "" {
    chunks.push({ "text_delta": text })
  }
  for index, tool in tools {
    if tool is Object(fields) {
      let delta = fields.copy()
      delta["index"] = Json(index)
      chunks.push({ "tool_call_delta": Json::object(delta) })
    }
  }
  chunks
}

///|
fn compatible_stream_has_tool_calls(chunks : Array[Json]) -> Bool {
  chunks.any(chunk => {
    chunk is Object(fields) && fields.get("tool_call_delta") is Some(_)
  })
}

///|
priv struct StreamToolCall {
  mut id : String
  name : StringBuilder
  arguments : StringBuilder
}

///|
fn collect_stream_tool_calls(chunks : Array[Json]) -> Array[Json] {
  let calls : Map[Int32, StreamToolCall] = Map([])
  for chunk in chunks {
    guard chunk is { "tool_call_delta": Object(fields), .. } &&
      fields.get("index") is Some(Number(index, ..)) &&
      index >= 0.0 &&
      index <= 2147483647.0 &&
      index == index.round() else {
      continue
    }
    let call = calls.get_or_init(index.to_int(), () => {
      id: "",
      name: StringBuilder(),
      arguments: StringBuilder(),
    })
    if fields.get("id") is Some(String(id)) {
      call.id = id
    }
    if fields.get("function") is Some(Object(function)) {
      if function.get("name") is Some(String(name)) {
        call.name.write_string(name)
      }
      if function.get("arguments") is Some(String(arguments)) {
        call.arguments.write_string(arguments)
      }
    }
  }
  let indices = calls.keys().collect()
  indices.sort()
  [
    for index in indices => {
      let call = calls[index]
      {
        "id": if call.id == "" {
          "call-lunanexa-\{index}"
        } else {
          call.id
        },
        "type": "function",
        "function": {
          "name": call.name.to_string(),
          "arguments": call.arguments.to_string(),
        },
      }
    }
  ]
}

///|
fn compatible_stream_output(
  output : Json,
  context : OpenAiStreamContext,
) -> Json {
  let fields : Map[String, Json] = {
    "chunks": Json::array(context.chunks),
    "finish_reason": Json::string(
      compatible_finish_reason(Some(output), context.tool_call_seen),
    ),
  }
  if cache_usage_only(output) is Some({ "cached_input_tokens": count, .. }) {
    fields["cached_input_tokens"] = count
  }
  Json::object(fields)
}

///|
fn compatible_stream_chunk_payload(
  context : OpenAiStreamContext,
  delta : Json,
) -> String {
  let payload : Json = {
    "id": context.id,
    "object": "chat.completion.chunk",
    "created": Json::number(context.created_unix_seconds.to_double()),
    "model": context.model,
    "choices": [
      { "index": 0, "delta": delta, "finish_reason": Json((None : String?)) },
    ],
  }
  payload.stringify()
}

///|
async fn send_compatible_stream_event(
  connection : @http.ServerConnection,
  event : @contracts.WorkloadStreamEvent,
  openai : OpenAiStreamContext?,
  revision~ : String? = None,
) -> Unit {
  guard openai is Some(context) else {
    send_stream_event(connection, event)
    return
  }
  match event.kind {
    Chunk => {
      let delta = event.output
        .map(compatible_stream_delta)
        .unwrap_or(Json::object({}))
      if delta is { "tool_calls": _, .. } {
        context.tool_call_seen = true
      }
      let payload = compatible_stream_chunk_payload(context, delta)
      if context.remaining_replay_units is Some(remaining) &&
        event.output is Some(output) {
        if payload.length() <= remaining && context.chunks.length() < 16384 {
          context.chunks.push(output)
          context.remaining_replay_units = Some(remaining - payload.length())
        } else {
          context.chunks.clear()
          context.remaining_replay_units = None
        }
      }
      connection.write_string("data: \{payload}\n\n")
    }
    Completed => {
      let completed_output = match event.response {
        Some(response) => response.output
        None => None
      }
      let replay_chunks = if event.sequence == 1 {
        compatible_replay_chunks(completed_output)
      } else {
        []
      }
      for chunk in replay_chunks {
        let payload = compatible_stream_chunk_payload(
          context,
          compatible_stream_delta(chunk),
        )
        connection.write_string("data: \{payload}\n\n")
      }
      let receipt = event.response
        .map(response => response.audit_receipt)
        .unwrap_or("")
      let usage : Json = match event.response {
        Some(response) =>
          {
            "prompt_tokens": response.usage.input_units,
            "completion_tokens": response.usage.output_units,
            "total_tokens": response.usage.input_units +
            response.usage.output_units,
          }
        None => Json::null()
      }
      let completed_payload = with_release(
        {
          "id": context.id,
          "object": "chat.completion.chunk",
          "created": Json::number(context.created_unix_seconds.to_double()),
          "model": context.model,
          "choices": [
            {
              "index": 0,
              "delta": ({} : Json),
              "finish_reason": compatible_finish_reason(
                completed_output,
                compatible_stream_has_tool_calls(replay_chunks),
              ),
            },
          ],
          "lunanexa_receipt": receipt,
          "usage": usage,
        },
        revision,
      )
      if usage is Object(fields) &&
        completed_output is Some({ "cached_input_tokens": Number(n, ..), .. }) {
        fields["prompt_tokens_details"] = { "cached_tokens": Json(n) }
      }
      connection.write_string("data: \{completed_payload.stringify()}\n\n")
      connection.write_string("data: [DONE]\n\n")
    }
    Failed | Cancelled => {
      let error : Json = match event.response {
        Some(response) =>
          match response.error {
            Some(value) => value.to_json()
            None =>
              {
                "code": "RuntimeUnavailable",
                "message": "stream failed",
                "retryable": false,
              }
          }
        None =>
          {
            "code": "RuntimeUnavailable",
            "message": "stream failed",
            "retryable": false,
          }
      }
      let error_payload : Json = { "error": error }
      connection.write_string("data: \{error_payload.stringify()}\n\n")
      connection.write_string("data: [DONE]\n\n")
    }
  }
  connection.flush()
}

///|
async fn ApiService::stream_workload(
  self : ApiService,
  request : @contracts.WorkloadEnvelope,
  connection : @http.ServerConnection,
  authority : @access.ApiAuthorization,
  openai~ : OpenAiStreamContext? = None,
  received_unix_ms~ : Int64 = 0L,
  authorized_unix_ms~ : Int64 = 0L,
  hosted_headers? : Map[String, String],
) -> Unit {
  let stream_entered = @async.now()
  let (self, company_error) = self.company_inference_service(
    authority,
    request.model_selector,
  )
  if company_error is Some(reply) {
    send_listener_reply(
      connection,
      self.admission_rejection(request, reply, "service"),
    )
    return
  }
  let hosted_model = self.is_hosted_model(request.model_selector)
  if hosted_model && openai is None {
    send_listener_reply(
      connection,
      api_error(404, "NotFound", "workload route was not found", false),
    )
    return
  }
  if !hosted_model &&
    self.inference_billing_preflight(
      authority,
      request.model_selector,
      @async.now(),
    )
    is Some(reply) {
    connection.send_response(reply.status, reason(reply.status), extra_headers={
      "Content-Type": reply.content_type,
      "Cache-Control": "no-store",
    })
    connection.write_string(reply.body)
    connection.end_response()
    return
  }
  let idempotency_key = self.workload_result_key(request)
  guard self.claim_workload_result(idempotency_key) else {
    send_listener_reply(connection, workload_result_pending())
    return
  }
  defer @async.protect_from_cancel(() => {
    self.release_workload_result(idempotency_key)
  })
  let replay = match
    self.cached_result(idempotency_key, openai_replay=openai is Some(_)) {
    Some(response) => Some(response)
    None => self.store.idempotent_result(idempotency_key)
  }
  if replay is Some(response) {
    if self.bill_or_retry_reply(request, response, authority) is Some(reply) {
      connection.send_response(reply.status, reason(reply.status), extra_headers={
        "Content-Type": reply.content_type,
        "Cache-Control": "no-store",
      })
      connection.write_string(reply.body)
      connection.end_response()
      return
    }
    if openai is Some(_) &&
      response.state is Succeeded &&
      response.output is None {
      send_listener_reply(
        connection,
        api_error(
          409, "IdempotentStreamOutputUnavailable", "the original stream completed and its output is no longer available for replay",
          false,
        ),
      )
      return
    }
    let replay_headers : @http.Headers = {
      "Content-Type": "text/event-stream",
      "Cache-Control": "no-store",
      "X-Accel-Buffering": "no",
    }
    match
      hosted_headers.bind(h => @chatrelay.trace_id(header(h, "X-Moon-Trace-ID"))) {
      Some(trace_id) => replay_headers["X-Moon-Trace-ID"] = trace_id
      None => ()
    }
    connection.send_response(200, "OK", extra_headers=replay_headers)
    send_compatible_stream_event(
      connection,
      {
        workload_id: request.workload_id,
        sequence: 1,
        kind: match response.state {
          Succeeded => Completed
          Cancelled => Cancelled
          _ => Failed
        },
        output: None,
        response: Some(topology_free_workload_response(response)),
      },
      openai,
    )
    connection.end_response()
    return
  }
  let (admission_error, routing_nodes, hosted) = self.admit_workload_route(
    request, authority,
  )
  if admission_error is Some(reply) {
    send_listener_reply(
      connection,
      self.admission_rejection(request, reply, "admission"),
    )
    return
  }
  defer @async.protect_from_cancel(() => {
    if hosted is Some(_) {
      self.release_hosted_api(request.workload_id)
    }
  })
  if hosted is Some(_) &&
    self.consume_hosted_api_quota(hosted_headers, request, authority)
    is Some(reply) {
    send_listener_reply(connection, reply)
    return
  }
  let hosted_terms = hosted.map(execution => execution.terms)
  let stream_headers : @http.Headers = {
    "Content-Type": "text/event-stream",
    "Cache-Control": "no-store",
    "X-Accel-Buffering": "no",
  }
  match
    hosted_headers.bind(h => @chatrelay.trace_id(header(h, "X-Moon-Trace-ID"))) {
    Some(trace_id) => stream_headers["X-Moon-Trace-ID"] = trace_id
    None => ()
  }
  connection.send_response(200, "OK", extra_headers=stream_headers)
  let accepted = hosted.map_or(@async.now(), execution => {
    execution.admission.now_unix_ms
  })
  let evidence : DispatchEvidence = { revision: None, }
  let mut started = 0L
  let mut sequence = 0
  let mut first_output = 0L
  let (runtime_result, execution_node_id) = try
    @async.with_task_group(group => {
      self.active_mutex.acquire()
      if self.active.contains(request.workload_id) {
        self.active_mutex.release()
        raise Failure::Failure("duplicate active workload")
      }
      let task = group.spawn(() => {
        let queue_deadline = (request.deadline_unix_ms - accepted)
          .clamp(min=1L, max=86400000L)
          .to_int()
        @async.with_timeout(queue_deadline, () => {
          if self.execution_slots is Some(slots) {
            slots.acquire()
          }
          defer (if self.execution_slots is Some(slots) { slots.release() })
          started = @async.now()
          if self.scheduler is Some(scheduler) {
            scheduler.mark_started(request.workload_id, started)
          }
          @async.with_timeout(
            request.resource_ceiling.max_runtime_ms.to_int(),
            () => {
              let on_chunk = async fn(output : Json) {
                sequence += 1
                if first_output == 0L {
                  first_output = @async.now()
                }
                send_compatible_stream_event(
                  connection,
                  {
                    workload_id: request.workload_id,
                    sequence,
                    kind: Chunk,
                    output: Some(output),
                    response: None,
                  },
                  openai,
                )
              }
              match hosted {
                Some(execution) =>
                  (execution.runtime.invoke_stream(request, on_chunk), "")
                None =>
                  self.invoke_stream_with_bounded_retry(
                    request, routing_nodes, evidence, on_chunk,
                  )
              }
            },
          )
        })
      })
      self.active[request.workload_id] = task
      self.active_mutex.release()
      defer @async.protect_from_cancel(() => {
        self.active_mutex.acquire()
        defer self.active_mutex.release()
        ignore(self.active.remove(request.workload_id))
      })
      task.wait()
    })
  catch {
    error => {
      let completed = @async.now()
      let effective_started = if started == 0L { completed } else { started }
      let timed_out = error is @async.TimeoutError
      let cancelled = error is @async.WaitedTaskAlreadyCancelled
      let retryable = !timed_out && !cancelled && retryable_runtime_error(error)
      self.record_runtime_failure(
        error,
        request.workload_id,
        accepted,
        completed,
      )
      let receipt = if cancelled {
        "cancel:\{request.workload_id}:\{digest_hex(request.workload_id)}"
      } else if timed_out {
        "deadline:\{request.workload_id}:\{digest_hex(request.idempotency_key)}"
      } else {
        "failed:\{request.workload_id}:\{digest_hex(request.idempotency_key)}"
      }
      let response : @contracts.WorkloadResponse = {
        version: @contracts.contract_version,
        workload_id: request.workload_id,
        state: if cancelled {
          Cancelled
        } else {
          Failed
        },
        output: None,
        error: Some({
          code: if cancelled {
            CancelledByCaller
          } else if timed_out {
            DeadlineExceeded
          } else {
            RuntimeUnavailable
          },
          message: if cancelled {
            "workload cancelled by caller"
          } else if timed_out {
            "workload deadline or runtime ceiling was exceeded"
          } else {
            "the selected runtime could not complete the stream · " +
            runtime_reference(request.workload_id)
          },
          retryable,
          correlation_receipt: receipt,
        }),
        usage: {
          input_units: 0,
          output_units: 0,
          accelerator_ms: if hosted is Some(_) {
            0L
          } else {
            completed - effective_started
          },
          queue_ms: effective_started - accepted,
        },
        artifact_digest: if hosted is Some(_) {
          ""
        } else {
          self.runtime.artifact_digest()
        },
        runtime_version: hosted.map_or(self.runtime.runtime_version(), value => {
          value.terms.offer_version
        }),
        execution_node_id: routing_nodes.get(0),
        timing: {
          accepted_unix_ms: accepted,
          started_unix_ms: effective_started,
          first_output_unix_ms: first_output,
          completed_unix_ms: completed,
        },
        retryable,
        audit_receipt: receipt,
      }
      self.with_audit_lock(() => {
        let audit = self.next_audit(
          "credential-scope:\{request.credential_scope}",
          if cancelled {
            "workload.cancel"
          } else if timed_out {
            "workload.deadline"
          } else {
            "workload.fail"
          },
          request.model_selector,
          evidence.dispatch_state(
            if started == 0L {
              "queued"
            } else {
              "streaming"
            },
          ),
          if cancelled {
            "cancelled"
          } else {
            "failed"
          },
          "accepted",
          receipt,
          completed,
        )
        self.store.commit_workload(
          idempotency_key,
          response,
          audit,
          hosted_terms?,
        )
      })
      self.cache_result(idempotency_key, response)
      if hosted is None {
        self.complete_admission(
          request.workload_id,
          completed - effective_started,
        )
      }
      self.record_client_timing(request, response, evidence)
      if self.bill_or_retry_reply(request, response, authority) is Some(reply) {
        connection.write_string("data: \{reply.body}\n\n") catch {
          _ => ()
        }
        connection.end_response() catch {
          _ => ()
        }
        return
      }
      sequence += 1
      send_compatible_stream_event(
        connection,
        {
          workload_id: request.workload_id,
          sequence,
          kind: if cancelled {
            Cancelled
          } else {
            Failed
          },
          output: None,
          response: Some(topology_free_workload_response(response)),
        },
        openai,
      ) catch {
        _ => ()
      }
      connection.end_response() catch {
        _ => ()
      }
      return
    }
  } noraise {
    value => value
  }
  let completed = @async.now()
  let effective_started = if started == 0L { accepted } else { started }
  let receipt = "workload:\{request.workload_id}:\{digest_hex(request.idempotency_key)}"
  let response : @contracts.WorkloadResponse = {
    version: @contracts.contract_version,
    workload_id: request.workload_id,
    state: Succeeded,
    output: Some(runtime_result.output),
    error: None,
    usage: {
      input_units: runtime_result.input_units,
      output_units: runtime_result.output_units,
      accelerator_ms: if hosted is Some(_) {
        0L
      } else {
        completed - effective_started
      },
      queue_ms: effective_started - accepted,
    },
    artifact_digest: runtime_result.artifact_digest,
    runtime_version: runtime_result.runtime_version,
    execution_node_id: if hosted is Some(_) {
      None
    } else {
      Some(execution_node_id)
    },
    timing: {
      accepted_unix_ms: accepted,
      started_unix_ms: effective_started,
      first_output_unix_ms: first_output,
      completed_unix_ms: completed,
    },
    retryable: false,
    audit_receipt: receipt,
  }
  // The OpenAI replay cache keeps ordered deltas instead of a second copy of
  // the assembled answer. The durable receipt continues to omit output.
  let compatible_output = openai.map(context => {
    compatible_stream_output(runtime_result.output, context)
  })
  self.with_audit_lock(() => {
    let audit = self.next_audit(
      "credential-scope:\{request.credential_scope}",
      "workload.invoke.stream",
      request.model_selector,
      evidence.dispatch_state("streaming"),
      "succeeded",
      "accepted",
      receipt,
      completed,
    )
    self.store.commit_workload(
      idempotency_key,
      { ..response, output: None, },
      audit,
      hosted_terms?,
    )
  })
  self.record_client_timing(request, response, evidence)
  let receipt_committed = @async.now()
  if openai is Some(context) {
    let stream_replay = match
      (compatible_output, context.remaining_replay_units) {
      (Some(output), Some(remaining)) => {
        let native_finish_reason = match runtime_result.output {
          { "finish_reason": String(reason), .. } => Some(reason)
          _ => None
        }
        let units = (stream_replay_entry_units - remaining).max(128) +
          native_finish_reason.map_or(0, reason => reason.length())
        if units <= stream_replay_entry_units {
          Some({
            output,
            native_has_chunks: runtime_result.output
            is { "chunks": Array(_), .. },
            native_finish_reason,
            units,
          })
        } else {
          None
        }
      }
      _ => None
    }
    self.cache_result(
      idempotency_key,
      { ..response, output: None, },
      stream_replay~,
    )
  } else {
    self.cache_result(idempotency_key, response)
  }
  if hosted is None {
    self.complete_admission(request.workload_id, completed - effective_started)
  }
  let admission_released = @async.now()
  if self.bill_or_retry_reply(request, response, authority) is Some(reply) {
    connection.write_string("data: \{reply.body}\n\n")
    connection.end_response()
    return
  }
  self.record_benchmark_timing(request.workload_id, {
    "server_auth_ms": if received_unix_ms > 0L {
      authorized_unix_ms - received_unix_ms
    } else {
      0L
    },
    "server_admission_ms": accepted -
    (if authorized_unix_ms > 0L { authorized_unix_ms } else { stream_entered }),
    "server_queue_ms": effective_started - accepted,
    "server_runtime_ttft_ms": first_output - effective_started,
    "server_runtime_total_ms": completed - effective_started,
    "server_receipt_ms": receipt_committed - completed,
    "server_release_ms": admission_released - receipt_committed,
    "server_billing_ms": @async.now() - admission_released,
  })
  sequence += 1
  send_compatible_stream_event(
    connection,
    {
      workload_id: request.workload_id,
      sequence,
      kind: Completed,
      output: None,
      response: Some({
        ..topology_free_workload_response(response),
        output: match compatible_output {
          Some(_) => compatible_output
          None => cache_usage_only(runtime_result.output)
        },
      }),
    },
    openai,
    revision=evidence.revision,
  )
  connection.end_response()
}

///|
async fn ApiService::dispatch_with_transport(
  self : ApiService,
  verb : ApiMethod,
  path : String,
  headers : Map[String, String],
  body : String,
  allow_asserted_subject : Bool,
) -> HttpReply {
  if body.length() >
    self.global_settings.request_budgets.maximum_request_body_bytes {
    return api_error(
      413, "PayloadTooLarge", "request body exceeds the public contract limit", false,
    )
  }
  if path == "/v1/guide-diagnostics/aggregate" {
    return self.handle_guide_aggregate(verb, headers)
  }
  if path == "/v1/operator/inference-release" {
    return self.inference_release(verb, headers, body)
  }
  if verb == Get && path == "/v1/operator/inference-queue" {
    if !self.operator_authorized(headers) {
      return api_error(
        401, "Unauthenticated", "valid operator authority is required", false,
      )
    }
    return json_reply(200, self.chat_queue.operator_snapshot())
  }
  if path == "/v1/storage-nodes" {
    return self.handle_storage_nodes(verb, headers)
  }
  if path == "/v1/operator/hosted-api/offers" {
    return self.handle_hosted_api_operator_offers(verb, headers)
  }
  if path == "/v1/portal/self/hosted-api/offers" {
    return self.handle_hosted_api_customer_offers(
      verb, headers, allow_asserted_subject,
    )
  }
  // POST carries private search terms in the body. These are reads, including
  // during reconciliation; do not run them through the mutation fence.
  if operator_read_path(path) {
    return self.handle_operator_reads(verb, path, headers, body)
  }
  if verb != Get && !self.store.current_epoch_is_durable() {
    return api_error(
      409, "StaleControllerEpoch", "controller was fenced by a newer durable epoch",
      true,
    )
  }
  let reconciliation_write = verb != Get &&
    path != "/v1/nodes/heartbeat" &&
    path != "/v1/telemetry"
  if self.reconciliation_only && reconciliation_write {
    return api_error(
      503, "ReconciliationOnly", "controller mutations are disabled until recovery reconciliation is accepted",
      true,
    )
  }
  if deployment_management_path(path) {
    return self.handle_deployment_management(verb, path, headers, body)
  }
  if path == "/v1/operator/hosted-api/offers:state" {
    return self.handle_hosted_api_offer_state(verb, headers, body)
  }
  if model_source_path(path) {
    return self.handle_model_source(verb, path, headers, body)
  }
  if access_onboarding_path(path) {
    return self.handle_access_onboarding(verb, path, headers, body)
  }
  if path == "/v1/portal/self/trial/workloads" {
    if verb != Post {
      return api_error(
        405, "MethodNotAllowed", "trial invocation requires POST", false,
      )
    }
    return self.invoke_trial_session(headers, body)
  }
  if path == "/v1/portal/self/workbench" ||
    path == "/v1/portal/self/workbench/workloads" {
    return self.handle_company_workbench(verb, path, headers, body)
  }
  if account_path(path) {
    return self.handle_accounts(
      verb, path, headers, body, allow_asserted_subject,
    )
  }
  if access_management_path(path) {
    return self.handle_access_management(verb, path, headers, body)
  }
  if openai_compatibility_path(path) && !(verb == Post && path == "/v1/models") {
    return self.handle_openai_compatibility(verb, path, headers, body)
  }
  if path == "/v1/videos" || path.has_prefix("/v1/videos/") {
    return self.handle_media(verb, path, headers, body)
  }
  if path.has_prefix("/v1/media/operator/") {
    return self.handle_media_operator(verb, path, headers, body)
  }
  if client_handoff_path(path) {
    return self.handle_client_handoff(
      verb, path, headers, body, allow_asserted_subject,
    )
  }
  if external_text_control_path(path) {
    return self.handle_external_text_control(
      verb, path, headers, allow_asserted_subject,
    )
  }
  if model_services_path(path) {
    return self.handle_model_services(
      verb, path, headers, body, allow_asserted_subject,
    )
  }
  if machine_commerce_path(path) {
    return self.handle_machine_commerce(
      verb, path, headers, body, allow_asserted_subject,
    )
  }
  if delivery_path(path) {
    return self.handle_delivery(
      verb, path, headers, body, allow_asserted_subject,
    )
  }
  if resource_reservation_path(path) {
    return self.handle_resource_reservation(verb, path, headers, body)
  }
  if path == "/v1/model-pool" || path.has_prefix("/v1/model-pool:") {
    return self.handle_model_pool(verb, path, headers, body)
  }
  if undertaking_allocation_path(path) {
    return self.handle_undertaking_allocation(verb, headers, body)
  }
  if undertaking_member_workspace_path(path) {
    return self.handle_undertaking_member_workspace(
      verb, headers, allow_asserted_subject,
    )
  }
  if path.has_prefix("/v1/workspace-delivery/") {
    return self.handle_workspace_delivery(verb, path, headers, body)
  }
  if enterprise_portal_path(path) {
    return self.handle_enterprise_portal(
      verb, path, headers, body, allow_asserted_subject,
    )
  }
  if notification_path(path) {
    return self.handle_notifications(
      verb, path, headers, body, allow_asserted_subject,
    )
  }
  if customer_machine_access_path(path) {
    if credential_handoff_path(path) {
      return self.handle_credential_handoff(
        verb, path, headers, body, allow_asserted_subject,
      )
    }
    return self.handle_customer_machine_access(
      verb, path, headers, body, allow_asserted_subject,
    )
  }
  if credential_handoff_path(path) {
    return self.handle_credential_handoff(
      verb, path, headers, body, allow_asserted_subject,
    )
  }
  if exclusive_lease_management_path(path) {
    return self.handle_exclusive_lease_management(verb, path, headers, body)
  }
  if offline_commerce_path(path) {
    return self.handle_offline_commerce(
      verb, path, headers, body, allow_asserted_subject,
    )
  }
  if contract_document_path(path) {
    return self.handle_contract_documents(
      verb, path, headers, body, allow_asserted_subject,
    )
  }
  if contract_governance_path(path) {
    return self.handle_contract_governance(verb, path, headers, body)
  }
  if commercial_provider_adapter_path(path) {
    return self.handle_commercial_provider_adapter(verb, path, headers, body)
  }
  if commercial_management_path(path) {
    return self.handle_commercial_management(verb, path, headers, body)
  }
  if provider_callback_path(path) {
    return self.handle_provider_callback(verb, path, headers, body)
  }
  if technical_management_path(path) {
    return self.handle_technical_management(verb, path, headers, body)
  }
  match (verb, path) {
    (Get, "/health") =>
      json_reply(200, @contracts.health("control", self.version).to_json())
    (Get, "/ready") => {
      let ready = self.internal_component_ready()
      json_reply(if ready { 200 } else { 503 }, { "ready": ready })
    }
    (Get, "/version") =>
      json_reply(200, {
        "product": "LunaNexa",
        "version": self.version,
        "contract": @contracts.contract_version,
        "mode": if self.reconciliation_only {
          "reconciliation-only"
        } else {
          "active"
        },
      })
    (Get, "/v1/readiness") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      let readiness = self.management_readiness(@async.now())
      json_reply(
        if readiness.ready {
          200
        } else {
          503
        },
        ToJson::to_json(readiness),
      )
    }
    (Get, "/v1/settings/effective") => {
      if !self.operator_authorized(headers) &&
        self.enterprise_session_subject(headers) is None &&
        !bearer_authorized(headers, self.inference_token) &&
        self.api_key_authorization(headers, Inference, false) is None {
        return api_error(
          401, "Unauthenticated", "valid enterprise or operator authority is required",
          false,
        )
      }
      json_reply(
        200,
        @settings.public_settings_view(self.global_settings).to_json(),
      )
    }
    (Get, "/v1/settings/admin") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      json_reply(200, self.global_settings.to_json())
    }
    (Get, "/metrics") => {
      if !bearer_authorized(headers, self.monitoring_token) {
        return api_error(
          401, "Unauthenticated", "valid monitoring authority is required", false,
        )
      }
      let nodes = self.store.heartbeats()
      let assignments = self.store.assignments()
      let events = self.store.audit_events()
      let telemetry_samples = match self.telemetry {
        Some(telemetry) => telemetry.snapshot().samples.length()
        None => 0
      }
      let active_admissions = match self.scheduler {
        Some(scheduler) => scheduler.snapshot().active.length()
        None => 0
      }
      let (operational_counters_snapshot, operational_event_count) = match
        self.observability_store {
        Some(store) => store.metrics_snapshot()
        None => ([], 0)
      }
      let (
        pending_deliveries,
        dead_letter_deliveries,
        notification_worker_health,
      ) = match self.notification_store {
        Some(store) => store.delivery_metrics()
        None =>
          (
            0,
            0,
            {
              generation: 0L,
              last_heartbeat_unix_ms: None,
              last_attempt_unix_ms: None,
              last_success_unix_ms: None,
              last_failure_unix_ms: None,
              consecutive_failures: 0,
              last_error_code: None,
            },
          )
      }
      let notification_worker_heartbeat_age_seconds = notification_worker_health.last_heartbeat_unix_ms
        .map(value => (@async.now() - value).max(0L) / 1000L)
        .unwrap_or(1000000000L)
      let mut operational_counters = ""
      for counter in operational_counters_snapshot {
        operational_counters = operational_counters +
          "lunanexa_operational_events_total{event_code=\"\{counter.event_code}\",target_type=\"\{counter.target_type}\",outcome=\"\{counter.outcome}\",status_class=\"\{counter.status_class}\"} \{counter.value}\n"
      }
      let operational_latency = match self.observability_store {
        Some(store) => store.prometheus_latency_fragment()
        None => ""
      }
      {
        status: 200,
        content_type: "text/plain; version=0.0.4",
        body: "# TYPE lunanexa_nodes gauge\n" +
        "lunanexa_nodes \{nodes.length()}\n" +
        "# TYPE lunanexa_assignments gauge\n" +
        "lunanexa_assignments \{assignments.length()}\n" +
        "# TYPE lunanexa_audit_events counter\n" +
        "lunanexa_audit_events \{events.length()}\n" +
        "# TYPE lunanexa_active_admissions gauge\n" +
        "lunanexa_active_admissions \{active_admissions}\n" +
        "# TYPE lunanexa_telemetry_samples gauge\n" +
        "lunanexa_telemetry_samples \{telemetry_samples}\n" +
        "# TYPE lunanexa_notification_deliveries_pending gauge\n" +
        "lunanexa_notification_deliveries_pending \{pending_deliveries}\n" +
        "# TYPE lunanexa_notification_deliveries_dead_letter gauge\n" +
        "lunanexa_notification_deliveries_dead_letter \{dead_letter_deliveries}\n" +
        "# TYPE lunanexa_notification_worker_last_heartbeat_age_seconds gauge\n" +
        "lunanexa_notification_worker_last_heartbeat_age_seconds \{notification_worker_heartbeat_age_seconds}\n" +
        "# TYPE lunanexa_operational_event_history gauge\n" +
        "lunanexa_operational_event_history \{operational_event_count}\n" +
        "# TYPE lunanexa_operational_events_total counter\n" +
        operational_counters +
        operational_latency,
      }
    }
    (Get, "/v1/observability/readiness") => {
      if !bearer_authorized(headers, self.monitoring_token) &&
        !self.audit_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid monitoring or audit authority is required",
          false,
        )
      }
      match self.observability_readiness() {
        Some(readiness) => json_reply(200, readiness.to_json())
        None =>
          api_error(
            503, "ObservabilityUnavailable", "durable operational observability is unavailable",
            true,
          )
      }
    }
    (Post, "/v1/observability/export-proof") => {
      if self.external_export_proof_token == "" ||
        !bearer_authorized(headers, self.external_export_proof_token) {
        return api_error(
          401, "Unauthenticated", "valid export-proof authority is required", false,
        )
      }
      let proof : @observability.ExternalExportProof = @json.from_json(
        @json.parse(body),
      ) catch {
        _ =>
          return api_error(
            400, "InvalidRequest", "valid external export proof is required", false,
          )
      }
      json_reply(
        202,
        self.record_external_export_proof(proof, @async.now()).to_json(),
      ) catch {
        _ =>
          api_error(
            409, "ExportProofRejected", "external export proof was rejected", false,
          )
      }
    }
    (Get, "/v1/observability/events") => {
      if !bearer_authorized(headers, self.monitoring_token) &&
        !self.audit_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid monitoring or audit authority is required",
          false,
        )
      }
      let events = match self.observability_store {
        Some(store) => store.snapshot().events
        None => []
      }
      json_reply(200, Json(events))
    }
    (Get, "/v1/capabilities") => {
      if !bearer_authorized(headers, self.inference_token) &&
        self.api_key_authorization(headers, ModelList, false) is None {
        return api_error(
          401, "Unauthenticated", "valid inference authority is required", false,
        )
      }
      let selectors = match self.registry {
        Some(registry) =>
          [
            for alias_record in registry.snapshot().aliases => alias_record.name
          ]
        None => []
      }
      json_reply(200, {
        "contract_version": @contracts.contract_version,
        "capabilities": ["TextGenerate"],
        "selectors": selectors,
        "streaming": true,
        "cancellation": true,
        "retention_policies": ["Ephemeral"],
      })
    }
    (Get, "/v1/workspace") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.workspace_directory is Some(directory) else {
        return api_error(
          503, "WorkspaceUnavailable", "durable workspace state is unavailable",
          true,
        )
      }
      let snapshot = try directory.snapshot(@async.now()) catch {
        _ =>
          return api_error(
            503, "WorkspaceUnavailable", "durable workspace state could not be read",
            true,
          )
      } noraise {
        value => value
      }
      json_reply(200, snapshot.to_json())
    }
    (Get, "/v1/workspace/self") => {
      let subject_ref = match self.enterprise_session_subject(headers) {
        Some(subject) => Some(subject)
        None =>
          if bearer_authorized(headers, self.inference_token) {
            trusted_workspace_subject(headers, allow_asserted_subject)
          } else {
            None
          }
      }
      guard subject_ref is Some(subject_ref) else {
        return api_error(
          401, "Unauthenticated", "a verified auth-TLS identity or accepted loopback subject assertion is required",
          false,
        )
      }
      guard self.workspace_directory is Some(directory) else {
        return api_error(
          503, "WorkspaceUnavailable", "durable workspace state is unavailable",
          true,
        )
      }
      let view = try {
        self.sync_subject_trial_output(subject_ref, @async.now())
        directory.self_view(subject_ref, @async.now())
      } catch {
        _ =>
          return api_error(
            403, "WorkspaceAccessDenied", "the asserted workspace subject is not recognized",
            false,
          )
      } noraise {
        value => value
      }
      let allowed_models : Array[String] = []
      let now = @async.now()
      if view.authorized &&
        self.account_store is Some(accounts) &&
        accounts.active_trial_for_subject(subject_ref, now) is Some(trial) &&
        view.active_lease.map_or(false, lease => {
          lease.tenant_ref == trial.tenant_ref
        }) &&
        self.portal_store is Some(portal) &&
        portal.developer_membership(
          subject_ref,
          trial.tenant_ref,
          trial.organization_id,
        )
        is Some(_) {
        for model in trial.allowed_models {
          allowed_models.push(model)
        }
      }
      if view.authorized && view.active_lease is Some(lease) {
        for
          model in self.workspace_credential_model_aliases(
            lease.tenant_ref,
            subject_ref,
            now,
          ) {
          if !allowed_models.contains(model) {
            allowed_models.push(model)
          }
        }
      }
      let projection = view.to_json()
      guard projection is Object(fields) else {
        return api_error(
          500, "InvalidProjection", "workspace projection is unavailable", false,
        )
      }
      fields["allowed_models"] = Json(allowed_models)
      json_reply(200, projection)
    }
    (Post, "/v1/workspace/users") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.workspace_directory is Some(directory) else {
        return api_error(
          503, "WorkspaceUnavailable", "durable workspace state is unavailable",
          true,
        )
      }
      guard decode_workspace_user(body) is Some(user) else {
        return api_error(
          400, "InvalidRequest", "invalid workspace user record", false,
        )
      }
      let persisted = try {
        match user.state {
          UserInvited => directory.invite_user(user)
          UserActive => directory.create_user(user)
          UserSuspended | UserRevoked =>
            return api_error(
              400, "InvalidRequest", "a new workspace user must be invited or active",
              false,
            )
        }
      } catch {
        _ =>
          return api_error(
            409, "WorkspaceRejected", "workspace user creation was rejected", false,
          )
      } noraise {
        value => value
      }
      self.operator_audit(
        if persisted.state == UserInvited {
          "workspace.user.invite"
        } else {
          "workspace.user.create"
        },
        persisted.user_id,
        persisted.identity_receipt,
      )
      json_reply(201, persisted.to_json())
    }
    (Post, _) if path.has_prefix("/v1/workspace/users/") &&
      path.has_suffix(":activate") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      let prefix = "/v1/workspace/users/".length()
      let suffix = ":activate".length()
      let user_id = path[prefix:path.length() - suffix].to_owned()
      self.transition_workspace_user(
        user_id,
        UserActive,
        "workspace.user.activate",
      )
    }
    (Post, _) if path.has_prefix("/v1/workspace/users/") &&
      path.has_suffix(":suspend") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      let prefix = "/v1/workspace/users/".length()
      let suffix = ":suspend".length()
      let user_id = path[prefix:path.length() - suffix].to_owned()
      self.transition_workspace_user(
        user_id,
        UserSuspended,
        "workspace.user.suspend",
      )
    }
    (Post, _) if path.has_prefix("/v1/workspace/users/") &&
      path.has_suffix(":revoke") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      let prefix = "/v1/workspace/users/".length()
      let suffix = ":revoke".length()
      let user_id = path[prefix:path.length() - suffix].to_owned()
      self.transition_workspace_user(
        user_id,
        UserRevoked,
        "workspace.user.revoke",
      )
    }
    (Post, "/v1/workspace/access-grants") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.workspace_directory is Some(directory) else {
        return api_error(
          503, "WorkspaceUnavailable", "durable workspace state is unavailable",
          true,
        )
      }
      guard decode_workspace_access_grant(body) is Some(grant) else {
        return api_error(
          400, "InvalidRequest", "invalid workspace access grant", false,
        )
      }
      let persisted = try
        directory.issue_access_grant(grant, @async.now())
      catch {
        _ =>
          return api_error(
            409, "WorkspaceRejected", "workspace access grant was rejected", false,
          )
      } noraise {
        value => value
      }
      self.operator_audit(
        "workspace.access.issue",
        persisted.grant_id,
        persisted.policy_receipt,
      )
      json_reply(201, persisted.to_json())
    }
    (Post, "/v1/workspace/leases") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.workspace_directory is Some(directory) else {
        return api_error(
          503, "WorkspaceUnavailable", "durable workspace state is unavailable",
          true,
        )
      }
      guard decode_workspace_lease(body) is Some(lease) else {
        return api_error(
          400, "InvalidRequest", "invalid workspace lease", false,
        )
      }
      let persisted = try directory.issue_lease(lease, @async.now()) catch {
        _ =>
          return api_error(
            409, "WorkspaceRejected", "workspace lease creation was rejected", false,
          )
      } noraise {
        value => value
      }
      self.operator_audit(
        "workspace.lease.issue",
        persisted.lease_id,
        persisted.policy_receipt,
      )
      json_reply(201, persisted.to_json())
    }
    (Post, _) if path.has_prefix("/v1/workspace/access-grants/") &&
      path.has_suffix(":revoke") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.workspace_directory is Some(directory) else {
        return api_error(
          503, "WorkspaceUnavailable", "durable workspace state is unavailable",
          true,
        )
      }
      let prefix = "/v1/workspace/access-grants/".length()
      let suffix = ":revoke".length()
      let grant_id = path[prefix:path.length() - suffix].to_owned()
      if !@workspace.valid_identifier(grant_id) {
        return api_error(
          400, "InvalidRequest", "invalid workspace access grant identity", false,
        )
      }
      let persisted = try
        directory.revoke_access_grant(grant_id, @async.now())
      catch {
        _ =>
          return api_error(
            409, "WorkspaceRejected", "workspace access revocation was rejected",
            false,
          )
      } noraise {
        value => value
      }
      let receipt = "workspace-access-revoke:\{persisted.grant_id}:\{@async.now()}"
      self.operator_audit(
        "workspace.access.revoke",
        persisted.grant_id,
        receipt,
      )
      json_reply(200, { "access_grant": persisted, "receipt": receipt })
    }
    (Post, _) if path.has_prefix("/v1/workspace/leases/") &&
      path.has_suffix(":text-input-budget") => {
      let prefix = "/v1/workspace/leases/".length()
      let suffix = ":text-input-budget".length()
      self.update_workspace_text_input_budget(
        headers,
        path[prefix:path.length() - suffix].to_owned(),
        body,
      )
    }
    (Post, _) if path.has_prefix("/v1/workspace/leases/") &&
      path.has_suffix(":activate") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      let prefix = "/v1/workspace/leases/".length()
      let suffix = ":activate".length()
      let lease_id = path[prefix:path.length() - suffix].to_owned()
      self.activate_workspace_lease(lease_id)
    }
    (Post, _) if path.has_prefix("/v1/workspace/leases/") &&
      path.has_suffix(":end") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.workspace_directory is Some(directory) else {
        return api_error(
          503, "WorkspaceUnavailable", "durable workspace state is unavailable",
          true,
        )
      }
      let prefix = "/v1/workspace/leases/".length()
      let suffix = ":end".length()
      let lease_id = path[prefix:path.length() - suffix].to_owned()
      if !@workspace.valid_identifier(lease_id) {
        return api_error(
          400, "InvalidRequest", "invalid workspace lease identity", false,
        )
      }
      let persisted = try directory.revoke_lease(lease_id, @async.now()) catch {
        _ =>
          return api_error(
            409, "WorkspaceRejected", "workspace lease termination was rejected",
            false,
          )
      } noraise {
        value => value
      }
      let receipt = "workspace-lease-end:\{persisted.lease_id}:\{@async.now()}"
      self.operator_audit("workspace.lease.end", persisted.lease_id, receipt)
      json_reply(200, { "lease": persisted, "receipt": receipt })
    }
    (Get, "/v1/scheduler") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.scheduler is Some(scheduler) else {
        return api_error(
          503, "SchedulerUnavailable", "durable scheduler is unavailable", true,
        )
      }
      json_reply(200, scheduler.snapshot().to_json())
    }
    (Get, "/v1/recovery/plan") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      let desired = self.store.assignments()
      let heartbeats = self.store.heartbeats()
      let observed_assignment_ids = [
        for assignment in desired if heartbeats.any(heartbeat => {
          heartbeat.running_deployments.any(deployment_id => {
            deployment_id == assignment.deployment_id
          })
        }) => assignment.assignment_id
      ]
      let plan = @controller.recovery_plan(
        self.store.controller_epoch(),
        desired,
        observed_assignment_ids,
        @async.now(),
      )
      let actions = plan.actions.copy()
      let now = @async.now()
      for heartbeat in heartbeats {
        if @controller.node_unreachable(
            heartbeat.timestamp_unix_ms,
            now,
            self.global_settings.control_timing.heartbeat_timeout_ms,
          ) {
          actions.push(MarkNodeUnreachable(heartbeat.node_id))
        }
      }
      json_reply(200, { ..plan, actions, }.to_json())
    }
    (Put, "/v1/quotas") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.scheduler is Some(scheduler) else {
        return api_error(
          503, "SchedulerUnavailable", "durable scheduler is unavailable", true,
        )
      }
      guard decode_quota(body) is Some(quota) else {
        return api_error(400, "InvalidRequest", "invalid tenant quota", false)
      }
      try scheduler.set_quota(quota) catch {
        _ =>
          return api_error(
            400, "InvalidRequest", "tenant quota limits are invalid", false,
          )
      } noraise {
        _ => ()
      }
      let receipt = "quota:\{digest_hex(quota.tenant_ref)}"
      self.operator_audit("quota.update", quota.tenant_ref, receipt)
      json_reply(202, { "accepted": true, "receipt": receipt })
    }
    (Post, "/v1/capacity:forecast") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard decode_capacity(body) is Some(request) &&
        request.instance_memory_mib > 0 else {
        return api_error(
          400, "InvalidRequest", "positive instance memory is required", false,
        )
      }
      let now = @async.now()
      let nodes = [
        for heartbeat in self.store.heartbeats() => {
          self.managed_scheduler_node(heartbeat, now)
        }
      ]
      json_reply(
        200,
        @scheduler.forecast(nodes, request.instance_memory_mib).to_json(),
      )
    }
    (Put, "/v1/telemetry") => {
      guard decode_telemetry(body) is Some(sample) else {
        return api_error(
          400, "InvalidRequest", "invalid telemetry sample", false,
        )
      }
      if !self.node_authorized(headers, sample.node_id) {
        return api_error(
          401, "Unauthenticated", "valid node authority is required", false,
        )
      }
      guard self.telemetry is Some(telemetry) else {
        return api_error(
          503, "TelemetryUnavailable", "durable telemetry is unavailable", true,
        )
      }
      try telemetry.record_sample(sample) catch {
        _ =>
          return api_error(
            400, "InvalidRequest", "payload-shaped telemetry is forbidden", false,
          )
      } noraise {
        _ => ()
      }
      json_reply(202, { "accepted": true })
    }
    (Get, "/v1/telemetry") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.telemetry is Some(telemetry) else {
        return api_error(
          503, "TelemetryUnavailable", "durable telemetry is unavailable", true,
        )
      }
      json_reply(200, telemetry.snapshot().to_json())
    }
    (Post, "/v1/benchmarks") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.telemetry is Some(telemetry) else {
        return api_error(
          503, "TelemetryUnavailable", "durable telemetry is unavailable", true,
        )
      }
      guard decode_benchmark(body) is Some(run) else {
        return api_error(
          400, "InvalidRequest", "invalid benchmark evidence", false,
        )
      }
      let summary = try telemetry.record_benchmark(run) catch {
        _ =>
          return api_error(
            400, "InvalidRequest", "benchmark evidence is invalid", false,
          )
      } noraise {
        value => value
      }
      self.operator_audit(
        "benchmark.record",
        run.run_id,
        "benchmark:\{run.run_id}",
      )
      json_reply(201, summary.to_json())
    }
    (Get, "/v1/nodes") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      json_reply(200, Json(self.store.heartbeats()))
    }
    (Post, "/v1/enrollment/tokens") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.enrollment is Some(enrollment) else {
        return api_error(
          503, "EnrollmentUnavailable", "durable enrollment is unavailable", true,
        )
      }
      guard decode_token_issue(body) is Some(issue) else {
        return api_error(
          400, "InvalidRequest", "invalid bootstrap token request", false,
        )
      }
      let now = @async.now()
      if issue.token_id == "" ||
        issue.secret.length() < 20 ||
        issue.expires_unix_ms <= now ||
        issue.expires_unix_ms >
        now +
        self.global_settings.control_timing.bootstrap_token_max_lifetime_ms {
        return api_error(
          400, "InvalidRequest", "bootstrap token must be strong and expire within the administrator limit",
          false,
        )
      }
      let token = enrollment.issue_token(
        issue.token_id,
        issue.secret,
        issue.expires_unix_ms,
      )
      self.operator_audit(
        "node.bootstrap.issue",
        issue.token_id,
        "bootstrap:\{issue.token_id}",
      )
      json_reply(201, token.to_json())
    }
    (Post, "/v1/enrollment") => {
      guard self.enrollment is Some(enrollment) else {
        return api_error(
          503, "EnrollmentUnavailable", "durable enrollment is unavailable", true,
        )
      }
      guard decode_enrollment(body) is Some(request) else {
        return api_error(
          400, "InvalidRequest", "invalid enrollment request", false,
        )
      }
      if !@contracts.valid_identifier(request.node_id, maximum_length=128) ||
        request.node_auth_secret.length() < 20 ||
        !valid_public_key_ref(request.public_key_ref) {
        return api_error(
          400, "InvalidRequest", "node identity or authority is invalid", false,
        )
      }
      let certificate = try
        enrollment.enroll(
          request.node_id,
          request.token_id,
          request.secret,
          request.node_auth_secret,
          request.public_key_ref,
          @async.now(),
          certificate_lifetime_ms=self.global_settings.control_timing.node_certificate_lifetime_ms,
        )
      catch {
        _ =>
          return api_error(
            401, "Unauthenticated", "bootstrap authority was rejected", false,
          )
      } noraise {
        value => value
      }
      self.operator_audit(
        "node.enroll",
        request.node_id,
        "enrollment:\{request.node_id}:\{certificate.serial}",
      )
      json_reply(201, certificate.to_json())
    }
    (Post, "/v1/enrollment/rotate") => {
      guard self.enrollment is Some(enrollment) else {
        return api_error(
          503, "EnrollmentUnavailable", "durable enrollment is unavailable", true,
        )
      }
      guard decode_rotation(body) is Some(request) else {
        return api_error(
          400, "InvalidRequest", "invalid rotation request", false,
        )
      }
      guard header(headers, "X-LunaNexa-Node-Id") == Some(request.node_id) &&
        node_credential(headers) is Some(credential) &&
        credential != "" else {
        return api_error(
          401, "Unauthenticated", "valid node authority is required", false,
        )
      }
      if !valid_public_key_ref(request.public_key_ref) ||
        request.current_serial <= 0L {
        return api_error(
          400, "InvalidRequest", "certificate rotation request is invalid", false,
        )
      }
      let certificate = try
        enrollment.renew(
          request.node_id,
          credential,
          request.public_key_ref,
          request.current_serial,
          @async.now(),
          certificate_lifetime_ms=self.global_settings.control_timing.node_certificate_lifetime_ms,
          renewal_grace_ms=86400000L,
        )
      catch {
        _ =>
          return api_error(
            401, "Unauthenticated", "certificate rotation was rejected", false,
          )
      } noraise {
        value => value
      }
      self.operator_audit(
        "node.certificate.rotate",
        request.node_id,
        "rotation:\{request.node_id}:\{certificate.serial}",
      )
      json_reply(200, certificate.to_json())
    }
    (Post, "/v1/nodes/runtime-terminations") =>
      self.accept_runtime_terminations(headers, body)
    (Put, "/v1/nodes/heartbeat") => {
      guard decode_heartbeat(body) is Some(heartbeat) else {
        return api_error(400, "InvalidRequest", "invalid node heartbeat", false)
      }
      if !@contracts.valid_identifier(heartbeat.node_id, maximum_length=128) {
        return api_error(400, "InvalidRequest", "invalid node identity", false)
      }
      let credential = node_credential(headers).unwrap_or("")
      if !self.node_authorized(headers, heartbeat.node_id) ||
        heartbeat.signature != @node.heartbeat_signature(heartbeat, credential) {
        return api_error(
          401, "Unauthenticated", "valid node authority is required", false,
        )
      }
      let now = @async.now()
      if heartbeat.timestamp_unix_ms <
        now - self.global_settings.control_timing.heartbeat_replay_window_ms ||
        heartbeat.timestamp_unix_ms >
        now + self.global_settings.control_timing.heartbeat_replay_window_ms {
        return api_error(
          409, "StaleGeneration", "heartbeat timestamp is outside the replay window",
          false,
        )
      }
      let mut previous : @contracts.NodeHeartbeat? = None
      for current in self.store.heartbeats() {
        if current.node_id == heartbeat.node_id {
          previous = Some(current)
        }
      }
      if previous is Some(current) &&
        (
          heartbeat.timestamp_unix_ms <= current.timestamp_unix_ms ||
          heartbeat.observed_generation < current.observed_generation ||
          heartbeat.controller_epoch < current.controller_epoch
        ) {
        return api_error(
          409, "StaleGeneration", "heartbeat replay was rejected", false,
        )
      }
      if !self.heartbeat_runtime_endpoints_valid(heartbeat, now) {
        return api_error(
          409, "InvalidRuntimeEndpoint", "runtime endpoint does not match current node assignments",
          false,
        )
      }
      self.store.put_heartbeat(heartbeat)
      self.refresh_node_health_notifications(now)
      self.refresh_deployment_operations()
      json_reply(202, { "accepted": true, "node_id": heartbeat.node_id })
    }
    (Post, _) if path.has_prefix("/v1/nodes/") &&
      path.has_suffix("/exclusive-lease:observe") => {
      let prefix = "/v1/nodes/".length()
      let suffix = "/exclusive-lease:observe".length()
      let node_id = path[prefix:path.length() - suffix].to_owned()
      self.observe_node_lease_action(node_id, headers, body)
    }
    (Put, "/v1/nodes/directive") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard decode_node_directive(body) is Some(directive) else {
        return api_error(400, "InvalidRequest", "invalid node directive", false)
      }
      if !@contracts.valid_identifier(directive.node_id, maximum_length=128) ||
        directive.generation <= 0L ||
        directive.receipt == "" ||
        !(directive.desired_state == Active ||
        directive.desired_state == Cordoned ||
        directive.desired_state == Draining) {
        return api_error(
          400, "InvalidRequest", "node directive state or generation is invalid",
          false,
        )
      }
      if self.store.node_directive(directive.node_id) is Some(current) &&
        directive.generation <= current.generation {
        return api_error(
          409, "StaleGeneration", "node directive generation is stale", false,
        )
      }
      self.with_audit_lock(() => {
        let audit = self.next_audit(
          "operator",
          "node.state",
          directive.node_id,
          "previous",
          "\{Repr(directive.desired_state)}",
          "accepted",
          directive.receipt,
          @async.now(),
        )
        self.store.commit_node_directive(directive, audit)
      })
      json_reply(202, { "accepted": true, "receipt": directive.receipt })
    }
    (Get, _) if path.has_prefix("/v1/nodes/") && path.has_suffix("/directive") => {
      let prefix = "/v1/nodes/".length()
      let suffix = "/directive".length()
      let node_id = path[prefix:path.length() - suffix].to_owned()
      if !self.node_authorized(headers, node_id) {
        return api_error(
          401, "Unauthenticated", "valid node authority is required", false,
        )
      }
      match self.store.node_directive(node_id) {
        Some(directive) => json_reply(200, directive.to_json())
        None =>
          api_error(404, "NotFound", "node directive was not found", false)
      }
    }
    (Get, _) if path.has_prefix("/v1/nodes/") &&
      path.has_suffix("/exclusive-lease") => {
      let prefix = "/v1/nodes/".length()
      let suffix = "/exclusive-lease".length()
      let node_id = path[prefix:path.length() - suffix].to_owned()
      if !@contracts.valid_identifier(node_id, maximum_length=128) ||
        !self.node_authorized(headers, node_id) {
        return api_error(
          401, "Unauthenticated", "valid node authority is required", false,
        )
      }
      guard self.exclusive_lease_store is Some(leases) else {
        return api_error(
          503, "ExclusiveLeaseUnavailable", "exclusive lease authority is unavailable",
          true,
        )
      }
      self.reconcile_expired_exclusive_leases()
      match leases.lease_for_node(node_id) {
        Some(lease) => {
          if exclusive_lease_offers_access(lease) &&
            !self.exclusive_lease_has_portal_authority(lease) {
            return api_error(
              404, "NotFound", "node has no exclusive lease", false,
            )
          }
          let reconciled = self.begin_exclusive_provisioning_if_drained(
            lease,
            portal_approval_verified=true,
          )
          let credential = node_credential(headers).unwrap_or("")
          json_reply(
            200,
            @nodelease.node_transport_lease_with_helper_authorizations(
              reconciled,
              node_id,
              credential,
              self.lease_helper_receipt_secret,
              @async.now(),
            ).to_json(),
          )
        }
        None => api_error(404, "NotFound", "node has no exclusive lease", false)
      }
    }
    (Get, "/v1/assignments") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      json_reply(200, Json(self.store.assignments()))
    }
    (Get, _) if path.has_prefix("/v1/nodes/") && path.has_suffix("/assignments") => {
      let prefix = "/v1/nodes/".length()
      let suffix = "/assignments".length()
      let node_id = path[prefix:path.length() - suffix].to_owned()
      if !self.node_authorized(headers, node_id) {
        return api_error(
          401, "Unauthenticated", "valid node authority is required", false,
        )
      }
      let now = @async.now()
      let node_assignments = self.store
        .assignments()
        .filter(assignment => {
          assignment.node_id == node_id &&
          assignment.lease_expires_unix_ms > now
        })
      json_reply(
        200,
        Json(node_assignments_for_reconciliation(node_assignments)),
      )
    }
    (Put, "/v1/assignments") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard decode_assignment(body) is Some(assignment) else {
        return api_error(
          400, "InvalidRequest", "invalid desired assignment", false,
        )
      }
      if assignment.signature != "" {
        return api_error(
          400, "InvalidRequest", "operators submit unsigned desired state; the controller owns assignment signing",
          false,
        )
      }
      if self.assignment_signing_secret == "" {
        return api_error(
          503, "SignerUnavailable", "assignment signing authority is unavailable",
          true,
        )
      }
      let now = @async.now()
      if !valid_assignment_shape(assignment, now) {
        return api_error(
          400, "InvalidRequest", "assignment security, resource, or lease constraints are invalid",
          false,
        )
      }
      if !self.lunaflux_placement_allowed(assignment, now) {
        return api_error(
          409, "NoPlacement", "runtime placement does not match an approved node route",
          false,
        )
      }
      if self.exclusive_lease_store is Some(leases) &&
        leases.node_blocks_managed_placement(assignment.node_id) {
        return api_error(
          409, "NodeExclusiveLease", "node is reserved for an exclusive lease", false,
        )
      }
      if self.scheduler is Some(scheduler) &&
        scheduler.node_is_reserved(assignment.node_id) {
        return api_error(
          409, "NodeReserved", "node belongs to an exclusive delivery", false,
        )
      }
      let signed_assignment = {
        ..assignment,
        signature: @node.assignment_signature(
          assignment,
          self.assignment_signing_secret,
        ),
      }
      if signed_assignment.controller_epoch != self.store.controller_epoch() {
        return api_error(
          409, "StaleControllerEpoch", "assignment controller epoch is not current",
          false,
        )
      }
      if self.store.assignment(signed_assignment.assignment_id) is Some(current) &&
        signed_assignment.generation <= current.generation {
        return api_error(
          409, "StaleGeneration", "assignment generation is stale", false,
        )
      }
      guard self.registry is Some(registry) else {
        return api_error(
          503, "RegistryUnavailable", "durable registry is unavailable", true,
        )
      }
      if !registry.deployment_allowed(
          signed_assignment.artifact.digest,
          signed_assignment.runtime,
        ) {
        return api_error(
          409, "RegistryRejected", "artifact or runtime is not approved for deployment",
          false,
        )
      }
      let receipt = "assignment:\{signed_assignment.assignment_id}:\{signed_assignment.generation}"
      self.publish_planned_assignment(
        assignment,
        actor=self.operator_identity(headers).unwrap_or("operator"),
      ) catch {
        _ =>
          return api_error(
            409, "ResourceConflict", "node belongs to another model service allocation",
            false,
          )
      }
      json_reply(202, { "accepted": true, "receipt": receipt })
    }
    (Delete, _) if path.has_prefix("/v1/assignments/") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      let assignment_id = path["/v1/assignments/".length():].to_owned()
      self.stop_assignment(assignment_id)
    }
    (Post, _) if path.has_prefix("/v1/assignments/") && path.has_suffix("/stop") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      let prefix = "/v1/assignments/".length()
      let suffix = "/stop".length()
      let assignment_id = path[prefix:path.length() - suffix].to_owned()
      self.stop_assignment(assignment_id)
    }
    (Get, "/v1/registry") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.registry is Some(registry) else {
        return api_error(
          503, "RegistryUnavailable", "durable registry is unavailable", true,
        )
      }
      json_reply(200, registry.snapshot().to_json())
    }
    (Post, "/v1/models") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.registry is Some(registry) else {
        return api_error(
          503, "RegistryUnavailable", "durable registry is unavailable", true,
        )
      }
      guard decode_model(body) is Some(model) else {
        return api_error(400, "InvalidRequest", "invalid model record", false)
      }
      try registry.register_model(model) catch {
        _ =>
          return api_error(
            409, "RegistryRejected", "model registration was rejected", false,
          )
      } noraise {
        _ => ()
      }
      let receipt = "model:\{model.model_id}:\{model.version}"
      self.operator_audit("model.register", model.model_id, receipt)
      json_reply(202, { "accepted": true, "receipt": receipt })
    }
    (Post, "/v1/runtimes") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.registry is Some(registry) else {
        return api_error(
          503, "RegistryUnavailable", "durable registry is unavailable", true,
        )
      }
      guard decode_runtime_spec(body) is Some(runtime) else {
        return api_error(
          400, "InvalidRequest", "invalid runtime specification", false,
        )
      }
      try registry.register_runtime(runtime) catch {
        _ =>
          return api_error(
            409, "RegistryRejected", "runtime registration was rejected", false,
          )
      } noraise {
        _ => ()
      }
      let receipt = "runtime:\{runtime.name}:\{runtime.version}"
      self.operator_audit("runtime.register", runtime.name, receipt)
      json_reply(202, { "accepted": true, "receipt": receipt })
    }
    (Post, "/v1/licenses") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.registry is Some(registry) else {
        return api_error(
          503, "RegistryUnavailable", "durable registry is unavailable", true,
        )
      }
      guard decode_license(body) is Some(license) else {
        return api_error(400, "InvalidRequest", "invalid license record", false)
      }
      try registry.record_license(license) catch {
        _ =>
          return api_error(
            400, "RegistryRejected", "license metadata was rejected", false,
          )
      } noraise {
        _ => ()
      }
      let receipt = "license:\{license.license_id}"
      self.operator_audit("license.record", license.model_id, receipt)
      json_reply(202, { "accepted": true, "receipt": receipt })
    }
    (Post, "/v1/verifications") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.registry is Some(registry) else {
        return api_error(
          503, "RegistryUnavailable", "durable registry is unavailable", true,
        )
      }
      guard decode_verification_request(body) is Some(request) else {
        return api_error(
          400, "InvalidRequest", "invalid signature verification request", false,
        )
      }
      if request.kind == "managed-revision" {
        guard self.managed_revision_attestation(request.subject, request.digest) else {
          return api_error(
            409, "SignatureRejected", "the managed revision did not attest to that digest",
            false,
          )
        }
        let verification : @registry.ArtifactVerification = {
          digest: request.digest,
          signature_verified: true,
          provenance_verified: request.provenance_verified,
          verified_unix_ms: @async.now(),
          verifier: "modelstore-manifest:\{request.subject}",
        }
        try registry.record_verification(verification) catch {
          _ =>
            return api_error(
              400, "RegistryRejected", "verification metadata was rejected", false,
            )
        } noraise {
          _ => ()
        }
        let receipt = "verification:\{verification.digest}"
        self.operator_audit("artifact.verify", verification.digest, receipt)
        return json_reply(202, { "accepted": true, "receipt": receipt })
      }
      guard self.signature_verifier is Some(verifier) else {
        return api_error(
          503, "VerifierUnavailable", "the configured signature verifier is unavailable",
          true,
        )
      }
      let verification_receipt = try {
        if request.kind == "image" {
          verifier.verify_image(request.subject, request.digest)
        } else if request.kind == "blob" &&
          request.signature_path is Some(signature_path) {
          verifier.verify_blob(request.subject, signature_path, request.digest)
        } else {
          return api_error(
            400, "InvalidRequest", "verification kind or signature path is invalid",
            false,
          )
        }
      } catch {
        _ =>
          return api_error(
            409, "SignatureRejected", "signature verification failed", false,
          )
      } noraise {
        value => value
      }
      let verification : @registry.ArtifactVerification = {
        digest: verification_receipt.digest,
        signature_verified: verification_receipt.verified,
        provenance_verified: request.provenance_verified,
        verified_unix_ms: @async.now(),
        verifier: verification_receipt.verifier,
      }
      try registry.record_verification(verification) catch {
        _ =>
          return api_error(
            400, "RegistryRejected", "verification metadata was rejected", false,
          )
      } noraise {
        _ => ()
      }
      let receipt = "verification:\{verification.digest}"
      self.operator_audit("artifact.verify", verification.digest, receipt)
      json_reply(202, { "accepted": true, "receipt": receipt })
    }
    (Post, "/v1/evaluations") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.registry is Some(registry) else {
        return api_error(
          503, "RegistryUnavailable", "durable registry is unavailable", true,
        )
      }
      guard decode_evaluation(body) is Some(evaluation) else {
        return api_error(
          400, "InvalidRequest", "invalid evaluation record", false,
        )
      }
      try registry.record_evaluation(evaluation) catch {
        _ =>
          return api_error(
            400, "RegistryRejected", "evaluation metadata was rejected", false,
          )
      } noraise {
        _ => ()
      }
      let receipt = "evaluation:\{evaluation.evaluation_id}"
      self.operator_audit("model.evaluate", evaluation.model_id, receipt)
      json_reply(202, { "accepted": true, "receipt": receipt })
    }
    (Post, "/v1/models/approve") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.registry is Some(registry) else {
        return api_error(
          503, "RegistryUnavailable", "durable registry is unavailable", true,
        )
      }
      guard decode_approval(body) is Some(approval) else {
        return api_error(
          400, "InvalidRequest", "invalid approval request", false,
        )
      }
      let approved = try
        registry.approve(approval.model_id, approval.version, @async.now())
      catch {
        _ =>
          return api_error(
            409, "RegistryRejected", "model approval prerequisites were not met",
            false,
          )
      } noraise {
        value => value
      }
      let receipt = "approval:\{approval.model_id}:\{approval.version}"
      self.operator_audit("model.approve", approval.model_id, receipt)
      json_reply(200, approved.to_json())
    }
    (Post, "/v1/aliases/promote") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.registry is Some(registry) else {
        return api_error(
          503, "RegistryUnavailable", "durable registry is unavailable", true,
        )
      }
      guard decode_promotion(body) is Some(promotion) else {
        return api_error(
          400, "InvalidRequest", "invalid promotion request", false,
        )
      }
      if self.is_hosted_model(promotion.alias_name) {
        return api_error(
          409, "AliasReserved", "this alias belongs to a hosted API offer", false,
        )
      }
      let receipt = try
        registry.promote(
          promotion.alias_name,
          promotion.model_id,
          promotion.version,
          promotion.stage,
          promotion.actor,
          @async.now(),
        )
      catch {
        _ =>
          return api_error(
            409, "RegistryRejected", "model promotion was rejected", false,
          )
      } noraise {
        value => value
      }
      self.operator_audit(
        "alias.promote",
        promotion.alias_name,
        receipt.receipt_id,
      )
      json_reply(200, receipt.to_json())
    }
    (Post, "/v1/aliases/rollback") => {
      if !self.operator_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid operator authority is required", false,
        )
      }
      guard self.registry is Some(registry) else {
        return api_error(
          503, "RegistryUnavailable", "durable registry is unavailable", true,
        )
      }
      guard decode_rollback(body) is Some(rollback) else {
        return api_error(
          400, "InvalidRequest", "invalid rollback request", false,
        )
      }
      let receipt = try
        registry.rollback(rollback.alias_name, rollback.actor, @async.now())
      catch {
        _ =>
          return api_error(
            409, "RegistryRejected", "alias rollback was rejected", false,
          )
      } noraise {
        value => value
      }
      self.operator_audit(
        "alias.rollback",
        rollback.alias_name,
        receipt.receipt_id,
      )
      json_reply(200, receipt.to_json())
    }
    (Post, "/v1/workloads") => {
      guard decode_workload(body) is Some(request) else {
        return api_error(
          400, "InvalidRequest", "invalid canonical workload", false,
        )
      }
      self.invoke_canonical_workload(request, headers, allow_asserted_subject)
    }
    (Get, _) if path.has_prefix("/v1/workloads/") => {
      if !bearer_authorized(headers, self.inference_token) {
        return api_error(
          401, "Unauthenticated", "valid inference authority is required", false,
        )
      }
      let workload_id = path["/v1/workloads/".length():].to_owned()
      if !@contracts.valid_identifier(workload_id) {
        return api_error(
          400, "InvalidRequest", "invalid workload identity", false,
        )
      }
      if self.workspace_workload_access_error(
          headers, workload_id, allow_asserted_subject,
        )
        is Some(reply) {
        return reply
      }
      match self.store.workload_result(workload_id) {
        Some(response) =>
          json_reply(200, topology_free_workload_response(response).to_json())
        None => {
          let admission = match self.scheduler {
            Some(scheduler) => scheduler.admission(workload_id)
            None => None
          }
          match admission {
            Some(active) => {
              let now = @async.now()
              let started = active.started_unix_ms.unwrap_or(0L)
              let status : @contracts.WorkloadResponse = {
                version: @contracts.contract_version,
                workload_id,
                state: if active.started_unix_ms is Some(_) {
                  Running
                } else {
                  Queued
                },
                output: None,
                error: None,
                usage: {
                  input_units: 0,
                  output_units: 0,
                  accelerator_ms: if started == 0L {
                    0L
                  } else {
                    now - started
                  },
                  queue_ms: if started == 0L {
                    now - active.accepted_unix_ms
                  } else {
                    started - active.accepted_unix_ms
                  },
                },
                artifact_digest: self.runtime.artifact_digest(),
                runtime_version: self.runtime.runtime_version(),
                execution_node_id: None,
                timing: {
                  accepted_unix_ms: active.accepted_unix_ms,
                  started_unix_ms: started,
                  first_output_unix_ms: 0L,
                  completed_unix_ms: 0L,
                },
                retryable: false,
                audit_receipt: "pending:\{digest_hex(workload_id)}",
              }
              json_reply(200, status.to_json())
            }
            None =>
              api_error(
                404, "NotFound", "workload receipt was not found", false,
              )
          }
        }
      }
    }
    (Post, _) if path.has_prefix("/v1/workloads/") && path.has_suffix("/cancel") => {
      if !bearer_authorized(headers, self.inference_token) {
        return api_error(
          401, "Unauthenticated", "valid inference authority is required", false,
        )
      }
      let prefix = "/v1/workloads/".length()
      let suffix = "/cancel".length()
      let workload_id = path[prefix:path.length() - suffix].to_owned()
      if !@contracts.valid_identifier(workload_id) {
        return api_error(
          400, "InvalidRequest", "invalid workload identity", false,
        )
      }
      if self.workspace_workload_access_error(
          headers, workload_id, allow_asserted_subject,
        )
        is Some(reply) {
        return reply
      }
      self.active_mutex.acquire()
      let active = self.active.get(workload_id)
      if active is Some(task) {
        task.cancel()
      }
      self.active_mutex.release()
      if active is None {
        return api_error(
          404, "NotFound", "active workload was not found", false,
        )
      }
      if self.scheduler is Some(scheduler) {
        ignore(scheduler.cancel(workload_id))
      }
      let receipt : CancellationReceipt = {
        workload_id,
        accepted: true,
        receipt: "cancel:\{workload_id}:\{digest_hex(workload_id)}",
      }
      json_reply(202, ToJson::to_json(receipt))
    }
    (Get, "/v1/audit") => {
      if !self.audit_authorized(headers) {
        return api_error(
          401, "Unauthenticated", "valid audit authority is required", false,
        )
      }
      json_reply(200, Json(self.store.audit_events()))
    }
    _ => api_error(404, "NotFound", "route was not found", false)
  }
}

///|
fn api_method_label(verb : ApiMethod) -> String {
  match verb {
    Get => "get"
    Post => "post"
    Put => "put"
    Delete => "delete"
  }
}

///|
fn operational_target_type(path : String) -> String {
  if path == "/health" || path == "/version" {
    "health"
  } else if path == "/metrics" {
    "metrics"
  } else if path.has_prefix("/v1/workloads") ||
    path == "/v1/chat/completions" ||
    path == "/v1/responses" {
    "workload"
  } else if path.has_prefix("/v1/nodes") {
    "node"
  } else if path.has_prefix("/v1/notifications") {
    "notification"
  } else if path.has_prefix("/v1/portal") {
    "enterprise_portal"
  } else if path.has_prefix("/v1/exclusive-node-leases") {
    "exclusive_lease"
  } else if path.has_prefix("/v1/offline-commerce") {
    "commercial"
  } else if path.has_prefix("/v1/contract-documents") {
    "contract_document"
  } else if path.has_prefix("/v1/contract-governance") {
    "contract_governance"
  } else if path.has_prefix("/v1/commercial") {
    "commercial"
  } else if path.has_prefix("/v1/workspace") {
    "workspace"
  } else if path.has_prefix("/v1/catalog") ||
    path.has_prefix("/v1/service-deployments") {
    "deployment"
  } else if path.has_prefix("/v1/telemetry") {
    "telemetry"
  } else {
    "api"
  }
}

///|
async fn ApiService::operational_actor_class(
  self : ApiService,
  headers : Map[String, String],
  path : String,
) -> @observability.OperationalActorClass {
  if self.operator_authorized(headers) ||
    self.audit_authorized(headers) ||
    bearer_authorized(headers, self.monitoring_token) {
    Operator
  } else if node_credential(headers) is Some(_) {
    NodeAgent
  } else if path.has_prefix("/v1/provider-callbacks") {
    Provider
  } else if self.external_export_proof_token != "" &&
    bearer_authorized(headers, self.external_export_proof_token) {
    Provider
  } else if bearer_authorized(headers, self.inference_token) ||
    self.api_key_authorization(headers, Inference, false) is Some(_) {
    Customer
  } else {
    Anonymous
  }
}

///|
async fn ApiService::record_operational_request(
  self : ApiService,
  verb : ApiMethod,
  path : String,
  headers : Map[String, String],
  reply : HttpReply,
  started_unix_ms : Int64,
  allow_asserted_subject : Bool,
) -> Unit {
  guard self.observability_store is Some(store) else { return }
  let completed = @async.now()
  let generated = "request-\{digest_hex("\{api_method_label(verb)}|\{path}|\{started_unix_ms}")[:32]}"
  let correlation_id = match header(headers, "X-Request-Id") {
    Some(value) if @contracts.valid_identifier(value) =>
      "request-external-\{digest_hex(value)[:32]}"
    _ => generated
  }
  let tenant_hash = self.trusted_operational_tenant_hash(
    headers, allow_asserted_subject,
  )
  let outcome = if reply.status >= 500 {
    "error"
  } else if reply.status >= 400 {
    "rejected"
  } else {
    "accepted"
  }
  ignore(
    store.record_generated({
      version: @observability.contract_version,
      event_id: "event-pending",
      timestamp_unix_ms: completed,
      severity: if reply.status >= 500 {
        Error
      } else if reply.status >= 400 {
        Warning
      } else {
        Information
      },
      component: "controller",
      event_code: "ApiRequestCompleted",
      correlation_id,
      actor_class: self.operational_actor_class(headers, path),
      tenant_hash,
      target_type: operational_target_type(path),
      outcome,
      status_code: reply.status,
      duration_ms: (completed - started_unix_ms).max(0L),
    }),
  )
  guard self.notification_store is Some(notifications) else { return }
  let recent_rate_rejections = store.snapshot().events.count_if(event => {
    event.target_type == "workload" &&
    event.actor_class == Customer &&
    (event.status_code == 409 || event.status_code == 429) &&
    event.timestamp_unix_ms >= completed - 300000L
  })
  let deduplication_key = "workload-admission-rejections"
  let existing = notifications.record_by_deduplication_key(
    deduplication_key,
    PlatformOperators,
  )
  if recent_rate_rejections >= 5 {
    match existing {
      Some(record) if record.lifecycle != Resolved => ()
      _ =>
        ignore(
          notifications.enqueue({
            version: @notifications.contract_version,
            notification_id: "alert-workload-admission-\{completed}",
            deduplication_key,
            source_receipt: "observability:workload-429:\{completed}",
            topic: WorkloadAdmission,
            code: "WorkloadAdmissionRejected",
            severity: Warning,
            audience: PlatformOperators,
            title_key: "alerts.workload_admission.title",
            body_key: "alerts.workload_admission.body",
            parameters: {
              "window": "5m",
              "count": recent_rate_rejections.to_string(),
            },
            created_unix_ms: completed,
            expires_unix_ms: None,
          }),
        )
    }
  } else {
    match existing {
      Some(record) if record.lifecycle != Resolved =>
        ignore(
          notifications.resolve_operator({
            notification_id: record.event.notification_id,
            expected_generation: record.generation,
            actor_ref: "controller-reconciler",
            now_unix_ms: completed,
          }),
        )
      _ => ()
    }
  }
}

///|
async fn ApiService::handle_with_transport(
  self : ApiService,
  verb : ApiMethod,
  path : String,
  headers : Map[String, String],
  body : String,
  allow_asserted_subject : Bool,
) -> HttpReply {
  let started = @async.now()
  // Resolve the durable human identity before dispatch because the mutation
  // may revoke or alter its own session. Legacy static tokens keep their
  // existing route-specific audit behavior.
  let human_operator = if verb != Get &&
    !operator_read_path(path) &&
    bearer_secret(headers)
    .map(value => value.has_prefix("lnxs_"))
    .unwrap_or(false) {
    self.operator_identity(headers)
  } else {
    None
  }
  let reply = self.dispatch_with_transport(
    verb, path, headers, body, allow_asserted_subject,
  )
  if reply.status >= 200 && reply.status < 300 {
    match human_operator {
      Some(actor) => {
        let verb_label = match verb {
          Get => "get"
          Post => "post"
          Put => "put"
          Delete => "delete"
        }
        self.operator_audit_as(
          actor,
          "operator.http.\{verb_label}",
          path,
          "http-status:\{reply.status}",
        )
      }
      None => ()
    }
  }
  self.record_operational_request(
    verb, path, headers, reply, started, allow_asserted_subject,
  )
  reply
}

///|
/// Trusted in-process request adapter. Network listeners use transport-aware
/// dispatch so asserted subjects are accepted only from a proved loopback TCP
/// peer; callers of this method are part of the controller trust boundary.
pub async fn ApiService::handle(
  self : ApiService,
  verb : ApiMethod,
  path : String,
  headers : Map[String, String],
  body : String,
) -> HttpReply {
  self.handle_with_transport(verb, path, headers, body, true)
}

///|
fn api_method(request_method : @http.RequestMethod) -> ApiMethod? {
  match request_method {
    Get => Some(Get)
    Post => Some(Post)
    Put => Some(Put)
    Delete => Some(Delete)
    _ => None
  }
}

///|
priv enum BoundedRequestBody {
  RequestBody(String)
  RequestBodyTooLarge
  RequestBodyInvalidUtf8
}

/// Read at most one byte beyond the public body limit. This keeps an attacker
/// from forcing the native listener to buffer an unbounded request before the
/// ordinary contract-size check runs.

///|
async fn read_bounded_request_body(
  reader : &@io.Reader,
  maximum_bytes : Int32,
) -> BoundedRequestBody {
  let buffer = @buffer.Buffer(capacity=maximum_bytes.min(65536))
  for total = 0 {
    let remaining = maximum_bytes - total + 1
    match reader.read_some(max_len=remaining.min(65536)) {
      None =>
        try @utf8.decode(buffer.to_bytes()) catch {
          _ => return RequestBodyInvalidUtf8
        } noraise {
          value => return RequestBody(value)
        }
      Some(chunk) => {
        let next = total + chunk.length()
        if next > maximum_bytes {
          return RequestBodyTooLarge
        }
        buffer.write_bytesview(chunk)
        continue next
      }
    }
  }
}

///|
fn reason(status : Int32) -> String {
  match status {
    200 => "OK"
    201 => "Created"
    202 => "Accepted"
    206 => "Partial Content"
    400 => "Bad Request"
    401 => "Unauthorized"
    403 => "Forbidden"
    404 => "Not Found"
    405 => "Method Not Allowed"
    409 => "Conflict"
    413 => "Payload Too Large"
    416 => "Range Not Satisfiable"
    429 => "Too Many Requests"
    502 => "Bad Gateway"
    503 => "Service Unavailable"
    _ => "Response"
  }
}

///|
async fn send_listener_reply(
  connection : @http.ServerConnection,
  reply : HttpReply,
  trace_id~ : String? = None,
) -> Unit {
  let resp_headers : @http.Headers = {
    "Content-Type": reply.content_type,
    "Cache-Control": "no-store",
  }
  match trace_id {
    Some(id) => resp_headers["X-Moon-Trace-ID"] = id
    None => ()
  }
  connection.send_response(
    reply.status,
    reason(reply.status),
    extra_headers=resp_headers,
  )
  connection.write_string(reply.body)
  connection.end_response()
}

///|
/// Serve only the two gateway-to-controller identity mutations on a listener
/// that the controller binds to loopback. This does not depend on
/// `ServerConnection::client_addr`: moonbitlang/async 0.20.3 currently exposes
/// the accepted socket's local address there instead of the peer returned by
/// `Server::accept`. The ordinary API listener therefore remains untrusted,
/// while this separate socket is trusted by construction and is never exposed
/// by a Kubernetes Service.
pub async fn ApiService::serve_identity_on(
  self : ApiService,
  server : @http.Server,
) -> Unit {
  server.run_forever(allow_failure=true) <| ((request, reader, connection) => {
    let headers = application_headers(request.headers)
    if request.meth != Post ||
      (
        request.path != "/v1/auth/register" &&
        request.path != "/v1/auth/session:exchange"
      ) {
      send_listener_reply(
        connection,
        api_error(
          404, "NotFound", "identity listener route was not found", false,
        ),
      )
      return
    }
    let body = match read_bounded_request_body(reader, 256) {
      RequestBody(value) => value
      RequestBodyTooLarge => {
        send_listener_reply(
          connection,
          api_error(
            413, "PayloadTooLarge", "identity request body exceeds the relay contract limit",
            false,
          ),
        )
        return
      }
      RequestBodyInvalidUtf8 => {
        send_listener_reply(
          connection,
          api_error(
            400, "InvalidRequest", "identity request body is not valid UTF-8", false,
          ),
        )
        return
      }
    }
    let reply = self.handle_with_transport(
      Post,
      request.path,
      headers,
      body,
      true,
    )
    send_listener_reply(connection, reply)
  })
}

///|
fn loopback_client(address : @socket.Addr) -> Bool {
  let rendered = address.to_string()
  rendered.has_prefix("127.") ||
  rendered.has_prefix("[::1]:") ||
  rendered.has_prefix("::1:")
}

///|
pub async fn ApiService::serve_on(
  self : ApiService,
  server : @http.Server,
) -> Unit {
  @async.with_task_group(group => {
    let service = {
      ..self,
      catalog_health: Some({ group, observations: Map([]), }),
    }
    service.serve_requests(server)
  })
}

///|
async fn ApiService::serve_requests(
  self : ApiService,
  server : @http.Server,
) -> Unit {
  self.refresh_deployment_operations()
  server.run_forever(allow_failure=true) <| ((request, reader, connection) => {
    let received_unix_ms = @async.now()
    let headers = application_headers(request.headers)
    let allow_asserted_subject = loopback_client(connection.client_addr())
    // A fresh authority read must not queue behind durable operational metrics.
    // Send its checked result first, then retain the ordinary observation in
    // this request task. Mutations keep their existing audit-before-reply path.
    if request.meth == Get && request.path == "/v1/auth/self" {
      let started = @async.now()
      let reply = self.handle_accounts(
        Get,
        request.path,
        headers,
        "",
        allow_asserted_subject,
      )
      send_listener_reply(connection, reply)
      self.record_operational_request(
        Get,
        request.path,
        headers,
        reply,
        started,
        allow_asserted_subject,
      ) catch {
        _ => eprintln("identity_profile_observation_failed")
      }
      return
    }
    if self.serve_artifact(request, connection) {
      return
    }
    if request.meth == Get &&
      request.path.has_prefix("/v1/videos/") &&
      request.path.has_suffix("/content") {
      self.serve_media_content(request, connection)
      return
    }
    if request.meth == Post && request.path == "/v1/chat/completions" {
      let request_body = match
        read_bounded_request_body(
          reader,
          self.global_settings.request_budgets.maximum_request_body_bytes,
        ) {
        RequestBody(value) => value
        RequestBodyTooLarge => {
          send_listener_reply(
            connection,
            api_error(
              413, "PayloadTooLarge", "request body exceeds the public contract limit",
              false,
            ),
          )
          return
        }
        RequestBodyInvalidUtf8 => {
          send_listener_reply(
            connection,
            api_error(
              400, "InvalidRequest", "request body is not valid UTF-8", false,
            ),
          )
          return
        }
      }
      guard decode_openai_chat(request_body) is Some(value) &&
        valid_openai_chat_request(value, self.global_settings.request_budgets) else {
        send_listener_reply(
          connection,
          api_error(
            400,
            "InvalidRequest",
            invalid_openai_chat_message(
              request_body,
              self.global_settings.request_budgets,
            ),
            false,
          ),
        )
        return
      }
      if private_chat_grant() is Some(grant) && value.model == grant.model {
        self.serve_private_chat(grant, headers, value, connection)
        return
      }
      if !value.stream.unwrap_or(false) {
        send_listener_reply(
          connection,
          self.handle_with_transport(
            Post,
            request.path,
            headers,
            request_body,
            allow_asserted_subject,
          ),
          trace_id=@chatrelay.trace_id(header(headers, "X-Moon-Trace-ID")),
        )
        return
      }
      if !self.store.current_epoch_is_durable() {
        send_listener_reply(
          connection,
          api_error(
            409, "StaleControllerEpoch", "controller was fenced by a newer durable epoch",
            true,
          ),
        )
        return
      }
      if self.reconciliation_only {
        send_listener_reply(
          connection,
          api_error(
            503, "ReconciliationOnly", "controller mutations are disabled until recovery reconciliation is accepted",
            true,
          ),
        )
        return
      }
      let key_check = self.api_key_check(
        headers,
        Inference,
        None,
        Some(value.model),
        !self.is_hosted_model(value.model),
      )
      let authority : @access.ApiAuthorization = match key_check {
        KeyAuthorized(authority) => authority
        KeyQuotaExceeded => {
          send_listener_reply(
            connection,
            api_error(
              429, "QuotaExceeded", "API key request quota is exhausted", false,
            ),
          )
          return
        }
        KeyDenied => {
          if !bearer_authorized(headers, self.inference_token) {
            send_listener_reply(
              connection,
              api_error(
                401, "Unauthenticated", "valid scoped inference API key is required",
                false,
              ),
            )
            return
          }
          {
            key_id: "static-inference-authority",
            tenant_ref: header(headers, "x-lunanexa-tenant").unwrap_or(
              "default-tenant",
            ),
            subject_ref: "static-inference-subject",
            organization_id: header(headers, "x-lunanexa-organization").unwrap_or(
              "default-organization",
            ),
            project_id: header(headers, "x-lunanexa-project").unwrap_or(
              "default-project",
            ),
          }
        }
      }
      let now = @async.now()
      let budgets = self.openai_request_budgets(authority, value.model, now)
      let (workload, request_digest) = openai_workload(
        value, authority, headers, true, now, budgets,
      ) catch {
        OpenAiRequestEntropyUnavailable => {
          send_listener_reply(connection, openai_request_identity_unavailable())
          return
        }
      }
      try @contracts.validate_workload(workload) catch {
        _ => {
          send_listener_reply(
            connection,
            api_error(
              400, "InvalidRequest", "chat request violates the canonical workload contract",
              false,
            ),
          )
          return
        }
      } noraise {
        _ => ()
      }
      let workspace_headers = headers.copy()
      workspace_headers["X-LunaNexa-Subject"] = authority.subject_ref
      let (workspace_error, reserved) = if self.is_hosted_model(
          workload.model_selector,
        ) {
        (None, false)
      } else {
        self.workspace_admit(workspace_headers, workload, true)
      }
      if workspace_error is Some(reply) {
        send_listener_reply(
          connection,
          self.admission_rejection(workload, reply, "workspace"),
        )
        return
      }
      defer @async.protect_from_cancel(() => {
        self.release_workspace_admission(workload, reserved)
      })
      self.stream_workload(
        workload,
        connection,
        authority,
        received_unix_ms~,
        authorized_unix_ms=now,
        hosted_headers=headers,
        openai=Some({
          id: "chatcmpl-\{request_digest[:32]}",
          model: value.model,
          created_unix_seconds: now / 1000L,
          chunks: [],
          remaining_replay_units: Some(stream_replay_entry_units),
          tool_call_seen: false,
        }),
      )
      return
    }
    if request.meth == Post && request.path == "/v1/workloads:stream" {
      if !self.store.current_epoch_is_durable() {
        let reply = api_error(
          409, "StaleControllerEpoch", "controller was fenced by a newer durable epoch",
          true,
        )
        connection.send_response(reply.status, reason(reply.status), extra_headers={
          "Content-Type": reply.content_type,
          "Cache-Control": "no-store",
        })
        connection.write_string(reply.body)
        connection.end_response()
        return
      }
      if self.reconciliation_only {
        let reply = api_error(
          503, "ReconciliationOnly", "controller mutations are disabled until recovery reconciliation is accepted",
          true,
        )
        connection.send_response(reply.status, reason(reply.status), extra_headers={
          "Content-Type": reply.content_type,
          "Cache-Control": "no-store",
        })
        connection.write_string(reply.body)
        connection.end_response()
        return
      }
      if !bearer_authorized(headers, self.inference_token) {
        let reply = api_error(
          401, "Unauthenticated", "valid inference authority is required", false,
        )
        connection.send_response(reply.status, reason(reply.status), extra_headers={
          "Content-Type": reply.content_type,
          "Cache-Control": "no-store",
        })
        connection.write_string(reply.body)
        connection.end_response()
        return
      }
      let request_body = match
        read_bounded_request_body(
          reader,
          self.global_settings.request_budgets.maximum_request_body_bytes,
        ) {
        RequestBody(value) => value
        RequestBodyTooLarge => {
          let reply = api_error(
            413, "PayloadTooLarge", "request body exceeds the public contract limit",
            false,
          )
          connection.send_response(reply.status, reason(reply.status), extra_headers={
            "Content-Type": reply.content_type,
            "Cache-Control": "no-store",
          })
          connection.write_string(reply.body)
          connection.end_response()
          return
        }
        RequestBodyInvalidUtf8 => {
          let reply = api_error(
            400, "InvalidRequest", "request body is not valid UTF-8", false,
          )
          connection.send_response(reply.status, reason(reply.status), extra_headers={
            "Content-Type": reply.content_type,
            "Cache-Control": "no-store",
          })
          connection.write_string(reply.body)
          connection.end_response()
          return
        }
      }
      if request_body.length() >
        self.global_settings.request_budgets.maximum_request_body_bytes {
        let reply = api_error(
          413, "PayloadTooLarge", "request body exceeds the public contract limit",
          false,
        )
        connection.send_response(reply.status, reason(reply.status), extra_headers={
          "Content-Type": reply.content_type,
          "Cache-Control": "no-store",
        })
        connection.write_string(reply.body)
        connection.end_response()
        return
      }
      guard decode_workload(request_body) is Some(workload) else {
        let reply = api_error(
          400, "InvalidRequest", "invalid canonical workload", false,
        )
        connection.send_response(reply.status, reason(reply.status), extra_headers={
          "Content-Type": reply.content_type,
          "Cache-Control": "no-store",
        })
        connection.write_string(reply.body)
        connection.end_response()
        return
      }
      if !ephemeral_only(workload) {
        let reply = api_error(
          503, "RetentionUnavailable", "this deployment has no configured encrypted retention provider",
          false,
        )
        connection.send_response(reply.status, reason(reply.status), extra_headers={
          "Content-Type": reply.content_type,
          "Cache-Control": "no-store",
        })
        connection.write_string(reply.body)
        connection.end_response()
        return
      }
      let (workspace_error, reserved) = self.workspace_admit(
        headers, workload, allow_asserted_subject,
      )
      if workspace_error is Some(reply) {
        connection.send_response(reply.status, reason(reply.status), extra_headers={
          "Content-Type": reply.content_type,
          "Cache-Control": "no-store",
        })
        connection.write_string(reply.body)
        connection.end_response()
        return
      }
      let authority : @access.ApiAuthorization = {
        key_id: "static-inference-authority",
        tenant_ref: workload.tenant_ref,
        subject_ref: "static-inference-subject",
        organization_id: header(headers, "x-lunanexa-organization").unwrap_or(
          "default-organization",
        ),
        project_id: header(headers, "x-lunanexa-project").unwrap_or(
          "default-project",
        ),
      }
      defer @async.protect_from_cancel(() => {
        self.release_workspace_admission(workload, reserved)
      })
      self.stream_workload(workload, connection, authority)
      return
    }
    guard api_method(request.meth) is Some(verb) else {
      connection.send_response(405, "Method Not Allowed")
      return
    }
    let body = match verb {
      Post | Put =>
        match
          read_bounded_request_body(
            reader,
            self.global_settings.request_budgets.maximum_request_body_bytes,
          ) {
          RequestBody(value) => value
          RequestBodyTooLarge => {
            let reply = api_error(
              413, "PayloadTooLarge", "request body exceeds the public contract limit",
              false,
            )
            connection.send_response(reply.status, reason(reply.status), extra_headers={
              "Content-Type": reply.content_type,
              "Cache-Control": "no-store",
            })
            connection.write_string(reply.body)
            connection.end_response()
            return
          }
          RequestBodyInvalidUtf8 => {
            let reply = api_error(
              400, "InvalidRequest", "request body is not valid UTF-8", false,
            )
            connection.send_response(reply.status, reason(reply.status), extra_headers={
              "Content-Type": reply.content_type,
              "Cache-Control": "no-store",
            })
            connection.write_string(reply.body)
            connection.end_response()
            return
          }
        }
      _ => ""
    }
    let reply = self.handle_with_transport(
      verb,
      request.path,
      headers,
      body,
      allow_asserted_subject,
    )
    connection.send_response(reply.status, reason(reply.status), extra_headers={
      "Content-Type": reply.content_type,
      "Cache-Control": "no-store",
    })
    connection.write_string(reply.body)
    connection.end_response()
  })
}

///|
pub async fn ApiService::serve(self : ApiService, address : String) -> Unit {
  let server = @http.Server(@socket.Addr::parse(address), reuse_addr=true)
  self.serve_on(server)
}
