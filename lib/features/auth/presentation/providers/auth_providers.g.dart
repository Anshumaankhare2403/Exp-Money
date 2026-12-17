// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(firebaseAuthRemoteDataSource)
final firebaseAuthRemoteDataSourceProvider =
    FirebaseAuthRemoteDataSourceProvider._();

final class FirebaseAuthRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          FirebaseAuthRemoteDataSource,
          FirebaseAuthRemoteDataSource,
          FirebaseAuthRemoteDataSource
        >
    with $Provider<FirebaseAuthRemoteDataSource> {
  FirebaseAuthRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'firebaseAuthRemoteDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$firebaseAuthRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<FirebaseAuthRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FirebaseAuthRemoteDataSource create(Ref ref) {
    return firebaseAuthRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FirebaseAuthRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FirebaseAuthRemoteDataSource>(value),
    );
  }
}

String _$firebaseAuthRemoteDataSourceHash() =>
    r'4a38e81515de5d92b5b5a37b6b3268747e43a858';

@ProviderFor(authRepository)
final authRepositoryProvider = AuthRepositoryProvider._();

final class AuthRepositoryProvider
    extends $FunctionalProvider<AuthRepository, AuthRepository, AuthRepository>
    with $Provider<AuthRepository> {
  AuthRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authRepositoryHash();

  @$internal
  @override
  $ProviderElement<AuthRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthRepository create(Ref ref) {
    return authRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthRepository>(value),
    );
  }
}

String _$authRepositoryHash() => r'79f3bd5361704c23cbe50a446cd75e22b97e107a';

@ProviderFor(authState)
final authStateProvider = AuthStateProvider._();

final class AuthStateProvider
    extends
        $FunctionalProvider<AsyncValue<AuthUser?>, AuthUser?, Stream<AuthUser?>>
    with $FutureModifier<AuthUser?>, $StreamProvider<AuthUser?> {
  AuthStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authStateHash();

  @$internal
  @override
  $StreamProviderElement<AuthUser?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<AuthUser?> create(Ref ref) {
    return authState(ref);
  }
}

String _$authStateHash() => r'97ca81ed728c8d7ba5b0f50eb8590093d8d3c5a9';

@ProviderFor(currentUserId)
final currentUserIdProvider = CurrentUserIdProvider._();

final class CurrentUserIdProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  CurrentUserIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserIdProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserIdHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return currentUserId(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$currentUserIdHash() => r'b7cf3929ab6040458a1c9c8bc247c46f8bc8edeb';

/// Active user profile persona (`Student` or `Working Professional`).

@ProviderFor(ActiveUserProfileType)
final activeUserProfileTypeProvider = ActiveUserProfileTypeProvider._();

/// Active user profile persona (`Student` or `Working Professional`).
final class ActiveUserProfileTypeProvider
    extends $AsyncNotifierProvider<ActiveUserProfileType, UserProfileType> {
  /// Active user profile persona (`Student` or `Working Professional`).
  ActiveUserProfileTypeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeUserProfileTypeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeUserProfileTypeHash();

  @$internal
  @override
  ActiveUserProfileType create() => ActiveUserProfileType();
}

String _$activeUserProfileTypeHash() =>
    r'5adc5de0e548b58e233985411ae965f5db34a560';

/// Active user profile persona (`Student` or `Working Professional`).

abstract class _$ActiveUserProfileType extends $AsyncNotifier<UserProfileType> {
  FutureOr<UserProfileType> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<UserProfileType>, UserProfileType>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<UserProfileType>, UserProfileType>,
              AsyncValue<UserProfileType>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Allows continuing in local SQLite mode before `google-services.json` is added.

@ProviderFor(LocalOfflineBypass)
final localOfflineBypassProvider = LocalOfflineBypassProvider._();

/// Allows continuing in local SQLite mode before `google-services.json` is added.
final class LocalOfflineBypassProvider
    extends $NotifierProvider<LocalOfflineBypass, bool> {
  /// Allows continuing in local SQLite mode before `google-services.json` is added.
  LocalOfflineBypassProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localOfflineBypassProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localOfflineBypassHash();

  @$internal
  @override
  LocalOfflineBypass create() => LocalOfflineBypass();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$localOfflineBypassHash() =>
    r'065681427ee4c1613f81871b9c0abcb4d9d113e0';

/// Allows continuing in local SQLite mode before `google-services.json` is added.

abstract class _$LocalOfflineBypass extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(AuthController)
final authControllerProvider = AuthControllerProvider._();

final class AuthControllerProvider
    extends $AsyncNotifierProvider<AuthController, void> {
  AuthControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authControllerHash();

  @$internal
  @override
  AuthController create() => AuthController();
}

String _$authControllerHash() => r'9e38f661ecce2753ded91c4d1f6a3b93e3f86bed';

abstract class _$AuthController extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
