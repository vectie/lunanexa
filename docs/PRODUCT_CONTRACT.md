# LunaNexa product contract

Registration accepts one email or mainland China phone contact and a password
of at least six characters without required character classes. The identity
provider owns credentials and throttling. Phone registration does not imply SMS
ownership verification. The provider records it as unverified. The existing
signed identity contact slot remains wire compatible for both contact types.
Optional bounded acquisition source, campaign and entry attributes are private
administrator marketing records, never inputs to authorization or role grants.

Both portals bound their gateway session restore and credential submissions,
including the reply body. The operator can submit credentials after the session
restore settles. A timed-out registration offers sign-in because the account
may already exist.

## Operator list reads

`POST /v1/operator/list-page` accepts the `operator_read.PageQuery` envelope:
`list`, `query`, `account_id`, `cursor`. The supported lists are `accounts`,
`workspace-profiles`, `access-grants`, `access-records`, `audit-events` and
`request-receipts`. Replies contain at most 25 existing public read projections,
the filtered total, zero-based page, previous/next cursors and summary counts.
Search is sent in the request body instead of a URL. It is limited to 256 characters,
cursors are opaque positions, not credentials. Every request rechecks the same
operator or audit-reader authority as its snapshot predecessor.

Access records are filtered by the selected account before contract/model
readiness is projected. No selected account returns no access records. Personnel
choices come separately from `POST /v1/operator/access-context`: identity labels,
roles/state and workspace lease references, without identity receipts, grants or
per-company readiness histories. Accounts outside the current page remain
selectable. Existing snapshot endpoints stay compatible.

Audit traversals pin their highest sequence so incoming traffic does not reset
pagination. Other lists detect changed filtered identities with `409 ListChanged`.
the client reloads page one while retaining its search. Responses for an older
search, person or session cannot replace the current page. These POST endpoints
are reads during reconciliation and do not create operator mutation-audit events.
Ordinary request monitoring remains enabled.

The unfiltered first page of `request-receipts` can include aggregate first
success and seven-day reuse counts. A successful sample requires a completed
invocation and a matching usage observation. The grouping uses organization,
subject and model across key rotations. Probes and unclassified history are
excluded. No sample means unknown. A runtime failure reference of the form
`runtime-<16 hex digits>` is searchable by audit readers. A missing diagnostic
does not change the recorded outcome.

This page may also include `release_timings`. Each group carries a model
alias, an opaque revision and the same per-input counts as the overall
window. These timings cover up to 256 recent client attempts per controller.
Missing samples give no rate or latency estimate. Failed attempts count
separately from successful latency samples.

The account console submits its reviewed `AccountView` as `expected_account`
on activate, suspend, revoke and role changes. A stale view returns
`409 AccountChanged` before credential revocation or a state write. Legacy
request bodies remain supported. An operator can read the exact current view
with `GET /v1/accounts/{account_id}/view` after a missing mutation reply. The portal
does not repeat the write while reconciling the selected account.

Account changes that revoke credentials and personal trial API requests
share an ordering before either store is written. Trial quota is charged
only for the same active trial, bound key and eligible account that passed
admission. A request rejected by the trial, key or account authorization
check does not debit either quota.

An access record includes the public `membership` when available. Its active
state is independent of WebIDE readiness. The operator console sends the
reviewed membership as `expected_membership` to
`POST /v1/portal/operator/memberships:revoke`. A mismatch returns
`409 MembershipChanged`. The existing ID-only request remains compatible.
On a missing response the console reads the same record with
`GET /v1/portal/operator/memberships/{membership_id}` and avoids resubmission.

New company API keys and application handoffs bind to the exact developer
membership selected by the controller at issuance. Revoking that membership
blocks new requests and secret disclosure on those credentials, including
after the person accepts a new invitation to the same company. The account
session and credentials issued for other companies remain usable. Existing
credentials without an issuance binding remain usable when the exact person,
tenant and company have an active developer membership and no earlier revoked
membership in that scope. When older records cannot establish issuance
authority after a rejoin, issue a replacement key or handoff. Historical
credential records remain available to authorized operators. Membership
revocation is independent of paid lease cancellation and workspace data.
The customer key form sends the membership ID it is displaying as
`expected_membership_id`. The controller rejects a changed membership before
issuing a key. The portal reloads the same company and drops pending replies
from the previous membership. Existing clients may omit the precondition.

`POST /v1/operator/node-ownership` projects the existing service ledger without
runtime probes. Fixed company claims remain visible when a service is stopped.
The UI shows actual ownership separately from the node's registered pool label.
this display never allocates a node or grants access.

The operator alert list includes `assigned_to_me` for the authenticated
operator. `POST /v1/notifications/operator/{id}:assign-self` takes the alert's
`expected_generation`. The server selects the assignee and audit actor from
the authenticated operator. Explicit assignments and clearing an assignee use
the existing `:assign` action.

## Unified model services

GLM, Qwen and other model families use the same deployment resource authority.
Model family affects catalog grouping and approved runtime profile data. It does
not select an authorization, ownership or conflict-checking path.

`GET /v1/model-services` lists operator service instances. The tenant-scoped
`GET /v1/portal/self/model-services` lists company-shared runtime instances with only customer
metadata: service ID, model alias, runtime state, readiness, context limit and
available actions. Operators start and stop platform bindings. An active
administrator of the owning organization starts and stops fixed company
bindings through the customer route. Management shows their state and allocation.
Signed assignment deployments retain their operation/retry/stop API and pass
through the same resource admission before publication.
Personal delivery replicas retain their existing project and lease visibility.
they are not exposed through the company-shared runtime list.

For a fixed company allocation, the owning organization's administrator can stage an approved text model
as a candidate on the company's allocated machine or CX7 pair, test generation, and then switch
the company MaaS route to that candidate. The candidate is separate from the
serving revision until an explicit switch. The inference proof applies to the
exact candidate instance. Stopping a candidate or replacing a serving revision
does not release the company's node allocation. Company-visible models and
credential issuance use the serving revision under the selected organization.

