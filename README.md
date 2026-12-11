# FastPay

FastPay is a Flutter + Dart fintech app concept with a distinct Money Lab experience for everyday money skills.

## Current features
- Material 3 dashboard, animated demo wallet card, sample activity and rewards
- Send-money flow preview only; no transfer is executed
- Money Lab with practice budget and interactive learning missions
- Light/dark theme preference persisted locally
- Selected language preference persisted locally
- Locale selection and RTL text direction for Urdu and Arabic

## Localization status
The locale foundation is in place, but visible app strings are not yet fully translated. Number/date formatting, plural rules, translated accessibility labels, font fallback and RTL layout review remain release blockers.

## Run
```bash
flutter pub get
flutter run
```

## Security and release status
This is **not yet a production payment app**. It has no real authentication, backend, transaction database, payment provider integration or completed Android platform project in the repository. Do not use it to store credentials or real financial information.

See [Security and release plan](docs/SECURITY_AND_RELEASE.md) for the security baseline and remaining release gates.

Never collect or store UPI PINs, card PINs, CVV, OTPs or banking passwords. Real payment authorization must use an authorized provider's approved flow, with server-side verification and appropriate legal/compliance review. Provider account eligibility requirements must not be bypassed.

## Multi-language roadmap

FastPay's target architecture assigns Dart/Flutter to the shared mobile UI; Kotlin and Java to Android adapters; Swift and Objective-C to iOS adapters; JavaScript and TypeScript to the web client; Java and Go to backend services; C++ to optional native utilities; Python to offline data/ML experiments; and SQL to versioned relational migrations.

Initial foundations now exist: the TypeScript/JavaScript web demo is connected to the Java demo API for sample profile/activity and simulation-only transfer responses. The web client falls back to local synthetic data if the API is offline. Go, SQL, Python and C++ modules are present; Kotlin/Java/Swift/Objective-C files are adapter scaffolds, not complete native platform integrations. The Flutter app is not yet connected to the API and nothing is deployed. See [implementation status](docs/IMPLEMENTATION_STATUS.md) and [multi-language architecture](docs/MULTI_LANGUAGE_ARCHITECTURE.md).
