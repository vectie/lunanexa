///|
let hosted_api_setup_docs : String = "/docs/?page=hosted-api"

///|
fn hosted_api_input_size(bytes : Int32) -> String {
  if bytes % 1048576 == 0 {
    "\{bytes / 1048576} MiB"
  } else if bytes % 1024 == 0 {
    "\{bytes / 1024} KiB"
  } else {
    "\{bytes} B"
  }
}

///|
fn hosted_api_offer_status(
  locale : @i18n.Locale,
  offer : @commercial.HostedApiOffer,
  now_unix_ms : Int64,
  configured : Bool,
) -> @rabbita.Html {
  match offer.state {
    _ if now_unix_ms >= offer.effective_until_unix_ms =>
      status_badge(localized(locale, "Expired", "已到期"), "muted")
    Draft => status_badge(localized(locale, "Draft", "草稿"), "muted")
    Paused => status_badge(localized(locale, "Paused", "已暂停"), "warning")
    Published if !configured =>
      status_badge(
        localized(locale, "Upstream missing", "上游未配置"),
        "warning",
      )
    Published if now_unix_ms > 0L && now_unix_ms < offer.effective_from_unix_ms =>
      status_badge(localized(locale, "Scheduled", "待生效"), "pending")
    Published => status_badge(localized(locale, "Published", "已发布"), "ok")
  }
}

///|
fn hosted_api_offer_details(
  locale : @i18n.Locale,
  offer : @commercial.HostedApiOffer,
) -> @rabbita.Html {
  let input = hosted_api_input_size(offer.maximum_input_bytes)
  @html.details([
    @html.summary(localized(locale, "Details", "详情")),
    @html.div(class="secondary", offer.publisher),
    @html.div([
      @html.code(offer.model_alias),
      @html.span(" · " + offer.version),
    ]),
    @html.p(
      localized(
        locale,
        "Input \{input} · Output \{offer.maximum_output_tokens} tokens · \{offer.maximum_concurrent_requests} concurrent",
        "输入 \{input} · 输出 \{offer.maximum_output_tokens} tokens · 并发 \{offer.maximum_concurrent_requests}",
      ),
    ),
  ])
}

///|
/// Returns the currently allowed catalog action for this offer.
pub fn hosted_api_offer_action(
  offer : @commercial.HostedApiOffer,
  configured : Bool,
  now_unix_ms : Int64,
) -> @commercial.HostedApiOfferState? {
  match offer.state {
    Published => Some(Paused)
    Draft | Paused if configured && now_unix_ms < offer.effective_until_unix_ms =>
      Some(Published)
    Draft | Paused => None
  }
}

///|
fn hosted_api_offers_view(
  state : ConsoleState,
  now_unix_ms : Int64,
  emit~ : @rabbita.Emit[ConsoleMessage]? = None,
  busy~ : Bool = false,
) -> @rabbita.Html {
  let locale = state.locale
  @html.section(
    class="data-table-panel",
    attrs=@html.Attrs::build().aria_label(route_label(locale, HostedApis)),
    [
      if state.hosted_api_offers.is_empty() {
        @html.div(class="empty-state empty-state-action", [
          @html.p(
            localized(
              locale, "No third-party APIs configured.", "暂无已配置的第三方 API。",
            ),
          ),
          @html.a(
            href=hosted_api_setup_docs,
            localized(locale, "Provider setup guide", "供应方接入指南"),
          ),
        ])
      } else {
        @html.div(class="table-scroll", attrs=table_scroll_attrs(locale), [
          @html.table(class="resource-table", [
            @html.thead(
              @html.tr([
                @html.th(scope=Col, "API"),
                @html.th(scope=Col, localized(locale, "Status", "状态")),
                @html.th(
                  scope=Col,
                  localized(
                    locale, "Per successful request", "每次成功请求价格",
                  ),
                ),
                @html.th(scope=Col, localized(locale, "Action", "操作")),
              ]),
            ),
            @html.tbody(
              state.hosted_api_offers.map(offer => {
                let configured = state.hosted_api_configured_models.contains(
                  offer.model_alias,
                )
                @html.tr([
                  @html.td([
                    @html.strong(offer.display_name),
                    hosted_api_offer_details(locale, offer),
                  ]),
                  @html.td(
                    hosted_api_offer_status(
                      locale, offer, now_unix_ms, configured,
                    ),
                  ),
                  @html.td(@html.strong(offer.price_per_request.format())),
                  @html.td([
                    if !configured &&
                      now_unix_ms < offer.effective_until_unix_ms {
                      @html.div(
                        @html.a(
                          href=hosted_api_setup_docs,
                          localized(
                            locale, "Upstream setup guide", "上游配置指南",
                          ),
                        ),
                      )
                    } else {
                      @html.nothing
                    },
                    match
                      hosted_api_offer_action(offer, configured, now_unix_ms) {
                      Some(target) =>
                        @html.button(
                          type_="button",
                          class=if target is Published {
                            "primary-button"
                          } else {
                            "quiet-button"
                          },
                          disabled=busy,
                          on_click=command(
                            emit,
                            ChangeHostedApiOfferState(offer),
                          ),
                          if target is Published {
                            localized(locale, "Publish", "发布")
                          } else {
                            localized(locale, "Pause", "暂停")
                          },
                        )
                      None => @html.nothing
                    },
                  ]),
                ])
              }),
            ),
          ]),
        ])
      },
      hosted_settlement_view(state, emit),
    ],
  )
}

