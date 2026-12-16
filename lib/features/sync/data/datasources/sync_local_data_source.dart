import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:exp_money/core/errors/exceptions.dart';
import 'package:exp_money/features/budgets/data/models/budget_cap_model.dart';
import 'package:exp_money/features/expenses/data/models/expense_model.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class SyncLocalDataSource {
  Future<void> claimUnownedRecords(String userId);

  Future<List<ExpenseModel>> fetchPendingExpenses(String userId);

  Future<List<BudgetCapModel>> fetchPendingBudgets(String userId);

  Future<void> markExpensesSynced(List<int> ids);

  Future<void> markBudgetsSynced(List<int> ids);

  Future<({int mergedExpenses, int mergedBudgets})> mergeRemoteRecords({
    required String userId,
    required List<ExpenseModel> remoteExpenses,
    required List<BudgetCapModel> remoteBudgets,
  });

  Future<int?> readLastSyncMs(String userId);

  Future<void> writeLastSyncMs(String userId, int timestampMs);

  Future<void> clearSyncedUserData(String userId);
}

class SyncLocalDataSourceImpl implements SyncLocalDataSource {
  const SyncLocalDataSourceImpl(this._appDatabase);

  final AppDatabase _appDatabase;

  @override
  Future<void> claimUnownedRecords(String userId) async {
    try {
      final db = await _appDatabase.database;
      await db.transaction((txn) async {
        await txn.update(
          DatabaseSchema.tableExpenses,
          <String, Object?>{DatabaseSchema.colUserId: userId},
          where: '${DatabaseSchema.colUserId} IS NULL',
        );
        await txn.update(
          DatabaseSchema.tableBudgets,
          <String, Object?>{DatabaseSchema.colUserId: userId},
          where: '${DatabaseSchema.colUserId} IS NULL',
        );
      });
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to claim offline records', e);
    }
  }

  @override
  Future<List<ExpenseModel>> fetchPendingExpenses(String userId) async {
    try {
      final db = await _appDatabase.database;
      final rows = await db.query(
        DatabaseSchema.tableExpenses,
        where:
            '${DatabaseSchema.colUserId} = ? AND ${DatabaseSchema.colSyncStatus} = ?',
        whereArgs: <Object?>[userId, AppConfig.syncStatusPending],
      );
      return rows.map(ExpenseModel.fromRow).toList(growable: false);
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to read pending expenses', e);
    }
  }

  @override
  Future<List<BudgetCapModel>> fetchPendingBudgets(String userId) async {
    try {
      final db = await _appDatabase.database;
      final rows = await db.query(
        DatabaseSchema.tableBudgets,
        where:
            '${DatabaseSchema.colUserId} = ? AND ${DatabaseSchema.colSyncStatus} = ?',
        whereArgs: <Object?>[userId, AppConfig.syncStatusPending],
      );
      return rows.map(BudgetCapModel.fromRow).toList(growable: false);
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to read pending budget caps', e);
    }
  }

  @override
  Future<void> markExpensesSynced(List<int> ids) async {
    if (ids.isEmpty) {
      return;
    }
    try {
      final db = await _appDatabase.database;
      final placeholders = List<String>.filled(ids.length, '?').join(', ');
      await db.rawUpdate(
        '''
        UPDATE ${DatabaseSchema.tableExpenses}
        SET ${DatabaseSchema.colSyncStatus} = ?
        WHERE ${DatabaseSchema.colId} IN ($placeholders)
        ''',
        <Object?>[AppConfig.syncStatusSynced, ...ids],
      );
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to mark expenses synced', e);
    }
  }

  @override
  Future<void> markBudgetsSynced(List<int> ids) async {
    if (ids.isEmpty) {
      return;
    }
    try {
      final db = await _appDatabase.database;
      final placeholders = List<String>.filled(ids.length, '?').join(', ');
      await db.rawUpdate(
        '''
        UPDATE ${DatabaseSchema.tableBudgets}
        SET ${DatabaseSchema.colSyncStatus} = ?
        WHERE ${DatabaseSchema.colId} IN ($placeholders)
        ''',
        <Object?>[AppConfig.syncStatusSynced, ...ids],
      );
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to mark budgets synced', e);
    }
  }

