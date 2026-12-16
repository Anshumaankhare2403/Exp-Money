# Database Schema & Query Conventions — ExpMoney

## 1. Engine & Connection Configuration
- **File Path:** `<getApplicationDocumentsDirectory()>/database/exp_money.db`
- **Current Version:** `AppConfig.databaseVersion` (`2`)
- **Mandatory Connection Pragmas (`onConfigure`):**
  - `PRAGMA foreign_keys = ON;` (MUST run on every connection open; SQLite disables FK enforcement by default).
  - `PRAGMA journal_mode = WAL;` (enabled for non-in-memory databases).

## 2. Tables & Columns (Schema v1)

### `categories`
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | `TEXT` | `PRIMARY KEY` | `'fixed'`, `'fun'`, `'unexpected'` |
| `name` | `TEXT` | `NOT NULL UNIQUE` | Display label (`'Fixed'`, `'Fun'`, `'Unexpected'`) |
| `sort_order` | `INTEGER` | `NOT NULL DEFAULT 0` | UI display ordering |
| `is_system` | `INTEGER` | `NOT NULL DEFAULT 1 CHECK (is_system IN (0, 1))` | `1` for core seeded categories |
| `is_active` | `INTEGER` | `NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1))` | Soft-hide flag for archived categories |
| `created_at_ms` | `INTEGER` | `NOT NULL` | Epoch ms |

### `months`
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `month_key` | `TEXT` | `PRIMARY KEY`, `CHECK (GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]' AND month 1..12)` | Canonical `'YYYY-MM'` |
| `notes` | `TEXT` | Nullable | Optional month note |
| `created_at_ms` | `INTEGER` | `NOT NULL` | Epoch ms |
| `updated_at_ms` | `INTEGER` | `NOT NULL` | Epoch ms |

### `budgets`
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Row ID |
| `month_key` | `TEXT` | `NOT NULL`, `FK -> months(month_key) ON DELETE CASCADE ON UPDATE CASCADE` | Parent month |
| `category_id` | `TEXT` | `NOT NULL`, `FK -> categories(id) ON DELETE RESTRICT ON UPDATE CASCADE` | Category key |
| `cap_cents` | `INTEGER` | `NOT NULL CHECK (cap_cents >= 0)` | Monthly cap in minor units (`0` = unset) |
| `warning_threshold_bps` | `INTEGER` | `NOT NULL DEFAULT 8000 CHECK (BETWEEN 100 AND 10000)` | Basis points (`8000` = 80%) |
| `created_at_ms` | `INTEGER` | `NOT NULL` | Epoch ms |
| `updated_at_ms` | `INTEGER` | `NOT NULL` | Epoch ms |
| *Unique* | | `UNIQUE (month_key, category_id)` | One cap per category per month |

### `expenses`
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Row ID |
| `month_key` | `TEXT` | `NOT NULL`, `FK -> months(month_key) ON DELETE RESTRICT ON UPDATE CASCADE` | Derived from `expense_date` (`YYYY-MM`) |
| `category_id` | `TEXT` | `NOT NULL`, `FK -> categories(id) ON DELETE RESTRICT ON UPDATE CASCADE` | Category key |
| `title` | `TEXT` | `NOT NULL CHECK (length(trim(title)) > 0)` | Non-empty description |
| `amount_cents` | `INTEGER` | `NOT NULL CHECK (amount_cents > 0)` | Strictly positive minor units |
| `expense_date` | `TEXT` | `NOT NULL CHECK (GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')` | Local calendar date `'YYYY-MM-DD'` |
| `note` | `TEXT` | Nullable | Optional user memo |
| `created_at_ms` | `INTEGER` | `NOT NULL` | Epoch ms |
| `updated_at_ms` | `INTEGER` | `NOT NULL` | Epoch ms |

### `app_settings` (Added in v2)
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `setting_key` | `TEXT` | `PRIMARY KEY` | e.g., `'theme_mode'` |
| `setting_value` | `TEXT` | `NOT NULL` | `'system'`, `'light'`, `'dark'` |
| `updated_at_ms` | `INTEGER` | `NOT NULL` | Epoch ms |

### Indexes
- `idx_expenses_month_date` ON `expenses(month_key, expense_date DESC, created_at_ms DESC)`
- `idx_expenses_month_category` ON `expenses(month_key, category_id)`
- `idx_budgets_month` ON `budgets(month_key)`

## 3. Query & Transaction Conventions
1. **Always Parameterize:** Pass values via `whereArgs` / positional `?` placeholders. Never interpolate strings into SQL.
2. **Ensure Parent Month Exists:** Any `INSERT` or `UPDATE` into `expenses` or `budgets` MUST run inside `db.transaction` and first execute `INSERT OR IGNORE INTO months (...)`.
3. **Integer Math Only:** Aggregations use `COALESCE(SUM(amount_cents), 0)` in SQL and cross-multiplied basis-point math (`spent * 10000 >= cap * thresholdBps`) in Dart.
4. **Safe `.db` Backup & Restore Lifecycle:**
   - **Export:** Call `AppDatabase.instance.checkpointAndClose()` (executes `PRAGMA wal_checkpoint(TRUNCATE)` and closes the handle) before copying bytes; call `reopen()` in `finally`.
   - **Import:** Stage picked file in temp storage, verify `AppConfig.sqliteMagicHeaderBytes`, open read-only to verify `PRAGMA integrity_check == 'ok'`, verify all 4 tables exist and `PRAGMA user_version <= AppConfig.databaseVersion`, close active DB, delete `-wal`/`-shm` sidecars, atomically replace live `.db` with rollback backup, then `reopen()`.
