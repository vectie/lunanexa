///|
fn shell_quote(value : String) -> String {
  "'" +
  value.split("'").map(part => part.to_owned()).to_array().join("'\"'\"'") +
  "'"
}

///|
fn model_api_example(
  base_url : String,
  model : String,
  stream~ : Bool = false,
  max_tokens~ : Int32 = 1024,
) -> String {
  let payload : Json = {
    "model": model,
    "messages": [{ "role": "user", "content": "Hello" }],
    "max_tokens": max_tokens,
    "stream": stream,
  }
  "# Load your saved lnx_ secret into API_KEY privately.\ntest -n \"$API_KEY\" && curl --fail-with-body --silent --show-error " +
  (if stream { "--no-buffer " } else { "" }) +
  shell_quote(base_url.trim_end(chars="/").to_owned() + "/chat/completions") +
  " \\\n  -H \"Authorization: Bearer $API_KEY\" \\\n  -H 'Content-Type: application/json' \\\n  --data-binary " +
  shell_quote(payload.stringify())
}

///|
fn model_discovery_example(base_url : String) -> String {
  "# Load your saved lnx_ secret into API_KEY privately.\ntest -n \"$API_KEY\" && curl --fail-with-body --silent --show-error " +
  shell_quote(base_url.trim_end(chars="/").to_owned() + "/models") +
  " \\\n  -H \"Authorization: Bearer $API_KEY\""
}

///|
fn company_example_model(
  state : EnterpriseState,
  value : OneTimeApiKeySecret,
) -> String? {
  if trial_connection_key(state, value.key_id) ||
    value.hosted_output_limit is Some(_) {
    return None
  }
  if state.deliveries.external_model is Some(service) &&
    value.allowed_models.contains(service.model_alias) {
    return Some(service.model_alias)
  }
  value.allowed_models
  .iter()
  .find_first(model => owned_connection_model(state, model))
}

///|
pub fn api_key_first_call_example(
  state : EnterpriseState,
  value : OneTimeApiKeySecret,
) -> String {
  if (value.hosted_output_limit, value.allowed_models) is (Some(limit), [model]) {
    return model_api_example(
      public_maas_base_url(),
      model,
      max_tokens=limit.min(1024),
    )
  }
  if value.allowed_models.length() == 1 &&
    personal_trial_model(state, value.allowed_models[0]) &&
    trial_connection_key(state, value.key_id) {
    return model_api_example(
      connection_base_url(state, value.allowed_models[0]),
      value.allowed_models[0],
      max_tokens=connection_output_budget(state, value.allowed_models[0]),
    )
  }
  match company_example_model(state, value) {
    Some(model) => model_api_example(public_maas_base_url(), model)
    _ => first_call_example(value)
  }
}

///|
pub fn first_call_example(value : OneTimeApiKeySecret) -> String {
  let endpoint = value.api_base_url
    .unwrap_or("<API entrance — ask your operator>")
    .trim_end(chars="/")
    .to_owned()
  let payload = first_call_payload(value, "FIRST_CALL_ID", 1900000000000L)
  let memory = value.memory_ceiling_mib
    .map(n => "memory_mib=" + n.to_string())
    .unwrap_or(
      "# Ask the operator for this alias's required accelerator memory ceiling.\nmemory_mib='<approved memory MiB>'",
    )
  "# Requires curl, uuidgen and jq. Set API_KEY privately before running.\n" +
  memory +
  "\nrequest_id=$(uuidgen)\ndeadline=$(( $(date +%s) * 1000 + 60000 ))\nrequest_json=$(printf '%s' " +
  shell_quote(payload.stringify()) +
  " | jq --arg id \"$request_id\" --arg deadline \"$deadline\" --argjson memory \"$memory_mib\" '.idempotency_key=$id | .workload_id=$id | .deadline_unix_ms=$deadline | .resource_ceiling.max_accelerator_memory_mib=$memory') && curl --fail-with-body -X POST " +
  shell_quote(endpoint + "/v1/workloads") +
  " -H \"Authorization: Bearer $API_KEY\" -H 'Content-Type: application/json' --data-binary \"$request_json\""
}

