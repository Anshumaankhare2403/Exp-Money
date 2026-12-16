# Architecture — ExpMoney

## 1. Layering & Dependency Rule
ExpMoney follows **Feature-First Clean Architecture**. Dependencies point strictly inward:

```text
presentation/ ──► domain/ ◄── data/
       │                         │
       └──────► core/ ◄──────────┘
```

- **`domain/` (Pure Dart only):**
  - Contains immutable entities, repository interfaces (`abstract interface class`), use cases, and pure calculation services (`BudgetCalculationService`).
  - Forbidden imports: `package:flutter/*`, `package:sqflite/*`, `data/*`, `presentation/*`.
- **`data/` (Persistence & Platform IO):**
  - Contains SQLite row models (`*Model`), local data sources (`*LocalDataSource`), repository implementations (`*RepositoryImpl`), and SAF `.db`/`.csv`/`.xlsx` backup & export adapters.
  - Translates `DatabaseException` / `FileSystemException` into typed `AppException` subclasses (`LocalDatabaseException`, `BackupStorageException`).
- **`presentation/` (UI & Riverpod):**
  - Contains `@riverpod` controllers/providers, screens, and stateless/consumer widgets.
  - Never calls `AppDatabase`, `sqflite`, or data sources directly; interacts strictly with domain repositories/use cases and services.
- **`core/` (Shared Infrastructure):**
  - `config/app_config.dart`, `database/`, `errors/`, `providers/`, `theme/`, `utils/`.

## 2. State Management & Real-Time Calculation Flow
ExpMoney uses **Riverpod 3.x** (`flutter_riverpod` + `riverpod_generator`).

1. **Selected Month State:** `selectedMonthKeyProvider` (`@riverpod` `Notifier`) holds the active `YYYY-MM` key (defaulting to the current device month).
2. **Source Data Providers (Async):**
   - `monthlyExpensesProvider(monthKey)` loads `List<Expense>` via `ExpenseRepository.getExpensesByMonth`.
   - `monthlyBudgetCapsProvider(monthKey)` loads `Map<ExpenseCategory, BudgetCap>` via `BudgetRepository.getCapsForMonth`.
3. **Derived Real-Time Summary Provider:**
   - `monthlyBudgetSummaryProvider(monthKey)` watches expenses + caps and synchronously invokes `BudgetCalculationService.calculate(...)` to emit `MonthlyBudgetSummary`:
     - Per-category `spentCents`, `capCents`, `remainingCents`, `utilizationBps`, `BudgetAlertLevel` (`unset`, `normal`, `warning`, `reached`, `exceeded`).
     - Monthly `totalBudgetCapCents`, `totalExpenditureCents`, `remainingBalanceCents`.
4. **Mutations & Cache Invalidation:**
   - Adding, editing, or deleting an expense or updating a budget cap invokes the repository inside a controller/notifier, then calls `ref.invalidate(...)` on the affected `monthKey` providers.
   - Restoring a `.db` or `.csv` backup invalidates all month/expense/budget family providers so every screen recalculates immediately from the restored SQLite file.

## 3. Offline-Only & Security Boundaries
- **Zero Network Stack:** Release `AndroidManifest.xml` removes `INTERNET` via `tools:node="remove"` and disables cleartext traffic.
- **No Cloud Auto Backup:** `android:allowBackup="false"` plus `data_extraction_rules.xml` and `backup_rules.xml` ensure SQLite files stay exclusively on the physical device unless explicitly exported by the user.
- **Scoped Storage Safety:** Backup/restore uses `FilePicker.platform.saveFile(bytes: ...)` and `pickFiles(...)` (Android SAF), requiring zero broad storage permissions.
