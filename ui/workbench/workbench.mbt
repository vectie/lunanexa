///|
/// A browser-owned draft. This type never represents a managed-node path.
#derive(Debug, Eq)
pub(all) struct DraftFile {
  path : String
  language : String
  content : String
}

///|
pub extend DraftFile with Debug::{to_repr}

///|
pub extend DraftFile with Eq::{not_equal, equal}

///|
#derive(Debug, Eq)
pub(all) struct UsageSummary {
  requests_used : Int32
  requests_limit : Int32
  input_units : Int32
  output_units : Int32
  accelerator_ms : Int64
}

///|
pub extend UsageSummary with Debug::{to_repr}

///|
pub extend UsageSummary with Eq::{not_equal, equal}

///|
#derive(Debug, Eq)
pub(all) struct IntegrationSummary {
  provider : @workspace.IntegrationProvider
  state : @workspace.ConnectionState
  description : String
}

///|
pub extend IntegrationSummary with Debug::{to_repr}

///|
pub extend IntegrationSummary with Eq::{not_equal, equal}

///|
#derive(Eq)
pub(all) struct WorkbenchState {
  locale : @i18n.Locale
  lease : @workspace.WorkspaceLease?
  now_unix_ms : Int64
  files : Array[DraftFile]
  active_path : String
  model_selector : String
  allowed_models : Array[String]
  restricted_models : Bool
  instruction : String
  output_text : String
  receipt : String
  usage : UsageSummary
  integrations : Array[IntegrationSummary]
  selected_editor : @workspace.EditorConnectionKind?
  selected_integration : @workspace.IntegrationProvider?
  loading : Bool
  success_message : String?
  error_message : String?
  draft_import_generation : Int64
  draft_import_pending : Bool
  draft_import_preview : Array[DraftFile]?
  draft_edit : DraftEdit?
  draft_revision : Int64
}

///|
pub extend WorkbenchState with Eq::{not_equal, equal}

///|
#derive(Eq)
pub(all) enum WorkbenchMessage {
  LocaleChanged(@i18n.Locale)
  SelectFile(String)
  DraftChanged(String)
  NewDraft
  DuplicateDraft
  RenameDraft
  DraftNameChanged(String)
  DraftLanguageChanged(String)
  SaveDraft
  CancelDraftEdit
  ModelChanged(String)
  InstructionChanged(String)
  SendRequest
  SelectEditor(@workspace.EditorConnectionKind)
  SelectIntegration(@workspace.IntegrationProvider)
  ClearNotice
  ExportDrafts
  ReadDraftFile
  DraftFileRead(Int64, Result[Array[DraftFile], DraftImportError])
  CancelDraftImport
  ReplaceDrafts
  CopyDiagnostic(String)
}

///|
pub extend WorkbenchMessage with Eq::{not_equal, equal}

///|
fn integration_description(
  locale : @i18n.Locale,
  provider : @workspace.IntegrationProvider,
) -> String {
  match provider {
    CodeBuddy => static_message(locale, OpenCodebuddyWithScopedLunanexaClient)
    WorkBuddy => static_message(locale, ContinueInWorkbuddyThroughTheNorthbound)
    Trae => static_message(locale, HandTheActiveBrowserDraftTo)
    Qoder => static_message(locale, OpenQoderWithAnExpiringProvider)
    Generic => static_message(locale, OpenAGenericClientThroughThe)
  }
}

///|
fn initial_integrations(locale : @i18n.Locale) -> Array[IntegrationSummary] {
  [
    {
      provider: CodeBuddy,
      state: Disconnected,
      description: integration_description(locale, CodeBuddy),
    },
    {
      provider: WorkBuddy,
      state: Disconnected,
      description: integration_description(locale, WorkBuddy),
    },
    {
      provider: Trae,
      state: Disconnected,
      description: integration_description(locale, Trae),
    },
    {
      provider: Qoder,
      state: Disconnected,
      description: integration_description(locale, Qoder),
    },
  ]
}

///|
pub fn default_state(now_unix_ms : Int64) -> WorkbenchState {
  let locale = @i18n.default_locale()
  {
    locale,
    lease: None,
    now_unix_ms,
    files: [
      {
        path: "src/main.mbt",
        language: "MoonBit",
        content: "fn main {\n  println(\"Hello from LunaNexa\")\n}\n",
      },
      {
        path: "README.mbt.md",
        language: "Markdown",
        content: "# Browser-local workspace\n\nDrafts remain in this browser.\n",
      },
    ],
    active_path: "src/main.mbt",
    model_selector: "text.default",
    allowed_models: [],
    restricted_models: false,
    instruction: "Explain the selected code and suggest one focused test.",
    output_text: "",
    receipt: "",
    usage: {
      requests_used: 0,
      requests_limit: 0,
      input_units: 0,
      output_units: 0,
      accelerator_ms: 0L,
    },
    integrations: initial_integrations(locale),
    selected_editor: None,
    selected_integration: None,
    loading: false,
    success_message: None,
    error_message: None,
    draft_import_generation: 0L,
    draft_import_pending: false,
    draft_import_preview: None,
    draft_edit: None,
    draft_revision: 0L,
  }
}

///|
pub fn demo_state() -> WorkbenchState {
  let now = 2000000000000L
  {
    ..default_state(now),
    lease: Some({
      version: @workspace.contract_version,
      lease_id: "lease-demo-01",
      tenant_ref: "tenant-opaque-demo",
      subject_ref: "subject-opaque-demo",
      access: Developer,
      limits: {
        max_active_sessions: 2,
        max_session_duration_ms: 28800000L,
        capabilities: [
          {
            capability: TextGenerate,
            max_concurrent_requests: 2,
            max_requests_per_hour: 200,
            max_input_units_per_request: 32768,
            max_output_units_per_request: 8192,
          },
        ],
      },
      starts_unix_ms: now - 3600000L,
      expires_unix_ms: now + 21600000L,
      state: Active,
      policy_receipt: "policy-demo-01",
    }),
    model_selector: "text.default",
    allowed_models: ["text.default"],
    restricted_models: false,
    usage: {
      requests_used: 42,
      requests_limit: 200,
      input_units: 1280,
      output_units: 640,
      accelerator_ms: 18420L,
    },
  }
}

///|
pub fn lease_ready(state : WorkbenchState) -> Bool {
  match state.lease {
    Some(lease) =>
      lease.state == Active &&
      state.now_unix_ms >= lease.starts_unix_ms &&
      state.now_unix_ms < lease.expires_unix_ms &&
      @workspace.capability_limit(lease, TextGenerate) is Some(_)
    None => false
  }
}

