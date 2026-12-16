// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(budgetLocalDataSource)
final budgetLocalDataSourceProvider = BudgetLocalDataSourceProvider._();

final class BudgetLocalDataSourceProvider
    extends
        $FunctionalProvider<
          BudgetLocalDataSource,
          BudgetLocalDataSource,
          BudgetLocalDataSource
        >
    with $Provider<BudgetLocalDataSource> {
  BudgetLocalDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'budgetLocalDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$budgetLocalDataSourceHash();

  @$internal
  @override
  $ProviderElement<BudgetLocalDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  BudgetLocalDataSource create(Ref ref) {
    return budgetLocalDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BudgetLocalDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BudgetLocalDataSource>(value),
    );
  }
}

String _$budgetLocalDataSourceHash() =>
    r'6ee50e848076bacd5abcd0b5c23016cc1f448bf7';

@ProviderFor(budgetRepository)
final budgetRepositoryProvider = BudgetRepositoryProvider._();

final class BudgetRepositoryProvider
    extends
        $FunctionalProvider<
          BudgetRepository,
          BudgetRepository,
          BudgetRepository
        >
    with $Provider<BudgetRepository> {
  BudgetRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'budgetRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$budgetRepositoryHash();

  @$internal
  @override
  $ProviderElement<BudgetRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BudgetRepository create(Ref ref) {
    return budgetRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BudgetRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BudgetRepository>(value),
    );
  }
}

String _$budgetRepositoryHash() => r'b93b2ec019429a5236938a4c619426098ce59728';

@ProviderFor(budgetCalculationService)
final budgetCalculationServiceProvider = BudgetCalculationServiceProvider._();

final class BudgetCalculationServiceProvider
    extends
        $FunctionalProvider<
          BudgetCalculationService,
          BudgetCalculationService,
          BudgetCalculationService
        >
    with $Provider<BudgetCalculationService> {
  BudgetCalculationServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'budgetCalculationServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$budgetCalculationServiceHash();

  @$internal
  @override
  $ProviderElement<BudgetCalculationService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  BudgetCalculationService create(Ref ref) {
    return budgetCalculationService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BudgetCalculationService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BudgetCalculationService>(value),
    );
  }
}

String _$budgetCalculationServiceHash() =>
    r'65222613cdbb160fc2bd133741f3360ad98caa77';

@ProviderFor(monthlyBudgetCaps)
final monthlyBudgetCapsProvider = MonthlyBudgetCapsFamily._();

final class MonthlyBudgetCapsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<ExpenseCategory, BudgetCap>>,
          Map<ExpenseCategory, BudgetCap>,
          FutureOr<Map<ExpenseCategory, BudgetCap>>
        >
    with
        $FutureModifier<Map<ExpenseCategory, BudgetCap>>,
        $FutureProvider<Map<ExpenseCategory, BudgetCap>> {
  MonthlyBudgetCapsProvider._({
    required MonthlyBudgetCapsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'monthlyBudgetCapsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$monthlyBudgetCapsHash();

  @override
  String toString() {
    return r'monthlyBudgetCapsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Map<ExpenseCategory, BudgetCap>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<ExpenseCategory, BudgetCap>> create(Ref ref) {
    final argument = this.argument as String;
    return monthlyBudgetCaps(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MonthlyBudgetCapsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$monthlyBudgetCapsHash() => r'89aa4dd33c4dca649a0d938c9469b227a02f9245';

final class MonthlyBudgetCapsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Map<ExpenseCategory, BudgetCap>>,
          String
        > {
  MonthlyBudgetCapsFamily._()
    : super(
        retry: null,
        name: r'monthlyBudgetCapsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MonthlyBudgetCapsProvider call(String monthKey) =>
      MonthlyBudgetCapsProvider._(argument: monthKey, from: this);

  @override
  String toString() => r'monthlyBudgetCapsProvider';
}

@ProviderFor(monthlyBudgetSummary)
final monthlyBudgetSummaryProvider = MonthlyBudgetSummaryFamily._();

final class MonthlyBudgetSummaryProvider
    extends
        $FunctionalProvider<
          AsyncValue<MonthlyBudgetSummary>,
          MonthlyBudgetSummary,
          FutureOr<MonthlyBudgetSummary>
        >
    with
        $FutureModifier<MonthlyBudgetSummary>,
        $FutureProvider<MonthlyBudgetSummary> {
  MonthlyBudgetSummaryProvider._({
    required MonthlyBudgetSummaryFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'monthlyBudgetSummaryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$monthlyBudgetSummaryHash();

  @override
  String toString() {
    return r'monthlyBudgetSummaryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<MonthlyBudgetSummary> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<MonthlyBudgetSummary> create(Ref ref) {
    final argument = this.argument as String;
    return monthlyBudgetSummary(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MonthlyBudgetSummaryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$monthlyBudgetSummaryHash() =>
    r'663a47c69eaa08dcaa61868464471537eaf27346';

final class MonthlyBudgetSummaryFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<MonthlyBudgetSummary>, String> {
  MonthlyBudgetSummaryFamily._()
    : super(
        retry: null,
        name: r'monthlyBudgetSummaryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MonthlyBudgetSummaryProvider call(String monthKey) =>
      MonthlyBudgetSummaryProvider._(argument: monthKey, from: this);

  @override
  String toString() => r'monthlyBudgetSummaryProvider';
}

@ProviderFor(BudgetCapActions)
final budgetCapActionsProvider = BudgetCapActionsProvider._();

final class BudgetCapActionsProvider
    extends $AsyncNotifierProvider<BudgetCapActions, void> {
  BudgetCapActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'budgetCapActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$budgetCapActionsHash();

  @$internal
  @override
  BudgetCapActions create() => BudgetCapActions();
}

String _$budgetCapActionsHash() => r'b08c277458fe201e0f937880c7e073ecb89f85bd';

abstract class _$BudgetCapActions extends $AsyncNotifier<void> {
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
