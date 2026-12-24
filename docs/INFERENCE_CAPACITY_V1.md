# Inference capacity v1

This private HTTP contract covers one execution instance. Use the same
authenticated origin and cache scope as inference. Do not expose either
endpoint at the public API. Unknown fields are additive. The engine never
sees an account, API key, billing identity, conversation text in telemetry,
or priority policy.

## GET /status

Return a current snapshot with `capacity_version: 1`. Counts are integers.
Use the local receipt time for freshness. Never add queued work a second time.

| Field | Meaning |
| --- | --- |
| active_lanes, max_lanes | Reserved physical sequences and configured width |
| queued_lanes | Occupied lanes waiting for prefill execution |
| active_decoders | Sequences in the decode phase |
| remaining_prefill_tokens | Outstanding prefill rows after actual restoration, including waiting work |
| prefill_tokens_per_second | Measured rate for this instance, null before measurement |
| kv_used_tokens, kv_capacity_tokens | Logical live sequence positions and total logical capacity, including paged backing. Not GPU bytes or retained idle archives |
| kv_reserved_tokens | Live prompt plus output ceilings used for admission |
| estimated_wait_ms | Approximate outstanding prefill time. Null when there is work but no rate |
| waiting_for_lane | Optional count of engine waiters, absent means zero |

## POST /v1/chat/estimate

Send the same model and chat body, bearer and optional opaque
`X-LunaFlux-Cache-Scope` as for generation. Return the status snapshot plus
`prompt_tokens`, `cached_tokens`, `uncached_tokens`, `user_tokens` and
`output_budget`. Count only a complete restorable checkpoint in the caller's
scope. Do not refresh its lease, admit a lane, touch GPU state or generate.
Estimates may change before execution. Errors use the same validation as chat.
Treat unavailable estimates as unknown cost. Never infer cache hits from
client assertions or a shared prompt cache key.

## Dispatch

The caller owns bounded fair waiting and cancellation. The worker retains
physical admission and chunk scheduling. A trusted relay can request
`X-LunaFlux-Admission: immediate` to avoid a second host queue. Return 503
before starting a reply if capacity is unavailable. Never replay a partially
started reply. On disconnect stop at the next safe paired execution boundary.
`X-LunaFlux-Session` is an optional scoped scheduling hint, independent of
cache identity. Omit it when the client supplies no reliable conversation ID.

## Optional prefix coordination

Only the authenticated private worker receives `X-LunaFlux-Template`.
`LUNANEXA_SHARED_PREFIXES` on the control container is a comma-separated
registry of `company/<digest>` or `public/<digest>`. The lowercase SHA-256
digest covers compact UTF-8 JSON `[model,system_text,ordered_tools]`.
Use an empty tool array for plain text. Keep object field ordering stable.
Company scope derives from the authorized organization on the private
grant. Register only reviewed static content, never individual prompts or
workspace data. A changed version needs a new digest. Removing the rule
excludes that scope and its dependent branches from future lookups.

The optional estimate field `cold_prefix` identifies a complete aligned
boundary by scoped token digest. While one publisher is active, peers
remain on the fair queue without consuming lanes. The private status field
`sealed_prefixes` reports published boundaries of active turns. Publication,
stream start or departure wakes dependents to estimate again under their
own grants. The original deadline and FIFO session position remain in
force. Neither internal identifier may appear in operator or customer
responses. A worker without these fields keeps ordinary capacity scheduling.

Only numeric cache totals leave the runtime. An optional operator-only
`release` object is read independently from the
[paired release supervisor](PAIRED_RUNTIME_RELEASE.md).
Reuse is token weighted.
The prefill saving estimate applies the recent microseconds per row to
reused input and excludes restore, queue and decode costs. The last SSE
data frame start is measured from enqueue. Per-node retention is a rounded
charge, separate from GPU positions, transient writes and file allocation.
