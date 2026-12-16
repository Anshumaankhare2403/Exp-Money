# Conventions & Extensibility Playbook — ExpMoney

## 1. Naming & Code Style Conventions
- **Files:** `snake_case.dart` matching the primary symbol (`expense_local_data_source.dart` -> `ExpenseLocalDataSource`).
- **Generated Files:** `*.g.dart` produced by `build_runner`; never manually edited.
- **Immutability:** Domain entities and state models use `const` constructors, `final` fields, and `copyWith`.
- **Lint Compliance:** Code must pass `flutter analyze` with zero warnings/errors under `analysis_options.yaml` (strict casts, strict inference, single quotes, trailing commas preserved, explicit return types).
- **Constants:** All magic numbers, thresholds, column/table identifiers, and formats belong in `AppConfig` or `DatabaseSchema`.

## 2. Standardized Error Handling
1. **Data Layer:** Catch `DatabaseException`, `FormatException`, or `FileSystemException` and throw typed `AppException` (`LocalDatabaseException`, `BackupStorageException`, `InvalidBackupFormatException`). Never swallow exceptions silently.
2. **Domain / Use Cases:** Validate domain invariants early (e.g., `amountCents > 0`, valid `monthKey`) and surface `Failure` types or propagate cleanly to Riverpod `AsyncValue`.
3. **Presentation Layer:** Render `AsyncValue.when(...)` states (`data`, `loading`, `error`) with user-friendly offline messages; never expose raw SQL exceptions in UI widgets.

## 3. Testing Standards
- **Host SQLite Tests:** Use `sqflite_common_ffi` via `AppDatabase.forTesting(...)` in `test/helpers/test_database_factory.dart` inside `test(...)` blocks to test real SQL queries, FK constraints, CHECK constraints, and migrations without an Android emulator.
- **Unit & Widget Tests:** Use `mocktail` for repository mocks and `ProviderContainer` / `ProviderScope` overrides for Riverpod tests (in `testWidgets`, always override repository providers with mocks/fakes instead of calling `sqflite_common_ffi`, whose isolate channels stall inside `FakeAsync`).
- **Mandatory Coverage for New Work:**
  - Pure math/business rules (e.g., `BudgetCalculationService`) require boundary tests (`0`, `threshold - 1`, `threshold`, `cap - 1`, `cap`, `cap + 1`).
  - Every schema migration (`vN -> vN+1`) requires a test populating a `vN` database, upgrading to `vN+1`, and asserting existing rows remain intact.

## 4. How to Add a New Feature
1. Create `lib/features/<feature_name>/{data,domain,presentation}/` directories.
2. Define pure domain entities and `abstract interface class <Feature>Repository` in `domain/`.
3. Implement `*Model`, `*LocalDataSource`, and `*RepositoryImpl` in `data/` using `AppDatabase.instance`.
4. Expose repository and state providers via `@riverpod` in `presentation/providers/`, then run:
   `dart run build_runner build`
5. Add mirrored tests under `test/features/<feature_name>/`.

## 5. How to Add Expense Categories Without Breaking Existing Migrations
Because `expenses.category_id` and `budgets.category_id` reference the `categories` lookup table via foreign key (with NO hardcoded `IN (...)` check constraint on `expenses` or `budgets`), adding new categories never requires dropping or rebuilding existing data tables:

1. **Bump Schema Version:** Increment `AppConfig.databaseVersion` (e.g., `1 -> 2`).
2. **Add Sequential Migration Case:** In `DatabaseMigrations.upgrade(...)`, add `case 2:` that executes non-destructive `INSERT OR IGNORE INTO categories (id, name, sort_order, is_system, is_active, created_at_ms) VALUES (...)` for the new category (and update `createV1`/fresh-install seeding or call the same seed helper from `onCreate`).
   - *Never* modify `case 1` or alter historical rows.
   - *Never* delete an existing category row that has historical expenses (`ON DELETE RESTRICT` protects data integrity); set `is_active = 0` to hide retired categories instead.
3. **Update Domain Mapping:**
   - For fixed built-in categories: add the new enum value to `ExpenseCategory` (or transition `ExpenseCategory` from an `enum` to a `Category` domain entity loaded from the `categories` table if user-defined dynamic categories are introduced).
   - Keep existing `id` strings (`'fixed'`, `'fun'`, `'unexpected'`) unchanged so all historical `.db` and `.csv` backups restore cleanly.
4. **Update CSV Compatibility:** Ensure `BackupLocalDataSource` maps unknown `category_id` values safely during `.csv` import (reject with row-level `InvalidBackupFormatException` or create inactive custom category according to feature rules).
5. **Write Migration Test:** Verify upgrading a seeded v1 SQLite database to v2 preserves all prior `months`, `budgets`, and `expenses` rows while making the new category immediately usable.
