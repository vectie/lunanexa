///|
/// Evidence from the approved artifact (Dec 5) and image test (Dec 9).
/// The same server image can also run a text-only recipe.
priv struct ImageEvidence {
  template_id : String
  version : String
  artifact : String
  image : String
}

///|
let image_evidence : Array[ImageEvidence] = [
  {
    template_id: "qwen4-35b-a3b-fp8-spark-vision",
    version: "v1",
    artifact: "sha256:ffc63b5e970d252c529cc90eeaba45f6479642feb99fb3f4fc3bc4f0d90b88c3",
    image: "sha256:3d63256f793a48d9145acdf3c8adadbb31dfac0101debc84918d6ed488da9090",
  },
]

///|
fn verified_image_input(template : @deployment.ModelServiceTemplate) -> Bool {
  image_evidence.any(item => {
    item.template_id == template.template_id &&
    item.version == template.version &&
    item.artifact == template.artifact.digest &&
    item.image == template.runtime.image_digest
  })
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
  revision~ : String,
) -> Json {
  if value is Object(fields) && limits is Some((input, output)) {
    fields["connection"] = {
      "input_bytes": Json(input),
      "output_tokens": Json(output),
      "image": Json(image),
      "revision": Json(digest_hex(revision)[:16].to_owned()),
      "context": Json(context.unwrap_or(0)),
    }
  }
  value
}
