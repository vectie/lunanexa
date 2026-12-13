///|
#derive(FromJson)
priv struct RunResult {
  outcome : String
  ok : Bool
  exit_code : Int32
  lines : Array[String]
}

///|
priv enum AppMessage {
  Installer(@installer_ui.InstallerMessage)
  Outcome(RunResult)
  Rejected(String)
}

///|
fn stored_locale() -> String {
  @web.preference("lunanexa.locale")
}

///|
fn sync_locale(value : String, language : String, title : String) -> Unit {
  @web.persist("lunanexa.locale", value)
  @web.document_locale(language, title)
}

///|
fn stream_install_promise(
  endpoint : String,
  token : String,
  payload : String,
) -> @js.Promise[@js.Value] {
  @web.promise(() => {
    let lines : Array[@js.Value] = []
    fn result(outcome : String, ok : Bool, code : Int32) -> @js.Value {
      @web.value(
        @web.stringify(
          @web.obj({
            "outcome": @web.value(outcome),
            "ok": @web.value(ok),
            "exit_code": @web.value(code),
            "lines": @web.as_array(lines),
          }),
        ),
      )
    }
    let url = @web.url(endpoint)
    guard @web.field(url, "protocol") == "http:" &&
      @web.field(url, "hostname") is ("127.0.0.1" | "[::1]" | "::1") &&
      @web.field(url, "username") == "" &&
      @web.field(url, "password") == "" &&
      @web.field(url, "pathname") is ("/" | "") &&
      @web.field(url, "search") == "" &&
      @web.field(url, "hash") == "" else {
      return result("rejected", false, -1)
    }
    try {
      let headers = @web.obj({
        "Accept": @web.value("text/event-stream"),
        "Authorization": @web.value("Bearer " + token),
        "Content-Type": @web.value("application/json"),
      })
      let options = @web.request_options(
        "POST",
        headers,
        body=@web.value(payload),
      )
      options.set_with_string("credentials", "omit")
      let response = @web.fetch(
        @web.field(url, "origin") + "/v1/install:run",
        options,
      )
      if @web.status(response) is (400 | 401 | 403 | 404 | 413) {
        return result("rejected", false, -1)
      }
      guard @web.flag(response, "ok") && @web.exists(@web.get(response, "body")) else {
        return result("unknown", false, -1)
      }
      let mut total = 0
      let mut rendered = false
      let mut terminal = @web.undef()
      @web.read_events(response, 1048576, data => {
        let event = @web.parse(data)
        let raw = @web.opt(event, "text")
        if @web.field(event, "kind") == "line" && raw.is_string() {
          let text = @web.string_or(raw)
          let sensitive = (token != "" && text.contains(token)) ||
            @web.matches(
              text.to_lower(),
              "authorization:|bearer |password[=:]|private[-_]key|node-token|bootstrap-token|operator-token|\"secret\"|secret=",
            )
          let line = if sensitive {
            "[redacted sensitive output]"
          } else {
            @web.clipped(text, 4096)
          }
          total += @web.byte_length(line)
          guard total <= 1048576 && lines.length() < 500 else {
            fail("installer output limit exceeded")
          }
          lines.push(@web.value(line))
          @web.attempt(() => {
            let log = @web.query(".terminal")
            if @web.exists(log) {
              log.set_with_string(
                "textContent",
                if rendered {
                  @web.field(log, "textContent") + "\n" + line
                } else {
                  line
                },
              )
              rendered = true
              log.set_with_string("scrollTop", @web.get(log, "scrollHeight"))
            }
            @web.undef()
          })
          |> ignore
          return false
        }
        let exit = @web.opt(event, "exit_code")
        let ok = @web.opt(event, "ok")
        guard @web.field(event, "kind") == "complete" &&
          ok.is_bool() &&
          @web.integer(exit) &&
          @web.number(exit) >= -2147483648.0 &&
          @web.number(exit) <= 2147483647.0 &&
          @web.truth(ok) == (@web.number(exit) == 0) else {
          fail("invalid installer event")
        }
        terminal = result("complete", @web.truth(ok), exit.cast())
        true
      })
      if @web.exists(terminal) {
        terminal
      } else {
        result("unknown", false, -1)
      }
    } catch {
      _ => result("unknown", false, -1)
    }
  })
}

///|
fn title(locale : @i18n.Locale) -> String {
  if locale.is_chinese() {
    "LunaNexa | 集群安装器"
  } else {
    "LunaNexa | Cluster Installer"
  }
}

