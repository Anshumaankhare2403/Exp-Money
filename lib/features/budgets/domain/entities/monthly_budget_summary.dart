import 'package:exp_money/features/budgets/domain/entities/budget_alert_level.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';

/// Computed real-time category metrics for a single month.
class CategoryBudgetSummary {
  const CategoryBudgetSummary({
    required this.category,
    required this.spentCents,
    required this.capCents,
    required this.remainingCents,
    required this.warningThresholdBps,
    required this.utilizationBps,
    required this.alertLevel,
  });

  final ExpenseCategory category;
  final int spentCents;
  final int capCents;

  /// Negative when [spentCents] exceeds [capCents]; 0 when cap is unset.
  final int remainingCents;
  final int warningThresholdBps;

  /// Utilization in basis points (e.g., 8500 = 85.00%). 0 when cap is unset.
  final int utilizationBps;
  final BudgetAlertLevel alertLevel;
}

/// Real-time client-side summary across all categories for a month.
class MonthlyBudgetSummary {
  const MonthlyBudgetSummary({
    required this.monthKey,
    required this.categorySummaries,
    required this.totalBudgetCapCents,
    required this.totalExpenditureCents,
    required this.remainingBalanceCents,
  });

  final String monthKey;
  final Map<ExpenseCategory, CategoryBudgetSummary> categorySummaries;
  final int totalBudgetCapCents;
  final int totalExpenditureCents;

  /// Derived as [totalBudgetCapCents] - [totalExpenditureCents].
  final int remainingBalanceCents;

  bool get hasAnyAlert => categorySummaries.values.any(
    (summary) =>
        summary.alertLevel == BudgetAlertLevel.warning ||
        summary.alertLevel == BudgetAlertLevel.reached ||
        summary.alertLevel == BudgetAlertLevel.exceeded,
  );
}
