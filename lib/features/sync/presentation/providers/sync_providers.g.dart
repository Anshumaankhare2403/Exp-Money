// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(syncLocalDataSource)
final syncLocalDataSourceProvider = SyncLocalDataSourceProvider._();

final class SyncLocalDataSourceProvider
    extends
        $FunctionalProvider<
          SyncLocalDataSource,
          SyncLocalDataSource,
          SyncLocalDataSource
        >
    with $Provider<SyncLocalDataSource> {
  SyncLocalDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncLocalDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncLocalDataSourceHash();

  @$internal
  @override
  $ProviderElement<SyncLocalDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SyncLocalDataSource create(Ref ref) {
    return syncLocalDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncLocalDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncLocalDataSource>(value),
    );
  }
}

String _$syncLocalDataSourceHash() =>
    r'389977dd35414f7b28371adc1ee4c3d0ba1909b7';

@ProviderFor(syncRemoteDataSource)
final syncRemoteDataSourceProvider = SyncRemoteDataSourceProvider._();

final class SyncRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          SyncRemoteDataSource,
          SyncRemoteDataSource,
          SyncRemoteDataSource
        >
    with $Provider<SyncRemoteDataSource> {
  SyncRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncRemoteDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<SyncRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SyncRemoteDataSource create(Ref ref) {
    return syncRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncRemoteDataSource>(value),
    );
  }
}

String _$syncRemoteDataSourceHash() =>
    r'18e5e7b7a383d5f466fb186fa3891c724721536c';

@ProviderFor(syncRepository)
final syncRepositoryProvider = SyncRepositoryProvider._();

final class SyncRepositoryProvider
    extends $FunctionalProvider<SyncRepository, SyncRepository, SyncRepository>
    with $Provider<SyncRepository> {
  SyncRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncRepositoryHash();

  @$internal
  @override
  $ProviderElement<SyncRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncRepository create(Ref ref) {
    return syncRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncRepository>(value),
    );
  }
}

String _$syncRepositoryHash() => r'9b4e6600373f5e60eca6fee07278695238f6023e';

@ProviderFor(lastSyncTime)
final lastSyncTimeProvider = LastSyncTimeFamily._();

final class LastSyncTimeProvider
    extends
        $FunctionalProvider<
          AsyncValue<DateTime?>,
          DateTime?,
          FutureOr<DateTime?>
        >
    with $FutureModifier<DateTime?>, $FutureProvider<DateTime?> {
  LastSyncTimeProvider._({
    required LastSyncTimeFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'lastSyncTimeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$lastSyncTimeHash();

  @override
  String toString() {
    return r'lastSyncTimeProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<DateTime?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<DateTime?> create(Ref ref) {
    final argument = this.argument as String;
    return lastSyncTime(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LastSyncTimeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$lastSyncTimeHash() => r'125249fddb6fac5f142144d14320754891d26b05';

final class LastSyncTimeFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<DateTime?>, String> {
  LastSyncTimeFamily._()
    : super(
        retry: null,
        name: r'lastSyncTimeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LastSyncTimeProvider call(String userId) =>
      LastSyncTimeProvider._(argument: userId, from: this);

  @override
  String toString() => r'lastSyncTimeProvider';
}

@ProviderFor(SyncController)
final syncControllerProvider = SyncControllerProvider._();

final class SyncControllerProvider
    extends $AsyncNotifierProvider<SyncController, SyncSummary?> {
  SyncControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncControllerHash();

  @$internal
  @override
  SyncController create() => SyncController();
}

String _$syncControllerHash() => r'e9c4e30fad1a9377165b5f03ee9c7ddc503b5468';

abstract class _$SyncController extends $AsyncNotifier<SyncSummary?> {
  FutureOr<SyncSummary?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<SyncSummary?>, SyncSummary?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<SyncSummary?>, SyncSummary?>,
              AsyncValue<SyncSummary?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
