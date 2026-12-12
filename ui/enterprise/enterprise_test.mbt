///|
test "enterprise portal separates customer requests from operator assignment" {
  let state = @enterprise.demo_state()
  let agreements = @enterprise.render({ ..state, route: Agreements, })
  let requests = @enterprise.render({ ..state, route: LeaseRequests, })
  let models = @enterprise.render({ ..state, route: Models, })
  let desktop = @enterprise.render({ ..state, route: DesktopIde, })
  assert_true(agreements.contains("Enterprise capacity framework"))
  assert_true(agreements.contains("Review &amp; sign"))
  assert_true(requests.contains("Submit lease request"))
  assert_true(requests.contains("Business justification"))
  assert_true(requests.contains("<summary>Advanced</summary>"))
  assert_true(requests.contains("Do not enter a password"))
  assert_true(requests.contains(">Applications</button>"))
  assert_false(desktop.contains("SECURE WEBIDE HANDOFF"))
  assert_true(desktop.contains("Refresh model and access"))
  assert_false(desktop.contains("href=\"/workbench/\""))
  assert_true(models.contains("Shared model catalog"))
  assert_false(models.contains("Managed centrally"))
  assert_false(models.contains("65536 MiB"))
  assert_false(models.contains("/data/models"))
  assert_true(models.contains("Usage &amp; costs"))
  assert_true(models.contains(">Compute</button>"))
  assert_true(models.contains(">Models</button>"))
  assert_true(models.contains(">Orders &amp; documents</button>"))
  assert_true(models.contains("aria-current=\"page\""))
  assert_true(models.contains("prefers-reduced-motion:reduce"))
}

///|
test "returning to orders does not replay an obsolete success notice" {
  let state = @enterprise.demo_state()
  let with_notice = {
    ..state,
    offline_commerce: {
      ..state.offline_commerce,
      success_message: Some("Draft order created"),
    },
  }
  let reopened = with_notice.update(Navigate(OfflineCommerce))
  assert_eq(reopened.offline_commerce.success_message, None)
  assert_eq(
    reopened.offline_commerce.orders,
    with_notice.offline_commerce.orders,
  )
}

///|
test "company administrator can invite members in UI without sharing a WebIDE" {
  let state = @enterprise.demo_state()
  let html = @enterprise.render({ ..state, route: AccountAccess, })
  assert_true(html.contains("Invite a company member"))
  assert_true(html.contains("Create member invitation"))
  assert_true(html.contains("member-invite-email"))
  let company = state.organizations[0]
  let pending = @enterprise.render({
    ..state,
    route: AccountAccess,
    organizations: [
      {
        ..company,
        organization: { ..company.organization, state: PendingVerification, },
      },
    ],
  })
  assert_true(
    pending.contains("Company registration is awaiting platform review"),
  )
}

///|
test "enterprise WebIDE shows one connection status and next action" {
  let state = @enterprise.demo_state()
  let ready = @enterprise.render({ ..state, route: DesktopIde, })
  assert_true(ready.contains("Refresh model and access"))
  assert_false(ready.contains("Your access journey"))
  assert_false(ready.contains("Your access is ready"))
  assert_true(ready.contains(">Ready</p>"))
  assert_true(ready.contains("Open Desktop WebIDE"))
  guard state.desktop_client is Some(client) else {
    fail("demo desktop client is required")
  }
  let blocked = @enterprise.render({
    ..state,
    route: DesktopIde,
    desktop_client: Some({
      ..client,
      contract_ready: false,
      workspace_ready: false,
      ready: false,
      blocker_codes: ["EffectiveMasterLeaseRequired"],
    }),
  })
  assert_true(blocked.contains("Complete the MasterLease"))
  assert_true(blocked.contains("Complete MasterLease"))
  assert_true(blocked.contains("Refresh model and access"))
  assert_false(blocked.contains("disabled>Complete MasterLease"))
}

///|
test "enterprise locale control renders Chinese and preserves opaque data" {
  let state = @enterprise.demo_state()
  let chinese = state.update(LocaleChanged(ChineseSimplified))
  let html = @enterprise.render({ ..chinese, route: Models, })
  assert_true(html.contains("界面语言"))
  assert_true(html.contains("共享模型目录"))
  assert_false(html.contains("中央托管"))
  assert_true(html.contains("qwen3-32b"))
  assert_true(html.contains("text.default"))
  assert_false(html.contains("/data/models"))
}

///|
test "customer notification inbox is bilingual and keeps opaque receipts" {
  let state = @enterprise.demo_state_at(1786320000000L)
  let english = @enterprise.render({ ..state, route: Notifications, })
  assert_true(english.contains("Notification inbox"))
  assert_true(english.contains("Machine access is ready"))
  assert_true(english.contains("Mark as read"))
  assert_true(english.contains("Delivery preferences"))
  assert_true(english.contains("class=\"notification-preferences\""))
  assert_true(
    english.contains("<summary id=\"notification-preferences-title\""),
  )
  assert_true(english.contains("<details class=\"notification-reference\""))
  assert_true(english.contains("Disable email"))
  assert_true(english.contains("In-app delivery always remains enabled"))
  assert_true(english.contains("exclusive-lease:demo:5"))
  assert_true(english.contains("2026-08-10 07:30:00 北京时间"))
  assert_false(english.contains(">1786318200000<"))
  let chinese = @enterprise.render({
    ..state,
    route: Notifications,
    locale: ChineseSimplified,
  })
  assert_true(chinese.contains("通知收件箱"))
  assert_true(chinese.contains("机器访问已就绪"))
  assert_true(chinese.contains("标记为已读"))
  assert_true(chinese.contains("投递偏好"))
  assert_true(chinese.contains("关闭邮件"))
  assert_true(chinese.contains("exclusive-lease:demo:5"))
}