///|
pub fn can_send(state : WorkbenchState) -> Bool {
  lease_ready(state) &&
  active_file(state) is Some(_) &&
  state.model_selector != "" &&
  @workspace.valid_identifier(state.model_selector) &&
  (
    !state.restricted_models ||
    state.allowed_models.contains(state.model_selector)
  ) &&
  state.instruction.trim() != "" &&
  state.instruction.length() <= 4096 &&
  state.draft_edit is None &&
  !state.loading
}

///|
pub fn active_file(state : WorkbenchState) -> DraftFile? {
  for file in state.files {
    if file.path == state.active_path {
      return Some(file)
    }
  }
  None
}

///|
pub fn WorkbenchState::update(
  self : WorkbenchState,
  message : WorkbenchMessage,
) -> WorkbenchState {
  match message {
    NewDraft
    | DuplicateDraft
    | RenameDraft
    | DraftNameChanged(_)
    | DraftLanguageChanged(_)
    | SaveDraft
    | CancelDraftEdit
    | DraftChanged(_) => update_draft_management(self, message)
    ReadDraftFile | DraftFileRead(_, _) | CancelDraftImport | ReplaceDrafts =>
      update_draft_import(self, message)
    ExportDrafts | CopyDiagnostic(_) => self
    LocaleChanged(locale) =>
      {
        ..self,
        locale,
        integrations: [
          for integration in self.integrations => {
            {
              ..integration,
              description: integration_description(locale, integration.provider),
            }
          }
        ],
        success_message: None,
        error_message: None,
      }
    SelectFile(path) =>
      if self.files.any(file => file.path == path) {
        {
          ..(if path == self.active_path {
            cancel_draft_import(self)
          } else {
            draft_input_changed(cancel_draft_import(self))
          }),
          active_path: path,
          draft_edit: None,
          error_message: None,
        }
      } else {
        {
          ..self,
          error_message: Some(
            static_message(self.locale, ThatBrowserDraftIsUnavailable),
          ),
        }
      }
    ModelChanged(value) =>
      if value == self.model_selector {
        self
      } else {
        { ..draft_input_changed(self), model_selector: value, }
      }
    InstructionChanged(value) =>
      if value == self.instruction {
        self
      } else {
        { ..draft_input_changed(self), instruction: value, }
      }
    SendRequest =>
      if can_send(self) {
        {
          ..cancel_draft_import(self),
          loading: true,
          // This context also distinguishes consecutive workload commands.
          draft_import_generation: self.draft_import_generation + 1L,
          draft_edit: None,
          output_text: "",
          receipt: "",
          success_message: None,
          error_message: None,
        }
      } else {
        {
          ..self,
          error_message: Some(
            static_message(self.locale, AnActiveTextGenerationLeaseModel),
          ),
        }
      }
    SelectEditor(editor) =>
      {
        ..cancel_draft_import(self),
        selected_editor: Some(editor),
        draft_edit: None,
        selected_integration: None,
        error_message: None,
      }
    SelectIntegration(provider) =>
      {
        ..cancel_draft_import(self),
        selected_editor: None,
        draft_edit: None,
        selected_integration: Some(provider),
        error_message: None,
      }
    ClearNotice =>
      {
        ..self,
        selected_editor: None,
        selected_integration: None,
        success_message: None,
        error_message: None,
      }
  }
}

///|
fn command(
  emit : @rabbita.Emit[WorkbenchMessage]?,
  message : WorkbenchMessage,
) -> @rabbita.Cmd {
  match emit {
    Some(send) => send(message)
    None => @rabbita.none
  }
}

///|
fn text_command(
  emit : @rabbita.Emit[WorkbenchMessage]?,
  wrap : (String) -> WorkbenchMessage,
) -> @rabbita.Emit[String] {
  match emit {
    Some(send) => send.map(wrap)
    None => Emit(_ => @rabbita.none)
  }
}

///|
fn provider_label(
  locale : @i18n.Locale,
  provider : @workspace.IntegrationProvider,
) -> String {
  match provider {
    CodeBuddy => "CodeBuddy"
    WorkBuddy => "WorkBuddy"
    Trae => "Trae"
    Qoder => "Qoder"
    Generic => static_message(locale, GenericClient)
  }
}

///|
fn provider_mark(provider : @workspace.IntegrationProvider) -> String {
  match provider {
    CodeBuddy => "CB"
    WorkBuddy => "WB"
    Trae => "TR"
    Qoder => "QD"
    Generic => "GC"
  }
}

///|
fn editor_label(editor : @workspace.EditorConnectionKind) -> String {
  match editor {
    WebIde => "Web IDE"
    VSCode => "VS Code"
  }
}

///|
fn connection_label(
  locale : @i18n.Locale,
  state : @workspace.ConnectionState,
) -> String {
  match state {
    Pending => static_message(locale, Pending)
    Connecting => static_message(locale, Connecting)
    Connected => static_message(locale, Connected)
    Disconnected => static_message(locale, ClientSideHandoff)
    Failed => static_message(locale, NeedsAttention)
    Revoked => static_message(locale, Revoked)
  }
}

///|
fn lease_is_denied(state : WorkbenchState) -> Bool {
  visible_lease_state(state) is Some(Expired | Revoked)
}

///|
fn visible_lease_state(
  state : WorkbenchState,
) -> @workspace.WorkspaceLeaseState? {
  state.lease.map(lease => {
    if lease.state == Active && state.now_unix_ms >= lease.expires_unix_ms {
      Expired
    } else {
      lease.state
    }
  })
}

///|
fn access_status_label(state : WorkbenchState) -> String {
  if lease_ready(state) {
    static_message(state.locale, WorkspaceReady)
  } else {
    match visible_lease_state(state) {
      Some(lease_state) =>
        match lease_state {
          Expired => static_message(state.locale, LeaseExpired)
          Revoked => static_message(state.locale, LeaseRevoked)
          Suspended => static_message(state.locale, LeaseSuspended)
          Requested => static_message(state.locale, ApprovalPending)
          Active => static_message(state.locale, AccessRequired)
        }
      None => static_message(state.locale, AccessRequired)
    }
  }
}

