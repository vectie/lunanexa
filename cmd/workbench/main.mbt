///|
priv struct RequestResult {
  output_text : String?
  receipt : String
  usage : @contracts.Usage
}

///|
#derive(FromJson)
priv struct ClientPublicError {
  status : Int32
  code : String
  message : String
  retryable : Bool
}

///|
#derive(FromJson)
priv struct ClientErrorEnvelope {
  public_error : ClientPublicError
}

///|
suberror WorkbenchClientError {
  PublicRejected(String, String, String, Bool, Bool)
  CompanyKeyQuotaExceeded(String, String)
  InvalidPublicResponse
}

///|
priv enum PublicFailureKind {
  PublicDetail(String, String, Bool)
  WorkspaceLoadUnavailable
  WorkloadResponseInvalid
}

///|
priv enum ClientOutcome {
  WorkspaceLoaded(@workspace.WorkspaceSelfContract, Array[String])
  CompanyWorkspaceLoaded(@workspace.WorkspaceSelfContract, Array[CompanyKey])
  RequestCompleted(RequestResult)
  CompanyKeyQuotaExhausted(String, String)
  PublicFailure(PublicFailureKind, String, Bool)
  ClockAdvanced(Int64, Int64)
  LocalActionFinished(Bool, Bool)
  ConnectionBoundOutcome(Int64, ClientOutcome)
  DraftBoundOutcome(Int64, ClientOutcome)
  InputBoundOutcome(Int64, ClientOutcome)
}

///|
#derive(Eq)
priv struct AppModel {
  endpoint : String
  scoped_token : String
  subject_ref : String
  company : CompanyConnection?
  demo_mode : Bool
  connecting : Bool
  clock_generation : Int64
  workbench : @workbench_ui.WorkbenchState
}

///|
priv enum AppMessage {
  EndpointChanged(String)
  TokenChanged(String)
  SubjectChanged(String)
  CompanyKeyChanged(String)
  Connect
  Workbench(@workbench_ui.WorkbenchMessage)
  Outcome(ClientOutcome)
}

///|
fn app_copy(
  locale : @i18n.Locale,
  english : String,
  chinese : String,
) -> String {
  @i18n.copy(locale, english, chinese)
}

///|
fn workbench_title(locale : @i18n.Locale) -> String {
  app_copy(
    locale, "能源谷“创未来”街区算力平台 Workbench", "能源谷“创未来”街区算力平台 开发者工作台",
  )
}

///|
extern "js" fn stored_locale() -> String =
  #| () => {
  #|   try {
  #|     const value = globalThis.localStorage?.getItem("lunanexa.locale");
  #|     return typeof value === "string" ? value : "";
  #|   } catch (_) {
  #|     return "";
  #|   }
  #| }

///|
extern "js" fn persist_locale(value : String) -> Unit =
  #| value => {
  #|   try {
  #|     globalThis.localStorage?.setItem("lunanexa.locale", value);
  #|   } catch (_) {}
  #| }

///|
extern "js" fn stored_local_preferences() -> String =
  #| () => {
  #|   try {
  #|     const value = globalThis.localStorage?.getItem("lunanexa.userPreferences.v1");
  #|     return typeof value === "string" && value.length <= 4096 ? value : "";
  #|   } catch (_) { return ""; }
  #| }

///|
extern "js" fn persist_local_preferences(value : String) -> Unit =
  #| value => {
  #|   try { globalThis.localStorage?.setItem("lunanexa.userPreferences.v1", value); }
  #|   catch (_) {}
  #| }

///|
fn load_local_preferences() -> @settings.UserLocalPreferences {
  let fallback = @settings.default_user_local_preferences()
  let raw = stored_local_preferences()
  if raw == "" {
    let legacy_locale = stored_locale()
    return if legacy_locale == "" {
      fallback
    } else {
      { ..fallback, locale: legacy_locale, }
    }
  }
  try {
    let preferences : @settings.UserLocalPreferences = @json.from_json(
      @json.parse(raw),
    )
    @settings.validate_user_local_preferences(preferences)
    preferences
  } catch {
    _ => fallback
  }
}

///|
extern "js" fn apply_document_locale(tag : String, title : String) -> Unit =
  #| (tag, title) => {
  #|   try {
  #|     if (globalThis.document?.documentElement) {
  #|       globalThis.document.documentElement.lang = tag;
  #|     }
  #|     if (globalThis.document) globalThis.document.title = title;
  #|   } catch (_) {}
  #| }

///|
fn sync_document_locale(locale : @i18n.Locale) -> Unit {
  apply_document_locale(locale.language_tag(), workbench_title(locale))
}

///|
fn configured_endpoint() -> String {
  let site = site_api_endpoint(browser_origin(), browser_path())
  let configured = configured_api_override()
  if browser_trial_requested() ||
    browser_company_organization() is Some(_) ||
    configured.is_empty() {
    site
  } else {
    configured
  }
}

///|
fn trial_session_mode(endpoint : String) -> Bool {
  browser_trial_requested() &&
  browser_company_organization() is None &&
  endpoint == site_api_endpoint(browser_origin(), browser_path())
}

///|
fn endpoint_is_safe(value : String) -> Bool {
  @browser_transport.endpoint_allowed(value)
}

///|
fn optional_subject_is_valid(value : String) -> Bool {
  let subject_ref = value.trim().to_owned()
  subject_ref == "" || @workspace.valid_identifier(subject_ref)
}

///|
extern "js" fn current_unix_ms() -> Int64 = "() => BigInt(Date.now())"

///|
extern "js" fn lease_clock_promise(
  expires_unix_ms : Int64,
) -> @js.Promise[@js.Value] =
  #| expires => new Promise(resolve => {
  #|   const remaining = expires - BigInt(Date.now());
  #|   const delay = remaining <= 0n ? 0 : Number(remaining > 60000n ? 60000n : remaining);
  #|   setTimeout(() => resolve(BigInt(Date.now())), delay);
  #| })

///|

///|
/// A fresh opaque identifier.
///
/// `crypto.randomUUID` exists only in a secure context, so on this deployment's
/// plain-HTTP pages it is `undefined` and calling it throws a `TypeError`. That
/// exception is not a LunaNexa error: it escapes the command that raised it, and
/// because the command runs inside the runtime's message drain it leaves the
/// application unable to process any further message until the page is
/// reloaded -- a silent freeze with no notice on screen.
///
/// The bytes come from `crypto.getRandomValues`, which is available without a
/// secure context, and the fallback keeps the function total. An identifier only
/// has to be unique; it must never be the reason a page stops working.
extern "js" fn random_identifier(prefix : String) -> String =
  #| prefix => {
  #|   const bytes = new Uint8Array(16);
  #|   if (globalThis.crypto && typeof crypto.getRandomValues === "function") {
  #|     crypto.getRandomValues(bytes);
  #|   } else {
  #|     for (let i = 0; i < bytes.length; i++) {
  #|       bytes[i] = Math.floor(Math.random() * 256);
  #|     }
  #|   }
  #|   bytes[6] = (bytes[6] & 0x0f) | 0x40;
  #|   bytes[8] = (bytes[8] & 0x3f) | 0x80;
  #|   const hex = Array.from(bytes, b => b.toString(16).padStart(2, "0")).join("");
  #|   return `${prefix}-${hex.slice(0, 8)}-${hex.slice(8, 12)}-${hex.slice(12, 16)}-${hex.slice(16, 20)}-${hex.slice(20)}`;
  #| }

