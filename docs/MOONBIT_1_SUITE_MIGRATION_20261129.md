# MoonSuite and Luna products: MoonBit 1.0 RC1 migration

Date: 2026-11-29. This is source/toolchain qualification, not a production deployment.

## Scope and SDK

The 33 canonical repositories are Lepusa, MoonLib, MoonLeaf, MoonEdit,
MoonDesk, MoonProj, MoonBook, MoonClaw, MoonFlow, MoonGate, MoonTown,
MoonChat, MoonCast, MoonFind, MoonFish, MoonFort, MoonMold, MoonMoon,
MoonNum, MoonPhys, MoonPoly, MoonProp, MoonRev, MoonRobo, MoonVis,
LunaChip, LunaFlex, LunaFlux, LunaKine, LunaNexa, LunaRein, Bunnia and MoonLink.
MoonLink has no MoonBit module; its maintained planning script passes a
warning-denied compiler check. Lepus is separate from Lepusa and is excluded.

The actual SDK is `moonc v1.0.0-rc1+3c0520448`, with
`moon`/`moonrun 0.1.20261126 (ccd306a)`. Do not label this final 1.0.0.
Shared registry dependencies qualified/published for consumers are
`vectie/moonlib@0.1.24`, `vectie/moonleaf@0.1.53` and `vectie/lepusa@0.1.7`.
Consumers use async 0.22.11, x 0.5.9 and Rabbita 0.17.2 where applicable.

## Retirement

Removed the stale MoonMini filesystem alias; Bunnia remains the canonical
product. Retired MoonStat's checkout without deleting the shared Git database:
it now lives at `/Users/kq/Workspace/.git-stores/moongate.git`. Existing linked
worktrees were repaired and their refs/status compared. Historical local state
and nested repos remain at `~/.local/share/moonsuite/retired-checkouts/moonstat/`.
An inactive legacy suite-status file was archived there after confirming no
listener on its former port. Canonical catalogs and the MoonVis showcase no
longer list the retired products. Lepus's files were retained.

## Compiler coverage

`final-expanded-qualified.json` records 41 local maintained module roots,
including both previously omitted MoonTown `src/ui` modules. All pass
`moon check --deny-warn --no-mbti`. `native-final3.json` records the additional
native-target sweep. `js-final.json` records explicit JS entrypoint groups;
`js-packages.json` lists their package manifests. Default-target checks alone
miss native CLI and JS-only browser files.

`moon info` and `moon fmt` ran for every local maintained module. Generated
interface changes largely use canonical Int32/qualified JSON/derive syntax;
source identifiers newly reserved by the language were renamed, with original
JSON field names retained through derive-field renames. Workspace consumers
were checked together. External source callers may need the corresponding
renamed fields; this report does not claim unchanged source API spelling.

LunaChip and LunaFlux were checked, formatted and fully built natively only on
standalone `.191`, under `/work/src/moonbit1-migration-20261128`, using the isolated
`/work/toolchains/moon-1.0.0-rc1` SDK. No resulting program, simulator, benchmark
or hardware job was executed by this migration. At the original qualification,
`qualified-source-parity.json` recorded 2,303 Chip and 8,784 Flux source files
matching the qualified copies byte for byte. Newer concurrent hardware edits
are retained separately from the exact publication trees described below.
The build VM and original toolchain/worktrees were not operated.
Native packages with structured linker settings now explicitly declare
`foreign_library` when they are libraries, preserving C stubs and link flags.

The pre-existing untracked MoonWatt prototype was checked separately and its
44 pure JS tests passed. Historical experiment/deployment `.mbtx` archives
were not executed or claimed as individually migrated. Maintained daily
retention and native/UI test entrypoints have RC1-compatible import frontmatter.

## Behavior fixes and costs

- Normalize new case-preserving HTTP header keys at legacy String-map boundaries;
  otherwise gateway authorization silently stops matching mixed-case headers.
- Use `errdefer` for cancellation cleanup. Preserve committed verified outputs
  and independently retain synchronous diagnostic failures as data.
- Preserve bounded JSON depth checks after the parser's old depth option was
  removed; malformed/deep input assertions were not relaxed.
- Update components to Rabbita's public state/mount APIs. Test transports use
  byte bodies and real responses, await async completion, and own mock/browser
  lifetimes. No private framework command or VDOM representation is inspected.
- Move compiler-confirmed unreferenced UI helpers to white-box fixtures and
  remove only helpers that remain unreferenced there. Removed source is retained
  in Git and the private `*-ui-dead-code.json` audit. This reduces production
  source-check work; bundle-size effects were not measured. It does not enable
  hidden robot actions.
- Compatibility records, WB-only equality/debug traits, legacy response shapes,
  and explicit Result-valued diagnostic APIs retain documented declaration-level
  lint exceptions. Warning-denied checks are not a claim that those deliberate
  exceptions were removed. No global warning-disable switch was added.
- JS FFI accepts FixedArray/native JS arrays, with adapters preserving callers'
  MoonBit Array APIs. Mesh-owned native buffers preserve bitmap-cache identity
  across frames and invalidate after geometry changes. Installation snapshots
  remain opaque identity keys through the public JS Value cast API; JavaScript
  never inspects MoonBit's Array layout. Water ripples query the live road
  prefix through a callback instead of copying 37,265 integers per frame.
  Other boundaries can copy arrays. Live renderer FPS and
  production startup/link performance were not measured here; no runtime speedup
  is claimed. Fixed-size avatar colors are read-only. Existing services continue
  using their installed resources until an explicit release.
