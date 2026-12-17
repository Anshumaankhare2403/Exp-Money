// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(backupLocalDataSource)
final backupLocalDataSourceProvider = BackupLocalDataSourceProvider._();

final class BackupLocalDataSourceProvider
    extends
        $FunctionalProvider<
          BackupLocalDataSource,
          BackupLocalDataSource,
          BackupLocalDataSource
        >
    with $Provider<BackupLocalDataSource> {
  BackupLocalDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupLocalDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backupLocalDataSourceHash();

  @$internal
  @override
  $ProviderElement<BackupLocalDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  BackupLocalDataSource create(Ref ref) {
    return backupLocalDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BackupLocalDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BackupLocalDataSource>(value),
    );
  }
}

String _$backupLocalDataSourceHash() =>
    r'6b6a6adaa7342735885f4983e9e79caa8353622f';

@ProviderFor(backupRepository)
final backupRepositoryProvider = BackupRepositoryProvider._();

final class BackupRepositoryProvider
    extends
        $FunctionalProvider<
          BackupRepository,
          BackupRepository,
          BackupRepository
        >
    with $Provider<BackupRepository> {
  BackupRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backupRepositoryHash();

  @$internal
  @override
  $ProviderElement<BackupRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BackupRepository create(Ref ref) {
    return backupRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BackupRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BackupRepository>(value),
    );
  }
}

String _$backupRepositoryHash() => r'941b86386de5299520106f9eebad2b6eeb40a0bd';

@ProviderFor(BackupController)
final backupControllerProvider = BackupControllerProvider._();

final class BackupControllerProvider
    extends $AsyncNotifierProvider<BackupController, BackupOperationResult?> {
  BackupControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backupControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backupControllerHash();

  @$internal
  @override
  BackupController create() => BackupController();
}

String _$backupControllerHash() => r'9132328d2ac680169b436901cf2086ea1e012709';

abstract class _$BackupController
    extends $AsyncNotifier<BackupOperationResult?> {
  FutureOr<BackupOperationResult?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<BackupOperationResult?>, BackupOperationResult?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<BackupOperationResult?>,
                BackupOperationResult?
              >,
              AsyncValue<BackupOperationResult?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
