import 'package:exp_money/features/backup/data/datasources/backup_local_data_source.dart';
import 'package:exp_money/features/backup/domain/entities/backup_operation_result.dart';
import 'package:exp_money/features/backup/domain/repositories/backup_repository.dart';

class BackupRepositoryImpl implements BackupRepository {
  const BackupRepositoryImpl(this._localDataSource);

  final BackupLocalDataSource _localDataSource;

  @override
  Future<BackupOperationResult?> exportSqliteDatabase() =>
      _localDataSource.exportSqliteDatabase();

  @override
  Future<BackupOperationResult?> importSqliteDatabase() =>
      _localDataSource.importSqliteDatabase();

  @override
  Future<BackupOperationResult?> exportExpensesCsv() =>
      _localDataSource.exportExpensesCsv();

  @override
  Future<BackupOperationResult?> exportExpensesExcel() =>
      _localDataSource.exportExpensesExcel();

  @override
  Future<BackupOperationResult?> importExpensesCsv() =>
      _localDataSource.importExpensesCsv();
}