///|
test "enterprise machine route shows safe live access without topology" {
  let state = @enterprise.demo_state()
  let english = @enterprise.render({ ..state, route: MachineAccess, })
  assert_true(english.contains("My machine access"))
  assert_true(english.contains("assigned-machine:exclusive-lease-demo"))
  assert_true(english.contains("End access early"))
  assert_false(english.contains("node_id"))
  assert_false(english.contains("access_credential_ref"))
  let chinese = @enterprise.render({
    ..state,
    route: MachineAccess,
    locale: ChineseSimplified,
  })
  assert_eq(state.machine_access.locale, English)
  assert_true(chinese.contains("我的机器访问"))
  assert_true(chinese.contains("已就绪"))
  assert_true(chinese.contains("提前结束访问"))
  assert_false(chinese.contains("My machine access"))
  assert_false(chinese.contains(">Ready<"))
}

///|
test "lease form requires every bounded field" {
  let state = @enterprise.demo_state()
  assert_true(@enterprise.lease_form_valid(state))
  assert_false(@enterprise.lease_form_valid({ ..state, agreements: [], }))
  let blocked = @enterprise.render({
    ..state,
    route: LeaseRequests,
    agreements: [],
  })
  assert_true(blocked.contains("An executed machine agreement is required"))
  assert_false(@enterprise.lease_form_valid({ ..state, unix_username: "", }))
  assert_false(
    @enterprise.lease_form_valid({ ..state, unix_username: "root", }),
  )
  assert_false(
    @enterprise.lease_form_valid({ ..state, unix_username: "Alice", }),
  )
  assert_false(@enterprise.lease_form_valid({ ..state, model_ids: "", }))
  assert_false(@enterprise.lease_form_valid({ ..state, loading: true, }))
  let invalid = @enterprise.render({
    ..state,
    route: LeaseRequests,
    unix_username: "root",
  })
  assert_true(invalid.contains("aria-invalid=\"true\""))
  assert_true(invalid.contains("non-reserved lowercase Unix username"))
}

///|
test "customer offline order route explains evidence upload in both languages" {
  let state = @enterprise.demo_state()
  let english = @enterprise.render({ ..state, route: OfflineCommerce, })
  assert_true(english.contains("Orders and offline documents"))
  assert_true(english.contains("Upload Executed contract scan"))
  let chinese = @enterprise.render({
    ..state,
    route: OfflineCommerce,
    locale: ChineseSimplified,
  })
  assert_eq(state.offline_commerce.locale, English)
  assert_true(chinese.contains("订单与线下材料"))
  assert_true(chinese.contains("上传已盖章合同扫描件"))
}

///|
test "tenant-provided content is escaped" {
  let state = @enterprise.demo_state()
  let html = @enterprise.render({
    ..state,
    route: LeaseRequests,
    justification: "<script>alert(1)</script>",
    lease_requests: [
      {
        ..state.lease_requests[0],
        submission: {
          ..state.lease_requests[0].submission,
          justification: "<img src=x onerror=alert(1)>",
        },
      },
    ],
  })
  assert_false(html.contains("<script>alert(1)</script>"))
  assert_false(html.contains("<img src=x onerror=alert(1)>"))
  assert_true(html.contains("&lt;img src=x onerror=alert(1)&gt;"))
}

///|
test "account route presents identity membership sessions and key lifecycle" {
  let state = @enterprise.demo_state()
  let expired : @enterprise.ApiCredentialView = {
    ..state.api_keys[0],
    key_id: "key-expired",
    display_name: "Expired integration",
    expires_unix_ms: state.machine_access.now_unix_ms - 1L,
  }
  let html = @enterprise.render({
    ..state,
    route: AccountAccess,
    api_keys: [..state.api_keys, expired],
  })
  assert_true(html.contains("Account &amp; API keys"))
  assert_true(html.contains("Alice Chen"))
  assert_true(html.contains("alice@example.invalid"))
  assert_true(html.contains("<details class=\"key-help\""))
  assert_false(
    html.contains("Authentication is supplied by the trusted ingress"),
  )
  assert_true(html.contains("Organization administrator"))
  assert_true(html.contains("session-demo-current"))
  assert_true(html.contains("<details class=\"account-technical-details\""))
  assert_true(html.contains("Technical identifiers and active sessions"))
  assert_true(html.contains("Research notebook"))
  assert_true(html.contains("Active"))
  assert_true(html.contains("Revoked"))
  assert_true(html.contains("Expired"))
  assert_true(html.contains("Create a replacement key, update your client"))
  assert_false(html.contains("secret_sha256"))
  let old_session : @enterprise.BrowserSessionView = {
    ..state.browser_sessions[0],
    session_id: "session-old",
    expires_unix_ms: state.machine_access.now_unix_ms - 1L,
  }
  let filtered = @enterprise.render({
    ..state,
    route: AccountAccess,
    browser_sessions: [state.browser_sessions[0], old_session],
  })
  assert_false(filtered.contains("session-old"))
}

///|
test "API key dialogs expose accessible semantics and one-time erasure" {
  let state = @enterprise.demo_state()
  let issue = @enterprise.render({
    ..state.update(OpenApiKeyIssue),
    route: AccountAccess,
  })
  assert_true(issue.contains("role=\"dialog\""))
  assert_true(issue.contains("aria-modal=\"true\""))
  assert_true(issue.contains("Copy secret") == false)
  let with_secret = {
    ..state,
    route: AccountAccess,
    one_time_api_key_secret: Some({
      key_id: "key-new",
      display_name: "New integration",
      secret: "lnx_example_one_time_secret",
      allowed_models: ["text.default"],
      api_base_url: None,
      tenant_ref: "tenant-demo",
      memory_ceiling_mib: Some(4096),
      hosted_output_limit: None,
    }),
  }
  let revealed = @enterprise.render(with_secret)
  assert_true(revealed.contains("role=\"alertdialog\""))
  assert_true(revealed.contains("Copy secret"))
  assert_false(revealed.contains("<summary>Reveal API key</summary>"))
  assert_false(revealed.contains("lnx_example_one_time_secret"))
  let erased = with_secret.update(DismissOneTimeApiKeySecret)
  assert_false(
    @enterprise.render(erased).contains("lnx_example_one_time_secret"),
  )
  let account = { ..state, route: AccountAccess, }
  let revoke = @enterprise.render(
    account.update(BeginRevokeApiKey("key-notebook-active")),
  )
  assert_true(revoke.contains("Requests using this key will fail immediately"))
  assert_true(revoke.contains("role=\"alertdialog\""))
}

