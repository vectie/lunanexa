///|
#derive(Eq, FromJson)
pub(all) struct DeliveryView {
  operation_id : String
  project_id : String
  kind : String
  template_id : String
  template_version : String
  node_count : Int32
  stage : String
  generation : Int64
  cache_hit : Bool
  transferred_bytes : Int64
  total_bytes : Int64?
  failure_code : String?
  expires_at_ms : Int64
  can_manage : Bool
}

///|
#derive(Eq)
pub(all) struct CompanyRestore {
  target : String
  revision : String
}

///|
#derive(Eq)
pub(all) struct ExternalModelServiceView {
  service_id : String
  model_alias : String
  state : String
  can_stop : Bool
  ready : Bool
  context_window_tokens : Int32?
  connection : ClientLimits?
  can_switch : Bool
  restore : CompanyRestore?
  transition : @deployment.ServiceTransition?
}

///|
/// Accept both nullable JSON metadata and the native controller's optional
/// value encoding. Older controllers omit the field entirely.
pub impl @json.FromJson for ExternalModelServiceView with fn from_json(
  value,
  path,
) {
  guard value
    is {
      "model_alias": model_alias,
      "state": state,
      "can_stop": can_stop,
      "ready": ready,
      ..
    } else {
    raise JsonDecodeError((path, "expected external model service"))
  }
  let context_window_tokens : Int32? = match value {
    { "context_window_tokens": Array([limit]), .. }
    | { "context_window_tokens": Number(_, ..) as limit, .. } =>
      Some(@json.from_json(limit, path=path.add_key("context_window_tokens")))
    { "context_window_tokens": Array([]) | Null, .. } => None
    { "context_window_tokens": _, .. } =>
      raise JsonDecodeError(
        (path.add_key("context_window_tokens"), "expected context token limit"),
      )
    _ => None
  }
  {
    service_id: match value {
      { "service_id": String(id), .. } => id
      _ => ""
    },
    model_alias: @json.from_json(model_alias, path=path.add_key("model_alias")),
    state: @json.from_json(state, path=path.add_key("state")),
    can_stop: @json.from_json(can_stop, path=path.add_key("can_stop")),
    ready: @json.from_json(ready, path=path.add_key("ready")),
    context_window_tokens,
    connection: match value {
      { "connection": Object(_) as profile, .. } =>
        Some(@json.from_json(profile, path=path.add_key("connection")))
      _ => None
    },
    can_switch: value is { "can_switch": true, .. },
    restore: match value {
      {
        "restore_model_alias": String(target),
        "restore_revision": String(revision),
        ..
      } if revision != "" => Some({ target, revision, })
      _ => None
    },
    transition: match value {
      { "transition": Null, .. } => None
      { "transition": transition, .. } =>
        Some(@json.from_json(transition, path=path.add_key("transition")))
      _ => None
    },
  }
}

///|
fn public_maas_base_url() -> String {
  let origin = browser_public_origin()
  "\{origin}/user/v1"
}

///|
fn model_context_label(tokens : Int32?) -> String {
  match tokens {
    Some(value) if value % 1024 == 0 => "\{value / 1024}K"
    Some(value) => value.to_string()
    None => "—"
  }
}

///|
extern "js" fn browser_public_origin() -> String =
  #| () => globalThis.location?.origin || ""

///|
#derive(Eq, FromJson)
pub(all) struct DeliveryReservationOption {
  reservation_id : String
  label : String
  node_count : Int32
  expires_at_ms : Int64
}

///|
#derive(Eq, FromJson)
pub(all) struct SharedTrialSlotOption {
  node_id : String
  node_label : String
  model_alias : String
  model_name : String
  kind : String
  node_online : Bool
  service_responding : Bool
  public_url : String
  shared : Bool
  request_limit : String
  connection : ClientLimits?
}

///|
pub extend SharedTrialSlotOption with Eq::{equal, not_equal}

///|
pub extend SharedTrialSlotOption with FromJson::{from_json}

///|
#derive(Eq, FromJson)
pub(all) struct DeliveryTemplateOption {
  template_id : String
  template_version : String
  kind : String
  label : String
  model_selector : String
  client_id : String?
}

///|
#derive(Eq)
pub(all) struct DeliveryOptions {
  reservations : Array[DeliveryReservationOption]
  templates : Array[DeliveryTemplateOption]
  shared_trials : Array[SharedTrialSlotOption]
}

///|
/// Keep the customer bundle compatible with a controller that has not yet
/// published shared trial slots during a rolling deployment.
pub impl @json.FromJson for DeliveryOptions with fn from_json(value, path) {
  guard value is { "reservations": reservations, "templates": templates, .. } else {
    raise JsonDecodeError((path, "expected delivery options"))
  }
  let shared_trials : Array[SharedTrialSlotOption] = match value {
    { "shared_trials": slots, .. } =>
      @json.from_json(slots, path=path.add_key("shared_trials"))
    _ => []
  }
  {
    reservations: @json.from_json(
      reservations,
      path=path.add_key("reservations"),
    ),
    templates: @json.from_json(templates, path=path.add_key("templates")),
    shared_trials,
  }
}

///|
#derive(Eq, FromJson)
pub(all) struct CompanyWorkspaceStatus {
  status : String
  expires_unix_ms : Int64?
}

///|
pub extend CompanyWorkspaceStatus with Eq::{equal, not_equal}

///|
pub extend CompanyWorkspaceStatus with FromJson::{from_json}

