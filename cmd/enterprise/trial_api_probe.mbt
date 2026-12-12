///|
#derive(FromJson)
priv struct TrialApiTestResult {
  ok : Bool
  status : Int32
  elapsed_ms : Int32
  input_tokens : Int32
  output_tokens : Int32
  content : String
}

///|
extern "js" fn browser_api_test_promise(
  secret : String,
  model : String,
  company : Bool,
  discovery : Bool,
) -> @js.Promise[@js.Value] =
  #| async (secret, model, company, discovery) => {
  #|   const started = performance.now();
  #|   const controller = new AbortController();
  #|   const timer = setTimeout(() => controller.abort(), 120000);
  #|   let status = 0;
  #|   try {
  #|     const base = new URL(company ? '/user/v1/' : '/trial/v1/', location.origin);
  #|     const options = {credentials:'omit', redirect:'error', cache:'no-store', signal:controller.signal};
  #|     if (discovery) {
  #|       const models = await fetch(new URL('models', base), {
  #|         ...options, headers:{'Authorization':'Bearer ' + secret}
  #|       });
  #|       status = models.status;
  #|       if (!models.ok) throw new Error('model list rejected');
  #|       const listing = await models.json();
  #|       if (!Array.isArray(listing.data) || !listing.data.some(item => item.id === model)) throw new Error('model not listed');
  #|     }
  #|     const chatUrl = new URL('chat/completions', base);
  #|     const contentToSend = company ? 'What is 2 + 2? Reply with the number only.' : '请用一句话介绍你能如何帮助创业团队。';
  #|     const request = {model,lunanexa_probe:true,messages:[{role:'user',content:contentToSend}],max_tokens:company ? 256 : 512};
  #|     if (company) {request.temperature = 0; request.reasoning_effort = 'low';}
  #|     status = 0;
  #|     const response = await fetch(chatUrl, {
  #|       method: 'POST', ...options,
  #|       headers: {'Authorization': 'Bearer ' + secret, 'Content-Type': 'application/json'},
  #|       body: JSON.stringify({...request,stream:false})
  #|     });
  #|     status = response.status;
  #|     if (!response.ok) throw new Error('request rejected');
  #|     const value = await response.json();
  #|     const content = value.choices?.[0]?.message?.content;
  #|     const safeCount = x => Number.isSafeInteger(x) && x >= 0 && x <= 100000000 ? x : 0;
  #|     const clean = typeof content === 'string' ? content.split(secret).join('[redacted]').slice(0,2000) : '';
  #|     if (!clean.trim()) throw new Error('empty completion');
  #|     if (company && (value.model !== model || clean.trim() !== '4')) throw new Error('invalid answer');
  #|     status = 0;
  #|     const streamed = await fetch(chatUrl, {
  #|       method:'POST', ...options,
  #|       headers:{'Authorization':'Bearer ' + secret, 'Content-Type':'application/json'},
  #|       body:JSON.stringify({...request,stream:true,stream_options:{include_usage:true}})
  #|     });
  #|     status = streamed.status;
  #|     if (!streamed.ok || !streamed.headers.get('content-type')?.includes('text/event-stream')) throw new Error('stream rejected');
  #|     const reader = streamed.body.getReader();
  #|     const decoder = new TextDecoder();
  #|     let pending = '', streamedText = '', done = false, stopped = false, streamUsage = null;
  #|     while (true) {
  #|       const part = await reader.read();
  #|       pending += decoder.decode(part.value || new Uint8Array(), {stream:!part.done});
  #|       const lines = pending.split('\n'); pending = lines.pop();
  #|       for (const line of lines) {
  #|         if (!line.startsWith('data:')) continue;
  #|         const data = line.slice(5).trim();
  #|         if (data === '[DONE]') { done = true; continue; }
  #|         if (!data) continue;
  #|         const chunk = JSON.parse(data);
  #|         if (chunk.error) throw new Error('stream error');
  #|         if (company && chunk.model && chunk.model !== model) throw new Error('wrong model');
  #|         if (chunk.choices?.[0]?.finish_reason === 'stop') stopped = true;
  #|         const text = chunk.choices?.[0]?.delta?.content;
  #|         if (typeof text === 'string') streamedText += text;
  #|         if (chunk.usage) streamUsage = chunk.usage;
  #|       }
  #|       if (part.done) break;
  #|     }
  #|     if (!done || !streamedText.trim()) throw new Error('incomplete stream');
  #|     if (company && (!stopped || streamedText.trim() !== '4')) throw new Error('invalid stream');
  #|     return JSON.stringify({ok:true, status, elapsed_ms:Math.round(performance.now()-started), input_tokens:safeCount(value.usage?.prompt_tokens)+safeCount(streamUsage?.prompt_tokens), output_tokens:safeCount(value.usage?.completion_tokens)+safeCount(streamUsage?.completion_tokens), content:clean});
  #|   } catch (_) {
  #|     return JSON.stringify({ok:false,status,elapsed_ms:Math.round(performance.now()-started),input_tokens:0,output_tokens:0,content:''});
  #|   } finally { clearTimeout(timer); }
  #| }