///|
test "account route is bilingual and API key issue validation is bounded" {
  let state = @enterprise.demo_state()
  let ready = {
    ..state,
    api_key_issue_draft: {
      ..state.api_key_issue_draft,
      display_name: "Notebook client",
    },
  }
  assert_true(@enterprise.api_key_issue_valid(ready))
  assert_false(
    @enterprise.api_key_issue_valid({
      ..ready,
      api_key_issue_draft: {
        ..ready.api_key_issue_draft,
        model_list_scope: false,
        inference_scope: false,
      },
    }),
  )
  let chinese = @enterprise.render({
    ..state,
    route: AccountAccess,
    locale: ChineseSimplified,
  })
  assert_true(chinese.contains("身份与成员资格"))
  assert_true(chinese.contains("浏览器会话"))
  assert_true(chinese.contains("创建 API 密钥"))
  assert_true(
    chinese.contains(
      "创建新密钥并更新客户端后，再撤销旧密钥",
    ),
  )
}

///|
test "empty API keys belong to the selected company and allow a new key" {
  let state = {
    ..@enterprise.demo_state(),
    route: AccountAccess,
    locale: English,
    api_keys: [],
  }
  let html = @enterprise.render(state)
  assert_true(html.contains("You have no API keys for this company."))
  assert_true(html.contains("title=\"Create a scoped API key\""))
  let chinese = @enterprise.render({ ..state, locale: ChineseSimplified, })
  assert_true(chinese.contains("您在此企业暂无 API 密钥。"))
  assert_true(state.update(OpenApiKeyIssue).api_key_issue_open)
}

///|
test "free trial shows one clear action, limits, and no machine promise" {
  let state = @enterprise.demo_state()
  let trial : @enterprise.TrialEntitlementView = {
    consumed_requests: Some(7L),
    max_output_tokens: None,
    trial_id: "trial-alice",
    organization_id: "org-northstar",
    tenant_ref: "tenant-northstar",
    project_id: "trial-project-alice",
    allowed_models: ["text.qwen"],
    maximum_requests: 100L,
    starts_unix_ms: state.machine_access.now_unix_ms - 1000L,
    expires_unix_ms: state.machine_access.now_unix_ms + 86400000L,
    api_key_id: None,
    revoked_unix_ms: None,
  }
  let overview = @enterprise.render({
    ..state,
    route: Overview,
    trial: Some(trial),
  })
  assert_true(overview.contains("Your trial is ready"))
  assert_true(overview.contains("<details class=\"trial-api-settings\">"))
  assert_true(overview.contains("class=\"primary-action external-action\""))
  assert_true(overview.contains("7/100"))
  assert_true(overview.contains("Create trial API key"))
  assert_true(overview.contains("100"))
  assert_true(overview.contains("text.qwen"))
  assert_true(overview.contains("never grants SSH or exclusive machine access"))
  let onboarding = { ..state, trial: Some(trial), }.update(
    SelfService(SelectProduct(BareGpu)),
  )
  assert_true(onboarding.self_service.step is Organization)
  let onboarding_html = @enterprise.render(onboarding)
  assert_true(onboarding_html.contains("Create a company or join one"))
  assert_false(onboarding_html.contains("Organization ready"))
  let expired_onboarding = {
    ..state,
    trial: Some({ ..trial, revoked_unix_ms: Some(1L), }),
  }.update(SelfService(SelectProduct(DedicatedMaaS)))
  assert_true(expired_onboarding.self_service.step is Organization)
  let shared = { ..state, trial: Some(trial), }.update(
    SelfService(SelectProduct(SharedMaaS)),
  )
  assert_true(shared.self_service.step is Organization)
  assert_true(
    @enterprise.render(shared).contains("Create a company or join one"),
  )
  let account = @enterprise.render({
    ..state,
    route: AccountAccess,
    trial: Some({ ..trial, api_key_id: Some("trial-key"), }),
  })
  assert_true(
    account.contains("one-time trial API key has already been issued"),
  )
  assert_true(account.contains("disabled"))
  let chinese = @enterprise.render({
    ..state,
    route: Overview,
    locale: ChineseSimplified,
    trial: Some(trial),
  })
  assert_true(chinese.contains("您的体验已就绪"))
  assert_true(chinese.contains("不会授予 SSH 或独占机器权限"))
}

///|
test "cost checkout derives authority fields and exposes complete states" {
  let state = @enterprise.demo_state()
  let quote = @enterprise.payment_checkout_quote(state).unwrap()
  assert_true(@enterprise.payment_checkout_available(state))
  let ready = @enterprise.render({ ..state, route: Costs, })
  assert_true(ready.contains("Online payment"))
  assert_true(ready.contains("CNY 18,420.00"))
  assert_true(ready.contains("1842000 minor units"))
  assert_true(ready.contains("Currency / scale"))
  assert_true(ready.contains("CNY / 2"))
  assert_true(ready.contains("period-2026-08"))
  assert_true(ready.contains(quote.display_period))
  assert_true(ready.contains("Create secure checkout"))
  assert_true(ready.contains("Paid"))
  let loading = state.update(SubmitPaymentCheckout(quote.period_id))
  assert_true(loading.payment_checkout_loading)
  assert_false(@enterprise.payment_checkout_available(loading))
  let loading_html = @enterprise.render({ ..loading, route: Costs, })
  assert_true(loading_html.contains("Creating secure checkout…"))
  let empty = @enterprise.render({
    ..state,
    route: Costs,
    provider_requests: [],
  })
  assert_true(empty.contains("No online payment requests yet."))
  let expired_checkout = {
    ..state.provider_requests[0],
    state: Submitted,
    expected_amount_minor: Some(1842000L),
    entitlement_transaction_ref_sha256: Some(
      quote.entitlement_transaction_ref_sha256,
    ),
    action_url: Some("https://pay.example.invalid/expired"),
    action_expires_unix_ms: Some(state.machine_access.now_unix_ms - 1L),
  }
  let renewable = @enterprise.render({
    ..state,
    route: Costs,
    provider_requests: [expired_checkout],
  })
  assert_true(renewable.contains("Checkout link expired"))
  assert_true(renewable.contains("Renew secure checkout"))
  assert_false(
    renewable.contains("href=\"https://pay.example.invalid/expired\""),
  )
  let chinese = @enterprise.render({
    ..state,
    route: Costs,
    locale: ChineseSimplified,
  })
  assert_true(chinese.contains("在线支付"))
  assert_true(chinese.contains("账期"))
  assert_true(chinese.contains("创建安全支付请求"))
}

