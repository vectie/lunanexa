# DGX Spark LunaFlux qualification

The namespace, service account and default-deny policy in
[runtime-qualification-prerequisites.yaml](runtime-qualification-prerequisites.yaml)
allow only a labelled qualification client to reach a matching pod over port
443. This file creates no runtime. Collect and review the
[physical evidence](../../docs/LUNAFLUX_RUNTIME_QUALIFICATION.md) for the
exact LunaFlux deployment. Use a verified, read-only model mount and the
[approved signed listener](../../docs/LUNAFLUX_NODE_ROUTE.md) with independent
policy, receipts and verification key. Keep candidate publication separate
from approval and use TLS. Runtime images, trust roots, credentials and
activation decisions belong to the deployment.

## Required cluster state

- DGX OS, driver and CUDA versions have been recorded from the real machine.
- The NVIDIA container runtime and Kubernetes device plugin expose
  `nvidia.com/gpu`.
- The selected node is ARM64 and is labelled `lunanexa.io/role=gpu`.
- `RuntimeClass/nvidia` exists, or the reviewed overlay removes
  `runtimeClassName` because NVIDIA is already the cluster default.
- The verified Hugging Face-format qualification directory exists at
  `/var/lib/lunanexa/qualification-models/sha256/DIGEST_HEX/model` on only the
  assigned DGX.
- Runtime images are ARM64, signed, scanned and pinned by complete SHA-256
  digests. Tags are not accepted.

Verify the platform before rendering:

```sh
kubectl get node DGX_NODE_NAME -o jsonpath='{.status.nodeInfo.architecture}{"\n"}'
kubectl get runtimeclass nvidia
kubectl describe node DGX_NODE_NAME | sed -n '/Capacity:/,/Allocatable:/p'
kubectl get node DGX_NODE_NAME --show-labels
```

## Promotion evidence

Record at least:

- DGX OS, kernel, ARM64 architecture, driver, CUDA and container-runtime
  versions;
- exact runtime image, model artifact and detached-signature digests;
- cold start, warm start, time to first token, p50/p95/p99 latency and tokens/s;
- context length, cache fraction, peak unified-memory pressure and power/thermal
  observations;
- concurrent saturation, OOM rejection, malformed input, cancellation, process
  restart and node drain results;
- the approved HTTPS runtime route and a successful LunaNexa streaming receipt.

Delete the qualification namespace after exporting evidence. Model-cache
removal remains owned by the LunaNexa assignment lifecycle, not this manifest:

```sh
kubectl delete namespace lunanexa-runtime-qualification
```
