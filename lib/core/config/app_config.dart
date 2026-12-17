/// Central immutable configuration for the offline-only ExpMoney application.
abstract final class AppConfig {
  // Application Identity
  static const String appName = 'ExpMoney';

  // Local SQLite Configuration
  static const String databaseDirectoryName = 'database';
  static const String databaseFileName = 'exp_money.db';
  static const String receiptsDirectoryName = 'receipts';
  static const int databaseVersion = 4;
  static const int maxReceiptImageSizeBytes = 10 * 1024 * 1024; // 10 MiB guard

  // App Settings Keys
  static const String settingThemeModeKey = 'theme_mode';
  static const String settingLastSyncPrefix = 'last_sync_ms_';
  static const String settingOpeningBalancePrefix = 'opening_balance_cents_';
  static const String settingOpeningBalanceLocalSuffix = 'local';
  static const String settingUserProfileTypePrefix = 'user_profile_type_';

  // Cloud Sync & Firestore Constants
  static const String syncStatusPending = 'pending';
  static const String syncStatusSynced = 'synced';
  static const String firestoreUsersCollection = 'users';
  static const String firestoreExpensesCollection = 'expenses';
  static const String firestoreBudgetsCollection = 'budgets';
  static const String firestoreIncomesCollection = 'incomes';
  static const String firestoreIncomeSourcesCollection = 'income_sources';

  // Core & Extended Expense Category IDs
  static const String categoryFixedId = 'fixed';
  static const String categoryFunId = 'fun';
  static const String categoryUnexpectedId = 'unexpected';
  static const String categoryFoodId = 'food';
  static const String categoryTravelId = 'travel';
  static const String categoryShoppingId = 'shopping';
  static const String categoryBillsId = 'bills';
  static const String categoryEducationId = 'education';
  static const String categoryOtherId = 'other';
  static const String budgetOverallCategoryId = 'overall';

  // Income Category IDs
  static const String incomeSalaryId = 'salary';
  static const String incomeBusinessId = 'business';
  static const String incomeFreelanceId = 'freelance';
  static const String incomeInvestmentId = 'investment';
  static const String incomeRentalId = 'rental';
  static const String incomeGiftId = 'gift';
  static const String incomeOtherId = 'other';

  // Budget Threshold Rules (Basis Points: 10000 = 100.00%)
  static const int basisPointsTotal = 10000;
  static const int defaultWarningThresholdBps = 8000; // 80% warning alert
  static const int minWarningThresholdBps = 100; // 1% minimum configurable
  static const int maxWarningThresholdBps = 10000; // 100% maximum

  // Currency & Minor Unit Configuration
  static const String defaultLocale = 'en_IN';
  static const String defaultCurrencyCode = 'INR';
  static const String defaultCurrencySymbol = '₹';
  static const int currencyDecimalDigits = 2;
  static const int minorUnitsPerMajor = 100;

  // Canonical Date & Month Formats (Timezone-immune string formats)
  static const String monthKeyPattern = 'yyyy-MM';
  static const String expenseDatePattern = 'yyyy-MM-dd';

  // Validation Limits
  static const int maxExpenseTitleLength = 80;
  static const int maxExpenseNoteLength = 250;
  static const int maxAmountCents = 99999999999; // 999,999,999.99

  // Local Backup & Export Configuration
  static const String dbBackupExtension = 'db';
  static const String csvBackupExtension = 'csv';
  static const String excelBackupExtension = 'xlsx';
  static const String dbBackupFilePrefix = 'exp_money_backup_';
  static const String csvExportFilePrefix = 'exp_money_expenses_';
  static const String excelExportFilePrefix = 'exp_money_expenses_';
  static const String excelMimeType =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
  static const int maxImportFileSizeBytes = 25 * 1024 * 1024; // 25 MiB guard

  /// Standard 16-byte SQLite file header prefix ("SQLite format 3\0").
  static const List<int> sqliteMagicHeaderBytes = <int>[
    0x53,
    0x51,
    0x4C,
    0x69,
    0x74,
    0x65,
    0x20,
    0x66,
    0x6F,
    0x72,
    0x6D,
    0x61,
    0x74,
    0x20,
    0x33,
    0x00,
  ];

  /// Ordered header row for offline CSV round-trip exports and imports.
  static const List<String> csvHeaders = <String>[
    'id',
    'month_key',
    'expense_date',
    'category_id',
    'title',
    'amount_major',
    'amount_cents',
    'note',
    'created_at_ms',
  ];
}
