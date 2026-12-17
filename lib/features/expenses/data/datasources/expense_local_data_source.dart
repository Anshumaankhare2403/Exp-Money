import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:exp_money/core/errors/exceptions.dart';
import 'package:exp_money/features/expenses/data/models/expense_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

abstract interface class ExpenseLocalDataSource {
  Future<List<ExpenseModel>> fetchByMonth(
    String monthKey, {
    String? categoryId,
    String? userId,
  });

  Future<List<ExpenseModel>> fetchByYear(String year, {String? userId});

  Future<List<ExpenseModel>> fetchAll({String? userId});

  Future<Map<String, int>> sumByCategoryForMonth(
    String monthKey, {
    String? userId,
  });

  Future<ExpenseModel> insert(ExpenseModel model);

  Future<ExpenseModel> update(ExpenseModel model);

  Future<void> deleteById(int id);
}

class ExpenseLocalDataSourceImpl implements ExpenseLocalDataSource {
  const ExpenseLocalDataSourceImpl(this._appDatabase);

  static const Uuid _uuid = Uuid();
  final AppDatabase _appDatabase;

  @override
  Future<List<ExpenseModel>> fetchByMonth(
    String monthKey, {
    String? categoryId,
    String? userId,
  }) async {
    try {
      final db = await _appDatabase.database;
      final clauses = <String>[
        '${DatabaseSchema.colMonthKey} = ?',
        '${DatabaseSchema.colIsDeleted} = 0',
      ];
      final args = <Object?>[monthKey];

      if (categoryId != null) {
        clauses.add('${DatabaseSchema.colCategoryId} = ?');
        args.add(categoryId);
      }
      if (userId != null) {
        clauses.add(
          '(${DatabaseSchema.colUserId} = ? OR ${DatabaseSchema.colUserId} IS NULL)',
        );
        args.add(userId);
      } else {
        clauses.add('${DatabaseSchema.colUserId} IS NULL');
      }

      final rows = await db.query(
        DatabaseSchema.tableExpenses,
        where: clauses.join(' AND '),
        whereArgs: args,
        orderBy:
            '${DatabaseSchema.colExpenseDate} DESC, ${DatabaseSchema.colCreatedAtMs} DESC',
      );
      return rows.map(ExpenseModel.fromRow).toList(growable: false);
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to load monthly expenses', e);
    }
  }

  @override
  Future<List<ExpenseModel>> fetchByYear(String year, {String? userId}) async {
    try {
      final db = await _appDatabase.database;
      final clauses = <String>[
        '${DatabaseSchema.colMonthKey} LIKE ?',
        '${DatabaseSchema.colIsDeleted} = 0',
      ];
      final args = <Object?>['$year-%'];
      if (userId != null) {
        clauses.add(
          '(${DatabaseSchema.colUserId} = ? OR ${DatabaseSchema.colUserId} IS NULL)',
        );
        args.add(userId);
      } else {
        clauses.add('${DatabaseSchema.colUserId} IS NULL');
      }

      final rows = await db.query(
        DatabaseSchema.tableExpenses,
        where: clauses.join(' AND '),
        whereArgs: args,
        orderBy:
            '${DatabaseSchema.colExpenseDate} DESC, ${DatabaseSchema.colCreatedAtMs} DESC',
      );
      return rows.map(ExpenseModel.fromRow).toList(growable: false);
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to load yearly expenses', e);
    }
  }

  @override
  Future<List<ExpenseModel>> fetchAll({String? userId}) async {
    try {
      final db = await _appDatabase.database;
      final userFilter = userId != null
          ? '(${DatabaseSchema.colUserId} = ? OR ${DatabaseSchema.colUserId} IS NULL)'
          : '${DatabaseSchema.colUserId} IS NULL';
      final args = userId != null ? <Object?>[userId] : const <Object?>[];

      final rows = await db.query(
        DatabaseSchema.tableExpenses,
        where: '${DatabaseSchema.colIsDeleted} = 0 AND $userFilter',
        whereArgs: args,
        orderBy:
            '${DatabaseSchema.colExpenseDate} DESC, ${DatabaseSchema.colCreatedAtMs} DESC',
      );
      return rows.map(ExpenseModel.fromRow).toList(growable: false);
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to load all expenses', e);
    }
  }