The owning administrator reads
`GET /v1/portal/self/model-services/{service_id}/rollout` for the selected
company. The projection includes machine choices, occupancy, approved template
references, the active alias and the current candidate state. It omits runtime
origins, credentials and deployment internals. The operator view supports
inspection. Only the company administrator can submit `rollout:prepare`,
`rollout:verify`, `rollout:promote` and `rollout:discard` under the portal path.
Preparation takes the selected `node_id` and a versioned template. A paired
recipe also requires the `peer_node_id` shown in that placement. Both nodes
must belong to the service and meet the recipe. The controller checks the
link declarations, measurements, claims and reservation conflicts again
under the resource lock. It commits both ranked assignments together.
The other three actions carry the displayed `candidate_ref`. Promotion
requires both ranks to be running and the verified serving instance to match.
Restoring the original service waits for both stop receipts.

Before preparation and again for a verified candidate, the company
administrator can see `impact` for the proposed model. It counts distinct
members per project who successfully used the current model on the company's
machines in the previous seven days. A successful audit event and matching
metered client usage are both required. Each member in a project counts once
as covered, missing an eligible key, or unknown. Missing evidence does not
imply zero affected members. The operator inspection has no such breakdown.
An alias change still requires a client update even when a key covers both
models. This preview grants no access and never changes a key.

After promotion or restore, `recovery` compares the preceding seven days
with up to 24 hours after cutover. It counts project members with a confirmed
success, only unsuccessful attempts, no recorded attempt or incomplete
evidence. A matching company usage receipt and a successful request on the
target release establish a return. Probes, other releases and shared-pool
requests cannot establish it. No cohort evidence means no count.

Each approved template can include per-machine fit, fresh artifact preparation
evidence and the most recent successful deployment duration for that template
version and machine. An occupied company machine can only show a best-case fit
after interruption. This read never stops a service or allocates a machine.
Preparation rechecks the live placement, ownership and capacity. A missing
candidate can be represented by JSON null. The portal enables preparation only
for an available placement. A candidate must return the expected numeric answer,
a normal stop and the expected artifact before it can be promoted.

The signed-in member's `GET /v1/portal/self/api-keys` can include an optional
`recent_calls` map by explicitly authorized model. Each entry contains only the
opaque `revision` and `completed_unix_ms` of a successful client request with
a matching usage receipt for that member, key, organization and project. This
hint considers the last 256 audit events and excludes portal probes. The UI
shows it only for the current release. Absence is inconclusive. Reading the
list does not send inference traffic or identify a particular application.
An inference key can also carry a current `standard_rate` with a formatted
`price` per accelerator second and `valid_until_unix_ms`. This is the standard
metered rate. It is not an estimate of total cost or a change to prepaid,
trial or third-party offer terms.

An explicit `POST /v1/portal/self/api-keys/{key_id}:test` selects one
authorized company or shared alias in `model`. The public HTTPS check lists
models only when permitted, then checks an ordinary completion and a completed
stream. It returns completed stages and stops on the first failure. Both
inference calls follow normal charging and quota rules. The optional
`lunanexa_probe` flag classifies portal self-tests in adoption metrics only.
Hosted offers use their own project and price selection and receive no
automatic calls.

Authorized chat requests rejected during workspace, service selection or
admission checks can carry a `runtime-…` reference in both the error message
and `error.case_ref`. Operators can search that reference on the request
page. Input ceilings use UTF-8 bytes of the canonical payload. Output ceilings
use requested tokens. A known context window also needs space for input.
Only the runtime can count tokens for a specific formatted conversation.

The switched service offers the same test in place once its route is ready.
If the ordinary call succeeded but the stream failed, the portal can send
`POST /v1/portal/self/api-keys/{key_id}:test-stream` for one streaming call.
It reuses the same authorization checks. A stream-only receipt certifies only
that stage. Receipts include elapsed time and an optional opaque runtime
reference. The portal displays the latest result only for its matching key,
model, organization and connection revision. A new test requires a click.

When dispatch identifies the release, a completion or terminal stream chunk
includes its opaque `system_fingerprint`. The test returns separate
`completion_revision` and `stream_revision` values. An empty value means
unconfirmed. Both must match the selected release for full verification.
A cached reply cannot establish a fresh release match. Stream retry can
retain only a matching ordinary result. Discovery alone proves visibility.

The connection profile separates the request byte ceiling from the token
window. Shared windows reserve up to 16,384 output tokens. A private profile
with `independent_input_tokens` preserves its separate input limit and
recommends up to 32,768 output tokens. Requests with absent or null limits
on this route use the smaller of 32,768 and the authorized serving ceiling.
The grant, global policy and active release can each lower that ceiling.
An explicit budget above it is rejected before queueing. Discovery returns
`default_output_tokens` alongside `max_output_tokens`. Image input and tool calling are independent capabilities
of a ready, tested combination of artifact digest, runtime image digest,
template ID and version. The connection card and both signed-in QR paths use
the same limits. The optional `openai.connection.v1` fields
`max_input_tokens`, `max_input_bytes`, `image_input` and `tool_calling`
do not change the existing base address, key or model fields.

Dedicated access opened from an order carries `expected_order_id` on the
existing self-service key request. A missing, expired or incompatible order
cannot silently use a different entitlement. The active order must belong
to the subject and organization and match the project, model and ready
deployment. Issuance is capped by the remaining rental term.

Opening a paid, active bare GPU order focuses its exact lease. If the current
machine inventory lacks it, the user can refresh or explicitly show all
machines. No other machine substitutes for the requested lease. Credential
availability, redemption and customer-confirmed access are separate events.
After redemption the recipient can submit
`POST /v1/machine-access/self/{lease}/credential:confirm` with
`expected_generation`. The first `confirmed_unix_ms` persists across
repeated confirmation and restart. Confirmation records the customer's
report. It cannot extend access, override revocation or prove an SSH login.

Only the authenticated operator offer inventory can return `posted_charges`.
Each row groups original charges, calls and matched usage by offer version,
organization, project, currency and decimal scale. With a `statement`, rows
also split by calendar month in Beijing time, from local midnight on the
first day up to but excluding the next month's first midnight. Calls count
in their admission month. A later posting increments `later_postings`.
Linked corrections enter `adjustments` in their own posting month.
`net` includes those corrections. The original `amount` excludes them.
Manual supplier comparison requires the same month and scope. It is a
local calculation only. It records no supplier payment or realized profit.