///|
pub fn first_call_payload(
  value : OneTimeApiKeySecret,
  request_id : String,
  deadline : Int64,
) -> Json {
  let model = value.allowed_models.get(0).unwrap_or("<allowed model alias>")
  let payload : Json = {
    "version": "lunanexa.v1",
    "idempotency_key": request_id,
    "workload_id": request_id,
    "tenant_ref": value.tenant_ref,
    "credential_scope": "inference",
    "capability": "TextGenerate",
    "model_selector": model,
    "payload": { "input": "Hello" },
    "data_policy": {
      "classification": "Confidential",
      "retention": "Ephemeral",
      "allow_cache": false,
      "allow_training_reuse": false,
    },
    "deadline_unix_ms": deadline.to_string(),
    "priority": "Interactive",
    "latency_class": "Realtime",
    "resource_ceiling": {
      "max_input_units": 1024,
      "max_output_units": 64,
      "max_runtime_ms": "30000",
      "max_accelerator_memory_mib": value.memory_ceiling_mib.unwrap_or(1),
    },
    "stream": false,
    "output_format": "text",
    "trace_token": "first-call",
  }
  payload
}

///|
pub fn friendly_failure(
  locale : @i18n.Locale,
  action : String,
  raw : String,
) -> String {
  let reason = if raw.contains("TrialApiKeyRejected") {
    message(locale, TrialSecret)
  } else if raw.contains("ApiKeyLifetimeInvalid") {
    @i18n.copy(
      locale, "Choose an API key lifetime of 1, 7, 30, 90, or 365 days.", "请选择 1、7、30、90 或 365 天的密钥有效期。",
    )
  } else if raw.contains("ApiKeyRejected") {
    @i18n.copy(
      locale, "The API key settings are invalid. Check the name, expiry, scopes, and allowed models.",
      "密钥设置无效，请检查名称、有效期、权限范围和允许的模型。",
    )
  } else if raw.contains("CommercialProjectRequired") {
    @i18n.copy(
      locale, "Select a billing project belonging to the current company in Advanced.",
      "请在高级设置中选择当前企业的计费项目。",
    )
  } else if raw.contains("OrganizationSelectionRequired") {
    @i18n.copy(
      locale, "Select your company before creating an API key.", "请先选择所属企业，再创建 API 密钥。",
    )
  } else if raw.contains("EntitlementRequired") {
    @i18n.copy(
      locale, "The selected company has no active model access. Check its MaaS service and authorization.",
      "所选企业暂无有效的模型访问授权，请检查 MaaS 服务与授权状态。",
    )
  } else if raw.contains("EffectiveMasterLeaseRequired") {
    enterprise_copy(locale, CommercialAuthorizationIsNotActiveCheck)
  } else if raw.contains("AgreementRequired") {
    enterprise_copy(locale, AnExecutedMachineAgreementIsRequired)
  } else if raw.contains("MachineTermsUnavailable") {
    enterprise_copy(locale, PublishedMachineTermsAreRequired)
  } else if raw.contains("MachineSshUnavailable") {
    return copy(
      locale, "SSH access is temporarily unavailable for new machine rentals. Try again later.",
      "整机租用的 SSH 访问暂未就绪，请稍后重试。",
    )
  } else if raw.contains("MachineOrderAccessDenied") ||
    raw.contains("lease requester role is required") {
    @i18n.copy(
      locale, "This account needs the LeaseRequester role in the selected organization to request a machine quote. Ask your organization administrator.",
      "当前账户需要所选企业的“租用申请人”权限才能查看机器报价，请联系企业管理员。",
    )
  } else if raw.contains("PortalAccessDenied") || raw.contains("403") {
    enterprise_copy(locale, ThisAccountLacksPermissionForThis)
  } else if raw.contains("401") {
    enterprise_copy(locale, YourSessionOrCredentialIsInvalid)
  } else if raw.contains("503") || raw.contains("502") || raw.contains("504") {
    copy(
      locale, "The service is temporarily unavailable. Retry shortly; you do not need to sign in again.",
      "服务暂时不可用，请稍后重试，无需重新登录。",
    )
  } else if raw.contains("409") {
    enterprise_copy(locale, TheResourceChangedRefreshItsStatus)
  } else if raw.contains("429") {
    enterprise_copy(locale, TheQuotaOrRateLimitWas)
  } else if raw.contains("timeout") ||
    raw.contains("Timeout") ||
    raw.contains("network") ||
    raw.contains("Network") ||
    raw.contains("fetch") {
    enterprise_copy(locale, TheConnectionDidNotCompleteCheck)
  } else {
    enterprise_copy(locale, TheActionFailedRefreshAndRetry)
  }
  action + ": " + reason
}

