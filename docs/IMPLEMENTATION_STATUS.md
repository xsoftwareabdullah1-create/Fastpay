# FastPay implementation status

## Added
- TypeScript web app with JavaScript-driven navigation and local demo interactions.
- Java HTTP demo API with health, demo profile/activity, and simulation-only transfer response.
- Go internal health/status service.
- SQL schema and synthetic seed records.
- Python offline report over synthetic activity.
- C++ minor-unit formatting utility (not security/payment logic).
- Kotlin, Java, Swift, and Objective-C platform adapter scaffolds.

## Not production-ready
The Flutter app remains the primary mobile UI. Native platform files are integration scaffolds, not complete Android/iOS projects. The web client currently uses local demo data and is not yet wired to the Java API. Java and Go services are separate local modules. SQL is a schema/seed file, not a provisioned database. No deployment, provider integration, camera scanning, authentication, KYC, or real transfer is implemented.

## Safe demo boundary
Never enter real banking details, UPI PINs, card PINs, CVVs, OTPs, or bank passwords. All names, balances, and activity entries are fictional. Real payment products require eligible adult/business ownership, provider approval, compliant architecture, security review, and applicable legal checks.
