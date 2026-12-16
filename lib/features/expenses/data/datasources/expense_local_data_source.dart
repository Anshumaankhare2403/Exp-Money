import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:exp_money/core/errors/exceptions.dart';
import 'package:exp_money/features/expenses/data/models/expense_model.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class ExpenseLocalDataSource {
  Future<List<ExpenseModel>> fetchByMonth(
    String monthKey, {
    String? categoryId,
  });

  Future<Map<String, int>> sumByCategoryForMonth(String monthKey);

  Future<ExpenseModel> insert(ExpenseModel model);

  Future<ExpenseModel> update(ExpenseModel model);

  Future<void> deleteById(int id);
}

class ExpenseLocalDataSourceImpl implements ExpenseLocalDataSource {
  const ExpenseLocalDataSourceImpl(this._appDatabase);

  final AppDatabase _appDatabase;

  @override
  Future<List<ExpenseModel>> fetchByMonth(
    String monthKey, {
    String? categoryId,
  }) async {
    try {
      final db = await _appDatabase.database;
      final whereClause = categoryId == null
          ? '${DatabaseSchema.colMonthKey} = ?'
          : '${DatabaseSchema.colMonthKey} = ? AND ${DatabaseSchema.colCategoryId} = ?';
      final whereArgs = categoryId == null
          ? <Object?>[monthKey]
          : <Object?>[monthKey, categoryId];

      final rows = await db.query(
        DatabaseSchema.tableExpenses,
        where: whereClause,
        whereArgs: whereArgs,
        orderBy:
            '${DatabaseSchema.colExpenseDate} DESC, ${DatabaseSchema.colCreatedAtMs} DESC',
      );
      return rows.map(ExpenseModel.fromRow).toList(growable: false);
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to load monthly expenses', e);
    }
  }

  @override
  Future<Map<String, int>> sumByCategoryForMonth(String monthKey) async {
    try {
      final db = await _appDatabase.database;
      final rows = await db.rawQuery(
        '''
        SELECT
          ${DatabaseSchema.colCategoryId},
          COALESCE(SUM(${DatabaseSchema.colAmountCents}), 0) AS total_cents
        FROM ${DatabaseSchema.tableExpenses}
        WHERE ${DatabaseSchema.colMonthKey} = ?
        GROUP BY ${DatabaseSchema.colCategoryId}
        ''',
        <Object?>[monthKey],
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
      final insertedId = await db.transaction((txn) async {
        await _ensureMonthExists(txn, model.monthKey, model.createdAtMs);
        return txn.insert(
          DatabaseSchema.tableExpenses,
          model.toInsertMap(),
          conflictAlgorithm: ConflictAlgorithm.abort,
        );
      });

      return ExpenseModel(
        id: insertedId,
        monthKey: model.monthKey,
        categoryId: model.categoryId,
        title: model.title,
        amountCents: model.amountCents,
        expenseDate: model.expenseDate,
        note: model.note,
        createdAtMs: model.createdAtMs,
        updatedAtMs: model.updatedAtMs,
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
      final updatedCount = await db.transaction((txn) async {
        await _ensureMonthExists(txn, model.monthKey, model.updatedAtMs);
        return txn.update(
          DatabaseSchema.tableExpenses,
          model.toUpdateMap(),
          where: '${DatabaseSchema.colId} = ?',
          whereArgs: <Object?>[id],
        );
      });

      if (updatedCount == 0) {
        throw LocalDatabaseException('Expense id=$id not found for update');
      }
      return model;
    } on DatabaseException catch (e) {
      throw LocalDatabaseException('Failed to update expense id=$id', e);
    }
  }

  @override
  Future<void> deleteById(int id) async {
    try {
      final db = await _appDatabase.database;
      final deleted = await db.delete(
        DatabaseSchema.tableExpenses,
        where: '${DatabaseSchema.colId} = ?',
        whereArgs: <Object?>[id],
      );
      if (deleted == 0) {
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
