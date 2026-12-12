///|
fn connection_outcomes_view(state : ConsoleState) -> @rabbita.Html {
  let counts = state.workflow_counts
  let locale = state.locale
  let ratio = (success : String, total : String) => {
    match (counts.get(success), counts.get(total)) {
      (Some(n), Some(d)) if d > 0 => "\{n} / \{d}"
      _ => "—"
    }
  }
  let first = ratio("connection_successes", "connection_attempts")
  let repeat = ratio("reused_7d", "eligible_7d")
  let time = match counts.get("mean_first_success_ms") {
    Some(ms) if ms >= 60000 => "\{ms / 60000} min \{ms / 1000 % 60} s"
    Some(ms) if ms >= 1000 => "\{ms / 1000}.\{ms % 1000 / 100} s"
    Some(ms) => "\{ms} ms"
    None =>
      counts
      .get("mean_first_success_days")
      .map_or("—", days => days.to_string() + " d")
  }
  @controls.advanced(
    localized(locale, "Client connections", "客户端接入"),
    [
      @html.dl(class="account-facts", [
        @html.div([
          @html.dt(
            localized(
              locale, "First success / attempted", "首次成功 / 发起",
            ),
          ),
          @html.dd(first),
        ]),
        @html.div([
          @html.dt(
            localized(
              locale, "Mean time to first success", "首次成功平均用时",
            ),
          ),
          @html.dd(time),
        ]),
        @html.div([
          @html.dt(
            localized(
              locale, "Returned on another day / full 7 days", "七日内跨日复用 / 满七日",
            ),
          ),
          @html.dd(repeat),
        ]),
      ]),
      @html.small(
        localized(
          locale, "Per organization, user and model from the first observed request. Beijing time. Excludes portal tests and unclassified history.",
          "按企业、用户和模型去重，从首条可识别请求计时，按北京时间跨日。排除门户自测和来源不明的历史记录。",
        ),
      ),
    ],
  )
}

///|
fn client_timing_view(state : ConsoleState) -> @rabbita.Html {
  let locale = state.locale
  if !state.workflow_counts.keys().any(k => k.has_prefix("latency_")) {
    return @html.nothing
  }
  @controls.advanced(
    localized(locale, "Client latency · p95", "客户端耗时 · P95"),
    [
      timing_table(locale, state.workflow_counts),
      ..state.release_timings.map(group => {
        @controls.advanced(group.model + " · " + group.revision, [
          timing_table(locale, group.counts),
        ])
      }),
      @html.small(
        localized(
          locale, "Last 256 client attempts. Rate includes queue and prompt processing. Only successful calls contribute timings.",
          "最近 256 次客户端请求。耗时与速率仅统计成功请求，速率含排队和输入处理时间。",
        ),
      ),
    ],
  )
}

///|
fn timing_table(
  locale : @i18n.Locale,
  counts : Map[String, Int32],
) -> @rabbita.Html {
  let rows : Array[@rabbita.Html] = []
  for
    (key, label) in [
      ("short", localized(locale, "Text < 64 KiB", "文本 < 64 KiB")),
      ("long", localized(locale, "Text ≥ 64 KiB", "文本 ≥ 64 KiB")),
      ("image", localized(locale, "Image", "图片")),
    ] {
    let prefix = "latency_" + key + "_"
    guard counts.get(prefix + "count") is Some(total) else { continue }
    let value = (name : String) => counts.get(prefix + name).unwrap_or(0)
    let duration = (name : String) => {
      match counts.get(prefix + name) {
        Some(ms) if ms >= 1000 => "\{ms / 1000}.\{ms % 1000 / 100} s"
        Some(ms) => "\{ms} ms"
        None => "—"
      }
    }
    rows.push(
      @html.tr([
        @html.td(label),
        @html.td("\{value("failed")} / \{total}"),
        @html.td(
          if value("streams") == 0 {
            "—"
          } else {
            "\{value("stream_failed")} / \{value("streams")}"
          },
        ),
        @html.td(duration("queue")),
        @html.td(duration("first")),
        @html.td(duration("total")),
        @html.td(
          match counts.get(prefix + "rate_tenths") {
            Some(n) => "\{n/10}.\{n%10}"
            None => "—"
          },
        ),
      ]),
    )
  }
  if rows.is_empty() {
    return @html.nothing
  }
  @html.div(class="table-scroll", [
    @html.table(class="resource-table", [
      @html.thead([
        @html.tr([
          @html.th(localized(locale, "Input", "输入")),
          @html.th(localized(locale, "Failed / total", "失败 / 总数")),
          @html.th(
            localized(
              locale, "Failed streams / streams", "流式失败 / 流式",
            ),
          ),
          @html.th(localized(locale, "Queue", "排队")),
          @html.th(localized(locale, "First stream chunk", "流式首包")),
          @html.th(localized(locale, "Total", "总耗时")),
          @html.th("Token/s"),
        ]),
      ]),
      @html.tbody(rows),
    ]),
  ])
}
