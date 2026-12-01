///|
priv enum ResourceDeliveryFailure {
  ResourceSnapshotUnavailable(String)
  ResourceReservationRejected(String)
}

///|
fn resource_reservation_failure(
  locale : @i18n.Locale,
  error : Error,
) -> ResourceDeliveryFailure {
  // These responses reject the request before the controller accepts it.
  if [400, 403, 409].any(status => http_status_is(error, status)) {
    ResourceReservationRejected(
      resource_delivery_error(locale, error.to_string()),
    )
  } else {
    ResourceSnapshotUnavailable(
      console_copy(
        locale, "Could not confirm the reservation. Refresh resources to check its status.",
        "未能确认预留，请刷新资源核对状态。",
      ),
    )
  }
}

///|
fn resource_delivery_error(locale : @i18n.Locale, detail : String) -> String {
  if detail.contains("NodeUnavailable") {
    console_copy(
      locale, "Selected machines are not idle or lack fresh free-memory evidence. Stop their running workloads, wait for telemetry, then refresh.",
      "所选机器仍被占用或缺少最新可用内存数据。请先停止运行任务，等待监测更新后刷新。",
    )
  } else if detail.contains("UndertakingNotReady") {
    console_copy(
      locale, "This order still needs a valid signed undertaking, manager approval and full prepayment review, or its term has ended.",
      "该订单仍缺有效承诺函签署、甲方审批或足额到账核验，或租期已结束。",
    )
  } else if detail.contains("AllocationConflict") {
    console_copy(
      locale, "This order already has a different or releasing machine allocation. Refresh the order before retrying.",
      "该订单已有不同的机器分配或正在回收。请刷新订单后重试。",
    )
  } else {
    console_copy(
      locale, "Unable to update resource delivery. Refresh authorization and node occupancy before retrying; no workload was stopped by this action.",
      "无法更新资源交付。请刷新授权和节点占用后重试；此操作不会停止已有任务。",
    )
  }
}

///|
fn resource_delivery_read(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  if model.console.resource_delivery.loading {
    return (model, @rabbita.none)
  }
  let next = {
    ..model,
    console: {
      ..model.console,
      resource_delivery: { ..model.console.resource_delivery, loading: true, },
    },
  }
  (next, resource_delivery_command(next, false, false, emit))
}

///|
async fn finish_undertaking_allocation(
  order_id : String,
  submit : async () -> Bool,
  read : async () -> Array[@ui.UndertakingAllocationRow],
  wait : async () -> Unit noraise,
) -> Array[@ui.UndertakingAllocationRow] {
  if !submit() {
    return read()
  }
  let mut rows = []
  for _ in 0..<20 {
    wait()
    rows = read()
    let order = rows.iter().find_first(row => row.order_id == order_id)
    match order {
      Some({ status: "ReadyForNodes", .. }) => {
        ignore(submit())
        return read()
      }
      Some({ status: "ActivatingAccess", .. }) => ()
      _ => return rows
    }
  }
  rows
}

