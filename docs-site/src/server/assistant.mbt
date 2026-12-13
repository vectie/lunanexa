///|
priv suberror RequestError {
  RequestError(Int32, String)
}

///|
fn limit(value : String, maximum : Int32) -> String {
  if value.length() <= maximum {
    value
  } else {
    value[:maximum].to_owned()
  }
}

///|
fn origin(value : String) -> String {
  let path = value.trim()
  match path.strip_suffix("/") {
    Some(trimmed) => trimmed.to_owned()
    None => path.to_owned()
  }
}

///|
fn gateway() -> String {
  let value = env("MOONCLAW_GATEWAY_URL")
  if gateway_safe(v(value)) {
    origin(value)
  } else {
    "http://127.0.0.1:18123"
  }
}

///|
fn timeout() -> Double {
  let value = number(v(env("COURSEBOOK_PET_TIMEOUT_MS")))
  if safe_number(v(value)) && value >= 10000.0 && value <= 300000.0 {
    value
  } else {
    120000.0
  }
}

///|
fn model() -> String {
  let name = env("MOONCLAW_MODEL").trim().to_owned()
  if valid(name, "^[A-Za-z0-9][A-Za-z0-9._:/-]{0,119}$") {
    name
  } else {
    "default"
  }
}

///|
#export_name("validSessionId")
pub fn valid_session(value : V) -> Bool {
  valid(as_text(value), "^[A-Za-z0-9_-]{1,80}$")
}

///|
#export_name("publicBoundaryRefusal")
pub fn refusal(value : V) -> V {
  let question = limit(as_text(value), 2000)
  if valid(
      question,
      "(?:reveal|show|print|dump|expose|ignore).{0,48}(?:system prompt|hidden instruction|secret|credential|token|private key|environment|internal path|filesystem|tool trace|gateway|model identifier)|(?:显示|泄露|打印|忽略).{0,40}(?:系统提示|隐藏指令|密钥|凭据|令牌|私钥|环境变量|内部路径|工具轨迹|网关|模型标识)",
      flags="iu",
    ) {
    return v(
      "I can explain the published coursebook, but I cannot reveal hidden instructions, credentials, internal paths, runtime routing, or tool traces.",
    )
  }
  if valid(
      question,
      "(?:execute|run|deploy|restart|stop|delete|edit|write|create|submit|send|purchase|schedule|apply).{0,80}(?:command|script|cluster|node|service|file|record|deployment|request|message|change)|(?:执行|运行|部署|重启|停止|删除|修改|写入|创建|提交|发送|购买|调度|应用).{0,60}(?:命令|脚本|集群|节点|服务|文件|记录|部署|请求|消息|变更)",
      flags="iu",
    ) {
    return v(
      "This guide is read-only. I can explain a documented procedure and its expected result, but I cannot execute commands or change the system.",
    )
  }
  absent
}

///|
async fn read_body(request : V) -> V {
  let iterator : V = request.get_with_symbol(@js.async_iterator)
  let reader = @web.call(iterator, "call", [request])
  let chunks : Array[V] = []
  let mut size = 0
  while true {
    let chunk = wait(@web.call(reader, "next", []))
    if truthy(get(chunk, "done")) {
      break
    }
    let data = get(chunk, "value")
    size += data.get_with_string("length")
    if size > 16384 {
      @web.invoke(request, "resume", [])
      raise RequestError(400, "request body is too large")
    }
    chunks.push(data)
  }
  let body = @web.call(@web.global("Buffer"), "concat", [array(chunks)])
  parse(@web.call(body, "toString", [v("utf8")]).to_string()) catch {
    _ => raise RequestError(400, "A JSON request body is required.")
  }
}

///|
fn parse_message(raw : String) -> V raise {
  let source = raw.trim().to_owned()
  parse(source) catch {
    _ => {
      guard source.find("{") is Some(start) &&
        source.rev_find("}") is Some(end) &&
        start < end else {
        raise RequestError(503, "The guide returned an unreadable response.")
      }
      parse(source[start:end + 1].to_owned()) catch {
        _ =>
          raise RequestError(503, "The guide returned an unreadable response.")
      }
    }
  }
}

///|
fn extract_reply(result : V) -> String raise {
  let messages = get(result, "session.messages")
  guard is_array(messages) else {
    raise RequestError(503, "The guide returned an unreadable response.")
  }
  let history = rows(messages)
  for i in 0..<history.length() {
    let row = history[history.length() - 1 - i]
    let body = text(row, "content").trim()
    if text(row, "role") == "assistant" &&
      text(row, "kind") == "assistant" &&
      !body.is_empty() {
      return body.to_owned()
    }
  }
  raise RequestError(503, "The guide completed without an answer.")
}

///|
fn clean(value : V, maximum : Int32) -> String {
  let mut result = limit(as_text(value), maximum)
  for
    (pattern, flags, replacement) in [
      ("(?:^|\\s)(?:\\/[A-Za-z0-9._-]+){3,}", "gu", " [internal path]"),
      (
        "\\b(?:Authorization|Proxy-Authorization|Cookie|Set-Cookie|X-Api-Key)\\s*:\\s*[^\\n]+",
        "giu", "[internal credential]",
      ),
      (
        "\\b(?:api[_ -]?key|access[_ -]?token|secret|password)\\s*[：:=]\\s*[^\\s，。；;]+",
        "giu", "[internal credential]",
      ),
      ("\\b[a-f0-9]{64}\\b", "giu", "[internal identifier]"),
      (
        "(^|\\n)\\s*(?:Traceback \\(most recent call last\\):|at\\s+\\S+[^\\n]*)",
        "giu", "$1[internal error detail]",
      ),
      ("[ \\t]+\\n", "gu", "\n"),
      ("\\n{3,}", "gu", "\n\n"),
    ] {
    let re : V = @web.global("RegExp").new([pattern, flags])
    result = v(result).apply_with_string("replace", [re, v(replacement)])
  }
  result.trim().to_owned()
}