///|
let workbench_read_timeout_ms = 10000

///|
extern "js" fn request_promise(
  verb : String,
  url : String,
  token : String,
  subject_ref : String,
  body : String,
  csrf : String,
  organization_id : String,
  timeout_ms : Int32,
  response_limit : Int32,
) -> @js.Promise[@js.Value] =
  #| async (verb, url, token, subject, body, csrf, organization, timeout, responseLimit) => {
  #|   const headers = {
  #|     "Accept": "application/json",
  #|     "Content-Type": "application/json"
  #|   };
  #|   if (token) headers["Authorization"] = `Bearer ${token}`;
  #|   if (csrf) headers["X-LunaNexa-CSRF"] = csrf;
  #|   if (subject) headers["X-LunaNexa-Subject"] = subject;
  #|   if (organization) headers["X-LunaNexa-Organization"] = organization;
  #|   const workload = verb === "POST";
  #|   const controller = new AbortController();
  #|   const timer = setTimeout(() => controller.abort(), timeout);
  #|   let response, text;
  #|   try {
  #|     response = await fetch(url, {
  #|       method: verb,
  #|       headers,
  #|       credentials: "same-origin",
  #|       cache: "no-store",
  #|       redirect: "error",
  #|       signal: controller.signal,
  #|       body: workload ? body : undefined
  #|     });
  #|     text = await response.text();
  #|   } catch (error) {
  #|     if (!controller.signal.aborted) throw error;
  #|     const denied = response?.status === 401 || response?.status === 403;
  #|     const code = denied
  #|       ? (response.status === 401 ? "Unauthenticated" : "Unauthorized")
  #|       : (workload ? "WorkbenchWorkloadUnconfirmed" : "WorkbenchConnectionTimedOut");
  #|     return JSON.stringify({public_error: {
  #|       status: denied ? response.status : 408,
  #|       code,
  #|       message: "", retryable: false
  #|     }});
  #|   } finally {
  #|     clearTimeout(timer);
  #|   }
  #|   if (text.length > responseLimit) throw new Error("response limit");
  #|   if (response.ok) return text;
  #|   let parsed = {};
  #|   try { parsed = JSON.parse(text); } catch (_) {}
  #|   const source = parsed && typeof parsed.error === "object" ? parsed.error : null;
  #|   const candidate = workload ? source?.code : typeof parsed?.error === "string" ? parsed.error : source?.code;
  #|   const code = typeof candidate === "string" && (workload ? candidate.length <= 64 : /^[A-Za-z0-9_-]{1,64}$/.test(candidate))
  #|     ? candidate : "RequestRejected";
  #|   const message = workload && typeof source?.message === "string" && source.message.length <= 256
  #|     ? source.message : "";
  #|   const retryable = workload ? source?.retryable === true : response.status >= 500;
  #|   return JSON.stringify({
  #|     public_error: {
  #|       status: response.status,
  #|       code,
  #|       message,
  #|       retryable
  #|     }
  #|   });
  #| }

///|
async fn request(
  verb : String,
  endpoint : String,
  path : String,
  token : String,
  subject_ref : String,
  body~ : String = "",
  organization_id? : String,
) -> String {
  if organization_id is Some(_) && !company_workspace_endpoint(endpoint) {
    raise WorkbenchClientError::InvalidPublicResponse
  }
  let base = if endpoint.has_suffix("/") {
    endpoint[:-1].to_owned()
  } else {
    endpoint
  }
  let session = if organization_id is Some(_) || trial_session_mode(endpoint) {
    Some(load_browser_session(endpoint))
  } else {
    None
  }
  let value = request_promise(
    verb,
    "\{base}\{path}",
    session.map(s => s.session_token).unwrap_or(token),
    if organization_id is Some(_) {
      ""
    } else {
      subject_ref
    },
    body,
    session.map(s => s.csrf_token).unwrap_or(""),
    organization_id.unwrap_or(""),
    workbench_read_timeout_ms,
    1048576,
  ).wait()
  let text : String = value.cast()
  validate_bootstrap_reply(text, path)
  text
}

///|
fn validate_bootstrap_reply(text : String, path : String) -> Unit raise {
  let value = @json.parse(text)
  if value is { "public_error": _, .. } {
    let rejected : ClientErrorEnvelope = @json.from_json(value)
    raise WorkbenchClientError::PublicRejected(
      rejected.public_error.code,
      "GET \{path} · HTTP \{rejected.public_error.status}",
      "",
      http_error_invalidates_authorization(
        rejected.public_error.status,
        rejected.public_error.code,
      ),
      rejected.public_error.retryable,
    )
  }
}

///|
async fn workload_request(
  endpoint : String,
  token : String,
  subject_ref : String,
  body : String,
  deadline_unix_ms : Int64,
  company? : CompanyInvocation,
) -> String {
  if company is Some(_) && !company_workspace_endpoint(endpoint) {
    raise WorkbenchClientError::InvalidPublicResponse
  }
  let base = if endpoint.has_suffix("/") {
    endpoint[:-1].to_owned()
  } else {
    endpoint
  }
  let session = if company is Some(_) || trial_session_mode(endpoint) {
    Some(load_browser_session(endpoint))
  } else {
    None
  }
  let (path, outgoing_body, organization_id) = match company {
    Some(invocation) =>
      (
        "/v1/portal/self/workbench/workloads",
        ({ "key_id": invocation.key_id, "workload": @json.parse(body) } : Json).stringify(),
        invocation.organization_id,
      )
    None =>
      (
        if session is Some(_) {
          "/v1/portal/self/trial/workloads"
        } else {
          "/v1/workloads"
        },
        body,
        "",
      )
  }
  let remaining_ms = deadline_unix_ms - current_unix_ms()
  guard remaining_ms > 0L else {
    raise WorkbenchClientError::PublicRejected(
      "WorkbenchConnectionTimedOut", "", "", false, false,
    )
  }
  // The workload runtime budget stays unchanged. Allow a bounded grace period
  // for the response after LunaNexa's own execution deadline.
  let timeout_ms = (remaining_ms + 10000L).to_int()
  let value = request_promise(
    "POST",
    "\{base}\{path}",
    session.map(s => s.session_token).unwrap_or(token),
    if company is Some(_) {
      ""
    } else {
      subject_ref
    },
    outgoing_body,
    session.map(s => s.csrf_token).unwrap_or(""),
    organization_id,
    timeout_ms,
    1048576,
  ).wait()
  value.cast()
}

///|
async fn load_workspace(
  endpoint : String,
  token : String,
  subject_ref : String,
) -> (@workspace.WorkspaceSelfContract, Array[String]) {
  let self_text = request(
    "GET", endpoint, "/v1/workspace/self", token, subject_ref,
  )
  let value = @json.parse(self_text)
  (@json.from_json(value), authorized_models_from_json(value))
}

