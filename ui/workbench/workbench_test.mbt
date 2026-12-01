///|
test "ready lease renders the dense Web IDE and client-side handoffs" {
  let html = @workbench.render(@workbench.demo_state())
  assert_true(
    html.contains("能源谷“创未来”街区算力平台 Workbench"),
  )
  assert_true(html.contains("lease-demo-01"))
  assert_true(html.contains("src/main.mbt"))
  assert_true(html.contains("id=\"code-editor\""))
  assert_true(html.contains("workbench-shell workspace-ready"))
  assert_true(html.contains("class=\"editor-stack\""))
  assert_true(html.contains("Workspace ready"))
  assert_true(html.contains("Run with LunaNexa"))
  assert_true(html.contains("Session usage"))
  assert_true(html.contains("Send request"))
  assert_true(html.contains("Normalized output"))
  assert_true(html.contains("VS Code"))
  assert_true(html.contains("CodeBuddy"))
  assert_true(html.contains("WorkBuddy"))
  assert_true(html.contains("Trae"))
  assert_true(html.contains("Qoder"))
  assert_true(html.contains("No repository, credential, IDE agent, shell"))
}

///|
test "uncapped trial renders unlimited instead of a zero denominator" {
  let state = @workbench.demo_state()
  let html = @workbench.render({
    ..state,
    usage: { ..state.usage, requests_used: 3, requests_limit: 0, },
  })
  assert_true(html.contains("3 / Unlimited"))
  assert_false(html.contains("<progress"))
}

///|
test "expired and absent leases fail closed with explicit boundaries" {
  let state = @workbench.demo_state()
  guard state.lease is Some(lease) else { fail("missing demo lease") }
  let expired = @workbench.render({
    ..state,
    lease: Some({ ..lease, state: Expired, }),
  })
  let absent = @workbench.render(@workbench.default_state(state.now_unix_ms))
  assert_true(expired.contains("Your workspace is not ready"))
  assert_true(expired.contains("capacity lease has expired"))
  assert_true(expired.contains("Lease expired"))
  assert_true(expired.contains("status-pill is-danger"))
  assert_true(expired.contains("never grants a DGX login"))
  assert_false(expired.contains("id=\"code-editor\""))
  assert_true(absent.contains("Open an enabled workspace from your account"))
  assert_true(absent.contains("href=\"/user/\""))
  assert_true(absent.contains("status-pill is-blocked"))
}

///|
test "draft editing is browser-local and send enters a loading state" {
  let state = @workbench.demo_state()
  let edited = state.update(DraftChanged("fn main { println(\"edited\") }"))
  assert_eq(edited.files[0].content, "fn main { println(\"edited\") }")
  let sending = edited.update(SendRequest)
  assert_true(sending.loading)
  assert_eq(sending.output_text, "")
  assert_eq(sending.receipt, "")
  assert_false(@workbench.can_send({ ..edited, files: [], active_path: "", }))
  assert_false(
    @workbench.can_send({
      ..edited,
      model_selector: "invalid alias with spaces",
    }),
  )
}

///|
test "empty, output, loading, narrow, and accessible states are rendered" {
  let base = @workbench.demo_state()
  let empty = @workbench.render({ ..base, files: [], active_path: "", })
  let output = @workbench.render({
    ..base,
    output_text: "{\"text\":\"ok\"}",
    receipt: "receipt-public-1",
    success_message: Some("Workload completed with a public receipt."),
  })
  let loading = @workbench.render({ ..base, loading: true, })
  assert_true(empty.contains("No browser-local draft files"))
  assert_true(output.contains("receipt-public-1"))
  assert_true(output.contains("Workload completed with a public receipt"))
  assert_true(loading.contains("Sending canonical workload"))
  assert_true(output.contains("Skip to workspace"))
  assert_true(output.contains("aria-label=\"Project drafts\""))
  assert_true(output.contains("aria-label=\"Model request\""))
  assert_true(output.contains("Managed-node mounts: none"))
  assert_true(output.contains("class=\"sr-only\">Developer workspace"))
  assert_true(output.contains("grid-template-columns:14.5rem"))
  assert_true(output.contains("max-width:48rem"))
  assert_true(output.contains("prefers-reduced-motion:reduce"))
}

///|
test "client handoff copy preserves the managed-node boundary" {
  let selected = @workbench.demo_state().update(SelectIntegration(Trae))
  let html = @workbench.render(selected)
  assert_true(html.contains("Configure Trae on your device"))
  assert_true(html.contains("/docs/?page=developer-workbench#external-editors"))
  assert_false(html.contains("handoff requested"))
  assert_true(html.contains("never install credentials, repositories, shells"))
}

