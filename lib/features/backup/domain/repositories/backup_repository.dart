import 'package:exp_money/features/backup/domain/entities/backup_operation_result.dart';

/// Offline device-local export/import contract using Android SAF (`file_picker`).
abstract interface class BackupRepository {
  /// Checkpoints WAL, closes DB safely, writes `.db` bytes via SAF, reopens DB.
  Future<BackupOperationResult?> exportSqliteDatabase();

  /// Validates magic header + `PRAGMA integrity_check` + tables, swaps DB atomically.
  Future<BackupOperationResult?> importSqliteDatabase();

  /// Exports all expenses chronologically via `csv` and SAF `bytes`.
  Future<BackupOperationResult?> exportExpensesCsv();

  /// Exports a multi-sheet Excel workbook (`.xlsx`) via SAF `bytes`.
  Future<BackupOperationResult?> exportExpensesExcel();

  /// Imports validated CSV rows inside a single SQLite transaction.
  Future<BackupOperationResult?> importExpensesCsv();
}
