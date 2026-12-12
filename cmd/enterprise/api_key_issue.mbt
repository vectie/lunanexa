///|
#derive(Eq)
priv struct PendingApiKeyIssue {
  intent : PortalApiKeyIssueIntent
  session_generation : Int64
  organization_id : String
  tenant_ref : String
  subject_ref : String
  route : @enterprise_ui.EnterpriseRoute
  in_flight : Bool
}

///|
priv enum ApiKeyIssueResult {
  KeyIssueAccepted(@enterprise_ui.IssuedApiKeyView)
  KeyIssueRejected(String)
  KeyIssueOfferChanged
  KeyIssueMembershipChanged
  KeyIssueUnconfirmed
}

///|
fn PendingApiKeyIssue::in_scope(
  self : PendingApiKeyIssue,
  model : AppModel,
) -> Bool {
  self.session_generation == model.session_generation &&
  @enterprise_ui.selected_organization_header(model.portal).map_or(true, organization => {
    organization == self.organization_id
  }) &&
  model.portal.membership.map_or(false, membership => {
    membership.active &&
    Some(membership.membership_id) == self.intent.expected_membership_id &&
    membership.organization_id == self.organization_id &&
    membership.tenant_ref == self.tenant_ref &&
    membership.subject_ref == self.subject_ref
  })
}

///|
fn PendingApiKeyIssue::matches_key(
  self : PendingApiKeyIssue,
  key : @enterprise_ui.ApiCredentialView,
) -> Bool {
  key.key_id == self.intent.key_id &&
  key.organization_id == Some(self.organization_id) &&
  key.tenant_ref == self.tenant_ref &&
  key.subject_ref == self.subject_ref &&
  key.project_id == Some(self.intent.project_id) &&
  key.display_name == self.intent.display_name &&
  key.scopes == self.intent.scopes &&
  key.allowed_models == self.intent.allowed_models &&
  self.intent.model_sources.map_or(true, pins => {
    pins
    .keys()
    .all(model => {
      key.model_sources.bind(values => values.get(model)) == pins.get(model)
    })
  }) &&
  (
    self.intent.expected_hosted_offer is None ||
    key.maximum_requests == self.intent.maximum_requests
  )
}

///|
async fn read_issued_key(
  model : AppModel,
  attempt : PendingApiKeyIssue,
) -> @enterprise_ui.IssuedApiKeyView? {
  let keys : Array[@enterprise_ui.ApiCredentialView] = @json.from_json(
    @json.parse(
      model.request("GET", "/v1/portal/self/api-keys", timeout_ms=8000),
    ),
  )
  guard keys
    .iter()
    .find_first(key => {
      attempt.matches_key(key) &&
      key.revoked_unix_ms is None &&
      key.expires_unix_ms > current_unix_ms()
    })
    is Some(credential) else {
    return None
  }
  let trial_id = if model.token.has_prefix("lnxs_") &&
    model.portal.trial.map_or(false, trial => {
      trial.organization_id == attempt.organization_id &&
      trial.tenant_ref == attempt.tenant_ref &&
      trial.project_id == attempt.intent.project_id
    }) {
    @enterprise_ui.decode_trial_projection(
      @json.parse(model.request("GET", "/v1/auth/trial", timeout_ms=8000)),
    )
    .filter(trial => {
      trial.organization_id == attempt.organization_id &&
      trial.tenant_ref == attempt.tenant_ref &&
      trial.project_id == attempt.intent.project_id &&
      trial.api_key_id == Some(credential.key_id)
    })
    .map(trial => trial.trial_id)
  } else {
    None
  }
  let secret = model.read_api_key_secret(credential.key_id, timeout_ms=8000)
  Some({ credential, secret, api_base_url: None, trial_id, })
}

///|
async fn submit_api_key_issue(
  model : AppModel,
  attempt : PendingApiKeyIssue,
  retry : Bool,
) -> ApiKeyIssueResult noraise {
  try {
    let response = model.request(
      "POST",
      "/v1/portal/self/api-keys",
      body=attempt.intent.to_json().stringify(),
      timeout_ms=15000,
    )
    let issued : @enterprise_ui.IssuedApiKeyView = @json.from_json(
      @json.parse(response),
    )
    guard attempt.matches_key(issued.credential) else {
      raise Failure("Unexpected API key receipt")
    }
    KeyIssueAccepted(issued)
  } catch {
    error => {
      let message = error.to_string()
      if message.contains("HTTP 409 MembershipChanged:") {
        return KeyIssueMembershipChanged
      }
      let offer_changed = attempt.intent.expected_hosted_offer is Some(_) &&
        (
          message.contains("HTTP 409 HostedApiOfferChanged:") ||
          message.contains("HTTP 403 HostedApiAccessDenied:") ||
          message.contains("HTTP 409 CommercialProjectRequired:")
        )
      if offer_changed && !retry {
        return KeyIssueOfferChanged
      }
      if message.contains("HTTP 401") ||
        (
          !retry &&
          ["HTTP 400", "HTTP 403", "HTTP 404", "HTTP 405", "HTTP 422"].any(status => {
            message.contains(status)
          })
        ) {
        return KeyIssueRejected(message)
      }
      try read_issued_key(model, attempt) catch {
        error if error.to_string().contains("HTTP 401") =>
          KeyIssueRejected(error.to_string())
        _ => KeyIssueUnconfirmed
      } noraise {
        Some(issued) => KeyIssueAccepted(issued)
        None if offer_changed => KeyIssueOfferChanged
        None if !retry && message.contains("HTTP 409") =>
          KeyIssueRejected(message)
        None => KeyIssueUnconfirmed
      }
    }
  }
}

