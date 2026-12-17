import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/core/errors/exceptions.dart';
import 'package:exp_money/features/backup/data/datasources/backup_local_data_source.dart';
import 'package:exp_money/features/backup/domain/entities/backup_format.dart';
import 'package:exp_money/features/budgets/data/datasources/budget_local_data_source.dart';
import 'package:exp_money/features/budgets/data/models/budget_cap_model.dart';
import 'package:exp_money/features/expenses/data/datasources/expense_local_data_source.dart';
import 'package:exp_money/features/expenses/data/models/expense_model.dart';
import 'package:exp_money/features/income/data/datasources/income_local_data_source.dart';
import 'package:exp_money/features/income/data/models/income_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_database_factory.dart';

void main() {
  late Directory tempDir;
  late AppDatabase appDatabase;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('exp_money_backup_test_');
    appDatabase = createFileTestDatabase(
      tempDir,
      nowMillisProvider: () => 5000,
    );
  });

  tearDown(() async {
    await appDatabase.checkpointAndClose();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('exports and imports CSV inside an atomic transaction', () async {
    final expenseDs = ExpenseLocalDataSourceImpl(appDatabase);
    await expenseDs.insert(
      const ExpenseModel(
        id: null,
        monthKey: '2026-12',
        categoryId: 'fixed',
        title: 'Groceries, Weekly',
        amountCents: 245050,
        expenseDate: '2026-12-03',
        note: 'Organic market',
        createdAtMs: 5000,
        updatedAtMs: 5000,
      ),
    );

    Uint8List? exportedBytes;
    final backupDs = BackupLocalDataSourceImpl(
      appDatabase,
      tempDirProvider: () async => tempDir,
      nowProvider: () => DateTime(2026, 12, 16, 12),
      saveFileOverride:
          ({
            required fileName,
            required bytes,
            required mimeType,
            required dialogTitle,
          }) async {
            exportedBytes = bytes;
            return Uri.file('${tempDir.path}/$fileName');
          },
      pickFileOverride: ({required dialogTitle}) async {
        return PickedBackupFile(name: 'import.csv', bytes: exportedBytes!);
      },
    );

    final exportResult = await backupDs.exportExpensesCsv();
    expect(exportResult, isNotNull);
    expect(exportResult!.format, BackupFormat.csv);
    expect(exportResult.recordsProcessed, 1);

    // Clear expenses then re-import from CSV bytes
    final db = await appDatabase.database;
    await db.delete('expenses');

    final importResult = await backupDs.importExpensesCsv();
    expect(importResult, isNotNull);
    expect(importResult!.recordsProcessed, 1);

    final restored = await expenseDs.fetchByMonth('2026-12');
    expect(restored.length, 1);
    expect(restored.single.title, 'Groceries, Weekly');
    expect(restored.single.amountCents, 245050);
  });

  test(
    'exports and restores full SQLite .db file and rejects corrupt headers',
    () async {
      final expenseDs = ExpenseLocalDataSourceImpl(appDatabase);
      await expenseDs.insert(
        const ExpenseModel(
          id: null,
          monthKey: '2026-12',
          categoryId: 'unexpected',
          title: 'Flat Tire',
          amountCents: 85000,
          expenseDate: '2026-12-10',
          note: null,
          createdAtMs: 5000,
          updatedAtMs: 5000,
        ),
      );

      Uint8List? savedDbBytes;
      var returnCorruptFile = false;

      final backupDs = BackupLocalDataSourceImpl(
        appDatabase,
        tempDirProvider: () async => tempDir,
        nowProvider: () => DateTime(2026, 12, 16, 12),
        saveFileOverride:
            ({
              required fileName,
              required bytes,
              required mimeType,
              required dialogTitle,
            }) async {
              savedDbBytes = bytes;
              return Uri.file('${tempDir.path}/$fileName');
            },
        pickFileOverride: ({required dialogTitle}) async {
          if (returnCorruptFile) {
            return PickedBackupFile(
              name: 'bad.db',
              bytes: Uint8List.fromList(utf8.encode('not-a-sqlite-file')),
            );
          }
          return PickedBackupFile(name: 'backup.db', bytes: savedDbBytes!);
        },
      );

      final exportResult = await backupDs.exportSqliteDatabase();
      expect(exportResult, isNotNull);
      expect(exportResult!.recordsProcessed, 1);
      expect(
        BackupLocalDataSourceImpl.hasValidSqliteMagicHeader(savedDbBytes!),
        isTrue,
      );

      // Corrupt backup must be rejected before modifying live database
      returnCorruptFile = true;
      await expectLater(
        backupDs.importSqliteDatabase(),
        throwsA(isA<InvalidBackupFormatException>()),
      );

      // Mutate live database, then restore snapshot
      final db = await appDatabase.database;
      await db.delete('expenses');
      expect(await expenseDs.fetchByMonth('2026-12'), isEmpty);

      returnCorruptFile = false;
      final importResult = await backupDs.importSqliteDatabase();
      expect(importResult, isNotNull);
      expect(importResult!.recordsProcessed, 1);

      final restored = await expenseDs.fetchByMonth('2026-12');
      expect(restored.length, 1);
      expect(restored.single.title, 'Flat Tire');
    },
  );

  test(
    'exports multi-sheet Excel (.xlsx) workbook with summary totals',
    () async {
      final expenseDs = ExpenseLocalDataSourceImpl(appDatabase);
      final budgetDs = BudgetLocalDataSourceImpl(appDatabase);
      final incomeDs = IncomeLocalDataSourceImpl(appDatabase);

      await budgetDs.upsertCap(
        const BudgetCapModel(
          id: null,
          monthKey: '2026-12',
          categoryId: 'fixed',
          capCents: 100000,
          warningThresholdBps: 8000,
          createdAtMs: 5000,
          updatedAtMs: 5000,
        ),
      );
      await expenseDs.insert(
        const ExpenseModel(
          id: null,
          monthKey: '2026-12',
          categoryId: 'fixed',
          title: 'Fiber Internet',
          amountCents: 85000,
          expenseDate: '2026-12-04',
          note: 'Monthly plan',
          createdAtMs: 5000,
          updatedAtMs: 5000,
        ),
      );
      await incomeDs.insert(
        const IncomeModel(
          id: null,
          monthKey: '2026-12',
          categoryId: 'salary',
          sourceId: null,
          sourceName: 'Primary Salary',
          title: 'Monthly Salary',
          amountCents: 500000,
          incomeDate: '2026-12-01',
          note: null,
          createdAtMs: 5000,
          updatedAtMs: 5000,
        ),
      );

      Uint8List? excelBytes;
      String? savedFileName;
      final backupDs = BackupLocalDataSourceImpl(
        appDatabase,
        tempDirProvider: () async => tempDir,
        nowProvider: () => DateTime(2026, 12, 16, 18),
        saveFileOverride:
            ({
              required fileName,
              required bytes,
              required mimeType,
              required dialogTitle,
            }) async {
              excelBytes = bytes;
              savedFileName = fileName;
              return Uri.file('${tempDir.path}/$fileName');
            },
      );

      final result = await backupDs.exportExpensesExcel();
      expect(result, isNotNull);
      expect(result!.format, BackupFormat.excel);
      expect(result.recordsProcessed, 1);
      expect(savedFileName, endsWith('.xlsx'));
      expect(excelBytes, isNotNull);

      final decoded = Excel.decodeBytes(excelBytes!);
      expect(
        decoded.tables.keys,
        containsAll(<String>[
          'Expenses',
          'Monthly Summary',
          'Income',
          'Cashflow & Savings',
        ]),
      );

      final expensesSheet = decoded.tables['Expenses']!;
      expect(expensesSheet.maxRows, 2);
      expect(
        (expensesSheet.rows[1][4]!.value! as TextCellValue).value.toString(),
        'Fiber Internet',
      );
      expect(
        _readNumericCell(expensesSheet.rows[1][5]!.value),
        850.0,
      );
      expect(
        (expensesSheet.rows[1][6]!.value! as IntCellValue).value,
        85000,
      );

      final summarySheet = decoded.tables['Monthly Summary']!;
      expect(summarySheet.maxRows, 11);
      expect(
        (summarySheet.rows[1][1]!.value! as TextCellValue).value.toString(),
        'Fixed',
      );
      expect(
        (summarySheet.rows[1][5]!.value! as TextCellValue).value.toString(),
        'Near cap',
      );
      expect(
        (summarySheet.rows[10][1]!.value! as TextCellValue).value.toString(),
        'TOTAL',
      );
      expect(
        _readNumericCell(summarySheet.rows[10][2]!.value),
        850.0,
      );
      expect(
        _readNumericCell(summarySheet.rows[10][3]!.value),
        1000.0,
      );
      expect(
        _readNumericCell(summarySheet.rows[10][4]!.value),
        150.0,
      );

      final incomeSheet = decoded.tables['Income']!;
      expect(incomeSheet.maxRows, 2);
      expect(
        (incomeSheet.rows[1][5]!.value! as TextCellValue).value.toString(),
        'Monthly Salary',
      );
      expect(_readNumericCell(incomeSheet.rows[1][6]!.value), 5000.0);

      final cashflowSheet = decoded.tables['Cashflow & Savings']!;
      expect(cashflowSheet.maxRows, 2);
      expect(_readNumericCell(cashflowSheet.rows[1][1]!.value), 5000.0);
      expect(_readNumericCell(cashflowSheet.rows[1][2]!.value), 850.0);
      expect(_readNumericCell(cashflowSheet.rows[1][3]!.value), 4150.0);
    },
  );
}

double _readNumericCell(CellValue? cell) {
  return switch (cell) {
    DoubleCellValue(:final value) => value,
    IntCellValue(:final value) => value.toDouble(),
    _ => throw StateError('Unexpected numeric cell value: $cell'),
  };
}