///|
test "VS Code handoff uses the typed editor selection path" {
  let selected = @workbench.demo_state().update(SelectEditor(VSCode))
  assert_true(selected.selected_editor is Some(VSCode))
  assert_true(selected.selected_integration is None)
  let html = @workbench.render(selected)
  assert_true(html.contains("Set up VS Code"))
  assert_true(html.contains("Configure VS Code on your device"))
  assert_true(html.contains("Open setup guide"))
}

///|
test "authorized choices and manual disclosure preserve lease authorization" {
  let base = @workbench.demo_state()
  let state = {
    ..base,
    allowed_models: ["text.qwen", "text.other"],
    model_selector: "text.qwen",
  }
  let html = @workbench.render(state)
  assert_true(html.contains("<select"))
  assert_true(html.contains("text.qwen"))
  assert_true(html.contains("Advanced: manual model alias"))
  assert_true(html.contains("Manual input never grants access"))
  assert_true(html.contains("Copy lease ID"))
  assert_false(
    @workbench.can_send(
      { ..state, lease: None, }.update(ModelChanged("text.qwen")),
    ),
  )
  assert_true(state.update(CopyDiagnostic("receipt-1")) == state)
  assert_true(state.update(ExportDrafts) == state)
}

///|
test "draft export contains only authored files and escapes hostile content" {
  let state = {
    ..@workbench.demo_state(),
    files: [
      {
        path: "../../private\".mbt",
        language: "MoonBit",
        content: "草稿\n\"quoted\"",
      },
    ],
    output_text: "PRIVATE-OUTPUT",
    receipt: "PRIVATE-RECEIPT",
    instruction: "PRIVATE-INSTRUCTION",
  }
  let exported = @workbench.export_drafts(state)
  assert_true(exported.contains("lunanexa.browser-drafts.v1"))
  assert_true(exported.contains("草稿"))
  assert_true(exported.contains("\\\"quoted\\\""))
  assert_false(exported.contains("PRIVATE-OUTPUT"))
  assert_false(exported.contains("PRIVATE-RECEIPT"))
  assert_false(exported.contains("PRIVATE-INSTRUCTION"))
  assert_false(exported.contains("lease-demo-01"))
  let html = @workbench.render(state)
  assert_true(html.contains("Export drafts"))
  assert_true(html.contains("Export before closing"))
}

///|
test "Simplified Chinese localizes chrome without changing drafts or identifiers" {
  let locale = @i18n.parse_locale("zh-CN")
  let state = @workbench.demo_state().update(LocaleChanged(locale))
  let html = @workbench.render(state)
  assert_eq(state.locale, locale)
  assert_true(html.contains("id=\"workbench-locale\""))
  assert_true(html.contains("aria-label=\"界面语言\""))
  assert_true(html.contains("简体中文"))
  assert_true(html.contains("工作区就绪"))
  assert_true(html.contains("项目草稿"))
  assert_true(html.contains("代码编辑器"))
  assert_true(html.contains("模型别名"))
  assert_true(html.contains("客户端集成"))
  assert_true(html.contains("受管节点文件系统"))
  assert_true(html.contains("src/main.mbt"))
  assert_true(html.contains("text.default"))
  assert_true(html.contains("Hello from LunaNexa"))
  assert_true(html.contains("PingFang SC"))
  assert_true(html.contains("html[lang^=\"zh\"]"))
  let blocked = @workbench.default_state(state.now_unix_ms).update(
    LocaleChanged(locale),
  )
  let blocked_html = @workbench.render(blocked)
  assert_true(blocked_html.contains("工作区尚未就绪"))
  assert_true(blocked_html.contains("前往用户门户"))
  assert_true(blocked_html.contains("id=\"workbench-locale\""))
  let missing = state.update(SelectFile("missing.mbt"))
  assert_true(
    missing.error_message.unwrap().contains("浏览器草稿不可用"),
  )
}

///|
test "the lease clock closes inference but edited drafts remain exportable" {
  let edited = @workbench.demo_state().update(
    DraftChanged("keep this local draft"),
  )
  let clock_expired = {
    ..edited,
    now_unix_ms: edited.lease.unwrap().expires_unix_ms,
  }
  let expired_html = @workbench.render(clock_expired)
  assert_false(@workbench.can_send(clock_expired))
  assert_true(expired_html.contains("Lease expired"))
  assert_true(expired_html.contains("Export drafts"))
  assert_false(expired_html.contains("id=\"code-editor\""))
  let denied = { ..edited, lease: None, }
  assert_true(@workbench.render(denied).contains("Export drafts"))
  assert_true(
    @workbench.export_drafts(denied).contains("keep this local draft"),
  )
  assert_false(
    @workbench.render(@workbench.default_state(0L)).contains("Export drafts"),
  )
}