  @override
  Future<({int mergedExpenses, int mergedBudgets})> mergeRemoteRecords({
    required String userId,
    required List<ExpenseModel> remoteExpenses,
    required List<BudgetCapModel> remoteBudgets,
  }) async {
    try {
      final db = await _appDatabase.database;
      var mergedExpenses = 0;
      var mergedBudgets = 0;

      await db.transaction((txn) async {
        for (final remote in remoteBudgets) {
          await txn.insert(
            DatabaseSchema.tableMonths,
            <String, Object?>{
              DatabaseSchema.colMonthKey: remote.monthKey,
              DatabaseSchema.colCreatedAtMs: remote.createdAtMs,
              DatabaseSchema.colUpdatedAtMs: remote.updatedAtMs,
            },
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );

          final existingRows = await txn.query(
            DatabaseSchema.tableBudgets,
            where:
                '${DatabaseSchema.colMonthKey} = ? AND ${DatabaseSchema.colCategoryId} = ?',
            whereArgs: <Object?>[remote.monthKey, remote.categoryId],
            limit: 1,
          );

          if (existingRows.isEmpty) {
            await txn.insert(
              DatabaseSchema.tableBudgets,
              <String, Object?>{
                DatabaseSchema.colMonthKey: remote.monthKey,
                DatabaseSchema.colCategoryId: remote.categoryId,
                DatabaseSchema.colCapCents: remote.capCents,
                DatabaseSchema.colWarningThresholdBps:
                    remote.warningThresholdBps,
                DatabaseSchema.colCreatedAtMs: remote.createdAtMs,
                DatabaseSchema.colUpdatedAtMs: remote.updatedAtMs,
                DatabaseSchema.colSyncId:
                    remote.syncId ?? '${remote.monthKey}_${remote.categoryId}',
                DatabaseSchema.colUserId: userId,
                DatabaseSchema.colSyncStatus: AppConfig.syncStatusSynced,
              },
            );
            mergedBudgets++;
          } else {
            final local = BudgetCapModel.fromRow(existingRows.single);
            if (remote.updatedAtMs > local.updatedAtMs) {
              await txn.update(
                DatabaseSchema.tableBudgets,
                <String, Object?>{
                  DatabaseSchema.colCapCents: remote.capCents,
                  DatabaseSchema.colWarningThresholdBps:
                      remote.warningThresholdBps,
                  DatabaseSchema.colUpdatedAtMs: remote.updatedAtMs,
                  DatabaseSchema.colUserId: userId,
                  DatabaseSchema.colSyncStatus: AppConfig.syncStatusSynced,
                },
                where: '${DatabaseSchema.colId} = ?',
                whereArgs: <Object?>[local.id],
              );
              mergedBudgets++;
            }
          }
        }

        for (final remote in remoteExpenses) {
          final syncId = remote.syncId;
          if (syncId == null || syncId.isEmpty) {
            continue;
          }

          await txn.insert(
            DatabaseSchema.tableMonths,
            <String, Object?>{
              DatabaseSchema.colMonthKey: remote.monthKey,
              DatabaseSchema.colCreatedAtMs: remote.createdAtMs,
              DatabaseSchema.colUpdatedAtMs: remote.updatedAtMs,
            },
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );

          final existingRows = await txn.query(
            DatabaseSchema.tableExpenses,
            where: '${DatabaseSchema.colSyncId} = ?',
            whereArgs: <Object?>[syncId],
            limit: 1,
          );

          if (existingRows.isEmpty) {
            await txn.insert(
              DatabaseSchema.tableExpenses,
              <String, Object?>{
                DatabaseSchema.colMonthKey: remote.monthKey,
                DatabaseSchema.colCategoryId: remote.categoryId,
                DatabaseSchema.colTitle: remote.title,
                DatabaseSchema.colAmountCents: remote.amountCents,
                DatabaseSchema.colExpenseDate: remote.expenseDate,
                DatabaseSchema.colNote: remote.note,
                DatabaseSchema.colCreatedAtMs: remote.createdAtMs,
                DatabaseSchema.colUpdatedAtMs: remote.updatedAtMs,
                DatabaseSchema.colSyncId: syncId,
                DatabaseSchema.colUserId: userId,
                DatabaseSchema.colSyncStatus: AppConfig.syncStatusSynced,
                DatabaseSchema.colIsDeleted: remote.isDeleted ? 1 : 0,
              },
            );
            mergedExpenses++;
          } else {
            final local = ExpenseModel.fromRow(existingRows.single);
            if (remote.updatedAtMs > local.updatedAtMs) {
              await txn.update(
                DatabaseSchema.tableExpenses,
                <String, Object?>{
                  DatabaseSchema.colMonthKey: remote.monthKey,
                  DatabaseSchema.colCategoryId: remote.categoryId,
                  DatabaseSchema.colTitle: remote.title,
                  DatabaseSchema.colAmountCents: remote.amountCents,
                  DatabaseSchema.colExpenseDate: remote.expenseDate,
                  DatabaseSchema.colNote: remote.note,
                  DatabaseSchema.colUpdatedAtMs: remote.updatedAtMs,
                  DatabaseSchema.colUserId: userId,
                  DatabaseSchema.colSyncStatus: AppConfig.syncStatusSynced,
                  DatabaseSchema.colIsDeleted: remote.isDeleted ? 1 : 0,
                },
                where: '${DatabaseSchema.colId} = ?',
                whereArgs: <Object?>[local.id],
              );
              mergedExpenses++;
            }
          }
        }
      });

      return (mergedExpenses: mergedExpenses, mergedBudgets: mergedBudgets);
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to merge Firestore records', e);
    }
  }