///|
fn start_api_key_issue(
  model : AppModel,
  submitting : @enterprise_ui.EnterpriseState,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard !model.connecting &&
    model.token != "" &&
    model.portal.api_key_issue_open &&
    @enterprise_ui.api_key_issue_valid(model.portal) &&
    model.portal.membership is Some(membership) &&
    !model.pending_api_key_issue.map_or(false, attempt => attempt.in_flight) else {
    return (model, @rabbita.none)
  }
  let now = current_unix_ms()
  if model.portal.hosted_api_key is Some(selection) &&
    now >= selection.offer.effective_until_unix_ms {
    return refresh_hosted_api_offers(model, emit)
  }
  let fresh = portal_api_key_issue_intent(model.portal, "", now)
  let (attempt, retry) = match model.pending_api_key_issue {
    Some(previous) if previous.in_scope(model) &&
      {
        ..fresh,
        key_id: previous.intent.key_id,
        expires_unix_ms: previous.intent.expires_unix_ms,
      } ==
      previous.intent =>
      ({ ..previous, route: model.portal.route, in_flight: true, }, true)
    _ =>
      (
        {
          intent: { ..fresh, key_id: random_identifier("api-key"), },
          session_generation: model.session_generation,
          organization_id: membership.organization_id,
          tenant_ref: membership.tenant_ref,
          subject_ref: membership.subject_ref,
          route: model.portal.route,
          in_flight: true,
        },
        false,
      )
  }
  let next = {
    ..model,
    pending_api_key_issue: Some(attempt),
    portal: submitting,
  }
  let command = @rabbita.perform(
    result => {
      emit(
        scoped_outcome(
          model,
          ApiKeyIssueCompleted(attempt.intent.key_id, result),
        ),
      )
    },
    async fn() noraise { submit_api_key_issue(model, attempt, retry) },
  )
  (next, command)
}

///|
fn complete_api_key_issue(
  model : AppModel,
  key_id : String,
  result : ApiKeyIssueResult,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.pending_api_key_issue is Some(attempt) &&
    attempt.in_flight &&
    attempt.in_scope(model) &&
    attempt.intent.key_id == key_id else {
    return (model, @rabbita.none)
  }
  let visible = model.portal.route == attempt.route &&
    model.portal.api_key_issue_open
  let next = { ..model, pending_api_key_issue: None, }
  match result {
    KeyIssueAccepted(issued) => {
      let (created, command) = update(
        next,
        Outcome(
          ApiKeyIssued(
            model.session_generation,
            issued,
            attempt.intent.expected_hosted_offer.map(offer => {
              offer.maximum_output_tokens
            }),
          ),
        ),
        emit,
      )
      if visible {
        (created, command)
      } else {
        (
          {
            ..next,
            portal: {
              ..model.portal,
              api_keys: created.portal.api_keys,
              trial: created.portal.trial,
              loading: false,
            },
          },
          command,
        )
      }
    }
    KeyIssueRejected(error) if model.token.has_prefix("lnxs_") &&
      error.contains("HTTP 401") =>
      update(next, Outcome(Failed(model.portal.locale, error)), emit)
    KeyIssueMembershipChanged => {
      let portal = model.portal.update(SelfService(SelectOrganization("")))
      let refreshed = {
        ..next,
        session_generation: model.session_generation + 1L,
        contract_poll_generation: model.contract_poll_generation + 1L,
        connecting: true,
        portal: {
          ..portal,
          selected_organization_id: Some(attempt.organization_id),
          success_message: None,
          error_message: Some(
            portal_copy(
              portal.locale,
              "Your company access changed. Refreshing access…",
              "企业权限已变更，正在刷新…",
            ),
          ),
        },
      }
      (refreshed, load_command(refreshed, emit))
    }
    KeyIssueOfferChanged => {
      let portal = {
        ..model.portal,
        loading: false,
        hosted_api_offers: Unavailable,
      }
      let portal = if visible {
        {
          ..portal.update(CancelApiKeyIssue),
          error_message: Some(
            portal_copy(
              portal.locale,
              "The API offer or billing project has changed. Review the latest offers to create a key.",
              "API 报价或计费项目已变更，请查看最新报价后创建密钥。",
            ),
          ),
        }
      } else {
        portal
      }
      refresh_hosted_api_offers({ ..next, portal, }, emit)
    }
    KeyIssueRejected(_) | KeyIssueUnconfirmed => {
      let message = match result {
        KeyIssueRejected(error) =>
          portal_failure_message(model.portal.locale, error)
        _ =>
          portal_copy(
            model.portal.locale,
            "Creation unconfirmed. Keep the settings and submit again to retry.",
            "暂未确认创建。保留设置并重新提交。",
          )
      }
      let pending_api_key_issue = match result {
        KeyIssueUnconfirmed => Some({ ..attempt, in_flight: false, })
        _ => None
      }
      (
        {
          ..next,
          pending_api_key_issue,
          portal: {
            ..model.portal,
            loading: false,
            error_message: if visible {
              Some(message)
            } else {
              model.portal.error_message
            },
          },
        },
        @rabbita.none,
      )
    }
  }
}