///|
fn request_from_state(
  state : @installer_ui.InstallerState,
  apply : Bool,
) -> @install_contract.InstallRequest raise {
  {
    version: @install_contract.request_version,
    deployment_target: state.form.deployment_target,
    apply,
    confirmation: state.form.confirmation,
    ssh_user: state.form.ssh_user.trim().to_owned(),
    ssh_port: @string.parse_int64(state.form.ssh_port.trim()).to_int(),
    ssh_key_path: state.form.ssh_key_path.trim().to_owned(),
    known_hosts_path: state.form.known_hosts_path.trim().to_owned(),
    management_node: state.form.management_node.trim().to_owned(),
    management_host: state.form.management_host.trim().to_owned(),
    compute_nodes: @install_contract.parse_compute_targets(
      state.form.compute_targets,
    ),
    cluster_namespace: state.form.cluster_namespace.trim().to_owned(),
    kubeconfig_path: state.form.kubeconfig_path.trim().to_owned(),
    rendered_directory: state.form.rendered_directory.trim().to_owned(),
    management_secret_manifest: state.form.management_secret_manifest
    .trim()
    .to_owned(),
    secret_directory: state.form.secret_directory.trim().to_owned(),
    cli_path: state.form.cli_path.trim().to_owned(),
  }
}

///|
fn run_command(
  state : @installer_ui.InstallerState,
  apply : Bool,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  @rabbita.perform(message => emit(message), async fn() noraise {
    let request = try {
      let request = request_from_state(state, apply)
      @install_contract.validate_request(request)
      request
    } catch {
      _ => return Rejected(rejection_message(state.locale))
    }
    try {
      let value = stream_install_promise(
        state.form.companion_endpoint,
        state.form.session_token,
        request.to_json().stringify(),
      ).wait()
      let text : String = value.cast()
      let result : RunResult = @json.from_json(@json.parse(text))
      Outcome(result)
    } catch {
      _ => Outcome({ outcome: "unknown", ok: false, exit_code: -1, lines: [], })
    } noraise {
      message => message
    }
  })
}

///|
fn rejection_message(locale : @i18n.Locale) -> String {
  if locale.is_chinese() {
    "请求在执行前被阻止。请检查本地伴随程序、会话令牌和表单字段。"
  } else {
    "Request blocked before execution. Check the local companion, session token, and form fields."
  }
}

///|
fn apply_outcome(
  state : @installer_ui.InstallerState,
  result : RunResult,
) -> @installer_ui.InstallerState {
  let next = result.lines.fold(init=state, fn(current, line) {
    @installer_ui.update(current, TerminalLine(line))
  })
  @installer_ui.update(
    next,
    match result.outcome {
      "complete" => RunFinished(result.ok, result.exit_code)
      "rejected" => RunRejected(rejection_message(state.locale))
      _ => RunOutcomeUnknown
    },
  )
}

///|
fn update(
  state : @installer_ui.InstallerState,
  message : AppMessage,
  emit : @rabbita.Emit[AppMessage],
) -> (@installer_ui.InstallerState, @rabbita.Cmd) {
  match message {
    Installer(LocaleChanged(locale)) => {
      sync_locale(locale.storage_value(), locale.language_tag(), title(locale))
      (@installer_ui.update(state, LocaleChanged(locale)), @rabbita.none)
    }
    Installer(PreviewRequested) => {
      guard @installer_ui.can_preview(state) else {
        return (state, @rabbita.none)
      }
      let next = @installer_ui.update(state, PreviewRequested)
      (next, run_command(next, false, emit))
    }
    Installer(ApplyRequested) => {
      guard @installer_ui.can_apply(state) else {
        return (state, @rabbita.none)
      }
      let next = @installer_ui.update(state, ApplyRequested)
      (next, run_command(next, true, emit))
    }
    Installer(inner) => (@installer_ui.update(state, inner), @rabbita.none)
    Outcome(result) => (apply_outcome(state, result), @rabbita.none)
    Rejected(message) =>
      (@installer_ui.update(state, RunRejected(message)), @rabbita.none)
  }
}

///|
fn main {
  let locale = @i18n.parse_locale(stored_locale())
  sync_locale(locale.storage_value(), locale.language_tag(), title(locale))
  @rabbita.elmish(
    model=@installer_ui.default_state(locale~),
    view=(state, emit) => {
      @installer_ui.interactive_view(
        state,
        emit.map(message => Installer(message)),
      )
    },
    update~,
  ).mount("app")
}
