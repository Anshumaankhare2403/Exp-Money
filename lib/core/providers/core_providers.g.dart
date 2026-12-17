// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'core_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'a79de2cda4d92bb93dad49734d86e1d57c8e86a7';

@ProviderFor(themePreferences)
final themePreferencesProvider = ThemePreferencesProvider._();

final class ThemePreferencesProvider
    extends
        $FunctionalProvider<
          ThemePreferences,
          ThemePreferences,
          ThemePreferences
        >
    with $Provider<ThemePreferences> {
  ThemePreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themePreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themePreferencesHash();

  @$internal
  @override
  $ProviderElement<ThemePreferences> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ThemePreferences create(Ref ref) {
    return themePreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemePreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemePreferences>(value),
    );
  }
}

String _$themePreferencesHash() => r'9984b30534a3a374fdf3aa90bcb1809a50413749';

@ProviderFor(balancePreferences)
final balancePreferencesProvider = BalancePreferencesProvider._();

final class BalancePreferencesProvider
    extends
        $FunctionalProvider<
          BalancePreferences,
          BalancePreferences,
          BalancePreferences
        >
    with $Provider<BalancePreferences> {
  BalancePreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'balancePreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$balancePreferencesHash();

  @$internal
  @override
  $ProviderElement<BalancePreferences> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  BalancePreferences create(Ref ref) {
    return balancePreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BalancePreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BalancePreferences>(value),
    );
  }
}

String _$balancePreferencesHash() =>
    r'8d0e0b882a5c32db9ffa5e8f8da3fdfaad6761e0';

@ProviderFor(userProfilePreferences)
final userProfilePreferencesProvider = UserProfilePreferencesProvider._();

final class UserProfilePreferencesProvider
    extends
        $FunctionalProvider<
          UserProfilePreferences,
          UserProfilePreferences,
          UserProfilePreferences
        >
    with $Provider<UserProfilePreferences> {
  UserProfilePreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userProfilePreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userProfilePreferencesHash();

  @$internal
  @override
  $ProviderElement<UserProfilePreferences> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UserProfilePreferences create(Ref ref) {
    return userProfilePreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UserProfilePreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UserProfilePreferences>(value),
    );
  }
}

String _$userProfilePreferencesHash() =>
    r'c7cec746aa0f44f1506a6d38594835ca1d67a072';

@ProviderFor(AppThemeMode)
final appThemeModeProvider = AppThemeModeProvider._();

final class AppThemeModeProvider
    extends $NotifierProvider<AppThemeMode, ThemeMode> {
  AppThemeModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appThemeModeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appThemeModeHash();

  @$internal
  @override
  AppThemeMode create() => AppThemeMode();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeMode>(value),
    );
  }
}

String _$appThemeModeHash() => r'0d8c424b425e1cd3230d936f65ecccad2bb53134';

abstract class _$AppThemeMode extends $Notifier<ThemeMode> {
  ThemeMode build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ThemeMode, ThemeMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ThemeMode, ThemeMode>,
              ThemeMode,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(SelectedMonthKey)
final selectedMonthKeyProvider = SelectedMonthKeyProvider._();

final class SelectedMonthKeyProvider
    extends $NotifierProvider<SelectedMonthKey, String> {
  SelectedMonthKeyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedMonthKeyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedMonthKeyHash();

  @$internal
  @override
  SelectedMonthKey create() => SelectedMonthKey();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$selectedMonthKeyHash() => r'929c795a5e370f28e57ad751a57c993e28292b9d';

abstract class _$SelectedMonthKey extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
