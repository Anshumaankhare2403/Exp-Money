import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:sqflite/sqflite.dart';

/// Shared helper for reading/writing user-scoped values in `app_settings`.
abstract final class SqliteUserSettingHelper {
  static String settingKey(String prefix, String? userId) {
    final suffix = (userId == null || userId.trim().isEmpty)
        ? AppConfig.settingOpeningBalanceLocalSuffix
        : userId.trim();
    return '$prefix$suffix';
  }

  static Future<String?> readValue(
    AppDatabase appDatabase, {
    required String prefix,
    String? userId,
  }) async {
    final db = await appDatabase.database;
    final rows = await db.query(
      DatabaseSchema.tableAppSettings,
      columns: const <String>[DatabaseSchema.colSettingValue],
      where: '${DatabaseSchema.colSettingKey} = ?',
      whereArgs: <Object?>[settingKey(prefix, userId)],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return rows.single[DatabaseSchema.colSettingValue] as String?;
  }

  static Future<void> writeValue(
    AppDatabase appDatabase, {
    required String prefix,
    required String value,
    String? userId,
  }) async {
    final db = await appDatabase.database;
    await db.insert(
      DatabaseSchema.tableAppSettings,
      <String, Object?>{
        DatabaseSchema.colSettingKey: settingKey(prefix, userId),
        DatabaseSchema.colSettingValue: value,
        DatabaseSchema.colUpdatedAtMs: DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