///|
/// Returned once by the delivery-bound access endpoint. Never persisted in
/// browser storage or included in progress polling responses.
#derive(Eq, FromJson)
pub(all) struct DeliveryApiAccess {
  delivery_id : String
  key_id : String
  api_secret : String
  model : String
  base_url : String
  expires_unix_ms : Int64
  maximum_requests : Int64
  one_time : Bool
}

///|
#derive(Eq)
pub(all) struct DeliveryPanel {
  operations : Array[DeliveryView]
  operations_stale : Bool
  external_model : ExternalModelServiceView?
  shared_models : Array[ExternalModelServiceView]
  options : DeliveryOptions
  company_workspace : CompanyWorkspaceStatus?
  reservation_id : String
  template_choice : String
  template_selections : Map[String, String]
  idempotency_key : String
  loading : Bool
  loaded : Bool
  error : String?
  stop_confirmation : String?
  external_stop_confirmation : Bool
  external_start_confirmation : Bool
  poll_generation : Int64
  api_access : DeliveryApiAccess?
}

///|
#derive(Eq)
pub(all) enum DeliveryMessage {
  Refresh
  ActivateCompanyWorkspace
  SelectReservation(String)
  SelectTemplate(String)
  SelectSharedModel(String)
  Start
  Retry(String)
  RequestStop(String)
  CancelStop
  ConfirmStop(String)
  RequestStopExternal
  ConfirmStopExternal
  RequestStartExternal
  ConfirmStartExternal
  OpenWorkspace(String)
  IssueApiAccess(String)
  DismissApiAccess
}

///|
pub fn default_delivery_panel() -> DeliveryPanel {
  {
    operations: [],
    operations_stale: false,
    external_model: None,
    shared_models: [],
    options: { reservations: [], templates: [], shared_trials: [], },
    company_workspace: None,
    reservation_id: "",
    template_choice: "",
    template_selections: {},
    idempotency_key: "",
    loading: false,
    loaded: false,
    error: None,
    stop_confirmation: None,
    external_stop_confirmation: false,
    external_start_confirmation: false,
    poll_generation: 0L,
    api_access: None,
  }
}

///|
pub fn delivery_template_choice(option : DeliveryTemplateOption) -> String {
  "\{option.kind}:\{option.template_id}:\{option.template_version}"
}

///|
pub fn selected_delivery_template(
  panel : DeliveryPanel,
) -> DeliveryTemplateOption? {
  panel.options.templates
  .iter()
  .find_first(option => {
    delivery_template_choice(option) == panel.template_choice
  })
}

///|
pub fn delivery_start_available(panel : DeliveryPanel) -> Bool {
  !panel.loading &&
  !panel.operations_stale &&
  selected_delivery_template(panel) is Some(_) &&
  panel.options.reservations.any(option => {
    option.reservation_id == panel.reservation_id
  })
}

///|
pub fn DeliveryView::can_stop(self : DeliveryView) -> Bool {
  self.can_manage &&
  self.stage != "Stopped" &&
  self.stage != "Stopping" &&
  self.stage != "Expired" &&
  self.stage != "Revoked"
}

///|
/// Resolve only a published interactive delivery, including model-free GPU
/// containers. The catalog owns the client mapping; the UI never guesses it.
pub fn delivery_launch_template(
  panel : DeliveryPanel,
  operation_id : String,
) -> DeliveryTemplateOption? {
  guard panel.operations
    .iter()
    .find_first(operation => {
      operation.operation_id == operation_id &&
      (
        operation.kind == "Workspace" ||
        operation.kind == "GpuContainer" ||
        operation.kind == "ModelApi"
      ) &&
      (operation.stage == "StartingWorkspace" || operation.stage == "Ready")
    })
    is Some(operation) else {
    return None
  }
  panel.options.templates
  .iter()
  .find_first(template => {
    template.template_id == operation.template_id &&
    template.template_version == operation.template_version &&
    template.kind == operation.kind &&
    template.client_id.map_or(false, value => value != "") &&
    (template.kind == "GpuContainer" || template.model_selector != "")
  })
}

///|
pub fn DeliveryPanel::update(
  self : DeliveryPanel,
  message : DeliveryMessage,
) -> DeliveryPanel {
  if self.loading {
    return self
  }
  match message {
    RequestStop(id) | ConfirmStop(id) | Retry(id) | IssueApiAccess(id) if self.operations_stale ||
      !self.operations.any(operation => {
        operation.operation_id == id &&
        (match message {
          RequestStop(_) => operation.can_stop()
          ConfirmStop(_) =>
            operation.can_stop() && self.stop_confirmation == Some(id)
          Retry(_) => operation.can_manage && operation.stage == "Failed"
          _ =>
            operation.kind == "ModelApi" &&
            operation.stage == "Ready" &&
            self.api_access is None
        })
      }) => self
    SelectSharedModel(id) => {
      guard self.shared_models.iter().find_first(s => s.service_id == id)
        is Some(service) else {
        return self
      }
      {
        ..self,
        external_model: Some(service),
        external_stop_confirmation: false,
        external_start_confirmation: false,
        poll_generation: self.poll_generation + 1L,
        error: None,
      }
    }
    SelectReservation(value) =>
      {
        ..self,
        reservation_id: value,
        idempotency_key: "",
        error: None,
        api_access: None,
      }
    SelectTemplate(value) => {
      let selections = self.template_selections.copy()
      if self.options.templates
        .iter()
        .find_first(option => delivery_template_choice(option) == value)
        is Some(option) {
        selections[option.kind] = value
      }
      {
        ..self,
        template_choice: value,
        template_selections: selections,
        idempotency_key: "",
        error: None,
        api_access: None,
      }
    }
    RequestStop(id) => { ..self, stop_confirmation: Some(id), }
    RequestStopExternal => { ..self, external_stop_confirmation: true, }
    RequestStartExternal => { ..self, external_start_confirmation: true, }
    CancelStop =>
      {
        ..self,
        stop_confirmation: None,
        external_stop_confirmation: false,
        external_start_confirmation: false,
      }
    ConfirmStop(_) | ConfirmStopExternal | ConfirmStartExternal =>
      {
        ..self,
        loading: true,
        error: None,
        stop_confirmation: None,
        external_stop_confirmation: false,
        external_start_confirmation: false,
        poll_generation: self.poll_generation + 1L,
      }
    Refresh | ActivateCompanyWorkspace | Retry(_) =>
      {
        ..self,
        loading: true,
        error: None,
        poll_generation: self.poll_generation + 1L,
      }
    OpenWorkspace(id) =>
      if !self.operations_stale && delivery_launch_template(self, id) is Some(_) {
        {
          ..self,
          loading: true,
          error: None,
          poll_generation: self.poll_generation + 1L,
        }
      } else {
        self
      }
    IssueApiAccess(_) =>
      {
        ..self,
        loading: true,
        error: None,
        api_access: None,
        poll_generation: self.poll_generation + 1L,
      }
    DismissApiAccess => { ..self, api_access: None, }
    Start =>
      if delivery_start_available(self) {
        {
          ..self,
          loading: true,
          error: None,
          poll_generation: self.poll_generation + 1L,
        }
      } else {
        self
      }
  }
}

