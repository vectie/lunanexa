///|
#derive(Eq)
pub(all) enum QuickDeploymentCheck {
  QuickDeploymentIdle
  QuickDeploymentChecking(@deployment.ModelServiceIntent, String)
  QuickDeploymentUnconfirmed(@deployment.ModelServiceIntent)
  QuickDeploymentMissing(String)
  QuickDeploymentNameTaken(String)
  QuickDeploymentRejected(String, access_denied~ : Bool)
  QuickDeploymentWaiting(String, String)
  QuickDeploymentResolved
}

///|
pub fn QuickDeploymentCheck::locks_form(self : QuickDeploymentCheck) -> Bool {
  self
  is (QuickDeploymentChecking(_, _)
  | QuickDeploymentWaiting(_, _)
  | QuickDeploymentUnconfirmed(_))
}

///|
fn quick_deployment_record(
  state : ConsoleState,
) -> @deployment.DeploymentOperation? {
  let name = state.quick_deployment_id.trim().to_owned()
  state.service_deployments
  .iter()
  .fold(init=None, (latest, operation) => {
    if operation.deployment_id == name &&
      latest.map_or(true, previous => operation.generation > previous.generation) {
      Some(operation)
    } else {
      latest
    }
  })
}

///|
pub fn quick_deployment_can_submit(state : ConsoleState) -> Bool {
  let name = state.quick_deployment_id.trim()
  state.operator_authenticated &&
  !state.loading &&
  !state.quick_deployment_check.locks_form() &&
  (name != "" || state.quick_deployment_check is QuickDeploymentIdle) &&
  (name == "" || quick_service_name_valid(state.quick_deployment_id)) &&
  state.quick_machine_available() &&
  deployment_templates(state).any(template => {
    state.quick_template == "\{template.template_id}@\{template.version}"
  }) &&
  !(state.quick_deployment_check is QuickDeploymentNameTaken(taken) &&
  name == taken) &&
  quick_deployment_record(state) is None
}

///|
fn quick_deployment_blocker(
  locale : @i18n.Locale,
  code : @deployment.FindingCode,
) -> String {
  match code {
    InvalidIntent =>
      localized(
        locale, "Check the deployment settings.", "请检查部署设置。",
      )
    TemplateNotFound | TemplateNotApproved =>
      localized(
        locale, "Choose an approved template.", "请选择已批准的模板。",
      )
    ModelNotApproved =>
      localized(
        locale, "Approve the model version first.", "请先批准模型版本。",
      )
    RuntimeNotRegistered =>
      localized(
        locale, "Register the template's model and runtime.", "请登记模板对应的模型和运行时。",
      )
    ArtifactNotVerified | ArtifactMaterializationUnsupported =>
      localized(
        locale, "Check that the model files can be loaded and verified.", "请核对模型文件能否加载并通过校验。",
      )
    RuntimeNotVerified =>
      localized(
        locale, "Verify the runtime image first.", "请先校验运行时镜像。",
      )
    LicenseNotAccepted =>
      localized(
        locale, "Confirm the model license.", "请确认模型许可。",
      )
    EvaluationNotPassed =>
      localized(
        locale, "The model evaluation must pass.", "模型需要通过评估。",
      )
    AliasNotApproved =>
      localized(
        locale, "Point the alias to the approved model version.", "请将别名指向已批准的模型版本。",
      )
    MissingSecretReference =>
      localized(
        locale, "Configure the required runtime credential.", "请配置运行时所需的凭证。",
      )
    NoCompatibleNode =>
      localized(
        locale, "No eligible machine matches this template.", "没有符合此模板要求的可用机器。",
      )
    InsufficientCapacity =>
      localized(
        locale, "Free capacity on an eligible machine.", "请释放符合要求的机器容量。",
      )
    AutomaticPromotionDenied =>
      localized(
        locale, "The template does not allow automatic promotion.", "此模板不允许自动提升。",
      )
    GeometryNotDeclared =>
      localized(
        locale, "Select the two-machine topology in Placement.", "请在放置设置中选择双机拓扑。",
      )
    RuntimeCannotPair =>
      localized(
        locale, "Use single-machine placement for this runtime.", "此运行时请选择单机部署。",
      )
    NoCx7Pair =>
      localized(
        locale, "Check the CX7 link between the two eligible machines.", "请检查两台符合条件的机器之间的 CX7 链路。",
      )
  }
}

