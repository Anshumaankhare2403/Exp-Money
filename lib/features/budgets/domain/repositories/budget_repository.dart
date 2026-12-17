import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/features/budgets/domain/entities/budget_cap.dart';
import 'package:exp_money/features/budgets/domain/entities/overall_monthly_budget_cap.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';

/// Contract for offline-first monthly budget cap persistence.
abstract interface class BudgetRepository {
  Future<Map<ExpenseCategory, BudgetCap>> getCapsForMonth(
    String monthKey, {
    String? userId,
  });

  Future<OverallMonthlyBudgetCap?> getOverallMonthlyCap(
    String monthKey, {
    String? userId,
  });

  Future<BudgetCap> upsertCap(BudgetCap cap);

  Future<OverallMonthlyBudgetCap> upsertOverallMonthlyCap({
    required String monthKey,
    required int capCents,
    int warningThresholdBps = AppConfig.defaultWarningThresholdBps,
    String? userId,
  });

  /// Copies caps from [sourceMonthKey] into [targetMonthKey] when unset.
  Future<void> copyCapsIfMissing({
    required String sourceMonthKey,
    required String targetMonthKey,
    String? userId,
  });
}
