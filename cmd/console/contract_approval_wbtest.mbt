///|
fn contract_approval_handoff_fixture() -> (
  @contractdoc.ContractApproval,
  AppModel,
) {
  let base = deferred_read_test_model(ContractDocuments)
  let documents = @ui.demo_state().contract_documents
  let packet = documents.packets[0]
  let selected = documents.packets[1]
  let approval : @contractdoc.ContractApproval = {
    approval_id: "approval-handoff",
    packet_id: packet.packet_id,
    action: "close:Expired",
    expected_revision: packet.revision,
    payload: {
      evidence_sha256: None,
      signed_on: None,
      kind: Some(Expired),
      reason: Some("term ended"),
      amount_minor_units: None,
      packet_values_sha256: None,
    },
    initiator: "operator-first",
    created_unix_ms: 1000L,
    status: Pending,
    decided_by: None,
    decided_unix_ms: None,
    decision_reason: None,
  }
  (
    approval,
    {
      ..base,
      console_read_groups: Map([
        (ContractReads, ReadReady),
        (CommerceReads, ReadReady),
      ]),
      console: {
        ..base.console,
        contract_documents: {
          ..documents,
          approvals: [approval],
          selected_tenant_ref: Some(packet.tenant_ref),
          selected_packet_id: Some(selected.packet_id),
          selected_form: Some(MasterLease),
          draft_values: [{ field_id: "lease.start_date", value: "2027-02-01", }],
        },
      },
    },
  )
}

///|
fn decided_contract_approval(
  approval : @contractdoc.ContractApproval,
  reason : String?,
) -> @contractdoc.ContractApproval {
  {
    ..approval,
    status: if reason is Some(_) {
      Rejected
    } else {
      Applied
    },
    decided_by: Some("operator-second"),
    decided_unix_ms: Some(2000L),
    decision_reason: reason,
  }
}

///|
test "contract approve and reject receipts survive changing pages without a background read" {
  let (approval, original) = contract_approval_handoff_fixture()
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  for reason in [None, Some("Evidence incomplete")] {
    let id = approval.approval_id
    let (reviewing, action) = match reason {
      None =>
        (
          update_live(
            original,
            Console(ContractDocuments(ApproveApproval(id))),
            emit,
          ).0,
          @contract_documents.ApprovePending(id),
        )
      Some(reason) =>
        (
          update_live(
            update_live(
              original,
              Console(ContractDocuments(BeginRejectApproval(id))),
              emit,
            ).0,
            Console(
              ContractDocuments(
                ConfirmationInputChanged(RejectionReason, reason),
              ),
            ),
            emit,
          ).0,
          RejectApproval(id, reason),
        )
    }
    let confirm = Console(ContractDocuments(ConfirmAction(action)))
    let (submitting, _) = update_live(reviewing, confirm, emit)
    let request_id = submitting.console.contract_approval_request.unwrap()
    assert_true(submitting.console.contract_documents.loading)
    assert_true(update_live(submitting, confirm, emit).0 == submitting)
    let (away, _) = update_live(submitting, Console(Navigate(Policies)), emit)
    let (earlier_read, _) = begin_deferred_read(away, ContractReads, emit)
    let earlier_id = pending_read_id(earlier_read, ContractReads)
    let receipt = ContractApprovalObserved(
      decided_contract_approval(approval, reason),
    )
    assert_true(
      update_live(
        earlier_read,
        Outcome(
          ContractApprovalChecked("other-operation", away.credential, receipt),
        ),
        emit,
      ).0 ==
      earlier_read,
    )
    assert_true(
      update_live(
        earlier_read,
        Outcome(
          ContractApprovalChecked(request_id, "previous-session", receipt),
        ),
        emit,
      ).0 ==
      earlier_read,
    )
    let (resolved, _) = update_live(
      earlier_read,
      Outcome(ContractApprovalChecked(request_id, away.credential, receipt)),
      emit,
    )
    assert_false(resolved.console_read_groups.contains(ContractReads))
    assert_eq(resolved.console.success_message, None)
    assert_true(resolved.console.contract_documents.approvals.is_empty())
    let (returned, _) = update_live(
      resolved,
      Console(Navigate(ContractDocuments)),
      emit,
    )
    let fresh_id = pending_read_id(returned, ContractReads)
    let documents = original.console.contract_documents
    let late = Outcome(
      DeferredReadLoaded(
        original.console.locale,
        ContractReads,
        earlier_id,
        GroupContracts({ documents, }),
      ),
    )
    assert_true(update_live(returned, late, emit).0 == returned)
    let fresh = Outcome(
      DeferredReadLoaded(
        original.console.locale,
        ContractReads,
        fresh_id,
        GroupContracts({ documents: { ..documents, approvals: [], }, }),
      ),
    )
    let (reopened, _) = update_live(returned, fresh, emit)
    assert_true(
      reopened.console_read_groups.get(ContractReads) is Some(ReadReady),
    )
    assert_true(reopened.console.contract_documents.approvals.is_empty())
    assert_eq(
      reopened.console.contract_documents.selected_packet_id,
      documents.selected_packet_id,
    )
    assert_eq(
      reopened.console.contract_documents.selected_form,
      documents.selected_form,
    )
    assert_eq(
      reopened.console.contract_documents.draft_values,
      documents.draft_values,
    )
    assert_true(update_live(reopened, confirm, emit).0 == reopened)
  }
}