///|
test "only the selected billing period can create or renew a checkout" {
  let base = @enterprise.demo_state()
  let newest = base.payment_checkout_quotes[0]
  let older = base.payment_checkout_quotes[1]
  let expired = {
    ..base.provider_requests[0],
    state: Submitted,
    action_url: Some("https://pay.example.invalid/older-expired"),
    action_expires_unix_ms: Some(base.machine_access.now_unix_ms - 1L),
  }
  let state = { ..base, route: Costs, provider_requests: [expired], }
  assert_eq(@enterprise.payment_checkout_quote(state), Some(newest))
  let newest_view = @enterprise.render(state)
  assert_true(newest_view.contains("Create secure checkout"))
  assert_false(newest_view.contains("Renew secure checkout"))
  assert_true(newest_view.contains("<strong>\{older.display_period}</strong>"))
  assert_false(
    newest_view.contains("https://pay.example.invalid/older-expired"),
  )
  let stale_old_click = state.update(SubmitPaymentCheckout(older.period_id))
  assert_false(stale_old_click.payment_checkout_loading)
  assert_eq(stale_old_click.selected_payment_period, None)
  let selected = state.update(SelectPaymentPeriod(older.period_id))
  assert_eq(@enterprise.payment_checkout_quote(selected), Some(older))
  let older_view = @enterprise.render(selected)
  assert_true(older_view.contains("Renew secure checkout"))
  assert_false(older_view.contains("Create secure checkout"))
  assert_false(
    selected.update(SubmitPaymentCheckout(newest.period_id)).payment_checkout_loading,
  )
  let submitted = selected.update(SubmitPaymentCheckout(older.period_id))
  assert_true(submitted.payment_checkout_loading)
  assert_eq(submitted.selected_payment_period, Some(older.period_id))
  assert_eq(
    submitted.update(SelectPaymentPeriod(newest.period_id)).selected_payment_period,
    Some(older.period_id),
  )
}

///|
test "the newest paid bill leaves an older payable bill selected" {
  let base = @enterprise.demo_state()
  let newest = base.payment_checkout_quotes[0]
  let older = base.payment_checkout_quotes[1]
  let paid = {
    ..base.provider_requests[0],
    expected_amount_minor: Some(newest.expected_amount_minor),
    entitlement_transaction_ref_sha256: Some(
      newest.entitlement_transaction_ref_sha256,
    ),
  }
  let state = { ..base, route: Costs, provider_requests: [paid], }
  assert_eq(@enterprise.payment_checkout_quote(state), Some(older))
  assert_true(@enterprise.payment_checkout_available(state))
  let payment = @enterprise.render(state)
  assert_true(payment.contains("class=\"checkout-total\">CNY 9,200.00</dd>"))
  assert_true(payment.contains("Create secure checkout"))
  let stale = { ..state, selected_payment_period: Some("missing-period"), }
  assert_eq(@enterprise.payment_checkout_quote(stale), Some(older))
  let settled = state.update(SelectPaymentPeriod(newest.period_id))
  assert_eq(@enterprise.payment_checkout_quote(settled), Some(newest))
  assert_false(@enterprise.payment_checkout_available(settled))
  assert_false(@enterprise.render(settled).contains("Create secure checkout"))
}

///|
test "only a current company and selected period expose the safe checkout link" {
  let base = @enterprise.demo_state()
  let newest = base.payment_checkout_quotes[0]
  let older = base.payment_checkout_quotes[1]
  let older_url = "https://pay.example.invalid/older-ready"
  let active = {
    ..base.provider_requests[0],
    state: Submitted,
    action_url: Some(older_url),
    action_expires_unix_ms: Some(base.machine_access.now_unix_ms + 60000L),
  }
  let foreign = {
    ..active,
    organization_id: "org-foreign",
    expected_amount_minor: Some(newest.expected_amount_minor),
    entitlement_transaction_ref_sha256: Some(
      newest.entitlement_transaction_ref_sha256,
    ),
    action_url: Some("https://pay.example.invalid/foreign"),
  }
  let state = { ..base, route: Costs, provider_requests: [active, foreign], }
  let html = @enterprise.render(state)
  assert_true(@enterprise.payment_checkout_available(state))
  assert_false(html.contains(older_url))
  assert_false(html.contains("https://pay.example.invalid/foreign"))
  let archived = @enterprise.render({
    ..state,
    payment_checkout_quotes: [],
    provider_requests: [active],
  })
  assert_true(archived.contains("<strong>Payment</strong>"))
  assert_false(archived.contains(older_url))
  let selected = state.update(SelectPaymentPeriod(older.period_id))
  assert_false(@enterprise.payment_checkout_available(selected))
  let action = @enterprise.render(selected)
  assert_true(action.contains("href=\"\{older_url}\""))
  assert_true(action.contains("rel=\"noopener noreferrer\""))
  let blocked = @enterprise.render({
    ..selected,
    provider_requests: [
      { ..active, action_url: Some("http://pay.example.invalid/insecure"), },
    ],
  })
  assert_false(blocked.contains("http://pay.example.invalid/insecure"))
  assert_true(blocked.contains("provider link was blocked"))
  let nonbilling = {
    ..selected,
    membership: selected.membership.map(membership => {
      ..membership,
      roles: [Developer],
    }),
  }
  assert_false(@enterprise.payment_checkout_available(nonbilling))
  assert_false(@enterprise.render(nonbilling).contains(older_url))
}

