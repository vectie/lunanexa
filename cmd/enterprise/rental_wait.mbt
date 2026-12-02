///|
priv enum RentalWaitResult {
  Company(Array[@enterprise_ui.SelfServiceOrganizationView])
  Access(@portal.EnterpriseSelfView)
  MembershipDenied(String)
  Applications(Array[DesktopClientResponse])
  Scans(Array[@offline_commerce.OfflineArtifactSummary])
}

///|
fn rental_wait_active(
  model : AppModel,
  generation : Int64,
  organization : String,
) -> Bool {
  !model.demo_mode &&
  !model.token.is_empty() &&
  model.contract_poll_generation == generation &&
  model.portal.selected_organization_id.unwrap_or("") == organization &&
  (
    (
      model.portal.route == SelfService &&
      model.portal.self_service.step == Organization
    ) ||
    (
      (
        model.portal.route == LeaseRequests ||
        model.portal.route == Overview ||
        model.portal.route == DesktopIde
      ) &&
      (waiting_for_lease_approval(model) || waiting_for_application(model))
    ) ||
    (
      model.portal.route == ContractDocuments &&
      model.portal.contract_documents.confirmation
      is Some(SubmitUndertaking(_, _, _, _))
    )
  )
}

///|
fn rental_wait_timer(
  model : AppModel,
  remaining : Int32,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  let generation = model.contract_poll_generation
  let organization = model.portal.selected_organization_id.unwrap_or("")
  @rabbita.perform(message => emit(message), async fn() noraise {
    ignore(
      contract_preview_delay_promise(if remaining < 0 { 10000 } else { 3000 }).wait(),
    ) catch {
      _ => ()
    }
    RentalWaitDue(generation, organization, remaining)
  })
}

///|
fn start_rental_wait(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let pending_company = model.portal.organizations.any(value => {
    Some(value.organization.organization_id) ==
    model.portal.selected_organization_id &&
    value.organization.state == PendingVerification
  })
  let scan = model.portal.route == ContractDocuments &&
    model.portal.contract_documents.confirmation
    is Some(SubmitUndertaking(_, _, _, _))
  let observe_applications = application_observation_eligible(model)
  if !pending_company &&
    !scan &&
    !waiting_for_lease_approval(model) &&
    !waiting_for_membership(model) &&
    !waiting_for_application(model) &&
    !observe_applications {
    return (model, @rabbita.none)
  }
  let next = {
    ..model,
    contract_poll_generation: model.contract_poll_generation + 1L,
  }
  let rental_wait = if rental_wait_active(
      next,
      next.contract_poll_generation,
      next.portal.selected_organization_id.unwrap_or(""),
    ) {
    rental_wait_timer(next, if scan { 100 } else { -1 }, emit)
  } else {
    @rabbita.none
  }
  let cmd = if observe_applications {
    @rabbita.batch([rental_wait, start_application_observation(next, emit)])
  } else {
    rental_wait
  }
  (next, cmd)
}

///|
fn rental_wait_request(
  model : AppModel,
  generation : Int64,
  organization : String,
  remaining : Int32,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  @rabbita.perform(message => emit(message), async fn() noraise {
    let result = try {
      if !onboarding_page_visible() {
        Err("page_hidden")
      } else if waiting_for_application(model) {
        Ok(Applications(request_application_clients(model)))
      } else if model.portal.route == SelfService {
        Ok(Company(load_self_service_organizations(model, timeout_ms=10000)))
      } else if model.portal.route != ContractDocuments {
        Ok(Access(load_company_self(model)))
      } else {
        let orders : Array[@offline.CommercialOrder] = @json.from_json(
          @json.parse(model.request("GET", "/v1/offline-commerce/self/orders")),
        )
        let packet = model.portal.contract_documents.packets
          .iter()
          .find_first(packet => {
            Some(packet.packet_id) ==
            model.portal.contract_documents.selected_packet_id
          })
        let artifacts : Array[@offline_commerce.OfflineArtifactSummary] = []
        for order in orders {
          if !packet.map_or(false, packet => packet.order_ref == order.order_id) {
            continue
          }
          for id in order.artifact_ids {
            let value : OfflineArtifactView = @json.from_json(
              @json.parse(
                model.request(
                  "GET",
                  "/v1/offline-commerce/self/artifacts/\{id}",
                ),
              ),
            )
            artifacts.push({
              artifact_id: value.artifact_id,
              order_id: value.order_id,
              kind: value.kind,
              revision: value.revision,
              media_type: value.media_type,
              byte_count: value.byte_count,
              sha256: value.sha256,
              scan_state: value.scan_state,
              review_state: value.review_state,
              submitted_by: "customer-evidence",
              created_unix_ms: value.created_unix_ms,
            })
          }
        }
        Ok(Scans(artifacts))
      }
    } catch {
      CompanySelfReadError::SelectedOrganizationDenied(organization_id) =>
        Ok(MembershipDenied(organization_id))
      _ => Err("refresh_failed")
    }
    RentalWaitLoaded(generation, organization, remaining, result)
  })
}

