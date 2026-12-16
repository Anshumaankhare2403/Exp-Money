# Architecture — ExpMoney

## 1. Layering & Dependency Rule
ExpMoney follows **Feature-First Clean Architecture**. Dependencies point strictly inward:

```text
presentation/ ──► domain/ ◄── data/
       │                         │
       └──────► core/ ◄──────────┘
```

- **`domain/` (Pure Dart only):**
  - Contains immutable entities (`AuthUser`, `Expense`, `BudgetCap`, `SyncStatus`), repository interfaces (`AuthRepository`, `ExpenseRepository`, `BudgetRepository`, `SyncRepository`, `BackupRepository`), and pure calculation services (`BudgetCalculationService`).
  - Forbidden imports: `package:flutter/*`, `package:sqflite/*`, `package:firebase_*`, `package:cloud_firestore/*`, `data/*`, `presentation/*`.
- **`data/` (Persistence & Remote Adapters):**
  - Contains SQLite row models (`*Model`), local data sources (`*LocalDataSource`), Firebase Auth / Google Sign-In / Firestore remote data sources, repository implementations (`*RepositoryImpl`), and SAF `.db`/`.csv`/`.xlsx` adapters.
  - Translates `DatabaseException`, `FirebaseAuthException`, `FirebaseException`, `GoogleSignInException`, and `FileSystemException` into typed `AppException` subclasses.
- **`presentation/` (UI & Riverpod):**
  - Contains `@riverpod` controllers/providers, screens (`AuthGateScreen`, `SignInScreen`, `DashboardScreen`, etc.), and widgets.
  - Never calls `AppDatabase`, `FirebaseAuth`, `FirebaseFirestore`, or data sources directly.

## 2. Authentication & Offline-First Sync Flow
1. **Bootstrap (`FirebaseBootstrap`):**
   - Initializes Firebase cleanly at startup when Android `google-services.json` (or `DefaultFirebaseOptions`) is configured.
   - If Firebase is not configured yet, exposes an unconfigured status so local offline SQLite continues working safely with a setup prompt instead of crashing.
2. **Auth Gate & User Scoping:**
   - `authUserProvider` streams `AuthRepository.authStateChanges()` (`AuthUser?`).
   - Unauthenticated users see `SignInScreen` (Email/Password Sign In, Sign Up, Password Reset, and Google Sign-In).
   - Signed-in users enter the main shell (`_AppShell`) scoped to `currentUser.uid`.
3. **Offline-First SQLite <-> Firestore Sync:**
   - Every local create/update/soft-delete writes immediately to SQLite with `sync_status = 'pending'`, `user_id = uid`, `updated_at_ms = now`, and UUID `sync_id`.
   - `SyncRepository.syncNow(uid)`:
     1. Claims any unlinked local records (`user_id IS NULL`) for `uid`.
     2. Pushes pending local `expenses` (`users/{uid}/expenses/{syncId}`) and `budgets` (`users/{uid}/budgets/{monthKey}_{categoryId}`) to Cloud Firestore, including tombstones (`is_deleted: true`) for deleted expenses.
     3. Pulls remote documents from Firestore updated since last sync (or full user collection) and merges into local SQLite inside a single transaction using **Last-Write-Wins (`updated_at_ms`)**.
     4. Marks local records `sync_status = 'synced'` and updates `last_sync_ms` in `app_settings`.
4. **Derived Real-Time Analytics:**
   - `monthlyBudgetSummaryProvider(monthKey)` watches local SQLite expenses + caps and recalculates totals, remaining balance, and `BudgetAlertLevel` immediately on every local edit or sync completion.
