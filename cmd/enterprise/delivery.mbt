///|
let delivery_read_timeout_ms = 10000

///|
/// Only the member's refresh button requests a fresh list. Service polling,
/// changing clients and copying configuration never fetch keys or run a test.
fn refresh_model_keys(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  let generation = model.portal.deliveries.poll_generation
  @rabbita.perform(
    result => emit(scoped_outcome(model, ModelKeysRead(generation, result))),
    async fn() noraise {
      try {
        let body = model.request(
          "GET",
          "/v1/portal/self/api-keys",
          timeout_ms=delivery_read_timeout_ms,
        )
        Some(@json.from_json(@json.parse(body)))
      } catch {
        _ => None
      }
    },
  )
}

///|
fn delivery_read_remaining(deadline : Int64) -> Int32 raise {
  let remaining = deadline - current_unix_ms()
  guard remaining > 0L else { fail("Delivery status read timed out") }
  remaining.min(delivery_read_timeout_ms.to_int64()).to_int()
}

///|
fn delivery_command(
  model : AppModel,
  action : @enterprise_ui.DeliveryMessage?,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  // MaaS waits for the submitted model action's authoritative follow-up.
  // IaaS and PaaS reads can continue while that model action settles.
  if model.portal.route == Models &&
    model.company_model_action_pending() is Some(_) &&
    !(action is Some(ConfirmStartExternal | ConfirmStopExternal)) {
    return @rabbita.none
  }
  let generation = model.session_generation
  let organization = model.portal.selected_organization_id
  @rabbita.perform(
    result => {
      emit(
        DeliveriesLoaded(
          generation,
          organization,
          model.portal.deliveries.poll_generation,
          result,
        ),
      )
    },
    async fn() noraise {
      try {
        let panel = model.portal.deliveries
        if action is Some(ConfirmStartExternal | ConfirmStopExternal) {
          let (services, error) = observe_company_model_action(
            model,
            action is Some(ConfirmStartExternal),
          )
          return Ok(
            (
              panel.options,
              if panel.operations_stale {
                None
              } else {
                Some(panel.operations)
              },
              selected_company_model(panel.external_model, services),
              services,
              panel.company_workspace,
              error,
            ),
          )
        }
        match action {
          Some(ActivateCompanyWorkspace) =>
            ignore(
              model.request(
                "POST",
                "/v1/portal/self/undertaking-workspace",
                body="{}",
                timeout_ms=30000,
              ),
            )
          Some(Start) => {
            guard @enterprise_ui.selected_delivery_template(panel)
              is Some(template) else {
              raise Failure("template not selected")
            }
            let body : Json = {
              "idempotency_key": panel.idempotency_key,
              "reservation_id": panel.reservation_id,
              "project_id": model.portal.project_id,
              "template_id": template.template_id,
              "template_version": template.template_version,
              "kind": template.kind,
            }
            ignore(
              model.request(
                "POST",
                "/v1/portal/self/deliveries",
                body=body.stringify(),
                timeout_ms=30000,
              ),
            )
          }
          Some(Retry(id)) | Some(ConfirmStop(id)) => {
            guard !panel.operations_stale &&
              panel.operations
              .iter()
              .find_first(operation => {
                operation.operation_id == id &&
                operation.expires_at_ms > current_unix_ms()
              })
              is Some(operation) else {
              raise Failure("operation not found")
            }
            let suffix = if action is Some(Retry(_)) {
              ":retry"
            } else {
              ":stop"
            }
            let body : Json = { "generation": operation.generation.to_string() }
            ignore(
              model.request(
                "POST",
                "/v1/portal/self/deliveries/\{id}\{suffix}",
                body=body.stringify(),
                timeout_ms=30000,
              ),
            )
          }
          _ => ()
        }
        let deadline = current_unix_ms() + 15000L
        let initial_timeout = delivery_read_remaining(deadline)
        let load_external_models = model.portal.route == Models ||
          model.portal.route == Overview ||
          model.portal.route == MachineAccess ||
          model.portal.route == DesktopIde
        // Fire all four independent delivery status reads concurrently so tab
        // switches and initial loads wait on 1 RTT instead of 4 sequential ones.
        let p_operations = model.start_get(
          "/v1/portal/self/deliveries",
          timeout_ms=initial_timeout,
        )
        let p_options = model.start_get(
          "/v1/portal/self/delivery-options",
          timeout_ms=initial_timeout,
        )
        let p_company_models : @js.Promise[@js.Value]? = if load_external_models {
          Some(
            model.start_get(
              "/v1/portal/self/model-services",
              timeout_ms=initial_timeout,
            ),
          )
        } else {
          None
        }
        let p_company_workspace = model.start_get(
          "/v1/portal/self/undertaking-workspace",
          timeout_ms=initial_timeout,
        )
        // Enterprise model control belongs to the organization administrator;
        // personal deliveries require Developer access. A missing personal
        // lease must not hide the shared model's status or stop action.
        let operations : Array[@enterprise_ui.DeliveryView]? = try
          Some(@json.from_json(@json.parse(await_request(p_operations))))
        catch {
          error if error.to_string().contains("HTTP 401") => raise error
          _ => None
        } noraise {
          value => value
        }
        let (options, option_error) : (@enterprise_ui.DeliveryOptions, String?) = (
          @json.from_json(@json.parse(await_request(p_options))),
          None,
        ) catch {
          error if error.to_string().contains("HTTP 401") => raise error
          _ =>
            (
              { reservations: [], templates: [], shared_trials: [], },
              Some(
                portal_copy(
                  model.portal.locale,
                  "Service status loaded, but launch options are temporarily unavailable. Refresh to retry.",
                  "服务状态已加载，启动选项暂不可用。请刷新重试。",
                ),
              ),
            )
        }
        // Every route that shows the company model or selects it for a workspace
        // must load its status on direct entry, without requiring a MaaS visit.
        let (external_model, shared_models, external_error) : (
          @enterprise_ui.ExternalModelServiceView?,
          Array[@enterprise_ui.ExternalModelServiceView],
          String?,
        ) = match p_company_models {
          Some(pending) =>
            try {
              let services : Array[@enterprise_ui.ExternalModelServiceView] = @json.from_json(
                @json.parse(await_request(pending)),
              )
              (
                selected_company_model(panel.external_model, services),
                services,
                None,
              )
            } catch {
              error if error.to_string().contains("HTTP 401") => raise error
              error if error.to_string().contains("HTTP 404 NotFound") =>
                (None, [], None)
              _ =>
                (
                  panel.external_model.map(company_model_unavailable),
                  panel.shared_models.map(company_model_unavailable),
                  Some(
                    portal_copy(
                      model.portal.locale,
                      "Model service status is currently unavailable. Refresh to retry.",
                      "模型服务状态暂不可用，请刷新重试。",
                    ),
                  ),
                )
            } noraise {
              value => value
            }
          None => (panel.external_model, panel.shared_models, None)
        }
        let status_error = match external_error {
          Some(_) => external_error
          None => option_error
        }
        let company_workspace : @enterprise_ui.CompanyWorkspaceStatus? = try
          Some(@json.from_json(@json.parse(await_request(p_company_workspace))))
        catch {
          error if error.to_string().contains("HTTP 401") => raise error
          _ => None
        } noraise {
          value => value
        }
        Ok(
          (
            options, operations, external_model, shared_models, company_workspace,
            status_error,
          ),
        )
      } catch {
        error if error.to_string().contains("HTTP 401") =>
          Err("HTTP 401 Unauthenticated")
        _ =>
          Err(
            if action is Some(_) {
              portal_copy(
                model.portal.locale,
                "Delivery update unconfirmed. Refresh its status before retrying.",
                "交付操作结果待确认，请先刷新状态。",
              )
            } else {
              portal_copy(
                model.portal.locale,
                "Delivery status is unavailable. Refresh to try again.",
                "暂时无法读取交付状态，请刷新。",
              )
            },
          )
      }
    },
  )
}

