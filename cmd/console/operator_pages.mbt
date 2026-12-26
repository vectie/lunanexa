///|
priv struct OperatorPageRead {
  kind : @ui.OperatorList
  query : @operator_read.PageQuery
  generation : Int64
  value : @operator_read.ReadPage
}

///|
#derive(FromJson)
priv struct WorkspacePersonChoice {
  user_id : String
  subject_ref : String
}

///|
#derive(FromJson)
priv struct OperatorAccessContext {
  people : Array[@ui.AccountChoice]
  workspace_people : Array[WorkspacePersonChoice]
  leases : Array[@workspace.WorkspaceLease]
}

///|
#derive(FromJson)
priv struct OperatorWorkspaceRow {
  user : @workspace.WorkspaceUser
  grant_count : Int32
}

///|
fn operator_page_query(
  state : @ui.ConsoleState,
  kind : @ui.OperatorList,
) -> @operator_read.PageQuery {
  {
    list: kind.read_key(),
    query: state.list_pages.get(kind).map_or("", page => page.query),
    account_id: if kind == AccessRecords {
      state.access_record_account
    } else {
      ""
    },
    cursor: state.remote_list_pages.get(kind).map_or("", page => page.cursor),
  }
}

///|
/// Search is debounced and superseded work aborted. Credentials and search
/// terms stay in headers/body, never the URL or a persistent browser cache.
fn operator_page_promise(
  url : String,
  token : String,
  body : String,
  key : String,
  delay : Int32,
) -> @js.Promise[@js.Value] {
  let pending = @web.global("__lunanexaListReads")
  let reads = if @web.exists(pending) {
    pending
  } else {
    let created = @web.create("Map", [])
    @js.globalThis.set_with_string("__lunanexaListReads", created)
    created
  }
  let previous = @web.call(reads, "get", [@web.value(key)])
  if @web.exists(previous) {
    @web.invoke(previous, "abort", [])
  }
  let controller = @web.controller()
  @web.invoke(reads, "set", [@web.value(key), controller])
  @web.promise(() => {
    defer (if @web.same(@web.call(reads, "get", [@web.value(key)]), controller) {
      @web.invoke(reads, "delete", [@web.value(key)])
    })
    if delay > 0 {
      @web.delay(delay).wait() |> ignore
    }
    guard !@web.aborted(controller) else { fail("Superseded list read") }
    let headers = @web.headers(token, json=true)
    headers.set_with_string("Authorization", "Bearer " + token)
    let options = @web.request_options(
      "POST",
      headers,
      controller~,
      body=@web.value(body),
    )
    let mut response = @web.fetch(url, options)
    if @web.status(response) == 409 {
      let payload = @web.parse(body)
      if @web.truth(@web.opt(payload, "cursor")) {
        payload.set_with_string("cursor", "")
        options.set_with_string("body", @web.stringify(payload))
        response = @web.fetch(url, options)
      }
    }
    guard @web.flag(response, "ok") else {
      fail("HTTP \{@web.status(response)}")
    }
    @web.value(@web.read_text(response))
  })
}

///|
async fn load_operator_page(
  endpoint : String,
  token : String,
  state : @ui.ConsoleState,
  kind : @ui.OperatorList,
  delay~ : Int32 = 0,
) -> OperatorPageRead {
  let query = operator_page_query(state, kind)
  let base = endpoint.trim_end(chars="/").to_owned()
  let raw : String = operator_page_promise(
      "\{base}/v1/operator/list-page",
      token,
      Json(query).stringify(),
      kind.read_key(),
      delay,
    )
    .wait()
    .cast()
  {
    kind,
    query,
    generation: state.remote_list_pages
    .get(kind)
    .map_or(0L, page => page.generation),
    value: @json.from_json(parse_console_json(raw)),
  }
}

