# Engineering handoff

## 2026-12-25 · Private chat request correlation

The public gateway filters both directions. A controller-only change to
`X-Moon-Trace-ID` never reaches a public client. Validate the optional
identifier for chat POSTs, use case-insensitive header lookup in the
controller and relay only a matching response. Test ordinary JSON and SSE,
including a different upstream value. Keep the trace out of worker requests,
identity, routing, conversation admission and cache scope.

## 2026-12-25 · Independent session admission

A cached conversation can append more than 2,048 tokens every turn.
Treating that as a separate cold concurrency limit stranded free lanes
and could exhaust the 210-second queue deadline. Use the cutoff for
ordering only. Observe lane and KV occupancy, include the worker's excess
over local work and reserve grants immediately. Keep scoped session FIFO,
published-prefix dependencies and serial fallback on unknown estimates.
See [admission](../ARCHITECTURE.md) for the dispatch rules.

This document summarizes the main entry points, local validation commands, and recurring engineering constraints for `vectie/lunanexa`. Read the root [pitfall and change log](../../HANDOFF.md) for chronological incident notes, and see [the deployment integration handoff](../IMPLEMENTATION_HANDOFF.md) for frozen boundary decisions and physical-cluster prerequisites.

## Entry points

Native executables live under `cmd/`:

- `cmd/control`: HTTP API and reconciliation controller.
- `cmd/node`: managed-node agent for inventory, artifact materialization, and runtime supervision.
- `cmd/cli`: operator CLI consuming the typed v1 contracts.
- `cmd/lease-helper` and `cmd/lease-helper-client`: allowlisted host-access lease provisioner and client.
- `cmd/benchmark`, `cmd/evidence`, `cmd/recovery`, `cmd/qr-trial`: benchmarking, evidence generation, recovery, and guest Wi-Fi QR utilities.
- `cmd/lunafide`: native JSONL scenario runner for the `TestOnly` LunaFide qualified-service test double under `testsupport/lunafide`.

Browser and desktop surfaces consume the same central API and shared contracts:

- `cmd/console`: Rabbita management portal (`/mana/`).
- `cmd/enterprise`: Rabbita customer portal (`/user/`).
- `cmd/workbench`: same-site WebIDE with desktop handoff.
- `extensions/vscode`: scoped VS Code editor extension.

Product review and live acceptance target the deployed sites at `https://suanli.kechuangfuwu.com:8443/user/`, `/mana/`, and `/docs/`. Standalone demos and `?demo=1` sessions are retired.

## Build and verification commands

Generate the pinned browser font on a fresh checkout with FontTools 4.60.2 before running full gates:

```sh
moon run scripts/install-open-contract-fonts.mbtx -- "$PWD" /path/to/fonttools
```

Run the consolidated repository gate:

```sh
sh scripts/release-gate.sh
```

For native formatting, type checking, and the full native test suite:

```sh
moon info
moon fmt
moon check --target native --deny-warn
moon run scripts/test-native.mbtx
```

Targeted checks for UI bundles, deployment utilities, and local simulations:

- Static browser bundles: `moon run scripts/build-static-ui.mbtx` (append `-- --check` to verify packaged output) and `moon run scripts/check-static-ui.mbtx -- CHROMIUM ABSOLUTE_NEW_DIRECTORY`.
- VS Code extension: `npm run build`, `npm run check`, and `npm test` inside `extensions/vscode`.
- Offline deployment tools: `moon run scripts/test-deployment-tools.mbtx`.
- Four-node control-plane simulation: `sh scripts/four-node-simulation.sh`.
- Synthetic fault campaign: `sh scripts/production-fault-simulation.sh EVIDENCE_DIRECTORY`.

## Operational and development notes

- **Linker and stack prerequisites**: Linux native links require `-pthread -ldl` in package manifests, and linking the large `api` test binary requires `ulimit -s unlimited` so `moonc` does not hit a stack overflow ICE.
- **Native test tuning**: Set `LUNANEXA_NATIVE_JOBS` (default `2`) to tune build concurrency, `LUNANEXA_NATIVE_TARGET_DIR` to isolate build output, and `MOONBIT_NEW_NATIVE=0` to fall back to the native C backend if direct native compilation is slow on API tests.
- **Default text route**: An empty protocol selects signed LunaFlux Chat, with signed LunaFlux Responses as the only other production text profile. Generic endpoint variables alone cannot start the controller. Review [the LunaFlux node route guide](../LUNAFLUX_NODE_ROUTE.md) before changing route inputs.
- **Strict product isolation**: LunaNexa sits below MoonGate and above GPU nodes. Never import MoonGate or any MoonSuite product, never add first-party Python scripts or services, and never expose public concrete types from `internal/*` packages.
- **Test doubles stay non-production**: `LunaFide` is explicitly `TestOnly` with `production_ready=false`. Keep real identity, signature, payment, and invoice credentials as host or deployment secret references.
- **Current status ledgers**: Track active portal acceptance and recovery checks in [the UX redesign plan](../UX_REDESIGN_PLAN.md), [implementation status](../IMPLEMENTATION_STATUS.md), and the root [HANDOFF.md](../../HANDOFF.md).