///|
test "qualified signature handoff is explicit HTTPS-only and renewable" {
  let state = @enterprise.demo_state()
  let agreement = {
    ..state.agreements[0],
    state: SignatureRequested,
    generation: 2L,
    signer_subject_ref: Some("subject-alice"),
    signature_request_receipt: Some("portal-signature:demo"),
  }
  let ready = @enterprise.render({
    ..state,
    route: Agreements,
    agreements: [agreement],
  })
  assert_true(ready.contains("Continue with signature provider"))
  assert_true(
    ready.contains("href=\"https://sign.example.invalid/ceremony/demo\""),
  )
  assert_true(ready.contains("target=\"_blank\""))
  assert_true(ready.contains("rel=\"noopener noreferrer\""))
  assert_false(ready.contains("location.assign"))
  let unsafe_record = {
    ..state.provider_requests[1],
    action_url: Some("http://sign.example.invalid/unsafe"),
  }
  let blocked = @enterprise.render({
    ..state,
    route: Agreements,
    agreements: [agreement],
    provider_requests: [unsafe_record],
  })
  assert_true(blocked.contains("provider link was blocked"))
  assert_false(blocked.contains("href=\"http://sign.example.invalid/unsafe\""))
  let expired_record = {
    ..unsafe_record,
    state: Submitted,
    action_url: Some("https://sign.example.invalid/expired"),
    action_expires_unix_ms: Some(state.machine_access.now_unix_ms - 1L),
  }
  let expired = @enterprise.render({
    ..state,
    route: Agreements,
    agreements: [agreement],
    provider_requests: [expired_record],
  })
  assert_true(expired.contains("Signing link expired"))
  assert_true(expired.contains("Renew signing session"))
  let terminal = @enterprise.render({
    ..state,
    route: Agreements,
    agreements: [agreement],
    provider_requests: [{ ..expired_record, state: Expired, }],
  })
  assert_true(terminal.contains("Signing link expired"))
  assert_false(terminal.contains("Renew signing session"))
  assert_true(
    @enterprise.valid_provider_action_url("https://sign.example.test/a"),
  )
  assert_false(
    @enterprise.valid_provider_action_url("http://sign.example.test/a"),
  )
  assert_false(
    @enterprise.valid_provider_action_url("https://user@sign.example.test/a"),
  )
  assert_false(
    @enterprise.valid_provider_action_url("https://sign.example.test/a#secret"),
  )
  let chinese = @enterprise.render({
    ..state,
    route: Agreements,
    locale: ChineseSimplified,
    agreements: [agreement],
  })
  assert_true(chinese.contains("前往签署服务商继续办理"))
  assert_true(chinese.contains("刷新状态"))
}

///|
test "self-service entry separates shared dedicated and exclusive GPU outcomes" {
  let state = @enterprise.demo_state()
  let overview = @enterprise.render({ ..state, route: Overview, })
  assert_true(overview.contains("What do you want to run?"))
  assert_false(overview.contains("Start with a quota-bound key"))
  assert_true(overview.contains("Deploy a private model endpoint"))
  assert_true(overview.contains("Rent exclusive GPU capacity"))
  assert_true(overview.contains(">Get started</button>"))
  let chinese = @enterprise.render({
    ..state,
    route: Overview,
    locale: ChineseSimplified,
  })
  assert_true(chinese.contains("您希望以哪种方式运行？"))
  assert_true(chinese.contains("部署专属模型端点"))
  assert_true(chinese.contains("租用独占 GPU 算力"))
}

///|
test "machine path requires organization and supports create or signed invite" {
  let state = {
    ..@enterprise.default_state(1786320000000L),
    route: SelfService,
  }
  let selected = state.update(SelfService(SelectProduct(DedicatedMaaS)))
  assert_eq(selected.route, SelfService)
  assert_eq(selected.self_service.step, Organization)
  let html = @enterprise.render(selected)
  assert_true(html.contains("Create a company or join one"))
  assert_true(html.contains("Legal name"))
  assert_true(html.contains("Registered address"))
  assert_true(html.contains("Billing contact"))
  assert_true(html.contains("Billing email"))
  assert_true(html.contains("Create company"))
  assert_true(html.contains("Join company"))
  assert_true(html.contains("aria-pressed=\"true\""))
  assert_false(html.contains("GET/POST /v1/portal/self/organizations"))
  assert_false(html.contains("POST /v1/portal/self/invitations:accept"))
  assert_false(html.contains("X-LunaNexa-Organization"))
  let join = selected.update(SelfService(ChooseOrganizationMode(JoinCompany)))
  let join_html = @enterprise.render(join)
  assert_true(join_html.contains("Invitation code"))
  assert_true(join_html.contains("Do not paste an organization ID"))
}

///|
test "company form validation is bounded and requires legal contact facts" {
  let empty = @enterprise.default_self_service_state()
  assert_false(@enterprise.company_creation_valid(empty))
  let ready = {
    ..empty,
    legal_name: "Northstar Research Ltd.",
    display_name: "Northstar Research",
    country_region: "CN",
    registered_address: "100 Science Road, Beijing",
    billing_contact_name: "Alice Chen",
    billing_email: "alice@example.invalid",
    registration_number: "TEST-ONLY-REGISTRATION",
  }
  assert_true(@enterprise.company_creation_valid(ready))
  assert_false(
    @enterprise.company_creation_valid({ ..ready, registration_number: "", }),
  )
  assert_true(
    @enterprise.company_creation_valid({
      ..ready,
      registration_number: "",
      subject_kind: "Individual",
    }),
  )
  assert_false(
    @enterprise.company_creation_valid({ ..ready, billing_email: "invalid", }),
  )
  assert_false(
    @enterprise.company_creation_valid({ ..ready, registered_address: "", }),
  )
  assert_false(
    @enterprise.company_creation_valid({ ..ready, action_loading: true, }),
  )
  assert_false(@enterprise.company_join_valid(empty))
  assert_true(
    @enterprise.company_join_valid({
      ..empty,
      invitation_code: "signed-invitation-token",
    }),
  )
}