  @override
  Future<int?> readLastSyncMs(String userId) async {
    try {
      final db = await _appDatabase.database;
      final rows = await db.query(
        DatabaseSchema.tableAppSettings,
        columns: const <String>[DatabaseSchema.colSettingValue],
        where: '${DatabaseSchema.colSettingKey} = ?',
        whereArgs: <Object?>['${AppConfig.settingLastSyncPrefix}$userId'],
        limit: 1,
      );
      if (rows.isEmpty) {
        return null;
      }
      return int.tryParse(
        rows.single[DatabaseSchema.colSettingValue] as String? ?? '',
      );
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to read last sync timestamp', e);
    }
  }

  @override
  Future<void> writeLastSyncMs(String userId, int timestampMs) async {
    try {
      final db = await _appDatabase.database;
      await db.insert(
        DatabaseSchema.tableAppSettings,
        <String, Object?>{
          DatabaseSchema.colSettingKey:
              '${AppConfig.settingLastSyncPrefix}$userId',
          DatabaseSchema.colSettingValue: timestampMs.toString(),
          DatabaseSchema.colUpdatedAtMs: timestampMs,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to store last sync timestamp', e);
    }
  }

  @override
  Future<void> clearSyncedUserData(String userId) async {
    try {
      final db = await _appDatabase.database;
      await db.transaction((txn) async {
        await txn.delete(
          DatabaseSchema.tableExpenses,
          where:
              '${DatabaseSchema.colUserId} = ? AND ${DatabaseSchema.colSyncStatus} = ?',
          whereArgs: <Object?>[userId, AppConfig.syncStatusSynced],
        );
        await txn.delete(
          DatabaseSchema.tableBudgets,
          where:
              '${DatabaseSchema.colUserId} = ? AND ${DatabaseSchema.colSyncStatus} = ?',
          whereArgs: <Object?>[userId, AppConfig.syncStatusSynced],
        );
      });
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to clear synced account cache', e);
    }
  }
}
