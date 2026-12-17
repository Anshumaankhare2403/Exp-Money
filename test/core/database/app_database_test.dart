import 'dart:io';

import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/core/database/database_migrations.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:exp_money/core/database/sqlite_balance_preferences.dart';
import 'package:exp_money/core/database/sqlite_theme_preferences.dart';
import 'package:exp_money/core/database/sqlite_user_profile_preferences.dart';
import 'package:exp_money/core/settings/user_profile_type.dart';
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
    'enables foreign keys and seeds primary and extended categories on creation',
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
        <String>[
          'overall',
          'fixed',
          'fun',
          'unexpected',
          'food',
          'travel',
          'shopping',
          'bills',
          'education',
          'other',
        ],
      );

      final activeCategories = await db.query(
        DatabaseSchema.tableCategories,
        where: '${DatabaseSchema.colIsActive} = 1',
        orderBy: '${DatabaseSchema.colSortOrder} ASC',
      );
      expect(activeCategories.length, 9);

      final incomeSources = await db.query(DatabaseSchema.tableIncomeSources);
      expect(incomeSources.length, 4);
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

  test('upgrades v1 database to v4 without losing existing data', () async {
    ensureSqfliteFfiInitialized();
    final tempDir = await Directory.systemTemp.createTemp('exp_money_mig_');
    final dbPath = p.join(tempDir.path, 'mig_v1_v4.db');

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

    // 2. Open with AppDatabase (v4) and verify migration + data retention
    final upgradedAppDb = createFileTestDatabase(
      tempDir,
      fileName: 'mig_v1_v4.db',
    );
    try {
      final db = await upgradedAppDb.database;
      final versionRows = await db.rawQuery('PRAGMA user_version;');
      expect(versionRows.single.values.first, 4);

      final expenses = await db.query(DatabaseSchema.tableExpenses);
      expect(expenses.length, 1);
      expect(expenses.single[DatabaseSchema.colTitle], 'Coffee');
      expect(expenses.single[DatabaseSchema.colReceiptPath], isNull);
      expect(
        (expenses.single[DatabaseSchema.colSyncId] as String?)?.isNotEmpty,
        isTrue,
      );
      expect(expenses.single[DatabaseSchema.colIsDeleted], 0);

      final incomeSources = await db.query(DatabaseSchema.tableIncomeSources);
      expect(incomeSources.length, 4);

      final categories = await db.query(
        DatabaseSchema.tableCategories,
        where: '${DatabaseSchema.colIsActive} = 1',
      );
      expect(categories.length, 9);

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

  test(
    'upgrades v3 database to v4 while preserving existing expenses and budgets',
    () async {
      ensureSqfliteFfiInitialized();
      final tempDir = await Directory.systemTemp.createTemp('exp_money_v3_v4_');
      final dbPath = p.join(tempDir.path, 'mig_v3_v4.db');

      final v3Db = await databaseFactoryFfi.openDatabase(
        dbPath,
        options: OpenDatabaseOptions(
          version: 3,
          onConfigure: (db) =>
              db.execute(DatabaseSchema.pragmaEnableForeignKeys),
          onCreate: (db, version) async {
            await db.transaction((txn) async {
              await DatabaseMigrations.createV1(txn, 1000);
              await DatabaseMigrations.upgrade(
                txn,
                oldVersion: 1,
                newVersion: 3,
                nowMs: 2000,
              );
            });
          },
        ),
      );
      await v3Db.insert(DatabaseSchema.tableMonths, <String, Object?>{
        DatabaseSchema.colMonthKey: '2026-12',
        DatabaseSchema.colCreatedAtMs: 2000,
        DatabaseSchema.colUpdatedAtMs: 2000,
      });
      await v3Db.insert(DatabaseSchema.tableBudgets, <String, Object?>{
        DatabaseSchema.colMonthKey: '2026-12',
        DatabaseSchema.colCategoryId: 'fixed',
        DatabaseSchema.colCapCents: 100000,
        DatabaseSchema.colWarningThresholdBps: 8000,
        DatabaseSchema.colCreatedAtMs: 2000,
        DatabaseSchema.colUpdatedAtMs: 2000,
        DatabaseSchema.colSyncId: '2026-12_fixed',
        DatabaseSchema.colSyncStatus: 'pending',
      });
      await v3Db.insert(DatabaseSchema.tableExpenses, <String, Object?>{
        DatabaseSchema.colMonthKey: '2026-12',
        DatabaseSchema.colCategoryId: 'fixed',
        DatabaseSchema.colTitle: 'Existing Rent',
        DatabaseSchema.colAmountCents: 50000,
        DatabaseSchema.colExpenseDate: '2026-12-01',
        DatabaseSchema.colCreatedAtMs: 2000,
        DatabaseSchema.colUpdatedAtMs: 2000,
        DatabaseSchema.colSyncId: 'v3-expense-1',
        DatabaseSchema.colSyncStatus: 'pending',
        DatabaseSchema.colIsDeleted: 0,
      });
      await v3Db.close();

      final upgradedAppDb = createFileTestDatabase(
        tempDir,
        fileName: 'mig_v3_v4.db',
      );
      try {
        final db = await upgradedAppDb.database;
        final versionRows = await db.rawQuery('PRAGMA user_version;');
        expect(versionRows.single.values.first, 4);

        final expenses = await db.query(DatabaseSchema.tableExpenses);
        expect(expenses.length, 1);
        expect(expenses.single[DatabaseSchema.colTitle], 'Existing Rent');
        expect(expenses.single[DatabaseSchema.colReceiptPath], isNull);

        final budgets = await db.query(DatabaseSchema.tableBudgets);
        expect(budgets.length, 1);
        expect(budgets.single[DatabaseSchema.colCapCents], 100000);

        final categories = await db.query(
          DatabaseSchema.tableCategories,
          orderBy: '${DatabaseSchema.colSortOrder} ASC',
        );
        expect(categories.length, 10);

        final sources = await db.query(DatabaseSchema.tableIncomeSources);
        expect(sources.length, 4);

        final incomes = await db.query(DatabaseSchema.tableIncomes);
        expect(incomes, isEmpty);

        final balancePrefs = SqliteBalancePreferences(upgradedAppDb);
        expect(await balancePrefs.loadOpeningBalanceCents(), 0);
        await balancePrefs.saveOpeningBalanceCents(2500000);
        expect(await balancePrefs.loadOpeningBalanceCents(), 2500000);
        expect(await balancePrefs.loadOpeningBalanceCents(userId: 'u1'), 0);
        await balancePrefs.saveOpeningBalanceCents(125000, userId: 'u1');
        expect(
          await balancePrefs.loadOpeningBalanceCents(userId: 'u1'),
          125000,
        );
        await expectLater(
          () => balancePrefs.saveOpeningBalanceCents(-1),
          throwsA(isA<RangeError>()),
        );

        final profilePrefs = SqliteUserProfilePreferences(upgradedAppDb);
        expect(
          await profilePrefs.loadUserType(),
          UserProfileType.workingProfessional,
        );
        await profilePrefs.saveUserType(UserProfileType.student);
        expect(await profilePrefs.loadUserType(), UserProfileType.student);
        expect(
          await profilePrefs.loadUserType(userId: 'u1'),
          UserProfileType.workingProfessional,
        );
      } finally {
        await upgradedAppDb.checkpointAndClose();
        if (tempDir.existsSync()) {
          await tempDir.delete(recursive: true);
        }
      }
    },
  );
}
