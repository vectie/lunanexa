///|
#derive(Eq)
pub(all) struct MachineAccessState {
  locale : @i18n.Locale
  machines : Array[@nodelease.CustomerExclusiveMachineView]
  redeemed_credentials : Array[@credential.CredentialHandoffRedemption]
  now_unix_ms : Int64
  confirmation_lease_ref : String?
  focused_lease : String?
  confirmation_text : String
  loading : Bool
  refreshing : Bool
  refresh_error : String?
}

///|
pub extend MachineAccessState with Eq::{not_equal, equal}

///|
#derive(Eq)
pub(all) enum MachineAccessMessage {
  RefreshMachines
  ShowAllMachines
  CopyAccessDetail(String)
  RedeemCredential(String, Int64)
  ConfirmConnection(String, Int64)
  BeginTermination(String)
  ConfirmationChanged(String)
  CancelTermination
  ConfirmTermination(String, Int64, String)
}

///|
pub extend MachineAccessMessage with Eq::{not_equal, equal}

///|
pub fn default_state(locale : @i18n.Locale) -> MachineAccessState {
  {
    locale,
    machines: [],
    redeemed_credentials: [],
    now_unix_ms: 0L,
    confirmation_lease_ref: None,
    focused_lease: None,
    confirmation_text: "",
    loading: false,
    refreshing: false,
    refresh_error: None,
  }
}

///|
pub fn MachineAccessState::update(
  self : MachineAccessState,
  message : MachineAccessMessage,
) -> MachineAccessState {
  match message {
    RefreshMachines => { ..self, refreshing: true, refresh_error: None, }
    ShowAllMachines =>
      {
        ..self,
        focused_lease: None,
        confirmation_lease_ref: None,
        confirmation_text: "",
      }
    CopyAccessDetail(_) => self
    RedeemCredential(_, _) | ConfirmConnection(_, _) =>
      { ..self, loading: true, }
    BeginTermination(lease_ref) =>
      {
        ..self,
        confirmation_lease_ref: Some(lease_ref),
        confirmation_text: "",
      }
    ConfirmationChanged(value) => { ..self, confirmation_text: value, }
    CancelTermination =>
      { ..self, confirmation_lease_ref: None, confirmation_text: "", }
    ConfirmTermination(_, _, _) => { ..self, loading: true, }
  }
}

///|
pub fn MachineAccessState::with_redeemed_credential(
  self : MachineAccessState,
  value : @credential.CredentialHandoffRedemption,
) -> MachineAccessState {
  let next = [
    for current in self.redeemed_credentials if current.lease_ref !=
    value.lease_ref => current
  ]
  next.push(value)
  { ..self, redeemed_credentials: next, loading: false, }
}

///|
fn remaining_label(
  locale : @i18n.Locale,
  expires : Int64,
  now : Int64,
) -> String {
  // Counts are runtime values, not translatable catalog keys. Keep the
  // explicitly typed numeric templates here; all static copy lives in messages.
  let remaining = expires - now
  if remaining <= 0L {
    machine_message(locale, LabelExpired)
  } else if remaining < 3600000L {
    let minutes = (remaining + 59999L) / 60000L
    copy(locale, "\{minutes} min remaining", "剩余 \{minutes} 分钟")
  } else if remaining < 86400000L {
    let hours = (remaining + 3599999L) / 3600000L
    copy(locale, "\{hours} hr remaining", "剩余 \{hours} 小时")
  } else {
    let days = (remaining + 86399999L) / 86400000L
    copy(locale, "\{days} day(s) remaining", "剩余 \{days} 天")
  }
}

///|
fn cleanup_label(
  locale : @i18n.Locale,
  state : @nodelease.ExclusiveLeaseState,
) -> String {
  match state {
    Active | Requested | Reserved | Provisioning =>
      machine_message(locale, LabelScheduledatclosure)
    Expiring | Draining | RevokingAccess =>
      machine_message(locale, LabelAccesslockdowninprogress)
    Sanitizing => machine_message(locale, LabelVerifiedcleanupinprogress)
    Completed => machine_message(locale, LabelCleanupverified)
    Cancelled => machine_message(locale, LabelCancelledbeforeaccess)
    Quarantined => machine_message(locale, SafetyHoldSupport)
  }
}

///|
fn copy(locale : @i18n.Locale, english : String, chinese : String) -> String {
  @i18n.copy(locale, english, chinese)
}

