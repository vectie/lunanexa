///|
/// The inbox selects records already returned for this company. Never use a
/// source receipt as a route, and never direct a stale link to another record.
priv enum InboxDestination {
  Lease(String)
  Order(String)
  Contract(String)
  Section(EnterpriseRoute)
}

///|
fn inbox_destination(
  state : EnterpriseState,
  event : @notifications.NotificationEvent,
) -> InboxDestination? {
  guard state.membership is Some(membership) &&
    membership.active &&
    state.selected_organization_id == Some(membership.organization_id) &&
    event.audience ==
    Subject(
      tenant_ref=membership.tenant_ref,
      subject_ref=membership.subject_ref,
    ) else {
    return None
  }
  match event.code {
    "LeaseAccessReady"
    | "LeaseExpiring"
    | "LeaseTerminating"
    | "LeaseCompleted"
    | "LeaseRequestApproved" => {
      if event.parameters.get("lease_ref") is Some(id) &&
        state.machine_access.machines.any(machine => machine.lease_ref == id) {
        return Some(Lease(id))
      }
      if event.parameters.get("request_ref") is Some(id) &&
        state.lease_requests.any(request => {
          request.submission.request_id == id &&
          request.submission.organization_id == membership.organization_id
        }) {
        Some(Section(LeaseRequests))
      } else {
        None
      }
    }
    "ContractExpiring" | "AccessCredentialsRevoked" => {
      guard event.parameters.get("packet_id") is Some(id) &&
        state.contract_documents.packets.any(packet => {
          packet.packet_id == id &&
          packet.organization_id == membership.organization_id &&
          packet.tenant_ref == membership.tenant_ref
        }) else {
        return None
      }
      Some(Contract(id))
    }
    "OfflineDocumentsRequired" => {
      guard event.parameters.get("order_id") is Some(id) &&
        state.offline_commerce.orders.any(order => {
          order.order_id == id &&
          order.organization_id == membership.organization_id &&
          order.tenant_ref == membership.tenant_ref
        }) else {
        return None
      }
      Some(Order(id))
    }
    "AgreementActionRequired" => {
      guard event.parameters.get("agreement_ref") is Some(id) &&
        state.agreements.any(item => {
          item.agreement_id == id &&
          item.organization_id == membership.organization_id
        }) else {
        return None
      }
      Some(Section(Agreements))
    }
    "TrialExpiring" | "TrialExpirySoon" if state.company_trial() is Some(_) =>
      Some(Section(SelfService))
    _ => None
  }
}

///|
fn EnterpriseState::open_notification(
  self : EnterpriseState,
  notification_id : String,
) -> EnterpriseState {
  guard self.route == Notifications &&
    self.inbox_status is (Ready | Unconfirmed) &&
    self.notifications
    .iter()
    .find_first(record => record.event.notification_id == notification_id)
    is Some(record) &&
    inbox_destination(self, record.event) is Some(destination) else {
    return self
  }
  match destination {
    Lease(id) => {
      let next = self.update(Navigate(MachineAccess))
      {
        ..next,
        machine_access: { ..next.machine_access, focused_lease: Some(id), },
      }
    }
    Contract(id) =>
      self
      .update(Navigate(ContractDocuments))
      .update(ContractDocuments(ClearOrderContext))
      .update(ContractDocuments(SelectPacket(id)))
    Order(id) =>
      self
      .update(Navigate(OfflineCommerce))
      .update(OfflineCommerce(SelectOrder(id)))
    Section(route) => self.update(Navigate(route))
  }
}

///|
fn inbox_actions(
  state : EnterpriseState,
  record : @notifications.NotificationRecord,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let target = inbox_destination(state, record.event)
  if target is None && record.lifecycle != Unread {
    return @html.nothing
  }
  let id = record.event.notification_id
  @html.div(class="record-actions", [
    if target is Some(destination) {
      @html.button(
        type_="button",
        class="primary-action",
        disabled=state.inbox_status == Saving,
        on_click=command(emit, OpenNotification(id)),
        match destination {
          Lease(_) => copy(state.locale, "View machine", "查看机器")
          Contract(_) => copy(state.locale, "View contract", "查看合同")
          Order(_) => copy(state.locale, "Open order", "查看订单")
          Section(route) => route_label(state.locale, route)
        },
      )
    } else {
      @html.nothing
    },
    if record.lifecycle == Unread {
      @html.button(
        type_="button",
        class="quiet-button",
        disabled=state.inbox_status == Saving,
        on_click=command(emit, MarkNotificationRead(id, record.generation)),
        enterprise_copy(state.locale, MarkAsRead),
      )
    } else {
      @html.nothing
    },
  ])
}
