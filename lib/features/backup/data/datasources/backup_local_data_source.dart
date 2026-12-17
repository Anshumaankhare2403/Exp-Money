import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:exp_money/core/errors/exceptions.dart';
import 'package:exp_money/core/utils/currency_formatter.dart';
import 'package:exp_money/core/utils/month_key_utils.dart';
import 'package:exp_money/features/backup/domain/entities/backup_format.dart';
import 'package:exp_money/features/backup/domain/entities/backup_operation_result.dart';
import 'package:exp_money/features/budgets/data/models/budget_cap_model.dart';
import 'package:exp_money/features/budgets/domain/entities/budget_alert_level.dart';
import 'package:exp_money/features/budgets/domain/entities/budget_cap.dart';
import 'package:exp_money/features/budgets/domain/services/budget_calculation_service.dart';
import 'package:exp_money/features/expenses/data/models/expense_model.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:exp_money/features/income/data/models/income_model.dart';
import 'package:exp_money/features/income/domain/entities/income_category.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

typedef SaveBackupBytes =
    Future<Uri?> Function({
      required String fileName,
      required Uint8List bytes,
      required String mimeType,
      required String dialogTitle,
    });

typedef PickBackupFile =
    Future<PickedBackupFile?> Function({
      required String dialogTitle,
    });

class PickedBackupFile {
  const PickedBackupFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

abstract interface class BackupLocalDataSource {
  Future<BackupOperationResult?> exportSqliteDatabase();

  Future<BackupOperationResult?> importSqliteDatabase();

  Future<BackupOperationResult?> exportExpensesCsv();

  Future<BackupOperationResult?> exportExpensesExcel();

  Future<BackupOperationResult?> importExpensesCsv();
}

class BackupLocalDataSourceImpl implements BackupLocalDataSource {
  BackupLocalDataSourceImpl(
    this._appDatabase, {
    SaveBackupBytes? saveFileOverride,
    PickBackupFile? pickFileOverride,
    Future<Directory> Function()? tempDirProvider,
    DateTime Function()? nowProvider,
  }) : _saveFile = saveFileOverride ?? _defaultSaveFile,
       _pickFile = pickFileOverride ?? _defaultPickFile,
       _tempDirProvider = tempDirProvider ?? getTemporaryDirectory,
       _nowProvider = nowProvider ?? DateTime.now;

  final AppDatabase _appDatabase;
  final SaveBackupBytes _saveFile;
  final PickBackupFile _pickFile;
  final Future<Directory> Function() _tempDirProvider;
  final DateTime Function() _nowProvider;

