// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(expenseLocalDataSource)
final expenseLocalDataSourceProvider = ExpenseLocalDataSourceProvider._();

final class ExpenseLocalDataSourceProvider
    extends
        $FunctionalProvider<
          ExpenseLocalDataSource,
          ExpenseLocalDataSource,
          ExpenseLocalDataSource
        >
    with $Provider<ExpenseLocalDataSource> {
  ExpenseLocalDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expenseLocalDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expenseLocalDataSourceHash();

  @$internal
  @override
  $ProviderElement<ExpenseLocalDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ExpenseLocalDataSource create(Ref ref) {
    return expenseLocalDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExpenseLocalDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExpenseLocalDataSource>(value),
    );
  }
}

String _$expenseLocalDataSourceHash() =>
    r'ec890bb08c648071c50bc46721e9c1770ead3a8e';

@ProviderFor(receiptStorageService)
final receiptStorageServiceProvider = ReceiptStorageServiceProvider._();

final class ReceiptStorageServiceProvider
    extends
        $FunctionalProvider<
          ReceiptStorageService,
          ReceiptStorageService,
          ReceiptStorageService
        >
    with $Provider<ReceiptStorageService> {
  ReceiptStorageServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'receiptStorageServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$receiptStorageServiceHash();

  @$internal
  @override
  $ProviderElement<ReceiptStorageService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReceiptStorageService create(Ref ref) {
    return receiptStorageService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReceiptStorageService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReceiptStorageService>(value),
    );
  }
}

String _$receiptStorageServiceHash() =>
    r'44fe856ac2b872246d38b8dfcde7016631e0a4aa';

@ProviderFor(expenseRepository)
final expenseRepositoryProvider = ExpenseRepositoryProvider._();

final class ExpenseRepositoryProvider
    extends
        $FunctionalProvider<
          ExpenseRepository,
          ExpenseRepository,
          ExpenseRepository
        >
    with $Provider<ExpenseRepository> {
  ExpenseRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expenseRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expenseRepositoryHash();

  @$internal
  @override
  $ProviderElement<ExpenseRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ExpenseRepository create(Ref ref) {
    return expenseRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExpenseRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExpenseRepository>(value),
    );
  }
}

String _$expenseRepositoryHash() => r'74ba34f3eab1218daef1b3cd846c08c9dc72ab5f';

@ProviderFor(monthlyExpenses)
final monthlyExpensesProvider = MonthlyExpensesFamily._();

final class MonthlyExpensesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Expense>>,
          List<Expense>,
          FutureOr<List<Expense>>
        >
    with $FutureModifier<List<Expense>>, $FutureProvider<List<Expense>> {
  MonthlyExpensesProvider._({
    required MonthlyExpensesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'monthlyExpensesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$monthlyExpensesHash();

  @override
  String toString() {
    return r'monthlyExpensesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Expense>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Expense>> create(Ref ref) {
    final argument = this.argument as String;
    return monthlyExpenses(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MonthlyExpensesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$monthlyExpensesHash() => r'8556a8e264945fc8bc1f1a83bba31b08bfd2097a';

final class MonthlyExpensesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Expense>>, String> {
  MonthlyExpensesFamily._()
    : super(
        retry: null,
        name: r'monthlyExpensesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MonthlyExpensesProvider call(String monthKey) =>
      MonthlyExpensesProvider._(argument: monthKey, from: this);

  @override
  String toString() => r'monthlyExpensesProvider';
}

@ProviderFor(yearlyExpenses)
final yearlyExpensesProvider = YearlyExpensesFamily._();

final class YearlyExpensesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Expense>>,
          List<Expense>,
          FutureOr<List<Expense>>
        >
    with $FutureModifier<List<Expense>>, $FutureProvider<List<Expense>> {
  YearlyExpensesProvider._({
    required YearlyExpensesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'yearlyExpensesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$yearlyExpensesHash();

  @override
  String toString() {
    return r'yearlyExpensesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Expense>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Expense>> create(Ref ref) {
    final argument = this.argument as String;
    return yearlyExpenses(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is YearlyExpensesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$yearlyExpensesHash() => r'5a19e2e89379e48f259f1d5714a6c5419847f3c3';

final class YearlyExpensesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Expense>>, String> {
  YearlyExpensesFamily._()
    : super(
        retry: null,
        name: r'yearlyExpensesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  YearlyExpensesProvider call(String year) =>
      YearlyExpensesProvider._(argument: year, from: this);

  @override
  String toString() => r'yearlyExpensesProvider';
}

@ProviderFor(allExpenses)
final allExpensesProvider = AllExpensesProvider._();

final class AllExpensesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Expense>>,
          List<Expense>,
          FutureOr<List<Expense>>
        >
    with $FutureModifier<List<Expense>>, $FutureProvider<List<Expense>> {
  AllExpensesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allExpensesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allExpensesHash();

  @$internal
  @override
  $FutureProviderElement<List<Expense>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Expense>> create(Ref ref) {
    return allExpenses(ref);
  }
}

String _$allExpensesHash() => r'2ce2338fc725f59b0d61fa4c14d8ad47aae38436';

@ProviderFor(ExpenseActions)
final expenseActionsProvider = ExpenseActionsProvider._();

final class ExpenseActionsProvider
    extends $AsyncNotifierProvider<ExpenseActions, void> {
  ExpenseActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expenseActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expenseActionsHash();

  @$internal
  @override
  ExpenseActions create() => ExpenseActions();
}

String _$expenseActionsHash() => r'2303a99e3516ec1b554dbb9172682517f2f5b0dc';

abstract class _$ExpenseActions extends $AsyncNotifier<void> {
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
