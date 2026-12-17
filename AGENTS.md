# AGENTS.md — ExpMoney Engineering Instructions

## Project Purpose & Architecture
ExpMoney is an **offline-first Android Personal Finance & Expense Tracker** built with Flutter, local SQLite, Firebase Authentication, and Cloud Firestore sync.
It manages total account balance, income sources & records, monthly budgets (overall + 9 expense categories: `Fixed`, `Fun`, `Unexpected`, `Food`, `Travel`, `Shopping`, `Bills`, `Education`, `Other`), receipt photo attachments, searchable activity, real-time analytics/reports, local `.db`/`.csv`/`.xlsx` backup & export, and per-user cloud sync.

- **Offline-First + Cloud Sync Invariant:** Local SQLite (`sqflite`) is the fast local source of truth; signed-in users authenticate via Firebase Auth (Email/Password + Google Sign-In) and sync `expenses`, `budgets`, `incomes`, and `income_sources` to Cloud Firestore (`INTERNET` permission enabled).

## Tech Stack
- **Framework:** Flutter (`>=3.44.0`) / Dart (`^3.10.0`)
- **State Management & DI:** Riverpod 3.x (`flutter_riverpod`, `riverpod_annotation`, `riverpod_generator`)
- **Local Persistence:** SQLite (`sqflite` + `path_provider` + `path`, `uuid`)
- **Auth & Cloud Sync:** `firebase_core`, `firebase_auth`, `cloud_firestore`, `google_sign_in` (`^7.x`)
- **Formatting & Local Export:** `intl`, `csv` (`^8.x`), `excel` (`^4.x`), `file_picker` (Android SAF)
- **Testing & Linting:** `flutter_lints`, `riverpod_lint`, `mocktail`, `sqflite_common_ffi`

## Required Commands
Run from repository root after edits:
- Install dependencies: `flutter pub get`
- Regenerate Riverpod providers: `dart run build_runner build`
- Format code: `dart format --output=none --set-exit-if-changed .`
- Static analysis: `flutter analyze`
- Run unit & DB tests: `flutter test`
- Build release APK: `flutter build apk --release`

## Git & Release Workflow
For every release/version (`X.Y.Z`):
1. Sync `pubspec.yaml` `version: X.Y.Z+<build>` and verify `flutter analyze` + `flutter test`.
2. Create or checkout branch `Exp_Money_version_<X.Y.Z>` from `main`, commit changes, and push to `origin`.
3. Merge `Exp_Money_version_<X.Y.Z>` into `main` (`--no-ff`) and push `main` to `origin`.
4. Create an annotated tag `v<X.Y.Z>` with release description on `main` and push the tag (`git push origin v<X.Y.Z>`).

## Directory Map
- `lib/core/` — App constants (`app_config.dart`), Firebase bootstrap (`firebase/`), SQLite singleton/schema/migrations (`database/`), errors, theme, formatters
- `lib/features/auth/` — Email/Password & Google Sign-In, auth gate, account state (`data/`, `domain/`, `presentation/`)
- `lib/features/expenses/` — Expense logging CRUD, local receipt image attachments (`receipt_path`), and unified Activity search (`data/`, `domain/`, `presentation/`)
- `lib/features/income/` — Income sources & income record CRUD across `Salary`, `Business`, `Freelance`, `Investment`, `Rental`, `Gift`, `Other` (`data/`, `domain/`, `presentation/`)
- `lib/features/budgets/` — Overall monthly & category caps, real-time calculation service, threshold alerts, and Planned vs Actual comparison (`data/`, `domain/`, `presentation/`)
- `lib/features/analytics/` — Dashboard KPIs, Cashflow bars, Category Donut, Monthly/Yearly financial summaries (`domain/`, `presentation/`)
- `lib/features/sync/` — Offline-first SQLite <-> Cloud Firestore bi-directional sync (`data/`, `domain/`, `presentation/`)
- `lib/features/backup/` — Local `.db`, `.csv`, and `.xlsx` export/import via SAF (`data/`, `domain/`, `presentation/`)
- `test/` — Mirrors `lib/`; uses `sqflite_common_ffi` for SQLite repository tests and `mocktail` for Firebase/widget tests
- `docs/ai-context/` — Authoritative architecture, schema, and coding conventions

## Coding Boundaries

### Always Do
- Store and compute all currency values as **integer minor units** (`int amountCents`, `cap_cents`); format via `CurrencyFormatter` only in `presentation/`.
- Use canonical `YYYY-MM` (`month_key`) and `YYYY-MM-DD` (`expense_date`) strings for month/day queries.
- Execute multi-statement writes (and parent `months` auto-creation) inside `db.transaction(...)`.
- Maintain UUID `sync_id`, `user_id`, `sync_status`, `is_deleted`, and `updated_at_ms` for Last-Write-Wins Firestore sync.
- Validate imported `.db` backups (magic header, `PRAGMA integrity_check`, expected tables) and run `AppDatabase.checkpointAndClose()` before file operations.
- Run `flutter analyze` and `flutter test` after every code change.

### Never Do
- NEVER use `double` or SQLite `REAL` for money or threshold calculations.
- NEVER import `sqflite`, `firebase_*`, `cloud_firestore`, `data/`, or SQL strings inside `domain/` or `presentation/`.
- NEVER run raw string-interpolated SQL; always use `?` positional arguments.
- NEVER edit an already-shipped migration step in `DatabaseMigrations`; increment `AppConfig.databaseVersion` and add a new sequential case instead.
- NEVER declare `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE`, or `MANAGE_EXTERNAL_STORAGE`; use `file_picker` with `bytes` via Android SAF.
- NEVER hardcode real private API keys or commit sensitive Firebase admin secrets; keep client config via `google-services.json` / `firebase_options.dart`.

## Deep-Dive Context Files
1. [Architecture & Riverpod Flow](docs/ai-context/ARCHITECTURE.md)
2. [SQLite Schema & Query Rules](docs/ai-context/DATABASE_SCHEMA.md)
3. [Conventions, Testing & Extensibility](docs/ai-context/CONVENTIONS.md)
4. [Firebase & Auth Setup Guide](docs/FIREBASE_SETUP.md)