The enterprise portal offers **Restore** when a serving revision replaced an
adopted binding with a configured text route. `POST /{service_id}/rollout:restore`
requires `expected_model` and the opaque `expected_revision` from the current
administrator's `restore_revision`. A stale or missing revision yields a
conflict, even if a different assignment uses the same model ID. A repeated
request for the retiring revision observes the same durable intent. The controller
withdraws the replacement and waits for a fresh stop receipt before starting
the original binding through resource admission. The original node group,
model alias, weights and allowed models on existing keys remain intact.

For a single-machine platform deployment, an operator can set
`target_node_id`. The planner evaluates only that machine and checks all of its
existing approvals, capacities and claims. A ready text deployment pinned to a
configured shared trial machine is exposed through that node's existing
organization-scoped trial offering and its signed runtime endpoint. Existing
trial authorization continues to apply to the exact model on each key.

The action response and both lists may include a `transition` with kind
`Starting` or `Stopping` and an absolute Unix millisecond deadline. The
controller reports it after the runtime adapter accepts the action. Readiness
and confirmed termination still come from runtime observation. For 10 minutes
the portals follow that observation automatically and repeated requests for the
same transition reuse the accepted generation. If confirmation is still
missing at the deadline, the portal offers a status refresh.

Before dispatch, both action routes use the same five-second adapter status
probe as reconciliation. The probe and adapter command share a 150-second
control deadline. A timeout returns retryable `ServiceConflict` with the
runtime state unconfirmed. The service retains its resource claim until
reconciliation obtains confirmed stop evidence.

Runtime execution adapters describe Kubernetes deployments, host-configured
process groups or signed node assignments. A service has one durable owner and
binding. Adoption only records existing identity. It never recreates a container,
scales a deployment or starts a process. Pending and unknown outcomes retain
claims. Confirmed stop releases runtime occupancy while preserving company
ownership, model files, personal files, API aliases and credentials. Older
control URLs delegate to this authority while cached clients transition.

See [the deployment migration and acceptance plan](UNIFIED_MODEL_SERVICES.md).

## Operator access onboarding

An operator can select an active, registered enterprise account and an approved
organization, review the Developer access scope and duration, and submit one
approval. `GET /v1/onboarding/access-packages/options` is operator-only and lists
approved organizations with an unambiguous tenant mapping. The existing package
POST also accepts `account_id`, `organization_id`, `lifetime_days` and an optional
`lifetime_minutes` (60 with zero days). Identity, email and tenant come from
authoritative records. Client overrides are ignored. Raw provider subjects and
identity digests are never returned. The existing manual verified-identity form
remains available for new personnel.

The approval reuses the durable onboarding journal and existing contract, model,
workspace and role checks. When all enablement gates pass it enables access in the
same operation. Otherwise it returns the prepared state and remaining action.
Retries reuse the prior authorization and expiry. Rebinding an existing operation
to another organization or extending its duration requires explicit recovery,
not another identical approval. Inactive accounts and unapproved organizations
cannot use this registered-account path. Machine lease approval still requires
an explicit operator decision and current request generation. The UI selects an
enrolled machine instead of requiring a typed node ID.

To continue a prepared WebIDE approval, the operator portal sends
`{"organization_id":"…"}` to
`POST /v1/onboarding/access-packages/{account_id}:enable`. The controller checks
the selected account, subject, organization, tenant and prepared lease together.
An empty request from an older client continues the account's existing approval
journal. A request for a different company cannot enable that journal's lease.

## Exclusive delivery revision (2026-09-23)

[`EXCLUSIVE_NODE_DELIVERY.md`](EXCLUSIVE_NODE_DELIVERY.md) supersedes the legacy
single-node order, immediate cache eviction and management-only workspace
placement rules below for the new exclusive delivery path. Existing bare-metal
directives and shared management-host workspaces remain compatibility paths.
they are not evidence that the new path is deployed.

An authorized delivery binds tenant, organization, authorization/order, lease
and an atomically reserved set of whole nodes. Other tenants and shared platform
inference cannot occupy that set. The same tenant may run approved application
and model containers within its allocation and capacity budget. Necessary node
agents and monitoring remain platform-owned. IaaS grants container access, not
host root. PaaS grants an application workspace. MaaS grants an API. Legacy
bare-metal access is a separately selected delivery, not silently replaced.

Customer containers belong to an exclusive customer execution domain, not the
shared managed-inference domain. Product-specific application behavior stays in
opaque runtime images and published client contracts. LunaNexa does not acquire
MoonSuite source dependencies, agent logic or application credentials. User
volumes are separate from immutable approved public model caches. API-only
model licenses never authorize mounting weights into customer containers.

Private-cloud administrator grants, public trial grants and commercial orders
remain distinct admission authorities. None is synthesized from registration
or a delivery request. Stopping an instance retains user data according to its
published policy and does not automatically evict public weights. Node release
follows confirmed workload termination and cleanup, beyond lease expiry alone.

In the private-cloud profile, active company administrators with Developer
workspace authority may select the company's current node reservations using
their own capability leases. The original reservation's sponsoring grant and
lease must also remain current. Admission, reconciliation and credential
issuance apply the same company and tenant checks. Personal workspace files,
connections and non-model delivery management remain bound to their owner.

### Private model connection and saved API keys

Signed-in key owners can retrieve their actual API secret repeatedly until
expiry or revocation. The customer portal masks keys by default, with explicit
eye and copy controls. `POST /v1/portal/self/api-keys/{key_id}:secret` checks
the authenticated subject and selected tenant, then verifies the recreated
secret against its durable digest. A failed match never returns another key.
Responses are not cached. Lists, audit records and snapshots contain no raw
secret. Closing, navigating or changing organization clears revealed values.

Self-service key creation accepts an optional `lifetime_days` of 1, 7, 30, 90,
or 365. The controller computes expiry from its own clock and caps trial or
paid-order credentials at the current entitlement expiry. Older clients may
continue sending only `expires_unix_ms`. Company grants, membership, project
ownership and model scope remain independent authorization checks. Expired or
foreign trial records must not shorten a company key's requested lifetime.
An organization key can cover both company-reserved and organization-authorized
shared text models through `/user/v1`. Each selected alias must be covered by a
current grant for an unlimited key. Inference still routes and accounts for
each model under its own grant. The key expiry is independent of runtime leases.

A private chat deployment can name subjects in its tenant and organization.
An authorized workspace member sees the model in **My models** with its current
readiness and context window. This does not give the member deployment controls.
New keys must name the chat alias explicitly. A previous single-key grant
continues to use its original entitlement only for that exact key. Other keys
for the original entitlement do not inherit the chat model. Discovery and
inference both recheck the grant, membership and current credential.