///|
fn quick_deployment_feedback(
  state : ConsoleState,
  emit : @rabbita.Emit[ConsoleMessage]?,
) -> @rabbita.Html {
  let name = state.quick_deployment_id.trim()
  if quick_deployment_record(state) is Some(operation) &&
    operation.state is (Planned | Reconciling) &&
    !(state.quick_deployment_check is QuickDeploymentUnconfirmed(_)) {
    return @html.div(attrs=@html.Attrs::build().role("status"), [
      @controls.deployment_progress(
        localized(state.locale, "Starting runtime…", "运行时启动中…"),
      ),
      if operation.message == "node clock ahead of controller" {
        @html.p(
          localized(
            state.locale,
            "The target machine clock is ahead. Waiting for time synchronization.",
            "目标机器时钟快于控制器，等待时间同步。",
          ),
        )
      } else {
        @html.nothing
      },
    ])
  }
  match state.quick_deployment_check {
    QuickDeploymentChecking(_, _) =>
      @html.p(
        attrs=@html.Attrs::build().role("status"),
        localized(
          state.locale,
          "Checking deployment…",
          "正在核对部署状态…",
        ),
      )
    QuickDeploymentUnconfirmed(_) =>
      @html.div(class="operation-actions", [
        @html.span(
          localized(
            state.locale,
            "Deployment status unconfirmed.",
            "部署状态尚未确认。",
          ),
        ),
        @html.button(
          type_="button",
          class="quiet-button",
          disabled=!state.operator_authenticated,
          on_click=command(emit, RetryQuickDeploymentRead),
          localized(state.locale, "Check status", "核对状态"),
        ),
      ])
    QuickDeploymentMissing(requested) if name == requested =>
      @html.p(
        attrs=@html.Attrs::build().role("status"),
        localized(
          state.locale,
          "No deployment record was found. Retry with this service name.",
          "未找到部署记录，可使用此服务名称重试。",
        ),
      )
    QuickDeploymentNameTaken(taken) if name == taken =>
      @html.p(
        attrs=@html.Attrs::build().role("status"),
        localized(
          state.locale,
          "This service name is in use. Choose a different name.",
          "此服务名称已被占用，请换一个名称。",
        ),
      )
    QuickDeploymentRejected(requested, access_denied~) if name == requested =>
      @html.p(
        attrs=@html.Attrs::build().role("alert"),
        if access_denied {
          localized(
            state.locale,
            "Deployment access denied. Check your operator permissions.",
            "没有部署权限，请核对运维权限。",
          )
        } else {
          localized(
            state.locale,
            "Deployment rejected. Check the template and service settings.",
            "部署请求被拒绝，请核对模板和服务设置。",
          )
        },
      )
    _ =>
      match quick_deployment_record(state) {
        Some(operation) => {
          let blocker = operation.plan.findings
            .iter()
            .find_first(finding => finding.severity == Blocking)
          @html.div(attrs=@html.Attrs::build().role("status"), [
            service_operation_state_badge(state.locale, operation.state),
            @html.p(
              if operation.state == Blocked {
                blocker.map_or(
                  localized(
                    state.locale,
                    "Review the template and machine availability.",
                    "请核对模板与机器可用性。",
                  ),
                  finding => {
                    quick_deployment_blocker(state.locale, finding.code)
                  },
                ) +
                " " +
                localized(
                  state.locale,
                  "After resolving it, enter a new service name.",
                  "处理后请输入新的服务名称。",
                )
              } else if operation.state == Failed ||
                operation.state == RolledBack {
                match operation.message {
                  "assignment reconciliation failed" =>
                    localized(
                      state.locale,
                      "Assignment failed. Check the target machines before creating a replacement.",
                      "下发任务失败。请核对目标机器后再创建替代服务。",
                    )
                  "readiness timeout expired"
                  | "assignments removed after readiness timeout" =>
                    localized(
                      state.locale,
                      "Readiness timed out. Check the service on its target machines.",
                      "服务就绪超时。请检查目标机器上的服务。",
                    )
                  _ =>
                    localized(
                      state.locale,
                      "Check the service on its target machines before creating a replacement.",
                      "请先检查目标机器上的服务，再创建替代服务。",
                    )
                }
              } else {
                localized(
                  state.locale,
                  "Use Service operations to manage this deployment.",
                  "可在服务操作中管理此部署。",
                )
              },
            ),
          ])
        }
        None => @html.nothing
      }
  }
}
