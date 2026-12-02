///|
priv enum CompanyCreationResult {
  CompanyCreationConfirmed(@enterprise_ui.SelfServiceOrganizationView)
  CompanyCreationRejected(String)
  CompanyCreationUnconfirmed
}

///|
async fn submit_company_creation(
  model : AppModel,
  intent : SelfServiceOrganizationCreateIntent,
  timeout_ms~ : Int32 = 15000,
) -> CompanyCreationResult noraise {
  guard model.portal.account is Some(account) else {
    return CompanyCreationRejected("company account is unavailable")
  }
  // The controller assigns these IDs from the authenticated subject and
  // registration intent before writing any company or membership records.
  let fingerprint = sha256_label(
    "lunanexa.self-service-organization.v1\n\{account.subject_ref}\n\{intent.idempotency_key}",
  )[7:39].to_owned()
  let organization_id = "organization-" + fingerprint
  let membership_id = "membership-" + fingerprint
  let tenant_ref = "tenant-" + fingerprint
  let matches = fn(company : @enterprise_ui.SelfServiceOrganizationView) {
    company.organization.organization_id == organization_id &&
    company.organization.display_name == intent.display_name &&
    company.organization.legal_profile == Some(intent.legal_profile) &&
    company.membership.organization_id == organization_id &&
    company.membership.membership_id == membership_id &&
    company.membership.tenant_ref == tenant_ref &&
    company.membership.subject_ref == account.subject_ref &&
    company.membership.active
  }
  try {
    let response : @enterprise_ui.SelfServiceOrganizationView = @json.from_json(
      @json.parse(
        model.request(
          "POST",
          "/v1/portal/self/organizations",
          body=intent.to_json().stringify(),
          timeout_ms~,
        ),
      ),
    )
    guard matches(response) else { fail("unexpected company creation receipt") }
    CompanyCreationConfirmed(response)
  } catch {
    error => {
      let message = error.to_string()
      if [
          "HTTP 400", "HTTP 401", "HTTP 403", "HTTP 404", "HTTP 405", "HTTP 409",
          "HTTP 422",
        ].any(status => message.contains(status)) {
        return CompanyCreationRejected(message)
      }
      let companies = try
        load_self_service_organizations(model, timeout_ms=10000)
      catch {
        error if error.to_string().contains("HTTP 401") =>
          return CompanyCreationRejected(error.to_string())
        _ => return CompanyCreationUnconfirmed
      } noraise {
        value => value
      }
      match companies.iter().find_first(matches) {
        Some(company) => CompanyCreationConfirmed(company)
        None => CompanyCreationUnconfirmed
      }
    }
  }
}

///|
fn organization_create_command(
  model : AppModel,
  intent : SelfServiceOrganizationCreateIntent,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Cmd {
  @rabbita.perform(
    result => {
      emit(
        scoped_outcome(
          model,
          OrganizationCreationChecked(intent.idempotency_key, result),
        ),
      )
    },
    () => submit_company_creation(model, intent),
  )
}

///|
fn apply_company_creation(
  model : AppModel,
  key : String,
  result : CompanyCreationResult,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  let draft = model.portal.self_service
  guard draft.action_loading &&
    draft.company_creation_retry.map(value => value.0) == Some(key) else {
    return (model, @rabbita.none)
  }
  match result {
    CompanyCreationConfirmed(company) =>
      update(model, Outcome(OrganizationCreated(company)), emit)
    CompanyCreationRejected(error) =>
      update(model, Outcome(Failed(model.portal.locale, error)), emit)
    CompanyCreationUnconfirmed =>
      (
        {
          ..model,
          portal: {
            ..model.portal,
            self_service: {
              ..draft,
              action_loading: false,
              action_error: Some(
                portal_copy(
                  model.portal.locale,
                  "Company creation could not be confirmed. Retry with the same details.",
                  "暂未确认企业是否创建成功，请保留原信息重试。",
                ),
              ),
            },
          },
        },
        @rabbita.none,
      )
  }
}