///|
fn apply_rental_wait(
  model : AppModel,
  generation : Int64,
  organization : String,
  remaining : Int32,
  result : Result[RentalWaitResult, String],
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard rental_wait_active(model, generation, organization) else {
    return (model, @rabbita.none)
  }
  let mut pending = false
  let next = match result {
    Ok(MembershipDenied(organization_id)) =>
      return recover_denied_organization(model, organization_id, emit)
    Ok(Applications(clients)) => {
      if clients.any(client => client.ready) {
        return (model, load_command(model, emit))
      }
      return (model, rental_wait_timer(model, remaining, emit))
    }
    Ok(Access(view)) => {
      // Refresh the application catalog only when authority or approvals change.
      // Ordinary checks read one small projection and retain every input draft.
      if view.lease_requests == model.portal.lease_requests &&
        view.membership == model.portal.membership.unwrap() &&
        view.agreements == model.portal.agreements {
        return (model, rental_wait_timer(model, remaining, emit))
      }
      return (model, load_command(model, emit))
    }
    Ok(Company(organizations)) if model.portal.route == SelfService => {
      if waiting_for_membership(model) {
        let customers = organizations.filter(value => {
          value.membership.active &&
          !model.portal.trial.map_or(false, trial => {
            value.membership.organization_id == trial.organization_id &&
            value.membership.tenant_ref == trial.tenant_ref
          })
        })
        if !customers.is_empty() {
          return update(
            model,
            Outcome(
              OrganizationsLoaded(
                model.session_generation,
                organizations,
                if customers.length() == 1 {
                  Some(customers[0].organization.organization_id)
                } else {
                  None
                },
                model.portal.account,
              ),
            ),
            emit,
          )
        }
        return (model, rental_wait_timer(model, remaining, emit))
      }
      guard preferred_organization(organizations, organization) is Some(current) else {
        return update(
          model,
          Outcome(
            OrganizationsLoaded(
              model.session_generation,
              organizations,
              Some(organization),
              model.portal.account,
            ),
          ),
          emit,
        )
      }
      pending = current.organization.state == PendingVerification
      let portal = { ..model.portal, organizations, }
      if @enterprise_ui.organization_verification_needs_retry(model.portal) &&
        !@enterprise_ui.organization_verification_needs_retry(portal) {
        {
          ..model,
          portal: {
            ..portal,
            self_service: { ..portal.self_service, action_error: None, },
          },
        }
      } else {
        { ..model, portal, }
      }
    }
    Ok(Scans(artifacts)) if model.portal.route == ContractDocuments => {
      pending = !artifacts.any(artifact => artifact.kind == ExecutedContractScan) ||
        artifacts.any(artifact => {
          artifact.kind == ExecutedContractScan &&
          artifact.scan_state == AwaitingScan
        })
      let documents = model.portal.contract_documents
      let signed = artifacts.filter(artifact => {
        artifact.kind == ExecutedContractScan &&
        artifact.scan_state == ScanPassed &&
        artifact.review_state != ReviewRejected
      })
      let documents = {
        ..documents,
        signed_artifacts: [
          ..documents.signed_artifacts.filter(item => {
            !artifacts.any(artifact => artifact.order_id == item.0)
          }),
          ..signed.map(artifact => {
            (
              artifact.order_id,
              artifact.artifact_id,
              "v\{artifact.revision}",
              artifact.created_unix_ms,
            )
          }),
        ],
        loading: false,
        success_message: if pending {
          Some(
            portal_copy(
              model.portal.locale,
              "Checking the uploaded scan…",
              "正在检查上传的扫描件…",
            ),
          )
        } else if !signed.is_empty() {
          Some(
            portal_copy(
              model.portal.locale,
              "Scan ready. Confirm the signing date to submit.",
              "扫描件已就绪，请确认签署日期并提交。",
            ),
          )
        } else {
          None
        },
        error_message: if !pending && signed.is_empty() {
          Some(
            portal_copy(
              model.portal.locale,
              "The scan was rejected. Upload a corrected file.",
              "扫描件未通过检查，请重新上传。",
            ),
          )
        } else {
          None
        },
      }
      let documents = if pending {
        documents
      } else {
        documents.select_only_signed_scan()
      }
      { ..model, portal: { ..model.portal, contract_documents: documents, }, }
    }
    _ => model
  }
  if remaining < 0 && (pending || result is Err(_)) {
    return (next, rental_wait_timer(next, remaining, emit))
  }
  if pending && remaining > 1 {
    return (next, rental_wait_timer(next, remaining - 1, emit))
  }
  if pending || result is Err(_) {
    let notice = portal_copy(
      model.portal.locale,
      "Automatic check paused. Refresh to try again.",
      "自动检查已暂停，请刷新重试。",
    )
    return (
      {
        ..next,
        portal: {
          ..next.portal,
          contract_documents: {
            ..next.portal.contract_documents,
            error_message: Some(notice),
          },
          self_service: {
            ..next.portal.self_service,
            action_error: Some(notice),
          },
        },
      },
      @rabbita.none,
    )
  }
  if result is Ok(Company(_)) {
    (next, load_command(next, emit))
  } else {
    (next, @rabbita.none)
  }
}
