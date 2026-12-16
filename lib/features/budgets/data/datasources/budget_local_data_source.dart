import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:exp_money/core/errors/exceptions.dart';
import 'package:exp_money/features/budgets/data/models/budget_cap_model.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class BudgetLocalDataSource {
  Future<List<BudgetCapModel>> fetchCapsForMonth(String monthKey);

  Future<BudgetCapModel> upsertCap(BudgetCapModel model);

  Future<void> copyCapsIfMissing({
    required String sourceMonthKey,
    required String targetMonthKey,
    required int nowMs,
  });
}

class BudgetLocalDataSourceImpl implements BudgetLocalDataSource {
  const BudgetLocalDataSourceImpl(this._appDatabase);

  final AppDatabase _appDatabase;

  @override
  Future<List<BudgetCapModel>> fetchCapsForMonth(String monthKey) async {
    try {
      final db = await _appDatabase.database;
      final rows = await db.query(
        DatabaseSchema.tableBudgets,
        where: '${DatabaseSchema.colMonthKey} = ?',
        whereArgs: <Object?>[monthKey],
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
            ${DatabaseSchema.colUpdatedAtMs}
          ) VALUES (?, ?, ?, ?, ?, ?)
          ON CONFLICT (${DatabaseSchema.colMonthKey}, ${DatabaseSchema.colCategoryId})
          DO UPDATE SET
            ${DatabaseSchema.colCapCents} = excluded.${DatabaseSchema.colCapCents},
            ${DatabaseSchema.colWarningThresholdBps} = excluded.${DatabaseSchema.colWarningThresholdBps},
            ${DatabaseSchema.colUpdatedAtMs} = excluded.${DatabaseSchema.colUpdatedAtMs}
          ''',
          <Object?>[
            model.monthKey,
            model.categoryId,
            model.capCents,
            model.warningThresholdBps,
            model.createdAtMs,
            model.updatedAtMs,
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
  }) async {
    try {
      final db = await _appDatabase.database;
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
            ${DatabaseSchema.colUpdatedAtMs}
          )
          SELECT
            ?,
            ${DatabaseSchema.colCategoryId},
            ${DatabaseSchema.colCapCents},
            ${DatabaseSchema.colWarningThresholdBps},
            ?,
            ?
          FROM ${DatabaseSchema.tableBudgets}
          WHERE ${DatabaseSchema.colMonthKey} = ?
          ''',
          <Object?>[targetMonthKey, nowMs, nowMs, sourceMonthKey],
        );
      });
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to copy previous month caps', e);
    }
  }
}
