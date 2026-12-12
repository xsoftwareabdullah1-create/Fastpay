# FastPay sandbox checkout architecture

Status: architecture specification only. The current FastPay app remains a demo prototype. This document does not activate a payment provider or enable real-money transactions.

## 1. Scope and safety boundary

- Sandbox/test environment only; every order must be marked `environment = SANDBOX`.
- Use provider-issued test credentials only, held by the server-side secret manager.
- Never accept or store UPI PINs, OTPs, card PINs, CVVs, bank passwords, or raw card details in FastPay.
- Use a provider-hosted checkout page so sensitive payment entry remains with the provider.
- Do not add production endpoints, production credentials, live-mode switches, or a client-controlled environment selector.
- No settlement, wallet balance, cash-out, or real transfer functionality is part of this work.

A real payment service would require an eligible adult/business operator, provider approval and onboarding, applicable KYC/compliance, security review, and operational support. This sandbox architecture is not production approval.

## 2. Selected integration pattern

Use a provider-neutral adapter behind the existing Java API. For the first implementation milestone, use a local sandbox simulator so the UI and order lifecycle can be tested without provider credentials. A provider-specific hosted-checkout adapter can be added later after an authorized account has sandbox access.

PayU Hosted Checkout is one possible future adapter because its official documentation describes a test endpoint and a server-side request/hash flow. Keep its details isolated in the adapter; do not expose merchant secrets to Flutter, browser JavaScript, or the mobile app.

## 3. High-level flow

```mermaid
flowchart TD
  A[FastPay Flutter or Web client] -->|POST create checkout| B[Java API]
  B --> C[Validate amount and create pending order]
  C --> D[PaymentProvider interface]
  D --> E[Sandbox simulator or approved provider test adapter]
  E -->|Hosted checkout URL or simulator URL| A
  A -->|Open checkout| E
  E -->|Signed test webhook| F[Java webhook endpoint]
  F --> G[Verify signature and deduplicate event]
  G --> H[Fetch/confirm provider status]
  H --> I[Update order state]
  A -->|GET order status| B
  B --> I
```

