import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:exp_money/core/settings/balance_preferences.dart';
import 'package:sqflite/sqflite.dart';

/// Offline SQLite-backed implementation of [BalancePreferences].
class SqliteBalancePreferences implements BalancePreferences {
  const SqliteBalancePreferences(this._appDatabase);

  final AppDatabase _appDatabase;

  static String settingKeyForUser(String? userId) {
    final suffix = (userId == null || userId.trim().isEmpty)
        ? AppConfig.settingOpeningBalanceLocalSuffix
        : userId.trim();
    return '${AppConfig.settingOpeningBalancePrefix}$suffix';
  }

  @override
  Future<int> loadOpeningBalanceCents({String? userId}) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      DatabaseSchema.tableAppSettings,
      columns: const <String>[DatabaseSchema.colSettingValue],
      where: '${DatabaseSchema.colSettingKey} = ?',
      whereArgs: <Object?>[settingKeyForUser(userId)],
      limit: 1,
    );
    if (rows.isEmpty) {
      return 0;
    }
    final raw = rows.single[DatabaseSchema.colSettingValue] as String?;
    final parsed = int.tryParse(raw ?? '');
    if (parsed == null || parsed < 0) {
      return 0;
    }
    return parsed > AppConfig.maxAmountCents
        ? AppConfig.maxAmountCents
        : parsed;
  }

  @override
  Future<void> saveOpeningBalanceCents(
    int amountCents, {
    String? userId,
  }) async {
    if (amountCents < 0 || amountCents > AppConfig.maxAmountCents) {
      throw RangeError.range(
        amountCents,
        0,
        AppConfig.maxAmountCents,
        'amountCents',
      );
    }
    final db = await _appDatabase.database;
    await db.insert(
      DatabaseSchema.tableAppSettings,
      <String, Object?>{
        DatabaseSchema.colSettingKey: settingKeyForUser(userId),
        DatabaseSchema.colSettingValue: amountCents.toString(),
        DatabaseSchema.colUpdatedAtMs: DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
