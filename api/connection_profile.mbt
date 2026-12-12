///|
/// Compatibility evidence belongs to the tested runtime image. A name or a
/// new release of the same model cannot inherit a prior image-input result.
/// Evidence: HANDOFF.md, Public Qwen image deployment, 2026-12-09.
fn verified_image_input(digest : String) -> Bool {
  digest ==
  "sha256:3d63256f793a48d9145acdf3c8adadbb31dfac0101debc84918d6ed488da9090"
}

///|
async fn ApiService::client_limits(
  self : ApiService,
  subject : String,
  tenant : String,
) -> (Int32, Int32)? {
  let budgets = self.global_settings.request_budgets
  let input = budgets.openai_max_input_units.min(
    budgets.maximum_request_body_bytes,
  )
  let output = budgets.openai_max_output_units
  if !self.require_workspace_lease {
    return Some((input, output))
  }
  guard self.workspace_directory is Some(directory) else { return None }
  let grant = directory.authorize_subject_for_tenant_capability(
    subject,
    tenant,
    TextGenerate,
    @async.now(),
  ) catch {
    _ => return None
  }
  guard @workspace.capability_limit(grant.lease, TextGenerate) is Some(limit) else {
    return None
  }
  Some(
    (
      input.min(limit.max_input_units_per_request),
      output.min(limit.max_output_units_per_request),
    ),
  )
}

///|
fn add_connection_profile(
  value : Json,
  limits : (Int32, Int32)?,
  image : Bool,
  context : Int32?,
) -> Json {
  if value is Object(fields) && limits is Some((input, output)) {
    fields["connection"] = {
      "input_bytes": Json(input),
      "output_tokens": Json(output),
      "image": Json(image),
      "context": Json(context.unwrap_or(0)),
    }
  }
  value
}
