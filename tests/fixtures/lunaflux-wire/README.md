# LunaFlux HTTP captures

The native LunaNexa transport sent these requests to an ephemeral TCP
listener on 12 December 2026. Each unmodified request then went to the
native LunaFlux OpenAI listener on Linux with the worker_service_e2e
fixture and worker_echo. Each response contains the original HTTP headers
and SSE bytes. Preserve the mixed CRLF and LF line endings.

The fixture model is model-x. Its token alphabet uses control characters
and the fixed test bearer has no deployment authority. The producer
observed one admission, one completion, two prompt tokens for the two
single-turn cases, three for history and one generated token per case.
All three listeners drained. This exercises tokenization, scheduling and
transport with an echo worker. It provides no model-quality, CUDA, TLS or
production promotion evidence.

Run `moon test --target native runtimes/lunaflux_wire_wbtest.mbt`.
The consumer compares every outgoing byte except the ephemeral Host
header and feeds the exact recorded response bytes to its HTTP client.
No producer repository or deployment secrets are required.
