# MaaS client quickstart

[Public guide](https://suanli.kechuangfuwu.com:8443/docs/?page=client-api).
Choose a ready model on MaaS. Check the current card for the alias and limits.
The terminal examples below use GLM. Substitute the selected alias for other models.

| Setting | Value |
| --- | --- |
| Base URL | `https://suanli.kechuangfuwu.com:8443/user/v1` |
| Full chat URL | `https://suanli.kechuangfuwu.com:8443/user/v1/chat/completions` |
| Model ID | `glm-5.3.flash` or `qwen4-35b-a3b` |
| Authentication | `Authorization: Bearer <your saved lnx_ secret>` |
| Recommended output | `16384` tokens |

Use **MaaS → Connect** or create a scoped key if none matches. The optional
public test makes up to two short calls under normal quota and billing rules.
The listing check is skipped for inference-only keys. In **Account & API keys**,
keys remain masked as `********`. Use the eye to reveal the actual `lnx_…`
secret or the copy icon to copy it again while it is active. The `api-key-…`
value is a record ID and cannot authenticate a request. Keep secrets out of
public documentation, public QR codes and support messages.

## WorkBuddy and DeepSeek Harness

In WorkBuddy enable Custom protocol and use the full chat URL. In DeepSeek
Harness use the OpenAI base URL. Configure one entry per alias. The two
profiles tested on December 10 reserve 16384 output tokens and leave
507904 input tokens including formatting in a 524288-token window. Keep
tools enabled. Only the verified Qwen vision image accepts image input
in those profiles. Use text for GLM. Check byte and lease limits separately.

## TRAE

1. Open **Settings → Models → Add model → Custom model**.
2. Choose **OpenAI Chat Completions**. Enable **Full URL** and paste the full
   chat URL from the table. Set Model ID to `glm-5.3.flash` and enter your own
   saved secret in API key.
3. Expand **Advanced configuration → Context window** and set **Output** to
   `16384`. Choose the **Default** model family and turn image input off for
   this text endpoint. Save and start a new conversation.

If your client uses a base URL instead, use the base URL from the table and
let it append `/chat/completions` once. Keep `:8443` and `/user/v1`.
TRAE documents these controls in its
[official model guide](https://docs.trae.cn/ide_models).

## Terminal examples

Load the saved secret privately into the local `API_KEY` environment variable
using your secret manager. These commands contain no secret and do not send a
request when that variable is empty.

### Model discovery

```sh
test -n "$API_KEY" && curl --fail-with-body --silent --show-error \
  'https://suanli.kechuangfuwu.com:8443/user/v1/models' \
  -H "Authorization: Bearer $API_KEY"
```

### Chat

```sh
test -n "$API_KEY" && curl --fail-with-body --silent --show-error \
  'https://suanli.kechuangfuwu.com:8443/user/v1/chat/completions' \
  -H "Authorization: Bearer $API_KEY" \
  -H 'Content-Type: application/json' \
  --data-binary '{"model":"glm-5.3.flash","messages":[{"role":"user","content":"Hello"}],"max_tokens":1024,"stream":false}'
```

### Stream

```sh
test -n "$API_KEY" && curl --fail-with-body --silent --show-error --no-buffer \
  'https://suanli.kechuangfuwu.com:8443/user/v1/chat/completions' \
  -H "Authorization: Bearer $API_KEY" \
  -H 'Content-Type: application/json' \
  --data-binary '{"model":"glm-5.3.flash","messages":[{"role":"user","content":"Hello"}],"max_tokens":1024,"stream":true}'
```

A normal response needs assistant text and a finish reason. A successful
stream has text chunks, a terminal finish reason and `[DONE]`. A stream can
return HTTP 200 with an error event, so inspect its events too.

## Limits and errors

- **Unauthenticated / 401**: use the secret, check expiry/revocation and model
  scope. A key record ID is not a credential.
- **InvalidRequest / max_tokens**: recommended output is `16384`. Current
  policy accepts 1–131072, omission or `null`. Model context capacity and
  output budget are separate settings.
- **RequestBudgetExceeded**: reduce conversation history, attached files or
  tool definitions. The deployed generation-7 profile has a **16 MiB UTF-8
  JSON request-body ceiling** and a separate **10,000,000-byte input budget**.
  These two values were re-read from the deployed settings on 2026-11-10.
  The GLM context configuration is **524,288 tokens**, as recorded in
  [GLM startup verification](GLM_STARTUP.md). It covers the prompt and the
  generated response together. For example, reserving 16,384 output tokens
  leaves up to 507,904 tokens for the prompt, including chat formatting.
- **WorkspaceLimitExceeded**: check whether the error names the input size, the
  requested output, or both. The input allowance counts the serialized UTF-8
  prompt, history, tool definitions and encoded attachments. An operator can
  adjust the input allowance for an existing regular workspace lease.
- **RuntimeUnavailable**: check that MaaS shows the service ready. A stopped
  service requires an authorized start. Client retries cannot start it.
  If the problem persists, give the operator the public
  error and time without a key or private prompt.

The current adapter supports ordinary and streamed text, multipart text,
function calls and tool-result history. Null optional parameters are treated
as omitted. These checks do not claim support for images or arbitrary OpenAI
API extensions.

## Private client connection QR

In the signed-in MaaS page, select **Connection QR** and choose an active saved
key. Its QR appears immediately. Alternatively, create a scoped API key and expand
**Client connection QR** in its key dialog. The QR carries the base URL, model, output
limit and API secret as a generic `openai.connection.v1` JSON descriptor.

The QR stays inside the signed-in flow, works independently of guest Wi-Fi,
and is cleared when its panel closes. It is a credential: scan it only with
your own trusted client. Documentation contains no usable secret or private
QR. Expired or revoked keys cannot be retrieved. A QR does not create or extend authorization.
