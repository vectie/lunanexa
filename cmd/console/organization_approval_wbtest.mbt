///|
extern "js" fn mock_organization_approval(
  status : Int32,
  response : String,
) -> (Bool) -> String =
  #| (status, response) => {
  #|   const previousFetch = globalThis.fetch;
  #|   const calls = [];
  #|   globalThis.fetch = async (url, options) => {
  #|     if (!url.startsWith('https://organization-approval.invalid/')) return previousFetch(url, options);
  #|     calls.push({method: options.method, url, bounded: options.signal !== undefined,
  #|       body: JSON.parse(options.body)});
  #|     return {ok: status === 200, status, text: async () => {
  #|       if (status === 0) throw new Error('approval response body could not be read');
  #|       return response;
  #|     }};
  #|   };
  #|   return (restore) => {
  #|     if (restore) globalThis.fetch = previousFetch;
  #|     return JSON.stringify(calls);
  #|   };
  #| }

///|
async test "organization approval requires a bounded and matching receipt" {
  notification_fetch_mutex.acquire()
  defer notification_fetch_mutex.release()
  let endpoint = "https://organization-approval.invalid"
  let organization_id = "example-company"
  let legal_name = "Example Company Ltd"
  let receipt : Map[String, Json] = {
    "organization_id": Json(organization_id),
    "state": "Active",
    "verification_ref": "operator-approval:824824998d43601c6971e7937b07e500",
    "legal_profile": { "legal_name": Json(legal_name) },
  }
  let accepted = Json::object(receipt).stringify()
  let encode_change = fn(field : String, value : Json) {
    let changed = receipt.copy()
    changed[field] = value
    Json::object(changed).stringify()
  }
  let expected_call : Json = {
    "method": "POST",
    "url": "\{endpoint}/v1/commercial/organizations/\{organization_id}:approve",
    "bounded": true,
    "body": { "expected_legal_name": Json(legal_name) },
  }
  for
    (status, response, expected) in [
      (200, accepted, 200),
      (200, "", 503),
      (200, encode_change("organization_id", "other-company"), 503),
      (200, encode_change("state", "PendingVerification"), 503),
      (200, encode_change("verification_ref", "provider-only"), 503),
      (
        200,
        encode_change("legal_profile", { "legal_name": "Other Company Ltd" }),
        503,
      ),
      (401, "", 401),
      (409, "", 409),
      (0, "", 503),
    ] {
    let probe = mock_organization_approval(status, response)
    defer ignore(probe(true))
    let result = submit_organization_approval(
      endpoint, "fixture-token", organization_id, legal_name,
    )
    let result_code = match result {
      RegistrationApproved => 200
      RegistrationSessionExpired => 401
      RegistrationChanged => 409
      RegistrationApprovalFailed => 503
    }
    assert_eq(result_code, expected)
    assert_eq(@json.parse(probe(false)), Json([expected_call]))
  }
}
