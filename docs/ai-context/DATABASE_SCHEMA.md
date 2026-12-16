# Database Schema & Query Conventions — ExpMoney

## 1. Engine & Connection Configuration
- **File Path:** `<getApplicationDocumentsDirectory()>/database/exp_money.db`
- **Current Version:** `AppConfig.databaseVersion` (`3`)
- **Mandatory Connection Pragmas (`onConfigure`):**
  - `PRAGMA foreign_keys = ON;`
  - `PRAGMA journal_mode = WAL;` (for non-in-memory databases)

## 2. Tables & Columns (Schema v3)

### `categories` (v1)
- `id TEXT PRIMARY KEY` (`'fixed'`, `'fun'`, `'unexpected'`), `name TEXT NOT NULL UNIQUE`, `sort_order INTEGER NOT NULL DEFAULT 0`, `is_system INTEGER`, `is_active INTEGER`, `created_at_ms INTEGER`.

### `months` (v1)
- `month_key TEXT PRIMARY KEY` (`'YYYY-MM'`), `notes TEXT`, `created_at_ms INTEGER`, `updated_at_ms INTEGER`.

### `budgets` (v1, extended in v3)
- `id INTEGER PRIMARY KEY AUTOINCREMENT`
- `month_key TEXT NOT NULL` (`FK -> months(month_key) ON DELETE CASCADE ON UPDATE CASCADE`)
- `category_id TEXT NOT NULL` (`FK -> categories(id) ON DELETE RESTRICT ON UPDATE CASCADE`)
- `cap_cents INTEGER NOT NULL CHECK (cap_cents >= 0)`
- `warning_threshold_bps INTEGER NOT NULL DEFAULT 8000 CHECK (BETWEEN 100 AND 10000)`
- `created_at_ms INTEGER NOT NULL`
- `updated_at_ms INTEGER NOT NULL`
- `sync_id TEXT` *(v3)* — deterministic `${month_key}_${category_id}`
- `user_id TEXT` *(v3)* — owning Firebase UID (nullable for unclaimed local rows)
- `sync_status TEXT NOT NULL DEFAULT 'pending'` *(v3)* — `'pending'` or `'synced'`
- `UNIQUE (month_key, category_id)`

### `expenses` (v1, extended in v3)
- `id INTEGER PRIMARY KEY AUTOINCREMENT`
- `month_key TEXT NOT NULL` (`FK -> months(month_key) ON DELETE RESTRICT ON UPDATE CASCADE`)
- `category_id TEXT NOT NULL` (`FK -> categories(id) ON DELETE RESTRICT ON UPDATE CASCADE`)
- `title TEXT NOT NULL CHECK (length(trim(title)) > 0)`
- `amount_cents INTEGER NOT NULL CHECK (amount_cents > 0)`
- `expense_date TEXT NOT NULL` (`'YYYY-MM-DD'`)
- `note TEXT`
- `created_at_ms INTEGER NOT NULL`
- `updated_at_ms INTEGER NOT NULL`
- `sync_id TEXT` *(v3)* — UUID v4 unique document ID for Firestore (`UNIQUE INDEX idx_expenses_sync_id`)
- `user_id TEXT` *(v3)* — owning Firebase UID
- `sync_status TEXT NOT NULL DEFAULT 'pending'` *(v3)* — `'pending'` or `'synced'`
- `is_deleted INTEGER NOT NULL DEFAULT 0 CHECK (is_deleted IN (0, 1))` *(v3)* — soft-delete tombstone for cloud propagation

### `app_settings` (v2)
- `setting_key TEXT PRIMARY KEY` (e.g. `'theme_mode'`, `'last_sync_ms_<uid>'`)
- `setting_value TEXT NOT NULL`
- `updated_at_ms INTEGER NOT NULL`

## 3. Firestore Collection Structure
- `users/{uid}/expenses/{syncId}`:
  `month_key`, `category_id`, `title`, `amount_cents`, `expense_date`, `note`, `created_at_ms`, `updated_at_ms`, `is_deleted`
- `users/{uid}/budgets/{monthKey}_{categoryId}`:
  `month_key`, `category_id`, `cap_cents`, `warning_threshold_bps`, `created_at_ms`, `updated_at_ms`

## 4. Query & Sync Rules
1. Local UI queries MUST filter `is_deleted = 0` AND `(user_id IS NULL OR user_id = ?)` (when signed in) so soft-deleted tombstones and other accounts' records remain hidden.
2. Deleting an expense locally sets `is_deleted = 1, sync_status = 'pending', updated_at_ms = now` instead of hard-deleting, allowing sync to propagate the deletion to Firestore.
3. Cloud merges compare `updated_at_ms` inside `db.transaction(...)` (Last-Write-Wins) before updating local SQLite rows and setting `sync_status = 'synced'`.
