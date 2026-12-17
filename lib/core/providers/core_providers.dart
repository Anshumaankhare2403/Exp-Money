import 'dart:async';

import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/core/database/sqlite_balance_preferences.dart';
import 'package:exp_money/core/database/sqlite_theme_preferences.dart';
import 'package:exp_money/core/database/sqlite_user_profile_preferences.dart';
import 'package:exp_money/core/settings/balance_preferences.dart';
import 'package:exp_money/core/settings/user_profile_preferences.dart';
import 'package:exp_money/core/theme/theme_preferences.dart';
import 'package:exp_money/core/utils/month_key_utils.dart';
import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'core_providers.g.dart';

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) => AppDatabase.instance;

@Riverpod(keepAlive: true)
ThemePreferences themePreferences(Ref ref) {
  return SqliteThemePreferences(ref.watch(appDatabaseProvider));
}

@Riverpod(keepAlive: true)
BalancePreferences balancePreferences(Ref ref) {
  return SqliteBalancePreferences(ref.watch(appDatabaseProvider));
}

@Riverpod(keepAlive: true)
UserProfilePreferences userProfilePreferences(Ref ref) {
  return SqliteUserProfilePreferences(ref.watch(appDatabaseProvider));
}

@Riverpod(keepAlive: true)
class AppThemeMode extends _$AppThemeMode {
  var _hasExplicitOverride = false;

  @override
  ThemeMode build() {
    unawaited(_hydrateFromStorage());
    return ThemeMode.system;
  }

  Future<void> _hydrateFromStorage() async {
    try {
      final saved = await ref.read(themePreferencesProvider).loadThemeMode();
      if (!_hasExplicitOverride && ref.mounted) {
        state = saved;
      }
    } on Object {
      // Fall back safely to system theme mode if preferences cannot be loaded.
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _hasExplicitOverride = true;
    state = mode;
    await ref.read(themePreferencesProvider).saveThemeMode(mode);
  }

  Future<void> toggleLightDark(Brightness currentBrightness) {
    final nextMode = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    return setThemeMode(nextMode);
  }
}

@Riverpod(keepAlive: true)
class SelectedMonthKey extends _$SelectedMonthKey {
  @override
  String build() => MonthKeyUtils.fromDateTime(DateTime.now());

  void selectMonth(String monthKey) {
    if (!MonthKeyUtils.isValidMonthKey(monthKey)) {
      throw ArgumentError.value(monthKey, 'monthKey', 'Invalid YYYY-MM key');
    }
    state = monthKey;
  }

  void previousMonth() {
    state = MonthKeyUtils.shiftMonth(state, -1);
  }

  void nextMonth() {
    state = MonthKeyUtils.shiftMonth(state, 1);
  }
}