///|
fn command(
  emit : @rabbita.Emit[MachineAccessMessage]?,
  message : MachineAccessMessage,
) -> @rabbita.Cmd {
  match emit {
    Some(send) => send(message)
    None => @rabbita.none
  }
}

///|
fn text_command(
  emit : @rabbita.Emit[MachineAccessMessage]?,
) -> @rabbita.Emit[String] {
  match emit {
    Some(send) => send.map(value => ConfirmationChanged(value))
    None => Emit(_ => @rabbita.none)
  }
}

///|
fn state_label(
  locale : @i18n.Locale,
  state : @nodelease.ExclusiveLeaseState,
) -> String {
  match state {
    Requested => machine_message(locale, LabelRequested)
    Reserved => machine_message(locale, LabelReserved)
    Provisioning => machine_message(locale, LabelPreparingaccess)
    Active => machine_message(locale, LabelLeaseActive)
    Expiring => machine_message(locale, LabelExpiring)
    Draining => machine_message(locale, LabelEndingsessions)
    RevokingAccess => machine_message(locale, LabelRevokingaccess)
    Sanitizing => machine_message(locale, LabelSanitizing)
    Completed => machine_message(locale, LabelCompleted)
    Cancelled => machine_message(locale, LabelCancelled)
    Quarantined => machine_message(locale, LabelSafetyhold)
  }
}

///|
fn reachability_label(
  locale : @i18n.Locale,
  reachability : @nodelease.CustomerMachineReachability,
) -> String {
  match reachability {
    Online => machine_message(locale, LabelOnline)
    Delayed => machine_message(locale, LabelStatusdelayed)
    Unknown => machine_message(locale, LabelStatuspending)
  }
}

///|
fn handoff_label(
  locale : @i18n.Locale,
  handoff : @nodelease.CustomerCredentialHandoff,
) -> String {
  match handoff.state {
    Pending =>
      machine_message(
        locale,
        match handoff.waiting_reason {
          Some(IssuerUnavailable) => CredentialIssuerUnavailable
          Some(AwaitingOperator) => CredentialAwaitingOperator
          Some(IssuerQueued) => CredentialIssuerQueued
          None => CredentialPreparation
        },
      )
    Available => machine_message(locale, LabelReadytoredeem)
    Recoverable => machine_message(locale, RecoverableDetailsStatus)
    Closed => machine_message(locale, LabelClosed)
  }
}

///|
fn termination_panel(
  state : MachineAccessState,
  emit : @rabbita.Emit[MachineAccessMessage]?,
  machine : @nodelease.CustomerExclusiveMachineView,
) -> @rabbita.Html {
  guard machine.termination_confirmation is Some(expected) else {
    return @html.nothing
  }
  if state.confirmation_lease_ref != Some(machine.lease_ref) {
    return @html.button(
      type_="button",
      class="danger-button",
      disabled=state.loading || state.refreshing,
      on_click=command(emit, BeginTermination(machine.lease_ref)),
      machine_message(state.locale, LabelEndaccessearly),
    )
  }
  @html.div(class="termination-panel", [
    @html.strong(machine_message(state.locale, ImmediateSessionInterruption)),
    @html.p(machine_message(state.locale, TerminationConsequences)),
    @html.label(
      for_="machine-termination-confirmation",
      machine_message(state.locale, LabelTypetheexactconfirmation),
    ),
    @html.code(expected),
    @html.input(
      id="machine-termination-confirmation",
      value=state.confirmation_text,
      auto_complete="off",
      attrs=@html.Attrs::build().disabled(state.loading || state.refreshing),
      on_input=text_command(emit),
    ),
    @html.div(class="termination-actions", [
      @html.button(
        type_="button",
        class="quiet-button",
        disabled=state.loading,
        on_click=command(emit, CancelTermination),
        machine_message(state.locale, LabelCancel),
      ),
      @html.button(
        type_="button",
        class="danger-button",
        disabled=state.loading ||
          state.refreshing ||
          state.confirmation_text != expected,
        on_click=command(
          emit,
          ConfirmTermination(machine.lease_ref, machine.generation, expected),
        ),
        machine_message(state.locale, LabelTerminateaccess),
      ),
    ]),
  ])
}

