// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'income_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(incomeLocalDataSource)
final incomeLocalDataSourceProvider = IncomeLocalDataSourceProvider._();

final class IncomeLocalDataSourceProvider
    extends
        $FunctionalProvider<
          IncomeLocalDataSource,
          IncomeLocalDataSource,
          IncomeLocalDataSource
        >
    with $Provider<IncomeLocalDataSource> {
  IncomeLocalDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'incomeLocalDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$incomeLocalDataSourceHash();

  @$internal
  @override
  $ProviderElement<IncomeLocalDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  IncomeLocalDataSource create(Ref ref) {
    return incomeLocalDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IncomeLocalDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IncomeLocalDataSource>(value),
    );
  }
}

String _$incomeLocalDataSourceHash() =>
    r'e5efa2d1f383ad98905423500c71b3d6ac6d7a13';

@ProviderFor(incomeRepository)
final incomeRepositoryProvider = IncomeRepositoryProvider._();

final class IncomeRepositoryProvider
    extends
        $FunctionalProvider<
          IncomeRepository,
          IncomeRepository,
          IncomeRepository
        >
    with $Provider<IncomeRepository> {
  IncomeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'incomeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$incomeRepositoryHash();

  @$internal
  @override
  $ProviderElement<IncomeRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IncomeRepository create(Ref ref) {
    return incomeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IncomeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IncomeRepository>(value),
    );
  }
}

String _$incomeRepositoryHash() => r'e22df8f9273913c1b4c943759ea8fbd4e8a6d99a';

@ProviderFor(monthlyIncomes)
final monthlyIncomesProvider = MonthlyIncomesFamily._();

final class MonthlyIncomesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Income>>,
          List<Income>,
          FutureOr<List<Income>>
        >
    with $FutureModifier<List<Income>>, $FutureProvider<List<Income>> {
  MonthlyIncomesProvider._({
    required MonthlyIncomesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'monthlyIncomesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$monthlyIncomesHash();

  @override
  String toString() {
    return r'monthlyIncomesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Income>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Income>> create(Ref ref) {
    final argument = this.argument as String;
    return monthlyIncomes(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MonthlyIncomesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$monthlyIncomesHash() => r'3f3bea363685c098c35b6f6675fa46de97af2c59';

final class MonthlyIncomesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Income>>, String> {
  MonthlyIncomesFamily._()
    : super(
        retry: null,
        name: r'monthlyIncomesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MonthlyIncomesProvider call(String monthKey) =>
      MonthlyIncomesProvider._(argument: monthKey, from: this);

  @override
  String toString() => r'monthlyIncomesProvider';
}

@ProviderFor(yearlyIncomes)
final yearlyIncomesProvider = YearlyIncomesFamily._();

final class YearlyIncomesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Income>>,
          List<Income>,
          FutureOr<List<Income>>
        >
    with $FutureModifier<List<Income>>, $FutureProvider<List<Income>> {
  YearlyIncomesProvider._({
    required YearlyIncomesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'yearlyIncomesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$yearlyIncomesHash();

  @override
  String toString() {
    return r'yearlyIncomesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Income>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Income>> create(Ref ref) {
    final argument = this.argument as String;
    return yearlyIncomes(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is YearlyIncomesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$yearlyIncomesHash() => r'9b29eade14ba1b6919260fe9e06d63e74e89a2c3';

final class YearlyIncomesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Income>>, String> {
  YearlyIncomesFamily._()
    : super(
        retry: null,
        name: r'yearlyIncomesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  YearlyIncomesProvider call(String year) =>
      YearlyIncomesProvider._(argument: year, from: this);

  @override
  String toString() => r'yearlyIncomesProvider';
}

@ProviderFor(allIncomes)
final allIncomesProvider = AllIncomesProvider._();

final class AllIncomesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Income>>,
          List<Income>,
          FutureOr<List<Income>>
        >
    with $FutureModifier<List<Income>>, $FutureProvider<List<Income>> {
  AllIncomesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allIncomesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allIncomesHash();

  @$internal
  @override
  $FutureProviderElement<List<Income>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Income>> create(Ref ref) {
    return allIncomes(ref);
  }
}

String _$allIncomesHash() => r'91334ea597c5909ef69a9ef1d0f3fd96697502c7';

@ProviderFor(incomeSources)
final incomeSourcesProvider = IncomeSourcesProvider._();

final class IncomeSourcesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<IncomeSource>>,
          List<IncomeSource>,
          FutureOr<List<IncomeSource>>
        >
    with
        $FutureModifier<List<IncomeSource>>,
        $FutureProvider<List<IncomeSource>> {
  IncomeSourcesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'incomeSourcesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$incomeSourcesHash();

  @$internal
  @override
  $FutureProviderElement<List<IncomeSource>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<IncomeSource>> create(Ref ref) {
    return incomeSources(ref);
  }
}

String _$incomeSourcesHash() => r'45d6c42db049ee5e2c6772e18b962488ef3fe728';

@ProviderFor(IncomeActions)
final incomeActionsProvider = IncomeActionsProvider._();

final class IncomeActionsProvider
    extends $AsyncNotifierProvider<IncomeActions, void> {
  IncomeActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'incomeActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$incomeActionsHash();

  @$internal
  @override
  IncomeActions create() => IncomeActions();
}

String _$incomeActionsHash() => r'09997824446d8861793d50cd114dccc9ce3da652';

abstract class _$IncomeActions extends $AsyncNotifier<void> {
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
