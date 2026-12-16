import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';

import '../../helpers/test_database_factory.dart';

void main() {
  late AppDatabase appDatabase;

  setUp(() {
    appDatabase = createInMemoryTestDatabase(nowMillisProvider: () => 1000);
  });

  tearDown(() async {
    await appDatabase.checkpointAndClose();
  });

  test(
    'enables foreign keys and seeds primary categories on creation',
    () async {
      final db = await appDatabase.database;

      final fkResult = await db.rawQuery('PRAGMA foreign_keys;');
      expect(fkResult.single.values.first, 1);

      final categories = await db.query(
        DatabaseSchema.tableCategories,
        orderBy: '${DatabaseSchema.colSortOrder} ASC',
      );
      expect(
        categories.map((row) => row[DatabaseSchema.colId]).toList(),
        <String>['fixed', 'fun', 'unexpected'],
      );
    },
  );

  test('enforces CHECK and FOREIGN KEY constraints on expenses', () async {
    final db = await appDatabase.database;
    await db.insert(DatabaseSchema.tableMonths, <String, Object?>{
      DatabaseSchema.colMonthKey: '2026-12',
      DatabaseSchema.colCreatedAtMs: 1000,
      DatabaseSchema.colUpdatedAtMs: 1000,
    });

    // Reject zero amount_cents
    await expectLater(
      db.insert(DatabaseSchema.tableExpenses, <String, Object?>{
        DatabaseSchema.colMonthKey: '2026-12',
        DatabaseSchema.colCategoryId: 'fixed',
        DatabaseSchema.colTitle: 'Rent',
        DatabaseSchema.colAmountCents: 0,
        DatabaseSchema.colExpenseDate: '2026-12-01',
        DatabaseSchema.colCreatedAtMs: 1000,
        DatabaseSchema.colUpdatedAtMs: 1000,
      }),
      throwsA(isA<DatabaseException>()),
    );

    // Reject unknown category_id via foreign key
    await expectLater(
      db.insert(DatabaseSchema.tableExpenses, <String, Object?>{
        DatabaseSchema.colMonthKey: '2026-12',
        DatabaseSchema.colCategoryId: 'unknown',
        DatabaseSchema.colTitle: 'Test',
        DatabaseSchema.colAmountCents: 500,
        DatabaseSchema.colExpenseDate: '2026-12-01',
        DatabaseSchema.colCreatedAtMs: 1000,
        DatabaseSchema.colUpdatedAtMs: 1000,
      }),
      throwsA(isA<DatabaseException>()),
    );

    // Reject invalid month_key format
    await expectLater(
      db.insert(DatabaseSchema.tableMonths, <String, Object?>{
        DatabaseSchema.colMonthKey: '2026-13',
        DatabaseSchema.colCreatedAtMs: 1000,
        DatabaseSchema.colUpdatedAtMs: 1000,
      }),
      throwsA(isA<DatabaseException>()),
    );
  });
}
