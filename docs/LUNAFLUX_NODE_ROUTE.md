# Serving a signed LunaFlux text route

This profile lets the LunaNexa controller send an approved text workload
directly to LunaFlux. No vLLM or SGLang server is involved in this path.
Production activation requires the [physical and deployment evidence](LUNAFLUX_RUNTIME_QUALIFICATION.md)
for the exact image, deployment root, target and listener.

## Configuration

An unset or empty `LUNANEXA_RUNTIME_PROTOCOL` selects signed LunaFlux
Chat. The [production manifest](../deploy/controller.yaml) sets that
choice explicitly. Missing approvals stop the controller before it
acquires database leadership or opens a listener. The signed manifest
must name the matching invocation protocol and path.

| Controller setting | Signed invocation protocol | Path |
| --- | --- | --- |
| `lunaflux-promoted-chat-v1` (default) | `OpenAiChatNoCacheV1` | `/v1/chat/completions` |
| `lunaflux-promoted-responses-v1` | `OpenAiResponsesV1` | `/v1/responses` |

Supply the controller with these independently managed deployment inputs.

| Setting | Required content |
| --- | --- |
| `LUNANEXA_LUNAFLUX_ROUTE_FILE` | Absolute path to a UTF-8 JSON [LunaFluxRouteManifest](../runtimes/lunaflux_route.mbt), at most 64 KiB |
| `LUNANEXA_LUNAFLUX_POLICY_FILE` | Absolute path to the independently approved [LunaFluxPromotionVerifierPolicy](../runtimes/lunaflux_promotion_verifier_types.mbt), at most 16 KiB |
| `LUNANEXA_LUNAFLUX_RECEIPTS_FILE` | Absolute path to a JSON array of ten LunaFluxSignedEvidenceApproval records, at most 32 KiB |
| `LUNANEXA_LUNAFLUX_VERIFIER_KEY_FILE` | Absolute secret mount path for the 32–64 raw HMAC key bytes. The controller does not trim a newline or decode Base64 |
| `LUNANEXA_RUNTIME_CREDENTIAL` | Separately injected bearer credential accepted by this deployment |

Leave `LUNANEXA_RUNTIME_ENDPOINT`, `LUNANEXA_RUNTIME_ENDPOINTS_PATH`,
`LUNANEXA_RUNTIME_VERSION`, `LUNANEXA_RUNTIME_IMAGE_DIGEST` and
`LUNANEXA_MODEL_ARTIFACT_DIGEST` unset. The verified route supplies them.
Leave HTTP loopback, `LUNANEXA_EXTERNAL_TEXT_ROUTE_JSON`,
`LUNANEXA_SHARED_TRIAL_TEXT_ROUTE_JSON`, `LUNANEXA_EVENT_TEXT_POOL_JSON`
and `LUNANEXA_MODEL_POOL_JSON` unset. A conflicting setting blocks startup.

Only the two signed profiles above are accepted by the production controller.
Local process-recovery and four-node tests use a separate loopback test entry.
The management-foundation overlay requires the same signed inputs.

### Controller manifest

Run `moon run scripts/render-lunaflux-controller.mbtx` at the repository
root with local `kubectl kustomize`. It renders and checks
`_build/lunaflux-controller/rendered.yaml` without contacting a cluster.
Append `-- responses` for the single-input route or `-- chat-pool` for Chat with a
separate event fleet. These templates use the corresponding
`_build/lunaflux-controller-responses` or `_build/lunaflux-controller-chat-pool`
directory. Set `LUNANEXA_RENDER_DIR` to change the output root.
The [optional Responses patch](../deploy/lunaflux/controller-patch.yaml)
preserves the base controller's HA and image requirements. Rendering creates no secrets, approvals,
runtime image, trust roots, ingress or network rules. The rendered file is
a template with the base deployment's normal placeholders.

| Deployment-owned resource | Required keys |
| --- | --- |
| ConfigMap `lunanexa-lunaflux-candidate` | `route.json` |
| Secret `lunanexa-lunaflux-approvals` | `policy.json`, `receipts.json` |
| Secret `lunanexa-lunaflux-verifier` | `verifier.key` |
| Secret `lunanexa-lunaflux-bearer` | `token` |

Only the controller mounts these inputs. Keep write access to each approval
and verifier resource outside the candidate publisher's permissions. The
controller images use group 65532 to read the projected, read-only files.
Use immutable versions and coordinated rotation. Keep a single provider for
each signed alias.

## Issue and rotate the route

1. Bind one node, registry alias and actual loaded model name to a
   `lunanexa.lunaflux.node-route.v1` manifest. Its `request` is the existing
   `lunanexa.lunaflux.promotion.v1` verification request. The candidate must
   identify a text-only LunaFlux runtime and the exact signed model, launch,
   kernel, image, license, provenance, SBOM and physical serving evidence.
