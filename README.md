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