///|
fn trial_api_test_summary(
  result : TrialApiTestResult,
  locale : @i18n.Locale,
) -> Result[String, String] {
  if !result.ok || result.content.trim() == "" {
    return Err(
      portal_copy(
        locale,
        "API test failed (HTTP \{result.status}). \{trial_api_error_hint(result.status, locale)} No credentials are included.",
        "API 测试未通过（HTTP \{result.status}）。\{trial_api_error_hint(result.status, locale)} 错误信息不包含密钥。",
      ),
    )
  }
  Ok(
    portal_copy(
      locale,
      "API test passed · model list, chat and SSE stream completed · \{result.elapsed_ms} ms · input \{result.input_tokens} / output \{result.output_tokens} tokens. Reply: \{result.content}",
      "API 测试通过 · 模型列表、普通问答、流式问答均成功 · \{result.elapsed_ms} 毫秒 · 输入 \{result.input_tokens} / 输出 \{result.output_tokens} tokens。回复：\{result.content}",
    ),
  )
}

///|
fn trial_api_error_hint(status : Int32, locale : @i18n.Locale) -> String {
  match status {
    401 =>
      portal_copy(
        locale, "Credential authentication failed; refresh the key list and retry, then contact support if it persists.",
        "密钥鉴权失败；刷新密钥列表后重试，若仍失败请联系平台管理员。",
      )
    403 =>
      portal_copy(
        locale, "The trial or gateway did not authorize this request; contact support to check the binding.",
        "试用授权或网关拒绝请求；请联系平台管理员检查绑定。",
      )
    429 =>
      portal_copy(
        locale, "The service is busy or the account budget is exhausted; retry later.",
        "服务繁忙或账号额度不足，请稍后重试。",
      )
    0 =>
      portal_copy(
        locale, "Network timeout; check connectivity and retry.", "网络连接超时，请检查连接后重试。",
      )
    _ =>
      portal_copy(
        locale, "The model service did not complete a reply; retry or contact support.",
        "模型服务未完成回复，请重试或联系平台管理员。",
      )
  }
}

///|
fn company_probe_error(status : Int32, locale : @i18n.Locale) -> String {
  let hint = match status {
    0 | 429 => trial_api_error_hint(status, locale)
    200 =>
      portal_copy(
        locale, "Incomplete or unexpected reply", "回复不完整或内容不符合预期",
      )
    401 =>
      portal_copy(
        locale, "Refresh the key list and select a valid key.", "请刷新密钥列表，选择有效密钥。",
      )
    403 =>
      portal_copy(
        locale, "Check this key's model permissions.", "请核对密钥的模型权限。",
      )
    502 | 503 | 504 =>
      portal_copy(
        locale, "Service unavailable. Refresh status or contact the service administrator.",
        "服务暂不可用，请刷新状态或联系服务管理员。",
      )
    _ => portal_copy(locale, "Request failed", "请求失败")
  }
  if status == 0 || status == 200 {
    hint
  } else {
    hint + " (HTTP \{status})"
  }
}

