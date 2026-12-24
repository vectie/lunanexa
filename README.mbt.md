<img align="right" src="assets/lunanexa.svg" width="88" height="88" alt="LunaNexa" />

# LunaNexa

[中文文档](README_CN.md) · [Production source map](docs/PRODUCTION_SOURCE.md)

The controller and production manifest default to [signed LunaFlux Chat](docs/LUNAFLUX_NODE_ROUTE.md).
Startup requires an approved node, model, listener and independent verification
inputs. The only other text profile is signed LunaFlux Responses.

> **Implemented control-plane baseline.** LunaNexa now contains a native HTTP
> controller, durable registry/scheduler/enrollment/telemetry/workspace state, a native
> node reconciler with OCI and Kubernetes runtime backends, a provider-neutral client and CLI, a live
> Rabbita console, and release evidence tooling. Production acceptance still
> requires a named physical-cluster profile, private runtime, CA/identity, measurements,
> and named human approvals in [the phased plan](docs/PLAN.md).

LunaNexa is a MoonBit-native model-as-a-service and hardware-cluster control
plane. It sits below provider routing and above the GPU machines so the hardware
cluster remains an independent execution environment instead of becoming
another MoonSuite deployment target. A node may alternatively enter a governed,
time-bounded exclusive-user mode. That mode is isolated from managed inference
and must complete access revocation and sanitization before the node returns.

```mermaid
flowchart LR
    S["MoonSuite products"] --> G["MoonGate<br/>authority and provider routing"]
    G -->|"generic provider contract"| N["LunaNexa<br/>model and cluster plane"]
    X["Other authorized clients"] -->|"same generic contract"| N
    N --> A["LunaNexa node agent"]
    A --> D["Explicitly enrolled accelerator nodes<br/>model runtimes only"]
    G --> P["External model providers"]
```

## Product boundary

The new delivery target is specified in
[exclusive-node delivery](docs/EXCLUSIVE_NODE_DELIVERY.md). Its minimum resource
unit is a whole accelerator node, with atomic multi-node reservations. Default
IaaS means an exclusive GPU container, not host administration. PaaS and MaaS
use the same customer resource allocation. The legacy bare-metal path remains
available separately. This is an implementation target, not a claim that the
deployed cluster already passes its acceptance scenarios.

LunaNexa owns:

- node inventory, health and capacity.
- model artifact registration, licensing metadata and provenance.
- deployment, placement, rollout, rollback and reconciliation.
- bounded interactive inference admission, load balancing and failover.
- runtime adapters for approved model servers.
- evaluation, performance baselines, quotas, metering and audit events.
- deterministic prewarm, probe, cache, backpressure and transfer-grant policy
  decisions for an explicitly inventoried, operator-managed fleet.
- organizations, cost centers, projects, budgets, quotas, capacity commitments,
  rated usage, ledger evidence and versioned digital agreements.
- public account onboarding through a LunaNexa-operated, open-registration
  Keycloak profile or a deployment-approved enterprise identity provider,
  self-service individual/company customer records, and organization switching.
- prepaid self-service bare-machine and dedicated-endpoint offers with live
  capacity, signed quotes, payment settlement, provisioning and compensation.
- one Rabbita operator console for models, deployments, nodes, commercial
  governance, qualified-service evidence, jobs and alerts.

LunaNexa does **not** own:

- MoonSuite packs, application workflows or domain concepts.
- MoonClaw agent execution.
- MoonGate's provider selection, client compatibility or product authority.
- MoonDesk orchestration or MoonTown scheduling.
- a home-grown model server, object store, container engine or metrics database.

The platform identity profile is documented in
[`docs/PLATFORM_IDENTITY.md`](docs/PLATFORM_IDENTITY.md). It self-hosts the
password, verified-email, recovery and MFA authority without moving those
secrets into the LunaNexa controller.

It is one product with multiple deployable components. The controller, API,
scheduler, registry, node agent, runtime adapters and console are components,
not a new Luna product series.

## Isolation promise

Managed GPU nodes contain only LunaNexa's node agent, approved model-runtime
containers, signed model artifacts and infrastructure telemetry. They do not
contain MoonSuite repositories, application binaries, pack manifests, domain
schemas, product credentials or user-facing application state.

An inference payload may necessarily contain user content that the selected
model must process. LunaNexa therefore distinguishes structural isolation from
payload handling: structural isolation is absolute, while payloads are
minimized, policy-labelled, encrypted in transit, excluded from logs by
default, and retained only when an explicit policy permits it.

## Intended implementation

