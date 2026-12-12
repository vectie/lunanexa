///|
pub fn EnterpriseState::first_destination(
  self : EnterpriseState,
) -> EnterpriseRoute {
  guard self.membership is Some(membership) &&
    membership.active &&
    selected_organization_header(self) == Some(membership.organization_id) else {
    return Overview
  }
  let now = self.machine_access.now_unix_ms
  if !self.model_catalog.is_empty() ||
    self.deliveries.external_model is Some(_) ||
    self.api_keys.any(key => {
      key.tenant_ref == membership.tenant_ref &&
      key.subject_ref == membership.subject_ref &&
      key.organization_id == Some(membership.organization_id) &&
      key.scopes.contains(Inference) &&
      key.revoked_unix_ms is None &&
      key.expires_unix_ms > now
    }) ||
    self
    .company_trial()
    .map_or(false, trial => {
      trial.starts_unix_ms <= now && trial.expires_unix_ms > now
    }) {
    Models
  } else if self.machine_access.refresh_error is None &&
    self.machine_access.machines.any(machine => {
      machine.state == Active &&
      machine.starts_unix_ms <= now &&
      machine.expires_unix_ms > now
    }) {
    MachineAccess
  } else if self.desktop_clients.any(client => client.ready) {
    DesktopIde
  } else {
    Overview
  }
}

///|
fn enterprise_nav_link(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
  route : EnterpriseRoute,
) -> @rabbita.Html {
  @html.button(
    type_="button",
    class="portal-action",
    attrs=@html.Attrs::build().aria_current(
      if state.route == route {
        "page"
      } else {
        "false"
      },
    ),
    on_click=command(emit, Navigate(route)),
    route_label(state.locale, route),
  )
}

///|
fn navigation_glyph(path : String) -> @rabbita.Html {
  @html.span(
    class="portal-glyph",
    attrs=@html.Attrs::build().aria_hidden("true"),
    [
      @svg.svg(
        width=20,
        height=20,
        view_box="0 0 24 24",
        attrs=@svg.Attrs::build()
          .fill("none")
          .stroke("currentColor")
          .stroke_width("1.7")
          .stroke_linecap("round")
          .stroke_linejoin("round"),
        [@svg.path(d=path)],
      ),
    ],
  )
}

///|
fn organization_menu(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  let locale = state.locale
  let active = state.organizations.filter(entry => entry.membership.active)
  let company = active
    .iter()
    .find_first(entry => {
      state.selected_organization_id == Some(entry.organization.organization_id)
    })
  let label = company.map_or(enterprise_copy(locale, Organization), entry => {
    entry.organization.display_name
  })
  @html.details(
    class="portal-menu portal-company",
    attrs=@html.Attrs::build().name("portal-menus"),
    [
      @html.summary(title=label, [
        @html.span(class="portal-menu-label", label),
        navigation_glyph("M6 9l6 6 6-6"),
      ]),
      @html.div(class="portal-options", [
        if active.length() > 1 &&
          !(state.route == SelfService &&
          state.self_service.step == Organization &&
          !has_customer_membership(state)) {
          @html.select(
            id="enterprise-organization",
            attrs=@html.Attrs::build().aria_label(
              enterprise_copy(locale, ActiveOrganizationForScopedRequests),
            ),
            on_change=self_service_text_command(emit, value => {
              SelectOrganization(value)
            }),
            [
              if company is None {
                @html.option(
                  value="",
                  selected=true,
                  enterprise_copy(locale, SelectOrganization),
                )
              } else {
                @html.nothing
              },
              ..active.map(entry => {
                let id = entry.organization.organization_id
                @html.option(
                  value=id,
                  selected=state.selected_organization_id == Some(id),
                  entry.organization.display_name,
                )
              }),
            ],
          )
        } else {
          @html.strong(class="portal-menu-heading", label)
        },
        enterprise_nav_link(state, emit, SelfService),
        @html.a(
          class="portal-action",
          href="/user/services/",
          copy(locale, "My services", "我的服务"),
        ),
        enterprise_nav_link(state, emit, LeaseRequests),
        enterprise_nav_link(state, emit, OfflineCommerce),
        enterprise_nav_link(state, emit, Agreements),
        enterprise_nav_link(state, emit, ContractDocuments),
        enterprise_nav_link(state, emit, Costs),
      ]),
    ],
  )
}

