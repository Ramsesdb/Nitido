# Nitido

Flutter app for personal finance in two currencies (USD/VES), Android first. Fork of
[Monekin](https://github.com/enrique-lozano/Monekin). People trust it with their money and data:
the worst bugs lose data, show wrong amounts or leak private data.

**The repository is public.** Never put real names, phones, emails, references or balances in code,
tests, docs or commits: invent them (`test/auto_import/no_personal_data_test.dart` checks).

## Layout

- `lib/app/<feature>/` screens; `lib/core/` database, models, services, shared widgets.
- `lib/core/database/`: Drift. Tables in `sql/initial/tables.drift`, migrations in
  `assets/sql/migrations/`, backups in `backup/`.
- `lib/core/services/`: sync with Firestore, auto-import, AI, rates, reminders.
- `android/app/src/main/kotlin/`: native capture of bank notifications.
- `connector/`: Cloudflare Worker (TypeScript) of "Connect with Claude" (`npm ci && npm test`).
- `docs/`: privacy policy and terms; `openspec/`: design decisions.

## Commands

Flutter 3.41.7 (the version of CI).

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs  # after changing the database or models
dart run slang                                            # after changing lib/i18n/json
dart format lib test
flutter analyze --no-fatal-infos
flutter test --no-pub
flutter run --flavor foss                                 # the flavor is required
```

Generated files (`*.g.dart`) are committed. CI runs format, analysis and tests.

## Money

- A stored rate is always "1 unit of the currency = X USD"; there are no rows for USD. Use
  `ExchangeRateService`, `ExchangeRateTable`, `RateRefreshService` and `addExchangeRate(...)`.
- Expenses are stored negative, incomes and transfers positive.

## Database and sync

- A schema change needs the next `vNN.sql`, `schemaVersion` in `app_db.dart`, and a test in
  `test/core/database/migrations_test.dart` that starts from the older versions.
- SQL triggers record what has to be synchronized: services do not push or delete in the cloud.
- What is only of one device (permissions, security, keys) is not synchronized: see
  `lib/core/services/firebase_sync/sync_tables.dart`.
- Code that replaces or deletes the database runs inside `AutoBackupService.instance.withoutBackups`.
- New enum values of the settings and app data go at the end.

## Privacy

- Accounts hidden by Hidden Mode must not reach the AI, the summaries or the notifications
  (`readAccountsForAi`).
- Passwords and codes of bank texts are never saved, and texts that mention them never go to the AI.
- AI is off by default and uses the key of the user. Do not add analytics.
- Report errors only through `Logger.recordError`, which removes user data.
- A change in what leaves the phone updates `docs/PRIVACY_POLICY.md`, `docs/data_safety.md` and
  the onboarding.

## Texts

Add visible texts to `lib/i18n/json/en.json` and `es.json` (the other languages fall back to
English). Those files are UTF-8 with BOM, two spaces and a final newline: keep it. Some `.dart`
files also start with a BOM.

## Tests

- Real database: `useAppDatabase()` (`test/support/app_database.dart`) or
  `useAppDatabaseInWidgets()` (`test/support/widgets.dart`).
- In widget tests, database and file work goes inside `tester.runAsync`.
- Hidden Mode: `enableHiddenMode()` (`test/support/hidden_mode.dart`), or `lock()` does nothing.
- Tests that trigger the capture or `resetApp` need `FakeListener()`
  (`test/auto_import/support/fake_listener.dart`).
- Every bug of data, money or privacy gets a test that fails without the fix. Do not weaken tests.

## Style

Simplest change that fixes the cause; reuse what exists and delete dead code. Short comments in
English, only when they add something. Conventional commits.