- SVG chart text now escapes every markup occurrence. The existing markup sink
  remains limited to the internal escaped chart generators; an adversarial
  repeated-markup regression was added.

## Test evidence

The following lines come from retained command logs. HTTP, browser effects and
storage fixtures are local/synthetic; graphical browser or deployed acceptance
is not inferred from unit-test success.
- MoonGate: Total tests: 1343, passed: 1343, failed: 0.
- MoonDesk UI: Total tests: 2310, passed: 2310, failed: 0.
- MoonDesk main after preserving upstream features: Total tests: 849, passed: 849, failed: 0.
- MoonFind UI: Total tests: 391, passed: 391, failed: 0.
- MoonClaw UI: Total tests: 73, passed: 73, failed: 0.
- MoonBook UI with actual native HTTP wire: Total tests: 291, passed: 291, failed: 0.
- MoonBook native HTTP collection: Total tests: 1, passed: 1, failed: 0.
- MoonTown native workspace: Total tests: 2180, passed: 2180, failed: 0.
- MoonTown browser main: Total tests: 919, passed: 919, failed: 0.
- MoonTown four-gate connectivity: Total tests: 4, passed: 4, failed: 0.
- MoonTown final mesh/installation/water regressions: Total tests: 8, passed: 8, failed: 0.
- MoonTown async browser effects: Total tests: 11, passed: 11, failed: 0.
- MoonTown design/routes: Total tests: 7, passed: 7, failed: 0.
- MoonTown landmark studio: Total tests: 21, passed: 21, failed: 0.
- MoonProj UI: Total tests: 588, passed: 588, failed: 0.
- MoonProj affected frontend after preserving upstream features: Total tests: 587, passed: 587, failed: 0.
- MoonPoly native with actual fixtures: Total tests: 816, passed: 816, failed: 0.
- MoonChat native: Total tests: 217, passed: 217, failed: 0.
- MoonMoon owned native packages: Total tests: 326, passed: 326, failed: 0.
- MoonRobo cockpit UI: Total tests: 82, passed: 82, failed: 0.
- LunaNexa complete native gate: Total tests: 1994, passed: 1994, failed: 0.
- LunaNexa enterprise/workbench UI: Total tests: 134, passed: 134, failed: 0.
- LunaNexa workbench entrypoint: Total tests: 22, passed: 22, failed: 0.


Shared-library tests previously passed: MoonLib 108, MoonLeaf 445, Lepusa 396.
Robot training/hardware packages and Chip/Flux were compiler/build-only.
One initial MoonMoon whole-workspace test command unintentionally selected
MoonNum dependency tests: 459/460 passed and BLAS stopped at its absent-library
guard. Scope was corrected to MoonMoon's own packages (326/326); this report
does not claim that no numerical dependency tests executed. No BLAS or hardware
execution was performed, and no additional MoonNum/MoonPhys campaign was run.

### North-exit repair and target limits

The generated north route was stale: its synthetic anchor no longer belonged
to the current core map. Rebuilt it against the current arrival component
using the original OSM source, read directly from the retained worktree at
`moontown-main-shore/output/wenyu-road-town/roads.json`. The authoring script
accepts that source path and rejects missing/detached core anchors. The existing
bidirectional four-gate assertion still verifies every core node and edge is
retained; errors now name the disconnected side. All four exit positions and
directions and river mouths remain equal as JSON values. Core navigation is
unchanged, and repeated rebuilds produce identical output. No proximity shortcut
or bridge was invented. Digests and verification are in
`frontier-source-digests.log` and `frontier-rebuild-verification.log`.
The complete browser suite now passes 919/919 tests.

The full browser run includes the installation/water copy-cost fixes;
their focused suite also passed 8/8, including mesh invalidation, snapshot
identity/readiness, live mutable road occupancy and bitmap eviction. The final
JS compiler check, info and format also passed. Async browser fixture setup
now occurs after the synchronous driver yields; mock media-query state is
owned/restored by its fixture. The seven aggregate-only failures disappeared.

Optional native Town picker/outcome HTTP crossings lacked their external
fixture configuration and returned early; the total does not prove those
integration paths. MoonPoly's complete aggregate JS target still encounters
its existing native/Wasm filesystem boundary; only its declared JS entrypoints
are qualified here. These are not claims of universal all-backend support.

Publication uses separate Git indexes to exclude existing finance, hardware
and prototype work. Chip/Flux migration changes come from the retained
original/qualified source pair, excluding newer concurrent hardware edits.
Exact publication trees are separately compiler-qualified on standalone `.191`
under `/work/src/moonbit1-publish-20261129`; interfaces are regenerated from
those clean trees. No resulting program or hardware test is executed there.
Both clean publication trees passed info, fmt, warning-denied native check and
full native build; see `publish-191-qualification.log`. MoonDesk and MoonProj
upstream feature commits were merged without discarding either side. The
MoonDesk Research tooltip is tested separately from visible workspace text;
its 39 affected runtime tests also passed.

## Preservation and release boundary

Initial per-repository status/patch evidence remains immutable in the private
evidence directory. Existing MoonFish financial work, Chip/Flux hardware work,
MoonWatt and unrelated concurrent MoonLink files must not be swept into migration
commits. Models, user data, experiment results, rollback versions and running
services were not deleted or restarted. No cluster deployment, permission,
network, inference or concurrency setting was changed by this migration.

Raw command evidence: `output/moonbit1-suite-migration-20261128/` (private, ignored).
