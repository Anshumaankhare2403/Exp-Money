import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:exp_money/core/theme/theme_preferences.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

/// Offline SQLite-backed implementation of [ThemePreferences].
class SqliteThemePreferences implements ThemePreferences {
  const SqliteThemePreferences(this._appDatabase);

  final AppDatabase _appDatabase;

  @override
  Future<ThemeMode> loadThemeMode() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      DatabaseSchema.tableAppSettings,
      columns: const <String>[DatabaseSchema.colSettingValue],
      where: '${DatabaseSchema.colSettingKey} = ?',
      whereArgs: const <Object?>[AppConfig.settingThemeModeKey],
      limit: 1,
    );
    if (rows.isEmpty) {
      return ThemeMode.system;
    }
    final raw = rows.single[DatabaseSchema.colSettingValue] as String?;
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    final db = await _appDatabase.database;
    final encoded = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await db.insert(
      DatabaseSchema.tableAppSettings,
      <String, Object?>{
        DatabaseSchema.colSettingKey: AppConfig.settingThemeModeKey,
        DatabaseSchema.colSettingValue: encoded,
        DatabaseSchema.colUpdatedAtMs: DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