The deployed model's context window is the total budget for input and generated
tokens. Workspace leases separately bound the serialized UTF-8 input and the
requested output, including when a company key calls a shared model.
An operator can change the input budget on an existing non-trial text lease
with `POST /v1/workspace/leases/{lease_id}:text-input-budget`, supplying
`expected_input_bytes` and `max_input_bytes` as integers. The global request
policy still applies. The operation preserves the lease identity, expiry, rate
limits, concurrency, output budget and other capabilities. Personal and event
trial limits follow their existing trial policies.
The signed-in company key test checks the current membership and one selected
model at the configured HTTPS company API. Discovery depends on list scope.
An explicit retry can check only the failed stream. The browser receives the
receipt while the controller sends the credential to the configured API.
The issue response includes `trial_id` when the new key is bound to a personal
trial, so the browser can update that trial's saved key immediately.
An active paid dedicated order authorizes its bound key for the purchaser,
organization, project and model while the deployment is ready. It keeps its own
expiry and quota, including through trial-key reconciliation at startup. A
duplicate key ID is rejected before reserving an order binding.

The signed-in MaaS connection QR carries a private `openai.connection.v1`
descriptor with the API base URL, chat-completions format, model, actual API
secret and recommended output budget. The chooser lists active, model-compatible
inference keys for the current organization. The key bound to a personal trial
uses `/trial/v1` and its trial budget. Company keys use the company MaaS entrance,
including when both routes offer the same model alias. Receiving clients review
the settings before importing. The QR stays on the signed-in page and grants no
additional authorization.

### Guest Wi-Fi QR trial

An optional venue profile exposes a QR URL into the enterprise browser portal.
The code carries a public URL only. A visitor connects to the approved guest
Wi-Fi, signs in with a verified account, and explicitly redeems a one-hour
shared-inference trial. The trusted browser gateway checks the ingress-observed
client IP against configured guest-network egress CIDRs and signs a short-lived,
session-bound assertion. The controller accepts redemption only with that
assertion. The existing durable trial store enforces one trial per account,
expiry, allowed models and request quota. Retries do not extend it. No node
lease, model weight, or machine credential is granted. This profile disables
automatic trial creation at registration. QR possession, query parameters,
browser headers and a claimed SSID are never admission evidence.

## 1. Purpose

### Event trial mode

Operators can save and open a separately bounded event registration policy in
Users & access. An event fixes its end time, participant/request caps, approved
text model and one to four selected nodes. It never grants machine or operator authority.
Opening requires observed ready replicas, strict routing and workspace
enforcement. Existing company and Wi-Fi entitlements are not converted. See
`docs/EVENT_TRIAL.md` for the registration, expiry and routing contract.

The event UI names input budgets in canonical UTF-8 JSON **bytes**, not model
tokens. `max_input_bytes` defaults to 8192 for existing events. Operators can
set it up to 65536. Input and output ceiling updates also reconcile existing
active trials without changing their expiry, usage or concurrency. Budget
refusals use HTTP 400, not an authentication/permission status. The closed model benchmark selects 32768
for its long-prefix fixtures. This does not alter the model context window or
introduce a concurrency cap.

On the adopted four-model pool, `runtime_prefix_cache: true` (or
`x-lunanexa-prefix-cache: tenant`) explicitly permits transient, tenant-isolated
GPU compute-prefix reuse. Unmarked requests receive request-specific cache
salts. This is separate from response caching, raw prompt retention and
training reuse, which remain disabled. The UI's optional cache-affinity router
stores bounded tenant/model/prefix digests and falls back to least-load routing.
predicted affinity is not proof of an actual runtime cache hit.

The managed pool's configured authority remains the original four adopted
services. `/mana/` can persist a participating subset and display names. Scope
application removes excluded nodes from request routing before stopping only
their adopted model Deployments. Active streams must finish before a stop.
Weights, node agents and unrelated workloads are not deleted or stopped.
Preparation, tuning, model switching, rollback and UI benchmarks operate only
on participating nodes. Benchmark exports record the exact node IDs, and a
different or unknown node set is not a same-capacity performance comparison.

The fixed-quality UI profile uses 64 synthetic cases repeated three times at
32-user concurrency. Prompt bytes, output budget, temperature zero and top-p
one stay identical across ordinary/MTP arms. Fixed input is not a promise of
deterministic output. A SHA-256 covers the requests and expected answers, and
exports record quality-request node coverage. This profile requires explicit
prefix-cache off, retains basic KV caching, and compares each case's failure
frequency instead of treating an unchanged total score as equivalence. It
does not automatically promote a decoding mode or claim full business quality.

Human-facing operator and customer timestamps and alert calendar grouping use
Asia/Shanghai (UTC+8). Unix timestamps in storage and API contracts remain
absolute instants. Changing the display zone must never shift an expiry instant
or a metering event. Date-only contract admission retains its existing UTC
calendar-day rule for legacy templates. The undertaking-letter path uses
Asia/Shanghai calendar-day boundaries in both the controller and browser.
Billing-period timezone remains an explicit commercial setting instead of a
browser-local default.

LunaNexa turns an explicitly inventoried accelerator fleet into a governed
model provider. The first named acceptance profile contains the owner's four
DGX Spark nodes, but that inventory is test input instead of product topology.
The architecture must continue to work when node count, placement,
accelerators, serving runtimes and tenants change.

LunaNexa is an infrastructure product, not a MoonSuite pack and not an agent
runtime. MoonSuite is an initial consumer, not part of LunaNexa's execution
environment.

## 2. Placement in the system

MoonSuite applications ask MoonGate for a model capability. MoonGate applies
product authority, client compatibility, provider selection and commercial
policy. If LunaNexa is selected, MoonGate sends a provider-neutral request to
LunaNexa. LunaNexa admits and schedules that request without knowing which
MoonSuite product originated it.

LunaNexa owns the northbound contract. A MoonGate adapter may depend on the
published LunaNexa contract package. LunaNexa has no reverse dependency on
MoonGate.

## 3. One product, multiple components

The initial distribution may produce several binaries or services:

