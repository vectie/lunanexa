///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) enum BenchmarkKind {
  Concurrency
  Saturation
  ColdStart
  LongStream
  MixedWorkload
}

///|
pub extend BenchmarkKind with Debug::{to_repr}

///|
pub extend BenchmarkKind with Eq::{not_equal, equal}

///|
pub extend BenchmarkKind with ToJson::{to_json}

///|
pub extend BenchmarkKind with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct BenchmarkSample {
  latency_ms : Int32
  queue_ms : Int32
  load_ms : Int32
  first_output_ms : Int32
  output_units : Int32
  duration_ms : Int32
  utilization_per_mille : Int32
  failed : Bool
}

///|
pub extend BenchmarkSample with Debug::{to_repr}

///|
pub extend BenchmarkSample with Eq::{not_equal, equal}

///|
pub extend BenchmarkSample with ToJson::{to_json}

///|
pub extend BenchmarkSample with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct BenchmarkRun {
  run_id : String
  profile : String
  model_digest : String
  runtime_digest : String
  hardware_profile : String
  kind : BenchmarkKind
  concurrency : Int32
  samples : Array[BenchmarkSample]
}

///|
pub extend BenchmarkRun with Debug::{to_repr}

///|
pub extend BenchmarkRun with Eq::{not_equal, equal}

///|
pub extend BenchmarkRun with ToJson::{to_json}

///|
pub extend BenchmarkRun with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct BenchmarkSummary {
  run_id : String
  profile : String
  sample_count : Int32
  latency_p50_ms : Int32
  latency_p95_ms : Int32
  latency_p99_ms : Int32
  queue_p95_ms : Int32
  first_output_p95_ms : Int32
  throughput_units_per_second : Int32
  failure_per_mille : Int32
  peak_utilization_per_mille : Int32
}

///|
pub extend BenchmarkSummary with Debug::{to_repr}

///|
pub extend BenchmarkSummary with Eq::{not_equal, equal}

///|
pub extend BenchmarkSummary with ToJson::{to_json}

///|
pub extend BenchmarkSummary with FromJson::{from_json}

///|
#derive(Debug, Eq)
pub(all) suberror BenchmarkError {
  EmptyRun
  InvalidDuration
  InvalidEvidence(String)
}

///|
pub extend BenchmarkError with Debug::{to_repr}

///|
pub extend BenchmarkError with Eq::{not_equal, equal}

///|
fn percentile(values : Array[Int32], percentage : Int32) -> Int32 {
  let sorted = values.copy()
  sorted.sort()
  let index = ((sorted.length() - 1) * percentage + 99) / 100
  sorted[index]
}