///|
fn machine_card(
  state : MachineAccessState,
  emit : @rabbita.Emit[MachineAccessMessage]?,
  machine : @nodelease.CustomerExclusiveMachineView,
) -> @rabbita.Html {
  let redeemed = state.redeemed_credentials
    .iter()
    .find_first(value => {
      value.lease_ref == machine.lease_ref &&
      value.generation == machine.generation
    })
  let expired = machine.expires_unix_ms <= state.now_unix_ms
  let scheduled = state.now_unix_ms > 0L &&
    state.now_unix_ms < machine.starts_unix_ms
  let active_access = machine.state == Active && !expired && !scheduled
  let offered = machine.credential_handoff.state is (Available | Recoverable)
  let access_until = redeemed
    .map_or(machine.credential_handoff.valid_until_unix_ms, value => {
      value.valid_until_unix_ms
    })
    .min(machine.expires_unix_ms)
  let can_retrieve = active_access &&
    offered &&
    state.now_unix_ms < access_until &&
    !machine.credential_handoff.raw_secret_included &&
    !redeemed.map_or(false, value => value.raw_secret_included)
  @html.article(
    class="machine-access-card",
    attrs=@html.Attrs::build().aria_label(
      machine_message(state.locale, LabelEXCLUSIVEMACHINE) +
      " · " +
      machine.machine_ref,
    ),
    [
      @html.div(class="machine-heading", [
        @html.h3(machine.machine_ref),
        @html.span(
          class="machine-state",
          match machine.state {
            Active if expired => machine_message(state.locale, LabelExpired)
            Active if scheduled => machine_message(state.locale, LabelReserved)
            _ => state_label(state.locale, machine.state)
          },
        ),
      ]),
      @html.dl(class="machine-facts", [
        @html.div([
          @html.dt(machine_message(state.locale, LabelLivestatus)),
          @html.dd(reachability_label(state.locale, machine.reachability)),
        ]),
        @html.div([
          @html.dt(machine_message(state.locale, MachineTime)),
          @html.dd(
            class="machine-mono",
            remaining_label(
              state.locale,
              machine.expires_unix_ms,
              state.now_unix_ms,
            ),
          ),
        ]),
        @html.div([
          @html.dt(machine_message(state.locale, LabelCredentialhandoff)),
          @html.dd(
            if expired {
              machine_message(state.locale, LabelExpired)
            } else if machine.state == Active && scheduled {
              machine_message(state.locale, CredentialPreparation)
            } else if active_access && offered && !can_retrieve {
              machine_message(state.locale, LabelStatuspending)
            } else if active_access &&
              machine.credential_handoff.confirmed_unix_ms is Some(_) {
              copy(
                state.locale,
                "Connection confirmed by you",
                "本人已确认连接",
              )
            } else {
              handoff_label(state.locale, machine.credential_handoff)
            },
          ),
        ]),
        if active_access && offered {
          @html.div([
            @html.dt(machine_message(state.locale, HandoffTime)),
            @html.dd(
              remaining_label(state.locale, access_until, state.now_unix_ms),
            ),
          ])
        } else {
          @html.nothing
        },
        if !active_access {
          @html.div([
            @html.dt(machine_message(state.locale, LabelCleanupsupport)),
            @html.dd(cleanup_label(state.locale, machine.state)),
          ])
        } else {
          @html.nothing
        },
      ]),
      if redeemed is Some(access) && can_retrieve {
        @html.section(class="handoff-panel", [
          @html.strong(machine_message(state.locale, LabelSSHaccessdetails)),
          match
            safe_connection_command(
              machine.username,
              access.host_alias,
              access.ssh_port,
            ) {
            Some(connection) =>
              @html.div([
                @html.code(connection),
                copy_detail(
                  state.locale,
                  emit,
                  connection,
                  machine_message(state.locale, CopyConnection),
                ),
              ])
            None => @html.p(machine_message(state.locale, InvalidConnection))
          },
          @html.a(
            class="issuer-link",
            href=access.issuer_redirect_url,
            machine_message(state.locale, ContinueToIssuer),
          ),
          @html.div([
            @html.code(
              machine_message(state.locale, LabelHostkey) +
              " · " +
              access.host_key_fingerprint,
            ),
            copy_detail(
              state.locale,
              emit,
              access.host_key_fingerprint,
              machine_message(state.locale, CopyFingerprint),
            ),
          ]),
          @html.details(class="machine-next-steps", [
            @html.summary(machine_message(state.locale, LabelAccessprofile)),
            @html.dl(class="credential-details", [
              @html.div([
                @html.dt(machine_message(state.locale, LabelHost)),
                @html.dd(access.host_alias),
                @html.dd(
                  copy_detail(
                    state.locale,
                    emit,
                    access.host_alias,
                    machine_message(state.locale, CopyHost),
                  ),
                ),
              ]),
              @html.div([
                @html.dt(machine_message(state.locale, LabelPort)),
                @html.dd(access.ssh_port.to_string()),
                @html.dd(
                  copy_detail(
                    state.locale,
                    emit,
                    access.ssh_port.to_string(),
                    machine_message(state.locale, CopyPort),
                  ),
                ),
              ]),
              @html.div([
                @html.dt(machine_message(state.locale, LabelUsername)),
                @html.dd(machine.username),
                @html.dd(
                  copy_detail(
                    state.locale,
                    emit,
                    machine.username,
                    machine_message(state.locale, CopyUsername),
                  ),
                ),
              ]),
            ]),
          ]),
          next_steps(state, emit, machine, access),
        ])
      } else if can_retrieve {
        @html.section(class="handoff-panel", [
          @html.strong(
            if machine.credential_handoff.state == Recoverable {
              machine_message(state.locale, RecoverableDetailsHeading)
            } else {
              machine_message(state.locale, LabelAccessisready)
            },
          ),
          @html.p(
            machine_message(
              state.locale,
              if machine.credential_handoff.state == Recoverable {
                RecoveryExplanation
              } else {
                RedemptionExplanation
              },
            ),
          ),
          @html.button(
            type_="button",
            class="redeem-button",
            disabled=state.loading || state.refreshing,
            on_click=command(
              emit,
              RedeemCredential(machine.lease_ref, machine.generation),
            ),
            if machine.credential_handoff.state == Recoverable {
              machine_message(state.locale, LabelRecoveraccessdetails)
            } else {
              machine_message(state.locale, LabelRedeemSSHaccess)
            },
          ),
        ])
      } else if active_access && offered {
        @html.p(
          class="machine-muted",
          copy(
            state.locale,
            "Refresh access to check whether SSH details are available.",
            "请刷新查看 SSH 凭据是否可领取。",
          ),
        )
      } else if active_access && machine.credential_handoff.state == Closed {
        @html.p(
          class="machine-muted",
          machine_message(state.locale, HandoffUnavailableExplanation),
        )
      } else {
        @html.nothing
      },
      if can_retrieve &&
        machine.credential_handoff.confirmed_unix_ms is None &&
        (machine.credential_handoff.state == Recoverable || redeemed is Some(_)) {
        @html.button(
          type_="button",
          class="quiet-button",
          disabled=state.loading || state.refreshing,
          on_click=command(
            emit,
            ConfirmConnection(machine.lease_ref, machine.generation),
          ),
          copy(state.locale, "I connected successfully", "我已成功连接"),
        )
      } else {
        @html.nothing
      },
      if active_access {
        @html.details(class="machine-next-steps", [
          @html.summary(machine_message(state.locale, LeaseHelp)),
          @html.p(machine_message(state.locale, LabelFullmachineSSH)),
          @html.p(machine_message(state.locale, HandoffLimit)),
          @html.p(machine_message(state.locale, ExpiryConsequences)),
          @html.p(machine_message(state.locale, ContinuedAccess)),
        ])
      } else {
        @html.nothing
      },
      if machine.can_terminate && !(machine.state == Active && expired) {
        if state.confirmation_lease_ref == Some(machine.lease_ref) {
          termination_panel(state, emit, machine)
        } else {
          @html.details(class="machine-next-steps", [
            @html.summary(copy(state.locale, "Manage access", "管理访问")),
            termination_panel(state, emit, machine),
          ])
        }
      } else if machine.state
        is (Expiring | Draining | RevokingAccess | Sanitizing) {
        @html.p(
          class="machine-muted",
          machine_message(state.locale, AccessClosingExplanation),
        )
      } else {
        @html.nothing
      },
    ],
  )
}