- First-party control-plane and node code: MoonBit, native target.
- Concurrent I/O: `moonbitlang/async`.
- System integration: supported `moonbitlang/x` packages and narrow native
  adapters where required.
- Operator UI: Rabbita, generated from the same typed route and state contracts
  used by the API.
- Runtime boundary: signed, digest-pinned LunaFlux for text and separately
  approved media runtimes.
- Persistent infrastructure: a deployment-selected model source (the first
  profile uses `/data/models`), standard OCI registry, PostgreSQL and
  Prometheus-compatible telemetry instead of new Luna products.

The initial production profile deliberately has no batch-job subsystem and no
autoscaling. The legacy host-access directive names one subject and one node.
it does not limit an order to one node. The new delivery reservation owns the
whole selected node set. Assigned nodes prepare only the required approved
models, while verified idle public caches follow a separate retention policy.

## Supported public sites

- Customer portal: <https://suanli.kechuangfuwu.com:8443/user/>
- Management portal: <https://suanli.kechuangfuwu.com:8443/mana/>
- Documentation: <https://suanli.kechuangfuwu.com:8443/docs/>

Use these deployed sites for product review and acceptance. Standalone browser
demos and the `?demo=1` mode are retired. Internal `enterprise` and `console`
bundle names serve the customer and management portals respectively.

## Local validation

Generate the pinned browser font on a fresh checkout with FontTools 4.60.2.

```sh
moon run scripts/install-open-contract-fonts.mbtx -- "$PWD" /path/to/fonttools
```

Run the consolidated repository gate from that checkout.

```sh
sh scripts/release-gate.sh
```

It formats and checks native packages, runs the native suite, checks the
JavaScript console, and scans dependencies, deployment images, secrets,
contracts, and public responses. It deliberately does not claim any physical
deployment profile or named-human release gate.

For just the native checks and complete test suite:

```sh
moon info
moon fmt
moon check --target native --deny-warn
moon run scripts/test-native.mbtx
```

The native test runner builds the four CLI executables and supplies their
checked-in fixtures and temporary evidence directories. It retains evidence on
failure. `LUNANEXA_NATIVE_TARGET_DIR` selects another build directory and
`LUNANEXA_NATIVE_JOBS` controls build concurrency (default: 2). On toolchains
whose direct native compiler is slow on the API tests, set
`MOONBIT_NEW_NATIVE=0` to use the native C backend.

For local four-node behavior without DGX hardware, run
`sh scripts/four-node-simulation.sh`. It exercises isolated node identities,
signed reconciliation, strict runtime routing, queueing, failure, drain and
restart behavior, including the one-click single-node assignment path. See
[the simulation guide](docs/SIMULATION.md) for its deliberately narrow hardware
and performance claims.

Run `sh scripts/production-fault-simulation.sh EVIDENCE_DIRECTORY` for the
composed synthetic production-fault campaign. The resulting summary keeps real
mTLS, container-engine, DGX, thermal and human-approval claims explicitly false.

Native executables live in `cmd/control`, `cmd/node`, `cmd/lease-helper`,
`cmd/lease-helper-client`, `cmd/cli`, `cmd/benchmark`, `cmd/evidence`,
`cmd/recovery`, and `cmd/qr-trial`. The QR generator produces a printable
guest trial SVG from the public enterprise URL. See the
[guest Wi-Fi QR trial guide](docs/QR_TRIAL.md). The Rabbita operator site
lives in `cmd/console`. The enterprise portal lives in `cmd/enterprise`, with
the same-site WebIDE in `cmd/workbench` and a one-click, provider-neutral
handoff into an administrator-approved desktop WebIDE. All surfaces consume one
central API and shared contracts. See the
[enterprise portal guide](docs/ENTERPRISE_PORTAL.md) and
[workspace guide](docs/WORKSPACES.md). The approved WebIDE catalog can expose
personal MoonDesk, MoonRobo and MoonTown workspaces alongside delivery-bound
ComfyUI. Each product remains a separate application in its own pinned image. Lepusa
packages the same centrally
hosted interfaces as two downloadable macOS apps (Operator and Enterprise) using
the release workflow in [the macOS desktop guide](docs/MACOS_DESKTOP.md).
The initial scoped editor client lives in `extensions/vscode`.
The controller requires deployment-provided secret
values and immutable runtime/model digests.
Node inventory is read from a host-owned JSON file, and each enrolled node uses
its own hashed-at-rest node credential.

The repository also includes **LunaFide**, a deterministic, ephemeral
qualified-service test double under `testsupport/lunafide` with a native JSONL
scenario runner in `cmd/lunafide`. It is deliberately marked `TestOnly` and
`production_ready=false`. It is never a substitute for approved identity,
signature, payment or tax-invoice providers.