///|
fn lease_gate(
  state : WorkbenchState,
  emit : @rabbita.Emit[WorkbenchMessage]?,
) -> @rabbita.Html {
  let gate_message = match visible_lease_state(state) {
    Some(lease_state) =>
      match lease_state {
        Expired => static_message(state.locale, ThisCapacityLeaseHasExpiredAsk)
        Revoked => static_message(state.locale, ThisCapacityLeaseWasRevokedAnd)
        Suspended =>
          static_message(state.locale, ThisCapacityLeaseIsSuspendedNew)
        Requested =>
          static_message(state.locale, ThisCapacityLeaseIsAwaitingApproval)
        Active => static_message(state.locale, TheActiveLeaseIsOutsideIts)
      }
    None =>
      if state.restricted_models {
        @i18n.copy(
          state.locale,
          "Use your company account to check access.",
          "使用企业账号检查工作区权限。",
        )
      } else {
        static_message(state.locale, ConnectWithAScopedInferenceToken)
      }
  }
  @html.main_(id="main", class="entry-gate", [
    @html.div(class="gate-copy", [
      @html.h1(static_message(state.locale, YourWorkspaceIsNotReady)),
      if state.restricted_models && state.error_message is Some(_) {
        @html.nothing
      } else {
        @html.p(class="gate-lede", gate_message)
      },
      @html.a(
        class="primary-action",
        href="/user/",
        target?=if state.restricted_models { Some(Blank) } else { None },
        rel?=if state.restricted_models {
          Some("noopener noreferrer")
        } else {
          None
        },
        @i18n.copy(state.locale, "Open customer portal", "前往用户门户"),
      ),
      if state.draft_revision > 0 && !state.files.is_empty() {
        @html.div(class="blocked-draft-export", [
          @html.button(
            type_="button",
            class="secondary-action",
            on_click=command(emit, ExportDrafts),
            message_text(state.locale, ExportDraftsLabel),
          ),
          @html.p(message_text(state.locale, LocalDraftWarning)),
        ])
      } else {
        @html.nothing
      },
      if state.restricted_models {
        @html.details(class="gate-steps", [
          @html.summary(
            @i18n.copy(
              state.locale,
              "Access requirements",
              "查看开通条件",
            ),
          ),
          @html.p(
            @i18n.copy(
              state.locale,
              "Developer access and an active workspace lease are required.",
              "需要企业开发者权限和有效的工作区租约。",
            ),
          ),
        ])
      } else {
        @html.details(class="gate-steps", [
          @html.summary(
            @i18n.copy(
              state.locale,
              "Access requirements",
              "查看开通条件",
            ),
          ),
          @html.div(class="gate-step", [
            @html.span(class="step-number", "01"),
            @html.div([
              @html.strong(static_message(state.locale, VerifyIdentity)),
              @html.span(
                static_message(state.locale, LoadAnOpaqueSubjectThroughTrusted),
              ),
            ]),
          ]),
          @html.div(class="gate-step", [
            @html.span(class="step-number", "02"),
            @html.div([
              @html.strong(static_message(state.locale, CheckCapacity)),
              @html.span(
                static_message(state.locale, ConfirmAScopedTimeBoundedLease),
              ),
            ]),
          ]),
          @html.div(class="gate-step", [
            @html.span(class="step-number", "03"),
            @html.div([
              @html.strong(static_message(state.locale, StartBuilding)),
              @html.span(
                static_message(state.locale, OpenTheLocalEditorAndGeneric),
              ),
            ]),
          ]),
          @html.p(class="boundary-note gate-boundary", [
            @html.strong(static_message(state.locale, TrustBoundary)),
            @html.span(static_message(state.locale, ALeaseNeverGrantsADgx)),
          ]),
        ])
      },
    ]),
  ])
}

///|
fn locale_control(
  state : WorkbenchState,
  emit : @rabbita.Emit[WorkbenchMessage]?,
) -> @rabbita.Html {
  let english = @i18n.default_locale()
  let chinese = english.alternate()
  @html.div(class="locale-control", [
    @html.label(for_="workbench-locale", static_message(state.locale, Language)),
    @html.select(
      id="workbench-locale",
      on_change=text_command(emit, value => {
        LocaleChanged(@i18n.parse_locale(value))
      }),
      attrs=@html.Attrs::build().aria_label(
        static_message(state.locale, InterfaceLanguage),
      ),
      [
        @html.option(
          value=english.storage_value(),
          selected=state.locale == english,
          english.label(),
        ),
        @html.option(
          value=chinese.storage_value(),
          selected=state.locale == chinese,
          chinese.label(),
        ),
      ],
    ),
  ])
}

///|
fn topbar(
  state : WorkbenchState,
  emit : @rabbita.Emit[WorkbenchMessage]?,
) -> @rabbita.Html {
  let lease_copy = match state.lease {
    Some(lease) => {
      let remaining_ms = (lease.expires_unix_ms - state.now_unix_ms).max(0L)
      let minutes = (remaining_ms + 59999L) / 60000L
      lease_remaining_message(state.locale, lease.lease_id, minutes)
    }
    None => static_message(state.locale, AuthorizationNotLoaded)
  }
  @html.header(class="topbar", [
    @html.div(class="brand", [
      @html.span(
        class="product-mark",
        style=[
          "overflow: hidden", "flex-shrink: 0", "width: 3.5rem", "height: 3.5rem",
        ],
        [
          @html.img(src="/user/assets/platform-logo-light.png", alt="", style=[
            "display: block", "width: 100%", "height: 100%", "object-fit: contain",
            "transform: scale(1.22)", "transform-origin: center",
          ]),
        ],
      ),
      @html.div(class="brand-copy", [
        @html.strong(static_message(state.locale, Workbench)),
        @html.span(
          class="secondary",
          static_message(state.locale, LocalDraftsProviderNeutralModels),
        ),
      ]),
    ]),
    @html.div(class="readiness", [
      locale_control(state, emit),
      @html.span(
        class=if lease_ready(state) {
          "status-pill is-ready"
        } else if lease_is_denied(state) {
          "status-pill is-danger"
        } else {
          "status-pill is-blocked"
        },
        access_status_label(state),
      ),
      @html.div(class="lease-meta", [
        @html.span(
          class="secondary",
          static_message(state.locale, CapacityLease),
        ),
        @html.strong(class="mono", lease_copy),
        if state.lease is Some(lease) {
          @html.button(
            type_="button",
            class="secondary-action",
            on_click=command(emit, CopyDiagnostic(lease.lease_id)),
            static_message(state.locale, CopyLeaseId),
          )
        } else {
          @html.nothing
        },
      ]),
    ]),
  ])
}

