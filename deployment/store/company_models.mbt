///|
#derive(ToJson, FromJson)
priv struct CompanyModelsSnapshot {
  schema_version : String
  rollouts : Array[@deployment.CompanyModelRollout]
  signature : String
}

///|
let company_models_schema : String = "lunanexa.company-models.v1"

///|
fn company_models_signature(
  snapshot : CompanyModelsSnapshot,
  secret : String,
) -> String {
  sign_material(Json({ ..snapshot, signature: "", }).stringify(), secret)
}

///|
async fn FileDeploymentStore::load_company_models(
  self : FileDeploymentStore,
) -> Unit {
  let raw = match self.persistence {
    DeploymentFile(path) => {
      let path = path + ".company-models"
      if @fs.exists(path) {
        Some(@fs.read_file(path).text())
      } else {
        None
      }
    }
    DeploymentPostgres(db) =>
      db.load_snapshot("company_models", company_models_schema)
  }
  guard raw is Some(raw) else { return }
  let snapshot : CompanyModelsSnapshot = @json.from_json(@json.parse(raw))
  guard snapshot.schema_version == company_models_schema &&
    snapshot.signature ==
    company_models_signature(snapshot, self.signing_secret) else {
    raise InvalidSnapshot("company model rollout integrity check failed")
  }
  for rollout in snapshot.rollouts {
    if self.company_models.contains(rollout.service_id) {
      raise InvalidSnapshot("duplicate company model rollout")
    }
    self.company_models[rollout.service_id] = rollout
  }
}

///|
async fn FileDeploymentStore::persist_company_models(
  self : FileDeploymentStore,
) -> Unit {
  let rollouts = self.company_models.values().to_array()
  rollouts.sort_by((a, b) => a.service_id.compare(b.service_id))
  let snapshot : CompanyModelsSnapshot = {
    schema_version: company_models_schema,
    rollouts,
    signature: "",
  }
  let raw = Json({
    ..snapshot,
    signature: company_models_signature(snapshot, self.signing_secret),
  }).stringify()
  match self.persistence {
    DeploymentPostgres(db) =>
      db.save_opaque_snapshot("company_models", company_models_schema, raw)
    DeploymentFile(path) => {
      let next = path + ".company-models.next"
      errdefer (@fs.remove(next) catch { _ => () })
      @fs.write_file(next, raw, permission=0o600, sync=Full)
      @fs.rename(next, path + ".company-models", replace=true)
    }
  }
}

///|
pub async fn FileDeploymentStore::company_model_rollout(
  self : FileDeploymentStore,
  id : String,
) -> @deployment.CompanyModelRollout? {
  self.mutex.acquire()
  defer self.mutex.release()
  self.company_models.get(id)
}

///|
pub async fn FileDeploymentStore::company_model_rollouts(
  self : FileDeploymentStore,
) -> Array[@deployment.CompanyModelRollout] {
  self.mutex.acquire()
  defer self.mutex.release()
  self.company_models.values().to_array()
}

///|
pub async fn FileDeploymentStore::save_company_model_rollout(
  self : FileDeploymentStore,
  expected : @deployment.CompanyModelRollout?,
  next : @deployment.CompanyModelRollout,
) -> Unit {
  self.mutex.acquire()
  defer self.mutex.release()
  guard self.company_models.get(next.service_id) == expected &&
    self.services.get(next.service_id) is Some(service) &&
    service.reserves_company_node() &&
    next.active.map_or(true, revision => {
      service.node_ids.contains(revision.node_id)
    }) &&
    next.candidate.map_or(true, revision => {
      service.node_ids.contains(revision.node_id)
    }) &&
    next.retiring.map_or(true, revision => {
      service.node_ids.contains(revision.node_id)
    }) else {
    raise @deployment.DeploymentError::InvalidState(
      "company model rollout changed",
    )
  }
  self.company_models[next.service_id] = next
  errdefer (match expected {
    Some(previous) => self.company_models[next.service_id] = previous
    None => self.company_models.remove(next.service_id)
  })
  self.persist_company_models()
}
