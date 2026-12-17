import 'package:exp_money/core/config/app_config.dart';

/// Canonical SQLite table names, column identifiers, and DDL statements.
abstract final class DatabaseSchema {
  // Table Names
  static const String tableCategories = 'categories';
  static const String tableMonths = 'months';
  static const String tableBudgets = 'budgets';
  static const String tableExpenses = 'expenses';
  static const String tableIncomes = 'incomes';
  static const String tableIncomeSources = 'income_sources';
  static const String tableAppSettings = 'app_settings';

  // Common Columns
  static const String colId = 'id';
  static const String colMonthKey = 'month_key';
  static const String colCategoryId = 'category_id';
  static const String colCreatedAtMs = 'created_at_ms';
  static const String colUpdatedAtMs = 'updated_at_ms';
  static const String colSyncId = 'sync_id';
  static const String colUserId = 'user_id';
  static const String colSyncStatus = 'sync_status';
  static const String colIsDeleted = 'is_deleted';

  // Categories Columns
  static const String colCategoryName = 'name';
  static const String colSortOrder = 'sort_order';
  static const String colIsSystem = 'is_system';
  static const String colIsActive = 'is_active';

  // Months Columns
  static const String colMonthNotes = 'notes';

  // Budgets Columns
  static const String colCapCents = 'cap_cents';
  static const String colWarningThresholdBps = 'warning_threshold_bps';

  // Expenses Columns
  static const String colTitle = 'title';
  static const String colAmountCents = 'amount_cents';
  static const String colExpenseDate = 'expense_date';
  static const String colNote = 'note';
  static const String colReceiptPath = 'receipt_path';

  // Income & Sources Columns
  static const String colSourceId = 'source_id';
  static const String colSourceName = 'source_name';
  static const String colIncomeDate = 'income_date';

  // App Settings Columns
  static const String colSettingKey = 'setting_key';
  static const String colSettingValue = 'setting_value';

  // Connection Pragmas
  static const String pragmaEnableForeignKeys = 'PRAGMA foreign_keys = ON;';
  static const String pragmaWalMode = 'PRAGMA journal_mode = WAL;';
  static const String pragmaWalCheckpointTruncate =
      'PRAGMA wal_checkpoint(TRUNCATE);';
  static const String pragmaIntegrityCheck = 'PRAGMA integrity_check;';

  static const String createCategoriesTable =
      '''
    CREATE TABLE $tableCategories (
      $colId TEXT PRIMARY KEY,
      $colCategoryName TEXT NOT NULL UNIQUE,
      $colSortOrder INTEGER NOT NULL DEFAULT 0,
      $colIsSystem INTEGER NOT NULL DEFAULT 1 CHECK ($colIsSystem IN (0, 1)),
      $colIsActive INTEGER NOT NULL DEFAULT 1 CHECK ($colIsActive IN (0, 1)),
      $colCreatedAtMs INTEGER NOT NULL
    )
  ''';

  static const String createMonthsTable =
      '''
    CREATE TABLE $tableMonths (
      $colMonthKey TEXT PRIMARY KEY
        CHECK (
          $colMonthKey GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]'
          AND CAST(substr($colMonthKey, 6, 2) AS INTEGER) BETWEEN 1 AND 12
        ),
      $colMonthNotes TEXT,
      $colCreatedAtMs INTEGER NOT NULL,
      $colUpdatedAtMs INTEGER NOT NULL
    )
  ''';

