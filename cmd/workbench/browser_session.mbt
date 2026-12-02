///|
#derive(FromJson)
priv struct WorkbenchBrowserSession {
  session_token : String
  csrf_token : String
  expires_unix_ms : Int64
}

///|
fn valid_browser_session(
  session : WorkbenchBrowserSession,
  now : Int64,
) -> Bool {
  session.session_token.has_prefix("lnxs_") &&
  session.session_token.length() > 5 &&
  session.csrf_token != "" &&
  session.expires_unix_ms > now
}

///|
// Re-bootstrap each operation: no reusable session token enters app state,
// storage, URLs or exports; gateway logout/expiry is checked before every call.
async fn load_browser_session(endpoint : String) -> WorkbenchBrowserSession {
  let text : String = request_promise(
      "GET",
      endpoint + "/auth/session",
      "",
      "",
      "",
      "",
      "",
      workbench_read_timeout_ms,
      16384,
    )
    .wait()
    .cast() catch {
      _ =>
        raise WorkbenchClientError::PublicRejected(
          "WorkbenchConnectionUnavailable", "", "", false, false,
        )
    }
  let value = @json.parse(text)
  if value is { "public_error": _, .. } {
    let failure : ClientErrorEnvelope = @json.from_json(value)
    let status = failure.public_error.status
    let code = if status == 401 || status == 403 {
      "Unauthenticated"
    } else if failure.public_error.code == "WorkbenchConnectionTimedOut" {
      "WorkbenchConnectionTimedOut"
    } else {
      "WorkbenchConnectionUnavailable"
    }
    raise WorkbenchClientError::PublicRejected(
      code,
      "",
      "",
      status == 401 || status == 403,
      false,
    )
  }
  try {
    let session : WorkbenchBrowserSession = @json.from_json(value)
    guard valid_browser_session(session, current_unix_ms()) else {
      fail("invalid or expired browser session")
    }
    session
  } catch {
    _ =>
      raise WorkbenchClientError::PublicRejected(
        "Unauthenticated", "", "", true, false,
      )
  }
}
