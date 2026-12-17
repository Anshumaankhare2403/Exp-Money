import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:exp_money/core/errors/exceptions.dart';
import 'package:exp_money/features/income/data/models/income_model.dart';
import 'package:exp_money/features/income/data/models/income_source_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

abstract interface class IncomeLocalDataSource {
  Future<List<IncomeModel>> fetchByMonth(
    String monthKey, {
    String? categoryId,
    String? userId,
  });

  Future<List<IncomeModel>> fetchByYear(String year, {String? userId});

  Future<List<IncomeModel>> fetchAll({String? userId});

  Future<IncomeModel> insert(IncomeModel model);

  Future<IncomeModel> update(IncomeModel model);

  Future<void> deleteById(int id);

  Future<List<IncomeSourceModel>> fetchSources({String? userId});

  Future<IncomeSourceModel> insertSource(IncomeSourceModel model);

  Future<void> deleteSourceById(int id);
}

class IncomeLocalDataSourceImpl implements IncomeLocalDataSource {
  const IncomeLocalDataSourceImpl(this._appDatabase);

  static const Uuid _uuid = Uuid();
  final AppDatabase _appDatabase;

  String _userFilter(String? userId) => userId != null
      ? '(${DatabaseSchema.colUserId} = ? OR ${DatabaseSchema.colUserId} IS NULL)'
      : '${DatabaseSchema.colUserId} IS NULL';

  @override
  Future<List<IncomeModel>> fetchByMonth(
    String monthKey, {
    String? categoryId,
    String? userId,
  }) async {
    try {
      final db = await _appDatabase.database;
      final clauses = <String>[
        '${DatabaseSchema.colMonthKey} = ?',
        '${DatabaseSchema.colIsDeleted} = 0',
        _userFilter(userId),
      ];
      final args = <Object?>[monthKey, ?userId];
      if (categoryId != null) {
        clauses.add('${DatabaseSchema.colCategoryId} = ?');
        args.add(categoryId);
      }

      final rows = await db.query(
        DatabaseSchema.tableIncomes,
        where: clauses.join(' AND '),
        whereArgs: args,
        orderBy:
            '${DatabaseSchema.colIncomeDate} DESC, ${DatabaseSchema.colCreatedAtMs} DESC',
      );
      return rows.map(IncomeModel.fromRow).toList(growable: false);
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to load monthly incomes', e);
    }
  }

  @override
  Future<List<IncomeModel>> fetchByYear(String year, {String? userId}) async {
    try {
      final db = await _appDatabase.database;
      final clauses = <String>[
        '${DatabaseSchema.colMonthKey} LIKE ?',
        '${DatabaseSchema.colIsDeleted} = 0',
        _userFilter(userId),
      ];
      final args = <Object?>['$year-%', ?userId];

      final rows = await db.query(
        DatabaseSchema.tableIncomes,
        where: clauses.join(' AND '),
        whereArgs: args,
        orderBy:
            '${DatabaseSchema.colIncomeDate} DESC, ${DatabaseSchema.colCreatedAtMs} DESC',
      );
      return rows.map(IncomeModel.fromRow).toList(growable: false);
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to load yearly incomes', e);
    }
  }

  @override
  Future<List<IncomeModel>> fetchAll({String? userId}) async {
    try {
      final db = await _appDatabase.database;
      final rows = await db.query(
        DatabaseSchema.tableIncomes,
        where: '${DatabaseSchema.colIsDeleted} = 0 AND ${_userFilter(userId)}',
        whereArgs: <Object?>[?userId],
        orderBy:
            '${DatabaseSchema.colIncomeDate} DESC, ${DatabaseSchema.colCreatedAtMs} DESC',
      );
      return rows.map(IncomeModel.fromRow).toList(growable: false);
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to load all incomes', e);
    }
  }