///|
test "dedicated machine wizard exposes SKU region duration model and signed quote" {
  let state = @enterprise.demo_state()
  let capacity = @enterprise.render({ ..state, route: SelfService, })
  assert_true(capacity.contains("Order progress"))
  assert_true(capacity.contains("Choose capacity"))
  assert_true(capacity.contains("NVIDIA RTX 5060 Ti"))
  assert_true(capacity.contains("cn-north-1"))
  assert_true(capacity.contains("7 days"))
  assert_true(capacity.contains("text.default · qwen3-32b"))
  assert_true(capacity.contains("Review price"))
  assert_false(capacity.contains("Integration contract"))
  assert_false(capacity.contains("GET /v1/portal/self/machine-offerings"))
  assert_true(@enterprise.self_service_configuration_valid(state.self_service))
  assert_false(
    @enterprise.self_service_configuration_valid({
      ..state.self_service,
      region: "unknown",
    }),
  )
  assert_false(
    @enterprise.self_service_configuration_valid({
      ..state.self_service,
      model_selector: "",
    }),
  )
  let demo_quote = @enterprise.render({
    ..state,
    route: SelfService,
    self_service: { ..state.self_service, step: Quote, },
  })
  assert_true(demo_quote.contains("Demo quote preview only"))
  assert_false(demo_quote.contains(">Create order</button>"))
  let quote = @enterprise.render({
    ..state,
    route: SelfService,
    self_service: {
      ..state.self_service,
      step: Quote,
      quote: state.self_service.quote.map(value => {
        ..value,
        quote_id: "quote-fixture",
      }),
    },
  })
  assert_true(quote.contains("Review price and scope"))
  assert_true(quote.contains("CNY 1,444.80"))
  assert_true(quote.contains("sha256:demo-machine-terms"))
  assert_true(quote.contains("Payment follows order creation"))
  assert_true(quote.contains("Create order"))
}

///|
test "bare GPU quotes require a valid non-system Linux username" {
  let state = @enterprise.demo_state()
  let bare_offering = state.self_service.offerings
    .iter()
    .find_first(offering => offering.kind == BareGpu)
    .unwrap()
  let bare = {
    ..state.self_service,
    selected_product: Some(BareGpu),
    selected_offering_id: bare_offering.offering_id,
    region: bare_offering.regions[0],
    model_selector: "",
    unix_username: "alice",
  }
  assert_true(@enterprise.self_service_configuration_valid(bare))
  assert_false(
    @enterprise.self_service_configuration_valid({
      ..bare,
      unix_username: "root",
    }),
  )
  assert_false(
    @enterprise.self_service_configuration_valid({
      ..bare,
      unix_username: "Alice",
    }),
  )
  let html = @enterprise.render({
    ..state,
    route: SelfService,
    self_service: bare,
  })
  assert_true(html.contains("Linux username"))
  assert_false(html.contains("BareMachine quotes require unix_username"))
}

///|
test "self-service catalog renders loading error and empty states honestly" {
  let state = @enterprise.demo_state()
  let base = {
    ..state,
    route: SelfService,
    self_service: {
      ..state.self_service,
      offerings: [],
      selected_offering_id: "",
    },
  }
  let loading = @enterprise.render({
    ..base,
    self_service: {
      ..base.self_service,
      offerings_loading: true,
      offerings_loaded: false,
    },
  })
  assert_true(loading.contains("role=\"status\""))
  assert_true(loading.contains("Loading live capacity…"))
  let failed = @enterprise.render({
    ..base,
    self_service: {
      ..base.self_service,
      offerings_error: Some("Capacity service unavailable"),
    },
  })
  assert_true(failed.contains("role=\"alert\""))
  assert_true(failed.contains("Capacity service unavailable"))
  assert_true(failed.contains("Retry catalog"))
  let empty = @enterprise.render({
    ..base,
    self_service: { ..base.self_service, offerings_loaded: true, },
  })
  assert_true(empty.contains("No capacity available"))
  assert_true(empty.contains("No order has been created"))
}

///|
test "machine order gates and provisioning remain resumable and fail closed" {
  let state = @enterprise.demo_state()
  guard state.self_service.order is Some(order) else {
    fail("demo machine order is required")
  }
  let unpaid = {
    ..order,
    status: AwaitingPayment,
    payment_confirmed: false,
    lease_ref: None,
    deployment_ref: None,
  }
  let checkout = @enterprise.render({
    ..state,
    route: SelfService,
    self_service: {
      ..state.self_service,
      step: ContractPayment,
      order: Some(unpaid),
    },
  })
  assert_true(checkout.contains("Complete contract and payment"))
  assert_true(checkout.contains("Open secure checkout"))
  assert_true(checkout.contains("independently before capacity is reserved"))
  assert_true(checkout.contains("aria-label=\"Refresh payment status\""))
  assert_false(checkout.contains("Track provisioning"))
  assert_false(checkout.contains("machine-order:&lt;order_id&gt;"))
  let progress = @enterprise.render({
    ..state,
    route: SelfService,
    self_service: { ..state.self_service, step: Provisioning, },
  })
  assert_true(progress.contains("Provisioning progress"))
  assert_true(progress.contains("Model deployed"))
  assert_true(progress.contains("You can safely leave this page"))
  assert_true(progress.contains("exclusive-lease-demo"))
  assert_true(progress.contains("deployment-qwen-demo"))
  assert_true(progress.contains("prefers-reduced-motion:reduce"))
  let cancelled = @enterprise.render({
    ..state,
    route: SelfService,
    self_service: {
      ..state.self_service,
      step: Provisioning,
      order: Some({ ..unpaid, status: CancelledOrder, }),
    },
  })
  assert_true(cancelled.contains("Payment not confirmed"))
  assert_false(
    cancelled.contains("<li class=\"is-complete\"><strong>Payment settled"),
  )
  let refund_pending = @enterprise.render({
    ..state,
    route: SelfService,
    self_service: {
      ..state.self_service,
      step: Provisioning,
      order: Some({
        ..order,
        status: CancellationPending,
        payment_confirmed: true,
      }),
    },
  })
  assert_true(refund_pending.contains("Waiting for refund confirmation."))
  assert_false(refund_pending.contains("Open secure checkout"))
}