///|
fn authorized_models_from_json(value : Json) -> Array[String] {
  let aliases : Array[String] = match value {
    { "allowed_models": value, .. } => @json.from_json(value) catch { _ => [] }
    _ => []
  }
  let result : Array[String] = []
  for model_name in aliases {
    if @workspace.valid_identifier(model_name) && !result.contains(model_name) {
      result.push(model_name)
    }
  }
  result
}

///|
fn state_from_workspace(
  current : @workbench_ui.WorkbenchState,
  contract : @workspace.WorkspaceSelfContract,
) -> @workbench_ui.WorkbenchState {
  let ready = contract.authorized && contract.readiness == WorkspaceReady
  let lease = if ready { contract.active_lease } else { None }
  let now = current_unix_ms()
  let selector = if current.model_selector == "" {
    "text.default"
  } else {
    current.model_selector
  }
  let request_limit = match lease {
    Some(value) =>
      match @workspace.capability_limit(value, TextGenerate) {
        Some(limit) => limit.max_requests_per_hour
        None => 0
      }
    None => 0
  }
  let loaded = {
    ..current,
    lease,
    now_unix_ms: now,
    model_selector: selector,
    usage: { ..current.usage, requests_limit: request_limit, },
    loading: false,
    success_message: None,
  }
  {
    ..loaded,
    error_message: if @workbench_ui.lease_ready(loaded) {
      None
    } else {
      Some(
        app_copy(
          current.locale,
          "This subject has no ready text-generation lease.",
          "此主体没有已就绪的文本生成租约。",
        ),
      )
    },
  }
}

///|
fn clear_connection_scope(model : AppModel) -> AppModel {
  let workbench = model.workbench
    .update(CancelDraftImport)
    .update(CancelDraftEdit)
  {
    ..model,
    connecting: false,
    clock_generation: model.clock_generation + 1L,
    workbench: {
      ..workbench,
      lease: None,
      allowed_models: [],
      output_text: "",
      receipt: "",
      usage: {
        requests_used: 0,
        requests_limit: 0,
        input_units: 0,
        output_units: 0,
        accelerator_ms: 0L,
      },
      loading: false,
      success_message: None,
      error_message: None,
    },
  }
}

///|
fn without_workspace_authority(
  state : @workbench_ui.WorkbenchState,
) -> @workbench_ui.WorkbenchState {
  {
    ..state,
    lease: None,
    allowed_models: [],
    usage: { ..state.usage, requests_limit: 0, },
  }
}

///|
fn workbench_at(
  state : @workbench_ui.WorkbenchState,
  now_unix_ms : Int64,
) -> @workbench_ui.WorkbenchState {
  let advanced = { ..state, now_unix_ms, }
  if @workbench_ui.lease_ready(state) && !@workbench_ui.lease_ready(advanced) {
    {
      ..advanced,
      success_message: None,
      error_message: Some(
        app_copy(
          state.locale,
          "The workspace lease is no longer active. Connect again after an administrator renews or replaces it.",
          "工作区租约已不再有效。请在管理员续订或替换租约后重新连接。",
        ),
      ),
    }
  } else {
    advanced
  }
}

///|
fn update_workbench_at(
  state : @workbench_ui.WorkbenchState,
  message : @workbench_ui.WorkbenchMessage,
  now_unix_ms : Int64,
) -> @workbench_ui.WorkbenchState {
  workbench_at(state, now_unix_ms).update(message)
}

///|
fn advance_clock_if_current(
  state : @workbench_ui.WorkbenchState,
  current_generation : Int64,
  tick_generation : Int64,
  now_unix_ms : Int64,
) -> @workbench_ui.WorkbenchState? {
  if current_generation == tick_generation {
    Some(workbench_at(state, now_unix_ms))
  } else {
    None
  }
}

///|
fn error_invalidates_authorization(code : @contracts.ErrorCode) -> Bool {
  code == Unauthenticated || code == Unauthorized
}

///|
fn http_error_invalidates_authorization(status : Int32, code : String) -> Bool {
  status == 401 ||
  status == 403 ||
  code == "Unauthenticated" ||
  code == "Unauthorized" ||
  code == "AccessDenied" ||
  code == "WorkspaceAccessDenied"
}

///|
fn state_after_public_failure(
  state : @workbench_ui.WorkbenchState,
  message : String,
  receipt : String,
  authorization_stale : Bool,
  now_unix_ms : Int64,
) -> @workbench_ui.WorkbenchState {
  {
    ..(if authorization_stale {
      without_workspace_authority(state)
    } else {
      state
    }),
    now_unix_ms,
    receipt,
    loading: false,
    success_message: None,
    error_message: Some(
      if authorization_stale {
        "\{message} \{app_copy(state.locale, "Workspace authorization was invalidated; connect again before sending another request.", "工作区访问权限已失效；请重新连接后再发送请求。")}"
      } else {
        message
      },
    ),
  }
}

///|
fn public_failure_message(
  locale : @i18n.Locale,
  kind : PublicFailureKind,
) -> String {
  match kind {
    WorkspaceLoadUnavailable =>
      app_copy(
        locale, "The workspace could not be loaded. Check the endpoint, subject, and scoped credential.",
        "无法加载工作区。请检查端点、主体和限定范围的凭据。",
      )
    WorkloadResponseInvalid =>
      app_copy(
        locale, "The workload was not accepted or did not return a valid public response.",
        "工作负载未被接受，或未返回有效的公开响应。",
      )
    PublicDetail(code, message, retryable) => {
      if code == "WorkbenchConnectionTimedOut" {
        return app_copy(
          locale, "The connection timed out. Try connecting again.", "连接超时，请重新连接。",
        )
      }
      if code == "WorkbenchConnectionUnavailable" {
        return app_copy(
          locale, "The workspace connection is temporarily unavailable. Try connecting again.",
          "工作区连接暂不可用，请重新连接。",
        )
      }
      if code == "WorkbenchKeyUnavailable" || code == "WorkbenchKeyDenied" {
        return app_copy(
          locale, "Refresh and select an active text API key.", "请刷新工作区，然后选择有效的文本 API 密钥。",
        )
      }
      if code == "CompanyWorkspaceAccessUnavailable" {
        return app_copy(
          locale, "Check the selected company and ask your administrator to enable workspace access.",
          "请核对所选企业，并联系管理员开通工作区。",
        )
      }
      if code == "WorkbenchWorkloadUnconfirmed" {
        return app_copy(
          locale, "The response timed out. The request may have completed.", "等待响应超时。此次请求可能已执行。",
        )
      }
      let detail = if code == "Unauthenticated" && message == "" {
        app_copy(
          locale, "Sign in again through the enterprise portal, then reconnect this workbench.",
          "请先在企业门户重新登录，然后重新连接工作台。",
        )
      } else if message == "" {
        app_copy(
          locale, "The workload was rejected.", "工作负载已被拒绝。",
        )
      } else {
        message
      }
      let retry = if retryable {
        app_copy(locale, " You may retry.", " 可以重试。")
      } else {
        ""
      }
      "\{code}: \{detail}\{retry}"
    }
  }
}

