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
                  if !configured && now_unix_ms < offer.effective_until_unix_ms {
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
                          ChangeHostedApiOfferState(
                            offer.model_alias,
                            offer.version,
                            offer.state,
                          ),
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
  )
}