///|
fn file_tree(
  state : WorkbenchState,
  emit : @rabbita.Emit[WorkbenchMessage]?,
) -> @rabbita.Html {
  @html.aside(
    class="file-panel",
    attrs=@html.Attrs::build().aria_label(
      static_message(state.locale, ProjectDrafts),
    ),
    [
      @html.div(class="panel-title", [
        @html.div([
          @html.p(class="panel-kicker", static_message(state.locale, Explorer)),
          @html.h2(static_message(state.locale, ProjectDrafts)),
        ]),
        @html.span(
          class="count-badge mono",
          local_drafts_message(state.locale, state.files.length()),
        ),
      ]),
      if state.files.length() == 0 {
        @html.p(
          class="empty-state",
          static_message(state.locale, NoBrowserLocalDraftFilesAdd),
        )
      } else {
        @html.ul(
          class="file-list",
          [
            for file in state.files => {
              @html.li(
                @html.button(
                  type_="button",
                  class=if file.path == state.active_path {
                    "file active"
                  } else {
                    "file"
                  },
                  attrs=@html.Attrs::build().aria_current(
                    if file.path == state.active_path {
                      "page"
                    } else {
                      "false"
                    },
                  ),
                  on_click=command(emit, SelectFile(file.path)),
                  [
                    @html.span(class="file-path", file.path),
                    @html.small(file.language),
                  ],
                ),
              )
            }
          ],
        )
      },
      draft_management_view(state, emit),
      @html.p(class="boundary-note compact", [
        @html.strong(static_message(state.locale, BrowserLocalOnly)),
        @html.span(
          static_message(state.locale, NoRepositoryCredentialIdeAgentShell),
        ),
      ]),
      @html.p(
        class="privacy-copy",
        message_text(state.locale, LocalDraftWarning),
      ),
      @html.button(
        type_="button",
        class="secondary-action",
        disabled=state.files.is_empty(),
        on_click=command(emit, ExportDrafts),
        message_text(state.locale, ExportDraftsLabel),
      ),
      draft_import_view(state, emit),
    ],
  )
}

///|
fn editor(
  state : WorkbenchState,
  emit : @rabbita.Emit[WorkbenchMessage]?,
) -> @rabbita.Html {
  match active_file(state) {
    None =>
      @html.section(class="editor-panel empty-state", [
        @html.h2(static_message(state.locale, SelectADraft)),
        @html.p(static_message(state.locale, ChooseABrowserLocalFileTo)),
      ])
    Some(file) =>
      @html.section(
        class="editor-panel",
        attrs=@html.Attrs::build().aria_labelledby("editor-title"),
        [
          @html.div(class="editor-tabs", [
            @html.div(class="active-tab", [
              @html.span(class="tab-indicator", ""),
              @html.h2(id="editor-title", file.path),
            ]),
            @html.div(class="editor-meta", [
              @html.span(
                class="draft-state",
                static_message(state.locale, BrowserDraft),
              ),
              @html.span(class="mono secondary", file.language),
            ]),
          ]),
          @html.label(
            for_="code-editor",
            static_message(state.locale, CodeEditor),
          ),
          @html.textarea(
            id="code-editor",
            class="code-editor",
            rows=22,
            value=file.content,
            attrs=@html.Attrs::build().spellcheck(false),
            on_input=text_command(emit, value => DraftChanged(value)),
            "",
          ),
          @html.div(class="editor-statusbar", [
            @html.span(static_message(state.locale, LocalEditing)),
            @html.span(
              class="mono",
              static_message(state.locale, ManagedNodeMountsNone),
            ),
          ]),
        ],
      )
  }
}

///|
fn output_view(
  state : WorkbenchState,
  emit : @rabbita.Emit[WorkbenchMessage]?,
) -> @rabbita.Html {
  @html.section(
    class="output-view",
    attrs=@html.Attrs::build().aria_labelledby("output-title"),
    [
      @html.div(class="panel-title", [
        @html.div([
          @html.p(class="panel-kicker", static_message(state.locale, Result)),
          @html.h3(
            id="output-title",
            static_message(state.locale, NormalizedOutput),
          ),
        ]),
        if state.receipt == "" {
          @html.span(
            class="secondary",
            static_message(state.locale, AwaitingRequest),
          )
        } else {
          @html.div([
            @html.span(class="receipt-chip mono", state.receipt),
            @html.button(
              type_="button",
              class="secondary-action",
              on_click=command(emit, CopyDiagnostic(state.receipt)),
              message_text(state.locale, CopyReceipt),
            ),
          ])
        },
      ]),
      if state.loading {
        @html.p(
          class="loading-state",
          attrs=@html.Attrs::build()
            .role("status")
            .aria_live("polite")
            .aria_busy("true"),
          static_message(state.locale, SendingCanonicalWorkload),
        )
      } else if state.output_text == "" {
        @html.p(
          class="empty-state compact",
          static_message(state.locale, RunTheSelectedDraftToInspect),
        )
      } else {
        @html.pre(state.output_text)
      },
    ],
  )
}