///|
fn delivery_stage_label(stage : String, locale : @i18n.Locale) -> String {
  match stage {
    "Reserving" => copy(locale, "Reserving resources", "资源预留中")
    "PreparingModel" => copy(locale, "Preparing model", "模型准备中")
    "LoadingModel" => copy(locale, "Loading model", "模型加载中")
    "StartingWorkspace" =>
      copy(locale, "Starting workspace", "工作区启动中")
    "Ready" => copy(locale, "Ready to use", "可使用")
    "Failed" => copy(locale, "Failed", "启动失败")
    "Stopping" => copy(locale, "Stopping workloads", "工作负载停止中")
    "Stopped" => copy(locale, "Stopped", "已停止")
    "Expired" => copy(locale, "Expired", "已到期")
    "Revoked" => copy(locale, "Revoked", "已撤销")
    _ => copy(locale, "Refreshing service status", "等待服务状态更新")
  }
}

///|
fn delivery_stage_guidance(
  operation : DeliveryView,
  locale : @i18n.Locale,
) -> String {
  match operation.stage {
    "Reserving" =>
      copy(
        locale, "Checking your authorized whole-node allocation. No service is ready yet.",
        "正在检查已授权的整机资源；服务尚未就绪。",
      )
    "PreparingModel" =>
      if operation.cache_hit {
        copy(
          locale, "Verified local model cache is being reused.", "正在复用已验证的本地模型缓存。",
        )
      } else {
        copy(
          locale, "Model files are being prepared. Transfer progress appears below when measured.",
          "正在准备模型文件；有实测数据时将在下方显示传输进度。",
        )
      }
    "LoadingModel" =>
      copy(
        locale, "The model is loading; readiness still needs a runtime check.", "模型正在加载；仍需通过运行时就绪检查。",
      )
    "StartingWorkspace" =>
      copy(
        locale, "The application is starting; wait for a usable workspace or API response.",
        "应用正在启动；请等待工作区或 API 真正可用。",
      )
    "Ready" =>
      copy(
        locale, "The required service checks passed. Use a permitted client entry point when available.",
        "所需服务检查已通过。可通过已授权的客户端入口使用服务。",
      )
    "Failed" => delivery_failure_guidance(operation, locale)
    "Stopping" =>
      copy(
        locale, "Access is closing while workloads stop. Saved files follow the published retention policy.",
        "访问正在关闭，工作负载正在停止；已保存文件按公布的保留策略处理。",
      )
    _ => ""
  }
}

///|
fn delivery_kind_label(kind : String, locale : @i18n.Locale) -> String {
  match kind {
    "Workspace" => copy(locale, "Workspace", "工作区")
    "ModelApi" => copy(locale, "Model API", "模型 API")
    "GpuContainer" => copy(locale, "GPU container", "GPU 容器")
    _ => kind
  }
}

///|
fn delivery_overview_destination(kind : String) -> EnterpriseRoute {
  match kind {
    "GpuContainer" => MachineAccess
    "Workspace" => DesktopIde
    _ => Models
  }
}

///|
fn DeliveryPanel::at_time(self : DeliveryPanel, now : Int64) -> DeliveryPanel {
  let operations = self.operations.map(op => {
    if op.expires_at_ms <= now &&
      !(op.stage is ("Stopped" | "Revoked" | "Expired")) {
      { ..op, stage: "Expired", can_manage: false, }
    } else {
      op
    }
  })
  let stop_confirmation = match self.stop_confirmation {
    Some(id) if !self.operations_stale &&
      operations.any(op => op.operation_id == id && op.can_stop()) => Some(id)
    _ => None
  }
  { ..self, operations, stop_confirmation, }
}

///|
fn DeliveryView::in_progress(self : DeliveryView) -> Bool {
  self.stage
  is ("Reserving"
  | "PreparingModel"
  | "LoadingModel"
  | "StartingWorkspace"
  | "Stopping")
}

