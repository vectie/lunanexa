///|
/// Retain the order reference on the way to the billing form or rental packet.
/// Never infer a connection from order state or a reservation alone.
fn compute_pending(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> Array[@rabbita.Html] {
  guard customer_organization_ready(state) &&
    state.membership is Some(membership) else {
    return []
  }
  let locale = state.locale
  let rows = []
  let leases = Map([])
  for machine in state.machine_access.machines {
    leases[machine.lease_ref] = true
  }
  for order in state.self_service.orders {
    guard order.kind == BareGpu else { continue }
    let action = match order.status {
      _ if order.closeout_pending =>
        copy(locale, "Check order status", "核对订单")
      AwaitingPayment if !order.payment_confirmed =>
        copy(locale, "Continue payment", "继续付款")
      PaymentSettled
      | ProvisioningOrder
      | CancellationPending
      | TerminationPending
      | CompensationPending
      | AwaitingPayment => copy(locale, "View progress", "查看进度")
      ActiveOrder if !leases.contains(order.lease_ref.unwrap_or("")) =>
        copy(locale, "Check SSH access", "核对 SSH 访问")
      _ => continue
    }
    rows.push(
      compute_order_row(
        order.gpu_sku + " · " + order.display_amount,
        order.order_id,
        order_status_label(locale, order.status),
        action,
        self_service_command(emit, ResumeMachineOrder(order.order_id)),
        state.self_service.action_loading,
      ),
    )
  }
  let data = {
    ..state.offline_commerce,
    contract_packets: state.contract_documents.packets,
  }
  for order in data.orders {
    guard order.organization_id == membership.organization_id &&
      order.tenant_ref == membership.tenant_ref &&
      order.requested_undertaking_term is Some(_) else {
      continue
    }
    let document = order.state
      is (PendingOfflineExecution | PendingEvidenceUpload | NeedsCorrection) &&
      !@offline_commerce.rental_packet(data, order).map_or(false, p => {
        p.state == Effective
      })
    let status = match order.state {
      Draft => copy(locale, "Waiting for quote", "等待报价")
      Quoted => copy(locale, "Waiting for quote release", "等待发布报价")
      PendingInternalApproval =>
        copy(locale, "Awaiting approval", "等待审批")
      PendingOfflineExecution | PendingEvidenceUpload if document =>
        copy(locale, "Documents pending", "待提交材料")
      PendingOfflineExecution | PendingEvidenceUpload =>
        copy(locale, "Check remaining evidence", "核对剩余凭证")
      NeedsCorrection => copy(locale, "Correction requested", "待补正")
      UnderReconciliation => copy(locale, "Under review", "核验中")
      FulfillmentPending => copy(locale, "Awaiting allocation", "待分配")
      ReversalPending =>
        copy(locale, "Access revocation pending", "访问权限撤销中")
      ReversalManualIntervention =>
        copy(locale, "Operator action required", "等待运营处理")
      _ => continue
    }
    let (action, message) = if document {
      (
        copy(locale, "Open rental document", "打开租赁文件"),
        EnterpriseMessage::OfflineCommerce(
          OpenContractDocuments(order.order_id),
        ),
      )
    } else {
      (
        copy(locale, "View order", "查看订单"),
        ContractDocuments(OpenOrder(order.order_id)),
      )
    }
    rows.push(
      compute_order_row(
        copy(locale, "Company rental", "企业租用"),
        order.order_id,
        status,
        action,
        command(emit, message),
        data.loading,
      ),
    )
  }
  rows
}

///|
fn compute_order_row(
  product : String,
  id : String,
  status : String,
  label : String,
  action : @rabbita.Cmd,
  busy : Bool,
) -> @rabbita.Html {
  @html.li([
    @html.div([@html.strong(product), @html.small(id)]),
    @html.span(status),
    @html.button(
      type_="button",
      class="quiet-button",
      disabled=busy,
      on_click=action,
      label,
    ),
  ])
}

///|
fn compute_view(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let machine = { ..state.machine_access, locale: state.locale, }
  let reservations = state.deliveries.options.reservations.filter(item => {
    item.expires_at_ms > state.machine_access.now_unix_ms
  })
  let focused = machine.focused_lease is Some(_)
  let pending = if focused { [] } else { compute_pending(state, emit) }
  let show_access = !machine.machines.is_empty() ||
    focused ||
    machine.refreshing ||
    machine.refresh_error is Some(_) ||
    (reservations.is_empty() && pending.is_empty())
  let access = if show_access {
    match emit {
      Some(send) =>
        @machine_access.interactive_view(
          machine,
          send.map(message => MachineAccess(message)),
        )
      None => @machine_access.view(machine)
    }
  } else {
    @html.nothing
  }
  if focused {
    return access
  }
  let styles =
    #|.compute-orders ul{padding:0;margin:0;list-style:none}.compute-orders li{display:grid;grid-template-columns:minmax(0,1fr) auto auto;gap:1rem;align-items:center;padding:.75rem 0;border-bottom:1px solid var(--line)}.compute-orders small{display:block;overflow-wrap:anywhere;color:var(--muted)}.compute-orders h2{margin:0}.compute-orders button{min-height:44px}@media(max-width:38rem){.compute-orders li{grid-template-columns:minmax(0,1fr) auto;gap:.4rem}.compute-orders li button{grid-row:1/3;grid-column:2}}
  let activation_due = state.deliveries.company_workspace.map_or(false, value => {
    value.status == "NeedsActivation"
  })
  let active_gpu = state.deliveries.operations.any(item => {
    item.kind == "GpuContainer"
  })
  let waiting_on_order = reservations.is_empty() && !pending.is_empty()
  let reserved_for_model = !reservations.is_empty() &&
    state.deliveries.external_model is Some(_) &&
    !state.deliveries.options.templates.any(item => item.kind == "GpuContainer")
  @html.div(class="page-stack", [
    access,
    if pending.is_empty() {
      @html.nothing
    } else {
      @html.section(class="compute-orders", [
        @html.style_tag(styles),
        @html.h2(copy(state.locale, "Orders in progress", "进行中的订单")),
        @html.ul(pending),
      ])
    },
    if !reservations.is_empty() {
      @html.section(class="welcome-panel", [
        @html.div(
          [
            @html.h2(
              copy(
                state.locale,
                "Company reserved machines",
                "公司预留机器",
              ),
            ),
            ..reservations.map(item => {
              @html.p(
                "\{item.node_count} " +
                copy(state.locale, "machines · until ", "台 · 到期于 ") +
                @contractdoc.format_unix_ms_beijing(item.expires_at_ms),
              )
            }),
            if machine.machines.is_empty() &&
              !machine.refreshing &&
              machine.refresh_error is None {
              @html.p(
                copy(
                  state.locale,
                  "Compute reserved; direct machine sign-in is not enabled.",
                  "算力已预留；尚未开通直接登录机器。",
                ),
              )
            } else {
              @html.nothing
            },
          ],
        ),
        @html.div(class="record-actions", [
          if !show_access {
            @controls.icon_button(
              Refresh,
              copy(state.locale, "Refresh machine access", "刷新机器访问"),
              command(emit, MachineAccess(RefreshMachines)),
            )
          } else {
            @html.nothing
          },
          match state.deliveries.external_model {
            Some(service) if service.ready &&
              !activation_due &&
              state.deliveries.error is None =>
              @html.button(
                type_="button",
                class="primary-button",
                on_click=command(emit, ModelDesk(OpenSection(Reserved))),
                copy(state.locale, "Open model API", "打开模型 API") +
                " · " +
                service.model_alias,
              )
            _ => @html.nothing
          },
        ]),
      ])
    } else {
      @html.nothing
    },
    shared_trial_panel(state, emit),
    if state.deliveries.error is None &&
      !activation_due &&
      !active_gpu &&
      (waiting_on_order || reserved_for_model) {
      @html.nothing
    } else {
      delivery_panel_view(state, emit, "GpuContainer")
    },
  ])
}