2. Use `LunaFluxRouteManifest::rollout_digest()` as the verifier policy's
   `rollout_digest`. Compute this from the decoded typed record. Hashing raw
   file bytes would make whitespace or input key order change the result.
3. The deployment authority issues ten distinct receipts for that rollout
   and candidate using the approved key ID, per-subject identities and
   [canonical signing material](../runtimes/lunaflux_promotion_verifier.mbt).
   Store the independently reviewed policy and verifier key outside the
   candidate's control. The controller verifies once at startup and closes the
   verifier before serving traffic.
4. Register the matching evaluated model and runtime through normal deployment
   approval. The node must report the approved healthy devices, the active
   deployment and the current controller epoch and generation. The assignment
   must carry the approved image and model and use `/readyz`. The image and
   its deployment wrapper own the verified launch manifest and inherited
   drain channel. The controller does not execute user-supplied commands.
   Both planned and directly submitted assignments require a fresh matching
   heartbeat before the controller signs them. The Kubernetes adapter checks
   the single-node text profile and sets HTTPS for the readiness probe on
   the configured runtime port. The pod probe is not authentication.
   Controller-side verification still requires a trusted TLS listener and
   the exact health and readiness responses. The registered image name
   `lunaflux` must resolve at the approved digest in the node's image store.
5. For a company or public trial assignment the signed HTTPS listener must
   match the node-attested private IP and port exactly and pass the configured
   route policy. Bind the TLS certificate and trust chain accordingly. A
   changed IP requires new approvals. No bearer is sent to a plaintext pod.
6. Rotate by replacing the complete signed configuration and restarting the
   controller under the normal leadership and assignment reconciliation
   process. Roll back with the last approved matching set. An unsigned
   endpoint override cannot redirect the promoted bearer.

## Conversation and tenant policy

Use Responses for a single nonempty text input or one user message. Use
Chat for conversation history. It accepts one optional initial system
message, followed by alternating user and assistant messages ending in a
user message. The limit is 64 messages including the system message.
Text-only content parts are joined within their message. LunaNexa preserves
the roles and lets the approved LunaFlux launch template encode them.
The Chat invocation approval must cover the exact model template,
assistant cue and disabled cache reuse. Its separate signing domain and
path prevent substituting a Responses approval.

Use a deployment that isolates tenants. No tenant, node, workload or
trace identifier is sent. Requests opting into prefix reuse, tools,
images and multi-node execution are outside this profile. The controller
rejects nonzero reported cache use for Chat and for no-cache Responses.
These checks supplement the deployment's isolation controls. In particular,
usage arrives after streaming has begun and cannot enforce worker isolation.

## Four independent event replicas

Set `LUNANEXA_LUNAFLUX_EVENT_POOL_DIR` to an absolute read-only mount.
The [event overlay](../deploy/lunaflux/event-pool-patch.yaml) projects
slots `1` through `4` beneath `/etc/lunanexa/lunaflux-event`. Each slot
uses the four resource types above with a `lunanexa-lunaflux-event-N-`
prefix in place of `lunanexa-lunaflux-`. The bearer Secret key `token`
projects to `bearer` as raw ASCII without a newline. Each slot also needs
its own `route.json`, `policy.json`, `receipts.json` and `verifier.key`.
The ordinary controller route remains independently configured.

Each replica needs a separately approved Chat route with a distinct node
and HTTPS listener, identical runtime specification, approved model
artifact, alias, served model and invocation contract digest. The existing
event policy, registry, heartbeat, reservation, data-class, concurrency
and readiness checks apply. A conflicting managed event deployment blocks
the signed pool. Leave `LUNANEXA_EVENT_TEXT_POOL_JSON`,
`LUNANEXA_MODEL_POOL_JSON` and HTTP loopback disabled. Changing the model
requires new approvals and coordinated rotation.

## Wire behavior and limits

The request has an exact UTF-8 Content-Length and carries the admitted
`max_output_tokens` for Responses or `max_tokens` for Chat. Both ordinary
and streaming calls consume LunaFlux SSE.
The controller checks the response ID, loaded model, finish reason, terminal
usage, per-event and total byte bounds and the final `[DONE]`. The
Responses `output_text` or final Chat content is the remaining stop-prefix tail.
It is appended once. A cancelled or truncated response fails.

Readiness uses the approved `/healthz` and `/readyz` response bodies. It
does not infer model quality, throughput or deployment authority. Run
`moon test --target native --deny-warn runtimes` for local verification.
The [captured HTTP exchanges](../tests/fixtures/lunaflux-wire/README.md)
exercise a native Linux LunaFlux listener and echo worker for Responses,
single-turn Chat and a user, assistant, user conversation. Enabling
this mode in a live cluster needs separately approved TLS and image assets,
physical comparisons, lifecycle evidence and UI validation.

Runtime-specific pool tuning and speculative command overrides are disabled.
Media assignments have separate contracts. Run
`moon test --target native --deny-warn runtimes node/kubernetes` to check
the local assignment and probe contracts.