///|
fn machine_access_view(
  state : MachineAccessState,
  emit : @rabbita.Emit[MachineAccessMessage]?,
) -> @rabbita.Html {
  let machines = match state.focused_lease {
    Some(id) => state.machines.filter(m => m.lease_ref == id)
    None => state.machines
  }
  let stylesheet =
    #|.machine-access-view,.machine-access-list,.machine-access-card,.handoff-panel,.termination-panel{display:grid;min-width:0;gap:1rem}.machine-access-intro,.machine-heading,.termination-actions{display:flex;align-items:center;gap:.75rem;flex-wrap:wrap}.machine-access-intro h2,.machine-heading h3{margin:0;overflow-wrap:anywhere}.machine-access-intro>div:first-child,.machine-heading h3{margin-right:auto}.machine-access-card{border-top:1px solid var(--line,#d6dde4);padding:1rem 0}.machine-state{font-weight:600}.machine-facts,.credential-details{display:grid;grid-template-columns:repeat(auto-fit,minmax(10rem,1fr));margin:0;gap:.75rem}.machine-facts dt,.credential-details dt,.machine-access-card p,.machine-muted,.machine-empty{color:var(--muted,#526475)}.machine-facts dt,.credential-details dt{font-size:.875rem}.machine-facts dd,.credential-details dd{font-variant-numeric:tabular-nums;margin:.25rem 0 0;overflow-wrap:anywhere}
    #|.machine-access-card code{font-family:ui-monospace,SFMono-Regular,Menlo,monospace;overflow-wrap:anywhere}.machine-access-card :is(summary,button,a){min-height:44px;cursor:pointer}.machine-access-card summary{padding:.65rem 0}.machine-access-card :focus-visible{outline:2px solid var(--mint,#126955);outline-offset:3px}.handoff-panel,.termination-panel{gap:.65rem}.handoff-panel p,.termination-panel p{margin:0}.handoff-panel>div{display:flex;align-items:center;gap:.5rem;justify-content:space-between}.machine-access-card .issuer-link{display:inline-flex;align-items:center;justify-self:start;color:var(--mint,#126955)}.machine-access-card .termination-panel input{min-height:44px;padding:.6rem .7rem;border:1px solid var(--line,#d6dde4);border-radius:.45rem;background:var(--bg,#fff);color:inherit}
    #|.machine-access-view :is(.danger-button,.quiet-button,.redeem-button){min-height:44px;justify-self:start;padding:.6rem .85rem;border:1px solid var(--line,#d6dde4);border-radius:.5rem;background:transparent;color:inherit;font:inherit;font-weight:600;cursor:pointer}.machine-access-view .danger-button{border-color:#d85b5b}.machine-access-view .redeem-button{background:var(--mint,#126955);border-color:transparent;color:var(--bg,#fff)}.machine-access-view button:disabled{opacity:.5;cursor:default}.machine-access-view summary:hover,.machine-access-view button:enabled:hover{text-decoration:underline;text-underline-offset:3px}@media(max-width:38rem){.machine-facts,.credential-details{grid-template-columns:repeat(2,minmax(0,1fr))}.termination-actions{display:grid}.machine-access-card,.machine-access-view{gap:.65rem}}
  @html.section(class="machine-access-view", [
    @html.style_tag(stylesheet),
    @html.style_tag(@controls.styles()),
    @html.header(class="machine-access-intro", [
      @html.div([@html.h2(machine_message(state.locale, LabelMymachineaccess))]),
      if state.focused_lease is Some(_) {
        @html.button(
          type_="button",
          class="quiet-button",
          on_click=command(emit, ShowAllMachines),
          machine_message(state.locale, AllMachines),
        )
      } else {
        @html.nothing
      },
      @controls.icon_button(
        Refresh,
        machine_message(state.locale, RefreshAccess),
        command(emit, RefreshMachines),
        busy=state.loading || state.refreshing,
      ),
    ]),
    if state.loading || state.refreshing {
      @html.p(
        class="machine-muted",
        attrs=@html.Attrs::build().role("status").aria_live("polite"),
        machine_message(state.locale, UpdatingAccess),
      )
    } else {
      @html.nothing
    },
    match state.refresh_error {
      Some(error) =>
        @html.p(
          class="machine-empty",
          attrs=@html.Attrs::build().role("alert"),
          error,
        )
      None => @html.nothing
    },
    if state.refresh_error is Some(_) || state.refreshing {
      @html.nothing
    } else if machines.is_empty() {
      if state.loading {
        @html.nothing
      } else {
        @html.p(
          class="machine-empty",
          machine_message(
            state.locale,
            if state.focused_lease is Some(_) {
              OrderMachineUnavailable
            } else {
              NoAssignedMachine
            },
          ),
        )
      }
    } else {
      @html.div(
        class="machine-access-list",
        [
          for machine in machines => machine_card(state, emit, machine)
        ],
      )
    },
  ])
}

///|
pub fn view(state : MachineAccessState) -> @rabbita.Html {
  machine_access_view(state, None)
}

///|
pub fn interactive_view(
  state : MachineAccessState,
  emit : @rabbita.Emit[MachineAccessMessage],
) -> @rabbita.Html {
  machine_access_view(state, Some(emit))
}

///|
#warnings("-alert_unstable")
pub fn render(state : MachineAccessState) -> String {
  view(state).render_to_string()
}
