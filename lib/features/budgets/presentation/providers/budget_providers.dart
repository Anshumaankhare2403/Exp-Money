import 'dart:async';

import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/core/utils/month_key_utils.dart';
import 'package:exp_money/features/auth/presentation/providers/auth_providers.dart';
import 'package:exp_money/features/budgets/data/datasources/budget_local_data_source.dart';
import 'package:exp_money/features/budgets/data/repositories/budget_repository_impl.dart';
import 'package:exp_money/features/budgets/domain/entities/budget_cap.dart';
import 'package:exp_money/features/budgets/domain/entities/monthly_budget_summary.dart';
import 'package:exp_money/features/budgets/domain/entities/overall_monthly_budget_cap.dart';
import 'package:exp_money/features/budgets/domain/repositories/budget_repository.dart';
import 'package:exp_money/features/budgets/domain/services/budget_calculation_service.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:exp_money/features/expenses/presentation/providers/expense_providers.dart';
import 'package:exp_money/features/sync/presentation/providers/sync_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'budget_providers.g.dart';

@Riverpod(keepAlive: true)
BudgetLocalDataSource budgetLocalDataSource(Ref ref) {
  return BudgetLocalDataSourceImpl(ref.watch(appDatabaseProvider));
}

@Riverpod(keepAlive: true)
BudgetRepository budgetRepository(Ref ref) {
  return BudgetRepositoryImpl(ref.watch(budgetLocalDataSourceProvider));
}

@Riverpod(keepAlive: true)
BudgetCalculationService budgetCalculationService(Ref ref) {
  return const BudgetCalculationService();
}

@riverpod
Future<Map<ExpenseCategory, BudgetCap>> monthlyBudgetCaps(
  Ref ref,
  String monthKey,
) {
  final userId = ref.watch(currentUserIdProvider);
  return ref
      .watch(budgetRepositoryProvider)
      .getCapsForMonth(monthKey, userId: userId);
}

@riverpod
Future<OverallMonthlyBudgetCap?> overallMonthlyCap(
  Ref ref,
  String monthKey,
) {
  final userId = ref.watch(currentUserIdProvider);
  return ref
      .watch(budgetRepositoryProvider)
      .getOverallMonthlyCap(monthKey, userId: userId);
}

@riverpod
Future<MonthlyBudgetSummary> monthlyBudgetSummary(
  Ref ref,
  String monthKey,
) async {
  final expenses = await ref.watch(monthlyExpensesProvider(monthKey).future);
  final caps = await ref.watch(monthlyBudgetCapsProvider(monthKey).future);
  final overallCap = await ref.watch(
    overallMonthlyCapProvider(monthKey).future,
  );
  final calculator = ref.watch(budgetCalculationServiceProvider);

  final spentByCategory = <ExpenseCategory, int>{
    for (final category in ExpenseCategory.values) category: 0,
  };
  for (final expense in expenses) {
    spentByCategory[expense.category] =
        (spentByCategory[expense.category] ?? 0) + expense.amountCents;
  }

  return calculator.calculate(
    monthKey: monthKey,
    spentByCategoryCents: spentByCategory,
    capsByCategory: caps,
    overallCapCents: overallCap?.capCents ?? 0,
    overallWarningThresholdBps:
        overallCap?.warningThresholdBps ?? AppConfig.defaultWarningThresholdBps,
  );
}

@Riverpod(keepAlive: true)
class BudgetCapActions extends _$BudgetCapActions {
  @override
  FutureOr<void> build() => null;

  Future<void> saveCap({
    required String monthKey,
    required ExpenseCategory category,
    required int capCents,
    int warningThresholdBps = AppConfig.defaultWarningThresholdBps,
  }) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final userId = ref.read(currentUserIdProvider);
    final cap = BudgetCap(
      monthKey: monthKey,
      category: category,
      capCents: capCents,
      warningThresholdBps: warningThresholdBps,
      createdAtMs: nowMs,
      updatedAtMs: nowMs,
      userId: userId,
    );
    await ref.read(budgetRepositoryProvider).upsertCap(cap);
    if (!ref.mounted) {
      return;
    }
    ref.invalidate(monthlyBudgetCapsProvider(monthKey));
    unawaited(ref.read(syncControllerProvider.notifier).syncSilently());
  }

  Future<void> saveOverallCap({
    required String monthKey,
    required int capCents,
    int warningThresholdBps = AppConfig.defaultWarningThresholdBps,
  }) async {
    final userId = ref.read(currentUserIdProvider);
    await ref
        .read(budgetRepositoryProvider)
        .upsertOverallMonthlyCap(
          monthKey: monthKey,
          capCents: capCents,
          warningThresholdBps: warningThresholdBps,
          userId: userId,
        );
    if (!ref.mounted) {
      return;
    }
    ref.invalidate(overallMonthlyCapProvider(monthKey));
    unawaited(ref.read(syncControllerProvider.notifier).syncSilently());
  }

  Future<void> copyFromPreviousMonth(String targetMonthKey) async {
    final previousMonth = MonthKeyUtils.shiftMonth(targetMonthKey, -1);
    final userId = ref.read(currentUserIdProvider);
    await ref
        .read(budgetRepositoryProvider)
        .copyCapsIfMissing(
          sourceMonthKey: previousMonth,
          targetMonthKey: targetMonthKey,
          userId: userId,
        );
    if (!ref.mounted) {
      return;
    }
    ref
      ..invalidate(monthlyBudgetCapsProvider(targetMonthKey))
      ..invalidate(overallMonthlyCapProvider(targetMonthKey));
    unawaited(ref.read(syncControllerProvider.notifier).syncSilently());
  }
}
