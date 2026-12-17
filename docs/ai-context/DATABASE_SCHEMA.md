# Database Schema & Query Conventions — ExpMoney

## 1. Engine & Connection Configuration
- **File Path:** `<getApplicationDocumentsDirectory()>/database/exp_money.db`
- **Receipts Path:** `<getApplicationDocumentsDirectory()>/receipts/` (local app-private receipt photos referenced by `expenses.receipt_path`)
- **Current Version:** `AppConfig.databaseVersion` (`4`)
- **Mandatory Connection Pragmas (`onConfigure`):**
  - `PRAGMA foreign_keys = ON;`
  - `PRAGMA journal_mode = WAL;` (for non-in-memory databases)

## 2. Tables & Columns (Schema v4)

### `categories` (v1, extended in v4)
- `id TEXT PRIMARY KEY` — `'overall'` (`is_active = 0`, sentinel for overall monthly cap), plus 9 active categories (`'fixed'`, `'fun'`, `'unexpected'`, `'food'`, `'travel'`, `'shopping'`, `'bills'`, `'education'`, `'other'`), `name TEXT NOT NULL UNIQUE`, `sort_order INTEGER NOT NULL DEFAULT 0`, `is_system INTEGER`, `is_active INTEGER`, `created_at_ms INTEGER`.

### `months` (v1)
- `month_key TEXT PRIMARY KEY` (`'YYYY-MM'`), `notes TEXT`, `created_at_ms INTEGER`, `updated_at_ms INTEGER`.

### `budgets` (v1, extended in v3/v4)
- `id INTEGER PRIMARY KEY AUTOINCREMENT`
- `month_key TEXT NOT NULL` (`FK -> months(month_key) ON DELETE CASCADE ON UPDATE CASCADE`)
- `category_id TEXT NOT NULL` (`FK -> categories(id) ON DELETE RESTRICT ON UPDATE CASCADE`; `'overall'` stores the overall monthly limit)
- `cap_cents INTEGER NOT NULL CHECK (cap_cents >= 0)`
- `warning_threshold_bps INTEGER NOT NULL DEFAULT 8000 CHECK (BETWEEN 100 AND 10000)`
- `created_at_ms INTEGER NOT NULL`
- `updated_at_ms INTEGER NOT NULL`
- `sync_id TEXT` *(v3)* — deterministic `${month_key}_${category_id}`
- `user_id TEXT` *(v3)* — owning Firebase UID (nullable for unclaimed local rows)
- `sync_status TEXT NOT NULL DEFAULT 'pending'` *(v3)* — `'pending'` or `'synced'`
- `UNIQUE (month_key, category_id)`

### `expenses` (v1, extended in v3 & v4)
- `id INTEGER PRIMARY KEY AUTOINCREMENT`
- `month_key TEXT NOT NULL` (`FK -> months(month_key) ON DELETE RESTRICT ON UPDATE CASCADE`)
- `category_id TEXT NOT NULL` (`FK -> categories(id) ON DELETE RESTRICT ON UPDATE CASCADE`)
- `title TEXT NOT NULL CHECK (length(trim(title)) > 0)`
- `amount_cents INTEGER NOT NULL CHECK (amount_cents > 0)`
- `expense_date TEXT NOT NULL` (`'YYYY-MM-DD'`)
- `note TEXT`
- `receipt_path TEXT` *(v4)* — local app-private path to attached receipt image
- `created_at_ms INTEGER NOT NULL`
- `updated_at_ms INTEGER NOT NULL`
- `sync_id TEXT` *(v3)* — UUID v4 unique document ID for Firestore (`UNIQUE INDEX idx_expenses_sync_id`)
- `user_id TEXT` *(v3)* — owning Firebase UID
- `sync_status TEXT NOT NULL DEFAULT 'pending'` *(v3)* — `'pending'` or `'synced'`
- `is_deleted INTEGER NOT NULL DEFAULT 0 CHECK (is_deleted IN (0, 1))` *(v3)* — soft-delete tombstone