///|
fn make_workload(
  state : @workbench_ui.WorkbenchState,
  now_unix_ms : Int64,
  memory_ceiling_mib~ : Int32 = 8192,
  runtime_ms~ : Int64 = 30000L,
  classification~ : @contracts.DataClass = Internal,
) -> @contracts.WorkloadEnvelope raise {
  guard state.lease is Some(lease) else { fail("workspace lease missing") }
  guard @workspace.capability_limit(lease, TextGenerate) is Some(limit) else {
    fail("text generation unavailable")
  }
  guard @workbench_ui.active_file(state) is Some(file) else {
    fail("browser draft missing")
  }
  let draft_prompt : Json = {
    "instruction": state.instruction,
    "file": {
      "path": file.path,
      "language": file.language,
      "content": file.content,
    },
  }
  // Runtime adapters accept canonical input/messages, not editor-specific keys.
  let payload : Json = { "input": draft_prompt.stringify() }
  let input_units = @utf8.encode(payload.stringify()).length()
  if input_units > limit.max_input_units_per_request {
    fail("request exceeds lease limit")
  }
  {
    version: @contracts.contract_version,
    idempotency_key: random_identifier("idem"),
    workload_id: random_identifier("workload"),
    tenant_ref: lease.tenant_ref,
    credential_scope: "inference",
    capability: TextGenerate,
    model_selector: state.model_selector,
    payload,
    data_policy: {
      classification,
      retention: Ephemeral,
      allow_cache: false,
      allow_training_reuse: false,
    },
    deadline_unix_ms: now_unix_ms + runtime_ms,
    priority: Interactive,
    latency_class: Realtime,
    resource_ceiling: {
      max_input_units: input_units,
      max_output_units: limit.max_output_units_per_request,
      max_runtime_ms: runtime_ms,
      max_accelerator_memory_mib: memory_ceiling_mib,
    },
    stream: false,
    output_format: "text",
    trace_token: random_identifier("trace"),
  }
}

///|
async fn send_workload(
  endpoint : String,
  token : String,
  subject_ref : String,
  state : @workbench_ui.WorkbenchState,
  company? : CompanyInvocation,
) -> RequestResult {
  let trial = trial_session_mode(endpoint)
  let browser_workspace = trial || company is Some(_)
  let memory_ceiling_mib = if company is Some(invocation) {
    invocation.model_memory_mib
  } else if trial {
    let catalog = request(
      "GET", endpoint, "/v1/portal/self/models", token, subject_ref,
    )
    trial_model_memory(catalog, state.model_selector)
  } else {
    8192
  }
  let envelope = make_workload(
    state,
    current_unix_ms(),
    memory_ceiling_mib~,
    runtime_ms=if browser_workspace { 120000L } else { 30000L },
    classification=if browser_workspace { Confidential } else { Internal },
  )
  let response_text = workload_request(
    endpoint,
    token,
    subject_ref,
    envelope.to_json().stringify(),
    envelope.deadline_unix_ms,
    company?,
  )
  let response_json = @json.parse(response_text)
  let response : @contracts.WorkloadResponse = @json.from_json(response_json) catch {
    _ => {
      let rejection : ClientErrorEnvelope = @json.from_json(response_json) catch {
        _ => raise WorkbenchClientError::InvalidPublicResponse
      }
      if company is Some(invocation) &&
        rejection.public_error.status == 429 &&
        rejection.public_error.code == "QuotaExceeded" {
        raise WorkbenchClientError::CompanyKeyQuotaExceeded(
          invocation.organization_id,
          invocation.key_id,
        )
      }
      raise WorkbenchClientError::PublicRejected(
        rejection.public_error.code,
        rejection.public_error.message,
        "",
        http_error_invalidates_authorization(
          rejection.public_error.status,
          rejection.public_error.code,
        ),
        rejection.public_error.retryable,
      )
    }
  }
  match response.error {
    Some(error) =>
      raise WorkbenchClientError::PublicRejected(
        "\{Repr(error.code)}",
        error.message,
        error.correlation_receipt,
        error_invalidates_authorization(error.code),
        error.retryable,
      )
    None => {
      let output_text = response.output.map(normalized_output_text)
      { output_text, receipt: response.audit_receipt, usage: response.usage, }
    }
  }
}

///|
fn normalized_output_text(output : Json) -> String {
  match output {
    String(text) => text
    { "output_text": String(text), .. } => text
    { "output": Array(items), .. } => {
      let texts : Array[String] = []
      for item in items {
        if item
          is {
            "type": "message",
            "role": "assistant",
            "content": Array(parts),
            ..
          } {
          for part in parts {
            if part is { "type": "output_text", "text": String(text), .. } {
              texts.push(text)
            }
          }
        }
      }
      if texts.is_empty() {
        output.stringify()
      } else {
        texts.join("\n")
      }
    }
    _ => output.stringify()
  }
}

///|
fn lease_clock_command(
  state : @workbench_ui.WorkbenchState,
  generation : Int64,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  match state.lease {
    Some(lease) if state.now_unix_ms < lease.expires_unix_ms =>
      @rabbita.perform(outcome => emit(Outcome(outcome)), async fn() noraise {
        try lease_clock_promise(lease.expires_unix_ms).wait() catch {
          _ => ClockAdvanced(current_unix_ms(), generation)
        } noraise {
          value => {
            let now : Int64 = value.cast()
            ClockAdvanced(now, generation)
          }
        }
      })
    _ => @rabbita.none
  }
}

///|
async fn read_workspace_outcome(model : AppModel) -> ClientOutcome noraise {
  try {
    match model.company {
      Some(company) => {
        let (contract, keys) = load_company_workspace(
          model.endpoint,
          company.organization_id,
        )
        CompanyWorkspaceLoaded(contract, keys)
      }
      None => {
        let (contract, aliases) = load_workspace(
          model.endpoint,
          model.scoped_token,
          model.subject_ref,
        )
        WorkspaceLoaded(contract, aliases)
      }
    }
  } catch {
    WorkbenchClientError::PublicRejected(
      code,
      message,
      receipt,
      stale,
      retryable,
    ) =>
      if model.company is Some(_) &&
        [
          "PortalAccessDenied", "WorkspaceAccessDenied", "OrganizationSelectionRequired",
        ].contains(code) {
        PublicFailure(
          PublicDetail("CompanyWorkspaceAccessUnavailable", "", false),
          receipt,
          stale,
        )
      } else {
        PublicFailure(PublicDetail(code, message, retryable), receipt, stale)
      }
    _ =>
      if model.company is Some(_) {
        PublicFailure(
          PublicDetail("WorkbenchConnectionUnavailable", "", true),
          "",
          true,
        )
      } else {
        PublicFailure(WorkspaceLoadUnavailable, "", true)
      }
  }
}

