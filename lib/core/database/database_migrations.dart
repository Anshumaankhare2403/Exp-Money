import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

/// Sequential, idempotent SQLite schema lifecycle & migration runner.
abstract final class DatabaseMigrations {
  static const Uuid _uuid = Uuid();

  /// Executed inside [OpenDatabaseOptions.onCreate] for fresh installations.
  static Future<void> createLatest(DatabaseExecutor db, int nowMs) async {
    await createV1(db, nowMs);
    await _migrateToV2(db);
    await _migrateToV3(db);
  }

  /// Initial schema v1 creation (kept immutable for sequential migrations).
  static Future<void> createV1(DatabaseExecutor db, int nowMs) async {
    for (final statement in DatabaseSchema.allV1DdlStatements) {
      await db.execute(statement);
    }
    await _seedCoreCategories(db, nowMs);
  }

  /// Executed inside [OpenDatabaseOptions.onUpgrade] within a single transaction.
  ///
  /// Every future schema increment (v2, v3, ...) MUST register a sequential case
  /// here and must NEVER mutate previous migration steps.
  static Future<void> upgrade(
    Transaction txn, {
    required int oldVersion,
    required int newVersion,
    required int nowMs,
  }) async {
    for (
      var targetVersion = oldVersion + 1;
      targetVersion <= newVersion;
      targetVersion++
    ) {
      switch (targetVersion) {
        case 1:
          await createV1(txn, nowMs);
        case 2:
          await _migrateToV2(txn);
        case 3:
          await _migrateToV3(txn);
        default:
          throw StateError(
            'Unsupported database migration target version: $targetVersion',
          );
      }
    }
  }

  static Future<void> _migrateToV2(DatabaseExecutor db) async {
    await db.execute(DatabaseSchema.createAppSettingsTable);
  }

  static Future<void> _migrateToV3(DatabaseExecutor db) async {
    await db.execute(DatabaseSchema.alterBudgetsAddSyncId);
    await db.execute(DatabaseSchema.alterBudgetsAddUserId);
    await db.execute(DatabaseSchema.alterBudgetsAddSyncStatus);
    await db.execute(
      '''
      UPDATE ${DatabaseSchema.tableBudgets}
      SET ${DatabaseSchema.colSyncId} =
        ${DatabaseSchema.colMonthKey} || '_' || ${DatabaseSchema.colCategoryId}
      WHERE ${DatabaseSchema.colSyncId} IS NULL
      ''',
    );
    await db.execute(DatabaseSchema.createIndexBudgetsSyncId);
    await db.execute(DatabaseSchema.createIndexBudgetsSyncPending);

    await db.execute(DatabaseSchema.alterExpensesAddSyncId);
    await db.execute(DatabaseSchema.alterExpensesAddUserId);
    await db.execute(DatabaseSchema.alterExpensesAddSyncStatus);
    await db.execute(DatabaseSchema.alterExpensesAddIsDeleted);

    final existingExpenses = await db.query(
      DatabaseSchema.tableExpenses,
      columns: const <String>[DatabaseSchema.colId],
      where: '${DatabaseSchema.colSyncId} IS NULL',
    );
    for (final row in existingExpenses) {
      final id = (row[DatabaseSchema.colId]! as num).toInt();
      await db.update(
        DatabaseSchema.tableExpenses,
        <String, Object?>{DatabaseSchema.colSyncId: _uuid.v4()},
        where: '${DatabaseSchema.colId} = ?',
        whereArgs: <Object?>[id],
      );
    }

    await db.execute(DatabaseSchema.createIndexExpensesSyncId);
    await db.execute(DatabaseSchema.createIndexExpensesSyncPending);
  }

  static Future<void> _seedCoreCategories(
    DatabaseExecutor db,
    int nowMs,
  ) async {
    const seeds = <({String id, String name, int sortOrder})>[
      (id: AppConfig.categoryFixedId, name: 'Fixed', sortOrder: 1),
      (id: AppConfig.categoryFunId, name: 'Fun', sortOrder: 2),
      (id: AppConfig.categoryUnexpectedId, name: 'Unexpected', sortOrder: 3),
    ];

    for (final seed in seeds) {
      await db.insert(
        DatabaseSchema.tableCategories,
        <String, Object?>{
          DatabaseSchema.colId: seed.id,
          DatabaseSchema.colCategoryName: seed.name,
          DatabaseSchema.colSortOrder: seed.sortOrder,
          DatabaseSchema.colIsSystem: 1,
          DatabaseSchema.colIsActive: 1,
          DatabaseSchema.colCreatedAtMs: nowMs,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }
}