///|
test "unconfirmed contract decision waits for the contract snapshot and cannot reuse its confirmation" {
  let (approval, model) = contract_approval_handoff_fixture()
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (reviewing, _) = update_live(
    model,
    Console(ContractDocuments(ApproveApproval(approval.approval_id))),
    emit,
  )
  let (away, _) = update_live(reviewing, Console(Navigate(Policies)), emit)
  assert_eq(away.console.contract_documents.confirmation, None)
  let confirm = Console(
    ContractDocuments(ConfirmAction(ApprovePending(approval.approval_id))),
  )
  assert_true(update_live(away, confirm, emit).0 == away)
  let (submitting, _) = update_live(reviewing, confirm, emit)
  let id = submitting.console.contract_approval_request.unwrap()
  let (signed_out, _) = update_live(
    submitting,
    Outcome(
      LoadFailed(English, "session expired", authentication_rejected=true),
    ),
    emit,
  )
  assert_eq(signed_out.console.contract_approval_request, None)
  assert_false(signed_out.console.contract_documents.loading)
  assert_true(
    update_live(
      signed_out,
      Outcome(
        ContractApprovalChecked(
          id,
          model.credential,
          ContractApprovalUnconfirmed,
        ),
      ),
      emit,
    ).0 ==
    signed_out,
  )
  let (uncertain, _) = update_live(
    submitting,
    Outcome(
      ContractApprovalChecked(id, model.credential, ContractApprovalUnconfirmed),
    ),
    emit,
  )
  let read = pending_read_id(uncertain, ContractReads)
  assert_true(console_page_read_state(uncertain) is Loading)
  assert_true(update_live(uncertain, confirm, emit).0 == uncertain)
  let (fresh, _) = update_live(
    uncertain,
    Outcome(
      DeferredReadLoaded(
        model.console.locale,
        ContractReads,
        read,
        GroupContracts({ documents: model.console.contract_documents, }),
      ),
    ),
    emit,
  )
  assert_eq(fresh.console.contract_documents.approvals, [approval])
  assert_true(update_live(fresh, confirm, emit).0 == fresh)
}

