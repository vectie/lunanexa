///|
/// Deployment-owned test results. Capabilities are independent of the model
/// family and do not grant permission to schedule or invoke a recipe.
#derive(FromJson)
priv struct RecipeEvidence {
  template_id : String
  version : String
  artifact : String
  image : String
  image_input : Bool
  tool_calling : Bool
}

///|
priv struct ClientFeatures {
  image : Bool
  tools : Bool
}

///|
let text_features : ClientFeatures = { image: false, tools: false, }

///|
fn recipe_evidence(raw : String) -> Map[(String, String), RecipeEvidence] raise {
  let records : Array[RecipeEvidence] = @json.from_json(@json.parse(raw))
  let index = Map([])
  for item in records {
    let id = (item.template_id, item.version)
    guard !index.contains(id) &&
      item.template_id.trim() != "" &&
      item.version.trim() != "" &&
      @contracts.valid_sha256_digest(item.artifact) &&
      @contracts.valid_sha256_digest(item.image) else {
      fail("invalid or duplicate recipe evidence")
    }
    index[id] = item
  }
  index
}

///|
/// Load operator-reviewed recipe capabilities once at controller startup.
/// An empty array disables all optional feature recommendations.
pub fn ApiService::with_recipe_evidence(
  self : ApiService,
  raw : String,
) -> ApiService raise {
  { ..self, recipe_evidence: recipe_evidence(raw), }
}

///|
fn verified_features(
  index : Map[(String, String), RecipeEvidence],
  template : @deployment.ModelServiceTemplate,
) -> ClientFeatures {
  guard index.get((template.template_id, template.version)) is Some(item) &&
    item.artifact == template.artifact.digest &&
    item.image == template.runtime.image_digest else {
    return text_features
  }
  { image: item.image_input, tools: item.tool_calling, }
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
  features : ClientFeatures,
  context : Int32?,
  revision~ : String?,
) -> Json {
  if value is Object(fields) && limits is Some((input, output)) {
    fields["connection"] = {
      "input_bytes": Json(input),
      "output_tokens": Json(output),
      "image": Json(features.image),
      "tools": Json(features.tools),
      "revision": Json(revision.unwrap_or("")),
      "context": Json(context.unwrap_or(0)),
    }
  }
  value
}