///|
pub fn summarize(run : BenchmarkRun) -> BenchmarkSummary raise BenchmarkError {
  if run.samples.length() == 0 {
    raise EmptyRun
  }
  let latencies = [ for sample in run.samples => sample.latency_ms ]
  let queues = [ for sample in run.samples => sample.queue_ms ]
  let first_outputs = [ for sample in run.samples => sample.first_output_ms ]
  let mut total_units = 0
  let mut total_duration = 0
  let mut failures = 0
  let mut peak_utilization = 0
  for sample in run.samples {
    if sample.duration_ms <= 0 {
      raise InvalidDuration
    }
    total_units += sample.output_units
    total_duration += sample.duration_ms
    if sample.failed {
      failures += 1
    }
    peak_utilization = peak_utilization.max(sample.utilization_per_mille)
  }
  {
    run_id: run.run_id,
    profile: run.profile,
    sample_count: run.samples.length(),
    latency_p50_ms: percentile(latencies, 50),
    latency_p95_ms: percentile(latencies, 95),
    latency_p99_ms: percentile(latencies, 99),
    queue_p95_ms: percentile(queues, 95),
    first_output_p95_ms: percentile(first_outputs, 95),
    throughput_units_per_second: total_units * 1000 / total_duration,
    failure_per_mille: failures * 1000 / run.samples.length(),
    peak_utilization_per_mille: peak_utilization,
  }
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct ServiceObjective {
  profile : String
  maximum_p95_ms : Int32
  minimum_throughput_units_per_second : Int32
  maximum_failure_per_mille : Int32
}

///|
pub extend ServiceObjective with Debug::{to_repr}

///|
pub extend ServiceObjective with Eq::{not_equal, equal}

///|
pub extend ServiceObjective with ToJson::{to_json}

///|
pub extend ServiceObjective with FromJson::{from_json}

///|
pub fn meets_objective(
  summary : BenchmarkSummary,
  objective : ServiceObjective,
) -> Bool {
  summary.profile == objective.profile &&
  summary.latency_p95_ms <= objective.maximum_p95_ms &&
  summary.throughput_units_per_second >=
  objective.minimum_throughput_units_per_second &&
  summary.failure_per_mille <= objective.maximum_failure_per_mille
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct CapacityRecommendation {
  profile : String
  recommended_concurrency : Int32
  memory_headroom_mib : Int32
  evidence_run_id : String
  statement : String
}

///|
pub extend CapacityRecommendation with Debug::{to_repr}

///|
pub extend CapacityRecommendation with Eq::{not_equal, equal}

///|
pub extend CapacityRecommendation with ToJson::{to_json}

///|
pub extend CapacityRecommendation with FromJson::{from_json}

///|
pub fn recommend_capacity(
  summary : BenchmarkSummary,
  tested_concurrency : Int32,
  memory_total_mib : Int32,
  memory_peak_mib : Int32,
) -> CapacityRecommendation {
  {
    profile: summary.profile,
    recommended_concurrency: if summary.failure_per_mille == 0 {
      tested_concurrency
    } else {
      (tested_concurrency - 1).max(1)
    },
    memory_headroom_mib: (memory_total_mib - memory_peak_mib).max(0),
    evidence_run_id: summary.run_id,
    statement: "Evidence from \{summary.run_id}; remeasure after model, runtime, driver, or hardware changes.",
  }
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct EvidenceBundle {
  release_version : String
  benchmark_summaries : Array[BenchmarkSummary]
  scenario_passed : Bool
  isolation_scan_passed : Bool
  physical_cluster_passed : Bool
  postgres_failover_passed : Bool
  object_store_transfer_passed : Bool
  inference_billing_passed : Bool
  provider_integration_passed : Bool
  browser_acceptance_passed : Bool
  security_report_ref : String
  operations_report_ref : String
  license_report_ref : String
  ha_report_ref : String
  object_store_report_ref : String
  provider_report_ref : String
  sanitization_report_ref : String
  browser_report_ref : String
  accepted_by : String?
}

///|
pub extend EvidenceBundle with Debug::{to_repr}

///|
pub extend EvidenceBundle with Eq::{not_equal, equal}

///|
pub extend EvidenceBundle with ToJson::{to_json}

///|
pub extend EvidenceBundle with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct EvidenceBundleInput {
  release_version : String
  scenario_passed : Bool
  isolation_scan_passed : Bool
  physical_cluster_passed : Bool
  postgres_failover_passed : Bool
  object_store_transfer_passed : Bool
  inference_billing_passed : Bool
  provider_integration_passed : Bool
  browser_acceptance_passed : Bool
  security_report_ref : String
  operations_report_ref : String
  license_report_ref : String
  ha_report_ref : String
  object_store_report_ref : String
  provider_report_ref : String
  sanitization_report_ref : String
  browser_report_ref : String
  accepted_by : String?
}

///|
pub extend EvidenceBundleInput with Debug::{to_repr}

///|
pub extend EvidenceBundleInput with Eq::{not_equal, equal}

///|
pub extend EvidenceBundleInput with ToJson::{to_json}

///|
pub extend EvidenceBundleInput with FromJson::{from_json}

///|
pub fn build_evidence_bundle(
  summaries : Array[BenchmarkSummary],
  input : EvidenceBundleInput,
) -> EvidenceBundle {
  {
    release_version: input.release_version,
    benchmark_summaries: summaries,
    scenario_passed: input.scenario_passed,
    isolation_scan_passed: input.isolation_scan_passed,
    physical_cluster_passed: input.physical_cluster_passed,
    postgres_failover_passed: input.postgres_failover_passed,
    object_store_transfer_passed: input.object_store_transfer_passed,
    inference_billing_passed: input.inference_billing_passed,
    provider_integration_passed: input.provider_integration_passed,
    browser_acceptance_passed: input.browser_acceptance_passed,
    security_report_ref: input.security_report_ref,
    operations_report_ref: input.operations_report_ref,
    license_report_ref: input.license_report_ref,
    ha_report_ref: input.ha_report_ref,
    object_store_report_ref: input.object_store_report_ref,
    provider_report_ref: input.provider_report_ref,
    sanitization_report_ref: input.sanitization_report_ref,
    browser_report_ref: input.browser_report_ref,
    accepted_by: input.accepted_by,
  }
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct RecommendationInput {
  run_id : String
  objective : ServiceObjective
  tested_concurrency : Int32
  memory_total_mib : Int32
  memory_peak_mib : Int32
}

///|
pub extend RecommendationInput with Debug::{to_repr}

///|
pub extend RecommendationInput with Eq::{not_equal, equal}

///|
pub extend RecommendationInput with ToJson::{to_json}

///|
pub extend RecommendationInput with FromJson::{from_json}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct RecommendationEvidence {
  summary : BenchmarkSummary
  objective : ServiceObjective
  objective_met : Bool
  capacity : CapacityRecommendation
}

///|
pub extend RecommendationEvidence with Debug::{to_repr}

///|
pub extend RecommendationEvidence with Eq::{not_equal, equal}

///|
pub extend RecommendationEvidence with ToJson::{to_json}

///|
pub extend RecommendationEvidence with FromJson::{from_json}

///|
pub fn build_recommendation(
  summaries : Array[BenchmarkSummary],
  input : RecommendationInput,
) -> RecommendationEvidence raise BenchmarkError {
  let mut selected : BenchmarkSummary? = None
  for summary in summaries {
    if summary.run_id == input.run_id {
      selected = Some(summary)
    }
  }
  guard selected is Some(summary) else {
    raise InvalidEvidence("benchmark run was not found")
  }
  if input.tested_concurrency <= 0 ||
    input.memory_total_mib <= 0 ||
    input.memory_peak_mib <= 0 ||
    input.memory_peak_mib > input.memory_total_mib {
    raise InvalidEvidence("capacity inputs are invalid")
  }
  {
    summary,
    objective: input.objective,
    objective_met: meets_objective(summary, input.objective),
    capacity: recommend_capacity(
      summary,
      input.tested_concurrency,
      input.memory_total_mib,
      input.memory_peak_mib,
    ),
  }
}

///|
pub fn EvidenceBundle::release_ready(self : EvidenceBundle) -> Bool {
  self.benchmark_summaries.length() > 0 &&
  self.scenario_passed &&
  self.isolation_scan_passed &&
  self.physical_cluster_passed &&
  self.postgres_failover_passed &&
  self.object_store_transfer_passed &&
  self.inference_billing_passed &&
  self.provider_integration_passed &&
  self.browser_acceptance_passed &&
  self.security_report_ref != "" &&
  self.operations_report_ref != "" &&
  self.license_report_ref != "" &&
  self.ha_report_ref != "" &&
  self.object_store_report_ref != "" &&
  self.provider_report_ref != "" &&
  self.sanitization_report_ref != "" &&
  self.browser_report_ref != "" &&
  self.accepted_by is Some(name) &&
  name != ""
}

///|
pub fn EvidenceBundle::export_json(self : EvidenceBundle) -> String {
  ToJson::to_json(self).stringify(indent=2)
}