///|
fn saved_trial_api_test_command(
  model : AppModel,
  key_id : String,
  emit : @rabbita.Emit[AppMessage],
  selected~ : String? = None,
  stream_only~ : Bool = false,
) -> (AppModel, @rabbita.Cmd) {
  guard !model.demo_mode &&
    !model.portal.loading &&
    !@enterprise_ui.api_key_revocation_unverified(model.portal, key_id) else {
    return (model, @rabbita.none)
  }
  let now = current_unix_ms()
  let (models, message) = if selected is Some(alias_name) {
    guard (
        !stream_only ||
        @enterprise_ui.retry_stream_available(model.portal, key_id, alias_name)
      ) &&
      model.portal.membership is Some(membership) &&
      model.portal.api_keys
      .iter()
      .find_first(key => {
        key.key_id == key_id &&
        key.organization_id == Some(membership.organization_id) &&
        key.tenant_ref == membership.tenant_ref &&
        key.subject_ref == membership.subject_ref &&
        key.revoked_unix_ms is None &&
        key.expires_unix_ms > now &&
        (
          key.maximum_requests == 0L ||
          key.maximum_requests - key.consumed_requests >=
          (if stream_only { 1L } else { 2L })
        ) &&
        @enterprise_ui.company_probe_eligible(model.portal, alias_name, key)
      })
      is Some(_) else {
      return (model, @rabbita.none)
    }
    ([alias_name], @enterprise_ui.TestSavedCompanyApiKey(key_id, alias_name))
  } else {
    guard model.portal.trial is Some(trial) &&
      trial.api_key_id == Some(key_id) &&
      trial.revoked_unix_ms is None &&
      trial.expires_unix_ms > now &&
      trial.allowed_models is [model_alias] else {
      return (model, @rabbita.none)
    }
    ([model_alias], TestSavedTrialApiKey(key_id))
  }
  let next = { ..model, portal: model.portal.update(message), }
  let command = @rabbita.perform(
    result => emit(scoped_outcome(model, result)),
    async fn() noraise {
      let mut receipt = Json::null()
      let expected = selected.map_or("", name => {
        @enterprise_ui.company_probe_revision(
          model.portal,
          name,
          key_id=Some(key_id),
        )
      })
      let result = try {
        let path = "/v1/portal/self/api-keys/" + key_id
        let locale = model.portal.locale
        // Older controllers test every authorized model on :test, even if
        // a selector was supplied. Never fan a single click out to other
        // models. A direct probe cannot attest the deployment revision.
        if selected is Some(name) && expected != "" {
          let payload : Json = { "model": name }
          let reply = model.request(
            "POST",
            path + (if stream_only { ":test-stream" } else { ":test" }),
            body=payload.stringify(),
            timeout_ms=55000,
          )
          receipt = @json.parse(reply)
          company_probe_summary(receipt, name, locale, expected, stream_only~)
        } else {
          let secret = model.read_api_key_secret(key_id)
          let company = selected is Some(_)
          let list = !company ||
            model.portal.api_keys.any(key => {
              key.key_id == key_id && key.scopes.contains(ModelList)
            })
          let value = browser_api_test_promise(secret, models[0], company, list).wait()
          let text : String = value.cast()
          let outcome : TrialApiTestResult = @json.from_json(@json.parse(text))
          if !company {
            trial_api_test_summary(outcome, locale)
          } else if outcome.ok {
            Ok(
              portal_copy(
                locale, "Chat and stream passed · release unknown", "普通与流式推理通过，服务版本未确认",
              ),
            )
          } else {
            Err(company_probe_error(outcome.status, locale))
          }
        }
      } catch {
        _ =>
          Err(
            portal_copy(
              model.portal.locale,
              "Could not test this saved key. Refresh and retry.",
              "无法测试此密钥，请刷新后重试。",
            ),
          )
      }
      if selected is Some(name) {
        let elapsed = match receipt {
          { "elapsed_ms": String(ms), .. } => " · " + ms + " ms"
          { "elapsed_ms": Number(ms, ..), .. } =>
            " · " + ms.to_int().to_string() + " ms"
          _ => ""
        }
        CompanyApiTested(model.session_generation, {
          key_id,
          model: name,
          revision: expected,
          retry_stream: result is Err(_) &&
          expected != "" &&
          receipt is { "ok": false, "stream_revision": String(actual), .. } &&
          (actual == "" || actual == expected) &&
          (
            stream_only ||
            (
              receipt
              is {
                "model": String(id),
                "ok": false,
                "stage": "stream",
                "passed": [.., "completion"],
                "completion_revision": String(completed),
                ..
              } &&
              completed == expected &&
              id == name
            )
          ),
          passed: result is Ok(_),
          summary: (match result {
            Ok(msg) | Err(msg) => msg
          }) +
          elapsed,
          case_ref: match receipt {
            { "case_ref": String(code), .. } if code.has_prefix("runtime-") &&
              code.length() == 24 => code
            _ => ""
          },
        })
      } else {
        TrialApiTested(model.session_generation, result)
      }
    },
  )
  (next, command)
}