| Component | Responsibility | Runs in the compute role? |
|---|---|---:|
| API | Authentication, validation, admission and streaming | No |
| Controller | Desired state, reconciliation, rollout and recovery | No |
| Scheduler | Placement, queues, capacity and failover | No |
| Registry | Models, artifacts, runtimes, licenses and evaluations | No |
| Model-source adapter | Reviewed catalog discovery and durable artifact import | No |
| Metering | Usage, quotas, timing and infrastructure audit | No |
| Commercial control | Organizations, cost centers, rating, ledger, budgets, commitments and agreements | No |
| Technical policy | Prewarm, probes, cache reconciliation, backpressure and transfer grants | No |
| Qualified-service ports | Normalized identity, signature, payment and invoice evidence | No |
| Management console | Rabbita cluster operations, access and lease administration | No |
| Deployment manager | Catalog, preflight, durable model-service operations and service readiness | No |
| Enterprise portal | Rabbita onboarding, agreements, lease requests, cost/model views | No |
| Developer workbench | Rabbita user workspace and provider-neutral model tooling inside the enterprise site | No |
| Hosted WebIDE gateway | Single-use launch, live lease checks and isolated customer ComfyUI HTTP/WebSocket access | No |
| Exclusive lease manager | Node reservation, access lifecycle, expiry and sanitization authority | No |
| Node agent | Inventory, assignment-scoped model materialization, runtime supervision and heartbeats | Yes |
| Runtime adapter | Starts and observes an approved serving runtime | Yes |

These components share one product contract, release train, operator console
and version. Do not brand them as separate products.

The model-source adapter never approves a model. It supplies bounded catalog
metadata and verified import evidence to the controller, which remains the
license, evaluation, signature and publication authority.

The browser sites have different authorities. The management console is
for cluster operators and administrators. The enterprise site is for customer
administrators, legal signers, lease requesters, billing viewers and developers.
it includes the WebIDE. Both sites read one authoritative management API.
The sites run in the management role. A constrained profile may explicitly
co-locate that role with compute, but co-location never makes management
services compute capacity. Enterprise users cannot select or activate a
hardware node.

Enterprise lease history follows the selected tenant and organization.
An organization administrator can read that organization's requests. Other
members can read only their own requests there. Revocation removes current
customer access and retains historical requests for authorized audit and
organization review across controller restarts.
When the portal's selected-company authority read rejects the membership, it
clears that company's data and operations before listing the remaining companies.
The customer can explicitly choose a company or retry the list read.

Hosted ComfyUI is a customer WebIDE, not a managed-node runtime or a second
LunaNexa creative editor. Each tenant/subject/organization/project tuple receives
its own process and persistent storage. A lease-aware gateway is the only
browser ingress. The bare ComfyUI port is private. Model credentials stay in
server-side services and model traffic uses the deployment-owned provider
gateway. Installing custom nodes is an operator-reviewed image change. A browser
profile has one active WebIDE identity. Switching or logging out closes its old
gateway session. Sessions are ephemeral and fail closed after a gateway restart.
workflows and uploaded/generated files remain in the workspace volume.

The four application cards launch published, authenticated personal workspaces.
Hosted ComfyUI uses `/comfyui/connect`. Its CPU workspace and saved workflows
do not require stopping a company model or reserving a GPU pair. Legacy direct
GPU ComfyUI pages remain delivery-bound. A card is ready only with current
workspace authority and a serving model. Unavailable profiles must not be made
clickable by inventing a configuration or bypassing their gateway.

ComfyUI's shared media profile has its own model policy and uses the trial
inference pool, independently of a company's reserved text service. Its editor
and files remain in the personal CPU workspace. Separately operated media
providers are explicitly registered with an approved artifact, tenant, node,
generation and server-side credential reference. A healthy endpoint advertising
the exact provider model is required before a new launch or job is admitted.
This registration never fabricates a managed deployment or a GPU reservation.
Retired provider generations may remain configured for durable job cleanup.
they do not accept new jobs. Paid dedicated requests cannot fall back to this
shared pool. Each user needs an active `VideoGenerate` workspace capability.
text permissions and existing company allocations remain independent.

Reference-image support is explicit in the approved media profile. Only bounded
embedded PNG and uncompressed PCM WAV references are accepted. Host paths,
external URLs, arbitrary overrides and unqualified reference inputs stay
rejected. Canonical request bytes, including embedded references, count against
the workspace input budget and the global HTTP request limit. Provider tokens,
private model names and upstream job identifiers never reach the browser.

Hosted MoonRobo is a third customer WebIDE profile. It runs MoonRobo's native
Rabbita cockpit and HTTP host in a pinned, CPU-only personal application image
on the workspace-host role. LunaNexa owns the lease-bound launch gateway,
isolation, storage and health probe, while MoonRobo owns its robot contract and
safety decisions. The shared hosted profile has no physical bridge, SDK or
robot device access. It must not be placed into managed inference node
assignments. A physical robot runtime needs separate qualification and
authority outside this hosted WebIDE profile.

Authorization outages fail closed for HTTP, WebSocket and model access, but
are not revocation evidence. A transient transport failure, rate limit or
unexpected controller response must not invalidate a still-unexpired browser
session or scale down its workspace. Subsequent requests recheck live authority.
no cached allow decision bypasses an outage. Explicit denial and local expiry
still invalidate access and stop the workspace while retaining its volume.

Video jobs persist their immutable deployment generation and node attribution
before submission. These placement facts support authorization and settlement
after controller recovery. They are not cached endpoint addresses. Provider
access still requires current evidence for the original runtime incarnation.
Readiness loss alone must not cancel a job or release its quota. Explicit
revocation or a durable local deadline records cancellation, and executing
capacity remains occupied until upstream cancellation is confirmed. An unknown
submission is never automatically resubmitted. Legacy jobs without placement
facts are backfilled only from a currently verified matching binding. Missing
evidence remains unavailable, never guessed.