  @override
  Future<Map<String, int>> sumByCategoryForMonth(
    String monthKey, {
    String? userId,
  }) async {
    try {
      final db = await _appDatabase.database;
      final userFilter = userId != null
          ? '(${DatabaseSchema.colUserId} = ? OR ${DatabaseSchema.colUserId} IS NULL)'
          : '${DatabaseSchema.colUserId} IS NULL';
      final args = userId != null
          ? <Object?>[monthKey, userId]
          : <Object?>[monthKey];

      final rows = await db.rawQuery(
        '''
        SELECT
          ${DatabaseSchema.colCategoryId},
          COALESCE(SUM(${DatabaseSchema.colAmountCents}), 0) AS total_cents
        FROM ${DatabaseSchema.tableExpenses}
        WHERE ${DatabaseSchema.colMonthKey} = ?
          AND ${DatabaseSchema.colIsDeleted} = 0
          AND $userFilter
        GROUP BY ${DatabaseSchema.colCategoryId}
        ''',
        args,
      );

      final totals = <String, int>{};
      for (final row in rows) {
        final categoryId = row[DatabaseSchema.colCategoryId]! as String;
        totals[categoryId] = (row['total_cents']! as num).toInt();
      }
      return totals;
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to aggregate category totals', e);
    }
  }

  @override
  Future<ExpenseModel> insert(ExpenseModel model) async {
    try {
      final db = await _appDatabase.database;
      final syncId = model.syncId ?? _uuid.v4();
      final prepared = ExpenseModel(
        id: model.id,
        monthKey: model.monthKey,
        categoryId: model.categoryId,
        title: model.title,
        amountCents: model.amountCents,
        expenseDate: model.expenseDate,
        note: model.note,
        receiptPath: model.receiptPath,
        createdAtMs: model.createdAtMs,
        updatedAtMs: model.updatedAtMs,
        syncId: syncId,
        userId: model.userId,
        syncStatus: model.syncStatus,
        isDeleted: model.isDeleted,
      );

      final insertedId = await db.transaction((txn) async {
        await _ensureMonthExists(txn, prepared.monthKey, prepared.createdAtMs);
        return txn.insert(
          DatabaseSchema.tableExpenses,
          prepared.toInsertMap(),
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
      });

      return ExpenseModel(
        id: insertedId,
        monthKey: prepared.monthKey,
        categoryId: prepared.categoryId,
        title: prepared.title,
        amountCents: prepared.amountCents,
        expenseDate: prepared.expenseDate,
        note: prepared.note,
        receiptPath: prepared.receiptPath,
        createdAtMs: prepared.createdAtMs,
        updatedAtMs: prepared.updatedAtMs,
        syncId: syncId,
        userId: prepared.userId,
        syncStatus: prepared.syncStatus,
        isDeleted: prepared.isDeleted,
      );
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to insert expense', e);
    }
  }

  @override
  Future<ExpenseModel> update(ExpenseModel model) async {
    final id = model.id;
    if (id == null) {
      throw const LocalDatabaseException('Cannot update expense without id');
    }

    try {
      final db = await _appDatabase.database;
      final pendingModel = ExpenseModel(
        id: id,
        monthKey: model.monthKey,
        categoryId: model.categoryId,
        title: model.title,
        amountCents: model.amountCents,
        expenseDate: model.expenseDate,
        note: model.note,
        receiptPath: model.receiptPath,
        createdAtMs: model.createdAtMs,
        updatedAtMs: model.updatedAtMs,
        syncId: model.syncId,
        userId: model.userId,
        isDeleted: model.isDeleted,
      );

      final updatedCount = await db.transaction((txn) async {
        await _ensureMonthExists(
          txn,
          pendingModel.monthKey,
          pendingModel.updatedAtMs,
        );
        return txn.update(
          DatabaseSchema.tableExpenses,
          pendingModel.toUpdateMap(),
          where: '${DatabaseSchema.colId} = ?',
          whereArgs: <Object?>[id],
        );
      });

      if (updatedCount == 0) {
        throw LocalDatabaseException('Expense id=$id not found for update');
      }
      return pendingModel;
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to update expense id=$id', e);
    }
  }

  @override
  Future<void> deleteById(int id) async {
    try {
      final db = await _appDatabase.database;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final updated = await db.update(
        DatabaseSchema.tableExpenses,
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
        throw LocalDatabaseException('Expense id=$id not found for deletion');
      }
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to delete expense id=$id', e);
    }
  }

  Future<void> _ensureMonthExists(
    Transaction txn,
    String monthKey,
    int nowMs,
  ) async {
    await txn.insert(
      DatabaseSchema.tableMonths,
      <String, Object?>{
        DatabaseSchema.colMonthKey: monthKey,
        DatabaseSchema.colCreatedAtMs: nowMs,
        DatabaseSchema.colUpdatedAtMs: nowMs,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }
}