///|
fn delivery_poll_command(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  if (
      model.portal.route != DesktopIde &&
      model.portal.route != MachineAccess &&
      model.portal.route != Models &&
      model.portal.route != Overview
    ) ||
    model.portal.deliveries.loading {
    return @rabbita.none
  }
  if !delivery_progress_pending(model.portal.deliveries, model.portal.route) {
    return company_model_poll_command(model, emit)
  }
  @rabbita.perform(
    _ => {
      emit(
        DeliveryPollDue(
          model.session_generation,
          model.portal.selected_organization_id,
          model.portal.deliveries.poll_generation,
        ),
      )
    },
    async fn() noraise {
      ignore(contract_preview_delay_promise(5000).wait()) catch {
        _ => ()
      }
    },
  )
}

///|
fn delivery_progress_pending(
  panel : @enterprise_ui.DeliveryPanel,
  route : @enterprise_ui.EnterpriseRoute,
) -> Bool {
  // Launch options or ancillary model status can be unavailable while the
  // authoritative delivery list is still current and making progress.
  !panel.operations_stale &&
  panel.operations.any(operation => {
    (route != Models || operation.kind == "ModelApi") &&
    operation.stage
    is ("Reserving"
    | "PreparingModel"
    | "LoadingModel"
    | "StartingWorkspace"
    | "Stopping")
  })
}

