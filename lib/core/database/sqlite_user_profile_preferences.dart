import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/core/database/sqlite_user_setting_helper.dart';
import 'package:exp_money/core/settings/user_profile_preferences.dart';
import 'package:exp_money/core/settings/user_profile_type.dart';

/// Offline SQLite-backed implementation of [UserProfilePreferences].
class SqliteUserProfilePreferences implements UserProfilePreferences {
  const SqliteUserProfilePreferences(this._appDatabase);

  final AppDatabase _appDatabase;

  @override
  Future<UserProfileType> loadUserType({String? userId}) async {
    final raw = await SqliteUserSettingHelper.readValue(
      _appDatabase,
      prefix: AppConfig.settingUserProfileTypePrefix,
      userId: userId,
    );
    return UserProfileType.fromId(raw);
  }

  @override
  Future<void> saveUserType(
    UserProfileType userType, {
    String? userId,
  }) {
    return SqliteUserSettingHelper.writeValue(
      _appDatabase,
      prefix: AppConfig.settingUserProfileTypePrefix,
      value: userType.id,
      userId: userId,
    );
  }
}