///|
fn connect_command(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  let complete = (outcome : ClientOutcome) => {
    emit(Outcome(ConnectionBoundOutcome(model.clock_generation, outcome)))
  }
  @rabbita.perform(complete, async fn() noraise {
    read_workspace_outcome(model)
  })
}

///|
fn send_command(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  @rabbita.perform(outcome => emit(Outcome(outcome)), async fn() noraise {
    run_workload_command(model)
  })
}

///|
async fn run_workload_command(model : AppModel) -> ClientOutcome noraise {
  let outcome = send_workload_outcome(model)
  ConnectionBoundOutcome(
    model.clock_generation,
    DraftBoundOutcome(
      model.workbench.draft_import_generation,
      // A confirmed quota denial applies to this key even if the draft changes.
      if outcome is CompanyKeyQuotaExhausted(_, _) {
        outcome
      } else {
        InputBoundOutcome(model.workbench.draft_revision, outcome)
      },
    ),
  )
}

///|
async fn send_workload_outcome(model : AppModel) -> ClientOutcome noraise {
  let company = match model.company {
    Some(company) => {
      guard model.selected_company_key() is Some(key) &&
        key.allowed_models.contains(model.workbench.model_selector) &&
        key.model_memory_mib.get(model.workbench.model_selector) is Some(memory) &&
        memory > 0 else {
        return PublicFailure(
          PublicDetail("WorkbenchKeyUnavailable", "", false),
          "",
          true,
        )
      }
      Some({
        organization_id: company.organization_id,
        key_id: key.key_id,
        model_memory_mib: memory,
      })
    }
    None => None
  }
  try
    send_workload(
      model.endpoint,
      model.scoped_token,
      model.subject_ref,
      model.workbench,
      company?,
    )
  catch {
    WorkbenchClientError::CompanyKeyQuotaExceeded(organization_id, key_id) =>
      CompanyKeyQuotaExhausted(organization_id, key_id)
    WorkbenchClientError::PublicRejected(
      code,
      message,
      receipt,
      stale,
      retryable,
    ) => PublicFailure(PublicDetail(code, message, retryable), receipt, stale)
    _ => PublicFailure(WorkloadResponseInvalid, "", false)
  } noraise {
    result => RequestCompleted(result)
  }
}

///|
fn complete_request(
  model : AppModel,
  result : RequestResult,
  now_unix_ms : Int64,
) -> AppModel {
  {
    ..model,
    connecting: false,
    workbench: {
      ..model.workbench,
      now_unix_ms,
      output_text: result.output_text.unwrap_or(
        app_copy(
          model.workbench.locale,
          "Request completed without normalized output.",
          "请求已完成，但没有规范化输出。",
        ),
      ),
      receipt: result.receipt,
      usage: {
        requests_used: model.workbench.usage.requests_used + 1,
        requests_limit: model.workbench.usage.requests_limit,
        input_units: model.workbench.usage.input_units +
        result.usage.input_units,
        output_units: model.workbench.usage.output_units +
        result.usage.output_units,
        accelerator_ms: model.workbench.usage.accelerator_ms +
        result.usage.accelerator_ms,
      },
      loading: false,
      success_message: Some(
        app_copy(
          model.workbench.locale,
          "Workload completed with a public receipt.",
          "工作负载已完成，并生成公开回执。",
        ),
      ),
      error_message: None,
    },
  }
}