///|
fn delivery_workspace_command(
  model : AppModel,
  request_id : String,
  operation_id : String,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  @rabbita.perform(
    result => {
      emit(
        scoped_outcome(model, ApplicationLaunchCompleted(request_id, result)),
      )
    },
    async fn() noraise {
      try {
        guard @enterprise_ui.delivery_launch_template(
            model.portal.deliveries,
            operation_id,
          )
          is Some(template) &&
          template.client_id is Some(client_id) else {
          raise Failure("interactive delivery unavailable")
        }
        guard !model.portal.deliveries.operations_stale &&
          model.portal.deliveries.operations
          .iter()
          .find_first(operation => {
            operation.operation_id == operation_id &&
            operation.expires_at_ms > current_unix_ms()
          })
          is Some(operation) else {
          raise Failure("delivery unavailable")
        }
        let clients = request_application_clients(model)
        guard clients.iter().find_first(client => client.client_id == client_id)
          is Some(client) else {
          raise Failure("public workspace integration unavailable")
        }
        let body : Json = {
          "request_id": request_id,
          "client_id": client.client_id,
          "project_id": operation.project_id,
          "allowed_models": Json(
            if template.kind == "GpuContainer" {
              ([] : Array[String])
            } else {
              [template.model_selector]
            },
          ),
          "delivery_id": operation_id,
        }
        let launch = request_application_handoff(model, body)
        if !launch.one_time ||
          launch.client_id != client.client_id ||
          launch.handoff_expires_unix_ms <= current_unix_ms() ||
          !(launch.launch_uri.has_prefix("https://") ||
          launch.launch_uri.has_prefix("http://")) ||
          (
            template.kind != "ModelApi" &&
            (
              launch.launch_uri.contains("127.0.0.1") ||
              launch.launch_uri.contains("localhost") ||
              launch.launch_uri.contains("[::1]")
            )
          ) {
          raise Failure("public workspace address unavailable")
        }
        Ok(launch)
      } catch {
        error if error.to_string().contains("HTTP 401") ||
          error.to_string().contains("Request timed out") =>
          Err(error.to_string())
        _ =>
          Err(
            portal_copy(
              model.portal.locale,
              "Unable to open this delivery's public workspace or terminal. Refresh service status and retry.",
              "无法打开此交付的公网工作区或终端。请刷新服务状态后重试。",
            ),
          )
      }
    },
  )
}

///|
fn delivery_api_access_command(
  model : AppModel,
  operation_id : String,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  @rabbita.perform(
    result => {
      emit(
        DeliveryAccessIssued(
          model.session_generation,
          model.portal.selected_organization_id,
          model.portal.deliveries.poll_generation,
          result,
        ),
      )
    },
    async fn() noraise {
      try {
        guard !model.portal.deliveries.operations_stale &&
          model.portal.deliveries.operations.any(operation => {
            operation.expires_at_ms > current_unix_ms() &&
            operation.operation_id == operation_id &&
            operation.kind == "ModelApi" &&
            operation.stage == "Ready"
          }) else {
          raise Failure("model delivery not ready")
        }
        let body : Json = { "request_id": random_identifier("delivery-key") }
        let access : @enterprise_ui.DeliveryApiAccess = @json.from_json(
          @json.parse(
            model.request(
              "POST",
              "/v1/portal/self/deliveries/\{operation_id}/access-key",
              body=body.stringify(),
            ),
          ),
        )
        if !access.one_time ||
          access.delivery_id != operation_id ||
          access.expires_unix_ms <= current_unix_ms() {
          raise Failure("invalid delivery access response")
        }
        Ok(access)
      } catch {
        _ =>
          Err(
            portal_copy(
              model.portal.locale,
              "Unable to issue the delivery API key. Refresh the delivery status before trying again. A key is never automatically reissued.",
              "无法签发交付 API 密钥。请刷新交付状态后重试；系统不会自动重复签发密钥。",
            ),
          )
      }
    },
  )
}