///|
test "organization selection is explicit and drives the scoped request header" {
  let state = @enterprise.demo_state()
  assert_eq(
    @enterprise.selected_organization_header(state),
    Some("org-northstar"),
  )
  let pending = { ..state, selected_organization_id: Some("org-pending"), }
  assert_eq(@enterprise.selected_organization_header(pending), None)
  let unselected = { ..state, selected_organization_id: None, }
  assert_eq(
    @enterprise.selected_organization_header(unselected),
    Some("org-northstar"),
  )
  let second : @enterprise.SelfServiceOrganizationView = {
    organization: {
      ..state.organizations[0].organization,
      organization_id: "org-moonlab",
      display_name: "Moon Lab",
    },
    membership: {
      ..state.organizations[0].membership,
      membership_id: "membership-moonlab",
      organization_id: "org-moonlab",
      tenant_ref: "tenant-moonlab",
    },
    default_project_id: Some("project-moonlab"),
    verification: state.organizations[0].verification,
  }
  let ambiguous = {
    ..state,
    organizations: [..state.organizations, second],
    selected_organization_id: None,
  }
  assert_eq(@enterprise.selected_organization_header(ambiguous), None)
  let html = @enterprise.render(ambiguous)
  assert_true(html.contains("Active organization for scoped requests"))
  assert_true(html.contains("Select organization"))
  assert_true(html.contains("Moon Lab"))
  assert_false(html.contains("Moon Lab · org-moonlab"))
  let selected = ambiguous.update(
    SelfService(SelectOrganization("org-moonlab")),
  )
  let secret_bearing = {
    ..ambiguous,
    member_invite_email: "colleague@example.invalid",
    member_invite_secret: Some("one-time-invite"),
  }.update(SelfService(SelectOrganization("org-moonlab")))
  assert_eq(secret_bearing.member_invite_email, "")
  assert_eq(secret_bearing.member_invite_secret, None)
  assert_eq(
    @enterprise.selected_organization_header(selected),
    Some("org-moonlab"),
  )
  assert_eq(
    selected.membership.map(value => value.tenant_ref),
    Some("tenant-moonlab"),
  )
  assert_eq(selected.project_id, "project-moonlab")
  assert_eq(selected.self_service.project_id, "project-moonlab")
  assert_eq(selected.offline_commerce.project_id, "project-moonlab")
  assert_eq(selected.offline_commerce.orders.length(), 0)
  assert_eq(selected.offline_commerce.selected_order_id, None)
}

///|
test "pending organization exposes provider verification or an explicit blocker" {
  let state = @enterprise.demo_state()
  let current = state.organizations[0]
  let pending = {
    ..current,
    organization: {
      ..current.organization,
      state: PendingVerification,
      verification_ref: None,
    },
    verification: Some({
      required: true,
      record: Some({
        provider: "provider-test",
        state: "Submitted",
        action_url: Some("https://verify.example.test/start"),
        action_expires_unix_ms: Some(900000L),
        updated_unix_ms: 1000L,
      }),
      blocker_code: None,
    }),
  }
  let html = @enterprise.render({
    ..state,
    route: SelfService,
    organizations: [pending],
    self_service: { ..state.self_service, step: Organization, },
  })
  assert_true(html.contains("Company approval pending"))
  assert_true(html.contains("Verify organization"))
  assert_true(html.contains("https://verify.example.test/start"))
  assert_true(html.contains("Refresh approval status"))
  let blocked = {
    ..pending,
    verification: Some({
      required: true,
      record: None,
      blocker_code: Some("OperatorReviewPending"),
    }),
  }
  let blocked_html = @enterprise.render({
    ..state,
    route: SelfService,
    organizations: [blocked],
    self_service: { ..state.self_service, step: Organization, },
  })
  assert_true(blocked_html.contains("Waiting for company approval"))
  assert_false(blocked_html.contains("Retry verification"))
  let retry = {
    ..blocked,
    verification: Some({
      required: true,
      record: None,
      blocker_code: Some("IdentityVerificationQueueRetryRequired"),
    }),
  }
  let retry_state = {
    ..state,
    route: SelfService,
    organizations: [retry],
    self_service: { ..state.self_service, step: Organization, },
  }
  let retry_html = @enterprise.render(retry_state)
  assert_true(retry_html.contains("Retry verification"))
  assert_false(retry_html.contains("Refresh approval status"))
  let busy = retry_state.update(SelfService(RetryOrganizationVerification))
  assert_true(@enterprise.render(busy).contains("Starting verification…"))
  let viewer = { ..retry.membership, roles: [BillingViewer], }
  let viewer_html = @enterprise.render({
    ..retry_state,
    membership: Some(viewer),
    organizations: [{ ..retry, membership: viewer, verification: None, }],
  })
  assert_false(viewer_html.contains("Retry verification"))
}

