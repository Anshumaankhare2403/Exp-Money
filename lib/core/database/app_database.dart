import 'dart:async';
import 'dart:io';

import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/database/database_migrations.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Singleton manager for the local SQLite database connection and lifecycle.
class AppDatabase {
  AppDatabase._({
    DatabaseFactory? databaseFactoryOverride,
    String? databasePathOverride,
    int Function()? nowMillisProvider,
  }) : _databaseFactory = databaseFactoryOverride ?? databaseFactory,
       _databasePathOverride = databasePathOverride,
       _nowMillis = nowMillisProvider ?? _defaultNowMillis;

  /// Isolated instance constructor for unit/integration tests with sqflite_common_ffi.
  factory AppDatabase.forTesting({
    required DatabaseFactory databaseFactory,
    String? databasePath,
    int Function()? nowMillisProvider,
  }) {
    return AppDatabase._(
      databaseFactoryOverride: databaseFactory,
      databasePathOverride: databasePath ?? inMemoryDatabasePath,
      nowMillisProvider: nowMillisProvider,
    );
  }

  /// Production application singleton.
  static final AppDatabase instance = AppDatabase._();

  static int _defaultNowMillis() => DateTime.now().millisecondsSinceEpoch;

  final DatabaseFactory _databaseFactory;
  final String? _databasePathOverride;
  final int Function() _nowMillis;

  Database? _database;
  Completer<Database>? _openLock;
  String? _resolvedPath;

  DatabaseFactory get activeFactory => _databaseFactory;

  /// Returns the open [Database], initializing and migrating if required.
  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) {
      return existing;
    }

    final inFlight = _openLock;
    if (inFlight != null) {
      return inFlight.future;
    }

    final lock = Completer<Database>();
    _openLock = lock;

    try {
      final path = await getDatabaseFilePath();
      final db = await _databaseFactory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: AppConfig.databaseVersion,
          onConfigure: (db) async {
            await db.execute(DatabaseSchema.pragmaEnableForeignKeys);
            if (path != inMemoryDatabasePath) {
              await db.rawQuery(DatabaseSchema.pragmaWalMode);
            }
          },
          onCreate: (db, version) async {
            await db.transaction((txn) async {
              await DatabaseMigrations.createLatest(txn, _nowMillis());
            });
          },
          onUpgrade: (db, oldVersion, newVersion) async {
            await db.transaction((txn) async {
              await DatabaseMigrations.upgrade(
                txn,
                oldVersion: oldVersion,
                newVersion: newVersion,
                nowMs: _nowMillis(),
              );
            });
          },
          onDowngrade: onDatabaseDowngradeDelete,
        ),
      );
      _database = db;
      lock.complete(db);
      return db;
    } catch (error, stackTrace) {
      lock.completeError(error, stackTrace);
      rethrow;
    } finally {
      _openLock = null;
    }
  }

  /// Resolves `<appDocumentsDir>/database/exp_money.db` via `path_provider`.
  Future<String> getDatabaseFilePath() async {
    final override = _databasePathOverride;
    if (override != null) {
      return override;
    }

    final cached = _resolvedPath;
    if (cached != null) {
      return cached;
    }

    final docsDir = await getApplicationDocumentsDirectory();
    final dbDir = Directory(
      p.join(docsDir.path, AppConfig.databaseDirectoryName),
    );
    if (!dbDir.existsSync()) {
      await dbDir.create(recursive: true);
    }

    final resolved = p.join(dbDir.path, AppConfig.databaseFileName);
    _resolvedPath = resolved;
    return resolved;
  }

  /// Flushes WAL frames into the primary `.db` file and closes the handle.
  ///
  /// MUST be called before reading raw `.db` bytes for backup or overwriting
  /// the live database during offline restore.
  Future<void> checkpointAndClose() async {
    final inFlight = _openLock;
    if (inFlight != null) {
      await inFlight.future;
    }

    final db = _database;
    if (db != null && db.isOpen) {
      final path = await getDatabaseFilePath();
      if (path != inMemoryDatabasePath) {
        await db.rawQuery(DatabaseSchema.pragmaWalCheckpointTruncate);
      }
      await db.close();
    }
    _database = null;
  }

  /// Reopens the database after an offline `.db` backup or restore completes.
  Future<Database> reopen() => database;
}
