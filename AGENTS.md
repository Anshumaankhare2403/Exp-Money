# AGENTS.md — ExpMoney Engineering Instructions

## Project Purpose & Constraints
ExpMoney is a **100% offline, single-device Android Expense Tracker** built with Flutter and local SQLite.
It manages monthly budgets and expenses across three primary categories (`Fixed`, `Fun`, `Unexpected`) with real-time totals, remaining balance, threshold alerts, and local `.db`/`.csv` backup & restore.

- **Strict Offline Invariant:** No backend, no Firebase, no cloud sync, no auth/login, and **zero `INTERNET` permission** in release builds.

## Tech Stack
- **Framework:** Flutter (`>=3.44.0`) / Dart (`^3.10.0`)
- **State Management & DI:** Riverpod 3.x (`flutter_riverpod`, `riverpod_annotation`, `riverpod_generator`)
- **Persistence:** SQLite (`sqflite` + `path_provider` + `path`)
- **Formatting & Local Backup:** `intl`, `csv` (`^8.x`), `file_picker` (Android SAF)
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
- `lib/core/` — App constants (`app_config.dart`), SQLite singleton/schema/migrations (`database/`), errors, theme, formatters
- `lib/features/expenses/` — Expense logging CRUD (`data/`, `domain/`, `presentation/`)
- `lib/features/budgets/` — Monthly category caps, real-time calculation service, threshold alerts (`data/`, `domain/`, `presentation/`)
- `lib/features/backup/` — Local `.db` and `.csv` export/import via SAF (`data/`, `domain/`, `presentation/`)
- `test/` — Mirrors `lib/`; uses `sqflite_common_ffi` for SQLite repository tests
- `docs/ai-context/` — Authoritative architecture, schema, and coding conventions

## Coding Boundaries

### Always Do
- Store and compute all currency values as **integer minor units** (`int amountCents`, `cap_cents`); format via `CurrencyFormatter` only in `presentation/`.
- Use canonical `YYYY-MM` (`month_key`) and `YYYY-MM-DD` (`expense_date`) strings for month/day queries.
- Execute multi-statement writes (and parent `months` auto-creation) inside `db.transaction(...)`.
- Validate imported `.db` backups (magic header, `PRAGMA integrity_check`, expected tables) and run `AppDatabase.checkpointAndClose()` before file operations.
- Run `flutter analyze` and `flutter test` after every code change.

### Never Do
- NEVER add `http`, `dio`, `firebase_*`, analytics SDKs, or `<uses-permission android:name="android.permission.INTERNET" />` to `android/app/src/main/AndroidManifest.xml`.
- NEVER use `double` or SQLite `REAL` for money or threshold calculations.
- NEVER import `sqflite`, `data/`, or SQL strings inside `domain/` or `presentation/`.
- NEVER run raw string-interpolated SQL; always use `?` positional arguments.
- NEVER edit an already-shipped migration step in `DatabaseMigrations`; increment `AppConfig.databaseVersion` and add a new sequential case instead.
- NEVER declare `READ_EXTERNAL_STORAGE`, `WRITE_EXTERNAL_STORAGE`, or `MANAGE_EXTERNAL_STORAGE`; use `file_picker` with `bytes` via Android SAF.

## Deep-Dive Context Files
Read the relevant file in `docs/ai-context/` before modifying architecture, SQL, or features:
1. [Architecture & Riverpod Flow](docs/ai-context/ARCHITECTURE.md)
2. [SQLite Schema & Query Rules](docs/ai-context/DATABASE_SCHEMA.md)
3. [Conventions, Testing & Extensibility](docs/ai-context/CONVENTIONS.md)
