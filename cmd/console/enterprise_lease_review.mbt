///|
priv enum EnterpriseLeaseReviewResult {
  LeaseRequestObserved(@ui.EnterpriseLeaseRequestRow)
  LeaseRequestUnverified
  LeaseReviewSessionExpired
}

///|
fn enterprise_lease_row(
  request : @portal.EnterpriseLeaseRequest,
) -> @ui.EnterpriseLeaseRequestRow {
  {
    request_id: request.submission.request_id,
    organization_id: request.submission.organization_id,
    subject_ref: request.subject_ref,
    project_id: request.submission.project_id,
    unix_username: request.submission.unix_username,
    requested_models: request.submission.requested_model_ids.join(", "),
    state: "\{Repr(request.state)}",
    generation: request.generation,
    assigned_node_id: request.assigned_node_id.unwrap_or("—"),
  }
}

///|
fn same_enterprise_lease_request(
  reviewed : @ui.EnterpriseLeaseRequestRow,
  observed : @ui.EnterpriseLeaseRequestRow,
) -> Bool {
  {
    ..observed,
    state: reviewed.state,
    generation: reviewed.generation,
    assigned_node_id: reviewed.assigned_node_id,
  } ==
  reviewed
}

///|
fn merge_enterprise_lease_rows(
  current : Array[@ui.EnterpriseLeaseRequestRow],
  incoming : Array[@ui.EnterpriseLeaseRequestRow],
) -> Array[@ui.EnterpriseLeaseRequestRow] {
  let previous = Map::from_array(current.map(row => (row.request_id, row)))
  incoming.map(row => {
    match previous.get(row.request_id) {
      Some(existing) if existing.generation > row.generation &&
        same_enterprise_lease_request(existing, row) => existing
      _ => row
    }
  })
}

///|
fn enterprise_lease_review_intent(
  row : @ui.EnterpriseLeaseRequestRow,
  node_id : String?,
) -> @portal.LeaseReview {
  let action = if node_id is Some(_) { "approve" } else { "reject" }
  {
    request_id: row.request_id,
    expected_generation: row.generation,
    decision: if node_id is Some(_) {
      Approve
    } else {
      Reject
    },
    node_id,
    evidence_receipt: "console:\{action}:\{row.request_id}:\{row.generation}",
  }
}

///|
fn matches_enterprise_lease_receipt(
  observed : @portal.EnterpriseLeaseRequest,
  intent : @portal.LeaseReview,
) -> Bool {
  observed.generation == intent.expected_generation + 1L &&
  observed.decision_receipt == Some(intent.evidence_receipt) &&
  observed.assigned_node_id == intent.node_id &&
  (match intent.decision {
    Approve =>
      observed.state == Approved &&
      observed.exclusive_lease_id == Some("exclusive-\{intent.request_id}")
    Reject => observed.state == Rejected && observed.exclusive_lease_id is None
  })
}

///|
async fn request_enterprise_lease_read(
  model : AppModel,
  reviewed : @ui.EnterpriseLeaseRequestRow,
  intent : @portal.LeaseReview?,
) -> EnterpriseLeaseReviewResult noraise {
  if intent is Some(review) {
    try {
      let observed : @portal.EnterpriseLeaseRequest = @json.from_json(
        parse_console_json(
          request(
            "POST",
            model.endpoint,
            "/v1/portal/operator/lease-reviews",
            model.credential,
            body=review.to_json().stringify(),
            timeout_ms=15000,
          ),
        ),
      )
      let row = enterprise_lease_row(observed)
      if same_enterprise_lease_request(reviewed, row) &&
        matches_enterprise_lease_receipt(observed, review) {
        return LeaseRequestObserved(row)
      }
    } catch {
      error if http_status_is(error, 401) => return LeaseReviewSessionExpired
      _ => ()
    }
  }
  try {
    let observed : @portal.EnterpriseLeaseRequest = @json.from_json(
      parse_console_json(
        request(
          "GET",
          model.endpoint,
          "/v1/portal/operator/lease-requests/" + reviewed.request_id,
          model.credential,
          timeout_ms=8000,
        ),
      ),
    )
    let row = enterprise_lease_row(observed)
    if same_enterprise_lease_request(reviewed, row) &&
      (row.generation > reviewed.generation || row == reviewed) {
      LeaseRequestObserved(row)
    } else {
      LeaseRequestUnverified
    }
  } catch {
    error if http_status_is(error, 401) => LeaseReviewSessionExpired
    _ => LeaseRequestUnverified
  }
}