///|
/// The overview intentionally projects only organization-scoped operation
/// evidence. Node identities and operator-only capacity are not exposed here.
fn delivery_overview(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let locale = state.locale
  let panel = state.deliveries.at_time(state.machine_access.now_unix_ms)
  let panel = if panel.operations_stale {
    { ..panel, operations: [], }
  } else {
    panel
  }
  let ready = panel.operations.count_if(op => op.stage == "Ready")
  let preparing = panel.operations.count_if(op => op.in_progress())
  let failed = panel.operations.count_if(op => op.stage == "Failed")
  let current = panel.operations
    .iter()
    .find_first(op => {
      if failed > 0 {
        op.stage == "Failed"
      } else if preparing > 0 {
        op.in_progress()
      } else {
        op.stage == "Ready"
      }
    })
  @html.section(
    class="service-status-overview",
    attrs=@html.Attrs::build().aria_labelledby("service-status-title"),
    [
      @html.div(class="section-heading", [
        @html.div([
          @html.h2(
            id="service-status-title",
            copy(locale, "Service status", "服务状态"),
          ),
        ]),
        @html.button(
          type_="button",
          class="quiet-button",
          on_click=command(emit, Navigate(Models)),
          copy(locale, "View services", "查看服务"),
        ),
      ]),
      if !panel.loaded && panel.error is Some(_) {
        @html.p(
          attrs=@html.Attrs::build().role("alert"),
          copy(
            locale, "Service status is unavailable. Open Services to retry.", "服务状态暂不可用。打开服务页面可重试。",
          ),
        )
      } else if !panel.loaded {
        @html.p(
          attrs=@html.Attrs::build().role("status"),
          copy(
            locale, "Checking service status…", "正在查询服务状态…",
          ),
        )
      } else if panel.operations_stale &&
        panel.operations.is_empty() &&
        panel.external_model is None {
        @html.nothing
      } else if panel.operations.is_empty() && panel.external_model is None {
        @html.p(
          copy(
            locale, "No dedicated service has been started for this organization.",
            "此组织尚未启动专属服务。",
          ),
        )
      } else {
        @html.div(class="service-status-content", [
          match panel.external_model {
            Some(service) =>
              @html.div(class="service-status-current", [
                @html.strong(service.model_alias),
                @html.span(
                  attrs=@html.Attrs::build().role("status"),
                  if service.transition is Some(_) {
                    model_service_status_label(
                      service,
                      model_service_browser_time(),
                      locale,
                    )
                  } else if service.ready {
                    copy(locale, "API ready", "API 已就绪")
                  } else {
                    match service.state {
                      "Stopped" => copy(locale, "Stopped", "已停止")
                      "Running" =>
                        copy(
                          locale, "Inference not ready", "推理尚未就绪",
                        )
                      "Partial" =>
                        copy(locale, "Service not ready", "服务尚未就绪")
                      _ =>
                        copy(locale, "Status unavailable", "状态暂不可用")
                    }
                  },
                ),
                @html.button(
                  type_="button",
                  class="primary-button",
                  on_click=command(emit, Navigate(Models)),
                  if service.ready {
                    copy(locale, "Open model API", "打开模型 API")
                  } else {
                    copy(locale, "View service", "查看服务状态")
                  },
                ),
              ])
            None => @html.nothing
          },
          @html.dl(class="service-status-counts", [
            @html.div([
              @html.dt(copy(locale, "Ready", "可使用")),
              @html.dd(
                (ready +
                (if panel.external_model.map_or(false, service => service.ready) {
                  1
                } else {
                  0
                })).to_string(),
              ),
            ]),
            @html.div([
              @html.dt(copy(locale, "In progress", "进行中")),
              @html.dd(preparing.to_string()),
            ]),
            @html.div([
              @html.dt(copy(locale, "Needs action", "需要处理")),
              @html.dd(failed.to_string()),
            ]),
          ]),
          match current {
            Some(operation) =>
              @html.div(class="service-status-current", [
                @html.strong(
                  "\{delivery_kind_label(operation.kind, locale)} · \{operation.template_id}",
                ),
                @html.span(
                  attrs=@html.Attrs::build().role("status").aria_live("polite"),
                  delivery_stage_label(operation.stage, locale),
                ),
                @html.p(
                  if operation.stage == "Failed" {
                    copy(
                      locale, "The service did not become ready. Open its details for the failure code and retry action.",
                      "服务尚未就绪。打开详情可查看失败原因代码和重试操作。",
                    )
                  } else if operation.stage == "Ready" {
                    copy(
                      locale, "This service is ready for the permitted client action.",
                      "此服务已就绪，可执行获授权的客户端操作。",
                    )
                  } else {
                    copy(
                      locale, "The controller is still reconciling this service. You can leave this page and return later.",
                      "控制器仍在协调此服务；您可以离开页面，稍后返回。",
                    )
                  },
                ),
                @html.button(
                  type_="button",
                  class="quiet-button",
                  on_click=command(
                    emit,
                    Navigate(delivery_overview_destination(operation.kind)),
                  ),
                  copy(locale, "Open service details", "打开服务详情"),
                ),
              ])
            None if panel.external_model is Some(_) => @html.nothing
            None =>
              @html.p(
                copy(
                  locale, "No active service requires attention.", "当前没有需要处理的活动服务。",
                ),
              )
          },
        ])
      },
      if panel.operations_stale || (panel.loaded && panel.error is Some(_)) {
        @html.p(
          attrs=@html.Attrs::build().role("alert"),
          copy(
            locale, "The last refresh failed; shown status may be out of date.",
            "最近一次刷新失败，显示的状态可能已过期。",
          ),
        )
      } else {
        @html.nothing
      },
    ],
  )
}