///|
extern "js" fn mock_contract_approval_request(
  status : Int32,
  body : String,
) -> (Bool) -> String =
  #| (status, body) => {
  #|   const original = globalThis.fetch;
  #|   const sent = [];
  #|   globalThis.fetch = async (url, options) => {
  #|     const target = new URL(url);
  #|     if (target.origin !== "https://contract-approval.fixture.invalid") return original(url, options);
  #|     sent.push({ path: target.pathname, method: options.method, body: options.body ? JSON.parse(options.body) : null });
  #|     if (!status) throw new Error("response lost");
  #|     return {ok: status === 200, status, text: async () => body};
  #|   };
  #|   return restore => {
  #|     if (restore) globalThis.fetch = original;
  #|     return JSON.stringify(sent);
  #|   };
  #| }

///|
async test "contract decision requires the exact approval and sends only one POST" {
  notification_fetch_mutex.acquire()
  defer notification_fetch_mutex.release()
  let (approval, initial) = contract_approval_handoff_fixture()
  let model = {
    ..initial,
    endpoint: "https://contract-approval.fixture.invalid",
  }
  let reason = Some("Evidence incomplete")
  let approved = decided_contract_approval(approval, None)
  let rejected = decided_contract_approval(approval, reason)
  for
    (status, body, reason, expected) in [
      (
        200,
        Json(approved).stringify(),
        None,
        ContractApprovalObserved(approved),
      ),
      (
        200,
        Json(rejected).stringify(),
        reason,
        ContractApprovalObserved(rejected),
      ),
      (200, Json(rejected).stringify(), None, ContractApprovalUnconfirmed),
      (
        200,
        Json({ ..approved, expected_revision: approved.expected_revision + 1L, }).stringify(),
        None,
        ContractApprovalUnconfirmed,
      ),
      (
        200,
        Json({ ..approved, packet_id: "other-packet", }).stringify(),
        None,
        ContractApprovalUnconfirmed,
      ),
      (409, "{}", None, ContractApprovalUnconfirmed),
      (0, "", None, ContractApprovalUnconfirmed),
      (401, "{}", None, ContractApprovalSessionExpired),
    ] {
    let capture = mock_contract_approval_request(status, body)
    defer ignore(capture(true))
    match (post_contract_approval(model, approval, reason), expected) {
      (ContractApprovalObserved(actual), ContractApprovalObserved(expected)) =>
        assert_eq(actual, expected)
      (ContractApprovalUnconfirmed, ContractApprovalUnconfirmed)
      | (ContractApprovalSessionExpired, ContractApprovalSessionExpired) => ()
      _ => fail("unexpected approval result")
    }
    let action = if reason is Some(_) { "reject" } else { "approve" }
    let payload : Json = reason.map_or(null, value => { "reason": value })
    assert_eq(@json.parse(capture(false)), [
      {
        "path": "/v1/contract-documents/operator/approvals/\{approval.approval_id}:\{action}",
        "method": "POST",
        "body": payload,
      },
    ])
  }
}

///|
async test "contract decision recovery cannot consume a snapshot prefetched before the reply" {
  notification_fetch_mutex.acquire()
  defer notification_fetch_mutex.release()
  let (_, original) = contract_approval_handoff_fixture()
  let model = {
    ..original,
    endpoint: "https://contract-approval.fixture.invalid",
    console: {
      ..original.console,
      contract_approval_request: Some("submitted"),
    },
  }
  let capture = mock_contract_approval_request(200, "{}")
  defer ignore(capture(true))
  prefetch_get([model.endpoint + CONTRACT_SNAPSHOT_PATH], model.credential)
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let (recovery, _) = apply_contract_approval_result(
    model,
    "submitted",
    model.credential,
    ContractApprovalUnconfirmed,
    emit,
  )
  assert_true(
    recovery.console_read_groups.get(ContractReads) is Some(ReadPending(_)),
  )
  ignore(
    request("GET", model.endpoint, CONTRACT_SNAPSHOT_PATH, model.credential),
  )
  let get : Json = {
    "path": CONTRACT_SNAPSHOT_PATH,
    "method": "GET",
    "body": null,
  }
  assert_eq(@json.parse(capture(false)), Json([get, get]))
}
