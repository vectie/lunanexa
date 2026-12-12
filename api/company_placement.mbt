///|
/// This result is advisory. The execution path uses current free memory and
/// takes the resource mutex before issuing an assignment. A best-case fit
/// after stopping the owner never authorizes a write.
fn company_fit(
  template : @deployment.ModelServiceTemplate,
  evidence : @deployment.PlanningContext,
  node : @deployment.ManagementNode,
  total : Int32,
  occupied : Bool,
) -> String {
  if template.runtime.supports_multi_node {
    return "PairRequired"
  }
  if node.state != Active {
    return "Offline"
  }
  let needed = template.resources.accelerator_memory_mib
  let projected = if occupied && node.memory_free_mib < needed {
    { ..node, memory_free_mib: total.max(node.memory_free_mib), }
  } else {
    node
  }
  let plan = @deployment.preflight_on_node(
    [template],
    company_model_intent(template, "company-preview"),
    { ..evidence, nodes: [projected], },
    node.node_id,
  )
  if !plan.executable {
    if projected.memory_free_mib < needed {
      return "Memory"
    }
    return "Incompatible"
  }
  if occupied {
    "Interrupt"
  } else {
    "Available"
  }
}

///|
async fn ApiService::company_placement_previews(
  self : ApiService,
  service : @deployment.ModelServiceInstance,
  templates : Array[@deployment.ModelServiceTemplate],
  claims : Array[@deployment.ModelServiceInstance],
) -> Map[(String, String), Array[Json]] {
  let results : Map[(String, String), Array[Json]] = Map([])
  let now = @async.now()
  let timing = self.global_settings.control_timing
  let ttl = timing.heartbeat_timeout_ms
  let evidence = self.planning_evidence(now)
  let heartbeats = self.store.heartbeats()
  let samples = self.telemetry.map_or([], telemetry => {
    telemetry.snapshot().samples
  })
  let assignments = self.store.assignments()
  let operations = match self.deployment_store {
    Some(store) => store.operations()
    None => []
  }
  // Index once per read. Never scan retained telemetry and deployment
  // history for every combination of template and machine.
  let prepared : Map[(String, String), Unit] = Map([])
  for sample in samples {
    if sample.metric == "artifact_preparation_stage" &&
      sample.value == 3.0 &&
      sample.timestamp_unix_ms <= now &&
      now - sample.timestamp_unix_ms <= ttl {
      prepared[(sample.node_id, sample.deployment_id)] = ()
    }
  }
  let artifacts : Map[(String, String), Unit] = Map([])
  for assignment in assignments {
    if prepared.contains((assignment.node_id, assignment.deployment_id)) {
      artifacts[(assignment.node_id, assignment.artifact.digest)] = ()
    }
  }
  let recent : Map[(String, String, String), @deployment.DeploymentOperation] = Map([],
  )
  for op in operations {
    guard op.state == Ready &&
      op.plan.replicas is [replica] &&
      op.updated_unix_ms > op.created_unix_ms else {
      continue
    }
    let item = op.plan.intent.template
    let key = (replica.node_id, item.template_id, item.version)
    if recent
      .get(key)
      .map_or(true, old => op.updated_unix_ms > old.updated_unix_ms) {
      recent[key] = op
    }
  }
  for id in service.node_ids {
    let claim = { ..service, node_ids: [id], exclusive: true, }
    let conflict = claims.any(other => {
      @deployment.service_conflicts(claim, other)
    })
    let reserved = try {
      self.check_service_reservations(claim)
      false
    } catch {
      _ => true
    }
    let heartbeat = heartbeats.iter().find_first(beat => beat.node_id == id)
    let available = observed_available_memory_mib(samples, id, now, ttl)
    let node = heartbeat.map(beat => {
      management_node(beat, now, ttl, observed_available_memory_mib=available)
    })
    let total = heartbeat.map_or(0, beat => {
      beat.inventory.accelerators.fold(init=0, (sum, gpu) => {
        if gpu.healthy {
          sum + gpu.memory_total_mib
        } else {
          sum
        }
      })
    })
    let unknown = available is None &&
      heartbeat.map_or(false, beat => {
        beat.inventory.labels.get("lunanexa.gpu.model") == Some("NVIDIA GB10")
      })
    for template in templates {
      let fit = match node {
        _ if reserved || conflict => "Claimed"
        None => "Offline"
        Some(value) if value.state != Active => "Offline"
        Some(_) if unknown => "MemoryUnknown"
        Some(value) =>
          company_fit(
            template,
            evidence,
            value,
            total,
            service.holds_resources(),
          )
      }
      let cached = artifacts.contains((id, template.artifact.digest))
      let last = recent.get((id, template.template_id, template.version))
      let targets = results.get_or_init(
        (template.template_id, template.version),
        () => [],
      )
      let fields : Map[String, Json] = {
        "node_id": Json(id),
        "fit": Json(fit),
        "cached": Json(cached),
      }
      if last is Some(op) {
        fields["previous_seconds"] = Json(
          ((op.updated_unix_ms - op.created_unix_ms + 999L) / 1000L).to_int(),
        )
      }
      targets.push(Json::object(fields))
    }
  }
  results
}