///|
fn operator_pages_prefetch(
  url : String,
  token : String,
  bodies : FixedArray[String],
  keys : FixedArray[String],
) -> @js.Promise[@js.Value] {
  ignore(keys)
  @web.promise(() => {
    let items : Array[@js.Value] = []
    for payload in bodies {
      let task = @web.promise(() => {
        let headers = @web.headers(token, json=true)
        headers.set_with_string("Authorization", "Bearer " + token)
        let response = @web.fetch(
          url,
          @web.request_options("POST", headers, body=@web.value(payload)),
        )
        guard @web.flag(response, "ok") else {
          fail("HTTP \{@web.status(response)}")
        }
        @web.value(@web.read_text(response))
      })
      items.push(@web.value(task))
    }
    @web.value(
      @web.stringify(
        @web.run(@web.global("Promise"), "all", [@web.as_array(items)]),
      ),
    )
  })
}

///|
async fn load_operator_pages(
  endpoint : String,
  token : String,
  state : @ui.ConsoleState,
  kinds : Array[@ui.OperatorList],
) -> Array[OperatorPageRead] {
  // A group refresh starts at the first page if its dataset changed. Query and
  // person selection remain intact; individual paging also retries stale cursors.
  let queries = kinds.map(kind => {
    ..operator_page_query(state, kind),
    cursor: "",
  })
  let base = endpoint.trim_end(chars="/").to_owned()
  let raw : String = operator_pages_prefetch(
      "\{base}/v1/operator/list-page",
      token,
      FixedArray::from_array(queries.map(query => Json(query).stringify())),
      FixedArray::from_array(kinds.map(kind => kind.read_key())),
    )
    .wait()
    .cast()
  let results : Array[String] = @json.from_json(@json.parse(raw))
  kinds.mapi((index, kind) => {
    kind,
    query: queries[index],
    generation: state.remote_list_pages
    .get(kind)
    .map_or(0L, page => page.generation),
    value: @json.from_json(parse_console_json(results[index])),
  })
}

///|
fn operator_page_matches(
  state : @ui.ConsoleState,
  read : OperatorPageRead,
) -> Bool {
  state.remote_list_pages.get(read.kind).map_or(0L, page => page.generation) ==
  read.generation &&
  state.list_pages.get(read.kind).map_or("", page => page.query) ==
  read.query.query &&
  (
    read.kind != AccessRecords ||
    state.access_record_account == read.query.account_id
  )
}

