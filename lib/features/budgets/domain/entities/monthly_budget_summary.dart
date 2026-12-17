import 'package:exp_money/core/config/app_config.dart';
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

/// Real-time client-side summary across all categories and overall budget for a month.
class MonthlyBudgetSummary {
  const MonthlyBudgetSummary({
    required this.monthKey,
    required this.categorySummaries,
    required this.totalBudgetCapCents,
    required this.totalExpenditureCents,
    required this.remainingBalanceCents,
    this.overallMonthlyCapCents = 0,
    this.overallWarningThresholdBps = AppConfig.defaultWarningThresholdBps,
    this.plannedCategoryTotalCents = 0,
    this.overallAlertLevel = BudgetAlertLevel.unset,
    this.overallUtilizationBps = 0,
  });

  final String monthKey;
  final Map<ExpenseCategory, CategoryBudgetSummary> categorySummaries;
  final int totalBudgetCapCents;
  final int totalExpenditureCents;

  /// Derived as [totalBudgetCapCents] - [totalExpenditureCents].
  final int remainingBalanceCents;
  final int overallMonthlyCapCents;
  final int overallWarningThresholdBps;
  final int plannedCategoryTotalCents;
  final BudgetAlertLevel overallAlertLevel;
  final int overallUtilizationBps;

  bool get hasOverallAlert =>
      overallAlertLevel == BudgetAlertLevel.warning ||
      overallAlertLevel == BudgetAlertLevel.reached ||
      overallAlertLevel == BudgetAlertLevel.exceeded;

  bool get hasAnyAlert =>
      hasOverallAlert ||
      categorySummaries.values.any(
        (summary) =>
            summary.alertLevel == BudgetAlertLevel.warning ||
            summary.alertLevel == BudgetAlertLevel.reached ||
            summary.alertLevel == BudgetAlertLevel.exceeded,
      );
}
