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
