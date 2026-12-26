# Nitido

Fork of [Monekin](https://github.com/enrique-lozano/Monekin) adapted for personal use in Venezuela.
Adds multi-currency (USD/VES) support, BCV/paralelo rate tracking, auto-import from bank notifications,
and AI-assisted transaction entry on top of the original Monekin base.

Licensed under AGPL-3.0 (inherited from Monekin).

## Features

- Multi-account, multi-currency tracking (USD + VES with daily-changing rates)
- Per-transaction exchange rate audit (BCV / paralelo / manual)
- Income breakdown by source (tags + categories)
- Budgets, savings goals, debts and recurring transactions
- Reports and statistics with fl_chart
- Auto-import of bank movements. Banco de Venezuela (app and SMS notifications) and Binance
  (read-only API) have their own parsers; the other banks need the AI reading. Nothing is
  recorded until you confirm it
- Catch up: confirm many at once (and undo it), the category learned for each merchant, and the
  Binance P2P operation joined with its bank transfer
- "Paste from AI": bring in the movements that another AI wrote, and copy a summary of your
  accounts to ask it about them
- "Connect with Claude": Claude proposes movements through a small server of your own, see
  [`connector/`](connector/README.md)
- AI chat, receipt OCR (Google ML Kit), bank statement import from a photo or PDF, voice input
  (all optional, with your own API key)
- CSV import and export
- Automatic backups in a folder of the phone (ZIP with photos, not encrypted)
- Optional reminders of the payments that are due and of the movements left to review (no names
  or amounts)
- Private mode (blurred amounts), Hidden mode (a PIN hides the savings accounts) and app lock
- Local-first SQLite via Drift ORM; optional Firebase sync (Auth + Firestore)
- Android (iOS / Web / Windows: partial or planned)

See [`docs/PRIVACY_POLICY.md`](docs/PRIVACY_POLICY.md) for what leaves the phone.

## Stack

Flutter 3.41.7, Dart, Drift ORM (SQLite), fl_chart, slang (i18n), Google ML Kit
(text recognition), Firebase Auth + Firestore + Crashlytics (optional), google_sign_in,
rxdart, file_picker, csv, image_picker.

## Build

Needs Flutter 3.41.7 (the version of CI) and the Android SDK.

```bash
flutter pub get
flutter run --flavor foss                                  # debug, on a device or emulator
flutter build apk --release --flavor play --split-per-abi --target-platform android-arm64
```

- `--flavor` is required: `foss` and `play` are the two Android flavors (today they build the same app).
- `android/app/google-services.json` (your Firebase project) is optional. Without it the app works
  offline, with no account and no crash reports.
- A release build needs signing keys, see [`android/README.md`](android/README.md).
- Generated files are committed. Run `dart run build_runner build --delete-conflicting-outputs`
  after changing the database or the models, and `dart run slang` after changing `lib/i18n/json`.

## Dev notes

**Venezuela seeder** — `lib/core/database/utils/personal_ve_seeders.dart` contains
`PersonalVESeeder`, which creates the accounts of the banks chosen in the onboarding and some
tags. It does nothing when there are accounts already. The onboarding and "More" call it; do
not call it in automated tests.

**Firebase sync** — signing in is optional, and without a session nothing is uploaded.
With a session, the data is always synchronized with `users/{uid}` in Firestore (see
`lib/core/services/firebase_sync_service.dart`), except the receipts, the API keys, the PIN
and the settings that only make sense in one device. To test it, supply your own Firebase
project config and deploy `firestore.rules` with `firebase deploy --only firestore:rules`.

**Auto-import profiles** — Bank parsing profiles live in
`lib/core/services/auto_import/profiles/` and implement `BankProfile`; the supported banks are in
`supported_banks.dart`. On Xiaomi / HyperOS, toggle the notification access off and on again after
each `flutter run`.

**trackedSince / Fresh Start** — Accounts have a nullable `trackedSince` field. When
set, statistics exclude transactions before that date, allowing a clean slate without
deleting history.

## Development

### Pre-commit checks (run locally before pushing)

Before pushing changes, run the same three checks that CI runs:

```bash
dart format --set-exit-if-changed lib/ test/
flutter analyze --no-fatal-infos
flutter test --no-pub
```

CI runs these on every pull request to `main` and on every push to `main` or `claude/**`.

## License

AGPL-3.0 (inherited from Monekin upstream).