  @override
  Future<IncomeModel> insert(IncomeModel model) async {
    try {
      final db = await _appDatabase.database;
      final syncId = model.syncId ?? _uuid.v4();
      final prepared = IncomeModel(
        id: model.id,
        monthKey: model.monthKey,
        categoryId: model.categoryId,
        sourceId: model.sourceId,
        sourceName: model.sourceName,
        title: model.title,
        amountCents: model.amountCents,
        incomeDate: model.incomeDate,
        note: model.note,
        createdAtMs: model.createdAtMs,
        updatedAtMs: model.updatedAtMs,
        syncId: syncId,
        userId: model.userId,
        syncStatus: model.syncStatus,
        isDeleted: model.isDeleted,
      );

      final insertedId = await db.transaction((txn) async {
        await txn.insert(
          DatabaseSchema.tableMonths,
          <String, Object?>{
            DatabaseSchema.colMonthKey: prepared.monthKey,
            DatabaseSchema.colCreatedAtMs: prepared.createdAtMs,
            DatabaseSchema.colUpdatedAtMs: prepared.updatedAtMs,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
        return txn.insert(
          DatabaseSchema.tableIncomes,
          prepared.toInsertMap(),
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
      });

      return IncomeModel(
        id: insertedId,
        monthKey: prepared.monthKey,
        categoryId: prepared.categoryId,
        sourceId: prepared.sourceId,
        sourceName: prepared.sourceName,
        title: prepared.title,
        amountCents: prepared.amountCents,
        incomeDate: prepared.incomeDate,
        note: prepared.note,
        createdAtMs: prepared.createdAtMs,
        updatedAtMs: prepared.updatedAtMs,
        syncId: syncId,
        userId: prepared.userId,
        syncStatus: prepared.syncStatus,
        isDeleted: prepared.isDeleted,
      );
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to insert income record', e);
    }
  }

  @override
  Future<IncomeModel> update(IncomeModel model) async {
    final id = model.id;
    if (id == null) {
      throw const LocalDatabaseException('Cannot update income without id');
    }

    try {
      final db = await _appDatabase.database;
      final pendingModel = IncomeModel(
        id: id,
        monthKey: model.monthKey,
        categoryId: model.categoryId,
        sourceId: model.sourceId,
        sourceName: model.sourceName,
        title: model.title,
        amountCents: model.amountCents,
        incomeDate: model.incomeDate,
        note: model.note,
        createdAtMs: model.createdAtMs,
        updatedAtMs: model.updatedAtMs,
        syncId: model.syncId,
        userId: model.userId,
        isDeleted: model.isDeleted,
      );

      final updatedCount = await db.transaction((txn) async {
        await txn.insert(
          DatabaseSchema.tableMonths,
          <String, Object?>{
            DatabaseSchema.colMonthKey: pendingModel.monthKey,
            DatabaseSchema.colCreatedAtMs: pendingModel.updatedAtMs,
            DatabaseSchema.colUpdatedAtMs: pendingModel.updatedAtMs,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
        return txn.update(
          DatabaseSchema.tableIncomes,
          pendingModel.toUpdateMap(),
          where: '${DatabaseSchema.colId} = ?',
          whereArgs: <Object?>[id],
        );
      });

      if (updatedCount == 0) {
        throw LocalDatabaseException('Income id=$id not found for update');
      }
      return pendingModel;
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to update income id=$id', e);
    }
  }

  @override
  Future<void> deleteById(int id) async {
    try {
      final db = await _appDatabase.database;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final updated = await db.update(
        DatabaseSchema.tableIncomes,
        <String, Object?>{
          DatabaseSchema.colIsDeleted: 1,
          DatabaseSchema.colSyncStatus: AppConfig.syncStatusPending,
          DatabaseSchema.colUpdatedAtMs: nowMs,
        },
        where:
            '${DatabaseSchema.colId} = ? AND ${DatabaseSchema.colIsDeleted} = 0',
        whereArgs: <Object?>[id],
      );
      if (updated == 0) {
        throw LocalDatabaseException('Income id=$id not found for deletion');
      }
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to delete income id=$id', e);
    }
  }

  @override
  Future<List<IncomeSourceModel>> fetchSources({String? userId}) async {
    try {
      final db = await _appDatabase.database;
      final rows = await db.query(
        DatabaseSchema.tableIncomeSources,
        where:
            '${DatabaseSchema.colIsDeleted} = 0 AND ${DatabaseSchema.colIsActive} = 1 AND ${_userFilter(userId)}',
        whereArgs: <Object?>[?userId],
        orderBy:
            '${DatabaseSchema.colIsSystem} DESC, ${DatabaseSchema.colCategoryName} ASC',
      );
      return rows.map(IncomeSourceModel.fromRow).toList(growable: false);
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to load income sources', e);
    }
  }

  @override
  Future<IncomeSourceModel> insertSource(IncomeSourceModel model) async {
    try {
      final db = await _appDatabase.database;
      final syncId = model.syncId ?? _uuid.v4();
      final prepared = IncomeSourceModel(
        id: model.id,
        name: model.name,
        categoryId: model.categoryId,
        isSystem: model.isSystem,
        isActive: model.isActive,
        createdAtMs: model.createdAtMs,
        updatedAtMs: model.updatedAtMs,
        syncId: syncId,
        userId: model.userId,
        syncStatus: model.syncStatus,
        isDeleted: model.isDeleted,
      );

      final insertedId = await db.insert(
        DatabaseSchema.tableIncomeSources,
        prepared.toInsertMap(),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
      return IncomeSourceModel(
        id: insertedId,
        name: prepared.name,
        categoryId: prepared.categoryId,
        isSystem: prepared.isSystem,
        isActive: prepared.isActive,
        createdAtMs: prepared.createdAtMs,
        updatedAtMs: prepared.updatedAtMs,
        syncId: syncId,
        userId: prepared.userId,
        syncStatus: prepared.syncStatus,
        isDeleted: prepared.isDeleted,
      );
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to create income source', e);
    }
  }

  @override
  Future<void> deleteSourceById(int id) async {
    try {
      final db = await _appDatabase.database;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final updated = await db.update(
        DatabaseSchema.tableIncomeSources,
        <String, Object?>{
          DatabaseSchema.colIsActive: 0,
          DatabaseSchema.colIsDeleted: 1,
          DatabaseSchema.colSyncStatus: AppConfig.syncStatusPending,
          DatabaseSchema.colUpdatedAtMs: nowMs,
        },
        where:
            '${DatabaseSchema.colId} = ? AND ${DatabaseSchema.colIsDeleted} = 0',
        whereArgs: <Object?>[id],
      );
      if (updated == 0) {
        throw LocalDatabaseException('Income source id=$id not found');
      }
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to remove income source id=$id', e);
    }
  }
}
