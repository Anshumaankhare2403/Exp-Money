import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/features/budgets/domain/entities/budget_alert_level.dart';
import 'package:exp_money/features/budgets/domain/entities/budget_cap.dart';
import 'package:exp_money/features/budgets/domain/entities/monthly_budget_summary.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';

/// Pure deterministic calculator for category totals, remaining balance, and alerts.
class BudgetCalculationService {
  const BudgetCalculationService();

  MonthlyBudgetSummary calculate({
    required String monthKey,
    required Map<ExpenseCategory, int> spentByCategoryCents,
    required Map<ExpenseCategory, BudgetCap> capsByCategory,
    int overallCapCents = 0,
    int overallWarningThresholdBps = AppConfig.defaultWarningThresholdBps,
  }) {
    final summaries = <ExpenseCategory, CategoryBudgetSummary>{};
    var plannedCategoryTotalCents = 0;
    var totalSpentCents = 0;

    for (final category in ExpenseCategory.values) {
      final spent = spentByCategoryCents[category] ?? 0;
      final cap = capsByCategory[category];
      final capCents = cap?.capCents ?? 0;
      final thresholdBps =
          cap?.warningThresholdBps ?? AppConfig.defaultWarningThresholdBps;

      plannedCategoryTotalCents += capCents;
      totalSpentCents += spent;

      final remainingCents = capCents > 0 ? capCents - spent : 0;
      final utilizationBps = capCents > 0
          ? (spent * AppConfig.basisPointsTotal) ~/ capCents
          : 0;

      final alertLevel = _resolveAlertLevel(
        spentCents: spent,
        capCents: capCents,
        warningThresholdBps: thresholdBps,
      );

      summaries[category] = CategoryBudgetSummary(
        category: category,
        spentCents: spent,
        capCents: capCents,
        remainingCents: remainingCents,
        warningThresholdBps: thresholdBps,
        utilizationBps: utilizationBps,
        alertLevel: alertLevel,
      );
    }

    final effectiveTotalCapCents = overallCapCents > 0
        ? overallCapCents
        : plannedCategoryTotalCents;
    final overallUtilizationBps = overallCapCents > 0
        ? (totalSpentCents * AppConfig.basisPointsTotal) ~/ overallCapCents
        : (plannedCategoryTotalCents > 0
              ? (totalSpentCents * AppConfig.basisPointsTotal) ~/
                    plannedCategoryTotalCents
              : 0);
    final overallAlertLevel = _resolveAlertLevel(
      spentCents: totalSpentCents,
      capCents: overallCapCents,
      warningThresholdBps: overallWarningThresholdBps,
    );

    return MonthlyBudgetSummary(
      monthKey: monthKey,
      categorySummaries:
          Map<ExpenseCategory, CategoryBudgetSummary>.unmodifiable(
            summaries,
          ),
      totalBudgetCapCents: effectiveTotalCapCents,
      totalExpenditureCents: totalSpentCents,
      remainingBalanceCents: effectiveTotalCapCents - totalSpentCents,
      overallMonthlyCapCents: overallCapCents,
      overallWarningThresholdBps: overallWarningThresholdBps,
      plannedCategoryTotalCents: plannedCategoryTotalCents,
      overallAlertLevel: overallAlertLevel,
      overallUtilizationBps: overallUtilizationBps,
    );
  }

  BudgetAlertLevel _resolveAlertLevel({
    required int spentCents,
    required int capCents,
    required int warningThresholdBps,
  }) {
    if (capCents <= 0) {
      return BudgetAlertLevel.unset;
    }
    if (spentCents > capCents) {
      return BudgetAlertLevel.exceeded;
    }
    if (spentCents == capCents) {
      return BudgetAlertLevel.reached;
    }
    // Cross-multiply integer basis points to avoid floating-point rounding drift.
    if (spentCents * AppConfig.basisPointsTotal >=
        capCents * warningThresholdBps) {
      return BudgetAlertLevel.warning;
    }
    return BudgetAlertLevel.normal;
  }
}