Human identity has two supported deployment shapes. A public platform identity
provider may allow any eligible person to create an account, while an enterprise
deployment may federate a customer's existing identity provider. Both terminate
at the same signed OIDC assertion boundary. LunaNexa does not store passwords.
The standard public profile is LunaNexa-operated Keycloak 26.7.3 with verified
email, recovery, TOTP and exact PKCE clients. Keycloak owns credentials and OIDC
sessions. It grants no LunaNexa role, organization, contract or machine access.
An account is not a customer organization and grants no machine authority by
itself. After sign-in, a person may create an `Individual` or `Company` legal
customer record, or join an existing organization with a one-time invitation.
Organization verification, membership roles, agreements, budgets, projects and
orders remain LunaNexa authorities. Multi-organization requests must carry an
explicit selected organization and fail closed when selection is ambiguous.
If a configured provider's initial verification request could not be queued,
the selected company's administrator or legal signer can retry that request.
The retry uses the existing company and verification identity. Refresh only
reads status and never advances verification.
If no external organization-verification provider is configured, a pending
company appears in the operator's Users & Access review queue. A platform
operator can approve its submitted legal profile in the UI. This activates
the company but does not approve any machine, payment or model. The creator
has `OrganizationAdministrator` authority and can issue one-time,
email-bound Developer invitations in the enterprise UI. Pending invitations
are unique per tenant, company, and recipient email, so the same person can
receive invitations from multiple companies. A second pending invitation in the
same company returns HTTP 409 with code `MemberInvitationAlreadyPending`.
An unavailable invitation returns HTTP 403 `InvitationRejected`. HTTP 401
indicates invalid account or session authority. An existing member can retry
the same invitation after an incomplete reply. A matching replay returns
the original membership without creating a second one.
Each member's WebIDE
and saved application work is personal. Machine leases and model endpoints
belong to the selected company and may be shared under its authorization.

Both portals keep primary actions, required customer choices, current status,
validation errors, prices and consequential confirmations visible. Optional
technical settings, raw identifiers, manual registration and raw API operations
use collapsed Advanced disclosures. Collapsing a disclosure preserves draft
values. Repeated implementation and policy explanations do not belong in the
default task view. Concise help remains where it prevents an input error or
explains an unavailable next step.

The management node page starts with an always-visible topology, followed by
compute inventory and then storage monitoring. Display capacities in scaled
binary units, large file-entry counts in compact locale-aware units, and
heartbeat ages in seconds, minutes, hours or days. A stale node's device inventory is
historical evidence, not a current health assertion.
The operator topology, machine picker and observed assignment state use the
controller's heartbeat timing and clock. A stale snapshot keeps prior inventory
visible with current status and capacity unverified.

The enterprise portal accepts only tenant-scoped commercial intent. It never
accepts a node ID, GPU ID, host address or raw access secret. It offers shared
MaaS, a prepaid dedicated model endpoint, and a prepaid bare accelerator
machine. For the two machine-backed paths the customer selects an active SKU and
duration, receives an immutable signed quote, accepts the current readable
machine terms, and completes an external checkout. Capacity is assigned only
after an authenticated exact-amount payment callback. `DedicatedEndpoint`
creates a managed deployment and never an exclusive lease. `BareMachine`
creates an exclusive-node lease. The purchaser can retrieve the SSH handoff
when the order is active and its target is that exact lease in the selected
company and tenant. The existing credential generation, expiry, and issuer
checks apply. Cancellation, provisioning failure and
capacity timeout enter durable compensation. Prepaid usage remains evidence and
is not rated into a second payable ledger. A dedicated API key is durably bound
to the exact active order and deployment. Inference cannot fall back to shared
capacity when that order ends or its routing cannot be enforced. See
`docs/SELF_SERVICE_MACHINE_ORDERING.md`.

The enterprise portal checks the selected order in the purchaser's company
after an unconfirmed cancellation or termination. It hides the payment link
and repeat action while checking. An unchanged read permits a user-initiated
retry with the same operation, expected generation and idempotency key.

Keys scoped exclusively to an explicitly registered company-owned private model
have no request-count cap when the caller has current private-cloud access.
`maximum_requests: 0` denotes unlimited requests. Usage remains counted.
The server verifies the tenant and every model alias before applying this policy.
Shared and trial keys retain finite quotas. Key expiry, revocation, membership,
model scope and infrastructure admission continue to apply. The customer key
form and key card omit request-credit controls for these private-model keys.

### Hosted API distribution

The first hosted product type is an OpenAI-compatible text API operated by an
external provider. It uses a LunaNexa model alias and the normal company MaaS
gateway. It has its own publisher, lifecycle, commercial offer and project
grant. It does not reserve a machine or expose a deployment action.

Operators register the public offer and grant company projects access. The
controller binds the offer to a deployment-approved HTTPS upstream route and
a mounted credential reference. Customers discover their permitted offers,
see the current price and limits, and call the LunaNexa API with a scoped key.
Downstream callers never receive upstream endpoints, bearer secrets, internal
provider headers or labels that identify another customer's request.

The management portal includes the displayed offer as `expected_offer` when
publishing or pausing it. The controller compares its identity, terms and
limits before saving the requested state. If those terms changed, the portal
reloads the catalog so the operator can review the new offer. Legacy operator
clients can still use the version and state preconditions.

When the controller loads a draft, it restores a saved publication only while
the approved terms still match and an upstream binding is present. A draft
with revised terms can be published after the operator reviews it. A saved
pause for the same offer version continues to apply after a terms change.

The customer key form shows the price per successful request and the billing
project. Its key creation request includes the displayed offer as
`expected_hosted_offer`. The controller requires that exact published offer
and current project access at key admission. A change returns
`409 HostedApiOfferChanged` so the customer can review the updated offer.
Existing API callers may omit the expectation. The expectation applies to key
creation. Each inference is rated at the eligible offer price at admission.

The initial commercial path charges a fixed published amount per successful
completion to the authorized company's billing project. Output limits and
concurrent admission are enforced before forwarding. Retries of an already
completed request replay its existing receipt without charging twice.
Usage is recorded as a hosted API request, separate from accelerator usage.
Successful receipts awaiting ledger persistence continue to reserve their
project budget and keep the affected bill period open. The controller can
recover those reservations after restart and post each charge at its original
price without a new upstream call.
Collections use the existing finalized-account payment process. Customer
checkout and invoice issuance require the approved provider integrations.

### Topology contract

Management placement, compute enrollment, operator-network ingress, database
placement and model storage are independent deployment inputs. LunaNexa does
not infer any of them from accelerator presence, a network interface, a
hostname or another selected role.

- A management and compute role may use separate machines or be explicitly
  co-located after the operator accepts the resource and failure-domain risk.
- A bastion, access node, VPN or `ProxyJump` may solve operator reachability,
  but is not a LunaNexa role and is never required by the node protocol.