### `income_sources` (v4)
- `id INTEGER PRIMARY KEY AUTOINCREMENT`
- `name TEXT NOT NULL CHECK (length(trim(name)) > 0)`
- `category_id TEXT NOT NULL` (`'salary'`, `'business'`, `'freelance'`, `'investment'`, `'rental'`, `'gift'`, `'other'`)
- `is_system INTEGER NOT NULL DEFAULT 0 CHECK (is_system IN (0, 1))`
- `is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1))`
- `created_at_ms INTEGER NOT NULL`
- `updated_at_ms INTEGER NOT NULL`
- `sync_id TEXT` (`UNIQUE INDEX idx_income_sources_sync_id`)
- `user_id TEXT`
- `sync_status TEXT NOT NULL DEFAULT 'pending'`
- `is_deleted INTEGER NOT NULL DEFAULT 0 CHECK (is_deleted IN (0, 1))`

### `incomes` (v4)
- `id INTEGER PRIMARY KEY AUTOINCREMENT`
- `month_key TEXT NOT NULL` (`FK -> months(month_key) ON DELETE RESTRICT ON UPDATE CASCADE`)
- `category_id TEXT NOT NULL`
- `source_id INTEGER` (`FK -> income_sources(id) ON DELETE SET NULL ON UPDATE CASCADE`)
- `source_name TEXT NOT NULL CHECK (length(trim(source_name)) > 0)`
- `title TEXT NOT NULL CHECK (length(trim(title)) > 0)`
- `amount_cents INTEGER NOT NULL CHECK (amount_cents > 0)`
- `income_date TEXT NOT NULL` (`'YYYY-MM-DD'`)
- `note TEXT`
- `created_at_ms INTEGER NOT NULL`
- `updated_at_ms INTEGER NOT NULL`
- `sync_id TEXT` (`UNIQUE INDEX idx_incomes_sync_id`)
- `user_id TEXT`
- `sync_status TEXT NOT NULL DEFAULT 'pending'`
- `is_deleted INTEGER NOT NULL DEFAULT 0 CHECK (is_deleted IN (0, 1))`

### `app_settings` (v2)
- `setting_key TEXT PRIMARY KEY` (e.g. `'theme_mode'`, `'opening_balance_cents_<uid|local>'`, `'user_profile_type_<uid|local>'`, `'last_sync_ms_<uid>'`)
- `setting_value TEXT NOT NULL`
- `updated_at_ms INTEGER NOT NULL`

## 3. Firestore Collection Structure
- `users/{uid}/expenses/{syncId}`:
  `month_key`, `category_id`, `title`, `amount_cents`, `expense_date`, `note`, `receipt_path`, `created_at_ms`, `updated_at_ms`, `is_deleted`
- `users/{uid}/budgets/{monthKey}_{categoryId}`:
  `month_key`, `category_id`, `cap_cents`, `warning_threshold_bps`, `created_at_ms`, `updated_at_ms`
- `users/{uid}/incomes/{syncId}`:
  `month_key`, `category_id`, `source_name`, `title`, `amount_cents`, `income_date`, `note`, `created_at_ms`, `updated_at_ms`, `is_deleted`
- `users/{uid}/income_sources/{syncId}`:
  `name`, `category_id`, `is_system`, `is_active`, `created_at_ms`, `updated_at_ms`, `is_deleted`

## 4. Query & Sync Rules
1. Local UI queries MUST filter `is_deleted = 0` AND `(user_id IS NULL OR user_id = ?)` (when signed in) so soft-deleted tombstones and other accounts' records remain hidden.
2. Deleting an expense, income, or income source locally sets `is_deleted = 1, sync_status = 'pending', updated_at_ms = now` instead of hard-deleting, allowing sync to propagate deletions to Firestore.
3. Cloud merges compare `updated_at_ms` inside `db.transaction(...)` (Last-Write-Wins) before updating local SQLite rows and setting `sync_status = 'synced'`.
