///|
#derive(FromJson)
priv struct NodeOwnershipRead {
  node_id : String
  tenant_ref : String
  organization_id : String
  display_name : String
  service_id : String?
  model_alias : String?
  generation : Int64?
  desired_running : Bool?
  issue : String?
}

///|
fn node_ownership_labels(
  rows : Array[NodeOwnershipRead],
) -> Map[String, String] {
  let owners : Map[String, String] = Map([])
  let identities : Map[String, String] = Map([])
  for row in rows {
    if row.tenant_ref == "" {
      continue
    }
    let identity = row.tenant_ref + "/" + row.organization_id
    if identities.get(row.node_id) is Some(previous) && previous != identity {
      owners[row.node_id] = "Conflicting allocations / 分配冲突"
    } else if !owners
      .get(row.node_id)
      .map_or(false, value => value.has_prefix("Conflicting")) {
      identities[row.node_id] = identity
      owners[row.node_id] = row.display_name
    }
  }
  owners
}

///|
async fn load_node_ownership(
  endpoint : String,
  token : String,
) -> (Map[String, String], Array[@ui.ServiceAllocation]) {
  let rows : Array[NodeOwnershipRead] = @json.from_json(
    parse_console_json(
      request("POST", endpoint, "/v1/operator/node-ownership", token, body="{}"),
    ),
  )
  let serving : Array[@ui.ServiceAllocation] = []
  for row in rows {
    if row.desired_running == Some(true) &&
      row.service_id is Some(id) &&
      row.model_alias is Some(model) &&
      row.generation is Some(generation) {
      serving.push({
        id,
        model,
        generation,
        node: row.node_id,
        company: row.display_name,
        issue: row.issue.unwrap_or(""),
      })
    }
  }
  (node_ownership_labels(rows), serving)
}
