# ExpMoney

**ExpMoney** is a **100% offline, single-device Android expense tracker** built with Flutter, local SQLite (`sqflite`), and Riverpod 3.x using Feature-First Clean Architecture.

It is engineered for zero-cloud personal finance: no backend server, no Firebase, no login/accounts, no analytics SDKs, and **zero `INTERNET` permissions** in release builds.

---

## Key Features

- **Primary Expense Categories:** Log, edit, filter, and delete expenses across **`Fixed`**, **`Fun`**, and **`Unexpected`** categories.
- **Monthly Budget Caps & Threshold Alerts:** Configure per-category spending caps and custom warning thresholds (`50%`–`100%`, defaulting to `80%`) for any `YYYY-MM` month, or copy caps from the previous month in one tap.
- **Real-Time Client-Side Analytics:**
  - Category totals, total monthly expenditure, and remaining balance computed deterministically in **integer minor units** (`int amountCents`, `cap_cents`) with zero floating-point drift.
  - Real-time status badges: `No cap`, `On track`, `Near cap`, `Cap reached`, and `Over cap`.
- **Light, Pure-Black Dark & System Themes:**
  - **Light Mode:** Coastal slate-blue (`#8BBBC9`) and mint-cream (`#E6EEE5`) palette on `#F3F7F6`.
  - **Dark Mode:** True AMOLED pure-black (`#000000`) background, navigation bar, and dark splash screen with `#101315` cards.
  - Persisted offline in SQLite (`app_settings` table) with a one-tap header toggle and a 3-way `System / Light / Dark` selector.
- **Offline Backup, Restore & Spreadsheet Export (Android SAF):**
  - **SQLite Database (`.db`):** Full snapshot export and integrity-checked restore (`PRAGMA wal_checkpoint(TRUNCATE)`, SQLite magic header check, `PRAGMA integrity_check`, table check, and atomic rollback protection) with a confirmation dialog.
  - **CSV (`.csv`):** Chronological UTF-8 RFC-4180 export and transactional import.
  - **Excel Workbook (`.xlsx`):** Multi-sheet export containing `Expenses` and `Monthly Summary` worksheets with formatted headers and currency cells.
- **Android 13–17 Ready & Hardened:** Adaptive icon (`mipmap-anydpi-v26`), Android 12+ dark/light splash screens, `android:allowBackup="false"`, zero storage permissions (Android Storage Access Framework), R8 shrinking, and 16 KB page-aligned native libraries.

---

## Architecture Overview

ExpMoney uses **Feature-First Clean Architecture** with strict inward dependencies:

```text
presentation/ ──► domain/ ◄── data/
       │                         │
       └──────► core/ ◄──────────┘
```

- **`lib/core/`** — Immutable constants (`AppConfig`), SQLite singleton/DDL/migrations (`AppDatabase`, `DatabaseSchema`, `DatabaseMigrations`), typed errors, Light/Dark themes (`AppTheme`), formatters, and shared Riverpod providers.
- **`lib/features/expenses/`** — Expense entities, repository contracts, SQLite local data source, dashboard, and add/edit form.
- **`lib/features/budgets/`** — Monthly budget caps, `BudgetCalculationService` (basis-point threshold math), alert banners, and cap settings UI.
- **`lib/features/backup/`** — Offline `.db`, `.csv`, and `.xlsx` export/import via `file_picker` (SAF) and `BackupController`.
- **`test/`** — Mirrors `lib/` using `sqflite_common_ffi` for real SQLite/migration testing and `mocktail` for provider/widget tests.

---

## SQLite Schema (Version 2)

| Table | Purpose | Key Constraints |
|---|---|---|
| `categories` | Seeded primary categories (`fixed`, `fun`, `unexpected`) | `id TEXT PRIMARY KEY`, `name UNIQUE`, soft-archive via `is_active` |
| `months` | Canonical `YYYY-MM` period anchor | `month_key TEXT PRIMARY KEY` with `GLOB` & month `1..12` check |
| `budgets` | Monthly per-category spending caps & warning basis points | `UNIQUE (month_key, category_id)`, `cap_cents >= 0`, `FK -> months, categories` |
| `expenses` | Logged transactions with timezone-immune `YYYY-MM-DD` dates | `amount_cents > 0`, non-empty `title`, indexed on `(month_key, expense_date)` and `(month_key, category_id)` |
| `app_settings` | Local key-value preferences (e.g., `theme_mode`) | Added via sequential `v1 -> v2` migration |

---

## Tech Stack

| Component | Package / Tool | Version |
|---|---|---|
| Framework | Flutter / Dart | `>=3.44.0` / `^3.10.0` (built on `3.47.9` / `3.13.7`) |
| State Management & DI | `flutter_riverpod` / `riverpod_annotation` | `^3.5.0` / `^4.0.8` |
| Local Database | `sqflite` + `path_provider` + `path` | `^2.4.6` / `^2.1.5` / `^1.9.1` |
| Formatting | `intl` | `^0.20.2` |
| File Picker (SAF) | `file_picker` | `^13.6.3` |
| CSV & Excel Export | `csv` / `excel` | `^8.0.2` / `^4.0.6` |
| Testing & Linting | `flutter_lints`, `riverpod_lint`, `mocktail`, `sqflite_common_ffi` | `^6.0.0`, `^3.1.3`, `^1.0.4`, `^2.4.8` |

---

## Getting Started & Commands

```bash
# 1. Install dependencies
flutter pub get

# 2. Generate Riverpod providers (*.g.dart)
dart run build_runner build

# 3. Verify formatting
dart format --output=none --set-exit-if-changed .

# 4. Run strict static analysis
flutter analyze

# 5. Run unit, SQLite FFI, backup, and widget tests
flutter test --reporter expanded

# 6. Build signed/release Android APK
flutter build apk --release
```

The release APK is generated at `build/app/outputs/flutter-apk/app-release.apk`.

---

## Git & Release Workflow

Every version (`X.Y.Z`) follows a strict branching and tagging process:

1. Sync `pubspec.yaml` `version: X.Y.Z+<build>` and verify `flutter analyze` and `flutter test`.
2. Create branch `Exp_Money_version_<X.Y.Z>` from `main`, commit changes, and push to `origin`.
3. Merge `Exp_Money_version_<X.Y.Z>` into `main` (`--no-ff`) and push `main` to `origin`.
4. Create an annotated release tag `v<X.Y.Z>` on `main` with a descriptive summary and push `v<X.Y.Z>`.

---

## Documentation Index

- **[AGENTS.md](AGENTS.md)** — Engineering rules and boundaries for AI coding agents.
- **[User Guide](docs/USER_GUIDE.md)** — End-user guide for expenses, budgets, alerts, and themes.
- **[Backup & Export Specification](docs/BACKUP_AND_EXPORT.md)** — Technical spec for `.db`, `.csv`, and `.xlsx` export/restore.
- **[Android Compatibility & Security](docs/ANDROID_COMPATIBILITY_AND_SECURITY.md)** — Android 13–17 behavior, permissions, 16 KB alignment, and R8 build notes.
- **[Architecture Guide](docs/ai-context/ARCHITECTURE.md)** — Clean Architecture layers and Riverpod reactive flow.
- **[Database Schema](docs/ai-context/DATABASE_SCHEMA.md)** — Exact SQLite DDL, pragmas, indexes, and query rules.
- **[Conventions & Extensibility](docs/ai-context/CONVENTIONS.md)** — Naming, error handling, testing, and adding categories safely.