///|
fn update(
  model : AppModel,
  message : AppMessage,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  match message {
    Outcome(ConnectionBoundOutcome(generation, outcome)) =>
      if generation == model.clock_generation {
        update(model, Outcome(outcome), emit)
      } else {
        (model, @rabbita.none)
      }
    Outcome(InputBoundOutcome(revision, outcome)) => {
      let (next, cmd) = update(model, Outcome(outcome), emit)
      if revision == model.workbench.draft_revision {
        (next, cmd)
      } else {
        // The request still settles usage/loading and authorization failures,
        // but its output/receipt must never describe a different draft/input.
        (
          {
            ..next,
            workbench: {
              ..next.workbench,
              output_text: "",
              receipt: "",
              success_message: if outcome is RequestCompleted(_) {
                Some(
                  app_copy(
                    model.workbench.locale,
                    "The earlier request finished after its input changed. Its output and receipt are hidden; usage is still recorded.",
                    "先前请求在输入更改后结束，其输出和回执已隐藏，但用量仍会记录。",
                  ),
                )
              } else {
                None
              },
              error_message: next.workbench.error_message.map(detail => {
                app_copy(
                  model.workbench.locale,
                  "Earlier request (input has changed): ",
                  "先前请求（输入已更改）：",
                ) +
                detail
              }),
            },
          },
          cmd,
        )
      }
    }
    Outcome(DraftBoundOutcome(generation, outcome)) =>
      if generation == model.workbench.draft_import_generation &&
        model.workbench.loading {
        match outcome {
          CompanyKeyQuotaExhausted(organization_id, key_id) =>
            (
              model.retire_exhausted_company_key(organization_id, key_id),
              @rabbita.none,
            )
          _ => update(model, Outcome(outcome), emit)
        }
      } else {
        (model, @rabbita.none)
      }
    Outcome(CompanyKeyQuotaExhausted(_, _)) => (model, @rabbita.none)
    Workbench(ReadDraftFile) => {
      if model.workbench.loading {
        return (model, @rabbita.none)
      }
      let state = model.workbench.update(ReadDraftFile)
      (
        { ..model, workbench: state, },
        read_drafts_command(state.draft_import_generation, emit),
      )
    }
    Workbench(ExportDrafts) =>
      (
        model,
        @rabbita.perform(result => emit(Outcome(result)), async fn() noraise {
          try
            export_drafts_promise(@workbench_ui.export_drafts(model.workbench)).wait()
          catch {
            _ => LocalActionFinished(false, true)
          } noraise {
            _ => LocalActionFinished(true, true)
          }
        }),
      )
    Workbench(CopyDiagnostic(value)) =>
      (
        model,
        @rabbita.perform(result => emit(Outcome(result)), async fn() noraise {
          try copy_diagnostic_promise(value).wait() catch {
            _ => LocalActionFinished(false, false)
          } noraise {
            _ => LocalActionFinished(true, false)
          }
        }),
      )
    Outcome(LocalActionFinished(ok, exported)) =>
      (
        {
          ..model,
          workbench: {
            ..model.workbench,
            success_message: if ok {
              Some(
                if exported {
                  app_copy(
                    model.workbench.locale,
                    "Draft download requested. Keep the exported file private.",
                    "已请求下载草稿，请妥善保管导出文件。",
                  )
                } else {
                  app_copy(
                    model.workbench.locale,
                    "Diagnostic identifier copied.",
                    "已复制诊断标识。",
                  )
                },
              )
            } else {
              None
            },
            error_message: if ok {
              None
            } else {
              Some(
                app_copy(
                  model.workbench.locale,
                  "Your browser blocked this action. Check download or clipboard permission and retry.",
                  "浏览器阻止了该操作，请检查下载或剪贴板权限后重试。",
                ),
              )
            },
          },
        },
        @rabbita.none,
      )
    EndpointChanged(_) | TokenChanged(_) | SubjectChanged(_) if model.company
      is Some(_) => (model, @rabbita.none)
    EndpointChanged(value) =>
      ({ ..clear_connection_scope(model), endpoint: value, }, @rabbita.none)
    TokenChanged(value) =>
      ({ ..clear_connection_scope(model), scoped_token: value, }, @rabbita.none)
    SubjectChanged(value) =>
      ({ ..clear_connection_scope(model), subject_ref: value, }, @rabbita.none)
    CompanyKeyChanged(value) => (model.select_company_key(value), @rabbita.none)
    Connect => {
      if model.connecting || model.workbench.loading {
        return (model, @rabbita.none)
      }
      let model = {
        ..model,
        company: model.company.map(company => { ..company, keys: [], }),
        workbench: without_workspace_authority(
          model.workbench.update(CancelDraftImport).update(CancelDraftEdit),
        ),
      }
      let endpoint = model.endpoint.trim().to_owned()
      let subject_ref = model.subject_ref.trim().to_owned()
      if !endpoint_is_safe(endpoint) ||
        (model.company is Some(_) && !company_workspace_endpoint(endpoint)) {
        return (
          {
            ..model,
            connecting: false,
            workbench: {
              ..model.workbench,
              loading: false,
              success_message: None,
              error_message: Some(
                app_copy(
                  model.workbench.locale,
                  "Use an HTTPS controller origin, or HTTP on loopback for local acceptance.",
                  "请使用 HTTPS 控制器源站；本地验收可在回环地址上使用 HTTP。",
                ),
              ),
            },
          },
          @rabbita.none,
        )
      }
      if !optional_subject_is_valid(subject_ref) {
        return (
          {
            ..model,
            connecting: false,
            workbench: {
              ..model.workbench,
              loading: false,
              success_message: None,
              error_message: Some(
                app_copy(
                  model.workbench.locale,
                  "The optional loopback subject must be an opaque identifier using letters, digits, '.', '-', '_', or ':'.",
                  "可选的回环主体必须是不透明标识符，只能使用字母、数字、'.'、'-'、'_' 或 ':'。",
                ),
              ),
            },
          },
          @rabbita.none,
        )
      }
      let next = {
        ..model,
        endpoint,
        subject_ref,
        connecting: true,
        clock_generation: model.clock_generation + 1L,
        workbench: {
          ..workbench_at(model.workbench, current_unix_ms()),
          success_message: None,
          error_message: None,
        },
      }
      (next, connect_command(next, emit))
    }
    Workbench(SendRequest) => {
      // A second click while the first command is in flight is inert.
      if model.workbench.loading {
        return (model, @rabbita.none)
      }
      let now = current_unix_ms()
      let current = if model.demo_mode {
        model.workbench
      } else {
        workbench_at(model.workbench, now)
      }
      if model.connecting {
        return (
          {
            ..model,
            workbench: {
              ..current,
              error_message: Some(
                app_copy(
                  current.locale,
                  "Wait for workspace authorization to finish loading.",
                  "请等待工作区访问权限加载完成。",
                ),
              ),
            },
          },
          @rabbita.none,
        )
      }
      let next = { ..model, workbench: current.update(SendRequest), }
      if next.workbench.loading {
        if next.demo_mode {
          (
            complete_request(
              next,
              {
                output_text: Some(
                  app_copy(
                    next.workbench.locale,
                    "Demo result: the selected MoonBit draft is syntactically focused. Add a test that captures its expected output before connecting a real controller.",
                    "演示结果：所选 MoonBit 草稿结构清晰。连接真实控制器前，请添加一个验证预期输出的测试。",
                  ),
                ),
                receipt: "demo:workload:read-only",
                usage: {
                  input_units: 96,
                  output_units: 34,
                  accelerator_ms: 18L,
                  queue_ms: 0L,
                },
              },
              now,
            ),
            @rabbita.none,
          )
        } else {
          (next, send_command(next, emit))
        }
      } else {
        (next, @rabbita.none)
      }
    }
    Workbench(ModelChanged(value)) => {
      if model.company is Some(_) &&
        !model.workbench.allowed_models.contains(value) {
        return (model, @rabbita.none)
      }
      persist_local_preferences(
        {
          ..@settings.default_user_local_preferences(),
          locale: model.workbench.locale.storage_value(),
          default_model_alias: value,
        }
        .to_json()
        .stringify(),
      )
      (
        {
          ..model,
          workbench: update_workbench_at(
            model.workbench,
            ModelChanged(value),
            current_unix_ms(),
          ),
        },
        @rabbita.none,
      )
    }
    Workbench(LocaleChanged(locale)) => {
      persist_locale(locale.storage_value())
      persist_local_preferences(
        {
          ..@settings.default_user_local_preferences(),
          locale: locale.storage_value(),
          default_model_alias: model.workbench.model_selector,
        }
        .to_json()
        .stringify(),
      )
      sync_document_locale(locale)
      (
        {
          ..model,
          workbench: update_workbench_at(
            model.workbench,
            LocaleChanged(locale),
            current_unix_ms(),
          ),
        },
        @rabbita.none,
      )
    }
    Workbench(message) =>
      (
        {
          ..model,
          workbench: update_workbench_at(
            model.workbench,
            message,
            current_unix_ms(),
          ),
        },
        @rabbita.none,
      )
    Outcome(CompanyWorkspaceLoaded(contract, keys)) => {
      guard model.company is Some(company) else {
        return (model, @rabbita.none)
      }
      let workbench = state_from_workspace(model.workbench, contract)
      let workbench = {
        ..workbench,
        allowed_models: [],
        model_selector: if company.require_key_selection {
          ""
        } else {
          workbench.model_selector
        },
      }
      let ready = @workbench_ui.lease_ready(workbench)
      let next = {
        ..model,
        connecting: false,
        company: Some({
          ..company,
          keys: if ready {
            keys
          } else {
            []
          },
          selected_key_id: "",
        }),
        workbench: {
          ..workbench,
          error_message: if !ready {
            Some(
              app_copy(
                workbench.locale,
                "Ask your administrator to enable workspace access.",
                "请联系管理员开通工作区。",
              ),
            )
          } else if keys.is_empty() {
            Some(
              app_copy(
                workbench.locale,
                "Create a key for a company text model in MaaS, then refresh the workspace.",
                "请在 MaaS 为企业文本模型创建密钥，然后刷新工作区。",
              ),
            )
          } else {
            None
          },
        },
      }
      let selected = if ready &&
        keys.length() == 1 &&
        !company.require_key_selection {
        keys[0].key_id
      } else {
        company.selected_key_id
      }
      let next = next.select_company_key(selected)
      (next, lease_clock_command(next.workbench, next.clock_generation, emit))
    }
    Outcome(WorkspaceLoaded(contract, aliases)) => {
      let workbench = state_from_workspace(model.workbench, contract)
      let ready = @workbench_ui.lease_ready(workbench)
      let next = {
        ..model,
        connecting: false,
        subject_ref: contract.subject_ref,
        workbench: {
          ..workbench,
          allowed_models: if ready {
            aliases
          } else {
            []
          },
          model_selector: if !ready ||
            aliases.contains(model.workbench.model_selector) {
            model.workbench.model_selector
          } else {
            aliases.get(0).unwrap_or("")
          },
        },
      }
      (next, lease_clock_command(next.workbench, next.clock_generation, emit))
    }
    Outcome(RequestCompleted(result)) =>
      (complete_request(model, result, current_unix_ms()), @rabbita.none)
    Outcome(PublicFailure(kind, receipt, authorization_stale)) => {
      let workbench = state_after_public_failure(
        model.workbench,
        public_failure_message(model.workbench.locale, kind),
        receipt,
        authorization_stale,
        current_unix_ms(),
      )
      (
        {
          ..model,
          connecting: false,
          company: if authorization_stale {
            model.company.map(company => {
              ..company,
              keys: [],
              selected_key_id: "",
            })
          } else {
            model.company
          },
          workbench: if model.company is Some(_) &&
            kind is PublicDetail("Unauthenticated", _, _) {
            {
              ..workbench,
              error_message: Some(
                app_copy(
                  workbench.locale,
                  "Sign in to the enterprise portal, then refresh this workbench.",
                  "登录企业门户后，返回这里刷新工作台。",
                ),
              ),
            }
          } else {
            workbench
          },
        },
        @rabbita.none,
      )
    }
    Outcome(ClockAdvanced(now_unix_ms, generation)) => {
      let advanced = advance_clock_if_current(
        model.workbench,
        model.clock_generation,
        generation,
        now_unix_ms,
      )
      match advanced {
        None => (model, @rabbita.none)
        Some(workbench) => {
          let next = { ..model, workbench, }
          (
            next,
            lease_clock_command(next.workbench, next.clock_generation, emit),
          )
        }
      }
    }
  }
}

