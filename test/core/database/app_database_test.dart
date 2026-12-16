import 'dart:io';

import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/core/database/database_migrations.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:exp_money/core/database/sqlite_theme_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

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

  test('upgrades v1 database to v2 without losing existing data', () async {
    ensureSqfliteFfiInitialized();
    final tempDir = await Directory.systemTemp.createTemp('exp_money_mig_');
    final dbPath = p.join(tempDir.path, 'mig_v1_v2.db');

    // 1. Seed a v1 database directly
    final v1Db = await databaseFactoryFfi.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (db) => db.execute(DatabaseSchema.pragmaEnableForeignKeys),
        onCreate: (db, version) async {
          await db.transaction((txn) async {
            await DatabaseMigrations.createV1(txn, 1000);
          });
        },
      ),
    );
    await v1Db.insert(DatabaseSchema.tableMonths, <String, Object?>{
      DatabaseSchema.colMonthKey: '2026-12',
      DatabaseSchema.colCreatedAtMs: 1000,
      DatabaseSchema.colUpdatedAtMs: 1000,
    });
    await v1Db.insert(DatabaseSchema.tableExpenses, <String, Object?>{
      DatabaseSchema.colMonthKey: '2026-12',
      DatabaseSchema.colCategoryId: 'fun',
      DatabaseSchema.colTitle: 'Coffee',
      DatabaseSchema.colAmountCents: 35000,
      DatabaseSchema.colExpenseDate: '2026-12-01',
      DatabaseSchema.colCreatedAtMs: 1000,
      DatabaseSchema.colUpdatedAtMs: 1000,
    });
    await v1Db.close();

    // 2. Open with AppDatabase (v2) and verify migration + data retention
    final upgradedAppDb = createFileTestDatabase(
      tempDir,
      fileName: 'mig_v1_v2.db',
    );
    try {
      final db = await upgradedAppDb.database;
      final versionRows = await db.rawQuery('PRAGMA user_version;');
      expect(versionRows.single.values.first, 3);

      final expenses = await db.query(DatabaseSchema.tableExpenses);
      expect(expenses.length, 1);
      expect(expenses.single[DatabaseSchema.colTitle], 'Coffee');
      expect(
        (expenses.single[DatabaseSchema.colSyncId] as String?)?.isNotEmpty,
        isTrue,
      );
      expect(expenses.single[DatabaseSchema.colIsDeleted], 0);

      final prefs = SqliteThemePreferences(upgradedAppDb);
      expect(await prefs.loadThemeMode(), ThemeMode.system);
      await prefs.saveThemeMode(ThemeMode.dark);
      expect(await prefs.loadThemeMode(), ThemeMode.dark);
    } finally {
      await upgradedAppDb.checkpointAndClose();
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    }
  });
}