  static const String createBudgetsTable =
      '''
    CREATE TABLE $tableBudgets (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colMonthKey TEXT NOT NULL,
      $colCategoryId TEXT NOT NULL,
      $colCapCents INTEGER NOT NULL CHECK ($colCapCents >= 0),
      $colWarningThresholdBps INTEGER NOT NULL
        DEFAULT ${AppConfig.defaultWarningThresholdBps}
        CHECK (
          $colWarningThresholdBps BETWEEN
            ${AppConfig.minWarningThresholdBps}
            AND ${AppConfig.maxWarningThresholdBps}
        ),
      $colCreatedAtMs INTEGER NOT NULL,
      $colUpdatedAtMs INTEGER NOT NULL,
      UNIQUE ($colMonthKey, $colCategoryId),
      FOREIGN KEY ($colMonthKey)
        REFERENCES $tableMonths ($colMonthKey)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
      FOREIGN KEY ($colCategoryId)
        REFERENCES $tableCategories ($colId)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
    )
  ''';

  static const String createExpensesTable =
      '''
    CREATE TABLE $tableExpenses (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colMonthKey TEXT NOT NULL,
      $colCategoryId TEXT NOT NULL,
      $colTitle TEXT NOT NULL CHECK (length(trim($colTitle)) > 0),
      $colAmountCents INTEGER NOT NULL CHECK ($colAmountCents > 0),
      $colExpenseDate TEXT NOT NULL
        CHECK ($colExpenseDate GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'),
      $colNote TEXT,
      $colCreatedAtMs INTEGER NOT NULL,
      $colUpdatedAtMs INTEGER NOT NULL,
      FOREIGN KEY ($colMonthKey)
        REFERENCES $tableMonths ($colMonthKey)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
      FOREIGN KEY ($colCategoryId)
        REFERENCES $tableCategories ($colId)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
    )
  ''';

  static const String createIndexExpensesMonthDate =
      '''
    CREATE INDEX idx_expenses_month_date
      ON $tableExpenses ($colMonthKey, $colExpenseDate DESC, $colCreatedAtMs DESC)
  ''';

  static const String createIndexExpensesMonthCategory =
      '''
    CREATE INDEX idx_expenses_month_category
      ON $tableExpenses ($colMonthKey, $colCategoryId)
  ''';

  static const String createIndexBudgetsMonth =
      '''
    CREATE INDEX idx_budgets_month
      ON $tableBudgets ($colMonthKey)
  ''';

  static const String createAppSettingsTable =
      '''
    CREATE TABLE IF NOT EXISTS $tableAppSettings (
      $colSettingKey TEXT PRIMARY KEY,
      $colSettingValue TEXT NOT NULL,
      $colUpdatedAtMs INTEGER NOT NULL
    )
  ''';

  // v3 Cloud Sync Schema Additions
  static const String alterBudgetsAddSyncId =
      'ALTER TABLE $tableBudgets ADD COLUMN $colSyncId TEXT';
  static const String alterBudgetsAddUserId =
      'ALTER TABLE $tableBudgets ADD COLUMN $colUserId TEXT';
  static const String alterBudgetsAddSyncStatus =
      "ALTER TABLE $tableBudgets ADD COLUMN $colSyncStatus TEXT NOT NULL DEFAULT '${AppConfig.syncStatusPending}'";
  static const String createIndexBudgetsSyncId =
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_budgets_sync_id ON $tableBudgets ($colSyncId)';
  static const String createIndexBudgetsSyncPending =
      'CREATE INDEX IF NOT EXISTS idx_budgets_sync_pending ON $tableBudgets ($colSyncStatus, $colUserId)';

  static const String alterExpensesAddSyncId =
      'ALTER TABLE $tableExpenses ADD COLUMN $colSyncId TEXT';
  static const String alterExpensesAddUserId =
      'ALTER TABLE $tableExpenses ADD COLUMN $colUserId TEXT';
  static const String alterExpensesAddSyncStatus =
      "ALTER TABLE $tableExpenses ADD COLUMN $colSyncStatus TEXT NOT NULL DEFAULT '${AppConfig.syncStatusPending}'";
  static const String alterExpensesAddIsDeleted =
      'ALTER TABLE $tableExpenses ADD COLUMN $colIsDeleted INTEGER NOT NULL DEFAULT 0 CHECK ($colIsDeleted IN (0, 1))';
  static const String createIndexExpensesSyncId =
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_expenses_sync_id ON $tableExpenses ($colSyncId)';
  static const String createIndexExpensesSyncPending =
      'CREATE INDEX IF NOT EXISTS idx_expenses_sync_pending ON $tableExpenses ($colSyncStatus, $colUserId)';

