///|
fn costs_view(
  state : EnterpriseState,
  emit : @rabbita.Emit[EnterpriseMessage]?,
) -> @rabbita.Html {
  guard billing_membership(state) is Some(_) else {
    return @html.p(
      class="empty",
      copy(
        state.locale,
        "Ask your company administrator for billing access.",
        "请联系企业管理员开通费用查看权限。",
      ),
    )
  }
  let centers = enterprise_copy(state.locale, CostCenters)
  let rows = [
    for center in state.cost_centers => {
      @html.tr([
        @html.td([
          @html.strong(center.display_name),
          @controls.advanced(enterprise_copy(state.locale, AdvancedSettings), [
            copy_detail(state, emit, center.cost_center_id),
          ]),
        ]),
        @html.td(center.project_count.to_string()),
        @html.td(center.provisional_spend),
        @html.td(center.budget_posture),
      ])
    }
  ]
  @html.div(class="page-stack", [
    @html.h2(enterprise_copy(state.locale, UsageAndCostAllocation)),
    finalized_period_payment_view(state, emit),
    @html.section(class="section-heading", [
      @html.div(class="metric", [
        @html.span(enterprise_copy(state.locale, ProvisionalCharges)),
        @html.strong(state.provisional_spend),
      ]),
      if rows.is_empty() {
        @html.nothing
      } else {
        @html.button(
          type_="button",
          class="quiet-button",
          disabled=state.loading,
          on_click=command(emit, ExportCosts),
          enterprise_copy(state.locale, ExportCostsCsv),
        )
      },
    ]),
    if rows.is_empty() {
      @html.p(
        class="empty",
        enterprise_copy(state.locale, CommercialStateIsNotConfiguredFor),
      )
    } else {
      @html.details(class="data-table-panel provider-history", [
        @html.summary(centers + " · " + rows.length().to_string()),
        @html.div(
          class="table-scroll",
          attrs=@html.Attrs::build()
            .tabindex(0)
            .role("region")
            .aria_label(centers),
          [
            @html.table([
              @html.thead([
                @html.tr([
                  @html.th(enterprise_copy(state.locale, CostCenter)),
                  @html.th(enterprise_copy(state.locale, Projects)),
                  @html.th(enterprise_copy(state.locale, Spend)),
                  @html.th(enterprise_copy(state.locale, Status)),
                ]),
              ]),
              @html.tbody(rows),
            ]),
          ],
        ),
      ])
    },
  ])
}
