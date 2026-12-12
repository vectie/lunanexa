# Package a reviewed H3 ARM64 image

Use an independently reviewed, self-contained Linux ARM64 image. It must
supply the H3 server entrypoint, read the model from the assigned mount,
and listen on the approved media port. The packager no longer contacts a
cluster, captures Python source from running services or injects patches.
There is no bundled H3 model or replacement H3 executable.

```sh
moon run scripts/package-h3-runtime.mbtx -- \
  BASE_OCI_TAR EXPECTED_MANIFEST_SHA256 NEW_OUTPUT IMAGE
```

Use a local, trusted, single-image OCI archive with an explicit manifest
identity of the form `sha256:<64 lowercase hex characters>`. The command
accepts the reviewed manifest, verifies the config and every layer by
content digest, and writes a new OCI index for the requested destination.
It rejects retired engine configuration. The manifest, entrypoint, config
and layer identities are unchanged. Only referenced blobs, the OCI layout
and the updated index appear in `NEW_OUTPUT.oci.tar`. Keep the
`NEW_OUTPUT/package-receipt.json` alongside the signed release evidence.

Packaging is independent of publication or rollout. Verify the supplier's
signature, software inventory, host permissions, model compatibility,
progress reporting and physical behavior before approval. The optional
`deploy/cluster/h3-runtime.Containerfile` takes the reviewed 64-character
digest as `H3_RUNTIME_SHA256` and inherits the image entrypoint. A derived
image requires its own approval.

Run `moon run scripts/test-package-h3-runtime.mbtx` locally. It builds
small OCI fixtures, checks preserved identities and archive membership,
and rejects corrupt or retired server inputs.

## Independent ComfyUI image tooling

Preparation and publication take `LUNANEXA_COMFYUI_BASE_DIGEST` for the
reviewed `moon/comfyui-base` image. Deployment also requires
`LUNANEXA_COMFYUI_RUNTIME_DIGEST` for the published `moon/comfyui-runtime`
image. Both are full SHA-256 identities. No H3 image is used for building
or initializing a ComfyUI workspace.

GPU sharing requires a separate operator review of the measured headroom.
The node's `lunanexa.io/image-coexistence-assignment` label must identify
exactly one ready, node-managed LunaFlux assignment on that placement.
Reassess co-location when the assignment changes. The image helper cannot
resize a live text service. The coexistence snapshot records memory only.
Measure text latency separately through the authorized signed controller.

## Archived packaging evidence, 2026-09-23

This section documents an earlier image. It does not authorize deployment
or qualify any current runtime.

Dedicated output: `/home/cluster-admin/h3-runtime-package.xlJNr5/output.oci.tar`.
Receipt: `/home/cluster-admin/h3-runtime-package.xlJNr5/output/package-receipt.json`.
Final image manifest:
`sha256:b0bb860f5d369ff7e89e1e36fb91d416b15cbaad7f5b689f812f099f3a86529c`.

Exactly four source files (225,277 bytes total) were captured. All passed
`python3 -m py_compile` without executing their imports. Review confirmed the
SM121 native CUDA FP8 activation quantizer binding, segment-wise SDPA fallback,
MP4 encoding offloaded from the API event loop, and bounded denoising progress.
The existing base archive was preserved. No H3 Deployment was changed and no
new inference or model transfer was started. This is packaging evidence only;
the derived image still requires physical runtime acceptance before rollout.

The archive was imported with `--no-unpack --platform linux/arm64` and pushed
to the existing internal registry. Push completed in 82.3 seconds (10.1 GiB,
approximately 125.4 MiB/s). A subsequent TLS-verified registry HEAD returned
HTTP 200 and the exact `docker-content-digest` above at
`moon/h3-runtime:20260923-patched`. The recorded identity was

```text
lunanexa-registry.lunanexa-registry.svc.cluster.local:5000/moon/h3-runtime@sha256:b0bb860f5d369ff7e89e1e36fb91d416b15cbaad7f5b689f812f099f3a86529c
```

This registry check does not imply any running H3 service was upgraded.