///|
fn account_menu(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
  logout : @rabbita.Cmd?,
) -> @rabbita.Html {
  let name = state.account.map_or(copy(state.locale, "Account", "账户"), a => {
    a.display_name
  })
  @html.details(
    class="portal-menu portal-account",
    attrs=@html.Attrs::build().name("portal-menus"),
    [
      @html.summary(
        title=name,
        attrs=@html.Attrs::build().aria_label(
          copy(state.locale, "Account", "账户") + " · " + name,
        ),
        [
          navigation_glyph(
            "M16 8a4 4 0 1 1-8 0 4 4 0 0 1 8 0ZM4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1",
          ),
          @html.span(class="portal-menu-label", name),
        ],
      ),
      @html.div(class="portal-options", [
        @html.strong(class="portal-menu-heading", name),
        enterprise_nav_link(state, emit, AccountAccess),
        @html.a(
          class="portal-action",
          href="/docs/",
          copy(state.locale, "Documentation", "使用文档"),
        ),
        guide_link(state, tutorial_page(state.route), false),
        @html.select(
          id="enterprise-locale",
          on_change=text_command(emit, value => {
            LocaleChanged(@i18n.parse_locale(value))
          }),
          attrs=@html.Attrs::build().aria_label(
            enterprise_copy(state.locale, InterfaceLanguage),
          ),
          [
            for lang in [@i18n.ChineseSimplified, English] => {
              @html.option(
                value=lang.storage_value(),
                selected=state.locale == lang,
                lang.label(),
              )
            }
          ],
        ),
        if logout is Some(action) {
          @html.button(
            type_="button",
            class="portal-action portal-logout",
            on_click=action,
            copy(state.locale, "Log out", "退出登录"),
          )
        } else {
          @html.nothing
        },
      ]),
    ],
  )
}

///|
fn navigation(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
  logout~ : @rabbita.Cmd? = None,
) -> @rabbita.Html {
  let notifications = route_label(state.locale, Notifications)
  let unread = state.notifications.count_if(item => item.lifecycle == Unread)
  @html.header(class="portal-header", [
    @html.div(class="portal-bar", [
      @html.button(
        type_="button",
        class="portal-home",
        title=route_label(state.locale, Overview),
        attrs=@html.Attrs::build()
          .aria_label(route_label(state.locale, Overview))
          .aria_current(if state.route == Overview { "page" } else { "false" }),
        on_click=command(emit, Navigate(Overview)),
        [
          @html.img(
            src="/user/assets/platform-logo-light.png",
            width=36,
            height=36,
            alt="",
          ),
          @html.strong("能源谷“创未来”生态街区"),
        ],
      ),
      @html.nav(
        id="enterprise-navigation",
        attrs=@html.Attrs::build().aria_label(
          enterprise_copy(state.locale, EnterpriseNavigation),
        ),
        [
          enterprise_nav_link(state, emit, MachineAccess),
          enterprise_nav_link(state, emit, Models),
          enterprise_nav_link(state, emit, DesktopIde),
        ],
      ),
      @html.div(class="portal-utilities", [
        organization_menu(state, emit),
        @html.button(
          type_="button",
          title=notifications,
          class="portal-inbox",
          attrs=@html.Attrs::build()
            .aria_label(
              if unread > 0 {
                notifications + " · " + unread.to_string()
              } else {
                notifications
              },
            )
            .aria_current(
              if state.route == Notifications {
                "page"
              } else {
                "false"
              },
            ),
          on_click=command(emit, Navigate(Notifications)),
          [
            navigation_glyph(
              "M18 10a6 6 0 0 0-12 0c0 5-3 5-3 7h18c0-2-3-2-3-7ZM10 20a2.5 2.5 0 0 0 4 0M12 4V2",
            ),
            if unread > 0 {
              @html.span(class="portal-unread", unread.to_string())
            } else {
              @html.nothing
            },
          ],
        ),
        account_menu(state, emit, logout),
      ]),
    ]),
  ])
}

