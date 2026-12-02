///|
async fn submit_organization_approval(
  endpoint : String,
  token : String,
  organization_id : String,
  legal_name : String,
) -> OrganizationApprovalResult noraise {
  let body = ({ "expected_legal_name": Json(legal_name) } : Json).stringify()
  try {
    let reply = parse_console_json(
      request(
        "POST",
        endpoint,
        "/v1/commercial/organizations/\{organization_id}:approve",
        token,
        body~,
        timeout_ms=15000,
      ),
    )
    if reply
      is {
        "organization_id": String(approved_id),
        "state": "Active",
        "verification_ref": String(verification_ref),
        "legal_profile": { "legal_name": String(approved_name), .. },
        ..
      } &&
      approved_id == organization_id &&
      approved_name == legal_name &&
      verification_ref.has_prefix("operator-approval:") {
      RegistrationApproved
    } else {
      RegistrationApprovalFailed
    }
  } catch {
    error if http_status_is(error, 401) => RegistrationSessionExpired
    error if http_status_is(error, 409) => RegistrationChanged
    _ => RegistrationApprovalFailed
  }
}
