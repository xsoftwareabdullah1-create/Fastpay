# FastPay

FastPay is a Flutter + Dart fintech app concept with its own identity: **payments UI plus a friendly Money Lab for everyday money skills**.

## Product identity

FastPay should not be a visual clone of another wallet. Its signature experience is **Money Lab**: short, positive challenges that help people practise planning, comparing prices, setting a practice budget and building thoughtful money habits.

## Current app experience

- Material 3 dashboard with animated demo wallet card
- Send-money flow preview with sample contacts (no transfer occurs)
- Activity timeline and sample transactions
- Rewards showcase
- **Money Lab**: adjustable practice budget and interactive money-skills missions
- Light and dark themes
- Language selection UI (translation and right-to-left support are not complete yet)

## Run locally

```bash
flutter pub get
flutter run
```

## Important release status

This repository is currently a **UI/product prototype**, not a payment service. All balances, contacts, transactions and amounts are sample data. It does not process payments, connect to UPI, banks or cards, access contacts, or create real payment QR codes.

Before a public Play Store release, the project still needs:
- Real localization with translated strings, plural rules and RTL layouts
- Persistent storage, privacy controls and secure authentication
- Accessibility, small-screen and low-end-device testing
- Automated tests and a successful Android release build
- A properly authorized payment-provider integration and required legal/compliance review before any real-money feature is enabled

Never collect or store UPI PINs, card PINs, passwords or banking credentials in the app. Payment authorization must be handled by the authorized provider's approved flow.