///|
fn trial_api_test_command(
  model : AppModel,
  emit : @rabbita.Emit[AppMessage],
) -> (AppModel, @rabbita.Cmd) {
  guard !model.demo_mode &&
    !model.portal.loading &&
    model.portal.one_time_api_key_secret is Some(key) &&
    key.allowed_models is [model_alias] &&
    model.portal.trial is Some(trial) &&
    model.portal.membership is Some(membership) &&
    trial.organization_id == membership.organization_id &&
    trial.tenant_ref == key.tenant_ref &&
    trial.revoked_unix_ms is None &&
    trial.expires_unix_ms > current_unix_ms() &&
    trial.allowed_models.contains(model_alias) else {
    return (model, @rabbita.none)
  }
  let next = { ..model, portal: model.portal.update(TestPersonalTrialApiKey), }
  let command = @rabbita.perform(
    result => emit(scoped_outcome(model, result)),
    async fn() noraise {
      let result = try {
        let value = browser_api_test_promise(
          key.secret,
          model_alias,
          false,
          true,
        ).wait()
        let text : String = value.cast()
        trial_api_test_summary(
          @json.from_json(@json.parse(text)),
          model.portal.locale,
        )
      } catch {
        _ =>
          Err(
            portal_copy(
              model.portal.locale,
              "Could not complete the API test. Please retry.",
              "无法完成 API 测试，请重试。",
            ),
          )
      }
      TrialApiTested(model.session_generation, result)
    },
  )
  (next, command)
}

///|
fn company_probe_summary(
  receipt : Json,
  model : String,
  locale : @i18n.Locale,
  expected : String,
  stream_only~ : Bool = false,
) -> Result[String, String] {
  let invalid = Err(
    portal_copy(locale, "Invalid test receipt", "无法确认测试结果"),
  )
  guard receipt
    is {
      "model": String(name),
      "ok": True
      | False as ok,
      "stage": String(stage),
      "status": Number(status, ..),
      "passed": Array(passed),
      "discovery": True
      | False as discovery,
      ..
    } &&
    name == model &&
    stream_only == (receipt is { "stream_only": true, .. }) else {
    return invalid
  }
  let checks = if stream_only {
    ["stream"]
  } else if discovery == Json(true) {
    ["models", "completion", "stream"]
  } else {
    ["completion", "stream"]
  }
  let labels : Array[String] = []
  if !stream_only && discovery == Json(false) {
    labels.push(
      portal_copy(locale, "Listing skipped", "无列表权限，已跳过"),
    )
  }
  for i, check in checks {
    let label = match check {
      "models" => portal_copy(locale, "List", "列表")
      "completion" => portal_copy(locale, "Chat", "普通推理")
      _ => portal_copy(locale, "Stream", "流式推理")
    }
    if passed.get(i) == Some(Json(check)) {
      labels.push(label + " ✓")
    } else if ok == Json(false) && stage == check && i == passed.length() {
      let detail = company_probe_error(status.to_int(), locale)
      labels.push(label + " · " + detail)
      return Err(model + " · " + labels.join(" · "))
    } else {
      return invalid
    }
  }
  if ok == Json(true) &&
    stage == "complete" &&
    passed.length() == checks.length() &&
    status == 200 {
    guard expected != "" &&
      receipt is { "stream_revision": String(stream), .. } &&
      stream != "" &&
      (
        stream_only ||
        (receipt is { "completion_revision": String(chat), .. } && chat != "")
      ) else {
      return Err(
        portal_copy(
          locale, "Answer received. Release unconfirmed.", "回答正常，版本未确认",
        ),
      )
    }
    guard stream == expected &&
      (
        stream_only ||
        (
          receipt is { "completion_revision": String(chat), .. } &&
          chat == expected
        )
      ) else {
      return Err(
        portal_copy(
          locale, "Release changed. Refresh before testing again.", "版本已变化，请刷新后重新测试",
        ),
      )
    }
    Ok(model + " · " + labels.join(" · "))
  } else {
    invalid
  }
}
