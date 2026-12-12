///|
fn request_result(event : @contracts.AuditEvent, item : Json) -> String {
  match event.action {
    "workload.reject" =>
      match event.result {
        "RequestBudgetExceeded"
        | "TrialRequestBudgetExceeded"
        | "WorkspaceLimitExceeded"
        | "ContextWindowExceeded"
        | "ModelSourceRequired"
        | "CompanyModelReplaced" => event.result
        _ => event.prior_state + "_rejected"
      }
    "workload.deadline" => "deadline_exceeded"
    "workload.cancel" => "cancelled"
    "workload.fail" =>
      match item {
        { "runtime_outcome": String(code), .. } => code
        _ => "runtime_failure"
      }
    _ =>
      if event.next_state == "failed" {
        "runtime_failure"
      } else {
        event.result
      }
  }
}