## Documents

- [Review generated text as a local selection replacement](docs/REVIEWED_SELECTION_REPLACEMENT.md)

- [Review and export recent client request activity](docs/CLIENT_ACTIVITY_REPORT_QUICKSTART.md)

- [Offline model catalog CSV intake and registration drafts](docs/MODEL_INTAKE_QUICKSTART.md)
- [Edit saved model catalogs into successor-version drafts](docs/MODEL_CATALOG_EDIT_QUICKSTART.md)
- [Offline usage exploration and cost allocation](docs/USAGE_EXPLORER_QUICKSTART.md)
- [Explore saved usage over time](docs/USAGE_TIMELINE_QUICKSTART.md)
- [Reconcile external references with saved usage and costs](docs/USAGE_CORRELATION_QUICKSTART.md)
- [Compare saved usage snapshots](docs/USAGE_CHANGES_QUICKSTART.md)
- [Combine overlapping usage captures](docs/USAGE_CONSOLIDATION_QUICKSTART.md)
- [Offline candidate-rate cost exploration](docs/USAGE_PRICE_QUICKSTART.md)
- [Offline fleet inventory exploration](docs/FLEET_EXPLORER_QUICKSTART.md)
- [Compare saved model declarations with individual fleet devices](docs/MODEL_FLEET_QUICKSTART.md)
- [Offline saved deployment placement exploration](docs/DEPLOYMENT_EXPLORER_QUICKSTART.md)
- [Offline fleet capture-history comparison](docs/FLEET_HISTORY_QUICKSTART.md)
- [Explore repeated benchmark concurrency sweeps](docs/BENCHMARK_SWEEP_QUICKSTART.md)
- [Explore benchmark latency and queue distributions](docs/BENCHMARK_DISTRIBUTION_QUICKSTART.md)
- [Grouped multi-run benchmark CSV intake](docs/BENCHMARK_GROUPED_CSV_QUICKSTART.md)
- [Offline operator capacity-plan workbench](docs/CAPACITY_PLANNING.md)
- [Standalone source-grounded LunaNexa coursebook](docs-site/README.md)
- [Product contract](docs/PRODUCT_CONTRACT.md)
- [Enterprise portal and lease workflow](docs/ENTERPRISE_PORTAL.md)
- [Self-service organization and machine ordering](docs/SELF_SERVICE_MACHINE_ORDERING.md)
- [PostgreSQL management database](docs/DATABASE.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Phased implementation plan](docs/PLAN.md)
- [Future P0/P1/P2 expansion and offering launch plan](docs/FUTURE_EXPANSION_PLAN.md)
- [Architecture decisions](docs/DECISIONS.md)
- [Four-node functional simulation](docs/SIMULATION.md)
- [Ascend 310P3 temporary-compute qualification](docs/ASCEND_310P3_TEMPORARY_COMPUTE.md)
- [LunaFlux runtime qualification for LunaNexa](docs/LUNAFLUX_RUNTIME_QUALIFICATION.md)
- [Configure a signed LunaFlux text route](docs/LUNAFLUX_NODE_ROUTE.md)
- [Developer workspaces and integrations](docs/WORKSPACES.md)
- [Guest Wi-Fi QR trial](docs/QR_TRIAL.md)
- [Management plane and one-click model services](docs/MANAGEMENT_PLANE.md)
- [Exclusive DGX node leases](docs/EXCLUSIVE_NODE_LEASES.md)
- [Exclusive lease production use-case matrix](docs/EXCLUSIVE_LEASE_USE_CASES.md)
- [Topology-neutral deployment guide and named hardware profiles](docs/DEPLOYMENT.md)
- [Production readiness and adversarial test record](docs/PRODUCTION_READINESS.md)
- [Administrator, enterprise, local and fixed settings authority](docs/SETTINGS_AUTHORITY.md)
- [Suanli documentation research and applicability review](docs/research/suanli/README.md)
- [Cost center, digital agreements, and commercial controls](docs/research/suanli/COMMERCIAL_CONTROL_PLANE.md)
- [Commercial, technical, and qualified-service expansion](docs/COMMERCIAL_AND_QUALIFIED_SERVICES.md)
- [Next-thread handoff](docs/IMPLEMENTATION_HANDOFF.md)

## Local artifact intake

Prepare a Candidate model draft from one local artifact file with its computed
SHA-256 and exact byte size, then reuse saved-registry review and request
extraction. See [the local artifact intake guide](docs/LOCAL_ARTIFACT_INTAKE_QUICKSTART.md).
The command is offline and does not upload, register, approve or execute a model.