///|
fn enterprise_navigation_styles() -> String {
  (
    #|.enterprise-root{min-width:0;--nav-active:#15362f;--nav-focus:var(--mint);--nav-subtle:#b2c4c8}
    #|.portal-header{position:sticky;top:0;z-index:20;background:var(--panel);border-bottom:1px solid var(--line)}
    #|.portal-bar{max-width:90rem;margin:auto;padding:0 var(--ln-gutter);display:grid;grid-template-columns:auto auto minmax(0,1fr);gap:clamp(1rem,3vw,3rem);align-items:center;min-height:4.5rem}
    #|.portal-bar button,.portal-bar a,.portal-menu>summary{font:inherit;font-weight:575;min-height:44px;cursor:pointer;color:var(--nav-subtle);background:none;border:none;border-radius:.5rem;text-decoration:none;display:inline-flex;align-items:center;gap:.625rem;padding:.625rem .75rem;overflow-wrap:anywhere}
    #|.portal-bar :is(button,a,summary):hover{color:var(--ink);background:var(--panel2)}
    #|.portal-bar :is(button,a,summary,select):focus-visible{outline:2px solid var(--nav-focus);outline-offset:2px}
    #|.portal-bar [aria-current=page],.portal-menu:has([aria-current=page])>summary,.portal-menu[open]>summary{background:var(--nav-active);color:var(--mint);font-weight:700}
    #|.portal-bar .portal-home{padding:.25rem;color:var(--ink);white-space:nowrap}
    #|.portal-home img{border-radius:.45rem}.portal-home strong{font-size:.9375rem}
    #|#enterprise-navigation,.portal-utilities{display:flex;align-items:center;gap:.25rem;min-width:0}
    #|#enterprise-navigation button{min-width:4.25rem;font-size:1rem;justify-content:center}
    #|.portal-utilities{justify-content:flex-end}.portal-utilities .portal-inbox{position:relative;justify-content:center;min-width:44px}
    #|.portal-unread{position:absolute;top:0;right:0;min-width:1.125rem;padding:.0625rem .25rem;font-size:.6875rem;color:#06251a;background:var(--mint);border-radius:1rem;font-variant-numeric:tabular-nums}
    #|.portal-menu{position:relative;min-width:0}.portal-menu summary{list-style:none;max-width:100%}.portal-menu summary::-webkit-details-marker{display:none}
    #|.portal-menu-label{overflow:hidden;text-overflow:ellipsis;white-space:nowrap;max-width:15rem}.portal-account .portal-menu-label{max-width:9rem}
    #|.portal-glyph{display:inline-flex;flex:none}.portal-company>summary{gap:.375rem}.portal-company .portal-glyph svg{width:16px}
    #|.portal-options{position:absolute;inset:calc(100% + .4rem) 0 auto auto;display:grid;gap:.125rem;width:min(19rem,calc(100vw - 2rem));padding:.5rem;background:var(--panel2);border:1px solid #36505b;border-radius:.75rem;max-height:calc(100dvh - 5rem);overflow:auto;overscroll-behavior:contain;z-index:1}
    #|.portal-options :is(button,a){width:100%;justify-content:start;text-align:left;color:var(--ink);font-weight:500}
    #|.portal-options :is(button,a):hover{background:#1e353f}.portal-options select{min-height:44px;border:1px solid #43606c;border-radius:.5rem;background:var(--bg);color:var(--ink);font:inherit;width:100%;min-width:0;padding:0 .6rem}
    #|.portal-options .portal-menu-heading{padding:.5rem .75rem;color:var(--nav-subtle);overflow-wrap:anywhere}
    #|.portal-options .portal-logout{margin-top:.5rem}.enterprise-root .portal-title{font-size:1.5rem;line-height:1.35;letter-spacing:-.015em;margin:0 0 1.25rem;overflow-wrap:anywhere}
    #|#enterprise-main{scroll-margin-top:5rem}.enterprise-root :is(input,select,textarea,button,summary,a){scroll-margin-top:5rem}
    #|@media(max-width:67rem){.portal-home strong,.portal-account>summary .portal-menu-label{display:none}.portal-account>summary{min-width:44px;justify-content:center}.portal-home{min-width:44px}}
    #|@media(max-width:47rem){.portal-bar{position:relative;grid-template-columns:auto minmax(0,1fr);gap:.25rem .625rem;padding:.5rem 1rem .375rem}.portal-utilities{grid-column:2;grid-row:1}.portal-menu{position:static}.portal-options{inset:3.5rem 1rem auto auto}.portal-company>summary{padding-inline:.5rem}.portal-options select{font-size:1rem}#enterprise-navigation{grid-column:1/-1;display:grid;grid-template-columns:repeat(3,minmax(0,1fr))}#enterprise-navigation .portal-action{font-size:.9375rem;min-width:0;padding-inline:.125rem}.portal-options{max-height:calc(100dvh - 4.5rem)}#enterprise-main,.enterprise-root :is(input,select,textarea,button,summary,a){scroll-margin-top:7.5rem}.enterprise-root .portal-title{font-size:1.25rem;margin-bottom:1rem}}
    #|@media(max-width:23rem){#enterprise-navigation .portal-action{font-size:.8125rem}.portal-bar{padding-inline:.625rem}}
    #|@media(max-height:28rem){.portal-header{position:relative}}
  )
}
