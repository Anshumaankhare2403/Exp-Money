import 'dart:io';

import 'package:exp_money/core/database/app_database.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

var _ffiInitialized = false;

void ensureSqfliteFfiInitialized() {
  if (!_ffiInitialized) {
    sqfliteFfiInit();
    _ffiInitialized = true;
  }
}

AppDatabase createInMemoryTestDatabase({int Function()? nowMillisProvider}) {
  ensureSqfliteFfiInitialized();
  return AppDatabase.forTesting(
    databaseFactory: databaseFactoryFfi,
    databasePath: inMemoryDatabasePath,
    nowMillisProvider: nowMillisProvider,
  );
}

AppDatabase createFileTestDatabase(
  Directory dir, {
  String fileName = 'test_exp_money.db',
  int Function()? nowMillisProvider,
}) {
  ensureSqfliteFfiInitialized();
  return AppDatabase.forTesting(
    databaseFactory: databaseFactoryFfi,
    databasePath: p.join(dir.path, fileName),
    nowMillisProvider: nowMillisProvider,
  );
}
