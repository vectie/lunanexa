///|
fn quote_blockers(state : OfflineCommerceState) -> Array[String] {
  state.readiness_blocker_codes.filter(code => {
    @offline.offline_blocker_applies(code, [
      ApprovedLegalTemplates,
      FinanceLegalPolicy,
    ])
  })
}

///|
fn quote_readiness_notice(state : OfflineCommerceState) -> @rabbita.Html {
  let blockers = quote_blockers(state)
  if blockers.is_empty() {
    return @html.nothing
  }
  let notice = if blockers.contains("ReadinessEvidenceMissing") {
    copy(
      state.locale,
      "Commerce readiness proof is missing. The draft is retained.",
      "商务验收凭证未配置，草稿已保留。",
    )
  } else if blockers.contains("ReadinessEvidenceExpired") {
    copy(
      state.locale,
      "Commerce readiness proof has expired. The draft is retained.",
      "商务验收凭证已过期，草稿已保留。",
    )
  } else {
    copy(
      state.locale,
      "Commerce setup is not ready for a quote. The draft is retained.",
      "商务配置尚未就绪，暂不能报价。草稿已保留。",
    )
  }
  @html.div(class="notice is-warning", [
    @html.p(notice),
    @html.details([
      @html.summary(
        copy(state.locale, "View missing setup", "查看配置缺项"),
      ),
      @html.ul([ for code in blockers => @html.li(@html.code(code)) ]),
    ]),
  ])
}
