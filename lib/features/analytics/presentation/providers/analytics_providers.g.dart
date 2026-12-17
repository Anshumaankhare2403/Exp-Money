// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(analyticsCalculationService)
final analyticsCalculationServiceProvider =
    AnalyticsCalculationServiceProvider._();

final class AnalyticsCalculationServiceProvider
    extends
        $FunctionalProvider<
          AnalyticsCalculationService,
          AnalyticsCalculationService,
          AnalyticsCalculationService
        >
    with $Provider<AnalyticsCalculationService> {
  AnalyticsCalculationServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'analyticsCalculationServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$analyticsCalculationServiceHash();

  @$internal
  @override
  $ProviderElement<AnalyticsCalculationService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AnalyticsCalculationService create(Ref ref) {
    return analyticsCalculationService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AnalyticsCalculationService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AnalyticsCalculationService>(value),
    );
  }
}

String _$analyticsCalculationServiceHash() =>
    r'3c234a051032f1ab586cc5b935490bef63393d2d';

@ProviderFor(DashboardPeriodMode)
final dashboardPeriodModeProvider = DashboardPeriodModeProvider._();

final class DashboardPeriodModeProvider
    extends $NotifierProvider<DashboardPeriodMode, FinancialPeriodMode> {
  DashboardPeriodModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dashboardPeriodModeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dashboardPeriodModeHash();

  @$internal
  @override
  DashboardPeriodMode create() => DashboardPeriodMode();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FinancialPeriodMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FinancialPeriodMode>(value),
    );
  }
}

String _$dashboardPeriodModeHash() =>
    r'f442b722fc554367dca7b77de64c6651097c0f20';

abstract class _$DashboardPeriodMode extends $Notifier<FinancialPeriodMode> {
  FinancialPeriodMode build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<FinancialPeriodMode, FinancialPeriodMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<FinancialPeriodMode, FinancialPeriodMode>,
              FinancialPeriodMode,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(OpeningBalanceCents)
final openingBalanceCentsProvider = OpeningBalanceCentsProvider._();

final class OpeningBalanceCentsProvider
    extends $AsyncNotifierProvider<OpeningBalanceCents, int> {
  OpeningBalanceCentsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openingBalanceCentsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openingBalanceCentsHash();

  @$internal
  @override
  OpeningBalanceCents create() => OpeningBalanceCents();
}

String _$openingBalanceCentsHash() =>
    r'41c538484e19e9ac98aa4924b1b79a97af1a2e35';

abstract class _$OpeningBalanceCents extends $AsyncNotifier<int> {
  FutureOr<int> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<int>, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<int>, int>,
              AsyncValue<int>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(financialOverviewSummary)
final financialOverviewSummaryProvider = FinancialOverviewSummaryFamily._();

final class FinancialOverviewSummaryProvider
    extends
        $FunctionalProvider<
          AsyncValue<FinancialOverviewSummary>,
          FinancialOverviewSummary,
          FutureOr<FinancialOverviewSummary>
        >
    with
        $FutureModifier<FinancialOverviewSummary>,
        $FutureProvider<FinancialOverviewSummary> {
  FinancialOverviewSummaryProvider._({
    required FinancialOverviewSummaryFamily super.from,
    required (String, FinancialPeriodMode) super.argument,
  }) : super(
         retry: null,
         name: r'financialOverviewSummaryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$financialOverviewSummaryHash();

  @override
  String toString() {
    return r'financialOverviewSummaryProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<FinancialOverviewSummary> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<FinancialOverviewSummary> create(Ref ref) {
    final argument = this.argument as (String, FinancialPeriodMode);
    return financialOverviewSummary(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is FinancialOverviewSummaryProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$financialOverviewSummaryHash() =>
    r'b5814c3a7fe7e1b3b989509c6f970fceea43ced7';

final class FinancialOverviewSummaryFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<FinancialOverviewSummary>,
          (String, FinancialPeriodMode)
        > {
  FinancialOverviewSummaryFamily._()
    : super(
        retry: null,
        name: r'financialOverviewSummaryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  FinancialOverviewSummaryProvider call(
    String monthKey,
    FinancialPeriodMode periodMode,
  ) => FinancialOverviewSummaryProvider._(
    argument: (monthKey, periodMode),
    from: this,
  );

  @override
  String toString() => r'financialOverviewSummaryProvider';
}
