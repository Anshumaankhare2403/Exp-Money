import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/features/analytics/domain/entities/financial_analytics_summary.dart';
import 'package:exp_money/features/analytics/domain/services/analytics_calculation_service.dart';
import 'package:exp_money/features/auth/presentation/providers/auth_providers.dart';
import 'package:exp_money/features/budgets/presentation/providers/budget_providers.dart';
import 'package:exp_money/features/expenses/presentation/providers/expense_providers.dart';
import 'package:exp_money/features/income/presentation/providers/income_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'analytics_providers.g.dart';

@Riverpod(keepAlive: true)
AnalyticsCalculationService analyticsCalculationService(Ref ref) {
  return const AnalyticsCalculationService();
}

@Riverpod(keepAlive: true)
class DashboardPeriodMode extends _$DashboardPeriodMode {
  @override
  FinancialPeriodMode build() => FinancialPeriodMode.monthly;

  void setMode(FinancialPeriodMode mode) => state = mode;
}

@Riverpod(keepAlive: true)
class OpeningBalanceCents extends _$OpeningBalanceCents {
  @override
  Future<int> build() {
    final userId = ref.watch(currentUserIdProvider);
    return ref
        .watch(balancePreferencesProvider)
        .loadOpeningBalanceCents(userId: userId);
  }

  Future<void> setOpeningBalance(int amountCents) async {
    final userId = ref.read(currentUserIdProvider);
    await ref
        .read(balancePreferencesProvider)
        .saveOpeningBalanceCents(amountCents, userId: userId);
    if (!ref.mounted) {
      return;
    }
    state = AsyncData<int>(amountCents);
  }
}

@riverpod
Future<FinancialOverviewSummary> financialOverviewSummary(
  Ref ref,
  String monthKey,
  FinancialPeriodMode periodMode,
) async {
  final expenses = await ref.watch(allExpensesProvider.future);
  final incomes = await ref.watch(allIncomesProvider.future);
  final monthCaps = await ref.watch(monthlyBudgetCapsProvider(monthKey).future);
  final openingBalanceCents = await ref.watch(
    openingBalanceCentsProvider.future,
  );
  final calculator = ref.watch(analyticsCalculationServiceProvider);

  return calculator.compute(
    selectedMonthKey: monthKey,
    periodMode: periodMode,
    allExpenses: expenses,
    allIncomes: incomes,
    selectedMonthCaps: monthCaps,
    openingBalanceCents: openingBalanceCents,
  );
}
