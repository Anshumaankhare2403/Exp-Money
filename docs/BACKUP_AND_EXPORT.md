# Backup, Restore & Export Specification — ExpMoney

All export and import operations run 100% offline via Android's Storage Access Framework (`file_picker` v13.x `FilePicker.saveFile` and `FilePicker.pickFile`). Files are transferred as `Uint8List` byte payloads directly through SAF URIs so zero broad storage permissions are needed and zero-byte SAF file bugs are prevented.

---

## 1. Full SQLite Database Backup & Restore (`.db`)

### Export Flow (`exportSqliteDatabase`)
1. Queries current expense count for confirmation telemetry (`recordsProcessed`).
2. Calls `AppDatabase.instance.checkpointAndClose()`, executing `PRAGMA wal_checkpoint(TRUNCATE);` to flush all WAL frames into the primary `exp_money.db` file and closing the handle cleanly.
3. Reads raw bytes from `<appDocumentsDir>/database/exp_money.db` and reopens `AppDatabase` in a `finally` block.
4. Prompts the user via SAF (`exp_money_backup_yyyyMMdd_HHmmss.db`).

### Restore Flow (`importSqliteDatabase`)
1. UI displays a confirmation dialog (`Restore Database Backup?`) warning that current local data will be replaced.
2. Reads selected bytes (guarded by `AppConfig.maxImportFileSizeBytes` = 25 MiB) and verifies the 16-byte SQLite magic header (`"SQLite format 3\0"`).
3. Writes bytes to a temporary staging file and opens it **read-only** to validate:
   - `PRAGMA integrity_check` returns `'ok'`.
   - `PRAGMA user_version` is between `1` and `AppConfig.databaseVersion` (`2`).
   - All core tables exist (`categories`, `months`, `budgets`, `expenses`).
4. Checkpoints & closes live DB, copies live DB to a `.rollback` backup, deletes `-wal`/`-shm`/`-journal` sidecars, copies staged file into place, and calls `AppDatabase.reopen()` (automatically upgrading v1 backups to v2 if needed). On any failure, restores `.rollback`.
5. Invalidates Riverpod family providers (`monthlyExpensesProvider`, `monthlyBudgetCapsProvider`) so the UI refreshes immediately.

---

## 2. CSV Export & Import (`.csv`)

### Export (`exportExpensesCsv`)
- File name: `exp_money_expenses_yyyyMMdd_HHmmss.csv` (`text/csv`).
- Encoded using `csv` (`^8.x`) with RFC-4180 quoting and canonical header columns:
  `id, month_key, expense_date, category_id, title, amount_major, amount_cents, note, created_at_ms`
- Ordered chronologically (`expense_date ASC, id ASC`).

### Import (`importExpensesCsv`)
- Accepts UTF-8 CSV (strips optional UTF-8 BOM `\uFEFF`), validates required headers (`month_key`, `expense_date`, `category_id`, `title`, `amount_cents`), checks `YYYY-MM` / `YYYY-MM-DD` alignment, valid category IDs, non-empty titles (`<= 80` chars), and positive integer `amount_cents`.
- Inserts all validated rows inside a single `db.transaction(...)` (auto-creating missing `months` rows via `INSERT OR IGNORE`). Any malformed row throws `InvalidBackupFormatException` with the exact row number and rolls back the entire import.

---

## 3. Excel Workbook Export (`.xlsx`)

### Export (`exportExpensesExcel`)
- Package: `excel: ^4.0.6` (pure Dart, zero network dependencies).
- File name: `exp_money_expenses_yyyyMMdd_HHmmss.xlsx`
- MIME type: `application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`

#### Worksheet 1: `Expenses` (Default Sheet)
| Column | Excel Type | Format / Notes |
|---|---|---|
| `ID` | `IntCellValue` / `TextCellValue` | SQLite row ID |
| `Month` | `TextCellValue` | `YYYY-MM` |
| `Date` | `TextCellValue` | `YYYY-MM-DD` |
| `Category` | `TextCellValue` | `Fixed`, `Fun`, or `Unexpected` |
| `Title` | `TextCellValue` | Expense description |
| `Amount` | `DoubleCellValue` | Minor units divided by `100` formatted with `NumFormat.standard_39` (`#,##0.00;(#,##0.00)`) |
| `Amount (Cents)` | `IntCellValue` | Exact integer minor units |
| `Note` | `TextCellValue` | Optional memo |

#### Worksheet 2: `Monthly Summary`
- Computed via `BudgetCalculationService` using integer minor units across every month present in `expenses` or `budgets` (`month_key ASC`).
- Columns: `Month`, `Category`, `Spent`, `Budget Cap`, `Remaining`, `Status`.
- Includes one row per category (`Fixed`, `Fun`, `Unexpected`) followed by a bold `TOTAL` summary row per month.
