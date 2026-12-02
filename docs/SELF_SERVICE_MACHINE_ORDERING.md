# Self-service organization and machine ordering

This is the customer-facing path for a person who has no corporate system and
wants to buy machine-backed capacity before deploying or using a model.

## Customer journey

The enterprise portal deliberately presents six meaningful stages:

1. **Sign in or create an account.** The production identity gateway redirects
   to either the platform's public-sign-up-capable OIDC provider or an approved
   enterprise IdP. LunaNexa never receives the password. First sign-in creates
   an account and, when enabled, a bounded shared-MaaS trial.
2. **Create or join a customer.** Create an `Individual` or `Company` legal
   customer record, or accept an email-bound invitation. The creator receives
   organization-owner portal roles and a default project. If the account belongs
   to more than one customer, select one explicitly. If a membership disappears
   while the user waits for company approval, the portal drops the old company
   state and returns to company selection.
3. **Complete verification and terms.** Follow the external identity-verification
   action when required. If the company exists but its verification request was
   not queued, an administrator or legal signer can select **Retry verification**
   for that company. The retry reuses the original verification identity. It
   leaves the company profile, membership and project intact. A legal signer
   reviews the immutable machine terms and records clickwrap acceptance, or uses
   an already executed negotiated agreement.
4. **Choose service and capacity.** Select Shared MaaS, Dedicated MaaS, or Bare
   GPU. Machine offers show only commercial SKU, region, accelerator class/count,
   duration, price and live availability. Customers never choose a node or GPU ID.
5. **Review quote and pay.** LunaNexa derives organization, tenant, project and
   purchaser from the authenticated membership, signs a 15-minute quote, creates
   the order, and sends the browser to the external checkout. No capacity is
   allocated before a valid exact-amount payment callback.
   New bare-machine quotes, checkout creation and expired-link renewal require a
   configured SSH issuer adapter with current signed readiness evidence. An
   already queued or live checkout can continue during an issuer outage.
6. **Provision and use.** A dedicated endpoint becomes a managed model deployment
   and exposes its canonical `/v1/workloads` path. Its one-time API key is durably
   bound to the paid order, model, project, expiry and selected deployment; an
   adapter that cannot enforce node-directed routing fails closed. A bare machine
   becomes an exclusive-node lease and appears in the existing secure SSH/WebIDE
   credential handoff. The purchaser selects the ordering company and can
   redeem the handoff after delivery and issuer dispatch. The order page can be
   safely reloaded and resumes provider actions and lifecycle state.
   Cancellation or failure displays compensation and
   refund progress.

The shared MaaS trial and API-key flow is separate from paid machine orders.
Ordering hardware does not bypass model approval, runtime readiness, access
revocation, sanitization, budget or release gates.

## Roles and privacy

- `OrganizationAdmin` and `LegalSigner` can see legal verification actions.
- `BillingViewer` can see legal/billing details but cannot operate verification.
- `Developer` sees only the organization summary and membership, never company
  registration numbers, tax identifiers, addresses or billing contacts.
- `LeaseRequester` may quote and order capacity.
- Every organization-scoped request uses `X-LunaNexa-Organization`; ambiguous
  membership fails closed.
- Customer API bodies reject tenant, organization, node, device and placement
  authority. Customer responses omit physical topology.

## Operator prerequisites

Before exposing the journey, an operator must:

1. deploy the PostgreSQL production profile and leader fencing;
2. deploy an approved OIDC gateway and either the LunaNexa-operated public
   identity profile in [`PLATFORM_IDENTITY.md`](PLATFORM_IDENTITY.md) or an
   approved enterprise federation;
3. configure identity-verification, payment and signature adapters, callback
   trust, action origins and durable outbox polling;
4. publish exactly one current `ReadyTemplate` whose `agreement_type` is
   `machine-self-service` and whose immutable `document_uri` is HTTPS or `/docs/`;
5. label eligible heartbeat inventory with trusted `lunanexa.io/region` values;
6. create active `BareMachine` and/or `DedicatedEndpoint` SKUs through
   `POST /v1/machine-commerce/operator/offerings`, using positive prices,
   supported duration bounds and approved dedicated model-template references;
7. keep the machine-commerce signing secret independent and at least 32 bytes;
8. pass the real-provider, object-storage, browser and physical-cluster release
   evidence gates.

Bare-machine ordering also needs the independent SSH issuer adapter and its
signed readiness evidence. Existing order history, payment callbacks,
cancellation and cleanup remain available during an issuer outage.

An offering's `capacity_total` is only a commercial ceiling. Customer-visible
availability is the lower of that ceiling and fresh, healthy, SKU-compatible
heartbeat inventory after existing exclusive leases and dedicated reservations.
A missing or incorrect region label therefore fails closed.

For the DGX Spark bare-machine catalog, the approved daily price is **CNY 49
per machine per whole day**. Set `unit_price` to 4900 minor units,
`price_unit_seconds` and `billing_quantum_seconds` to 86400, and the minimum
duration to at least 86400 seconds. A seven-day self-service quote is CNY 343;
the separately approved undertaking route retains its CNY 322 weekly tier and
operator approval. Legacy offers with no `price_unit_seconds` remain per-second
for historical decoding, but must not be left active in the DGX Spark catalog.
When changing an offer, issue a new generation; a quote signed under the old
price cannot become an order after repricing.

`PaymentRefund` is an explicit provider request. Operators and adapters must not
reinterpret it as a new checkout. Capacity remains reserved until the signed
`Refunded` callback completes compensation, preventing unpaid reuse or a false
refund claim.
The authorized provider outbox supplies `original_checkout_ref` for machine
refunds with a matching settled checkout. The value is the provider-facing
`external_ref` of the original `Payment`. Refund idempotency uses the refund's
own `external_ref`. Customer and operator projections do not include the
checkout link.

Cancelling an unpaid order closes checkout creation and renewal. A provider
may still confirm a payment already in flight. An authenticated settlement
matching the order's original amount enters cancellation with a full refund
pending. It reserves no capacity. The order returns to Cancelled after the
provider confirms the refund.

## APIs

Customer APIs:

- `GET/POST /v1/portal/self/organizations`
- `POST /v1/portal/self/organizations:retry-verification` with an authenticated
  enterprise session, explicit `X-LunaNexa-Organization` and an empty body.
  Returns the current company projection. An existing provider record or a
  company already reviewed returns that projection without another dispatch.
- `POST /v1/portal/self/invitations:accept`
- `GET /v1/portal/self/machine-offerings`
- `GET /v1/portal/self/machine-terms`
- `POST /v1/portal/self/machine-terms/accept`
- `POST /v1/portal/self/machine-quotes`
- `GET/POST /v1/portal/self/machine-orders`
- `GET /v1/portal/self/machine-orders/{id}/access`
- `POST /v1/portal/self/machine-orders/{id}/access-key`
- `POST /v1/portal/self/machine-orders/{id}/cancel`
- `POST /v1/portal/self/machine-orders/{id}/terminate`

Operator APIs:

- `GET /v1/machine-commerce/operator/snapshot`
- `POST /v1/machine-commerce/operator/offerings`
- `POST /v1/commercial/agreement-templates`
- the existing template-state transition route used to promote the reviewed
  machine agreement to `ReadyTemplate`.

All payment, refund and verification completion events enter through the signed
commercial provider callback. Repository tests prove state-machine behavior;
they do not replace real provider or hardware acceptance evidence.