///|
fn delivery_panel_view(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
  kind : String,
) -> @rabbita.Html {
  let panel = state.deliveries.at_time(state.machine_access.now_unix_ms)
  let locale = state.locale
  let templates = panel.options.templates.filter(option => option.kind == kind)
  let operations = panel.operations.filter(operation => operation.kind == kind)
  let now = model_service_browser_time()
  let selected_kind = selected_delivery_template(panel).map_or(false, option => {
    option.kind == kind
  })
  let setup = if panel.company_workspace.map_or(false, workspace => {
      workspace.status == "NeedsActivation"
    }) {
    @html.nothing
  } else if panel.error is Some(_) && panel.options.reservations.is_empty() {
    @html.nothing
  } else if panel.loaded && panel.options.reservations.is_empty() {
    @html.div(class="empty", [
      @html.p(
        copy(
          locale, "No active exclusive resource authorization. Ask your administrator to authorize resources, or complete your machine order.",
          "暂无有效的独占资源授权。请管理员授权资源，或完成机器订单。",
        ),
      ),
      @html.button(
        type_="button",
        class="quiet-button",
        on_click=command(emit, Navigate(OfflineCommerce)),
        copy(locale, "Rent machines", "租用机器"),
      ),
    ])
  } else if panel.loaded && templates.is_empty() {
    @html.p(
      class="empty",
      copy(
        locale, "No published delivery template is available yet.", "尚无已发布的交付模板。",
      ),
    )
  } else if panel.loaded {
    @html.div(class="account-form", [
      @html.div(class="field", [
        @html.label(
          for_="delivery-template",
          copy(locale, "Service template", "服务模板"),
        ),
        @html.select(
          id="delivery-template",
          disabled=panel.loading,
          on_change=text_command(emit, value => Delivery(SelectTemplate(value))),
          [
            @html.option(
              value="",
              selected=panel.template_choice == "",
              copy(locale, "Choose a template", "选择模板"),
            ),
            ..if panel.template_choice != "" &&
              !templates.any(option => {
                delivery_template_choice(option) == panel.template_choice
              }) {
              [
                @html.option(
                  value=panel.template_choice,
                  selected=true,
                  disabled=true,
                  copy(
                    locale, "Selected template unavailable — choose again", "原选模板不可用，请重新选择",
                  ),
                ),
              ]
            } else {
              []
            },
            ..templates.map(option => {
              @html.option(
                value=delivery_template_choice(option),
                selected=panel.template_choice ==
                  delivery_template_choice(option),
                "\{delivery_kind_label(option.kind, locale)} · \{option.label} · \{option.template_version}",
              )
            }),
          ],
        ),
      ]),
      {
        let resource_picker = @html.div(class="field", [
          @html.label(
            for_="delivery-reservation",
            copy(locale, "Authorized resources", "已授权资源"),
          ),
          @html.select(
            id="delivery-reservation",
            disabled=panel.loading,
            on_change=text_command(emit, value => {
              Delivery(SelectReservation(value))
            }),
            [
              @html.option(
                value="",
                selected=panel.reservation_id == "",
                copy(locale, "Choose resources", "选择资源"),
              ),
              ..if panel.reservation_id != "" &&
                !panel.options.reservations.any(option => {
                  option.reservation_id == panel.reservation_id
                }) {
                [
                  @html.option(
                    value=panel.reservation_id,
                    selected=true,
                    disabled=true,
                    copy(
                      locale, "Selected resources unavailable — choose again",
                      "原选资源不可用，请重新选择",
                    ),
                  ),
                ]
              } else {
                []
              },
              ..panel.options.reservations.map(option => {
                @html.option(
                  value=option.reservation_id,
                  selected=panel.reservation_id == option.reservation_id,
                  "\{option.label} · \{option.node_count} " +
                  copy(locale, "nodes", "台") +
                  " · " +
                  @contractdoc.format_unix_ms_beijing(option.expires_at_ms),
                )
              }),
            ],
          ),
        ])
        if panel.options.reservations is [reservation] &&
          panel.reservation_id == reservation.reservation_id {
          @controls.advanced(
            copy(
              locale, "Advanced: resource selection", "高级：资源选择",
            ),
            [resource_picker],
          )
        } else {
          resource_picker
        }
      },
      @html.button(
        type_="button",
        class="primary-button",
        disabled=!selected_kind || !delivery_start_available(panel),
        on_click=command(emit, Delivery(Start)),
        copy(locale, "Start service", "启动服务"),
      ),
    ])
  } else {
    @html.p(
      class="empty",
      copy(
        locale, "Refresh to load your authorized services.", "刷新以加载已授权服务。",
      ),
    )
  }
  @html.section(class="workflow-panel", [
    @html.style_tag(
      ".delivery-new-service{margin-top:1rem}.delivery-new-service>summary,.record-main details>summary{min-height:44px;padding:.7rem 0;cursor:pointer}.delivery-new-service>summary:focus-visible,.record-main details>summary:focus-visible{outline:2px solid var(--mint);outline-offset:2px}",
    ),
    @html.div(class="section-heading", [
      @html.h2(
        match kind {
          "GpuContainer" =>
            copy(locale, "GPU container deliveries", "GPU 容器交付")
          "Workspace" =>
            copy(
              locale, "Dedicated application workspaces", "专属应用工作区",
            )
          _ => copy(locale, "Dedicated model APIs", "专属模型 API")
        },
      ),
      @controls.icon_button(
        Refresh,
        copy(locale, "Refresh status", "刷新状态"),
        command(emit, Delivery(Refresh)),
        busy=panel.loading,
      ),
    ]),
    match panel.company_workspace {
      Some(workspace) if workspace.status == "NeedsActivation" =>
        @html.section(class="record-card", [
          @html.h3(
            copy(locale, "Activate my workspace", "开通我的个人工作区"),
          ),
          @html.p(
            copy(
              locale, "Activate your personal workspace to use your company's machines.",
              "开通个人工作区后即可使用企业机器。",
            ),
          ),
          @html.button(
            type_="button",
            class="primary-button",
            disabled=panel.loading,
            on_click=command(emit, Delivery(ActivateCompanyWorkspace)),
            copy(locale, "Activate my access", "开通我的权限"),
          ),
        ])
      Some(workspace) if workspace.status == "Ready" =>
        @html.p(
          attrs=@html.Attrs::build().role("status"),
          copy(
            locale, "My workspace is active until ", "我的工作区权限有效至 ",
          ) +
          workspace.expires_unix_ms.map_or("—", value => {
            @contractdoc.format_unix_ms_beijing(value)
          }),
        )
      Some(workspace) if workspace.status == "NoCompanyMachines" =>
        @html.p(
          copy(
            locale, "No approved undertaking machines have been assigned to this organization yet.",
            "此企业尚无已审核并下发的承诺函机器。",
          ),
        )
      _ => @html.nothing
    },
    if panel.loading {
      @html.p(
        attrs=@html.Attrs::build().role("status").aria_live("polite"),
        copy(locale, "Updating…", "正在更新…"),
      )
    } else {
      @html.nothing
    },
    match panel.error {
      Some(error) => @html.p(attrs=@html.Attrs::build().role("alert"), error)
      None => @html.nothing
    },
    if panel.operations_stale && panel.error is None {
      @html.p(
        attrs=@html.Attrs::build().role("alert"),
        copy(
          locale, "Delivery status is unavailable. Refresh before continuing.", "交付状态暂不可用，请刷新后继续。",
        ),
      )
    } else {
      @html.nothing
    },
    match panel.api_access {
      Some(access) =>
        @html.section(class="api-key-panel", [
          @html.h3(
            copy(
              locale, "Delivery API access — shown once", "交付 API 凭据 · 仅显示一次",
            ),
          ),
          @html.p(
            copy(
              locale, "This key is bound to this exclusive model delivery. Save it now; closing this panel clears the displayed secret.",
              "此密钥仅绑定本次独占模型交付。请立即保存；关闭后将清除页面中的密钥。",
            ),
          ),
          @html.p(
            copy(locale, "API base URL: ", "API 地址：") + access.base_url,
          ),
          @html.p(copy(locale, "Model: ", "模型：") + access.model),
          @html.p(
            copy(locale, "Expires: ", "到期时间：") +
            @contractdoc.format_unix_ms_beijing(access.expires_unix_ms),
          ),
          @html.p(
            "\{access.maximum_requests} " +
            copy(locale, "maximum requests", "次请求上限"),
          ),
          @html.pre(class="one-time-secret", access.api_secret),
          @html.div(class="api-key-actions", [
            @html.button(
              type_="button",
              class="quiet-button",
              on_click=command(emit, CopyDetail(access.api_secret)),
              copy(locale, "Copy API key", "复制 API 密钥"),
            ),
            @html.button(
              type_="button",
              class="quiet-button",
              on_click=command(emit, CopyDetail(access.base_url)),
              copy(locale, "Copy API address", "复制 API 地址"),
            ),
            @html.button(
              type_="button",
              class="primary-button",
              on_click=command(emit, Delivery(DismissApiAccess)),
              copy(locale, "Saved — close", "已保存，关闭"),
            ),
          ]),
        ])
      None => @html.nothing
    },
    if kind == "ModelApi" && panel.shared_models.length() > 1 {
      @html.label([
        @html.span(copy(locale, "Model service", "模型服务")),
        @html.select(
          attrs=@html.Attrs::build().aria_label(
            copy(locale, "Model service", "模型服务"),
          ),
          disabled=panel.loading,
          on_change=text_command(emit, id => Delivery(SelectSharedModel(id))),
          [
            ..panel.shared_models.map(s => {
              @html.option(
                value=s.service_id,
                selected=panel.external_model.map_or(false, selected => {
                  selected.service_id == s.service_id
                }),
                s.model_alias,
              )
            }),
          ],
        ),
      ])
    } else {
      @html.nothing
    },
    if kind == "ModelApi" {
      match panel.external_model {
        Some(service) =>
          @html.article(class="record-card model-api-card", [
            @html.div(class="record-main", [
              @html.h3(
                copy(
                  locale, "Public API (OpenAI compatible)", "公网 API（OpenAI 兼容）",
                ),
              ),
              @html.p(
                attrs=@html.Attrs::build().role("status").aria_live("polite"),
                model_service_status_label(service, now, locale),
              ),
              if model_service_needs_attention(service, now) {
                @html.p(
                  class="notice is-warning",
                  copy(
                    locale, "If this persists, send the service reference to the platform operator.",
                    "若持续异常，请复制服务信息并发给平台管理员。",
                  ),
                )
              } else {
                @html.nothing
              },
              @html.div(class="connection-value", [
                @html.p(
                  class="mono",
                  style=["overflow-wrap:anywhere"],
                  public_maas_base_url(),
                ),
                @controls.icon_button(
                  Copy,
                  copy(locale, "Copy API endpoint", "复制 API 接口地址"),
                  command(emit, CopyDetail(public_maas_base_url())),
                ),
              ]),
              @html.div(class="connection-value", [
                @html.p(
                  class="mono",
                  copy(locale, "Model: ", "模型名：") +
                  service.model_alias +
                  " · " +
                  copy(locale, "Context: ", "上下文：") +
                  model_context_label(service.context_window_tokens),
                ),
                @controls.icon_button(
                  Copy,
                  copy(locale, "Copy model name", "复制模型名"),
                  command(emit, CopyDetail(service.model_alias)),
                ),
              ]),
              model_connection_guides(
                locale,
                service.model_alias,
                service.context_window_tokens,
                service.connection,
                emit,
              ),
            ]),
            @html.div(class="record-actions", [
              if model_service_needs_attention(service, now) {
                @html.button(
                  type_="button",
                  class="quiet-button",
                  on_click=command(
                    emit,
                    CopyDetail(
                      "Service: \{service.service_id}\nModel: \{service.model_alias}\nState: \{service.state}",
                    ),
                  ),
                  copy(locale, "Copy service reference", "复制服务信息"),
                )
              } else {
                @html.nothing
              },
              company_connection_actions(
                state,
                service.model_alias,
                service.ready,
                emit,
              ),
              if state.can_change_model(service.service_id) &&
                state.company_rollout is None {
                @html.button(
                  type_="button",
                  class="quiet-button",
                  on_click=command(
                    emit,
                    CompanyRollout(Open(service.service_id)),
                  ),
                  disabled=panel.loading ||
                    service.transition.map_or(false, t => t.is_active(now)),
                  copy(locale, "Change model", "更换模型"),
                )
              } else {
                @html.nothing
              },
              if service.can_stop_runtime(now) {
                @html.button(
                  type_="button",
                  class="quiet-button",
                  disabled=panel.loading,
                  on_click=command(emit, Delivery(RequestStopExternal)),
                  copy(locale, "Stop service", "停止服务"),
                )
              } else {
                @html.nothing
              },
              if service.can_start_runtime(now) {
                @html.button(
                  type_="button",
                  class="primary-button",
                  disabled=panel.loading,
                  on_click=command(emit, Delivery(RequestStartExternal)),
                  match service.restore.map(r => r.target) {
                    Some(model) =>
                      copy(
                        locale,
                        "Restore original model · \{model}",
                        "恢复原始模型 · \{model}",
                      )
                    None => copy(locale, "Start service", "启动服务")
                  },
                )
              } else {
                @html.nothing
              },
            ]),
          ])
        None => @html.nothing
      }
    } else {
      @html.nothing
    },
    @html.div(
      class="record-list",
      operations.map(operation => {
        @html.article(class="record-card", [
          @html.div(class="record-main", [
            @html.h3(
              panel.options.templates
              .iter()
              .find_first(option => {
                option.kind == operation.kind &&
                option.template_id == operation.template_id &&
                option.template_version == operation.template_version
              })
              .map_or(operation.template_id, option => option.label),
            ),
            @html.p(
              attrs=@html.Attrs::build().role("status").aria_live("polite"),
              if operation.kind == "GpuContainer" &&
                operation.stage == "StartingWorkspace" {
                copy(locale, "Starting GPU container", "GPU 容器启动中")
              } else {
                delivery_stage_label(operation.stage, locale)
              },
            ),
            if operation.stage == "Failed" {
              @html.p(
                class="delivery-next-step",
                delivery_stage_guidance(operation, locale),
              )
            } else {
              @html.nothing
            },
            @html.p(
              if operation.kind == "ModelApi" {
                copy(
                  locale,
                  "Shared model service · \{operation.node_count} reserved nodes",
                  "企业共享模型服务 · 占用 \{operation.node_count} 台预留节点",
                )
              } else {
                "\{operation.node_count} " +
                copy(locale, "exclusive nodes", "台独占节点")
              },
            ),
            @html.details([
              @html.summary(copy(locale, "Service details", "服务详情")),
              @html.p(
                copy(locale, "Project: ", "项目：") + operation.project_id,
              ),
              @html.p(
                copy(locale, "Operation: ", "交付记录：") +
                operation.operation_id,
              ),
              @html.p(
                "\{operation.template_id} · \{operation.template_version}",
              ),
            ]),
            @html.p(
              copy(locale, "Expires: ", "到期时间：") +
              @contractdoc.format_unix_ms_beijing(operation.expires_at_ms),
            ),
            if operation.cache_hit {
              @html.p(
                copy(
                  locale, "Using verified local model cache", "复用已验证本地模型缓存",
                ),
              )
            } else if operation.total_bytes is Some(total) && total > 0L {
              let percent = (operation.transferred_bytes * 100L / total)
                .clamp(min=0L, max=100L)
                .to_int()
              @html.div(class="delivery-transfer-progress", [
                @html.progress(value=percent, max=100, "\{percent}%"),
                @html.p(
                  "\{percent}% · \{operation.transferred_bytes / 1048576L} / \{total / 1048576L} MiB",
                ),
              ])
            } else if operation.transferred_bytes > 0L {
              @html.p(
                "\{operation.transferred_bytes / 1048576L} MiB " +
                copy(locale, "transferred", "已传输"),
              )
            } else {
              @html.nothing
            },
            match operation.failure_code {
              Some(code) =>
                @html.p(
                  copy(locale, "Failure code: ", "失败原因代码：") + code,
                )
              None => @html.nothing
            },
          ]),
          @html.div(class="record-actions", [
            if operation.kind == "ModelApi" && operation.stage == "Ready" {
              @html.button(
                type_="button",
                class="primary-button",
                disabled=panel.loading ||
                  panel.operations_stale ||
                  panel.api_access is Some(_),
                on_click=command(
                  emit,
                  Delivery(IssueApiAccess(operation.operation_id)),
                ),
                copy(
                  locale, "Create delivery API key", "创建交付 API 密钥",
                ),
              )
            } else {
              @html.nothing
            },
            if delivery_launch_template(panel, operation.operation_id)
              is Some(_) {
              @html.button(
                type_="button",
                class="primary-button",
                disabled=panel.loading || panel.operations_stale,
                on_click=command(
                  emit,
                  Delivery(OpenWorkspace(operation.operation_id)),
                ),
                if operation.kind == "ModelApi" {
                  copy(locale, "Connect my WebIDE", "连接到我的 WebIDE")
                } else if operation.kind == "GpuContainer" {
                  if operation.stage == "StartingWorkspace" {
                    copy(
                      locale, "Open and start terminal", "打开并启动终端",
                    )
                  } else {
                    copy(locale, "Open terminal", "打开终端")
                  }
                } else if operation.stage == "StartingWorkspace" {
                  copy(
                    locale, "Open and start workspace", "打开并启动工作区",
                  )
                } else {
                  copy(locale, "Open workspace", "打开工作区")
                },
              )
            } else {
              @html.nothing
            },
            delivery_failure_actions(panel, operation, locale, emit),
            if operation.can_stop() {
              @html.button(
                type_="button",
                class="quiet-button",
                disabled=panel.loading || panel.operations_stale,
                on_click=command(
                  emit,
                  Delivery(RequestStop(operation.operation_id)),
                ),
                copy(locale, "Stop service", "停止服务"),
              )
            } else {
              @html.nothing
            },
          ]),
        ])
      }),
    ),
    if (kind == "ModelApi" && panel.external_model is Some(_)) ||
      operations.any(operation => {
        operation.stage != "Stopped" &&
        operation.stage != "Expired" &&
        operation.stage != "Revoked"
      }) {
      @html.details(class="delivery-new-service", [
        @html.summary(
          copy(locale, "Start another service", "启动其他服务"),
        ),
        setup,
      ])
    } else {
      setup
    },
    match panel.stop_confirmation {
      Some(id) =>
        @html.div(class="request-boundary", [
          @html.p(
            copy(
              locale, "Stop this service? Running work will end; saved workspace files remain.",
              "停止此服务？运行中的任务将结束，已保存的工作区文件保留。",
            ),
          ),
          @html.button(
            type_="button",
            class="danger-button",
            disabled=panel.loading,
            on_click=command(emit, Delivery(ConfirmStop(id))),
            copy(locale, "Confirm stop", "确认停止"),
          ),
          @html.button(
            type_="button",
            class="quiet-button",
            disabled=panel.loading,
            on_click=command(emit, Delivery(CancelStop)),
            copy(locale, "Cancel", "取消"),
          ),
        ])
      None => @html.nothing
    },
    if panel.external_stop_confirmation {
      @html.div(class="request-boundary", [
        @html.p(
          copy(
            locale, "Stop this company model service? Inference will be interrupted. Model files and personal files are retained.",
            "确认停止此模型服务？所有成员的推理会中断，模型文件和个人文件保留。",
          ),
        ),
        @html.button(
          type_="button",
          class="danger-button",
          disabled=panel.loading,
          on_click=command(emit, Delivery(ConfirmStopExternal)),
          copy(locale, "Confirm stop", "确认停止"),
        ),
        @html.button(
          type_="button",
          class="quiet-button",
          disabled=panel.loading,
          on_click=command(emit, Delivery(CancelStop)),
          copy(locale, "Cancel", "取消"),
        ),
      ])
    } else {
      @html.nothing
    },
    if panel.external_start_confirmation {
      @html.div(class="request-boundary", [
        @html.p(
          match
            panel.external_model.bind(service => {
              service.restore.map(r => r.target)
            }) {
            Some(model) =>
              copy(
                locale,
                "Inference pauses while \{model} starts on the reserved machines.",
                "切换期间推理会暂停，随后在已预留机器上启动 \{model}。",
              )
            None =>
              copy(
                locale, "Start this model service on its allocated resources?", "确认使用已分配资源启动此模型服务？",
              )
          },
        ),
        @html.button(
          type_="button",
          class="primary-button",
          disabled=panel.loading,
          on_click=command(emit, Delivery(ConfirmStartExternal)),
          if panel.external_model.bind(service => {
              service.restore.map(r => r.target)
            })
            is Some(_) {
            copy(locale, "Confirm restore", "确认恢复")
          } else {
            copy(locale, "Confirm start", "确认启动")
          },
        ),
        @html.button(
          type_="button",
          class="quiet-button",
          disabled=panel.loading,
          on_click=command(emit, Delivery(CancelStop)),
          copy(locale, "Cancel", "取消"),
        ),
      ])
    } else {
      @html.nothing
    },
  ])
}

///|
pub extend DeliveryView with Eq::{equal, not_equal}

///|
pub extend DeliveryView with @json.FromJson::{from_json}

///|
pub extend ExternalModelServiceView with Eq::{equal, not_equal}

///|
pub extend ExternalModelServiceView with @json.FromJson::{from_json}

///|
pub extend DeliveryReservationOption with Eq::{equal, not_equal}

///|
pub extend DeliveryReservationOption with @json.FromJson::{from_json}

///|
pub extend DeliveryTemplateOption with Eq::{equal, not_equal}

///|
pub extend DeliveryTemplateOption with @json.FromJson::{from_json}

///|
pub extend DeliveryOptions with Eq::{equal, not_equal}

///|
pub extend DeliveryOptions with @json.FromJson::{from_json}

///|
pub extend DeliveryPanel with Eq::{equal, not_equal}

///|
pub extend DeliveryMessage with Eq::{equal, not_equal}

///|
pub extend DeliveryApiAccess with Eq::{equal, not_equal}

///|
pub extend DeliveryApiAccess with @json.FromJson::{from_json}
