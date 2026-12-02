///|
#derive(Eq, FromJson)
priv struct CompanyKey {
  key_id : String
  display_name : String
  project_id : String
  project_name : String
  allowed_models : Array[String]
  model_memory_mib : Map[String, Int32]
}

///|
priv struct CompanyInvocation {
  organization_id : String
  key_id : String
  model_memory_mib : Int32
}

///|
#derive(Eq)
priv struct CompanyConnection {
  organization_id : String
  keys : Array[CompanyKey]
  selected_key_id : String
  require_key_selection : Bool
}

///|
fn AppModel::selected_company_key(self : AppModel) -> CompanyKey? {
  self.company.bind(company => {
    company.keys.iter().find_first(key => key.key_id == company.selected_key_id)
  })
}

///|
fn company_workspace_endpoint(endpoint : String) -> Bool {
  endpoint_is_safe(endpoint) &&
  endpoint == site_api_endpoint(browser_origin(), browser_path())
}

///|
async fn load_company_workspace(
  endpoint : String,
  organization_id : String,
) -> (@workspace.WorkspaceSelfContract, Array[CompanyKey]) {
  let response = request(
    "GET",
    endpoint,
    "/v1/portal/self/workbench",
    "",
    "",
    organization_id~,
  )
  let value = @json.parse(response)
  guard value is { "keys": keys, .. } else {
    raise WorkbenchClientError::InvalidPublicResponse
  }
  (@json.from_json(value), @json.from_json(keys))
}

///|
fn AppModel::select_company_key(self : AppModel, key_id : String) -> AppModel {
  guard self.company is Some(company) &&
    !self.connecting &&
    !self.workbench.loading &&
    company.keys.iter().find_first(key => key.key_id == key_id) is Some(key) else {
    return self
  }
  let workbench = self.workbench
  let model_selector = if key.allowed_models.contains(workbench.model_selector) {
    workbench.model_selector
  } else {
    key.allowed_models.get(0).unwrap_or("")
  }
  {
    ..self,
    company: Some({
      ..company,
      selected_key_id: key_id,
      require_key_selection: false,
    }),
    workbench: {
      ..workbench.update(ModelChanged(model_selector)),
      allowed_models: key.allowed_models,
      output_text: "",
      receipt: "",
      success_message: None,
      error_message: None,
    },
  }
}

///|
fn AppModel::retire_exhausted_company_key(
  self : AppModel,
  organization_id : String,
  key_id : String,
) -> AppModel {
  guard self.company is Some(company) &&
    company.organization_id == organization_id &&
    self.selected_company_key().map(key => key.key_id) == Some(key_id) else {
    return self
  }
  let keys = company.keys.filter(key => key.key_id != key_id)
  let workbench = workbench_at(self.workbench, current_unix_ms())
  {
    ..self,
    company: Some({
      ..company,
      keys,
      selected_key_id: "",
      require_key_selection: true,
    }),
    workbench: {
      ..workbench,
      allowed_models: [],
      model_selector: "",
      loading: false,
      error_message: Some(
        if keys.is_empty() {
          app_copy(
            workbench.locale,
            "This key has reached its request limit. Create a new key in MaaS, then refresh.",
            "此密钥的请求额度已用完。请在 MaaS 创建新密钥，然后刷新工作台。",
          )
        } else {
          app_copy(
            workbench.locale,
            "This key has reached its request limit. Select another key.",
            "此密钥的请求额度已用完，请选择其他密钥。",
          )
        },
      ),
    },
  }
}

///|
fn company_key_label(key : CompanyKey) -> String {
  key.display_name + " · " + key.project_name
}

///|
extern "js" fn company_maas_url(organization_id : String) -> String =
  #| organizationId => "/user/?view=maas&organization=" + encodeURIComponent(organizationId)

///|
fn company_connection_view(
  model : AppModel,
  company : CompanyConnection,
  emit : @rabbita.Emit[AppMessage],
) -> @rabbita.Html {
  let locale = model.workbench.locale
  @html.section(class="company-connection", [
    if company.keys.length() > 1 ||
      (!company.keys.is_empty() && company.selected_key_id.is_empty()) {
      @html.div(class="company-connection-field", [
        @html.label(
          for_="company-inference-key",
          app_copy(locale, "API key", "API 密钥"),
        ),
        @html.select(
          id="company-inference-key",
          disabled=model.connecting || model.workbench.loading,
          on_change=emit.map(value => CompanyKeyChanged(value)),
          [
            if company.selected_key_id.is_empty() {
              @html.option(
                value="",
                disabled=true,
                selected=true,
                app_copy(locale, "Select a key", "选择密钥"),
              )
            } else {
              @html.nothing
            },
            ..company.keys.map(key => {
              @html.option(
                value=key.key_id,
                selected=key.key_id == company.selected_key_id,
                company_key_label(key),
              )
            }),
          ],
        ),
      ])
    } else {
      match company.keys.get(0) {
        Some(key) => @html.span(company_key_label(key))
        None =>
          if @workbench_ui.lease_ready(model.workbench) && !model.connecting {
            @html.a(
              href=company_maas_url(company.organization_id),
              target=Blank,
              rel="noopener noreferrer",
              app_copy(locale, "Open MaaS", "前往 MaaS"),
            )
          } else {
            @html.nothing
          }
      }
    },
    @html.button(
      type_="button",
      disabled=model.connecting || model.workbench.loading,
      on_click=emit(Connect),
      if model.connecting {
        app_copy(locale, "Checking access…", "正在检查权限…")
      } else {
        app_copy(locale, "Refresh workspace", "刷新工作区")
      },
    ),
  ])
}
