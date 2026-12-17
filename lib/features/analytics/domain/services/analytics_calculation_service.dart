import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/features/analytics/domain/entities/financial_analytics_summary.dart';
import 'package:exp_money/features/budgets/domain/entities/budget_cap.dart';
import 'package:exp_money/features/expenses/domain/entities/expense.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:exp_money/features/income/domain/entities/income.dart';
import 'package:exp_money/features/income/domain/entities/income_category.dart';

/// Pure integer minor-unit analytics engine for overview, cashflow, and reports.
class AnalyticsCalculationService {
  const AnalyticsCalculationService();

  static const List<String> _monthShortLabels = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  FinancialOverviewSummary compute({
    required String selectedMonthKey,
    required FinancialPeriodMode periodMode,
    required List<Expense> allExpenses,
    required List<Income> allIncomes,
    required Map<ExpenseCategory, BudgetCap> selectedMonthCaps,
    int openingBalanceCents = 0,
  }) {
    final year = selectedMonthKey.substring(0, 4);

    var allTimeIncomeCents = 0;
    var allTimeExpenseCents = 0;
    var periodIncomeCents = 0;
    var periodExpenseCents = 0;

    final incomeByMonthInYear = <String, int>{};
    final expenseByMonthInYear = <String, int>{};
    final expenseByCategoryInPeriod = <ExpenseCategory, int>{};
    final incomeByCategoryInPeriod = <IncomeCategory, int>{};
    final expenseByCategorySelectedMonth = <ExpenseCategory, int>{};

    for (final income in allIncomes) {
      allTimeIncomeCents += income.amountCents;
      if (income.monthKey.startsWith('$year-')) {
        incomeByMonthInYear[income.monthKey] =
            (incomeByMonthInYear[income.monthKey] ?? 0) + income.amountCents;
      }
      final inPeriod = periodMode == FinancialPeriodMode.monthly
          ? income.monthKey == selectedMonthKey
          : income.monthKey.startsWith('$year-');
      if (inPeriod) {
        periodIncomeCents += income.amountCents;
        incomeByCategoryInPeriod[income.category] =
            (incomeByCategoryInPeriod[income.category] ?? 0) +
            income.amountCents;
      }
    }

    for (final expense in allExpenses) {
      allTimeExpenseCents += expense.amountCents;
      if (expense.monthKey == selectedMonthKey) {
        expenseByCategorySelectedMonth[expense.category] =
            (expenseByCategorySelectedMonth[expense.category] ?? 0) +
            expense.amountCents;
      }
      if (expense.monthKey.startsWith('$year-')) {
        expenseByMonthInYear[expense.monthKey] =
            (expenseByMonthInYear[expense.monthKey] ?? 0) + expense.amountCents;
      }
      final inPeriod = periodMode == FinancialPeriodMode.monthly
          ? expense.monthKey == selectedMonthKey
          : expense.monthKey.startsWith('$year-');
      if (inPeriod) {
        periodExpenseCents += expense.amountCents;
        expenseByCategoryInPeriod[expense.category] =
            (expenseByCategoryInPeriod[expense.category] ?? 0) +
            expense.amountCents;
      }
    }

    final cashflowSeries = List<MonthlyCashflowPoint>.generate(12, (index) {
      final monthNum = (index + 1).toString().padLeft(2, '0');
      final key = '$year-$monthNum';
      return MonthlyCashflowPoint(
        monthKey: key,
        shortLabel: _monthShortLabels[index],
        incomeCents: incomeByMonthInYear[key] ?? 0,
        expenseCents: expenseByMonthInYear[key] ?? 0,
      );
    }, growable: false);

    final expenseShares =
        expenseByCategoryInPeriod.entries
            .where((entry) => entry.value > 0)
            .map(
              (entry) => ExpenseCategoryShare(
                category: entry.key,
                spentCents: entry.value,
                shareBps: periodExpenseCents > 0
                    ? (entry.value * AppConfig.basisPointsTotal) ~/
                          periodExpenseCents
                    : 0,
              ),
            )
            .toList()
          ..sort((a, b) => b.spentCents.compareTo(a.spentCents));

    final incomeShares =
        incomeByCategoryInPeriod.entries
            .where((entry) => entry.value > 0)
            .map(
              (entry) => IncomeCategoryShare(
                category: entry.key,
                amountCents: entry.value,
                shareBps: periodIncomeCents > 0
                    ? (entry.value * AppConfig.basisPointsTotal) ~/
                          periodIncomeCents
                    : 0,
              ),
            )
            .toList()
          ..sort((a, b) => b.amountCents.compareTo(a.amountCents));

    final plannedVsActual = <PlannedVsActualEntry>[];
    for (final category in ExpenseCategory.values) {
      final planned = selectedMonthCaps[category]?.capCents ?? 0;
      final actual = expenseByCategorySelectedMonth[category] ?? 0;
      if (planned == 0 && actual == 0) {
        continue;
      }
      plannedVsActual.add(
        PlannedVsActualEntry(
          category: category,
          plannedCents: planned,
          actualCents: actual,
          utilizationBps: planned > 0
              ? (actual * AppConfig.basisPointsTotal) ~/ planned
              : 0,
        ),
      );
    }

    final periodSavingsCents = periodIncomeCents - periodExpenseCents;
    final savingsRateBps = periodIncomeCents > 0
        ? (periodSavingsCents * AppConfig.basisPointsTotal) ~/ periodIncomeCents
        : 0;

    return FinancialOverviewSummary(
      monthKey: selectedMonthKey,
      year: year,
      periodMode: periodMode,
      openingBalanceCents: openingBalanceCents,
      accountBalanceCents:
          openingBalanceCents + allTimeIncomeCents - allTimeExpenseCents,
      allTimeIncomeCents: allTimeIncomeCents,
      allTimeExpenseCents: allTimeExpenseCents,
      periodIncomeCents: periodIncomeCents,
      periodExpenseCents: periodExpenseCents,
      periodSavingsCents: periodSavingsCents,
      savingsRateBps: savingsRateBps,
      cashflowSeries: cashflowSeries,
      expenseShares: List<ExpenseCategoryShare>.unmodifiable(expenseShares),
      incomeShares: List<IncomeCategoryShare>.unmodifiable(incomeShares),
      plannedVsActual: List<PlannedVsActualEntry>.unmodifiable(plannedVsActual),
    );
  }
}
