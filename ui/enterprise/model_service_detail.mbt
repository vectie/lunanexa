///|
fn company_service_detail(
  state : EnterpriseState,
  service : ExternalModelServiceView,
  now : Int64,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let panel = state.deliveries
  let locale = state.locale
  let administrator = state.membership is Some(membership) &&
    membership.active &&
    membership.roles.contains(OrganizationAdministrator) &&
    selected_organization_header(state) == Some(membership.organization_id)
  let busy = service.transition.map_or(false, t => t.is_active(now))
  let status = model_service_status_label(service, now, locale)
  let ready = service.ready &&
    service.state == "Running" &&
    service.transition is None &&
    panel.error is None
  let confirming = panel.external_stop_confirmation ||
    panel.external_start_confirmation
  @html.div(class="page-stack", [
    if panel.error is Some(_) {
      @html.h2(service.model_alias)
    } else if administrator && confirming {
      @html.section(class="desk-confirm", [
        @html.h2(service.model_alias),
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
                    locale, "Check the allocated GPUs and start the service? A GPU in exclusive use will block startup.",
                    "确认检查已分配的 GPU 并启动服务？若有 GPU 被其他服务独占，本次不会启动。",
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
    } else if administrator && state.company_rollout is Some(_) {
      company_rollout_panel(state, emit)
    } else {
      @html.div(class="page-stack", [
        model_connection_panel(
          state,
          service.model_alias,
          false,
          ready,
          status,
          service.context_window_tokens,
          service.connection,
          emit,
          elapsed=service.transition
            .filter(t => t.is_active(now))
            .map(t => t.elapsed_seconds(now)),
        ),
        if model_service_needs_attention(service, now) {
          @html.div(class="desk-notice", [
            @html.span(
              copy(
                locale, "If this persists, send the service reference to the platform operator.",
                "持续异常时，请把服务信息发给平台管理员。",
              ),
            ),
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
            ),
          ])
        } else if !ready &&
          !busy &&
          (!administrator || !service.can_start_runtime(now)) &&
          service.state == "Stopped" {
          @html.p(
            copy(
              locale, "Contact your company administrator to start this service.",
              "请联系企业管理员启动服务。",
            ),
          )
        } else {
          @html.nothing
        },
        if administrator &&
          (
            service.can_stop_runtime(now) ||
            service.can_start_runtime(now) ||
            state.can_change_model(service.service_id)
          ) {
          @html.details(class="desk-deployment", open=!ready && !busy, [
            @html.summary(copy(locale, "Manage deployment", "管理部署")),
            @html.div(class="record-actions", [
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
        } else {
          @html.nothing
        },
      ])
    },
  ])
}