  static Future<Uri?> _defaultSaveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    required String dialogTitle,
  }) {
    return FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
      dialogTitle: dialogTitle,
    );
  }

  static Future<PickedBackupFile?> _defaultPickFile({
    required String dialogTitle,
  }) async {
    // Use FileType.any because Android SAF frequently hides `.db` files under custom MIME filters.
    final picked = await FilePicker.pickFile(dialogTitle: dialogTitle);
    if (picked == null) {
      return null;
    }
    final size = await picked.length();
    if (size != null && size > AppConfig.maxImportFileSizeBytes) {
      throw const InvalidBackupFormatException(
        'Selected backup file exceeds the 25 MiB safety limit.',
      );
    }
    final bytes = await picked.readAsBytes();
    return PickedBackupFile(name: picked.name, bytes: bytes);
  }

  static bool hasValidSqliteMagicHeader(Uint8List bytes) {
    const header = AppConfig.sqliteMagicHeaderBytes;
    if (bytes.length < header.length) {
      return false;
    }
    for (var i = 0; i < header.length; i++) {
      if (bytes[i] != header[i]) {
        return false;
      }
    }
    return true;
  }

  /// Encodes expense rows into RFC-4180 CSV bytes with canonical headers.
  static String encodeExpensesToCsv(List<ExpenseModel> models) {
    final rows = <List<dynamic>>[
      AppConfig.csvHeaders,
      for (final model in models)
        <dynamic>[
          model.id ?? '',
          model.monthKey,
          model.expenseDate,
          model.categoryId,
          model.title,
          CurrencyFormatter.formatInputMajor(model.amountCents),
          model.amountCents,
          model.note ?? '',
          model.createdAtMs,
        ],
    ];
    return csv.encode(rows);
  }

  /// Builds a multi-sheet `.xlsx` workbook (`Expenses`, `Monthly Summary`, `Income`, `Cashflow & Savings`).
  static Uint8List encodeExpensesToExcelBytes({
    required List<ExpenseModel> expenses,
    required List<BudgetCapModel> caps,
    List<IncomeModel> incomes = const <IncomeModel>[],
  }) {
    final workbook = Excel.createExcel();
    const expensesSheetName = 'Expenses';
    const summarySheetName = 'Monthly Summary';
    const incomeSheetName = 'Income';
    const cashflowSheetName = 'Cashflow & Savings';

    final defaultSheet = workbook.getDefaultSheet();
    if (defaultSheet != null && defaultSheet != expensesSheetName) {
      workbook.rename(defaultSheet, expensesSheetName);
    }
    workbook.setDefaultSheet(expensesSheetName);

    final headerStyle = CellStyle(
      bold: true,
      fontColorHex: ExcelColor.fromHexString('#FF17333D'),
      backgroundColorHex: ExcelColor.fromHexString('#FF8BBBC9'),
    );
    final amountStyle = CellStyle(numberFormat: NumFormat.standard_39);
    final totalBoldStyle = CellStyle(bold: true);
    final totalAmountStyle = CellStyle(
      bold: true,
      numberFormat: NumFormat.standard_39,
    );

    final expensesSheet = workbook[expensesSheetName];
    const expenseHeaders = <String>[
      'ID',
      'Month',
      'Date',
      'Category',
      'Title',
      'Amount',
      'Amount (Cents)',
      'Note',
    ];
    expensesSheet.appendRow(
      expenseHeaders.map(TextCellValue.new).toList(growable: false),
    );
    for (var col = 0; col < expenseHeaders.length; col++) {
      expensesSheet
              .cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0))
              .cellStyle =
          headerStyle;
    }

    for (var i = 0; i < expenses.length; i++) {
      final item = expenses[i];
      final rowIndex = i + 1;
      final categoryLabel =
          ExpenseCategory.tryFromId(item.categoryId)?.label ?? item.categoryId;

      expensesSheet.appendRow(<CellValue?>[
        if (item.id != null) IntCellValue(item.id!) else TextCellValue(''),
        TextCellValue(item.monthKey),
        TextCellValue(item.expenseDate),
        TextCellValue(categoryLabel),
        TextCellValue(item.title),
        DoubleCellValue(item.amountCents / AppConfig.minorUnitsPerMajor),
        IntCellValue(item.amountCents),
        TextCellValue(item.note ?? ''),
      ]);

      expensesSheet
              .cell(
                CellIndex.indexByColumnRow(
                  columnIndex: 5,
                  rowIndex: rowIndex,
                ),
              )
              .cellStyle =
          amountStyle;
    }

    // Sheet 2: Monthly Summary computed via pure integer minor-unit service
    final summarySheet = workbook[summarySheetName];
    const summaryHeaders = <String>[
      'Month',
      'Category',
      'Spent',
      'Budget Cap',
      'Remaining',
      'Status',
    ];
    summarySheet.appendRow(
      summaryHeaders.map(TextCellValue.new).toList(growable: false),
    );
    for (var col = 0; col < summaryHeaders.length; col++) {
      summarySheet
              .cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0))
              .cellStyle =
          headerStyle;
    }

    final spentByMonth = <String, Map<ExpenseCategory, int>>{};
    for (final item in expenses) {
      final category = ExpenseCategory.tryFromId(item.categoryId);
      if (category == null) continue;
      final map = spentByMonth.putIfAbsent(
        item.monthKey,
        () => <ExpenseCategory, int>{},
      );
      map[category] = (map[category] ?? 0) + item.amountCents;
    }

    final capsByMonth = <String, Map<ExpenseCategory, BudgetCap>>{};
    final overallCapByMonth = <String, int>{};
    for (final cap in caps) {
      if (cap.categoryId == AppConfig.budgetOverallCategoryId) {
        overallCapByMonth[cap.monthKey] = cap.capCents;
        continue;
      }
      final category = ExpenseCategory.tryFromId(cap.categoryId);
      if (category == null) continue;
      final map = capsByMonth.putIfAbsent(
        cap.monthKey,
        () => <ExpenseCategory, BudgetCap>{},
      );
      map[category] = cap.toEntity();
    }

    final incomeByMonth = <String, int>{};
    for (final income in incomes) {
      incomeByMonth[income.monthKey] =
          (incomeByMonth[income.monthKey] ?? 0) + income.amountCents;
    }

    final monthKeys = <String>{
      ...spentByMonth.keys,
      ...capsByMonth.keys,
      ...overallCapByMonth.keys,
    }.toList()..sort();

    const calculator = BudgetCalculationService();
    var summaryRowIndex = 1;
    for (final monthKey in monthKeys) {
      final monthlySummary = calculator.calculate(
        monthKey: monthKey,
        spentByCategoryCents:
            spentByMonth[monthKey] ?? const <ExpenseCategory, int>{},
        capsByCategory:
            capsByMonth[monthKey] ?? const <ExpenseCategory, BudgetCap>{},
        overallCapCents: overallCapByMonth[monthKey] ?? 0,
      );

      for (final category in ExpenseCategory.values) {
        final catSummary = monthlySummary.categorySummaries[category]!;
        final statusLabel = switch (catSummary.alertLevel) {
          BudgetAlertLevel.unset => 'No cap',
          BudgetAlertLevel.normal => 'On track',
          BudgetAlertLevel.warning => 'Near cap',
          BudgetAlertLevel.reached => 'Cap reached',
          BudgetAlertLevel.exceeded => 'Over cap',
        };

        summarySheet.appendRow(<CellValue?>[
          TextCellValue(monthKey),
          TextCellValue(category.label),
          DoubleCellValue(
            catSummary.spentCents / AppConfig.minorUnitsPerMajor,
          ),
          DoubleCellValue(catSummary.capCents / AppConfig.minorUnitsPerMajor),
          DoubleCellValue(
            catSummary.remainingCents / AppConfig.minorUnitsPerMajor,
          ),
          TextCellValue(statusLabel),
        ]);
        for (final col in const <int>[2, 3, 4]) {
          summarySheet
                  .cell(
                    CellIndex.indexByColumnRow(
                      columnIndex: col,
                      rowIndex: summaryRowIndex,
                    ),
                  )
                  .cellStyle =
              amountStyle;
        }
        summaryRowIndex++;
      }

      summarySheet.appendRow(<CellValue?>[
        TextCellValue(monthKey),
        TextCellValue('TOTAL'),
        DoubleCellValue(
          monthlySummary.totalExpenditureCents / AppConfig.minorUnitsPerMajor,
        ),
        DoubleCellValue(
          monthlySummary.totalBudgetCapCents / AppConfig.minorUnitsPerMajor,
        ),
        DoubleCellValue(
          monthlySummary.remainingBalanceCents / AppConfig.minorUnitsPerMajor,
        ),
        TextCellValue(monthlySummary.hasAnyAlert ? 'Alert active' : 'OK'),
      ]);
      for (final col in const <int>[0, 1, 5]) {
        summarySheet
                .cell(
                  CellIndex.indexByColumnRow(
                    columnIndex: col,
                    rowIndex: summaryRowIndex,
                  ),
                )
                .cellStyle =
            totalBoldStyle;
      }
      for (final col in const <int>[2, 3, 4]) {
        summarySheet
                .cell(
                  CellIndex.indexByColumnRow(
                    columnIndex: col,
                    rowIndex: summaryRowIndex,
                  ),
                )
                .cellStyle =
            totalAmountStyle;
      }
      summaryRowIndex++;
    }

    // Sheet 3: Income records
    final incomeSheet = workbook[incomeSheetName];
    const incomeHeaders = <String>[
      'ID',
      'Month',
      'Date',
      'Category',
      'Source',
      'Title',
      'Amount',
      'Amount (Cents)',
      'Note',
    ];
    incomeSheet.appendRow(
      incomeHeaders.map(TextCellValue.new).toList(growable: false),
    );
    for (var col = 0; col < incomeHeaders.length; col++) {
      incomeSheet
              .cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0))
              .cellStyle =
          headerStyle;
    }
    for (var i = 0; i < incomes.length; i++) {
      final item = incomes[i];
      final rowIndex = i + 1;
      incomeSheet.appendRow(<CellValue?>[
        if (item.id != null) IntCellValue(item.id!) else TextCellValue(''),
        TextCellValue(item.monthKey),
        TextCellValue(item.incomeDate),
        TextCellValue(IncomeCategory.fromId(item.categoryId).label),
        TextCellValue(item.sourceName),
        TextCellValue(item.title),
        DoubleCellValue(item.amountCents / AppConfig.minorUnitsPerMajor),
        IntCellValue(item.amountCents),
        TextCellValue(item.note ?? ''),
      ]);
      incomeSheet
              .cell(
                CellIndex.indexByColumnRow(
                  columnIndex: 6,
                  rowIndex: rowIndex,
                ),
              )
              .cellStyle =
          amountStyle;
    }

    // Sheet 4: Monthly Cashflow & Savings
    final cashflowSheet = workbook[cashflowSheetName];
    const cashflowHeaders = <String>[
      'Month',
      'Total Income',
      'Total Expenses',
      'Net Savings',
      'Planned Budget',
    ];
    cashflowSheet.appendRow(
      cashflowHeaders.map(TextCellValue.new).toList(growable: false),
    );
    for (var col = 0; col < cashflowHeaders.length; col++) {
      cashflowSheet
              .cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0))
              .cellStyle =
          headerStyle;
    }
    final cashflowMonths = <String>{
      ...monthKeys,
      ...incomeByMonth.keys,
    }.toList()..sort();
    var cashflowRow = 1;
    for (final monthKey in cashflowMonths) {
      final incCents = incomeByMonth[monthKey] ?? 0;
      final expCents =
          (spentByMonth[monthKey] ?? const <ExpenseCategory, int>{}).values
              .fold<int>(0, (sum, value) => sum + value);
      final netSavingsCents = incCents - expCents;
      final explicitCap = overallCapByMonth[monthKey] ?? 0;
      final catCapSum =
          (capsByMonth[monthKey] ?? const <ExpenseCategory, BudgetCap>{}).values
              .fold<int>(0, (sum, cap) => sum + cap.capCents);
      final plannedCents = explicitCap > 0 ? explicitCap : catCapSum;

      cashflowSheet.appendRow(<CellValue?>[
        TextCellValue(monthKey),
        DoubleCellValue(incCents / AppConfig.minorUnitsPerMajor),
        DoubleCellValue(expCents / AppConfig.minorUnitsPerMajor),
        DoubleCellValue(netSavingsCents / AppConfig.minorUnitsPerMajor),
        DoubleCellValue(plannedCents / AppConfig.minorUnitsPerMajor),
      ]);
      for (final col in const <int>[1, 2, 3, 4]) {
        cashflowSheet
                .cell(
                  CellIndex.indexByColumnRow(
                    columnIndex: col,
                    rowIndex: cashflowRow,
                  ),
                )
                .cellStyle =
            amountStyle;
      }
      cashflowRow++;
    }

    final encoded = workbook.encode();
    if (encoded == null) {
      throw const BackupStorageException('Failed to encode Excel workbook.');
    }
    return Uint8List.fromList(encoded);
  }

  /// Validates and parses CSV rows into [ExpenseModel] entries.
  static List<ExpenseModel> parseExpensesFromCsv(
    String rawContent, {
    required int nowMs,
  }) {
    final sanitized = rawContent.startsWith('\uFEFF')
        ? rawContent.substring(1)
        : rawContent;
    if (sanitized.trim().isEmpty) {
      throw const InvalidBackupFormatException('CSV file is empty.');
    }

    final decodedRows = csv.decodeWithHeaders(sanitized);
    if (decodedRows.isEmpty) {
      return const <ExpenseModel>[];
    }

    final headers = decodedRows.first.headerMap.keys.toSet();
    const requiredHeaders = <String>{
      'month_key',
      'expense_date',
      'category_id',
      'title',
      'amount_cents',
    };
    if (!headers.containsAll(requiredHeaders)) {
      throw const InvalidBackupFormatException(
        'CSV missing required columns (month_key, expense_date, category_id, title, amount_cents).',
      );
    }

    final models = <ExpenseModel>[];
    for (var i = 0; i < decodedRows.length; i++) {
      final row = decodedRows[i];
      final rowNumber = i + 2; // 1-indexed header + 1-indexed row

      final expenseDate = _readCell(row, 'expense_date')?.trim() ?? '';
      if (!MonthKeyUtils.isValidExpenseDate(expenseDate)) {
        throw InvalidBackupFormatException(
          'Invalid expense_date at CSV row $rowNumber.',
        );
      }

      final monthKeyRaw = _readCell(row, 'month_key')?.trim() ?? '';
      final expectedMonthKey = MonthKeyUtils.monthKeyFromExpenseDate(
        expenseDate,
      );
      final monthKey = monthKeyRaw.isEmpty ? expectedMonthKey : monthKeyRaw;
      if (!MonthKeyUtils.isValidMonthKey(monthKey) ||
          monthKey != expectedMonthKey) {
        throw InvalidBackupFormatException(
          'Mismatched month_key at CSV row $rowNumber.',
        );
      }

      final categoryId = _readCell(row, 'category_id')?.trim() ?? '';
      if (ExpenseCategory.tryFromId(categoryId) == null) {
        throw InvalidBackupFormatException(
          'Unsupported category_id "$categoryId" at CSV row $rowNumber.',
        );
      }

      final title = _readCell(row, 'title')?.trim() ?? '';
      if (title.isEmpty || title.length > AppConfig.maxExpenseTitleLength) {
        throw InvalidBackupFormatException(
          'Invalid title at CSV row $rowNumber.',
        );
      }

      final amountCents = int.tryParse(
        _readCell(row, 'amount_cents')?.trim() ?? '',
      );
      if (amountCents == null ||
          amountCents <= 0 ||
          amountCents > AppConfig.maxAmountCents) {
        throw InvalidBackupFormatException(
          'Invalid amount_cents at CSV row $rowNumber.',
        );
      }

      final noteRaw = _readCell(row, 'note')?.trim();
      final note = (noteRaw == null || noteRaw.isEmpty) ? null : noteRaw;
      final createdAtMs =
          int.tryParse(_readCell(row, 'created_at_ms')?.trim() ?? '') ?? nowMs;

      models.add(
        ExpenseModel(
          id: null,
          monthKey: monthKey,
          categoryId: categoryId,
          title: title,
          amountCents: amountCents,
          expenseDate: expenseDate,
          note: note,
          createdAtMs: createdAtMs,
          updatedAtMs: nowMs,
          syncId: const Uuid().v4(),
        ),
      );
    }

    return models;
  }

  static String? _readCell(CsvRow row, String header) {
    final Object? raw = row[header];
    return raw?.toString();
  }

  @override
  Future<BackupOperationResult?> exportSqliteDatabase() async {
    try {
      final db = await _appDatabase.database;
      final dbPath = await _appDatabase.getDatabaseFilePath();
      if (dbPath == inMemoryDatabasePath) {
        throw const BackupStorageException(
          'In-memory test database cannot be exported as a file.',
        );
      }

      final countRows = await db.rawQuery(
        'SELECT COUNT(*) AS cnt FROM ${DatabaseSchema.tableExpenses} WHERE ${DatabaseSchema.colIsDeleted} = 0',
      );
      final expenseCount = (countRows.single['cnt']! as num).toInt();

      late final Uint8List dbBytes;
      try {
        await _appDatabase.checkpointAndClose();
        final file = File(dbPath);
        if (!file.existsSync()) {
          throw const BackupStorageException('Database file does not exist.');
        }
        dbBytes = await file.readAsBytes();
      } finally {
        await _appDatabase.reopen();
      }

      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(_nowProvider());
      final fileName =
          '${AppConfig.dbBackupFilePrefix}$timestamp.${AppConfig.dbBackupExtension}';

      final savedUri = await _saveFile(
        fileName: fileName,
        bytes: dbBytes,
        mimeType: 'application/octet-stream',
        dialogTitle: 'Export ExpMoney SQLite Backup',
      );
      if (savedUri == null) {
        return null;
      }

      return BackupOperationResult(
        format: BackupFormat.sqliteDb,
        recordsProcessed: expenseCount,
        savedFileName: fileName,
      );
    } on AppException {
      rethrow;
    } on FileSystemException catch (e) {
      throw BackupStorageException('Failed to read database backup file', e);
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to prepare database for export', e);
    }
  }

  @override
  Future<BackupOperationResult?> importSqliteDatabase() async {
    File? stagedFile;
    try {
      final picked = await _pickFile(
        dialogTitle: 'Select ExpMoney SQLite (.db) Backup',
      );
      if (picked == null) {
        return null;
      }

      if (picked.bytes.length > AppConfig.maxImportFileSizeBytes) {
        throw const InvalidBackupFormatException(
          'Backup file exceeds maximum supported size.',
        );
      }
      if (!hasValidSqliteMagicHeader(picked.bytes)) {
        throw const InvalidBackupFormatException(
          'Selected file is not a valid SQLite database.',
        );
      }

      final tempDir = await _tempDirProvider();
      stagedFile = File(
        p.join(
          tempDir.path,
          'exp_money_restore_${_nowProvider().millisecondsSinceEpoch}.db',
        ),
      );
      await stagedFile.writeAsBytes(picked.bytes, flush: true);

      final importedExpenseCount = await _validateStagedDatabase(
        stagedFile.path,
      );

      final livePath = await _appDatabase.getDatabaseFilePath();
      if (livePath == inMemoryDatabasePath) {
        throw const BackupStorageException(
          'Cannot overwrite an in-memory test database.',
        );
      }

      final liveFile = File(livePath);
      final rollbackFile = File('$livePath.rollback');

      await _appDatabase.checkpointAndClose();

      try {
        if (liveFile.existsSync()) {
          await liveFile.copy(rollbackFile.path);
        }
        await _deleteSidecars(livePath);
        await stagedFile.copy(livePath);
        await _appDatabase.reopen();
        if (rollbackFile.existsSync()) {
          await rollbackFile.delete();
        }
      } catch (error) {
        if (rollbackFile.existsSync()) {
          await _deleteSidecars(livePath);
          await rollbackFile.copy(livePath);
          await rollbackFile.delete();
        }
        await _appDatabase.reopen();
        rethrow;
      }

      return BackupOperationResult(
        format: BackupFormat.sqliteDb,
        recordsProcessed: importedExpenseCount,
        savedFileName: picked.name,
      );
    } on AppException {
      rethrow;
    } on FileSystemException catch (e) {
      throw BackupStorageException('Failed to swap restored database file', e);
    } on DatabaseException catch (e) {
      throw InvalidBackupFormatException(
        'Backup database failed validation or migration',
        e,
      );
    } finally {
      if (stagedFile != null && stagedFile.existsSync()) {
        try {
          await stagedFile.delete();
        } on FileSystemException {
          // Best-effort temp cleanup.
        }
      }
    }
  }

  @override
  Future<BackupOperationResult?> exportExpensesCsv() async {
    try {
      final db = await _appDatabase.database;
      final rows = await db.query(
        DatabaseSchema.tableExpenses,
        where: '${DatabaseSchema.colIsDeleted} = 0',
        orderBy:
            '${DatabaseSchema.colExpenseDate} ASC, ${DatabaseSchema.colId} ASC',
      );
      final models = rows.map(ExpenseModel.fromRow).toList(growable: false);
      final csvText = encodeExpensesToCsv(models);
      final bytes = Uint8List.fromList(utf8.encode(csvText));

      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(_nowProvider());
      final fileName =
          '${AppConfig.csvExportFilePrefix}$timestamp.${AppConfig.csvBackupExtension}';

      final savedUri = await _saveFile(
        fileName: fileName,
        bytes: bytes,
        mimeType: 'text/csv',
        dialogTitle: 'Export ExpMoney Expenses CSV',
      );
      if (savedUri == null) {
        return null;
      }

      return BackupOperationResult(
        format: BackupFormat.csv,
        recordsProcessed: models.length,
        savedFileName: fileName,
      );
    } on AppException {
      rethrow;
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to read expenses for CSV export', e);
    }
  }

  @override
  Future<BackupOperationResult?> exportExpensesExcel() async {
    try {
      final db = await _appDatabase.database;
      final expenseRows = await db.query(
        DatabaseSchema.tableExpenses,
        where: '${DatabaseSchema.colIsDeleted} = 0',
        orderBy:
            '${DatabaseSchema.colExpenseDate} ASC, ${DatabaseSchema.colId} ASC',
      );
      final capRows = await db.query(
        DatabaseSchema.tableBudgets,
        orderBy: '${DatabaseSchema.colMonthKey} ASC',
      );
      final incomeRows = await db.query(
        DatabaseSchema.tableIncomes,
        where: '${DatabaseSchema.colIsDeleted} = 0',
        orderBy:
            '${DatabaseSchema.colIncomeDate} ASC, ${DatabaseSchema.colId} ASC',
      );

      final expenses = expenseRows
          .map(ExpenseModel.fromRow)
          .toList(growable: false);
      final caps = capRows.map(BudgetCapModel.fromRow).toList(growable: false);
      final incomes = incomeRows
          .map(IncomeModel.fromRow)
          .toList(growable: false);
      final bytes = encodeExpensesToExcelBytes(
        expenses: expenses,
        caps: caps,
        incomes: incomes,
      );

      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(_nowProvider());
      final fileName =
          '${AppConfig.excelExportFilePrefix}$timestamp.${AppConfig.excelBackupExtension}';

      final savedUri = await _saveFile(
        fileName: fileName,
        bytes: bytes,
        mimeType: AppConfig.excelMimeType,
        dialogTitle: 'Export ExpMoney Excel Workbook',
      );
      if (savedUri == null) {
        return null;
      }

      return BackupOperationResult(
        format: BackupFormat.excel,
        recordsProcessed: expenses.length,
        savedFileName: fileName,
      );
    } on AppException {
      rethrow;
    } on DatabaseException catch (e) {
      throw LocalDatabaseException(
        'Failed to read expenses for Excel export',
        e,
      );
    }
  }

  @override
  Future<BackupOperationResult?> importExpensesCsv() async {
    try {
      final picked = await _pickFile(
        dialogTitle: 'Select ExpMoney Expenses (.csv) File',
      );
      if (picked == null) {
        return null;
      }
      if (picked.bytes.length > AppConfig.maxImportFileSizeBytes) {
        throw const InvalidBackupFormatException(
          'CSV file exceeds maximum supported size.',
        );
      }

      final String content;
      try {
        content = utf8.decode(picked.bytes);
      } on FormatException catch (e) {
        throw InvalidBackupFormatException(
          'CSV file is not valid UTF-8 text.',
          e,
        );
      }

      final nowMs = _nowProvider().millisecondsSinceEpoch;
      final models = parseExpensesFromCsv(content, nowMs: nowMs);
      if (models.isEmpty) {
        return BackupOperationResult(
          format: BackupFormat.csv,
          recordsProcessed: 0,
          savedFileName: picked.name,
        );
      }

      final db = await _appDatabase.database;
      await db.transaction((txn) async {
        for (final model in models) {
          await txn.insert(
            DatabaseSchema.tableMonths,
            <String, Object?>{
              DatabaseSchema.colMonthKey: model.monthKey,
              DatabaseSchema.colCreatedAtMs: nowMs,
              DatabaseSchema.colUpdatedAtMs: nowMs,
            },
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
          await txn.insert(
            DatabaseSchema.tableExpenses,
            model.toInsertMap(),
            conflictAlgorithm: ConflictAlgorithm.abort,
          );
        }
      });

      return BackupOperationResult(
        format: BackupFormat.csv,
        recordsProcessed: models.length,
        savedFileName: picked.name,
      );
    } on AppException {
      rethrow;
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to import CSV rows', e);
    }
  }

  Future<int> _validateStagedDatabase(String stagedPath) async {
    final stagedDb = await _appDatabase.activeFactory.openDatabase(
      stagedPath,
      options: OpenDatabaseOptions(readOnly: true),
    );
    try {
      final integrityRows = await stagedDb.rawQuery(
        DatabaseSchema.pragmaIntegrityCheck,
      );
      final integrityStatus = integrityRows.first.values.first?.toString();
      if (integrityStatus != 'ok') {
        throw const InvalidBackupFormatException(
          'SQLite integrity_check failed on backup file.',
        );
      }

      final versionRows = await stagedDb.rawQuery('PRAGMA user_version;');
      final version = (versionRows.first.values.first as num?)?.toInt() ?? 0;
      if (version <= 0 || version > AppConfig.databaseVersion) {
        throw InvalidBackupFormatException(
          'Unsupported backup schema version: $version',
        );
      }

      final tableRows = await stagedDb.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      );
      final foundTables = tableRows
          .map((row) => row['name']?.toString())
          .whereType<String>()
          .toSet();
      if (!foundTables.containsAll(DatabaseSchema.requiredTables)) {
        throw const InvalidBackupFormatException(
          'Backup database is missing required ExpMoney tables.',
        );
      }

      final countRows = await stagedDb.rawQuery(
        'SELECT COUNT(*) AS cnt FROM ${DatabaseSchema.tableExpenses}',
      );
      return (countRows.single['cnt']! as num).toInt();
    } finally {
      await stagedDb.close();
    }
  }

  Future<void> _deleteSidecars(String dbPath) async {
    for (final suffix in const <String>['-wal', '-shm', '-journal']) {
      final sidecar = File('$dbPath$suffix');
      if (sidecar.existsSync()) {
        await sidecar.delete();
      }
    }
  }
}