///|
fn resource_delivery_command(
  model : AppModel,
  reserve : Bool,
  allocate_undertaking : Bool,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  @rabbita.perform(result => emit(ResourcesLoaded(model.credential, result)), async fn() noraise {
    try {
      let panel = model.console.resource_delivery
      if reserve {
        guard panel.leases
          .iter()
          .find_first(lease => lease.key == panel.selected_lease)
          is Some(lease) &&
          panel.confirmed_idle &&
          !panel.selected_nodes.is_empty() else {
          raise Failure("select authorized resources")
        }
        let selected = model.console.nodes.filter(node => {
          panel.selected_nodes.contains(node.node_id)
        })
        guard selected.length() == panel.selected_nodes.length() else {
          raise Failure("refresh nodes")
        }
        let mut memory_mib = 2147483647
        for node in selected {
          guard node.memory_measured &&
            node.free_memory_mib >= 36864 &&
            node.total_memory_mib >= 49152 else {
            raise Failure("refresh measured free memory before reserving")
          }
          memory_mib = Int32::min(
            memory_mib,
            Int32::min(
              node.total_memory_mib - 16384,
              node.free_memory_mib - 4096,
            ),
          )
        }
        let request_body : @ui.ResourceReservationRequest = {
          reservation_id: panel.reservation_id,
          idempotency_key: panel.reservation_id,
          tenant_ref: lease.tenant_ref,
          organization_id: lease.organization_id,
          authority_ref: lease.authority_ref,
          lease_id: lease.lease_id,
          node_ids: panel.selected_nodes,
          starts_unix_ms: panel.reservation_starts_ms,
          expires_unix_ms: lease.expires_unix_ms,
          memory_mib_per_node: memory_mib,
          gpu_memory_mib_per_node: memory_mib,
          max_concurrency_per_node: 4,
        }
        let body : Json = {
          "request": request_body.to_json(),
          "readiness_confirmation": "reserve-idle-nodes:\{panel.reservation_id}",
        }
        let failure = try {
          ignore(
            request(
              "POST",
              model.endpoint,
              "/v1/resource-reservations",
              model.credential,
              body=body.stringify(),
            ),
          )
          None
        } catch {
          error =>
            Some(resource_reservation_failure(model.console.locale, error))
        }
        if failure is Some(failure) {
          return Err(failure)
        }
      }
      let read_undertakings = async fn() -> Array[@ui.UndertakingAllocationRow] {
        @json.from_json(
          parse_console_json(
            request(
              "GET",
              model.endpoint,
              "/v1/undertaking-allocations",
              model.credential,
            ),
          ),
        )
      }
      let undertaking_orders = if allocate_undertaking {
        guard panel.undertaking_orders
          .iter()
          .find_first(row => row.order_id == panel.selected_undertaking_order)
          is Some(order) &&
          panel.undertaking_confirmed_idle &&
          panel.undertaking_selected_nodes.length().to_int64() ==
          order.node_count else {
          raise Failure("select the exact approved undertaking node count")
        }
        let body : Json = {
          "order_id": order.order_id,
          "node_ids": Json(panel.undertaking_selected_nodes),
          "readiness_confirmation": "allocate-idle-nodes:\{order.order_id}",
        }
        let submit = async fn() -> Bool {
          let response = request(
            "POST",
            model.endpoint,
            "/v1/undertaking-allocations",
            model.credential,
            body=body.stringify(),
          )
          @json.parse(response) is { "status": "ActivatingAccess", .. }
        }
        finish_undertaking_allocation(
          order.order_id,
          submit,
          read_undertakings,
          () => @async.sleep(3000),
        )
      } else {
        read_undertakings()
      }
      let reservations : Array[@ui.ResourceReservationRow] = @json.from_json(
        parse_console_json(
          request(
            "GET",
            model.endpoint,
            "/v1/resource-reservations",
            model.credential,
          ),
        ),
      )
      let deliveries : Array[@ui.ResourceDeliveryRow] = @json.from_json(
        parse_console_json(
          request("GET", model.endpoint, "/v1/deliveries", model.credential),
        ),
      )
      let workspace : @workspace.WorkspaceDirectorySnapshot = @json.from_json(
        parse_console_json(
          request("GET", model.endpoint, "/v1/workspace", model.credential),
        ),
      )
      let portal : @portal.PortalSnapshot = @json.from_json(
        parse_console_json(
          request(
            "GET",
            model.endpoint,
            "/v1/portal/operator/snapshot",
            model.credential,
          ),
        ),
      )
      let now = current_unix_ms()
      let leases : Array[@ui.ResourceLeaseOption] = []
      for lease in workspace.leases {
        if lease.state != Active ||
          lease.access != Developer ||
          lease.starts_unix_ms > now ||
          lease.expires_unix_ms <= now {
          continue
        }
        guard workspace.users
          .iter()
          .find_first(user => {
            user.subject_ref == lease.subject_ref && user.state == UserActive
          })
          is Some(user) else {
          continue
        }
        let grants = workspace.access_grants.filter(grant => {
          grant.user_id == user.user_id &&
          grant.tenant_ref == lease.tenant_ref &&
          grant.state == GrantActive &&
          grant.access == Developer &&
          grant.starts_unix_ms <= now &&
          grant.expires_unix_ms > now
        })
        grants.sort_by_key(grant => (grant.expires_unix_ms, grant.grant_id))
        guard grants.last() is Some(grant) else { continue }
        for membership in portal.memberships {
          if membership.active &&
            membership.subject_ref == lease.subject_ref &&
            membership.tenant_ref == lease.tenant_ref {
            leases.push({
              key: "\{lease.lease_id}:\{membership.organization_id}",
              label: "\{user.display_name} · \{membership.organization_id}",
              tenant_ref: lease.tenant_ref,
              organization_id: membership.organization_id,
              authority_ref: grant.grant_id,
              lease_id: lease.lease_id,
              expires_unix_ms: Int64::min(
                lease.expires_unix_ms,
                grant.expires_unix_ms,
              ),
            })
          }
        }
      }
      Ok({
        ..@ui.default_resource_delivery_panel(),
        reservations,
        deliveries,
        undertaking_orders,
        leases,
        loaded: true,
      })
    } catch {
      error =>
        Err(
          ResourceSnapshotUnavailable(
            if allocate_undertaking {
              resource_delivery_error(model.console.locale, error.to_string())
            } else {
              console_copy(
                model.console.locale,
                "Could not refresh resource delivery. Retry the refresh before reserving.",
                "未能刷新资源交付。请先刷新，再提交预留。",
              )
            },
          ),
        )
    }
  })
}