///|
fn app_view(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Html {
  let ready = @workbench_ui.lease_ready(model.workbench)
  let locale = model.workbench.locale
  let transport_allowed = endpoint_is_safe(model.endpoint.trim().to_owned())
  @html.div(class="workbench-app", [
    @html.style_tag(
      (
        #|.workbench-app{position:relative;min-height:100vh;background:#070b11}
        #|.demo-flag{position:fixed;z-index:40;right:1rem;bottom:1rem;padding:.48rem .7rem;border:1px solid rgba(117,230,182,.35);border-radius:999px;background:#0a1019;color:#75e6b6;font:800 .66rem/1 system-ui;box-shadow:0 12px 36px rgba(0,0,0,.3)}
        #|.connection-panel{color:var(--ink,#f4f7fb)}
        #|.company-connection{display:flex;flex-wrap:wrap;align-items:center;justify-content:flex-end;gap:.65rem;padding:.6rem 1rem;background:#0a1019;color:#f4f7fb;border-bottom:1px solid #253248}
        #|.company-connection-field{display:flex;flex-wrap:wrap;align-items:center;gap:.5rem;min-width:0}
        #|.company-connection select,.company-connection button{min-height:2.75rem;max-width:100%;padding:.25rem .55rem;border:1px solid #33445f;border-radius:.45rem;background:#111c2a;color:inherit}
        #|.company-connection a{color:#75e6b6;padding:.45rem .25rem}
        #|.company-connection :disabled{opacity:.6}
        #|.connection-panel>summary{list-style:none}
        #|.connection-panel>summary::-webkit-details-marker{display:none}
        #|.connection-summary{min-height:2.6rem;padding:.45rem 1rem;display:flex;align-items:center;justify-content:space-between;gap:1rem;border-bottom:1px solid var(--line,#253248);background:#0a1019;cursor:pointer}
        #|.connection-summary>div{display:flex;align-items:center;gap:.5rem}
        #|.connection-summary strong{font-size:.73rem}
        #|.summary-indicator{width:.45rem;height:.45rem;border-radius:50%;background:var(--accent,#75e6b6)}
        #|.summary-endpoint{overflow:hidden;max-width:34rem;color:var(--muted,#91a0b7);font:600 .66rem/1.3 ui-monospace,SFMono-Regular,Menlo,monospace;text-overflow:ellipsis;white-space:nowrap}
        #|.connection-body{padding:1rem;border-bottom:1px solid var(--line,#253248);background:var(--panel,#101824)}
        #|.connection-heading{margin-bottom:.9rem}
        #|.connection-heading h2{margin:0;font-size:1.05rem;letter-spacing:-.015em}
        #|.connection-primary{display:grid;grid-template-columns:minmax(13rem,1fr) auto;gap:.65rem;align-items:end}
        #|.connection-field label{display:block;margin-bottom:.32rem;color:var(--muted-strong,#bdc7d5);font-size:.7rem;font-weight:750}
        #|.connection-field input{width:100%;min-height:2.75rem;padding:.62rem .7rem;border:1px solid var(--line-strong,#33445f);border-radius:.55rem;background:#111c2a;color:var(--ink,#f4f7fb)}
        #|.connection-field input::placeholder{color:#65758e}
        #|.connection-primary button{min-height:2.75rem;border-color:var(--accent-strong,#37c98e);background:var(--accent,#75e6b6);color:var(--accent-ink,#06261a);font-weight:850}
        #|.connection-advanced{margin-top:.7rem;border-top:1px solid var(--line,#253248)}
        #|.connection-advanced>summary{padding:.7rem 0 .2rem;color:var(--muted-strong,#bdc7d5);font-size:.7rem;font-weight:700;cursor:pointer}
        #|.connection-advanced>summary:after{content:" +";color:var(--muted,#91a0b7)}
        #|.connection-advanced[open]>summary:after{content:" −"}
        #|.advanced-grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:.65rem;padding-top:.55rem}
        #|.connection-security,.connection-loading,.connection-transport-warning{margin:.75rem 0 0;padding:.68rem .75rem;border:1px solid var(--line,#253248);border-radius:.5rem;background:rgba(255,255,255,.018);color:var(--muted,#91a0b7);font-size:.68rem;line-height:1.5}
        #|.connection-loading{border-color:rgba(117,230,182,.35);color:var(--accent,#75e6b6)}
        #|.connection-transport-warning{border-color:rgba(255,184,77,.52);background:rgba(255,184,77,.08);color:#ffd18a}
        #|.connection-panel.is-gated{position:absolute;z-index:20;top:7rem;right:max(2rem,calc((100vw - 76rem)/2));width:24rem;border:1px solid var(--line-strong,#33445f);border-radius:.85rem;overflow:hidden;background:var(--panel,#101824);box-shadow:var(--shadow,0 24px 70px rgba(0,0,0,.34))}
        #|.connection-panel.is-gated>.connection-summary{display:none}
        #|.connection-panel.is-gated .connection-body{padding:1.25rem;border-bottom:0}
        #|.connection-panel.is-gated .connection-primary{grid-template-columns:1fr}
        #|.connection-panel.is-gated .connection-primary button{width:100%}
        #|.connection-panel.is-connected{position:relative;z-index:14}
        #|.connection-panel.is-connected[open] .connection-body{display:grid;grid-template-columns:minmax(14rem,20rem) minmax(20rem,1fr);gap:0 1rem}
        #|.connection-panel.is-connected[open] .connection-heading{grid-row:1/4}
        #|.connection-panel.is-connected[open] .connection-loading{grid-column:2}
        #|@media(max-width:64rem){.connection-panel.is-gated{position:relative;top:auto;right:auto;width:auto;margin:1rem;border-radius:.75rem}.connection-panel.is-gated>.connection-summary{display:none}.connection-panel.is-connected[open] .connection-body{display:block}}
        #|@media(max-width:48rem){.connection-summary{align-items:flex-start;flex-direction:column;gap:.2rem}.summary-endpoint{max-width:100%}.advanced-grid,.connection-primary{grid-template-columns:1fr}.connection-primary button{width:100%}}
      ),
    ),
    if model.demo_mode {
      @html.div(
        class="demo-flag",
        app_copy(
          locale, "DEMO · simulated inference", "演示 · 模拟推理",
        ),
      )
    } else {
      @html.nothing
    },
    if model.company is Some(company) {
      company_connection_view(model, company, emit)
    } else {
      @html.details(
        class=if ready {
          "connection-panel is-connected"
        } else {
          "connection-panel is-gated"
        },
        open=!ready,
        attrs=@html.Attrs::build().aria_label(
          app_copy(locale, "Workspace connection", "工作区连接"),
        ),
        [
          @html.summary(class="connection-summary", [
            @html.div([
              @html.span(class="summary-indicator", ""),
              @html.strong(
                app_copy(locale, "Controller connection", "控制器连接"),
              ),
            ]),
            @html.span(class="summary-endpoint", model.endpoint),
          ]),
          @html.div(class="connection-body", [
            @html.div(class="connection-heading", [
              @html.h2(
                app_copy(locale, "Connect to LunaNexa", "连接到 LunaNexa"),
              ),
            ]),
            @html.div(class="connection-primary", [
              if trial_session_mode(model.endpoint) {
                @html.p(
                  app_copy(
                    locale, "Connect with your current trial session.", "使用当前试用会话连接。",
                  ),
                )
              } else {
                @html.div(class="connection-field", [
                  @html.label(
                    for_="workspace-token",
                    app_copy(
                      locale, "Scoped inference token", "限定范围的推理令牌",
                    ),
                  ),
                  @html.input(
                    id="workspace-token",
                    input_type=Password,
                    value=model.scoped_token,
                    placeholder=app_copy(
                      locale, "Paste your expiring token", "粘贴有时效的令牌",
                    ),
                    auto_complete="off",
                    attrs=@html.Attrs::build().disabled(
                      !transport_allowed ||
                      model.connecting ||
                      model.workbench.loading,
                    ),
                    on_input=emit.map(value => TokenChanged(value)),
                  ),
                ])
              },
              @html.button(
                type_="button",
                disabled=model.endpoint.trim() == "" ||
                  !transport_allowed ||
                  (
                    model.scoped_token == "" &&
                    !trial_session_mode(model.endpoint)
                  ) ||
                  model.connecting ||
                  model.workbench.loading,
                on_click=emit(Connect),
                app_copy(locale, "Connect / refresh", "连接 / 刷新"),
              ),
            ]),
            if !transport_allowed {
              @html.p(
                class="connection-transport-warning",
                attrs=@html.Attrs::build().role("alert"),
                app_copy(
                  locale, "Credential entry is blocked on public plain HTTP. Use HTTPS, or a localhost-only acceptance tunnel.",
                  "公共明文 HTTP 已禁止输入凭据。请使用 HTTPS，或仅限本机回环的验收隧道。",
                ),
              )
            } else if model.endpoint.has_prefix("http://") {
              @html.p(
                class="connection-transport-warning",
                app_copy(
                  locale, "HTTP traffic is not encrypted. Use this temporary connection only on a trusted network.",
                  "HTTP 流量未加密。此临时连接仅适用于可信网络。",
                ),
              )
            } else {
              @html.nothing
            },
            @html.details(class="connection-advanced", [
              @html.summary(
                app_copy(
                  locale, "Advanced connection settings", "高级连接设置",
                ),
              ),
              @html.div(class="advanced-grid", [
                @html.div(class="connection-field", [
                  @html.label(
                    for_="workspace-endpoint",
                    app_copy(locale, "Controller endpoint", "控制器端点"),
                  ),
                  @html.input(
                    id="workspace-endpoint",
                    value=model.endpoint,
                    placeholder="https://controller.example",
                    attrs=@html.Attrs::build().disabled(
                      model.connecting || model.workbench.loading,
                    ),
                    on_input=emit.map(value => EndpointChanged(value)),
                  ),
                ]),
                @html.div(class="connection-field", [
                  @html.label(
                    for_="workspace-subject",
                    app_copy(
                      locale, "Opaque subject reference (loopback acceptance)", "不透明主体引用（回环验收）",
                    ),
                  ),
                  @html.input(
                    id="workspace-subject",
                    value=model.subject_ref,
                    placeholder="subject-opaque",
                    auto_complete="off",
                    attrs=@html.Attrs::build().disabled(
                      model.connecting || model.workbench.loading,
                    ),
                    on_input=emit.map(value => SubjectChanged(value)),
                  ),
                ]),
              ]),
              @html.p(
                class="connection-security",
                app_copy(
                  locale, "The token stays in memory for this tab.", "令牌仅保留在当前标签页的内存中。",
                ),
              ),
            ]),
            if model.connecting {
              @html.p(
                class="connection-loading",
                attrs=@html.Attrs::build()
                  .role("status")
                  .aria_live("polite")
                  .aria_busy("true"),
                app_copy(
                  locale, "Loading workspace authorization…", "正在加载工作区访问权限…",
                ),
              )
            } else {
              @html.nothing
            },
          ]),
        ],
      )
    },
    @workbench_ui.interactive_view(
      model.workbench,
      emit.map(message => Workbench(message)),
    ),
  ])
}

///|
fn main {
  let local_preferences = load_local_preferences()
  let locale = @i18n.parse_locale(local_preferences.locale)
  let now = current_unix_ms()
  sync_document_locale(locale)
  let company : CompanyConnection? = browser_company_organization().map(organization_id => {
    organization_id,
    keys: [],
    selected_key_id: "",
    require_key_selection: false,
  })
  let initial : AppModel = {
    endpoint: configured_endpoint(),
    scoped_token: "",
    subject_ref: "",
    company,
    demo_mode: false,
    connecting: false,
    clock_generation: 0L,
    workbench: {
      ..@workbench_ui.default_state(now).update(LocaleChanged(locale)),
      model_selector: local_preferences.default_model_alias,
      restricted_models: company is Some(_),
    },
  }
  @rabbita.new(fn() {
    let (model, emit) = @rabbita.create_state_with_init(
      init=fn(emit) {
        if company is Some(_) {
          update(initial, Connect, emit)
        } else {
          (initial, @rabbita.none)
        }
      },
      update~,
    )
    model.map(model => app_view(model, emit))
  }).mount("app")
}