///|
fn start_enterprise_lease_read(
  model : AppModel,
  row : @ui.EnterpriseLeaseRequestRow,
  intent : @portal.LeaseReview?,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let id = random_identifier("enterprise-lease-review")
  let credential = model.credential
  let next = {
    ..model,
    console: {
      ..model.console,
      lease_review: LeaseReviewChecking(row, id),
      error_message: None,
      success_message: None,
    },
  }
  let cmd = @rabbita.perform(
    result => {
      emit(Outcome(EnterpriseLeaseReviewChecked(id, credential, result)))
    },
    async fn() noraise { request_enterprise_lease_read(model, row, intent) },
  )
  (next, cmd)
}

///|
fn decide_enterprise_lease(
  model : AppModel,
  request_id : String,
  generation : Int64,
  node_id : String?,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let state = model.console
  guard !model.demo_mode &&
    state.operator_authenticated &&
    state.route == Agreements &&
    !state.loading &&
    state.lease_review is LeaseReviewIdle &&
    model.console_read_groups.get(CommerceReads) is Some(ReadReady) &&
    @contracts.valid_identifier(request_id) &&
    node_id.map_or(true, value => {
      @contracts.valid_identifier(value, maximum_length=128) &&
      @ui.enterprise_lease_node_available(state, value)
    }) &&
    state.enterprise_lease_requests
    .iter()
    .find_first(row => {
      row.request_id == request_id &&
      row.state == "Submitted" &&
      row.generation == generation
    })
    is Some(row) else {
    return (model, @rabbita.none)
  }
  start_enterprise_lease_read(
    model,
    row,
    Some(enterprise_lease_review_intent(row, node_id)),
    emit,
  )
}

///|
fn retry_enterprise_lease_read(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let state = model.console
  guard !model.demo_mode &&
    state.operator_authenticated &&
    state.route == Agreements &&
    state.lease_review is LeaseReviewUnconfirmed(row) else {
    return (model, @rabbita.none)
  }
  start_enterprise_lease_read(model, row, None, emit)
}

///|
fn apply_enterprise_lease_read(
  model : AppModel,
  id : String,
  credential : String,
  result : EnterpriseLeaseReviewResult,
) -> (AppModel, @rabbita.Cmd) {
  let state = model.console
  guard state.operator_authenticated &&
    credential == model.credential &&
    state.lease_review is LeaseReviewChecking(reviewed, pending) &&
    id == pending else {
    return (model, @rabbita.none)
  }
  match result {
    LeaseReviewSessionExpired => (console_session_lost(model), @rabbita.none)
    LeaseRequestUnverified =>
      (
        {
          ..model,
          console: { ..state, lease_review: LeaseReviewUnconfirmed(reviewed), },
        },
        @rabbita.none,
      )
    LeaseRequestObserved(observed) => {
      let (found, row) = match
        state.enterprise_lease_requests
        .iter()
        .find_first(row => row.request_id == reviewed.request_id) {
        Some(row) if !same_enterprise_lease_request(row, observed) =>
          return (
            { ..model, console: { ..state, lease_review: LeaseReviewIdle, }, },
            @rabbita.none,
          )
        Some(row) if row.generation > observed.generation => (true, row)
        Some(_) => (true, observed)
        None => (false, observed)
      }
      let rows = if found {
        state.enterprise_lease_requests.map(existing => {
          if existing.request_id == row.request_id {
            row
          } else {
            existing
          }
        })
      } else {
        [..state.enterprise_lease_requests, row]
      }
      let approved = row.state == "Approved"
      let nodes = if approved {
        state.nodes.map(node => {
          if node.node_id == row.assigned_node_id {
            {
              ..node,
              lease_holder: "\{row.organization_id} · \{row.unix_username}",
            }
          } else {
            node
          }
        })
      } else {
        state.nodes
      }
      (
        {
          ..model,
          console: {
            ..state,
            enterprise_lease_requests: rows,
            lease_review: LeaseReviewIdle,
            portal_node_id: if approved &&
              state.portal_node_id == row.assigned_node_id {
              ""
            } else {
              state.portal_node_id
            },
            nodes,
            error_message: if state.route == Agreements &&
              row.state == "Submitted" {
              Some(
                console_copy(
                  state.locale,
                  "The request is still pending. Review it before trying again.",
                  "申请仍待处理，请核对后重试。",
                ),
              )
            } else {
              state.error_message
            },
          },
        },
        @rabbita.none,
      )
    }
  }
}
