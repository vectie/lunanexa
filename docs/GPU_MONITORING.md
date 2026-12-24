# GPU monitoring for operators

In the management portal, **Nodes** and **Overview** show the service holding
the most GPU memory on each monitored compute node. The value sums the
driver's per-process MiB by service across devices and displays GiB. This
measures allocated memory, even when compute utilization is zero. A healthy
empty snapshot shows **No GPU service**. Missing readings, unknown memory
or a stale node show **Unavailable**. Storage and management rows have no
service field.

**Alerts** records every observed client outside verified desktop graphics
and approved model serving, including clients smaller than the largest
service. A banner opens the alert center. Review node, service, PID, memory
at detection and time. Acknowledging or resolving an incident changes the
record only. Check the host before interpreting a past observation as a
currently running process. The monitor has no workload control action.

## Installation

1. Build `moon build cmd/gpu-sensor --release --target native` on each target
   architecture. The Linux worker build needs the CUDA NVML header at
   `/usr/local/cuda/include/nvml.h` and loads `libnvidia-ml.so.1` at runtime.
   The management receiver needs OpenSSH and can be built without CUDA.
   Ship only the executable, policy and rendered service units to workers.
2. Install the binary at `/usr/local/libexec/lunanexa-gpu-sensor`. Install
   `deploy/systemd/lunanexa-gpu-sensor.service.in` as
   `lunanexa-gpu-sensor.service` with `@READER_GROUP@` set to the existing
   restricted management reader group. Use a root-owned, group-readable
   `/etc/lunanexa-gpu/policy.json` with a registered `node` and a `rules`
   array. Each rule has string fields `service`, `role`, `uid`, `executable`,
   `comm`, `cgroup` and `sha256`. Use the full cgroup line, executable
   path, numeric UID, kernel task name and verified lower-case binary
   digest. `graphics` exempts only graphics clients. `llm` exempts a verified
   serving runtime. `report` names a service that still raises an alert.
   Keep deployment identities and pins outside source control.
3. Check the enabled unit's `/run/lunanexa-gpu/frame.json` against the
   driver. The dynamic user needs read access across UIDs. Systemd blocks
   ptrace operations, process memory writes and external network access.
   The sensor reads process identity and hashes matching executables on
   identity changes. It does not collect arguments or environment variables.
4. On management install its binary at
   `/usr/local/libexec/lunanexa-gpu-receiver`. Render
   `deploy/systemd/lunanexa-gpu-receiver@.service.in` using the existing
   `@MANAGEMENT_USER@` and a private writable `@REPORT_DIR@`. Each
   `/etc/lunanexa-gpu/peers/<node>` contains `TARGET=user@host`. Verify
   pinned host keys and noninteractive access to the fixed snapshot path.
   Enable one receiver instance per registered compute node. Check fresh
   `<node>.json` files with mode 0600. No new inbound listener is required.
5. Mount the report directory read-only into the control container using
   the receiver UID. Set `LUNANEXA_GPU_REPORT_DIR` to that absolute mount
   path and `LUNANEXA_GPU_NODES` to the same comma-separated node IDs.
   Enable the durable notification store and reconciler. Deploy the matching
   operator bundle and reload the management portal.

## Acceptance and limits

The sensor, receiver and controller each poll every two seconds. The active
portal uses its five-second cluster refresh and requests the inbox on a GPU
revision change. A typical observation can take up to about eleven seconds
plus network, request and browser scheduling time. A closed portal still
records alerts on the server. Very short jobs between samples can be missed.
Alerts are operator-only in-app warnings. Confirm the delivery channel in
`/v1/notifications/operator/deliveries` and verify anonymous access to
`/v1/operator/node-observations` and `/v1/notifications/operator` returns 401.

Check `MemoryCurrent`, `CPUUsageNSec` and `NRestarts` on each sensor. The
worker unit caps CPU at 10% of one core and memory at 192 MiB. The in-memory
buffer retains up to 128 findings for five minutes across polling gaps.
Samples over 30 seconds old or over 15 seconds in the future are rejected.
Loss of monitoring creates a separate warning that resolves on recovery.
Repeated sightings are deduplicated by node, boot, GPU index, PID, process
start and reason. Process alerts remain in operator history after exit.

Recheck pins after trusted binary upgrades, session changes or container
replacement. A changed identity produces an alert until reviewed. An approved
interpreter's digest covers the interpreter binary. Loaded modules can change
independently.
Monitoring cannot prove a trusted process or a privileged host is clean.

For rollback, restore the previous controller and portal revision, remove
only the GPU report mount and the two GPU settings, then disable the receiver
and sensor units. Preserve the notification store and incident evidence.