///|
pub fn expiry_label(
  locale : @i18n.Locale,
  expiry : Int64,
  now : Int64,
) -> String {
  let relative = if now <= 0L {
    enterprise_copy(locale, CurrentTimeUnavailable)
  } else if expiry <= now {
    enterprise_copy(locale, Expired)
  } else {
    let minutes = (expiry - now + 59999L) / 60000L
    if minutes >= 1440L {
      copy(
        locale,
        "\{minutes / 1440L} days remaining",
        "\{minutes / 1440L} 天后到期",
      )
    } else if minutes >= 60L {
      "\{minutes / 60L}" + enterprise_copy(locale, HRemaining)
    } else {
      "\{minutes}" + enterprise_copy(locale, MRemaining)
    }
  }
  relative + " · " + @contractdoc.format_unix_ms_beijing(expiry)
}

///|
fn csv_cell(value : String) -> String {
  let trimmed = value.trim().to_owned()
  let safe = if trimmed.has_prefix("=") ||
    trimmed.has_prefix("+") ||
    trimmed.has_prefix("-") ||
    trimmed.has_prefix("@") ||
    value.has_prefix("\t") ||
    value.has_prefix("\r") ||
    value.has_prefix("\n") {
    "'" + value
  } else {
    value
  }
  "\"" +
  safe.split("\"").map(part => part.to_owned()).to_array().join("\"\"") +
  "\""
}

///|
fn copy_detail(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
  value : String,
) -> @rabbita.Html {
  @html.span(class="copy-detail", [
    @html.span(class="mono", value),
    @controls.icon_button(
      Copy,
      enterprise_copy(state.locale, CopyIdentifier),
      command(emit, CopyDetail(value)),
    ),
  ])
}

///|
fn quota_indicator(
  locale : @i18n.Locale,
  key : ApiCredentialView,
) -> @rabbita.Html {
  let percent = if key.maximum_requests <= 0L ||
    key.consumed_requests >= key.maximum_requests {
    100
  } else if key.consumed_requests <= 0L {
    0
  } else {
    (key.consumed_requests.to_double() /
    key.maximum_requests.to_double() *
    100.0).to_int()
  }
  @html.span(
    class=if percent >= 80 {
      "quota-track quota-warning"
    } else {
      "quota-track"
    },
    attrs=@html.Attrs::build()
      .role("progressbar")
      .aria_label(enterprise_copy(locale, RequestQuotaUsed))
      .aria_valuemin("0")
      .aria_valuemax("100")
      .aria_valuenow(percent.to_string()),
    [@html.span(class="quota-fill", style=["width:\{percent}%"], "")],
  )
}

///|
pub fn tutorial_page(route : EnterpriseRoute) -> String {
  match route {
    Overview | SelfService | AccountAccess | Costs | Notifications =>
      "enterprise-portal-day-one"
    Agreements | ContractDocuments | OfflineCommerce => "access-flow"
    LeaseRequests | MachineAccess => "exclusive-machine-basics"
    Models => "client-api"
    DesktopIde => "developer-workbench"
  }
}

///|
fn guide_link(
  state : EnterpriseState,
  page : String,
  error : Bool,
) -> @rabbita.Html {
  match state.docs_base_url {
    Some(base) if base.has_prefix("https://") ||
      base.has_prefix("http://localhost:") ||
      base.has_prefix("http://127.0.0.1:") => {
      let root = base
        .split("#")
        .next()
        .unwrap_or(base[:])
        .to_owned()
        .split("?")
        .next()
        .unwrap_or(base[:])
        .to_owned()
      @html.a(
        class="quiet-button external-action",
        href=root + "?page=" + page,
        rel="noopener noreferrer",
        if error {
          enterprise_copy(state.locale, ViewErrorGuide)
        } else {
          enterprise_copy(state.locale, HowToUseThisPage)
        },
      )
    }
    _ => @html.nothing
  }
}

///|
pub fn costs_csv(state : EnterpriseState) -> String {
  let rows = [
    "organization_id,cost_center_id,name,projects,provisional_spend,budget_posture",
  ]
  for row in state.cost_centers {
    rows.push(
      [
        state.selected_organization_id.unwrap_or(
          state.membership
          .map(membership => membership.organization_id)
          .unwrap_or(""),
        ),
        row.cost_center_id,
        row.display_name,
        row.project_count.to_string(),
        row.provisional_spend,
        row.budget_posture,
      ]
      .map(csv_cell)
      .join(","),
    )
  }
  rows.join("\r\n") + "\r\n"
}
