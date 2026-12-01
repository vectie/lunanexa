///|
fn AppModel::company_model_poll_allowed(self : AppModel) -> Bool {
  self.portal.route == Models &&
  !self.demo_mode &&
  self.token != "" &&
  !self.connecting &&
  !self.portal.deliveries.loading &&
  self.company_model_action_pending() is None &&
  self.portal.membership.map_or(false, membership => {
    membership.active &&
    @enterprise_ui.selected_organization_header(self.portal) ==
    Some(membership.organization_id)
  })
}

///|
fn AppModel::company_model_transition(
  self : AppModel,
) -> @deployment.ServiceTransition? {
  self.portal.deliveries.external_model.bind(service => service.transition)
}

///|
fn company_model_poll_command(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  let now = current_unix_ms()
  guard model.company_model_poll_allowed() &&
    model.company_model_transition() is Some(transition) &&
    transition.is_active(now) else {
    return @rabbita.none
  }
  let delay = (transition.deadline_unix_ms - now).min(5000L).to_int()
  @rabbita.perform(
    _ => {
      emit(
        CompanyModelPollDue(
          model.session_generation,
          model.portal.selected_organization_id,
          model.portal.deliveries.poll_generation,
        ),
      )
    },
    async fn() noraise {
      ignore(contract_preview_delay_promise(delay).wait()) catch {
        _ => ()
      }
    },
  )
}

///|
fn company_model_read_command(
  model : AppModel,
  deadline_unix_ms : Int64,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  @rabbita.perform(
    result => {
      emit(
        CompanyModelsObserved(
          model.session_generation,
          model.portal.selected_organization_id,
          model.portal.deliveries.poll_generation,
          result,
        ),
      )
    },
    async fn() noraise {
      let remaining = deadline_unix_ms - current_unix_ms()
      if remaining <= 0L {
        return Err("model service observation expired")
      }
      Ok(model.read_company_models(timeout_ms=remaining.min(5000L).to_int())) catch {
        error if error.to_string().contains("HTTP 401") =>
          Err("HTTP 401 Unauthenticated")
        _ => Err("model service status unavailable")
      }
    },
  )
}

///|
fn advance_company_model_poll(
  model : AppModel,
  panel : @enterprise_ui.DeliveryPanel,
) -> AppModel {
  {
    ..model,
    portal: {
      ..model.portal,
      deliveries: { ..panel, poll_generation: panel.poll_generation + 1L, },
    },
  }
}

///|
fn handle_company_model_poll_due(
  model : AppModel,
  now_unix_ms : Int64,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard model.company_model_poll_allowed() &&
    model.company_model_transition() is Some(transition) else {
    return (model, @rabbita.none)
  }
  let panel = model.portal.deliveries
  // Advance the clock in the view even if the deadline elapsed without any
  // network reply. No status request is sent after the observation window.
  if !transition.is_active(now_unix_ms) {
    let expired = company_models_update(
      panel,
      panel.external_model,
      panel.shared_models,
    )
    return (advance_company_model_poll(model, expired), @rabbita.none)
  }
  let next = advance_company_model_poll(model, panel)
  (next, company_model_read_command(next, transition.deadline_unix_ms, emit))
}