///|
fn merge_operator_page(
  current : @ui.ConsoleState,
  read : OperatorPageRead,
) -> @ui.ConsoleState {
  if !operator_page_matches(current, read) {
    return current
  }
  let remote = current.remote_list_pages.copy()
  let page = read.value
  // A changed data set resets the server to page one. Preserve its actual
  // cursor rather than the expired request cursor for the next refresh.
  remote[read.kind] = {
    total: page.total,
    page: page.page,
    cursor: if page.page == 0 {
      ""
    } else {
      read.query.cursor
    },
    previous_cursor: page.previous_cursor,
    next_cursor: page.next_cursor,
    generation: read.generation,
    loading: false,
    failed: false,
  }
  let positions = current.list_pages.copy()
  positions[read.kind] = { query: read.query.query, page: page.page, }
  let next = { ..current, remote_list_pages: remote, list_pages: positions, }
  try {
    match read.kind {
      Accounts =>
        {
          ..next,
          accounts: page.items.map(item => {
            latest_operator_account(current.accounts, @json.from_json(item))
          }),
        }
      WorkspaceProfiles =>
        {
          ..next,
          users: page.items.map(item => {
            let row : OperatorWorkspaceRow = @json.from_json(item)
            {
              user_id: row.user.user_id,
              display_name: row.user.display_name,
              email: row.user.email,
              state: row.user.state,
              last_active: row.user.last_active_unix_ms
              .map(timestamp => format_unix_ms(timestamp, "Unavailable"))
              .unwrap_or("Never"),
              grant_count: row.grant_count,
            }
          }),
        }
      AccessGrants => {
        let grants = page.items.map(item => {
          let grant = operator_access_grant_row(@json.from_json(item))
          if grant.state != GrantRevoked &&
            current.access_grants.any(row => {
              row.state == GrantRevoked && same_access_grant(grant, row)
            }) {
            { ..grant, state: GrantRevoked, }
          } else {
            grant
          }
        })
        let check = match current.access_grant_check {
          GrantCheckUnconfirmed(selected) if grants.any(grant => {
              grant.state == GrantRevoked && same_access_grant(grant, selected)
            }) => @ui.GrantCheckIdle
          status => status
        }
        { ..next, access_grants: grants, access_grant_check: check, }
      }
      AccessRecords => {
        let rows = page.items.map(item => {
          let row : @ui.AccessPackageView = @json.from_json(item)
          if row.membership is Some(observed) &&
            observed.active &&
            current.access_packages.any(old => {
              old.membership is Some(membership) &&
              !membership.active &&
              same_membership(membership, observed)
            }) {
            mark_membership_revoked(row, { ..observed, active: false, })
          } else {
            row
          }
        })
        { ..next, access_packages: rows, }
      }
      AuditEvents =>
        {
          ..next,
          audit: page.items
          .rev()
          .map(item => {
            let event : @contracts.AuditEvent = @json.from_json(item)
            {
              actor: event.actor,
              decision: event.action,
              evidence: event.target,
              result: event.result,
              receipt: event.correlation_receipt,
            }
          }),
        }
      RequestReceipts =>
        {
          ..next,
          release_timings: if page.page == 0 && read.query.query.trim() == "" {
            page.release_timings.unwrap_or([])
          } else {
            current.release_timings
          },
          workflow_counts: if page.page == 0 && read.query.query.trim() == "" {
            page.summary
          } else {
            current.workflow_counts
          },
          request_details: page.items
          .rev()
          .map(item => {
            let event : @contracts.AuditEvent = @json.from_json(item)
            {
              timestamp_unix_ms: event.timestamp_unix_ms,
              action: event.action,
              model_selector: event.target,
              result: request_result(event, item),
              revision: receipt_revision(event.prior_state),
              duration_ms: match item {
                { "duration_ms": Number(ms, ..), .. } => Some(ms.to_int64())
                _ => None
              },
              receipt: match item {
                { "case_ref": String(id), .. } => id
                _ => event.correlation_receipt
              },
            }
          }),
        }
      AlertEvents | ModelRegistry | ServiceCatalog | WorkspaceLeases => next
    }
  } catch {
    _ => {
      let metadata = remote[read.kind]
      remote[read.kind] = { ..metadata, failed: true, }
      { ..current, remote_list_pages: remote, }
    }
  }
}

///|
fn schedule_operator_page(
  model : AppModel,
  kind : @ui.OperatorList,
  cursor : String,
  delay : Int32,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  if model.demo_mode ||
    !model.console.operator_authenticated ||
    kind == AlertEvents ||
    kind == ModelRegistry ||
    kind == ServiceCatalog ||
    kind == WorkspaceLeases {
    return (model, @rabbita.none)
  }
  let pages = model.console.remote_list_pages.copy()
  let previous = pages.get(kind)
  let generation = previous.map_or(0L, page => page.generation) + 1L
  pages[kind] = {
    total: previous.map_or(0, page => page.total),
    page: model.console.list_pages.get(kind).map_or(0, page => page.page),
    cursor,
    previous_cursor: "",
    next_cursor: "",
    generation,
    loading: true,
    failed: false,
  }
  let next = {
    ..model,
    console: { ..model.console, remote_list_pages: pages, },
  }
  let token = if kind == AuditEvents || kind == RequestReceipts {
    next.audit_credential
  } else {
    next.credential
  }
  let endpoint = next.endpoint
  let state = next.console
  let command = @rabbita.perform(outcome => emit(Outcome(outcome)), async fn() noraise {
    try
      OperatorPageLoaded(
        token,
        load_operator_page(endpoint, token, state, kind, delay~),
      )
    catch {
      error =>
        OperatorPageFailed(token, kind, generation, http_status_is(error, 401))
    } noraise {
      value => value
    }
  })
  (next, command)
}