- Node count, accelerator vendor, Kubernetes distribution, public ingress and
  external-Internet availability belong to a named deployment profile, not the
  product contract.
- Every mutating workflow acts only on the roles and hosts explicitly selected
  in that request. Detection and convenience defaults never enroll a node.

Commercial control is infrastructure governance, not application billing
logic. It accepts opaque organization, project, actor and provider references.
raw prompts, identity documents, payment credentials and provider secrets are
not commercial state. Qualified-service implementations remain external
providers behind normalized ports. A test double may exercise the port only
when it identifies itself as non-production.

VS Code extensions and integrations with external developer tools are clients
of the published LunaNexa contract. In managed-service mode they receive
scoped, expiring provider access and do not place repository checkouts, editor
agents, arbitrary shells, application credentials or product-specific control
paths on GPU nodes. Exclusive-node mode is a separate infrastructure contract:
one subject receives time-bounded access to one named node after managed
placement has been disabled.

## 4. Northbound contract

The canonical v1 request is a typed, versioned workload envelope. It should
carry only infrastructure-relevant information:

- contract version, idempotency key and opaque workload identifier.
- opaque tenant reference and credential scope.
- capability such as `text.generate`, `embedding.create`, `image.generate`,
  `video.generate`, `audio.generate`, `model.evaluate` or `model.train`.
- model alias or policy selector, never a source repository path.
- payload plus its data classification and retention policy.
- deadline, priority, latency class and resource ceiling.
- streaming preference and normalized output requirements.
- trace correlation token that reveals no application identity.

Responses contain a stable status, normalized output, usage, model artifact
digest, runtime version, timing, retryability and an auditable receipt. Public
error bodies must not contain node addresses, filesystem paths, container IDs,
provider credentials, stack traces or internal topology.

OpenAI-, Anthropic- or other compatibility endpoints are adapters. They do not
replace the canonical LunaNexa contract.

OpenAI Chat Completions accepts a nonempty `messages` array with up to 4,096
entries for regular and streaming requests. Request-byte budgets and the
model's context window also apply. The API preserves the full message order.
Use `max_completion_tokens` or `max_tokens` for the output budget. A null
value is omitted. If both are present they must agree. The normalized limit
is checked before a request is admitted.

For an explicitly entitled private deployment, the model list can also
advertise `input_modalities`, `output_modalities`, `max_input_tokens` and
`max_output_tokens`. These are deployment settings, scoped to the same
credential and model as the grant. The list does not require a free
inference slot. Use streaming for long prefills. The private relay forwards
SSE comments and applies a 240-second idle timeout to individual I/O operations.

For managed runtimes that support image input, user messages can include
OpenAI `image_url` parts with inline base64 PNG, JPEG, or WebP data. The
serialized image counts toward the workspace input-byte budget. The
deployed runtime controls the image count and resolution it accepts.
See the [DeepSeek 1214 two-image request](DEEPSEEK_1214_API.md) for the
inline data format and streaming example.

The OpenAI chat stream adapter replays ordered deltas and the original terminal
outcome for an identical `Idempotency-Key` within its in-memory reply cache.
It emits usage once per successful stream. After a receipt is recorded, retries
use that receipt. A concurrent attempt while the original request is in progress
returns retryable HTTP 409 `WorkloadAlreadyActive`. The API still authenticates and
checks request quota on each attempt. Requests without that header are
independent, including simultaneous identical requests. Replay buffering uses
the existing response-cache entry limit, plus 16,384 chunks and 2,097,152
serialized UTF-16
code units per stream, and 8,388,608 units across retained stream payloads.
Larger streams continue normally while only their receipts are retained.
After cache eviction, process restart or a stream exceeding this buffer, a
successful stream with only a receipt returns HTTP 409
`IdempotentStreamOutputUnavailable`. A non-streaming OpenAI replay with only
the receipt returns HTTP 409 `IdempotentOutputUnavailable`. Failed streams retain
their recorded error and retryability.

## 5. Southbound contract

The node agent accepts only signed desired-state assignments from an
authenticated LunaNexa controller. An assignment identifies:

- deployment and model artifact digests.
- approved runtime image and immutable runtime configuration.
- resource limits, device placement and network policy.
- health, readiness and termination rules.
- data, cache and retention policy.
- rollout generation and lease expiry.

For every accepted assignment, only the named node downloads the referenced
model blob and detached signature from deployment-owned S3-compatible storage.
The node verifies the exact size, SHA-256 digest and signature before atomically
publishing the blob in its content-addressed local cache. The runtime receives
a read-only local bind mount. It never receives the artifact-store credential
or downloads the model itself. Nodes without an assignment do not materialize
the artifact. Removing the last local assignment for a digest removes that
node's cached copy.

Nodes report typed inventory, heartbeat, deployment state, capacity, runtime
health and bounded telemetry. They never receive MoonSuite workflows, domain
records or product credentials.

An exclusive-node directive is distinct from a model-service assignment. It
names one node, one opaque subject, one validated local username, one host-owned
credential reference, one expiry and one generation. Raw passwords and private
keys are not contract fields. A node under a non-terminal exclusive lease is
ineligible for managed assignments until access revocation and sanitization
have produced accepted receipts.

For a reservation created while approving a portal lease request, node access
and new credential issuance require a durable approval for the same request,
lease, node and submitted subject. An interrupted approval can be retried
against the same reservation. If the request is rejected or expires before
approval and no directive has been issued, the controller can cancel the
reservation without provisioning access. A lease already being cleaned up
continues through the existing revocation and sanitization flow.

## 6. Authority and security

Private-cloud workspace admission is administrator-granted, not a commercial
machine rental. An explicit deployment policy may admit WebIDE and ComfyUI
without a MasterLease, but still requires an active account, Developer
membership, administrator-issued workspace grant and bounded active workspace
lease. Registration alone never activates these resources. Commercial machine
orders retain their agreement, payment and lifecycle checks in either mode.
The workspace is one role-aware experience, not a shared unisolated process or
filesystem: organization/project boundaries remain enforced. Platform
administration does not disclose passwords or raw user secrets.

On the company portal, a developer opens the workbench from Applications under the
selected company. The browser restores the same-origin account session and
reads `GET /v1/portal/self/workbench` using that organization. Readiness needs
the current company membership, a tenant grant and a TextGenerate lease. The
allowed models come from the account's eligible company MaaS keys
and retain each key's billing project. The response provides key labels and
scope metadata. Key secrets stay inside the controller.