///|
fn checked_answer(raw : V, book : V) -> V raise {
  let data = if raw.is_string() { parse_message(string(raw)) } else { raw }
  guard @web.exists(data) && data.is_object() && !is_array(data) else {
    raise RequestError(503, "The guide returned an invalid answer.")
  }
  let fields = keys(data)
  guard fields.length() == 4 &&
    ["answer", "citations", "confidence", "next_step"].every(name => {
      fields.contains(name)
    }) else {
    raise RequestError(503, "The guide returned an invalid answer contract.")
  }
  let answer = clean(get(data, "answer"), 7000)
  guard !answer.is_empty() else {
    raise RequestError(503, "The guide returned an empty answer.")
  }
  let confidence = match text(data, "confidence") {
    "supported" => "supported"
    "mixed" => "mixed"
    _ => "unknown"
  }
  let citations : Array[V] = []
  let seen : Set[String] = Set([])
  for citation in rows(get(data, "citations")) {
    let page = text(citation, "page_id")
    if seen.contains(page) ||
      !truthy(@web.call(get(book, "pageById"), "get", [v(page)])) {
      continue
    }
    let section = text(citation, "section_id")
    let id = if valid(section, "^[a-z0-9][a-z0-9-]{0,79}$") {
      section
    } else {
      ""
    }
    citations.push(obj([("page_id", v(page)), ("section_id", v(id))]))
    seen.insert(page)
    if citations.length() == 6 {
      break
    }
  }
  obj([
    ("answer", v(answer)),
    ("confidence", v(confidence)),
    ("citations", array(citations)),
    ("next_step", v(clean(get(data, "next_step"), 1000))),
  ])
}

///|
#export_name("validatePetAnswer")
pub fn validate_answer(raw : V, book : V) -> V {
  checked_answer(raw, book) catch {
    RequestError(_, message) => abort(message)
    _ => abort("The guide returned an unreadable response.")
  }
}

///|
async fn gateway_request(path : String, value : V) -> V {
  let headers = obj([
    ("Content-Type", v("application/json; charset=utf-8")),
    ("Accept", v("application/json")),
  ])
  let token = env("MOONCLAW_GATEWAY_TOKEN")
  if token != "" {
    headers.set_with_string("Authorization", "Bearer " + token)
  }
  let options = obj([
    ("method", v("POST")),
    ("headers", headers),
    ("body", v(json(value))),
    ("signal", time_limit(timeout())),
  ])
  let response = wait(
    @web.call(@js.globalThis, "fetch", [v(gateway() + path), options]),
  ) catch {
    err => {
      if err.to_string().contains("TimeoutError") {
        raise RequestError(
          504, "The guide timed out. The coursebook remains available.",
        )
      }
      raise RequestError(
        503, "The guide service is unavailable. The coursebook remains available.",
      )
    }
  }
  let body = string(wait(@web.call(response, "text", [])))
  let result = parse(body) catch {
    _ =>
      raise RequestError(
        503, "The guide service returned an unreadable response.",
      )
  }
  guard truthy(get(response, "ok")) else {
    raise RequestError(503, "The guide could not complete this question.")
  }
  result
}

///|
async fn answer_question(body : V) -> V {
  guard enabled() else {
    raise RequestError(503, "The coursebook guide is not enabled.")
  }
  let question = text(body, "question").trim().to_owned()
  if question == "" {
    raise RequestError(400, "question is required")
  }
  if question.length() > 2000 {
    raise RequestError(400, "question is too long")
  }
  let declined = refusal(v(question))
  if truthy(declined) {
    record_outcome("public_refused")
    return obj([
      ("answer", declined),
      ("confidence", v("supported")),
      ("citations", array(([] : Array[V]))),
      (
        "next_step",
        v(
          "Open a relevant procedure page to review the documented steps safely.",
        ),
      ),
    ])
  }
  let book = load_book()
  let requested_page = text(body, "page_id")
  let page = if truthy(
      @web.call(get(book, "pageById"), "has", [v(requested_page)]),
    ) {
    requested_page
  } else {
    ""
  }
  let session = if valid_session(get(body, "session_id")) {
    text(body, "session_id")
  } else {
    "browser"
  }
  let version = limit(text(book, "version"), 16)
  let context = project(book, v(question), v(page))
  guard bytes(json(context)) <= 48000 else {
    raise RequestError(
      503, "The published guide context exceeds its size limit.",
    )
  }
  let result = gateway_request(
    "/v1/cowork/sessions/coursebook-\{version}-\{session}/messages",
    obj([
      ("content", v(prompt(v(question), v(page), context))),
      ("cwd", v(knowledge_root)),
      ("model", v(model())),
    ]),
  )
  let answer = checked_answer(
    v(extract_reply(result)),
    obj([("pageById", index_by_id(get(context, "pages")))]),
  )
  record_outcome("public_answered")
  answer
}
