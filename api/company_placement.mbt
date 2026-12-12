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
  peer? : (@deployment.ManagementNode, Int32),
) -> String {
  if template.runtime.supports_multi_node != (peer is Some(_)) {
    return "PairRequired"
  }
  if node.state != Active {
    return "Offline"
  }
  let needed = template.resources.accelerator_memory_mib
  let group = [(node, total)]
  if peer is Some(other) {
    group.push(other)
  }
  let projected = group.map(entry => {
    let (machine, capacity) = entry
    if occupied && machine.memory_free_mib < needed {
      { ..machine, memory_free_mib: capacity.max(machine.memory_free_mib), }
    } else {
      machine
    }
  })
  if projected.any(n => n.state != Active) {
    return "Offline"
  }
  if projected.any(n => n.memory_free_mib < needed) {
    return "Memory"
  }
  let plan = @deployment.preflight(
    [template],
    company_model_intent(template, "company-preview"),
    { ..evidence, nodes: projected, },
  )
  if !plan.executable {
    if plan.findings.any(finding => finding.code == NoCx7Pair) {
      return "PairRequired"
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
  let sites : Map[String, (@deployment.ManagementNode, Int32)] = Map([])
  let blockers : Map[String, String] = Map([])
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
    if node is Some(value) {
      sites[id] = (value, total)
    }
    if reserved || conflict {
      blockers[id] = "Claimed"
    } else if node.map_or(true, n => n.state != Active) {
      blockers[id] = "Offline"
    } else if unknown {
      blockers[id] = "MemoryUnknown"
    }
  }
  for template in templates {
    let paired = template.runtime.supports_multi_node
    let shown = Map([])
    let ordered = service.node_ids.copy()
    ordered.sort()
    for id in ordered {
      if shown.contains(id) {
        continue
      }
      let peer_id = if paired {
        sites
        .get(id)
        .map(site => site.0.cx7_peer)
        .filter(other => {
          other != id &&
          ordered.contains(other) &&
          sites.get(other).map_or(true, n => n.0.cx7_peer == id)
        })
      } else {
        None
      }
      if peer_id is Some(other) {
        shown[other] = ()
      }
      let block = if blockers.contains(id) {
        blockers.get(id)
      } else {
        peer_id.bind(other => blockers.get(other))
      }
      let fit = match (block, sites.get(id)) {
        (Some(reason), _) => reason
        (_, None) => "Offline"
        (_, Some((value, total))) =>
          company_fit(
            template,
            evidence,
            value,
            total,
            service.holds_resources(),
            peer?=peer_id.bind(other => sites.get(other)),
          )
      }
      let cached = artifacts.contains((id, template.artifact.digest)) &&
        (
          !paired ||
          peer_id.map_or(false, other => {
            artifacts.contains((other, template.artifact.digest))
          })
        )
      let last = if paired {
        None
      } else {
        recent.get((id, template.template_id, template.version))
      }
      let targets = results.get_or_init(
        (template.template_id, template.version),
        () => [],
      )
      let fields : Map[String, Json] = {
        "node_id": Json(id),
        "fit": Json(fit),
        "cached": Json(cached),
      }
      if peer_id is Some(other) {
        fields["peer_node_id"] = Json(other)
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
