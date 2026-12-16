import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:exp_money/core/errors/exceptions.dart';
import 'package:exp_money/features/budgets/data/models/budget_cap_model.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class BudgetLocalDataSource {
  Future<List<BudgetCapModel>> fetchCapsForMonth(
    String monthKey, {
    String? userId,
  });

  Future<BudgetCapModel> upsertCap(BudgetCapModel model);

  Future<void> copyCapsIfMissing({
    required String sourceMonthKey,
    required String targetMonthKey,
    required int nowMs,
    String? userId,
  });
}

class BudgetLocalDataSourceImpl implements BudgetLocalDataSource {
  const BudgetLocalDataSourceImpl(this._appDatabase);

  final AppDatabase _appDatabase;

  @override
  Future<List<BudgetCapModel>> fetchCapsForMonth(
    String monthKey, {
    String? userId,
  }) async {
    try {
      final db = await _appDatabase.database;
      final userClause = userId != null
          ? '(${DatabaseSchema.colUserId} = ? OR ${DatabaseSchema.colUserId} IS NULL)'
          : '${DatabaseSchema.colUserId} IS NULL';
      final args = userId != null
          ? <Object?>[monthKey, userId]
          : <Object?>[monthKey];

      final rows = await db.query(
        DatabaseSchema.tableBudgets,
        where: '${DatabaseSchema.colMonthKey} = ? AND $userClause',
        whereArgs: args,
      );
      return rows.map(BudgetCapModel.fromRow).toList(growable: false);
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to fetch monthly budget caps', e);
    }
  }

  @override
  Future<BudgetCapModel> upsertCap(BudgetCapModel model) async {
    try {
      final db = await _appDatabase.database;
      final syncId = model.syncId ?? '${model.monthKey}_${model.categoryId}';

      final savedRow = await db.transaction((txn) async {
        await txn.insert(
          DatabaseSchema.tableMonths,
          <String, Object?>{
            DatabaseSchema.colMonthKey: model.monthKey,
            DatabaseSchema.colCreatedAtMs: model.createdAtMs,
            DatabaseSchema.colUpdatedAtMs: model.updatedAtMs,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );

        await txn.rawInsert(
          '''
          INSERT INTO ${DatabaseSchema.tableBudgets} (
            ${DatabaseSchema.colMonthKey},
            ${DatabaseSchema.colCategoryId},
            ${DatabaseSchema.colCapCents},
            ${DatabaseSchema.colWarningThresholdBps},
            ${DatabaseSchema.colCreatedAtMs},
            ${DatabaseSchema.colUpdatedAtMs},
            ${DatabaseSchema.colSyncId},
            ${DatabaseSchema.colUserId},
            ${DatabaseSchema.colSyncStatus}
          ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
          ON CONFLICT (${DatabaseSchema.colMonthKey}, ${DatabaseSchema.colCategoryId})
          DO UPDATE SET
            ${DatabaseSchema.colCapCents} = excluded.${DatabaseSchema.colCapCents},
            ${DatabaseSchema.colWarningThresholdBps} = excluded.${DatabaseSchema.colWarningThresholdBps},
            ${DatabaseSchema.colUpdatedAtMs} = excluded.${DatabaseSchema.colUpdatedAtMs},
            ${DatabaseSchema.colSyncId} = COALESCE(${DatabaseSchema.colSyncId}, excluded.${DatabaseSchema.colSyncId}),
            ${DatabaseSchema.colUserId} = COALESCE(excluded.${DatabaseSchema.colUserId}, ${DatabaseSchema.colUserId}),
            ${DatabaseSchema.colSyncStatus} = '${AppConfig.syncStatusPending}'
          ''',
          <Object?>[
            model.monthKey,
            model.categoryId,
            model.capCents,
            model.warningThresholdBps,
            model.createdAtMs,
            model.updatedAtMs,
            syncId,
            model.userId,
            AppConfig.syncStatusPending,
          ],
        );

        final rows = await txn.query(
          DatabaseSchema.tableBudgets,
          where:
              '${DatabaseSchema.colMonthKey} = ? AND ${DatabaseSchema.colCategoryId} = ?',
          whereArgs: <Object?>[model.monthKey, model.categoryId],
          limit: 1,
        );
        return rows.single;
      });

      return BudgetCapModel.fromRow(savedRow);
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to upsert budget cap', e);
    }
  }

  @override
  Future<void> copyCapsIfMissing({
    required String sourceMonthKey,
    required String targetMonthKey,
    required int nowMs,
    String? userId,
  }) async {
    try {
      final db = await _appDatabase.database;
      final userFilter = userId != null
          ? '(${DatabaseSchema.colUserId} = ? OR ${DatabaseSchema.colUserId} IS NULL)'
          : '${DatabaseSchema.colUserId} IS NULL';
      final args = <Object?>[
        targetMonthKey,
        nowMs,
        nowMs,
        targetMonthKey,
        userId,
        AppConfig.syncStatusPending,
        sourceMonthKey,
        ?userId,
      ];

      await db.transaction((txn) async {
        await txn.insert(
          DatabaseSchema.tableMonths,
          <String, Object?>{
            DatabaseSchema.colMonthKey: targetMonthKey,
            DatabaseSchema.colCreatedAtMs: nowMs,
            DatabaseSchema.colUpdatedAtMs: nowMs,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );

        await txn.rawInsert(
          '''
          INSERT OR IGNORE INTO ${DatabaseSchema.tableBudgets} (
            ${DatabaseSchema.colMonthKey},
            ${DatabaseSchema.colCategoryId},
            ${DatabaseSchema.colCapCents},
            ${DatabaseSchema.colWarningThresholdBps},
            ${DatabaseSchema.colCreatedAtMs},
            ${DatabaseSchema.colUpdatedAtMs},
            ${DatabaseSchema.colSyncId},
            ${DatabaseSchema.colUserId},
            ${DatabaseSchema.colSyncStatus}
          )
          SELECT
            ?,
            ${DatabaseSchema.colCategoryId},
            ${DatabaseSchema.colCapCents},
            ${DatabaseSchema.colWarningThresholdBps},
            ?,
            ?,
            ? || '_' || ${DatabaseSchema.colCategoryId},
            ?,
            ?
          FROM ${DatabaseSchema.tableBudgets}
          WHERE ${DatabaseSchema.colMonthKey} = ?
            AND $userFilter
          ''',
          args,
        );
      });
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to copy previous month caps', e);
    }
  }
}