`POST /v1/portal/self/workbench/workloads` accepts the selected key ID and an
ephemeral canonical text workload. The controller rechecks company, key and
lease authority, then uses scoped admission, routing, quota and usage
accounting. Trial workspaces keep the trial entry and quota. Hosted partner
offers use their dedicated MaaS API entry.

Commercial rental supports a parallel undertaking-letter admission path: the
customer signs the selected immutable undertaking and the managing party
approves that exact revision, instead of requiring bilateral execution. This
does not waive full prepayment, resource availability, tenant isolation or
lease expiry, and it must not turn a template selection into signature evidence.
Traditional contracts remain available. Both paths reuse document editing,
generation, evidence and lifecycle authority. See
[`UNDERTAKING_RENTAL.md`](UNDERTAKING_RENTAL.md) for the implementation and
acceptance checklist. Equal admission authority is a product rule, not an
independent legal-equivalence certification.

- Mutual authentication is required between controller and nodes.
- Node agents initiate or maintain a narrow management channel. Interactive
  access exists only in explicit exclusive-node mode and is provisioned through
  a typed lease directive, never arbitrary controller-supplied shell text.
- Desired state is signed and generation-numbered. A stale controller cannot
  silently overwrite a newer deployment.
- Model artifacts and runtime images are pinned by an exact 64-hexadecimal-digit
  SHA-256 digest and verified before use. Prefix-only digest lookalikes are
  rejected.
- Raw prompts and outputs are absent from logs by default.
- Secrets are referenced through deployment-owned secret stores and delivered
  only to the runtime that requires them.
- Every consequential operation creates an immutable audit event with actor,
  policy, target, prior state, next state and result.
- Administrative and inference credentials are separate.
- Production enterprise registration and workspace authority are committed to
  PostgreSQL. Authentication passwords remain owned by the external identity
  provider and are never LunaNexa database fields.

## 6a. Management-plane deployment contract

The one-click path accepts only a compact, idempotent model-service intent that
references a controller-signed catalog template. Templates pin model artifacts
and runtime images, policy, resource and health profiles, secret references,
and rollout rules. The management plane expands accepted intent into ordinary
signed node assignments. Nodes never receive the catalog, operator identity,
or management credentials.

One-click deployment is fail-closed. Unapproved models, unverified artifacts or
images, missing license acceptance, missing secret
references, incompatible data classes, or insufficient capacity create typed
preflight blockers instead of partially launching a runtime.
Evaluation is optional evidence, never a prerequisite for approval or placement.
the system must not describe an unevaluated model as measured or benchmarked.

The v1 one-click materialization contract keeps stable `s3://bucket/object`
references. Production nodes resolve them directly against the reviewed
Moongate S3-compatible HTTPS origin and authenticate with node-local,
least-privilege SigV4 credentials that are never passed to runtimes. A detached
signature may have its own reference. An opaque Cosign evidence reference
resolves to the sibling `<model-object>.sig` object. OCI remains the
digest-pinned runtime-image transport. Signature objects may contain a detached
signature or a Sigstore JSON bundle. Controller and node select the Cosign
verification format from content, not the cache filename. Malformed bundles
are rejected without falling back to bare-signature verification. Public-key,
transparency-log and artifact-digest checks remain required. Artifact transfer is
pull-based by the
selected node and bound to its live signed assignment. The controller never
opens an SSH, copy or arbitrary shell channel and does not mount model bytes in
the production HA profile.

### Service choice for text keys

An order or delivery retains its existing deployment binding. For a company
key, the controller resolves each explicit model to its authorized service.
If both pools can serve that ID, select one on its model card or in the key
form. The optional `model_sources` map in key issuance pins each ID to
`company` or `shared`. Only ambiguous legacy keys show `choose` on read.
Their owner can POST `{"model":"…","source":"company"}` to
`/v1/portal/self/api-keys/{id}:source` once. An identical retry is safe.
The choice grants no additional rights. A stopped or withdrawn source never
redirects a pinned key. Discovery, test calls, QR limits, inference and
accounting use that choice. Workbench lists use access metadata only.

## 7. Explicit non-goals for v1

- Building a new container orchestrator, object store or metrics engine.
- Transparent shared memory or mandatory distributed inference across an
  entire selected fleet.
- Autonomous model promotion or policy mutation.
- A general workflow, pack or agent system.
- MoonSuite-specific dashboards on cluster nodes.
- Public multi-tenant hosting before the private cluster passes its operational
  and security gates.
- Batch jobs, task groups, spot queues, and an autonomous autoscaler. Capacity
  changes are explicit operator actions against the selected inventory.
- Hosting source repositories, arbitrary development containers or IDE agent
  runtimes while a node is in managed-service mode. An exclusive lessee may run
  their own development workload inside the separately governed lease boundary.

## 8. Release acceptance

The first usable release must demonstrate through the operator UI and APIs:

1. enroll every compute node in the named acceptance inventory without
   installing a MoonSuite application on any node.
2. register and verify a licensed model artifact.
3. deploy it to a selected node and obtain a healthy readiness state.
4. route a generic request through MoonGate to LunaNexa and stream the result.
5. meter the request and return a replayable receipt.
6. for a profile that claims failover, drain or stop one node and route
   subsequent eligible work to another explicitly eligible node.
7. restart the controller and reconcile durable desired state.
8. prove that public responses and node assignments contain no forbidden
   MoonSuite identifiers or internal secrets.

### Organization-scoped hosted applications

A deployment-owned client catalog entry may declare `allowed_organization_ids`.
An omitted field preserves existing availability. An empty list publishes to
no organization. The controller filters catalog responses and rejects handoff
issue/redemption outside that exact organization list. This does not grant a
membership, project, lease or model permission. Hosted applications must also
enforce current identity and organization membership on every data operation.
Application code and documents remain on business hosts, outside managed GPU nodes.
Hosted `/user/business/` application launches on the portal's hostname retain
the current HTTPS ingress origin (443 or 8443), so a signed-in portal session
continues into the application. Both HTTPS ingress ports share the same
audience session cookie. Existing 8443 cookies are migrated on bootstrap, and
logout clears both forms. External client origins remain unchanged, and
operator/enterprise audiences and organization membership remain separate.