  // v4 Financial Overview, Income Management & Receipt Attachments
  static const String alterExpensesAddReceiptPath =
      'ALTER TABLE $tableExpenses ADD COLUMN $colReceiptPath TEXT';

  static const String createIncomeSourcesTable =
      '''
    CREATE TABLE IF NOT EXISTS $tableIncomeSources (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colCategoryName TEXT NOT NULL,
      $colCategoryId TEXT NOT NULL,
      $colIsSystem INTEGER NOT NULL DEFAULT 0 CHECK ($colIsSystem IN (0, 1)),
      $colIsActive INTEGER NOT NULL DEFAULT 1 CHECK ($colIsActive IN (0, 1)),
      $colCreatedAtMs INTEGER NOT NULL,
      $colUpdatedAtMs INTEGER NOT NULL,
      $colSyncId TEXT,
      $colUserId TEXT,
      $colSyncStatus TEXT NOT NULL DEFAULT '${AppConfig.syncStatusPending}',
      $colIsDeleted INTEGER NOT NULL DEFAULT 0 CHECK ($colIsDeleted IN (0, 1))
    )
  ''';

  static const String createIndexIncomeSourcesSyncId =
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_income_sources_sync_id ON $tableIncomeSources ($colSyncId)';

  static const String createIncomesTable =
      '''
    CREATE TABLE IF NOT EXISTS $tableIncomes (
      $colId INTEGER PRIMARY KEY AUTOINCREMENT,
      $colMonthKey TEXT NOT NULL,
      $colCategoryId TEXT NOT NULL,
      $colSourceId INTEGER,
      $colSourceName TEXT NOT NULL,
      $colTitle TEXT NOT NULL CHECK (length(trim($colTitle)) > 0),
      $colAmountCents INTEGER NOT NULL CHECK ($colAmountCents > 0),
      $colIncomeDate TEXT NOT NULL
        CHECK ($colIncomeDate GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'),
      $colNote TEXT,
      $colCreatedAtMs INTEGER NOT NULL,
      $colUpdatedAtMs INTEGER NOT NULL,
      $colSyncId TEXT,
      $colUserId TEXT,
      $colSyncStatus TEXT NOT NULL DEFAULT '${AppConfig.syncStatusPending}',
      $colIsDeleted INTEGER NOT NULL DEFAULT 0 CHECK ($colIsDeleted IN (0, 1)),
      FOREIGN KEY ($colMonthKey)
        REFERENCES $tableMonths ($colMonthKey)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
      FOREIGN KEY ($colSourceId)
        REFERENCES $tableIncomeSources ($colId)
        ON DELETE SET NULL
        ON UPDATE CASCADE
    )
  ''';

  static const String createIndexIncomesMonthDate =
      'CREATE INDEX IF NOT EXISTS idx_incomes_month_date ON $tableIncomes ($colMonthKey, $colIncomeDate DESC, $colCreatedAtMs DESC)';

  static const String createIndexIncomesSyncId =
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_incomes_sync_id ON $tableIncomes ($colSyncId)';

  static const String createIndexIncomesSyncPending =
      'CREATE INDEX IF NOT EXISTS idx_incomes_sync_pending ON $tableIncomes ($colSyncStatus, $colUserId)';

  static const List<String> allV1DdlStatements = <String>[
    createCategoriesTable,
    createMonthsTable,
    createBudgetsTable,
    createExpensesTable,
    createIndexExpensesMonthDate,
    createIndexExpensesMonthCategory,
    createIndexBudgetsMonth,
  ];

  static const List<String> requiredTables = <String>[
    tableCategories,
    tableMonths,
    tableBudgets,
    tableExpenses,
  ];
}