///|
fn run_panel(
  state : WorkbenchState,
  emit : @rabbita.Emit[WorkbenchMessage]?,
) -> @rabbita.Html {
  @html.aside(
    class="run-panel",
    attrs=@html.Attrs::build().aria_label(
      static_message(state.locale, ModelRequest),
    ),
    [
      @html.div(class="panel-title", [
        @html.div([
          @html.p(class="panel-kicker", static_message(state.locale, ModelTool)),
          @html.h2(static_message(state.locale, RunWithLunanexa)),
        ]),
        @html.span(
          class=if lease_ready(state) {
            "mini-status is-ready"
          } else if lease_is_denied(state) {
            "mini-status is-danger"
          } else {
            "mini-status is-blocked"
          },
          if lease_ready(state) {
            static_message(state.locale, LeaseActive)
          } else {
            access_status_label(state)
          },
        ),
      ]),
      @html.label(
        for_="model-selector",
        static_message(state.locale, ModelAlias),
      ),
      @html.select(
        id="model-selector",
        disabled=state.loading || state.allowed_models.is_empty(),
        on_change=text_command(emit, value => ModelChanged(value)),
        [
          if !state.allowed_models.contains(state.model_selector) {
            @html.option(
              value="",
              selected=true,
              disabled=true,
              message_text(state.locale, SelectAuthorizedModel),
            )
          } else {
            @html.text("")
          },
          ..[
            for model_name in state.allowed_models => {
              @html.option(
                value=model_name,
                selected=model_name == state.model_selector,
                model_name,
              )
            }
          ],
        ],
      ),
      if state.restricted_models {
        @html.nothing
      } else {
        @html.details([
          @html.summary(message_text(state.locale, AdvancedModel)),
          @html.label(
            for_="manual-model-selector",
            static_message(state.locale, ModelAlias),
          ),
          @html.input(
            id="manual-model-selector",
            value=state.model_selector,
            attrs=@html.Attrs::build().disabled(state.loading),
            on_input=text_command(emit, value => ModelChanged(value)),
          ),
        ])
      },
      if state.restricted_models {
        @html.nothing
      } else {
        @html.p(
          id="model-selector-help",
          class="privacy-copy",
          static_message(state.locale, ChooseAnAuthorizedAliasManualInput),
        )
      },
      @html.label(for_="instruction", static_message(state.locale, Instruction)),
      if state.lease is Some(lease) &&
        @workspace.capability_limit(lease, TextGenerate) is Some(limit) {
        @html.p(
          class="privacy-copy",
          @i18n.copy(
            state.locale,
            "Output ceiling: \{limit.max_output_units_per_request} tokens. Refresh the connection after an administrator changes it.",
            "单次输出上限：\{limit.max_output_units_per_request} tokens。管理员调整后，请刷新连接以获取最新设置。",
          ),
        )
      } else {
        @html.nothing
      },
      @html.textarea(
        id="instruction",
        rows=6,
        maxlength=4096,
        value=state.instruction,
        disabled=state.loading,
        on_input=text_command(emit, value => InstructionChanged(value)),
        "",
      ),
      @html.button(
        type_="button",
        class="primary-action",
        disabled=!can_send(state),
        on_click=command(emit, SendRequest),
        if state.loading {
          static_message(state.locale, Sending)
        } else {
          static_message(state.locale, SendRequest)
        },
      ),
      @html.p(
        class="privacy-copy request-policy",
        static_message(state.locale, EphemeralNoCacheNoTrainingReuse),
      ),
      @html.details(class="usage", [
        @html.summary(static_message(state.locale, SessionUsage)),
        @html.div(class="usage-heading", [
          @html.h3(static_message(state.locale, SessionUsage)),
          @html.strong(
            class="mono",
            if state.usage.requests_limit == 0 {
              @i18n.copy(
                state.locale,
                "\{state.usage.requests_used} / Unlimited",
                "\{state.usage.requests_used} / 不限",
              )
            } else {
              "\{state.usage.requests_used}/\{state.usage.requests_limit}"
            },
          ),
        ]),
        if state.usage.requests_limit > 0 {
          @html.progress(
            value=state.usage.requests_used,
            max=state.usage.requests_limit.max(1),
            static_message(state.locale, RequestQuota),
          )
        } else {
          @html.nothing
        },
        @html.div(class="usage-stats", [
          @html.div([
            @html.strong(class="mono", "\{state.usage.input_units}"),
            @html.span(static_message(state.locale, InputUnits)),
          ]),
          @html.div([
            @html.strong(class="mono", "\{state.usage.output_units}"),
            @html.span(static_message(state.locale, OutputUnits)),
          ]),
          @html.div([
            @html.strong(class="mono", "\{state.usage.accelerator_ms}"),
            @html.span(static_message(state.locale, AcceleratorMs)),
          ]),
        ]),
        @html.p(
          class="privacy-copy",
          static_message(state.locale, ObservedInThisBrowserPageAuthoritative),
        ),
      ]),
    ],
  )
}

///|
fn integrations(
  state : WorkbenchState,
  emit : @rabbita.Emit[WorkbenchMessage]?,
) -> @rabbita.Html {
  let selected_client = match
    (state.selected_editor, state.selected_integration) {
    (Some(editor), _) => Some(editor_label(editor))
    (_, Some(provider)) => Some(provider_label(state.locale, provider))
    _ => None
  }
  let cards = [
    @html.article(class="integration-card featured", [
      @html.div(class="integration-heading", [
        @html.span(class="integration-mark", "VS"),
        @html.div([
          @html.strong("VS Code"),
          @html.span(
            class="secondary",
            static_message(state.locale, ClientSideExtension),
          ),
        ]),
      ]),
      @html.p(static_message(state.locale, OpenTheSameScopedProviderContract)),
      @html.button(
        type_="button",
        disabled=!lease_ready(state),
        on_click=command(emit, SelectEditor(VSCode)),
        static_message(state.locale, PrepareVsCodeHandoff),
      ),
    ]),
  ]
  for integration in state.integrations {
    cards.push(
      @html.article(class="integration-card", [
        @html.div(class="integration-heading", [
          @html.span(
            class="integration-mark",
            provider_mark(integration.provider),
          ),
          @html.div([
            @html.strong(provider_label(state.locale, integration.provider)),
            @html.span(
              class="secondary",
              connection_label(state.locale, integration.state),
            ),
          ]),
        ]),
        @html.p(integration.description),
        @html.button(
          type_="button",
          disabled=!lease_ready(state),
          on_click=command(emit, SelectIntegration(integration.provider)),
          static_message(state.locale, PrepareClientHandoff),
        ),
      ]),
    )
  }
  @html.section(
    class="integrations",
    attrs=@html.Attrs::build().aria_labelledby("integrations-title"),
    [
      @html.div(class="section-heading", [
        @html.div([
          @html.p(
            class="eyebrow",
            static_message(state.locale, ClientIntegrations),
          ),
          @html.h2(
            id="integrations-title",
            static_message(state.locale, ContinueInYourPreferredClient),
          ),
        ]),
        @html.p(
          class="secondary",
          static_message(state.locale, VsCodeCodebuddyWorkbuddyTraeAnd),
        ),
      ]),
      @html.div(class="integration-grid", cards),
      match selected_client {
        Some(client) =>
          @html.div(class="notice", [
            @html.p(
              attrs=@html.Attrs::build().role("status").aria_live("polite"),
              client_setup_message(state.locale, client),
            ),
            @html.a(
              href="/docs/?page=developer-workbench#external-editors",
              @i18n.copy(state.locale, "Open setup guide", "打开配置指南"),
            ),
          ])
        None => @html.nothing
      },
    ],
  )
}

