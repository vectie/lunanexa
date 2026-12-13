# GLM native route cutover

## Current configuration and evidence scope — 2026-11-10

The 1M upgrade below is historical. The owner subsequently authorized 524,288
context tokens, verified by the 2026-11-08 startup and small JSON/SSE checks in
[GLM startup](GLM_STARTUP.md). Later stop decisions remain authoritative. This
report does not assert current online state. Request-body and input-byte budgets
are separate from model context and remain governed by the effective settings.

## TensorFold 1M upgrade — 4 November 2026

The `.178/.179` pair now serves the same approved
`LibertAIDAI/GLM-5.3-Flash-NVFP4` checkpoint with TensorFold 1.2.2 native CUDA,
MTP + copies and a 1,048,576-token context. `.176` video and `.177` Qwen are
unchanged. No new user admission or model concurrency cap was introduced.

Source: [TensorFold](https://github.com/ashhart/TensorFold), upstream commit
`00e7dddbdb2dd0c481f3d7e8d850fa3e1f2e80b7`, with local compatibility commit
`b1922fc9c47b00774a6d183bb19517dffca314c9`. The patch in
`deploy/patches/tensorfold/1.2.2-nvfp4-bf16-dense.patch` selects the existing
BF16 loader and scratch shapes for dense projections retained as BF16 inside
this NVFP4 checkpoint. It does not convert weights or reduce KV precision.
Both ranks run binary SHA-256
`57894967f6466b83928ffcb675ac679c4cca2155506b986b13e41e2bf903e79d`.

The measured allocation is 93.83 GiB model memory per rank, a shared BF16 KV
pool of 2,056 × 512-token pages (12.80 GiB), eight execution streams and 2,048-row
prefill passes. The pool accommodates one full 1M window, not eight simultaneous
1M requests. The engine reserve is 3 GiB. Observed host `MemAvailable` during
the long test was about 1.2/1.9 GiB. Existing host swap was nonzero. Short sampled
`vmstat` intervals showed no swap-out. This is a tight memory fit, not a soak
test or a promise of spare memory for other workloads on the pair.

Runtime qualification (direct private HTTP, temperature 0, same Low reasoning
effort as the old engine):

| Test | Input / output tokens | First token | Total | Result |
| --- | --- | ---: | ---: | --- |
| Ordinary decoding, factual QA | 99 / 157 | 328 ms | 9,143 ms | Natural stop |
| MTP, same factual QA | 99 / 157 | 322 ms | 5,581 ms | Exact same token SHA-256 |
| Cold long-context retrieval | 1,039,976 / 38 | 851,444 ms | 852,537 ms | All three beginning/middle/end codes exact; natural stop |

The ordinary/MTP token SHA-256 is
`d9af064140f42e57427d58e1ced1f7ead41fc8426d3912501b14032d535cb74e`.
The long prompt was synthetic repeated material with three needles. This proves
allocation and this retrieval case. It does not certify arbitrary 1M document
reasoning. Cold prefill took about 14 minutes, and is not low latency.

LunaNexa now forwards reasoning deltas and actual `finish_reason` instead of
reporting a truncated response as `stop`. The identity gateway body allowance
is 16 MiB. The active immutable settings ConfigMap is
`lunanexa-admin-settings-glm-1m-20261104` (generation 7), with 16 MiB body and
10,000,000 UTF-8 input-byte budgets. Output, timeout and concurrency budgets
were not reduced. The GPU service EndpointSlice now targets `.178:18889` while
the existing Service port and public alias `glm-5.3.flash` remain unchanged.
The two existing controller egress rules were updated to the selected engine
port 18889 and lifecycle port 5908 at their existing single-host destinations.
The first cluster-path probe exposed these stale port rules. Direct manager
health alone did not prove the container path. The repaired loopback proxy
path now reaches the backend successfully.
The live LunaNexa runtime adapter then passed JSON arithmetic, SSE usage,
consumer cancellation and a subsequent successful request through the actual
controller loopback proxy and Kubernetes Service. This is transport acceptance,
not customer authorization acceptance.

Lifecycle ownership uses the same host token and existing SSH accounts through
the user service `lunanexa-glm-tensorfold-control.service` on `.175:5908`.
It observes only `lunanexa-glm-tensorfold-rank0/1.service`. The old root-owned
adapter on 5907 still targets the stopped LunaFlux units. The new configurable
memory observations are 768 MiB minimum host availability and 116 GiB maximum
GPU process memory for this allocation. Legacy defaults remain 16/100 GiB.
No node permissions were expanded. Route, EndpointSlice, network policies, controller, identity
gateway and application unit snapshots are retained under
`/home/HwHiAiUser/glm-tensorfold-20261104` on `.175`. Rollback must stop the new
pair before starting the old pair, restore its route and lifecycle origin, and
restore the old application if reverting to an 8K engine.

The controller is Ready 1/1, identity gateway 2/2, lifecycle reports `Running`,
and the actual Kubernetes GLM Service health request succeeds. Six focused
transport/lifecycle tests pass, including 1.2 MB Chinese request forwarding,
early SSE delivery, cancellation and truncation reporting. `moon info` and
formatting completed. The warning-denied native phase gates remain blocked by
existing deprecated-method warnings outside this change. They are not recorded
as passing. Browser automation currently fails with `browser.user is unavailable`,
so these checks are not a new signed-in portal acceptance.
Six contract tests also pass. The isolation/public-response heuristic still
flags the existing `api/shared_trial_offerings_wbtest.mbt` fixture.

The organization application now runs from `business-apps-20261104.parallel-v2`
on `.175`, with two parallel BP assessments followed by one synthesis. The final
live fixture completed three calls and HTML/Word/PDF/evidence export in
245.614 seconds, with 12,620 input and 8,271 output tokens and natural stops.
TTFT was 2.749 / 3.234 / 6.441 seconds. Tails 0.113 / 0.001 / 0.001 seconds.
Twelve application tests and the opt-in live workflow test pass. The live
fixture's ambiguous title was clarified before the final run. Earlier failed
name assertions remain recorded. Manual review still found incorrect monetary
arithmetic in model prose (1000 × 2万元 is 2000万元, not 200万元). Workflow and
export acceptance is not universal answer-quality parity. Full source evidence
and all report sections remain available for review. No output was truncated to
obtain a faster result.

Raw non-secret benchmark results are in `output/glm-tensorfold-20261104/`.
The following sections describe historical LunaFlux deployments, not current
TensorFold allocation.

The existing company route `glm-5.3.flash` passed authenticated public acceptance
on the LunaFlux NVFP4 pair on 19 October 2026. The old EXL3/vLLM
pair remains stopped. This is an explicit
externally operated text binding, not a fabricated single-node managed
deployment. LunaNexa owns tenant admission, the public alias, metadata and
the lifecycle adapter. LunaFlux owns inference and the two-rank protocol.

## Historical capacity upgrade — validated19 October 2026, 11:37 CST

The public company alias is online with the accepted native NVFP4 TP2 revision
`5f864415bc33aa630e9c0df4a99b68a7ec40769a`. Both persistent units were installed
from the physically tested private artifacts, started by the paired lifecycle
owner, and validated through the real customer-facing route. The old engine
remains stopped. No model payload hashes or integrity scans were computed.

The installed LunaFlux5f864415 allocation has8,192 logical context tokens,
eight resident sequences, sixteen waiting slots, sixteen preparation lanes,
eighteen HTTP connection slots, and 513 shared 16-token history pages (one
reserved). Preparation lanes are not the total owned-request ceiling. Excess
HTTP clients can backpressure before admission. It does **not** promise eight
full 8K histories.
The installer preserves the accepted opaque runtime's capacity fields instead
of reinstating2K/four-slot defaults. The route ConfigMap and controller runtime
revision now describe this allocation.16K/32K are not qualified. The8K history
pool is shared. This does not promise eight simultaneous full-context requests.

The native 47a1f351 context sweep completed 64 exact-label answers, including
7,973 actual input tokens and C16 queued bursts, within the resource limits.
Broader Chinese output exposed a separate token-budget UTF-8 finalization
failure. The 5f864415 build distinguishes a budget cutoff from complete-text
EOS, retaining the valid text prefix without weakening malformed-byte checks.
Its ARM build,33 pinned ARM text tests and5,297 local native tests pass. The exact
512-token Chinese failure now passes JSON/SSE with valid UTF-8 and a `length`
finish. Complete-answer requests use a larger allowance. No GPU arithmetic or
checkpoint changed. Twelve broad answers all finished naturally, but the SQL
answer's extra tie-handling example is wrong and the JSON-only prompt returns
Markdown fences. Those answer-quality caveats remain documented. Transport
success is not a universal quality certification or reference-parity claim.

Public acceptance with an existing company key passed JSON arithmetic323,
multi-turn42, Chinese SSE/final usage, two concurrent requests, cancellation
after a real content token, recovery, and the literal7,973-token retrieval prompt.
Post-test runtime metrics: eight admissions, seven completions, one cancellation,
zero failures/restarts, zero active requests, queue and retained KV pages.
Readiness is true. Model discovery advertises8192. The temporary local company
key copy was removed. No key was created, revoked or granted new permissions.

Private fixed qualification observed GPU97,951/97,979MiB, host available at
least16,894,464/19,084,300KiB and zero unit swap. Production observation also stayed
within100GiB/rank and16GiB host reserve, enforced by the existing lifecycle owner.
The host margin is tight. Controller rollout had one initial database-connection
failure/restart, then stayed ready. Gateway restart counts remained zero. The
portal's cached session was stale and reload requires sign-in, so the live
authenticated API (not an unrefreshed portal card) is the acceptance evidence.

Evidence: `/tmp/lunanexa-glm-context-fixed-install-20261019-v1`,
`/tmp/lunanexa-glm-context-route-20261019-v1`,
`/tmp/lunanexa-glm-public-sequence-20261019-v1` and
`/tmp/lunanexa-glm-public-context8k-20261019-v1`. LunaFlux's full report is
`docs/GLM_FULL_SERVICE_WIRING_2026-10-18.md` in its repository. The fixed native
7,973-token complete answer took110.694s versus vLLM18.362s on matched private
HTTP prompts and10 output tokens each. Public-route acceptance is separate from
that timing comparison. Expanded capacity is not a long-prefill speed fix.

At the initial inspection, the prior71061272 native peer had exited with SIGABRT
at02:04CST and the manager stopped its coordinator. This is not an established
OOM cause or a demonstrated fix in the new implementation. Current bounded
acceptance is not a multi-hour soak. Historical lower-context results below
remain scoped to their original allocation.

## Deployment contract

- Preserve the public alias and company scope. Publish NVFP4 as a distinct
  checkpoint version, never relabel the old EXL3 artifact as NVFP4.
- Resolve the backend credential from deployment-owned secret configuration.
  pass it to readiness and inference, never to public responses.
- Select the text Chat Completions upstream protocol explicitly. The deployed
  LunaFlux Responses parser accepts string input, not structured conversations
  or metadata. Preserve roles and generation limits through its Chat endpoint.
  normalize JSON/SSE and usage in the platform adapter. Never flatten multi-turn
  messages or silently discard tools to make the request succeed.
- Use persistent paired native units with coordinator-first graceful stop,
  `KillMode=mixed`, bounded termination and no acceptance-run time limit.
- Start the peer before the coordinator, only with both GPUs idle and at least
  16 GiB host memory available. Keep each rank at 100 GiB, no unit swap.
- Observe both units and memory while running. A peer exit or resource-limit
  violation stops the owned pair, not unrelated workloads. Do not independently
  restart one TP rank into a surviving peer.
- The tested initial allocation is four resident sequences, 64 prefill rows
  and 2048 context tokens per sequence. This is an allocation, not the model's
  architectural context limit or a claim of all vLLM features.
- Reuse the source-pinned executable and AOT files validated on both Sparks.
  do not compute payload hashes or scan checkpoint integrity during cutover.
  Existing declared artifact identifiers remain metadata, not new verification.

## Rollout and acceptance

Keep the public route unavailable until private loading, real gateway JSON/SSE
generation, model identity, concurrency, cancellation/reuse and memory checks
pass. Preserve the previous route configuration and stopped containers for
rollback. Rollback must not silently restore the old engine without operator
intent. Test lifecycle stop/start through LunaNexa before enabling public
traffic. Record actual results here. The plan itself is not evidence of an
online service.

## Observed acceptance — 18 October 2026

This section preserves the pre-cutover observations and blockers. The completed
public cutover is recorded below. Its former pending states are not current.

The native pair is installed at persistent user-owned paths on both Sparks,
using the previously validated LunaFlux revision
`7106127262375b5dab6b98a23c2d1d07412ce45e`. Model files are hard-linked from
the existing NVFP4 checkpoint. No payload copies or digest scans were needed.
The existing approved NVFP4 registry record remains a distinct model version.

The manager lifecycle adapter was installed from LunaNexa `cef2eb7`. Its paired
start, coordinator-first stop, GPU release and restart passed. The loaded pair
uses about 95.4 GiB GPU memory per Spark, with measured host availability above
16 GiB and zero unit swap. Private JSON generation correctly answered 17 × 19.
a Chinese streaming response completed with token usage and request retirement,
with no worker failures. These are private checks, not public-route acceptance.

The Responses wire mismatch was reproduced against the real backend. The text
Chat adapter regression suite now passes 50 runtime tests, two lifecycle tests
and five external-route tests, including structured messages and output budget
through the API service. The broader local warning-denied phase gate remains
blocked by existing deprecated-method warnings. No warning suppression or
unrelated migration is part of this change.

Public acceptance is pending a usable existing company GLM API key or signed-in
portal session. The operator's attempt to issue a temporary test key returned
`409 EffectiveMasterLeaseRequired`. It created no credential. No lease policy,
customer identity, or existing key was changed. Until public validation passes,
the public alias must not be advertised as online or as an NVFP4 cutover success.

The opt-in live adapter gate then caught a second wire incompatibility: the
MoonBit HTTP client defaults to chunked request bodies, which this LunaFlux
HTTP parser rejects. The Chat adapter now serializes the request once and uses
its exact UTF-8 byte length for both JSON and SSE response modes. A regression
includes non-ASCII text and asserts no request transfer encoding. Error and
cancellation cleanup close the owned upstream client deterministically.

The real two-GPU adapter gate passed JSON, SSE, disconnect and request reuse:
four admissions, three completions, one cancellation, zero worker failures,
zero active requests and all 512 KV pages free afterward. All 51 runtime tests
passed with this live gate enabled. The two observed rejected chunked requests
are retained in the negative evidence. They were not model execution failures.
The superseded v3 controller build was stopped before deployment after this
finding. Its unit/route tests passed, but its executable is not a release candidate.

Revision `626bd29` repeats the live adapter gate successfully after deterministic
error cleanup was finalized. A separate probe inside the existing controller
pod's network namespace also reached the new `glm53-lunaflux` Kubernetes Service
and obtained the correct answer and usage from TP2. This verifies the actual
cluster network policy and Service path, but not customer authorization.

The staged `lunanexa-glm-native-route` ConfigMap names the existing approved
`libertaidai-glm-5.3-flash-nvfp4@modelscope-master` record and the native source
revision, with honest TP2/100 GiB/16 GiB/2048-token allocation metadata. It is
not yet selected by the production controller. The existing public alias still
targets the old EXL3 record and remains offline. The pending controller patch
and alias promotion are saved separately. Neither has been applied.

Additional gates: the contract fixture test passes. The repository isolation
heuristic reports the pre-existing `example.test/moondesk/connect` URI in
`api/shared_trial_offerings_wbtest.mbt`. That unchanged test is not an import.
No exclusions or warning waivers were added. The corrected Linux controller
build is owned by `lunanexa-glm-cutover-build-20261018-v4.service`. Until its
completion marker and authenticated public tests are observed, do not mark
this cutover complete.

## Public validation — 19 October 2026

The corrected controller and NVFP4 alias generation 3 are now selected. An
existing signed-in company credential passed public HTTPS JSON, multi-turn,
Chinese SSE completion and two concurrent answers. No key or lease was created.
The controller's initial non-root launch failed because its new release
directory was mode 0750. Setting that executable directory to 0755 restored
the controller without restarting either GPU rank.

Public disconnect validation found a separate gateway defect: `proxy_request`
reads the complete upstream body before forwarding it, including SSE. The
client receives valid event syntax, but only after generation finishes. The
native cancellation counter therefore does not increase. Do not count this
as live-stream/cancellation acceptance. Fix SSE forwarding at the HTTP boundary,
preserving ordinary response behavior, credentials and deterministic upstream
close. Prove early delivery while the upstream is still blocked, then retest
the real public path and native cancellation/retirement counters.

The incremental-forwarding candidate delivered a public first content token in
1608 ms and propagated cancellation to the native worker. Its public disconnect
test also exposed a process-level error path: the outer gateway handler tried
to send a fresh 503 after streaming headers had already been sent. One gateway
replica exited. The GPU pair stayed healthy. Reproducing the actual wrapper in
the regression test triggered a panic in `Sender::send_response`. Interrupted
stream handling must close the downstream and its owned upstream without
attempting a second response. Acceptance requires repeating disconnect/reuse
with unchanged gateway restart counts. The first candidate is not final proof.

### Completed cutover

Gateway revision `476c2dae384b3707350d879c647436a825a9a2d4` handles an
interrupted SSE response by closing the connection, without re-entering the
generic fresh-response error handler. It was built and deployed to both public
gateway replicas. All 38 affected gateway tests and the warning-denied native
check pass locally and on the manager. The Linux release build passed. The
tests exercise the real outer error handler as well as early delivery,
downstream disconnect, upstream close and unchanged ordinary JSON framing.
Neither final gateway replica restarted during public acceptance.

The existing signed-in company key authorized the actual public path:

- `GET /user/v1/models` lists `glm-5.3.flash`.
- JSON arithmetic returned `323`. Multi-turn conversation returned `42`.
- Chinese SSE returned a complete coherent moon-visibility explanation, a
  `stop` finish, final token usage and `[DONE]` within its requested budget.
- Three lifecycle rounds each completed two concurrent answers (`144`, `81`),
  disconnected after a real streaming token, and completed a subsequent answer
  (`323`). First content arrived in 1425, 1421 and 1387 ms respectively. These
  are smoke-test observations, not a comparative throughput benchmark.
- Across this final gateway campaign, native counters changed from
  23 admissions / 20 completions / 3 cancellations to 38 / 32 / 6: twelve
  completed requests and three actual native cancellations. Afterward there
  were zero active/queued requests, all 512 KV pages free, and zero worker
  failures, restarts or deadlines. The two historical chunked-request
  rejections remained unchanged. Both public gateway replicas stayed Ready
  with restart count zero, including after all three disconnects.

The final resource snapshot is below. GPU process memory is reported by
`nvidia-smi --query-compute-apps`. Generic GPU-total queries on this unified
memory hardware return `N/A` and are not used as evidence. Host `MemAvailable`
is measured separately. Both owned units retain `MemoryMax=100 GiB`, zero unit
swap and zero restarts. Pre-existing host swap is not claimed to be zero.

| Spark | GPU process memory | Host available |
| --- | ---: | ---: |
| `.178` | 97,654 MiB (95.37 GiB) | 18,242,876 KiB (17.40 GiB) |
| `.179` | 97,669 MiB (95.38 GiB) | 19,573,920 KiB (18.67 GiB) |

Selected deployment components:

- LunaFlux native/AOT source: `7106127262375b5dab6b98a23c2d1d07412ce45e`.
- Controller: `626bd29dff082b223fd655cef37bf263aa450ad0`.
- Public gateway: `476c2dae384b3707350d879c647436a825a9a2d4`.
- Alias generation 3: approved
  `libertaidai-glm-5.3-flash-nvfp4@modelscope-master`. The old EXL3 model was
  not renamed or modified.
- Public base: `https://suanli.kechuangfuwu.com:8443/user/v1`.
- Public model: `glm-5.3.flash`. Portal refresh shows running on two Sparks
  with the actual 2K context allocation. Four resident sequences and 64 prefill
  rows remain selected. This is not a claim of unrestricted context or full
  vLLM feature parity. Unsupported tool calls are explicitly rejected.

Deployment and route ConfigMap annotations now say `validated-online`. No
customer key, lease policy or GPU executable changed during these gateway
fixes. No payload hashes or checkpoint-integrity scans were computed. The
temporary local copy of the existing customer key is removed after validation.
the original key remains active and unchanged.

Evidence is preserved without overwrite:

- Desktop `/tmp/lunanexa-glm-public-stream-v6-20261019/`: public response
  bodies, acceptance markers and `FINAL_PUBLIC_ACCEPTANCE.json` with selected
  alias/model metadata, counters, per-replica status and memory snapshots.
- Desktop `/tmp/lunanexa-glm-public-stream-v6-repeat1-20261019/` and
  `...-repeat2-20261019/`: the two additional disconnect/reuse rounds.
- Desktop `/tmp/lunanexa-glm-public-stream-v5-20261019/`: the superseded
  candidate's results. Its gateway failure is not discarded or called a pass.
- Manager `/home/HwHiAiUser/lunaflux-glm-cutover-20261018-v1/`: build logs,
  `GATEWAY_V6_COMPLETE`, prior deployment snapshots and scoped rollout patches.

The earlier full-repository warning/isolation blockers remain recorded above.
this acceptance does not claim a clean aggregate LunaNexa release campaign.
