///|
pub fn headers(
  token : String,
  subject~ : String = "",
  organization~ : String = "",
  csrf~ : String = "",
  json~ : Bool = false,
) -> @js.Value {
  let result = obj({ "Accept": value("application/json") })
  if token != "" {
    result.set_with_string("Authorization", "Bearer " + token)
  }
  if subject != "" {
    result.set_with_string("X-LunaNexa-Subject", subject)
  }
  if organization != "" {
    result.set_with_string("X-LunaNexa-Organization", organization)
  }
  if csrf != "" {
    result.set_with_string("X-LunaNexa-CSRF", csrf)
  }
  if json {
    result.set_with_string("Content-Type", "application/json")
  }
  result
}

///|
pub fn logout(site : String, csrf : String) -> @js.Promise[@js.Value] {
  promise(() => {
    if site == "/mana" && csrf == "" {
      return undef()
    }
    let prefix = if location("pathname").has_prefix(site + "/") {
      site
    } else {
      ""
    }
    let options = request_options(
      "POST",
      obj({
        "Accept": value("application/json"),
        "X-LunaNexa-CSRF": value(csrf),
      }),
    )
    let response = fetch(prefix + "/auth/logout", options)
    let code = status(response)
    guard flag(response, "ok") || (site == "/mana" && code == 401) else {
      fail("gateway logout HTTP \{code}")
    }
    undef()
  })
}

///|
pub fn preview(site : String, template_id : String) -> @js.Promise[@js.Value] {
  promise(() => {
    let asset = match template_id {
      "youthpolicy-device-undertaking-ofl-v2" =>
        "undertaking-ofl-v2/moonleaf-preview-template.v2.json"
      "youthpolicy-device-undertaking-v1" =>
        "undertaking-v1/moonleaf-preview-template.v1.json"
      _ => "v1/moonleaf-preview-template.v1.json"
    }
    let path = site + "/assets/contracts/youthpolicy/" + asset
    let response = fetch(path, request_options("GET", headers("")))
    guard flag(response, "ok") else {
      fail("MoonLeaf demo scene HTTP \{status(response)}")
    }
    let text = read_text(response)
    guard text.length() <= 524288 else {
      fail("MoonLeaf demo scene exceeds its bound")
    }
    value(text)
  })
}

///|
pub fn file_input(input : @js.Value) -> @js.Value {
  let files = opt(input, "files")
  if exists(files) {
    files.get_with_index(0)
  } else {
    undef()
  }
}

///|
pub fn read_file(id : String, drafts~ : Bool = false) -> @js.Promise[@js.Value] {
  promise(() => {
    let input = checked(() => {
      call(global("document"), "getElementById", [value(id)])
    })
    let file = file_input(input)
    if exists(input) && (drafts || exists(file)) {
      input.set_with_string("value", "")
    }
    if drafts && !exists(file) {
      return parse("null")
    }
    guard exists(file) else { fail("Choose a file first") }
    let limit = if drafts {
      "draft file size limit"
    } else {
      "File exceeds the 16 MiB byte limit"
    }
    let size : Double = file.get_with_string("size")
    if size > 16777216 {
      fail(limit)
    }
    let buffer = run(file, "arrayBuffer", [])
    let count : Double = buffer.get_with_string("byteLength")
    if count > 16777216 {
      fail(limit)
    }
    let decoder = create("TextDecoder", [
      value("utf-8"),
      obj({ "fatal": value(true) }),
    ])
    let text = checked(() => call(decoder, "decode", [buffer]))
    if string_or(text).length() > 4194304 {
      fail(
        if drafts {
          "draft text size limit"
        } else {
          "File exceeds the 4 Mi-character limit"
        },
      )
    }
    text
  })
}

///|
pub fn save(
  filename : String,
  content : @js.Value,
  mime~ : String = "",
  mount~ : Bool = false,
  delay_ms~ : Int32 = -1,
) -> Unit raise {
  let parts = @js.JsArray::new()
  parts.push(content)
  let blob = checked(() => {
    create("Blob", [value(parts), obj({ "type": value(mime) })])
  })
  let url = checked(() => call(global("URL"), "createObjectURL", [blob]))
  fn revoke() {
    invoke(global("URL"), "revokeObjectURL", [url])
  }
  defer (if delay_ms < 0 {
    revoke()
  } else {
    timer(delay_ms, revoke) |> ignore
  })
  let doc = global("document")
  let link = checked(() => call(doc, "createElement", [value("a")]))
  link.set_with_string("href", url)
  link.set_with_string("download", filename)
  link.set_with_string("rel", "noopener")
  if mount {
    link.set_with_string("hidden", true)
    let _ = checked(() => call(get(doc, "body"), "appendChild", [link]))
  }
  defer (if mount { invoke(link, "remove", []) })
  let _ = checked(() => call(link, "click", []))
}

///|
pub fn download(
  path : String,
  token : String,
  organization : String,
  limit : Int64,
  digest : String,
  filename : String,
  digest_bytes : (Bytes) -> String,
  evidence~ : Bool = false,
) -> @js.Promise[@js.Value] {
  promise(() => {
    let address = if evidence {
      let location = get(global("window"), "location")
      let url = checked(() => {
        create("URL", [value(path), get(location, "href")])
      })
      guard field(url, "origin") == field(location, "origin") &&
        field(url, "username") == "" &&
        field(url, "password") == "" else {
        fail("Evidence transfer must use the configured same-origin ingress")
      }
      url
    } else {
      value(path)
    }
    let h = obj({ "Authorization": value("Bearer " + token) })
    if organization != "" {
      h.set_with_string("X-LunaNexa-Organization", organization)
    }
    let options = request_options("GET", h)
    options.set_with_string("credentials", "omit")
    let response = run(@js.globalThis, "fetch", [address, options])
    guard flag(response, "ok") else {
      fail("Download failed with HTTP \{status(response)}")
    }
    let buffer = run(response, "arrayBuffer", [])
    let size : Double = buffer.get_with_string("byteLength")
    guard size.to_int64() <= limit else {
      fail(
        if evidence {
          "File exceeds authorized size"
        } else {
          "Downloaded file exceeds its authorized size"
        },
      )
    }
    guard digest_bytes(create("Uint8Array", [buffer]).cast()) == digest else {
      fail(
        if evidence {
          "Evidence digest mismatch"
        } else {
          "Downloaded file digest does not match the verified artifact"
        },
      )
    }
    save(filename, buffer)
    value(filename)
  })
}

///|
pub fn choose_file(accept : String) -> @js.Promise[@js.Value] {
  fn executor(resolve : (@js.Value) -> Unit, reject : (@js.Value) -> Unit) {
    let input = call(global("document"), "createElement", [value("input")])
    input.set_with_string("type", "file")
    input.set_with_string("accept", accept)
    input.set_with_string("onchange", () => resolve(file_input(input)))
    input.set_with_string("oncancel", () => {
      reject(value("File selection was cancelled"))
    })
    invoke(input, "click", [])
  }
  create("Promise", [value(executor)]).cast()
}

///|
pub fn matches(raw : String, pattern : String) -> Bool {
  call(create("RegExp", [value(pattern)]), "test", [value(raw)]).cast()
}
