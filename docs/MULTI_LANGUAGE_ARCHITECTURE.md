# FastPay multi-language architecture

## Goal

FastPay uses the requested languages where they have a real platform or service role. It is a modular project, not one application duplicated in eleven languages. The current Flutter application remains the first runnable client. The additional platform clients and services are staged as separate modules and are not considered integrated until their builds and contract tests pass.

## Language ownership

| Area | Language | Responsibility |
|---|---|---|
| Cross-platform mobile UI | Dart (Flutter) | Shared Android/iOS screens, navigation, accessibility and localization |
| Android native platform layer | Kotlin | Android lifecycle, platform channels and OS integrations |
| Android Java interoperability | Java | Java-only SDK adapters and compatibility with Java libraries |
| iOS native platform layer | Swift | iOS lifecycle, platform channels and OS integrations |
| iOS Objective-C interoperability | Objective-C | Existing Objective-C SDK / framework adapters |
| Web client | JavaScript | Browser-side interactions and progressive enhancement |
| Web client | TypeScript | Typed web application, API contracts and UI state |
| Backend API | Java | Typed application API and domain orchestration (initially mock/demo endpoints) |
| Backend service | Go | Small, independently deployable internal services and health/observability endpoints |
| Native utilities | C++ | Optional performance-sensitive, non-security-critical native utilities |
| Data / ML | Python | Offline analysis and synthetic-data experiments; never authorizes or executes payments |
| Data storage | SQL | Relational schema, migrations and audit/event records for synthetic demo data |

## Proposed repository layout

```text
lib/                         Flutter / Dart mobile application (existing)
web/                         JavaScript + TypeScript web client
platform/
  android-kotlin/             Kotlin Android integration module
  android-java/               Java SDK compatibility module
  ios-swift/                  Swift iOS integration module
  ios-objc/                   Objective-C interoperability module
services/
  api-java/                   Java API service
  internal-go/                Go internal service
native/cpp/                   C++ native utility library
data/
  python/                     Python offline analysis tools
  sql/                        SQL migrations and demo schema
docs/
  MULTI_LANGUAGE_ARCHITECTURE.md
```

## Integration rules

1. Clients call documented, versioned HTTP APIs; clients do not connect directly to databases.
2. OpenAPI is the API contract source of truth. Generate or validate typed client models from that contract rather than maintaining divergent request shapes.
3. Flutter remains the first mobile UI. Native Kotlin/Java and Swift/Objective-C modules are platform adapters, not competing copies of the same screen.
4. JavaScript is for browser behavior; TypeScript owns the typed web application source. Avoid maintaining two independent web implementations.
5. Go services communicate through documented internal HTTP/gRPC contracts. Keep the first version small; do not split services without a real need.
6. C++ is optional and only for measured performance needs. Do not implement custom cryptography, PIN handling or payment authorization in C++.
7. Python jobs use synthetic or properly anonymized datasets for offline analysis. ML output is advisory only and cannot approve, reject or initiate financial activity.
8. SQL changes are versioned migrations. No client-side database credentials.

## Safety and release boundary

The repository is currently a UI prototype. New service modules start with local/demo behavior only. No real account onboarding, stored financial credentials, bank connectivity, wallet balance, money movement, QR payment execution or live payment-provider credentials are part of this milestone. Never collect/store UPI PINs, card PINs, CVV, OTPs or banking passwords. Any future regulated payment feature requires an eligible adult/business operator, provider approval, compliant backend controls, security review and legal/compliance review before implementation.

## Build and verification policy

A module is not marked complete because its folder or starter file exists. Each module must declare its toolchain, build command, automated tests and integration contract. The repository's CI must build/test each enabled module before release. Until platform projects and CI jobs are added and pass, the additional language modules are architecture targets, not working integrations.

## Delivery sequence

1. Keep the existing Flutter/Dart client stable and finish its safe demo account/profile/scanner/security UX.
2. Add the TypeScript web client against a shared API contract.
3. Add Java API demo service and SQL migrations for synthetic records.
4. Add Go internal service and contract tests.
5. Add Android Kotlin/Java and iOS Swift/Objective-C platform adapters when the native platform projects exist.
6. Add C++ utilities only if profiling justifies them; add Python offline analytics with synthetic datasets.
7. Add CI jobs and integration tests for every module before calling the stack complete.
