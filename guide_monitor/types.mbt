///|
pub let contract_version : String = "lunanexa.guide-monitor.v1"

///|
#derive(Debug, Eq)
pub(all) suberror GuideMonitorError {
  InvalidPolicy(String)
  InvalidObservation(String)
  InvalidSignature
  StaleObservation
}

///|
pub extend GuideMonitorError with Debug::{to_repr}

///|
pub extend GuideMonitorError with Eq::{not_equal, equal}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct GuideMonitorPolicy {
  target_ref : String
  probe_interval_ms : Int64
  observation_max_age_ms : Int64
  future_skew_ms : Int64
  knowledge_max_age_ms : Int64
}

///|
pub extend GuideMonitorPolicy with Debug::{to_repr}

///|
pub extend GuideMonitorPolicy with Eq::{not_equal, equal}

///|
pub extend GuideMonitorPolicy with ToJson::{to_json}

///|
pub extend GuideMonitorPolicy with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct GuideProbePlan {
  version : String
  target_ref : String
  correlation_receipt : String
  scheduled_unix_ms : Int64
  health_path : String
  diagnostics_path : String
}

///|
pub extend GuideProbePlan with Debug::{to_repr}

///|
pub extend GuideProbePlan with Eq::{not_equal, equal}

///|
pub extend GuideProbePlan with ToJson::{to_json}

///|
pub extend GuideProbePlan with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct GuideHealthObservation {
  version : String
  observation_id : String
  target_ref : String
  correlation_receipt : String
  scheduled_unix_ms : Int64
  observed_unix_ms : Int64
  coursebook_ok : Bool
  admin_diagnostics_enabled : Bool
  admin_diagnostics_ok : Bool
  knowledge_revision : String
  knowledge_stale : Bool
  knowledge_age_ms : Int64
  signature : String
}

///|
pub extend GuideHealthObservation with Debug::{to_repr}

///|
pub extend GuideHealthObservation with Eq::{not_equal, equal}

///|
pub extend GuideHealthObservation with ToJson::{to_json}

///|
pub extend GuideHealthObservation with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct GuideMonitorResult {
  observation_id : String
  adapter_alert_active : Bool
  knowledge_alert_active : Bool
  adapter_record : @notifications.NotificationRecord?
  knowledge_record : @notifications.NotificationRecord?
}

///|
pub extend GuideMonitorResult with Debug::{to_repr}

///|
pub extend GuideMonitorResult with Eq::{not_equal, equal}

///|
pub extend GuideMonitorResult with ToJson::{to_json}

///|
pub extend GuideMonitorResult with FromJson::{from_json}