///|
/// Decimal strings only. Do not convert prices to floating point, round
/// supplier statements or persist local estimates as sales.
fn hosted_difference(
  amount : @commercial.FixedMoney,
  input : String,
) -> String? {
  let parts = input.trim().split(".").map(part => part.to_owned()).to_array()
  guard parts.length() <= 2 &&
    parts.length() > 0 &&
    parts.all(s => s != "" && s.all(c => c >= '0' && c <= '9')) else {
    return None
  }
  let fraction = parts.get(1).unwrap_or("")
  guard fraction.length() <= amount.scale else { return None }
  let value = parts[0] + fraction + "0".repeat(amount.scale - fraction.length())
  let units = @string.parse_int64(value) catch { _ => return None }
  guard units >= 0L else { return None }
  let result = amount.add({ ..amount, minor_units: -units, }) catch {
    _ => return None
  }
  Some(result.format())
}

///|
fn hosted_settlement_view(
  state : ConsoleState,
  emit : @rabbita.Emit[ConsoleMessage]?,
) -> @rabbita.Html {
  let locale = state.locale
  guard state.hosted_charges is Some(rows) && !rows.is_empty() else {
    return @html.nothing
  }
  let periods : Map[String, Array[@commercial.HostedCharges]] = Map([])
  for row in rows {
    let period = row.statement.map_or("", s => s.period)
    periods.get_or_init(period, () => []).push(row)
  }
  let months = periods.keys().to_array()
  months.sort()
  @controls.advanced(
    localized(
      locale, "Supplier settlement · UTC+8", "供应方对账 · 北京时间",
    ),
    months
    .rev()
    .map(period => {
      let title = if period == "" {
        localized(locale, "Period unknown", "账期未知")
      } else {
        period
      }
      @controls.advanced(title, [
        hosted_statement_table(state, periods[period], emit),
      ])
    }),
  )
}

///|
fn hosted_statement_table(
  state : ConsoleState,
  rows : Array[@commercial.HostedCharges],
  emit : @rabbita.Emit[ConsoleMessage]?,
) -> @rabbita.Html {
  let locale = state.locale
  @html.div(class="table-scroll", attrs=table_scroll_attrs(locale), [
    @html.table(class="resource-table", [
      @html.thead(
        @html.tr([
          @html.th(
            scope=Col,
            localized(locale, "Offer / version", "报价 / 版本"),
          ),
          @html.th(
            scope=Col,
            localized(locale, "Organization / project", "企业 / 项目"),
          ),
          @html.th(
            scope=Col,
            localized(
              locale, "Matched / billed calls", "用量匹配 / 计费次数",
            ),
          ),
          @html.th(
            scope=Col,
            localized(locale, "Usage at admission", "受理月费用"),
          ),
          @html.th(
            scope=Col,
            localized(locale, "Adjustments posted", "当月调整"),
          ),
          @html.th(scope=Col, localized(locale, "Net", "净额")),
          @html.th(
            scope=Col,
            localized(locale, "Supplier total", "供应方结算总额"),
          ),
          @html.th(
            scope=Col,
            localized(locale, "Estimated difference", "预估差额"),
          ),
        ]),
      ),
      @html.tbody(
        rows.map(row => {
          let value = match state.supplier_cost {
            Some((current, input)) if current == row => input
            _ => ""
          }
          let label = localized(
              locale, "Supplier total", "供应方结算总额",
            ) +
            " " +
            row.offer_id +
            " " +
            row.version +
            " " +
            row.organization_id +
            " " +
            row.project_id +
            " " +
            row.amount.currency +
            " " +
            row.statement.map_or("", s => s.period)
          @html.tr([
            @html.td(row.offer_id + " / " + row.version),
            @html.td(row.organization_id + " / " + row.project_id),
            @html.td("\{row.matched} / \{row.calls}"),
            @html.td([
              @html.span(row.amount.format()),
              if row.statement is Some(s) && s.later_postings > 0L {
                @html.small(
                  " · " +
                  localized(locale, "Posted later", "跨月入账") +
                  " " +
                  s.later_postings.to_string(),
                )
              } else {
                @html.nothing
              },
            ]),
            @html.td(row.statement.map_or("—", s => s.adjustments.format())),
            @html.td(row.statement.map_or("—", s => s.net.format())),
            @html.td(
              if row.calls != row.matched || row.statement is None {
                @html.nothing
              } else {
                @html.input(
                  attrs=@html.Attrs::build().aria_label(label),
                  placeholder=row.amount.currency,
                  value~,
                  maxlength=24,
                  auto_complete="off",
                  on_input=text_command(emit, input => {
                    SupplierCostChanged(row, input)
                  }),
                )
              },
            ),
            @html.td(
              if row.calls != row.matched {
                localized(locale, "Check usage", "需核对用量")
              } else if value != "" && row.statement is Some(s) {
                hosted_difference(s.net, value).unwrap_or(
                  localized(locale, "Check amount", "请核对金额"),
                )
              } else {
                "—"
              },
            ),
          ])
        }),
      ),
    ]),
  ])
}
