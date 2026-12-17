import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:exp_money/features/income/domain/entities/income_category.dart';

enum FinancialPeriodMode {
  monthly('Monthly'),
  yearly('Yearly');

  const FinancialPeriodMode(this.label);

  final String label;
}

class MonthlyCashflowPoint {
  const MonthlyCashflowPoint({
    required this.monthKey,
    required this.shortLabel,
    required this.incomeCents,
    required this.expenseCents,
  });

  final String monthKey;
  final String shortLabel;
  final int incomeCents;
  final int expenseCents;

  int get savingsCents => incomeCents - expenseCents;
}

class ExpenseCategoryShare {
  const ExpenseCategoryShare({
    required this.category,
    required this.spentCents,
    required this.shareBps,
  });

  final ExpenseCategory category;
  final int spentCents;
  final int shareBps;
}

class IncomeCategoryShare {
  const IncomeCategoryShare({
    required this.category,
    required this.amountCents,
    required this.shareBps,
  });

  final IncomeCategory category;
  final int amountCents;
  final int shareBps;
}

class PlannedVsActualEntry {
  const PlannedVsActualEntry({
    required this.category,
    required this.plannedCents,
    required this.actualCents,
    required this.utilizationBps,
  });

  final ExpenseCategory category;
  final int plannedCents;
  final int actualCents;
  final int utilizationBps;

  int get varianceCents => plannedCents - actualCents;
}

class FinancialOverviewSummary {
  const FinancialOverviewSummary({
    required this.monthKey,
    required this.year,
    required this.periodMode,
    required this.accountBalanceCents,
    required this.allTimeIncomeCents,
    required this.allTimeExpenseCents,
    required this.periodIncomeCents,
    required this.periodExpenseCents,
    required this.periodSavingsCents,
    required this.savingsRateBps,
    required this.cashflowSeries,
    required this.expenseShares,
    required this.incomeShares,
    required this.plannedVsActual,
    this.openingBalanceCents = 0,
  });

  final String monthKey;
  final String year;
  final FinancialPeriodMode periodMode;
  final int openingBalanceCents;
  final int accountBalanceCents;
  final int allTimeIncomeCents;
  final int allTimeExpenseCents;
  final int periodIncomeCents;
  final int periodExpenseCents;
  final int periodSavingsCents;

  /// Basis points (10000 = 100.00%). 0 when periodIncomeCents <= 0.
  final int savingsRateBps;
  final List<MonthlyCashflowPoint> cashflowSeries;
  final List<ExpenseCategoryShare> expenseShares;
  final List<IncomeCategoryShare> incomeShares;
  final List<PlannedVsActualEntry> plannedVsActual;
}
