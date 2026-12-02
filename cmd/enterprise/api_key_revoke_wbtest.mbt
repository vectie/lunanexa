///|
test "revocation accepts legacy and nullable timestamps" {
  for
    value in [
      (
        { "key_id": "test-key", "revoked_unix_ms": [Json(1791994746000L)] } :
        Json),
      { "key_id": "test-key", "revoked_unix_ms": Json(1791994746000L) },
    ] {
    let revoked : PortalApiKeyRevokeView = @json.from_json(value)
    assert_eq(revoked.key_id, "test-key")
    assert_eq(revoked.revoked_unix_ms, Some(1791994746000L))
  }
}

///|
extern "js" fn mock_key_revocation(
  post_body : String,
  get_status : Int32,
  get_body : String,
) -> (Bool) -> String =
  #| (postBody, getStatus, getBody) => {
  #|   const previous = globalThis.fetch;
  #|   const requests = [];
  #|   globalThis.fetch = async (url, options) => {
  #|     if (new URL(url).origin !== "https://key-revoke-fixture.invalid") return previous(url, options);
  #|     if (!options.signal) throw new Error("missing timeout");
  #|     requests.push([options.method, new URL(url).pathname, options.headers["X-LunaNexa-Organization"]]);
  #|     const post = options.method === "POST";
  #|     if (post && !postBody) throw new Error("response lost");
  #|     return {ok: post || getStatus === 200, status: post ? 200 : getStatus, text: async () => post ? postBody : getBody};
  #|   };
  #|   return restore => {
  #|     if (restore) globalThis.fetch = previous;
  #|     return JSON.stringify(requests);
  #|   };
  #| }

///|
async test "revocation confirms the exact receipt or reads that key only in its company" {
  let portal = @enterprise_ui.demo_state()
  let model = {
    ..gateway_auth_test_model(),
    endpoint: "https://key-revoke-fixture.invalid",
    token: "lnxs_fixture",
    portal,
  }
  let key = portal.api_keys[0]
  let time = 1791994746000L
  let revoked = { ..key, revoked_unix_ms: Some(time), }
  let correct = ({ "key_id": key.key_id, "revoked_unix_ms": Json(time) } : Json).stringify()
  let wrong = ({ "key_id": "other-key", "revoked_unix_ms": Json(time) } : Json).stringify()
  let missing = (
    { "key_id": key.key_id, "revoked_unix_ms": Json::null() } : Json).stringify()
  fetch_fixture_mutex.acquire()
  defer fetch_fixture_mutex.release()
  for
    (submit, post, get_status, get_body, outcome, count) in [
      (true, correct, 500, "", RevokedKey(time), 1),
      (true, wrong, 200, Json([key]).stringify(), KeyNotRevoked, 2),
      (true, missing, 200, Json([revoked]).stringify(), RevokedKey(time), 2),
      (true, "", 503, "", KeyRevocationUnavailable, 2),
      (true, "", 401, "", KeyRevocationSessionExpired, 2),
      (false, "", 200, Json([revoked]).stringify(), RevokedKey(time), 1),
      (false, "", 200, "[]", KeyNotInCatalog, 1),
    ] {
    let probe = mock_key_revocation(post, get_status, get_body)
    defer ignore(probe(true))
    let actual = request_api_key_revocation(model, key, submit~)
    match (actual, outcome) {
      (RevokedKey(at), RevokedKey(expected)) => assert_eq(at, expected)
      (KeyNotRevoked, KeyNotRevoked)
      | (KeyNotInCatalog, KeyNotInCatalog)
      | (KeyRevocationUnavailable, KeyRevocationUnavailable)
      | (KeyRevocationSessionExpired, KeyRevocationSessionExpired) => ()
      _ => fail("unexpected revocation result")
    }
    guard @json.parse(probe(false)) is Array(requests) else {
      fail("expected request log")
    }
    assert_eq(requests.length(), count)
    let company = key.organization_id.unwrap()
    if submit {
      assert_eq(
        requests[0],
        Json(["POST", "/v1/portal/self/api-keys/\{key.key_id}:revoke", company]),
      )
    }
    if !submit || count == 2 {
      assert_eq(
        requests[count - 1],
        Json(["GET", "/v1/portal/self/api-keys", company]),
      )
    }
  }
}

///|
test "the selected revocation blocks secret actions until the original key is verified" {
  let portal = { ..@enterprise_ui.demo_state(), route: AccountAccess, }
  let model = { ..gateway_auth_test_model(), token: "lnxs_fixture", portal, }
  let key = portal.api_keys[0]
  let emit : @rabbita.Emit[AppMessage] = Emit(_ => @rabbita.none)
  let confirm = Portal(ConfirmRevokeApiKey(key.key_id))
  assert_true(update(model, confirm, emit).0 == model)
  let opened = update(model, Portal(BeginRevokeApiKey(key.key_id)), emit).0
  assert_eq(opened.portal.api_key_revoke_id, Some(key.key_id))
  assert_true(
    update(opened, Portal(ConfirmRevokeApiKey("other-key")), emit).0 == opened,
  )
  let pending = update(opened, confirm, emit).0
  assert_false(pending.portal.loading)
  assert_true(update(pending, confirm, emit).0 == pending)
  assert_true(
    update(pending, Portal(CopySavedApiKey(key.key_id)), emit).0 == pending,
  )
  guard pending.portal.api_key_revocation is RevokeChecking(_, id) else {
    fail("expected one dispatch")
  }
  let unknown = update(
      pending,
      scoped_outcome(
        pending,
        ApiKeyRevocationChecked(id, KeyRevocationUnavailable),
      ),
      emit,
    ).0
  assert_true(unknown.portal.api_key_revocation is RevokeUnconfirmed(_))
  assert_true(@enterprise_ui.render(unknown.portal).contains("Check status"))
  assert_true(update(unknown, confirm, emit).0 == unknown)
  let checking = update(
      unknown,
      Portal(CheckApiKeyRevocation(key.key_id)),
      emit,
    ).0
  guard checking.portal.api_key_revocation is RevokeChecking(_, check_id) else {
    fail("expected read-only check")
  }
  let time = 1791994746000L
  let late = scoped_outcome(
    checking,
    ApiKeyRevocationChecked(id, RevokedKey(time)),
  )
  assert_true(update(checking, late, emit).0 == checking)
  let done = scoped_outcome(
    checking,
    ApiKeyRevocationChecked(check_id, RevokedKey(time)),
  )
  let confirmed = update(checking, done, emit).0
  assert_true(confirmed.portal.api_key_revocation is RevokeReady)
  assert_eq(confirmed.portal.api_keys[0].revoked_unix_ms, Some(time))
  let signed_out = signed_out_model(checking)
  assert_true(update(signed_out, done, emit).0 == signed_out)
  assert_eq(
    preserve_confirmed_key_revocations(confirmed.portal.api_keys, [key])[0].revoked_unix_ms,
    Some(time),
  )
  let foreign = { ..key, tenant_ref: "other-tenant", }
  assert_eq(
    preserve_confirmed_key_revocations(confirmed.portal.api_keys, [foreign]),
    [foreign],
  )
}