///|
fn workbench_view(
  state : WorkbenchState,
  emit : @rabbita.Emit[WorkbenchMessage]?,
) -> @rabbita.Html {
  let ready = lease_ready(state) || state.loading
  @html.div(
    class=if ready {
      "workbench-shell workspace-ready"
    } else {
      "workbench-shell workspace-blocked"
    },
    [
      @html.style_tag(
        (
          #|:root{color-scheme:dark;--bg:#070b11;--chrome:#0b111b;--panel:#101824;--panel-raised:#151f2d;--panel-soft:#192536;--editor:#090f18;--ink:#f4f7fb;--muted:#91a0b7;--muted-strong:#bdc7d5;--line:#253248;--line-strong:#33445f;--accent:#75e6b6;--accent-strong:#37c98e;--accent-ink:#06261a;--accent-soft:rgba(117,230,182,.1);--warning:#f1c478;--warning-soft:rgba(241,196,120,.11);--danger:#ff9aab;--danger-soft:rgba(255,154,171,.1);--focus:#9ac1ff;--shadow:0 24px 70px rgba(0,0,0,.34)}
          #|*{box-sizing:border-box}
          #|html{background:var(--bg)}
          #|body{min-width:20rem;margin:0;background:var(--bg);color:var(--ink);font-family:ui-sans-serif,-apple-system,BlinkMacSystemFont,"Segoe UI","PingFang SC","Microsoft YaHei","Noto Sans CJK SC",sans-serif;text-rendering:optimizeLegibility}
          #|button,input,select,textarea{font:inherit}
          #|button{min-height:2.75rem;padding:.55rem .8rem;border:1px solid var(--line-strong);border-radius:.55rem;background:var(--panel-raised);color:var(--ink);font-weight:650;cursor:pointer;transition:border-color .16s ease,background-color .16s ease,color .16s ease}
          #|button:hover:not(:disabled){border-color:#4a6080;background:var(--panel-soft)}
          #|button:disabled{cursor:not-allowed;opacity:.46}
          #|button:focus-visible,input:focus-visible,select:focus-visible,textarea:focus-visible,.skip-link:focus{outline:3px solid var(--focus);outline-offset:2px}
          #|::selection{background:rgba(137,174,251,.28)}
          #|.sr-only,.skip-link,.editor-panel>label{position:absolute;left:-9999px}
          #|.skip-link:focus{left:1rem;top:1rem;z-index:50;padding:.7rem .9rem;border:1px solid var(--focus);border-radius:.5rem;background:var(--panel-raised);color:var(--ink)}
          #|.workbench-shell{min-height:100vh;background:radial-gradient(circle at 50% -20%,rgba(83,111,157,.12),transparent 33rem),var(--bg)}
          #|.topbar{position:sticky;top:0;z-index:12;min-height:4.25rem;padding:.65rem 1rem;display:flex;align-items:center;justify-content:space-between;gap:1rem;border-bottom:1px solid var(--line);background:rgba(11,17,27,.96);box-shadow:0 8px 28px rgba(0,0,0,.16)}
          #|.topbar>div{display:flex;align-items:center}
          #|.brand{gap:.75rem}
          #|.brand-copy strong,.brand-copy span,.readiness span{display:block}
          #|.brand-copy strong{font-size:.92rem;letter-spacing:-.01em}
          #|.product-mark{display:grid!important;place-items:center;width:2.55rem;height:2.55rem;border:1px solid rgba(117,230,182,.5);border-radius:.7rem;background:linear-gradient(145deg,rgba(117,230,182,.16),rgba(137,174,251,.08));color:var(--accent);font-size:.8rem;font-weight:850;letter-spacing:.06em;box-shadow:inset 0 1px rgba(255,255,255,.08)}
          #|.secondary{color:var(--muted);font-size:.78rem}
          #|.mono{font-family:ui-monospace,SFMono-Regular,Menlo,Monaco,Consolas,monospace}
          #|.readiness{justify-content:flex-end;gap:.8rem;flex-wrap:wrap}
          #|.locale-control{display:flex;align-items:center;gap:.45rem}
          #|.locale-control label{color:var(--muted);font-size:.7rem;font-weight:700}
          #|.locale-control select{min-height:2.75rem;padding:.45rem 1.85rem .45rem .65rem;border:1px solid var(--line-strong);border-radius:.55rem;background:var(--panel-raised);color:var(--ink);font-size:.75rem;font-weight:700;cursor:pointer}
          #|.status-pill,.mini-status{display:inline-flex!important;align-items:center;gap:.42rem;white-space:nowrap;border:1px solid;border-radius:999px;font-size:.72rem;font-weight:800;letter-spacing:.01em}
          #|.status-pill{min-height:2rem;padding:.35rem .68rem}
          #|.status-pill:before,.mini-status:before{content:"";width:.46rem;height:.46rem;border-radius:50%;background:currentColor}
          #|.is-ready{border-color:rgba(117,230,182,.36);background:var(--accent-soft);color:var(--accent)}
          #|.is-blocked{border-color:rgba(241,196,120,.4);background:var(--warning-soft);color:var(--warning)}
          #|.is-danger{border-color:rgba(255,154,171,.4);background:var(--danger-soft);color:var(--danger)}
          #|.lease-meta{min-width:13rem;padding-left:.8rem;border-left:1px solid var(--line)}
          #|.lease-meta span,.lease-meta strong{display:block}
          #|.lease-meta strong{max-width:100%;margin-top:.16rem;color:var(--muted-strong);font-size:.72rem;font-weight:600;overflow-wrap:anywhere}
          #|.workspace-main{min-height:calc(100vh - 4.25rem)}
          #|.workspace-grid{display:grid;grid-template-columns:14.5rem minmax(28rem,1fr) 21rem;min-height:43rem;border-bottom:1px solid var(--line)}
          #|.file-panel,.run-panel,.editor-panel,.editor-stack{min-width:0}
          #|.file-panel,.run-panel{background:var(--panel)}
          #|.file-panel{display:flex;flex-direction:column;padding:.8rem;border-right:1px solid var(--line)}
          #|.run-panel{padding:1rem;border-left:1px solid var(--line)}
          #|.editor-stack{display:grid;grid-template-rows:minmax(31rem,1fr) minmax(11rem,auto);background:var(--editor)}
          #|.editor-panel{display:flex;min-height:0;flex-direction:column;background:var(--editor)}
          #|.panel-title,.editor-tabs{display:flex;align-items:center;justify-content:space-between;gap:.75rem}
          #|.panel-title{padding:.2rem 0 .85rem}
          #|.panel-title h2,.panel-title h3,.editor-tabs h2{margin:0;color:var(--ink);font-size:.84rem;line-height:1.3}
          #|.panel-kicker{margin:0 0 .28rem;color:var(--muted);font-size:.62rem;font-weight:850;letter-spacing:.13em}
          #|.count-badge,.receipt-chip{padding:.28rem .45rem;border:1px solid var(--line);border-radius:.35rem;background:rgba(255,255,255,.025);color:var(--muted);font-size:.62rem}
          #|.editor-tabs{min-height:3.15rem;padding:.55rem .85rem;border-bottom:1px solid var(--line);background:var(--chrome)}
          #|.active-tab,.editor-meta{display:flex;align-items:center;gap:.55rem}
          #|.tab-indicator{width:.5rem;height:.5rem;border-radius:50%;background:var(--accent)}
          #|.draft-state{padding:.2rem .42rem;border:1px solid var(--line);border-radius:.35rem;color:var(--muted-strong);font-size:.65rem;font-weight:700}
          #|.file-list{list-style:none;margin:0;padding:0}
          #|.file-list li{margin:.15rem 0}
          #|.file{position:relative;width:100%;min-height:3rem;padding:.48rem .6rem .48rem 1rem;text-align:left;border:1px solid transparent;border-radius:.5rem;background:transparent;color:var(--muted)}
          #|.file:before{content:"";position:absolute;left:.15rem;top:.62rem;bottom:.62rem;width:2px;border-radius:2px;background:transparent}
          #|.file span,.file small{display:block}
          #|.file-path{overflow:hidden;color:inherit;font-size:.78rem;font-weight:650;text-overflow:ellipsis;white-space:nowrap}
          #|.file small{margin-top:.18rem;color:#718096;font-size:.66rem}
          #|.file.active,.file:hover{border-color:var(--line);background:var(--panel-raised);color:var(--ink)}
          #|.file.active:before{background:var(--accent)}
          #|.file-panel .boundary-note{margin-top:auto}
          #|.draft-import{margin-top:1rem;padding-top:1rem;border-top:1px solid var(--line);overflow-wrap:anywhere;font-size:.75rem}
          #|.draft-management{margin-top:.8rem;font-size:.75rem;overflow-wrap:anywhere}.draft-actions{display:flex;flex-wrap:wrap;gap:.35rem}.draft-actions button{flex:1;font-size:.7rem}.draft-form{margin-top:.6rem;padding:.6rem;border:1px solid var(--line);border-radius:.5rem}.draft-form label{display:block;margin:.6rem 0 .3rem}.draft-form input{width:100%;min-width:0;padding:.5rem;border:1px solid var(--line-strong);border-radius:.4rem;background:var(--editor);color:var(--ink)}.draft-form h3{margin:.2rem 0;font-size:.8rem}.draft-form .error-state{margin:.5rem 0}
          #|.draft-import label{display:block;font-weight:700;margin-bottom:.5rem}
          #|.draft-import input{width:100%;min-width:0;font-size:.7rem}
          #|.draft-import-preview{margin:.6rem 0;padding:.5rem;border:1px solid var(--line);border-radius:.5rem}
          #|.draft-import-preview h3{font-size:.8rem}
          #|.draft-import-preview details{margin:.5rem 0}
          #|.draft-import-preview summary{cursor:pointer}
          #|.draft-import-content{max-height:12rem;overflow:auto;white-space:pre-wrap;overflow-wrap:anywhere;background:var(--editor);padding:.5rem}
          #|.code-editor{display:block;width:100%;min-height:31rem;flex:1;margin:0;padding:1.2rem 1.35rem;border:0;resize:none;background:linear-gradient(90deg,rgba(255,255,255,.018) 0,rgba(255,255,255,.018) 3.25rem,transparent 3.25rem),var(--editor);color:#e4ebf5;caret-color:var(--accent);font:13.5px/1.72 ui-monospace,SFMono-Regular,Menlo,Monaco,Consolas,monospace;tab-size:2}
          #|.editor-statusbar{min-height:1.8rem;padding:.35rem .85rem;display:flex;align-items:center;justify-content:space-between;gap:1rem;border-top:1px solid var(--line);background:#0b131e;color:var(--muted);font-size:.64rem}
          #|.run-panel label{display:block;margin:.85rem 0 .32rem;color:var(--muted-strong);font-size:.7rem;font-weight:750}
          #|.run-panel input,.run-panel select,.run-panel textarea{width:100%;padding:.65rem .7rem;border:1px solid var(--line-strong);border-radius:.55rem;background:#111c2a;color:var(--ink)}
          #|.run-panel input::placeholder,.run-panel textarea::placeholder{color:#65758e}
          #|.mini-status{padding:.26rem .48rem;font-size:.64rem}
          #|.primary-action{width:100%;margin-top:.85rem;border-color:var(--accent-strong);background:var(--accent);color:var(--accent-ink);font-weight:850;box-shadow:0 8px 24px rgba(55,201,142,.12)}
          #|.primary-action:hover:not(:disabled){border-color:#9cf0ca;background:#8cebc4}
          #|.privacy-copy{color:var(--muted);font-size:.7rem;line-height:1.5}
          #|.request-policy{padding:.55rem .65rem;border:1px solid var(--line);border-radius:.45rem;background:rgba(255,255,255,.018)}
          #|.usage{margin-top:1rem;padding-top:.9rem;border-top:1px solid var(--line)}
          #|.usage-heading{display:flex;align-items:center;justify-content:space-between;gap:1rem}
          #|.usage h3,.usage p{margin:.4rem 0}
          #|.usage h3{font-size:.78rem}
          #|.usage-heading strong{color:var(--muted-strong);font-size:.72rem}
          #|.usage progress{width:100%;height:.38rem;border:0;accent-color:var(--accent)}
          #|.usage-stats{display:grid;grid-template-columns:repeat(3,1fr);gap:.4rem;margin:.75rem 0}
          #|.usage-stats>div{min-width:0;padding:.48rem;border:1px solid var(--line);border-radius:.42rem;background:rgba(255,255,255,.018)}
          #|.usage-stats strong,.usage-stats span{display:block;overflow:hidden;text-overflow:ellipsis}
          #|.usage-stats strong{font-size:.7rem}
          #|.usage-stats span{margin-top:.18rem;color:var(--muted);font-size:.58rem}
          #|.output-view{min-width:0;padding:.8rem 1rem 1rem;border-top:1px solid var(--line);background:#0b131e}
          #|.output-view .panel-title{padding-bottom:.55rem}
          #|.output-view pre{max-height:18rem;overflow:auto;margin:.25rem 0 0;padding:.85rem;border:1px solid var(--line);border-radius:.5rem;background:var(--editor);white-space:pre-wrap;color:#dce6f3;font:12.5px/1.6 ui-monospace,SFMono-Regular,Menlo,monospace}
          #|.integrations{padding:1.75rem 1rem 2.5rem;border-top:1px solid var(--line);background:#0a1019}
          #|.section-heading{display:flex;align-items:end;justify-content:space-between;gap:2rem;max-width:88rem;margin:0 auto .8rem}
          #|.section-heading>p{max-width:42rem;margin:.2rem 0 .8rem;line-height:1.55}
          #|.eyebrow{margin:0 0 .3rem;color:var(--accent);font-size:.65rem;font-weight:850;letter-spacing:.14em}
          #|.section-heading h2{margin:.15rem 0 .4rem;font-size:1.1rem;letter-spacing:-.015em}
          #|.integration-grid{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:.65rem;max-width:88rem;margin:0 auto}
          #|.integration-card{display:flex;min-height:10rem;flex-direction:column;padding:.85rem;border:1px solid var(--line);border-radius:.65rem;background:var(--panel);box-shadow:inset 0 1px rgba(255,255,255,.025)}
          #|.integration-card.featured{border-color:rgba(117,230,182,.42);background:linear-gradient(140deg,rgba(117,230,182,.07),var(--panel) 55%)}
          #|.integration-heading{display:flex;align-items:center;gap:.65rem}
          #|.integration-heading strong,.integration-heading span{display:block}
          #|.integration-mark{display:grid!important;place-items:center;width:2rem;height:2rem;border:1px solid var(--line-strong);border-radius:.5rem;background:var(--editor);color:var(--muted-strong);font-size:.62rem;font-weight:850;letter-spacing:.05em}
          #|.integration-card p{flex:1;color:var(--muted);font-size:.77rem;line-height:1.5}
          #|.integration-card button{align-self:flex-start;min-height:2.35rem;font-size:.73rem}
          #|.notice,.error-state,.success-state,.boundary-note,.loading-state{padding:.72rem .8rem;border:1px solid var(--line);border-radius:.52rem;background:var(--panel-raised);font-size:.78rem;line-height:1.5}
          #|.notice{max-width:88rem;margin:1rem auto 0}
          #|.error-state{margin:1rem;border-color:rgba(255,154,171,.48);background:var(--danger-soft);color:var(--danger)}
          #|.success-state{margin:1rem;border-color:rgba(117,230,182,.42);background:var(--accent-soft);color:var(--accent)}
          #|.boundary-note{color:var(--muted)}
          #|.boundary-note strong,.boundary-note span{display:block}
          #|.boundary-note strong{margin-bottom:.25rem;color:var(--muted-strong);font-size:.7rem}
          #|.boundary-note.compact{margin-top:1rem;padding:.62rem}
          #|.empty-state{padding:1rem;color:var(--muted)}
          #|.empty-state.compact{padding:.65rem}
          #|.entry-gate{display:grid;grid-template-columns:minmax(0,1fr) 24rem;gap:3.5rem;max-width:76rem;margin:0 auto;padding:clamp(4rem,8vh,7rem) 2rem 4rem}
          #|.gate-copy{max-width:42rem}
          #|.entry-gate h1{max-width:11ch;margin:.35rem 0 1rem;font-size:clamp(2.5rem,5vw,4.8rem);line-height:.98;letter-spacing:-.055em}
          #|.gate-lede{max-width:37rem;margin:0;color:var(--muted-strong);font-size:1rem;line-height:1.7}
          #|.blocked-draft-export{margin-top:1rem;color:var(--muted);font-size:.78rem;line-height:1.5}
          #|.gate-steps{display:grid;gap:.55rem;margin:1.8rem 0}
          #|.gate-step{display:grid;grid-template-columns:2.4rem minmax(0,1fr);gap:.8rem;align-items:start;padding:.72rem 0;border-top:1px solid var(--line)}
          #|.step-number{display:grid;place-items:center;width:2rem;height:2rem;border:1px solid var(--line-strong);border-radius:.55rem;background:var(--panel);color:var(--accent);font:700 .64rem/1 ui-monospace,SFMono-Regular,Menlo,monospace}
          #|.gate-step strong,.gate-step span{display:block}
          #|.gate-step strong{font-size:.82rem}
          #|.gate-step div span{margin-top:.22rem;color:var(--muted);font-size:.75rem;line-height:1.45}
          #|.gate-boundary{margin-top:1rem;background:rgba(255,255,255,.018)}
          #|html[lang^="zh"] .eyebrow,html[lang^="zh"] .panel-kicker,html[lang^="zh"] .connection-kicker{letter-spacing:.03em;text-transform:none}
          #|@media(max-width:76rem){.workspace-grid{grid-template-columns:13rem minmax(24rem,1fr)}.run-panel{grid-column:1/-1;display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:0 1rem;border-top:1px solid var(--line);border-left:0}.run-panel>.panel-title,.run-panel>.primary-action,.run-panel>.request-policy,.run-panel>.usage{grid-column:1/-1}.integration-grid{grid-template-columns:repeat(2,minmax(0,1fr))}}
          #|@media(max-width:64rem){.entry-gate{display:block;max-width:44rem;padding-top:3rem}.gate-copy{max-width:none}}
          #|@media(max-width:48rem){.topbar,.section-heading{align-items:flex-start;flex-direction:column}.topbar{position:relative}.readiness{width:100%;justify-content:space-between}.lease-meta{min-width:0}.workspace-grid{display:block}.file-panel,.run-panel{border:0;border-bottom:1px solid var(--line)}.run-panel{display:block}.editor-stack{display:block}.code-editor{min-height:25rem;resize:vertical}.integration-grid{grid-template-columns:1fr}.integrations{padding:1.25rem .7rem 2rem}.entry-gate{padding:2.5rem 1rem}.entry-gate h1{font-size:clamp(2.4rem,13vw,3.6rem)}.editor-statusbar{align-items:flex-start;flex-direction:column;gap:.2rem}.usage-stats{grid-template-columns:1fr}}
          #|@media(max-width:30rem){.brand-copy .secondary,.lease-meta .secondary{display:none}.readiness{align-items:flex-start;flex-direction:column}.lease-meta{padding-left:0;border-left:0}.editor-meta .draft-state{display:none}}
          #|@media(prefers-reduced-motion:reduce){*{scroll-behavior:auto!important;transition:none!important;animation:none!important}}
        ),
      ),
      @html.a(
        href="#main",
        class="skip-link",
        static_message(state.locale, SkipToWorkspace),
      ),
      topbar(state, emit),
      match state.error_message {
        Some(message) =>
          @html.p(
            class="error-state",
            attrs=@html.Attrs::build().role("alert"),
            message,
          )
        None => @html.nothing
      },
      match state.success_message {
        Some(message) =>
          @html.p(
            class="success-state",
            attrs=@html.Attrs::build().role("status").aria_live("polite"),
            message,
          )
        None => @html.nothing
      },
      if ready {
        @html.main_(id="main", class="workspace-main", [
          @html.h1(
            class="sr-only",
            static_message(state.locale, DeveloperWorkspace),
          ),
          @html.div(class="workspace-grid", [
            file_tree(state, emit),
            @html.div(class="editor-stack", [
              editor(state, emit),
              output_view(state, emit),
            ]),
            run_panel(state, emit),
          ]),
          @html.details(class="client-options", [
            @html.summary(
              @i18n.copy(state.locale, "Client setup", "客户端配置"),
            ),
            integrations(state, emit),
          ]),
        ])
      } else {
        lease_gate(state, emit)
      },
    ],
  )
}

///|
pub fn view(state : WorkbenchState) -> @rabbita.Html {
  workbench_view(state, None)
}

///|
pub fn interactive_view(
  state : WorkbenchState,
  emit : @rabbita.Emit[WorkbenchMessage],
) -> @rabbita.Html {
  workbench_view(state, Some(emit))
}

///|
#warnings("-alert_unstable")
pub fn render(state : WorkbenchState) -> String {
  view(state).render_to_string()
}
