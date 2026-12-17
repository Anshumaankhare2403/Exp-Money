# Architecture — ExpMoney

## 1. Layering & Dependency Rule
ExpMoney follows **Feature-First Clean Architecture**. Dependencies point strictly inward:

```text
presentation/ ──► domain/ ◄── data/
       │                         │
       └──────► core/ ◄──────────┘
```

- **`domain/` (Pure Dart only):**
  - Contains immutable entities (`AuthUser`, `Expense`, `Income`, `IncomeSource`, `BudgetCap`, `OverallMonthlyBudgetCap`, `FinancialOverviewSummary`, `SyncStatus`), repository interfaces (`AuthRepository`, `ExpenseRepository`, `IncomeRepository`, `BudgetRepository`, `SyncRepository`, `BackupRepository`), and pure minor-unit calculation services (`BudgetCalculationService`, `AnalyticsCalculationService`).
  - Forbidden imports: `package:flutter/*`, `package:sqflite/*`, `package:firebase_*`, `package:cloud_firestore/*`, `data/*`, `presentation/*`.
- **`data/` (Persistence & Remote Adapters):**
  - Contains SQLite row models (`*Model`), local data sources (`*LocalDataSource`, `ReceiptStorageService`), Firebase Auth / Google Sign-In / Firestore remote data sources, repository implementations (`*RepositoryImpl`), and SAF `.db`/`.csv`/`.xlsx` adapters.
  - Translates `DatabaseException`, `FirebaseAuthException`, `FirebaseException`, `GoogleSignInException`, and `FileSystemException` into typed `AppException` subclasses.
- **`presentation/` (UI & Riverpod):**
  - Contains `@riverpod` controllers/providers, 5 bottom-tab pages inside `_AppShell` (`DashboardScreen`, `ActivityScreen`, `BudgetSettingsScreen`, `AnalyticsScreen`, `BackupRestoreScreen`), auth/editor screens (`AuthGateScreen`, `SignInScreen`, `AddEditExpenseScreen`, `AddEditIncomeScreen`), and chart/tile widgets.
  - Never calls `AppDatabase`, `FirebaseAuth`, `FirebaseFirestore`, or data sources directly.

## 2. Authentication & Offline-First Sync Flow
1. **Bootstrap (`FirebaseBootstrap`):**
   - Initializes Firebase cleanly at startup when Android `google-services.json` (or `DefaultFirebaseOptions`) is configured.
   - If Firebase is not configured yet, exposes an unconfigured status so local offline SQLite continues working safely with a Local Mode option instead of crashing.
2. **Auth Gate & User Scoping:**
   - `authUserProvider` streams `AuthRepository.authStateChanges()` (`AuthUser?`).
   - Unauthenticated users see `SignInScreen` (Email/Password Sign In, Sign Up, Password Reset, Google Sign-In, and Local SQLite Mode).
   - Signed-in users enter `_AppShell` scoped to `currentUser.uid`.
3. **Offline-First SQLite <-> Firestore Sync:**
   - Every local create/update/soft-delete writes immediately to SQLite with `sync_status = 'pending'`, `user_id = uid`, `updated_at_ms = now`, and UUID `sync_id`.
   - `SyncRepository.syncNow(uid)`:
     1. Claims any unlinked local records (`user_id IS NULL`) for `uid`.
     2. Pushes pending local `expenses` (`users/{uid}/expenses/{syncId}`), `budgets` (`users/{uid}/budgets/{monthKey}_{categoryId}`), `incomes` (`users/{uid}/incomes/{syncId}`), and `income_sources` (`users/{uid}/income_sources/{syncId}`) to Cloud Firestore, including tombstones (`is_deleted: true`).
     3. Pulls remote documents from Firestore and merges into local SQLite inside a single transaction using **Last-Write-Wins (`updated_at_ms`)**.
     4. Marks local records `sync_status = 'synced'` and updates `last_sync_ms_<uid>` in `app_settings`.
4. **Derived Real-Time Analytics & Reports:**
   - `monthlyBudgetSummaryProvider(monthKey)` watches local expenses + category caps + overall cap and computes category/overall alerts in integer minor units.
   - `financialOverviewSummaryProvider(monthKey, periodMode)` watches `allExpensesProvider`, `allIncomesProvider`, and `monthlyBudgetCapsProvider(monthKey)` to compute total account balance, Monthly/Yearly income/expense/savings metrics, 12-month cashflow series, category shares, and Planned vs. Actual comparisons.
