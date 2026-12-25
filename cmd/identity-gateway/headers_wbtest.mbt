///|
test "mixed-case headers retain machine authority and cookie lookup" {
  let headers : @http.Headers = {
    "aUtHoRiZaTiOn": "Bearer lnx_fixture",
    "cOoKiE": "session=fixture-token",
  }
  assert_eq(header(headers, "Authorization"), Some("Bearer lnx_fixture"))
  assert_eq(cookie_value(headers, "session"), Some("fixture-token"))
  assert_true(
    enterprise_machine_request_allowed(Enterprise, Get, "/v1/models", headers),
  )
  headers["oRiGiN"] = "https://untrusted.invalid"
  assert_false(
    enterprise_machine_request_allowed(Enterprise, Get, "/v1/models", headers),
  )
}

///|
test "scoped model requests accept desktop Fetch metadata without browser session authority" {
  let headers : @http.Headers = {
    "Authorization": "Bearer lnx_" + "a".repeat(64),
    "sec-fetch-mode": "cors",
  }
  assert_true(
    enterprise_machine_request_allowed(Enterprise, Get, "/v1/models", headers),
  )
  assert_true(
    enterprise_machine_request_allowed(
      Enterprise,
      Post,
      "/v1/chat/completions",
      headers,
    ),
  )
  headers["Origin"] = "null"
  headers["Referer"] = "https://desktop-client.invalid/"
  headers["Sec-Fetch-Site"] = "cross-site"
  headers["Sec-Fetch-Dest"] = "empty"
  assert_true(
    enterprise_machine_request_allowed(Enterprise, Get, "/v1/models", headers),
  )
  assert_true(
    enterprise_machine_request_allowed(
      Enterprise,
      Post,
      "/v1/chat/completions",
      headers,
    ),
  )
  assert_false(
    enterprise_machine_request_allowed(Operator, Get, "/v1/models", headers),
  )
  assert_false(
    enterprise_machine_request_allowed(
      Enterprise,
      Post,
      "/v1/accounts",
      headers,
    ),
  )
  assert_false(
    enterprise_machine_request_allowed(
      Enterprise,
      Post,
      "/v1/workloads",
      headers,
    ),
  )
  assert_false(
    enterprise_machine_request_allowed(
      Enterprise,
      Post,
      "/v1/client-handoffs:redeem",
      headers,
    ),
  )
  headers["Cookie"] = "session=fixture"
  assert_false(
    enterprise_machine_request_allowed(Enterprise, Get, "/v1/models", headers),
  )
  headers.remove("Cookie")
  headers["Authorization"] = "Bearer lnx_incomplete"
  assert_false(
    enterprise_machine_request_allowed(Enterprise, Get, "/v1/models", headers),
  )
  headers["Authorization"] = "Bearer browser-session"
  assert_false(
    enterprise_machine_request_allowed(Enterprise, Get, "/v1/models", headers),
  )
  headers.remove("Authorization")
  assert_false(
    enterprise_machine_request_allowed(Enterprise, Get, "/v1/models", headers),
  )
}

///|
test "only chat accepts an external conversation hint and never a worker scope" {
  let req : @http.Request = {
    meth: Post,
    path: "/v1/chat/completions",
    headers: {
      "x-conversation-id": "window-a",
      "x-Moon-trace-id": "trace_a:4.1-42",
      "X-LunaFlux-Session": "untrusted",
      "X-LunaFlux-Cache-Scope": "untrusted",
    },
  }
  let forwarded = forward_request_headers(req)
  assert_eq(forwarded.get("X-Conversation-ID"), Some("window-a"))
  assert_eq(forwarded.get("X-Moon-Trace-ID"), Some("trace_a:4.1-42"))
  assert_eq(
    forward_request_headers({ ..req, path: "/v1/models", }).get(
      "X-Moon-Trace-ID",
    ),
    None,
  )
  let invalid = { ..req, headers: { "X-Moon-Trace-ID": "two words" }, }
  assert_eq(forward_request_headers(invalid).get("X-Moon-Trace-ID"), None)
  assert_eq(forwarded.get("X-LunaFlux-Session"), None)
  assert_eq(forwarded.get("X-LunaFlux-Cache-Scope"), None)
  assert_eq(
    forward_request_headers({ ..req, path: "/v1/models", }).get(
      "X-Conversation-ID",
    ),
    None,
  )
}

///|
test "proxy forwards only allowed headers independent of input casing" {
  let request : @http.Request = {
    meth: Get,
    path: "/v1/models",
    headers: {
      "aCcEpT": "application/json",
      "rAnGe": "bytes=10-20",
      "x-LuNaNeXa-OrGaNiZaTiOn": "org-fixture",
      "aUtHoRiZaTiOn": "Bearer untrusted",
      "cOoKiE": "session=private",
      "x-LuNaNeXa-IdEnTiTy-SuBjEcT": "forged",
    },
  }
  let forwarded = forward_request_headers(
    request,
    authorization="Bearer trusted",
  )
  assert_eq(forwarded.get("Accept"), Some("application/json"))
  assert_eq(forwarded.get("Range"), Some("bytes=10-20"))
  assert_eq(forwarded.get("X-LunaNexa-Organization"), Some("org-fixture"))
  assert_eq(forwarded.get("Authorization"), Some("Bearer trusted"))
  assert_eq(forwarded.get("Cookie"), None)
  assert_eq(forwarded.get("X-LunaNexa-Identity-Subject"), None)
}