///|
test "terms unavailable keeps catalog visible but blocks clickwrap ordering" {
  let state = @enterprise.demo_state()
  let html = @enterprise.render({
    ..state,
    route: SelfService,
    agreements: [],
    self_service: {
      ..state.self_service,
      step: Quote,
      terms: None,
      terms_accepted: false,
      terms_reviewed: false,
      quote: state.self_service.quote.map(value => {
        ..value,
        quote_id: "quote-fixture",
      }),
    },
  })
  assert_true(html.contains("Review price and scope"))
  assert_true(
    html.contains(
      "Machine ordering is closed until the platform publishes reviewed terms",
    ),
  )
  assert_true(html.contains("disabled"))
  assert_true(html.contains("Create order"))
}

///|
test "bare GPU self-service shows the published 49 yuan daily tariff" {
  let state = @enterprise.demo_state()
  let html = @enterprise.render({
    ..state,
    route: SelfService,
    self_service: {
      ..state.self_service,
      selected_product: Some(BareGpu),
      step: Capacity,
    },
  })
  assert_true(html.contains("¥49.00 / 天"))
}

///|
test "machine lifecycle renders payment recovery compensation failure and termination" {
  let state = @enterprise.demo_state()
  guard state.self_service.order is Some(order) else {
    fail("demo order required")
  }
  let unpaid = @enterprise.render({
    ..state,
    route: SelfService,
    self_service: {
      ..state.self_service,
      step: ContractPayment,
      order: Some({
        ..order,
        status: AwaitingPayment,
        payment_confirmed: false,
      }),
      checkout: Some({
        state: "Submitted",
        provider: "provider-test",
        action_url: Some("https://pay.example.test/resume"),
        action_expires_unix_ms: Some(state.machine_access.now_unix_ms + 900000L),
      }),
    },
  })
  assert_true(unpaid.contains("Refresh payment status"))
  assert_true(unpaid.contains("https://pay.example.test/resume"))
  assert_true(unpaid.contains("Cancel unpaid order"))
  let expired = @enterprise.render({
    ..state,
    route: SelfService,
    self_service: {
      ..state.self_service,
      step: ContractPayment,
      order: Some({
        ..order,
        status: AwaitingPayment,
        payment_confirmed: false,
      }),
      checkout: Some({
        state: "Expired",
        provider: "provider-test",
        action_url: Some("https://pay.example.test/resume"),
        action_expires_unix_ms: Some(state.machine_access.now_unix_ms),
      }),
    },
  })
  assert_false(expired.contains("https://pay.example.test/resume"))
  assert_true(expired.contains("Refresh payment status"))
  let compensation = @enterprise.render({
    ..state,
    route: SelfService,
    self_service: {
      ..state.self_service,
      step: Provisioning,
      order: Some({ ..order, status: CompensationPending, }),
    },
  })
  assert_true(compensation.contains("refund compensation are being reconciled"))
  assert_true(compensation.contains("do not place a duplicate order"))
  let failed = @enterprise.render({
    ..state,
    route: SelfService,
    self_service: {
      ..state.self_service,
      step: Provisioning,
      order: Some({ ..order, status: FailedOrder, }),
    },
  })
  assert_true(failed.contains("This order failed"))
  let active = @enterprise.render({
    ..state,
    route: SelfService,
    self_service: {
      ..state.self_service,
      step: Provisioning,
      order: Some({ ..order, status: ActiveOrder, }),
    },
  })
  assert_true(active.contains("Terminate service"))
  assert_true(active.contains("/v1/workloads"))
  assert_true(active.contains("View endpoint access"))
  assert_false(active.contains("node_id"))
  let selected = {
    ..state,
    route: SelfService,
    self_service: {
      ..state.self_service,
      order: Some({ ..order, status: ActiveOrder, }),
    },
  }
  assert_false(selected.update(Navigate(AccountAccess)).api_key_issue_open)
  assert_false(
    selected.update(OpenDedicatedAccess("wrong-order")).api_key_issue_open,
  )
  let endpoint_access = selected.update(OpenDedicatedAccess(order.order_id))
  assert_eq(endpoint_access.key_order_id, Some(order.order_id))
  assert_eq(
    @enterprise.api_key_issue_project_id(endpoint_access),
    order.project_id,
  )
  assert_eq(endpoint_access.update(CancelApiKeyIssue).key_order_id, None)
  let missing = {
    ..selected,
    self_service: {
      ..selected.self_service,
      order: Some({ ..order, status: ActiveOrder, deployment_ref: None, }),
    },
  }
  assert_false(
    missing.update(OpenDedicatedAccess(order.order_id)).api_key_issue_open,
  )
  let bare = {
    ..selected,
    self_service: {
      ..selected.self_service,
      order: Some({ ..order, kind: BareGpu, status: ActiveOrder, }),
    },
  }
  assert_false(@enterprise.render(bare).contains("Access issued"))
  let awaiting = {
    ..bare,
    route: Overview,
    self_service: {
      ..bare.self_service,
      orders: [{ ..order, status: AwaitingPayment, }],
    },
  }
  assert_true(@enterprise.render(awaiting).contains("Open order"))
  let resumed = awaiting.update(SelfService(ResumeMachineOrder(order.order_id)))
  assert_true(
    resumed.route == SelfService && resumed.self_service.step == ContractPayment,
  )
  assert_true(
    awaiting.update(SelfService(ResumeMachineOrder("missing"))) == awaiting,
  )
  let paid = {
    ..bare,
    self_service: {
      ..bare.self_service,
      order: Some({
        ..bare.self_service.order.unwrap(),
        payment_confirmed: true,
        lease_ref: Some("matching"),
        closeout_pending: false,
      }),
    },
  }
  let focused = paid.update(OpenOrderMachine(order.order_id))
  assert_eq(focused.machine_access.focused_lease, Some("matching"))
  assert_true(paid.update(OpenOrderMachine("different")) == paid)
  assert_true(
    focused.update(Navigate(MachineAccess)).machine_access.focused_lease is None,
  )
  assert_true(endpoint_access.api_key_issue_open)
  assert_eq(
    endpoint_access.api_key_issue_draft.allowed_models,
    order.model_selector.unwrap(),
  )
}
