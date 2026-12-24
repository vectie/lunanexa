///|
fn runtime_release_view(
  state : ConsoleState,
  emit : @rabbita.Emit[ConsoleMessage]?,
) -> @rabbita.Html {
  guard state.operator_authenticated &&
    !state.cluster_snapshot_stale &&
    state.overview.inference_queue is Some(q) &&
    q.release is Some(r) else {
    return @html.nothing
  }
  let l = state.locale
  let busy = q.active > 0 || q.waiting > 0
  let action = if r.operation == "rollback" {
    localized(l, "Roll back to \{r.alternate}", "回滚到 \{r.alternate}")
  } else {
    localized(l, "Switch to \{r.alternate}", "切换到 \{r.alternate}")
  }
  let status = match r.phase {
    "ready" => ""
    "restored" =>
      localized(
        l, "Change unsuccessful, previous version in service", "切换未完成，原版本在服",
      )
    "failed" =>
      localized(
        l, "Recovery failed, check both nodes", "恢复失败，请检查双机",
      )
    "stopping" => localized(l, "Stopping", "正在停止")
    "loading" => localized(l, "Loading weights", "正在加载权重")
    "checking" => localized(l, "Waiting for both nodes", "等待双机就绪")
    "recovering" => localized(l, "Restoring", "正在恢复原版本")
    _ => localized(l, "Status unavailable", "状态未知")
  }
  let ready = r.phase == "ready" || r.phase == "restored"
  let kv = if r.shared_kv {
    localized(l, " · Shared KV", " · 共享 KV")
  } else {
    ""
  }
  let spec = localized(
      l,
      "\{r.context_tokens / 1024}K · \{r.lanes} lanes",
      "\{r.context_tokens / 1024}K · \{r.lanes} 并发",
    ) +
    kv
  @html.section(class="readiness-panel", [
    @html.div(class="readiness-copy", [
      @html.h2(r.nodes),
      if ready {
        @html.strong(r.current)
      } else {
        @html.strong(status)
      },
      @html.span(spec),
      if ready && (r.operation == "switch" || r.operation == "rollback") {
        if busy {
          @html.span(
            localized(
              l, "Wait for requests to finish", "请求结束后可切换",
            ),
          )
        } else {
          @html.details([
            @html.summary(action),
            @html.p(
              localized(
                l, "Both nodes restart. Inference pauses until both are ready.",
                "两台节点将重启推理服务，期间暂停接单。",
              ),
            ),
            @html.button(
              type_="button",
              class="primary-button readiness-action",
              on_click=command(emit, ChangeRuntimeRelease(r)),
              localized(l, "Confirm restart", "确认重启服务"),
            ),
          ])
        }
      } else if ["loading", "stopping", "checking", "recovering"].contains(
          r.phase,
        ) {
        @html.progress(status)
      } else {
        @html.nothing
      },
    ]),
    if r.phase == "restored" {
      @html.p(status)
    } else {
      @html.nothing
    },
  ])
}
