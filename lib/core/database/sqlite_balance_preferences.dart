import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/core/database/sqlite_user_setting_helper.dart';
import 'package:exp_money/core/settings/balance_preferences.dart';

/// Offline SQLite-backed implementation of [BalancePreferences].
class SqliteBalancePreferences implements BalancePreferences {
  const SqliteBalancePreferences(this._appDatabase);

  final AppDatabase _appDatabase;

  static String settingKeyForUser(String? userId) =>
      SqliteUserSettingHelper.settingKey(
        AppConfig.settingOpeningBalancePrefix,
        userId,
      );

  @override
  Future<int> loadOpeningBalanceCents({String? userId}) async {
    final raw = await SqliteUserSettingHelper.readValue(
      _appDatabase,
      prefix: AppConfig.settingOpeningBalancePrefix,
      userId: userId,
    );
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
    await SqliteUserSettingHelper.writeValue(
      _appDatabase,
      prefix: AppConfig.settingOpeningBalancePrefix,
      value: amountCents.toString(),
      userId: userId,
    );
  }
}