The browser/app return URL is only a navigation signal. It must never mark an order paid. The backend changes status only after verified server-to-server evidence (or the local simulator's controlled test event).

## 4. Java API contract

Base path: `/api/v1/checkout`.

### Create a sandbox checkout

`POST /api/v1/checkout/sessions`

Request:
```json
{
  "clientOrderId": "FP-DEMO-000123",
  "amountMinor": 12500,
  "currency": "INR",
  "description": "FastPay sandbox checkout"
}
```

Rules:
- Amount is an integer in paise; reject zero, negative, malformed, or out-of-policy amounts.
- Server creates its own immutable order ID and idempotency key.
- Server fixes environment to `SANDBOX`; ignore/reject any client-supplied environment or provider secret.
- Do not accept payment credentials or bank details in this request.

Response:
```json
{
  "orderId": "ord_sandbox_generated",
  "status": "PENDING",
  "environment": "SANDBOX",
  "checkoutUrl": "https://sandbox-checkout.example.invalid/session/example",
  "expiresAt": "2026-12-12T12:00:00Z"
}
```

The URL above is a schema example only, not a real endpoint.

### Read status

`GET /api/v1/checkout/sessions/{orderId}`

Return only the FastPay order ID, amount, currency, status, environment and timestamps. Never return provider secrets or raw provider payloads.

### Webhook

`POST /api/v1/checkout/webhooks/{provider}`

- Verify provider signature using the sandbox webhook secret on the server.
- Enforce timestamp/replay checks when supported by the provider.
- Persist provider event ID and reject duplicate processing (idempotency).
- Confirm status with the provider's server-side status API when supported.
- Return success only after the event is safely recorded.
- Redact secrets and personal data from logs.

## 5. Provider adapter boundary

Java interface responsibilities:

- `createCheckout(order)`: create a provider test session and return a hosted URL plus provider reference.
- `verifyWebhook(headers, body)`: authenticate a webhook using the sandbox secret.
- `parseEvent(body)`: map provider events to FastPay's internal event model.
- `fetchStatus(providerReference)`: query authoritative test status where supported.

Implementations:
1. `LocalSandboxProvider` — first milestone; deterministic success, failure, pending, cancel and expiry outcomes, all visibly labelled TEST.
2. `PayUHostedCheckoutSandboxAdapter` — optional future adapter, only after sandbox account access and current official API documentation have been reviewed.

The API chooses the adapter from server configuration. The client cannot select a provider or environment.

## 6. Order state machine

Allowed transitions:

- `CREATED -> PENDING`
- `PENDING -> SUCCEEDED | FAILED | CANCELLED | EXPIRED`
- A terminal state cannot be changed by a browser redirect.
- Duplicate webhook events must not duplicate a state transition.
- Conflicting or late events are recorded for review; do not silently rewrite a terminal result.

A displayed success receipt must clearly say “SANDBOX TEST — NO MONEY MOVED”.

## 7. Data model

Suggested tables for a future persistent test database:

- `checkout_orders`: internal order ID, client order ID, amount in paise, currency, environment, status, provider name, provider reference, idempotency key, created/updated/expiry timestamps.
- `checkout_events`: provider event ID, order ID, event type, signature-verified flag, received timestamp, processing result.
- `checkout_attempts`: order ID, attempt number, hosted session reference, outcome, created timestamp.

Store only references and minimal operational metadata. Do not store payment credentials or raw card/UPI data. Add unique constraints for internal order ID, client order ID per account, idempotency key, and provider event ID.

## 8. Client experience

1. User enters a sample amount and reviews the order.
2. FastPay requests a checkout session from the Java API.
3. Client opens the returned sandbox-hosted checkout URL.
4. Sandbox test result returns to FastPay.
5. FastPay displays “Checking test status…” and polls the Java API.
6. The verified backend status is shown with a clearly labelled test receipt.

The client must not display “Paid” merely because the return page says success.

## 9. Configuration and secrets

- `PAYMENT_ENV=SANDBOX` is server-only and must be validated at startup.
- `PAYMENT_PROVIDER=local-sandbox` for the first milestone.
- Future provider sandbox key/secret and webhook secret are stored in server secret storage, never in Git, app assets, browser bundles, logs, or API responses.
- Fail closed if configuration attempts to select a production endpoint or production credential.
- Use separate test and production credentials; this project intentionally does not implement production configuration.

## 10. Test plan

- Valid order creates one pending sandbox order.
- Invalid/negative/zero amount is rejected.
- Repeating the same idempotency key does not create another order.
- Success, failure, pending, cancellation and expiry outcomes are represented correctly.
- Forged webhook signature is rejected.
- Duplicate webhook event is processed once.
- Browser return URL cannot change order status.
- Provider timeout remains pending until authoritative status is checked or the order expires.
- No secret or sensitive payment data appears in client payloads or logs.
- Every screen, API response and receipt visibly identifies sandbox/test mode.

## 11. Implementation phases

1. Add this contract and the local sandbox simulator to the Java API.
2. Add the checkout-session and status endpoints with persistent test-order storage.
3. Connect the Flutter and web clients to the Java API; keep demo-only flows available.
4. Add webhook verification and replay/idempotency tests.
5. Only after an authorized organization obtains provider sandbox access, add that provider's test adapter and run its official test suite.

## Official references

- [PayU Hosted Checkout quick start](https://docs.payu.in/docs/payu-hosted-checkout-quick-start)
- [PayU Hosted Checkout test integration](https://docs.payu.in/docs/payu-hosted-checkout-test-integration)
- [Zoho Payments sandbox overview](https://www.zoho.com/in/payments/developerdocs/sandbox/)

Provider APIs, signature rules and sandbox behavior can change. Follow the selected provider's current official documentation when implementing its adapter.
