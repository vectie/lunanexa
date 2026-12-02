///|
const CONTRACT_SNAPSHOT_PATH = "/v1/contract-documents/operator/snapshot"

///|
priv enum ContractApprovalResult {
  ContractApprovalObserved(@contractdoc.ContractApproval)
  ContractApprovalUnconfirmed
  ContractApprovalSessionExpired
}

///|
fn same_contract_approval(
  reviewed : @contractdoc.ContractApproval,
  observed : @contractdoc.ContractApproval,
) -> Bool {
  {
    ..observed,
    status: reviewed.status,
    decided_by: reviewed.decided_by,
    decided_unix_ms: reviewed.decided_unix_ms,
    decision_reason: reviewed.decision_reason,
  } ==
  reviewed
}

///|
fn approval_in_contract_scope(
  documents : @contract_documents.ContractDocumentsState,
  approval : @contractdoc.ContractApproval,
) -> Bool {
  let tenant = documents.selected_tenant_ref.unwrap_or(
    documents.packets.get(0).map_or("", packet => packet.tenant_ref),
  )
  documents.packets.any(packet => {
    packet.packet_id == approval.packet_id &&
    (tenant == "" || packet.tenant_ref == tenant)
  })
}

///|
fn dismiss_contract_approval_confirmation(
  documents : @contract_documents.ContractDocumentsState,
) -> @contract_documents.ContractDocumentsState {
  match documents.confirmation {
    Some(ApprovePending(_)) | Some(RejectApproval(_, _)) =>
      { ..documents, confirmation: None, }
    _ => documents
  }
}

///|
fn clear_contract_approval_request(
  state : @ui.ConsoleState,
) -> @ui.ConsoleState {
  let documents = dismiss_contract_approval_confirmation(
    state.contract_documents,
  )
  {
    ..state,
    contract_approval_request: None,
    contract_documents: {
      ..documents,
      loading: documents.loading && state.contract_approval_request is None,
    },
  }
}

///|
async fn post_contract_approval(
  model : AppModel,
  reviewed : @contractdoc.ContractApproval,
  reason : String?,
) -> ContractApprovalResult noraise {
  let action = if reason is Some(_) { "reject" } else { "approve" }
  let body = reason.map_or("", text => ({ "reason": text } : Json).stringify())
  try {
    let observed : @contractdoc.ContractApproval = @json.from_json(
      parse_console_json(
        request(
          "POST",
          model.endpoint,
          "/v1/contract-documents/operator/approvals/\{reviewed.approval_id}:\{action}",
          model.credential,
          body~,
          timeout_ms=15000,
        ),
      ),
    )
    let expected : @contractdoc.ContractApprovalStatus = if reason is Some(_) {
      Rejected
    } else {
      Applied
    }
    if same_contract_approval(reviewed, observed) &&
      observed.status == expected &&
      observed.decision_reason == reason &&
      observed.decided_by is Some(_) &&
      observed.decided_unix_ms is Some(_) {
      ContractApprovalObserved(observed)
    } else {
      ContractApprovalUnconfirmed
    }
  } catch {
    error if http_status_is(error, 401) => ContractApprovalSessionExpired
    _ => ContractApprovalUnconfirmed
  }
}

///|
fn start_contract_approval(
  model : AppModel,
  action : @contract_documents.ContractDocumentConfirmation,
  approval_id : String,
  reason : String?,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let state = model.console
  let documents = state.contract_documents
  guard state.operator_authenticated &&
    state.route == ContractDocuments &&
    model.console_read_groups.get(ContractReads) == Some(ReadReady) &&
    state.contract_approval_request is None &&
    !documents.loading &&
    documents.confirmation == Some(action) &&
    reason.map_or(true, text => text.trim() != "") &&
    documents.approvals
    .iter()
    .find_first(approval => {
      approval.approval_id == approval_id &&
      (
        approval.status == Pending ||
        (reason is None && approval.status == Approved)
      ) &&
      approval_in_contract_scope(documents, approval)
    })
    is Some(reviewed) else {
    return (model, @rabbita.none)
  }
  let id = random_identifier("contract-approval")
  let credential = model.credential
  (
    {
      ..model,
      console: {
        ..state,
        contract_approval_request: Some(id),
        contract_documents: documents.update(ConfirmAction(action)),
      },
    },
    @rabbita.perform(
      result => emit(Outcome(ContractApprovalChecked(id, credential, result))),
      async fn() noraise { post_contract_approval(model, reviewed, reason) },
    ),
  )
}

///|
fn apply_contract_approval_result(
  model : AppModel,
  id : String,
  credential : String,
  result : ContractApprovalResult,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let state = model.console
  guard state.operator_authenticated &&
    model.credential == credential &&
    state.contract_approval_request == Some(id) else {
    return (model, @rabbita.none)
  }
  if result is ContractApprovalSessionExpired {
    return (console_session_lost(model), @rabbita.none)
  }
  let documents = state.contract_documents
  let visible = state.route == ContractDocuments
  let (approvals, success_message) = match result {
    ContractApprovalObserved(receipt) => {
      let remaining = documents.approvals.filter(approval => {
        !same_contract_approval(approval, receipt)
      })
      let notice = if visible && approval_in_contract_scope(documents, receipt) {
        Some(
          if receipt.status == Applied {
            console_copy(
              state.locale,
              "Contract approval applied.",
              "合同审批已通过。",
            )
          } else {
            console_copy(
              state.locale,
              "Contract approval rejected.",
              "合同审批已拒绝。",
            )
          },
        )
      } else {
        state.success_message
      }
      (remaining, notice)
    }
    _ => (documents.approvals, state.success_message)
  }
  let groups = model.console_read_groups.copy()
  groups.remove(ContractReads)
  // A core refresh started before the decision may have warmed this endpoint.
  // Its response is too early to reconcile the approval.
  let base = if model.endpoint.has_suffix("/") {
    model.endpoint[:-1].to_owned()
  } else {
    model.endpoint
  }
  discard_prefetched_get(base + CONTRACT_SNAPSHOT_PATH)
  let next = {
    ..model,
    console_read_groups: groups,
    console: {
      ..state,
      contract_approval_request: None,
      contract_documents: { ..documents, approvals, loading: false, },
      success_message,
      error_message: if visible && result is ContractApprovalUnconfirmed {
        Some(
          console_copy(
            state.locale,
            "Approval decision unconfirmed. Review the current task.",
            "审批结果尚未确认，请核对当前待办。",
          ),
        )
      } else {
        state.error_message
      },
    },
  }
  if visible || state.route == OfflineCommerce {
    schedule_deferred_reads(next, ContractDocuments, emit)
  } else {
    (next, @rabbita.none)
  }
}
