# ExpMoney

**ExpMoney** is an **offline-first Android expense tracker** built with Flutter, local SQLite (`sqflite`), Riverpod 3.x, **Firebase Authentication**, and **Cloud Firestore sync** using Feature-First Clean Architecture.

Local SQLite remains the primary fast offline store on your device so logging, budgeting, and exports work instantly with or without connectivity, while signed-in users authenticate via **Email/Password** or **Google Sign-In** and sync data across devices.

---

## Key Features

- **Firebase Authentication (`Email/Password` & `Google Sign-In`):** Sign in, create accounts, reset passwords, or continue in local SQLite mode until `google-services.json` is configured.
- **Offline-First Cloud Firestore Sync:** Local writes commit immediately to SQLite with UUID `sync_id` and soft-delete tombstones, syncing bi-directionally with `users/{uid}/expenses` and `users/{uid}/budgets` using Last-Write-Wins (`updated_at_ms`).
- **Primary Expense Categories:** Log, edit, filter, and delete expenses across **`Fixed`**, **`Fun`**, and **`Unexpected`**.
- **Monthly Budget Caps & Threshold Alerts:** Configure per-category spending caps and custom warning thresholds (`50%`–`100%`, defaulting to `80%`) for any `YYYY-MM` period, or copy caps from the previous month.
- **Real-Time Client-Side Analytics:** Category totals, monthly expenditure, and remaining balance computed deterministically in **integer minor units** (`int amountCents`, `cap_cents`).
- **Light, Pure-Black Dark & System Themes:** Coastal slate-blue (`#8BBBC9`) & mint-cream (`#E6EEE5`) Light Mode, true AMOLED pure-black (`#000000`) Dark Mode, persisted in SQLite (`app_settings`).
- **Local Export & Backup (`.db`, `.csv`, `.xlsx`):** Export/restore SQLite `.db`, round-trip `.csv`, and export multi-sheet `.xlsx` Excel workbooks (`Expenses` + `Monthly Summary`) via Android Storage Access Framework (SAF).

---

## SQLite Schema (Version 3)

| Table | Purpose | Key Constraints |
|---|---|---|
| `categories` | Seeded primary categories (`fixed`, `fun`, `unexpected`) | `id TEXT PRIMARY KEY`, `name UNIQUE` |
| `months` | Canonical `YYYY-MM` period anchor | `month_key TEXT PRIMARY KEY` |
| `budgets` | Monthly per-category caps & threshold bps | `UNIQUE (month_key, category_id)`, `sync_id`, `user_id`, `sync_status` |
| `expenses` | Logged expenses (`YYYY-MM-DD`) | `amount_cents > 0`, `sync_id` UUID, `user_id`, `sync_status`, `is_deleted` |
| `app_settings` | Local preferences (`theme_mode`, `last_sync_ms_<uid>`) | `setting_key TEXT PRIMARY KEY` |

---

## Tech Stack

| Component | Package / Tool | Version |
|---|---|---|
| Framework | Flutter / Dart | `>=3.44.0` / `^3.10.0` (built on `3.47.9` / `3.13.7`) |
| State Management & DI | `flutter_riverpod` / `riverpod_annotation` | `^3.5.0` / `^4.0.8` |
| Local Persistence | `sqflite` + `path_provider` + `path` + `uuid` | `^2.4.6` / `^2.1.5` / `^1.9.1` / `^4.7.0` |
| Auth & Cloud Sync | `firebase_core`, `firebase_auth`, `cloud_firestore`, `google_sign_in` | `^5.3.0`, `^7.2.0`, `^7.3.0`, `^7.2.0` |
| Formatting & Export | `intl`, `csv`, `excel`, `file_picker` | `^0.20.2`, `^8.0.2`, `^4.0.6`, `^13.6.3` |
| Testing & Linting | `flutter_lints`, `riverpod_lint`, `mocktail`, `sqflite_common_ffi` | `^6.0.0`, `^3.1.3`, `^1.0.4`, `^2.4.8` |

---

## Getting Started & Firebase Setup

1. Follow **[Firebase Setup Guide](docs/FIREBASE_SETUP.md)** to add `android/app/google-services.json`, enable Email/Password & Google Sign-In, and deploy Firestore security rules.
2. Run setup & verification commands:

```bash
flutter pub get
dart run build_runner build
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --reporter expanded
flutter build apk --release
```

---

## Documentation Index

- **[Firebase & Auth Setup](docs/FIREBASE_SETUP.md)** — `google-services.json`, SHA-1, Google Sign-In, and Firestore rules.
- **[AGENTS.md](AGENTS.md)** — Engineering rules and boundaries for AI coding agents.
- **[User Guide](docs/USER_GUIDE.md)** — End-user guide for expenses, budgets, alerts, and themes.
- **[Backup & Export Specification](docs/BACKUP_AND_EXPORT.md)** — Technical spec for `.db`, `.csv`, and `.xlsx` export/restore.
- **[Android Compatibility & Security](docs/ANDROID_COMPATIBILITY_AND_SECURITY.md)** — Android 13–17 behavior, permissions, 16 KB alignment, and R8 build notes.
- **[Architecture Guide](docs/ai-context/ARCHITECTURE.md)** — Clean Architecture layers, Auth/Sync flow, and Riverpod graph.
- **[Database Schema](docs/ai-context/DATABASE_SCHEMA.md)** — SQLite v3 DDL, Firestore schema, and sync rules.
- **[Conventions & Extensibility](docs/ai-context/CONVENTIONS.md)** — Naming, error handling, testing, and adding categories safely.
