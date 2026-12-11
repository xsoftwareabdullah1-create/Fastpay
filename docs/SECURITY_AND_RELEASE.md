# FastPay security and Play Store release plan

## Current implementation status

This repository is still a prototype. The current app does not authenticate users, persist transactions, connect to a bank, or execute payments. The only persistence added so far is for non-sensitive UI preferences (theme and language) using SharedPreferences. The language picker selects a locale and applies RTL direction for Urdu and Arabic; translated screen strings are not yet implemented.

## Security principles

1. Never request, store, log, or transmit a UPI PIN, card PIN, CVV, OTP, banking password, or full card credentials.
2. Never treat a client-side success screen as proof of payment. A trusted server must verify provider-signed webhooks and reconcile transaction status.
3. Use an authorized payment provider's approved SDK/hosted flow. Do not build a homemade UPI/card credential form or payment switch.
4. Keep provider secrets and signing keys on a server-side secret manager. Never ship them in Dart code, assets, APK resources, or Git.
5. Use TLS for all network traffic. Reject cleartext HTTP in release builds and configure Android Network Security Config deliberately.
6. Use short-lived, scoped access tokens. Store refresh credentials only in platform-protected storage, rotate them, revoke sessions, and never store them in SharedPreferences.
7. Enforce authorization, idempotency, amount/currency validation, rate limits, replay protection and audit trails on the server.
8. Minimize personal data. Ask for permissions only when a feature needs them; provide clear privacy disclosures, retention and account deletion flows.
9. Avoid exposing sensitive transaction details in notifications, logs, analytics, screenshots, clipboard, or crash reports.
10. Add dependency scanning, secret scanning, signed release artifacts, reproducible CI and independent security review before launch.

## Authentication work still required

Implement authentication only with a trusted backend or identity provider. The client must not decide account identity or authorization. Add verified email/phone flows only where legally and operationally appropriate, rate limiting, abuse protection, session revocation, account recovery, and server-side authorization. Never create a local-only password system and describe it as secure production authentication.

## Android hardening checklist

- Generate a complete Flutter Android project using a current stable Flutter SDK.
- Set a supported minimum SDK and target the current Google Play target API requirement.
- Set `android:allowBackup="false"` unless a reviewed encrypted backup design exists.
- Set `android:usesCleartextTraffic="false"` and use a restrictive Network Security Config.
- Ensure exported components are minimized and protected; review intent filters and deep links.
- Do not request SMS, contacts, call log, accessibility, overlay, or location permissions without a clear feature need.
- Use Android Keystore-backed storage for app secrets; do not put secrets in preferences.
- Add biometric unlock only as a local convenience gate, never as a substitute for server-side authentication or provider payment authorization.
- Review screenshot/recents exposure for sensitive screens and redact notifications.
- Sign the release with a protected upload key; keep signing credentials outside the repository and CI logs.

## Localization and accessibility

- Complete real translations for every visible string, errors, validation messages, notifications and accessibility labels.
- Add locale-specific number/date/currency formatting, plural rules, font fallback and RTL layout testing.
- Test screen readers, text scaling, contrast, touch target sizes, keyboard navigation and reduced motion.

## Release gates

Do not publish as a working payment app until the Android build, tests, privacy disclosures, provider integration, compliance review, incident response plan and independent security review are complete. Real payment services require the account holder/operator to meet the provider's age, identity, business and regulatory requirements. A minor should work with a parent/guardian and qualified adult operator; do not bypass provider eligibility checks.
