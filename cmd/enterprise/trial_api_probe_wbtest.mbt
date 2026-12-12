///|
extern "js" fn mock_browser_probe(faulty : String) -> (Bool) -> String =
  #| faulty => {
  #|   const prev = globalThis.fetch, loc = globalThis.location;
  #|   const path = [];
  #|   globalThis.location = {origin:'https://portal.example.invalid'};
  #|   globalThis.fetch = async (url,options) => {
  #|     if (new URL(url).origin !== 'https://portal.example.invalid') return prev(url,options);
  #|     if (options.credentials !== 'omit' ||
  #|         options.redirect !== 'error' || !options.signal) throw Error('probe isolation');
  #|     if (url.pathname === '/user/v1/models') {
  #|       path.push('list');
  #|       return Response.json({data:[{id:'chosen'},{id:'other'}]});
  #|     }
  #|     if (url.pathname !== '/user/v1/chat/completions') throw Error('unexpected path');
  #|     const body = JSON.parse(options.body);
  #|     path.push(body.model + (body.stream ? '/stream' : '/chat'));
  #|     if (!body.lunanexa_probe) throw Error('missing probe flag');
  #|     if (!body.stream) return Response.json({model:'chosen',choices:[{message:{content:'4'}}]});
  #|     const chunk = {model:faulty==='wrong'?'other':'chosen',choices:[{delta:{content:'4'},finish_reason:'stop'}]};
  #|     return new Response('data: '+JSON.stringify(chunk)+'\n\n'+(faulty==='short'?'':'data: [DONE]\n\n'),{headers:{'Content-Type':'text/event-stream'}});
  #|   };
  #|   return restore => {
  #|     if (restore) {
  #|       globalThis.fetch = prev;
  #|       if (loc === undefined) delete globalThis.location; else globalThis.location = loc;
  #|     }
  #|     return path.join(',');
  #|   };
  #| }

///|
async test "versionless controllers only test the chosen model, with no session cookies" {
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  for mode in ["list", "inference", "wrong", "short"] {
    let track = mock_browser_probe(mode)
    defer ignore(track(true))
    let value = browser_api_test_promise(
      "fixture",
      "chosen",
      true,
      mode == "list",
    ).wait()
    let body : String = value.cast()
    let result : TrialApiTestResult = @json.from_json(@json.parse(body))
    assert_eq(result.ok, mode == "list" || mode == "inference")
    let prefix = if mode == "list" { "list," } else { "" }
    assert_eq(track(false), prefix + "chosen/chat,chosen/stream")
  }
}

///|
test "listing a stopped model never reports success or recommends replacing the key" {
  let receipt : Json = {
    "ok": false,
    "discovery": true,
    "passed": ["models"],
    "model": "selected",
    "stage": "completion",
    "status": 503,
  }
  guard company_probe_summary(receipt, "selected", ChineseSimplified, "A")
    is Err(msg) else {
    fail("expected unavailable service")
  }
  assert_true(msg.contains("列表 ✓"))
  assert_true(msg.contains("普通推理"))
  assert_true(msg.contains("服务暂不可用"))
  assert_true(msg.contains("HTTP 503"))
  assert_false(msg.contains("密钥"))
  assert_true(
    company_probe_error(401, ChineseSimplified).contains("有效密钥"),
  )
  assert_true(
    company_probe_error(403, ChineseSimplified).contains("模型权限"),
  )
  assert_true(company_probe_error(503, English).contains("Refresh status"))
}

///|
test "probe receipts keep partial progress and bind the selected model" {
  let partial : Json = {
    "ok": false,
    "discovery": true,
    "passed": ["models", "completion"],
    "model": "selected",
    "stage": "stream",
    "status": 200,
  }
  guard company_probe_summary(partial, "selected", English, "A") is Err(msg) else {
    fail("broken stream")
  }
  assert_true(msg.contains("Chat ✓"))
  assert_true(msg.contains("Stream"))
  let inference_only : Json = {
    "stream_revision": "A",
    "completion_revision": "A",
    "ok": true,
    "discovery": false,
    "passed": ["completion", "stream"],
    "model": "selected",
    "stage": "complete",
    "status": 200,
  }
  assert_true(
    company_probe_summary(inference_only, "selected", English, "A") is Ok(_),
  )
  assert_true(
    company_probe_summary(inference_only, "another", English, "A") is Err(_),
  )
  // Even if the page returns to A after B, neither observation alone is proof.
  guard inference_only is Object(fields) else { fail("object") }
  fields["stream_revision"] = "B"
  assert_true(
    company_probe_summary(inference_only, "selected", English, "A") is Err(_),
  )
  assert_true(
    company_probe_summary(inference_only, "selected", English, "B") is Err(_),
  )
  fields.remove("stream_revision")
  assert_true(
    company_probe_summary(inference_only, "selected", English, "A") is Err(_),
  )
}

///|
test "retry validates only the stream receipt and never certifies a full check" {
  let result : Json = {
    "stream_revision": "A",
    "ok": true,
    "discovery": false,
    "passed": ["stream"],
    "model": "selected",
    "stream_only": true,
    "stage": "complete",
    "status": 200,
  }
  assert_true(company_probe_summary(result, "selected", English, "A") is Err(_))
  guard company_probe_summary(
      result,
      "selected",
      English,
      "A",
      stream_only=true,
    )
    is Ok(message) else {
    fail("stream retry")
  }
  assert_true(message.contains("Stream ✓"))
  assert_false(message.contains("Chat"))
  assert_false(message.contains("Listing"))
}
