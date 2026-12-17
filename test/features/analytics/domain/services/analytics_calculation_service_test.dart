import 'package:exp_money/features/analytics/domain/entities/financial_analytics_summary.dart';
import 'package:exp_money/features/analytics/domain/services/analytics_calculation_service.dart';
import 'package:exp_money/features/budgets/domain/entities/budget_cap.dart';
import 'package:exp_money/features/expenses/domain/entities/expense.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:exp_money/features/income/domain/entities/income.dart';
import 'package:exp_money/features/income/domain/entities/income_category.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = AnalyticsCalculationService();

  final incomes = <Income>[
    const Income(
      id: 1,
      monthKey: '2025-12',
      category: IncomeCategory.salary,
      sourceName: 'Employer',
      title: 'Dec 2025 Salary',
      amountCents: 400000,
      incomeDate: '2025-12-01',
      createdAtMs: 1000,
      updatedAtMs: 1000,
    ),
    const Income(
      id: 2,
      monthKey: '2026-01',
      category: IncomeCategory.salary,
      sourceName: 'Employer',
      title: 'Jan Salary',
      amountCents: 500000,
      incomeDate: '2026-01-01',
      createdAtMs: 2000,
      updatedAtMs: 2000,
    ),
    const Income(
      id: 3,
      monthKey: '2026-03',
      category: IncomeCategory.freelance,
      sourceName: 'Upwork',
      title: 'Client Audit',
      amountCents: 100000,
      incomeDate: '2026-03-10',
      createdAtMs: 3000,
      updatedAtMs: 3000,
    ),
  ];

  final expenses = <Expense>[
    const Expense(
      id: 1,
      monthKey: '2025-12',
      category: ExpenseCategory.fixed,
      title: 'Dec Rent',
      amountCents: 150000,
      expenseDate: '2025-12-05',
      createdAtMs: 1000,
      updatedAtMs: 1000,
    ),
    const Expense(
      id: 2,
      monthKey: '2026-03',
      category: ExpenseCategory.food,
      title: 'Groceries',
      amountCents: 30000,
      expenseDate: '2026-03-11',
      createdAtMs: 2000,
      updatedAtMs: 2000,
    ),
    const Expense(
      id: 3,
      monthKey: '2026-03',
      category: ExpenseCategory.travel,
      title: 'Train Ticket',
      amountCents: 20000,
      expenseDate: '2026-03-12',
      createdAtMs: 3000,
      updatedAtMs: 3000,
    ),
  ];

  final marchCaps = <ExpenseCategory, BudgetCap>{
    ExpenseCategory.food: const BudgetCap(
      id: 1,
      monthKey: '2026-03',
      category: ExpenseCategory.food,
      capCents: 40000,
      createdAtMs: 1000,
      updatedAtMs: 1000,
    ),
    ExpenseCategory.travel: const BudgetCap(
      id: 2,
      monthKey: '2026-03',
      category: ExpenseCategory.travel,
      capCents: 15000,
      createdAtMs: 1000,
      updatedAtMs: 1000,
    ),
  };

  test(
    'computes monthly overview, net account balance, shares, and planned vs actual',
    () {
      final summary = service.compute(
        selectedMonthKey: '2026-03',
        periodMode: FinancialPeriodMode.monthly,
        allExpenses: expenses,
        allIncomes: incomes,
        selectedMonthCaps: marchCaps,
      );

      // All time: (400000 + 500000 + 100000) - (150000 + 30000 + 20000) = 800000
      expect(summary.allTimeIncomeCents, 1000000);
      expect(summary.allTimeExpenseCents, 200000);
      expect(summary.accountBalanceCents, 800000);

      // March 2026: income 100000, expense 50000 -> savings 50000 (50.00% = 5000 bps)
      expect(summary.periodIncomeCents, 100000);
      expect(summary.periodExpenseCents, 50000);
      expect(summary.periodSavingsCents, 50000);
      expect(summary.savingsRateBps, 5000);

      expect(summary.cashflowSeries.length, 12);
      expect(summary.cashflowSeries[0].incomeCents, 500000); // Jan
      expect(summary.cashflowSeries[2].expenseCents, 50000); // Mar

      expect(summary.expenseShares.first.category, ExpenseCategory.food);
      expect(summary.expenseShares.first.shareBps, 6000);
      expect(summary.incomeShares.single.category, IncomeCategory.freelance);

      final travelPlan = summary.plannedVsActual.firstWhere(
        (e) => e.category == ExpenseCategory.travel,
      );
      expect(travelPlan.plannedCents, 15000);
      expect(travelPlan.actualCents, 20000);
      expect(travelPlan.varianceCents, -5000);
    },
  );

  test('computes yearly summary and zero-income savings rate safely', () {
    final yearly = service.compute(
      selectedMonthKey: '2026-03',
      periodMode: FinancialPeriodMode.yearly,
      allExpenses: expenses,
      allIncomes: incomes,
      selectedMonthCaps: marchCaps,
    );

    expect(yearly.periodIncomeCents, 600000);
    expect(yearly.periodExpenseCents, 50000);
    expect(yearly.periodSavingsCents, 550000);

    final noIncome = service.compute(
      selectedMonthKey: '2027-01',
      periodMode: FinancialPeriodMode.monthly,
      allExpenses: expenses,
      allIncomes: const <Income>[],
      selectedMonthCaps: const <ExpenseCategory, BudgetCap>{},
    );
    expect(noIncome.savingsRateBps, 0);
  });

  test(
    'adds openingBalanceCents to total accountBalanceCents without altering period cashflow',
    () {
      final summary = service.compute(
        selectedMonthKey: '2026-03',
        periodMode: FinancialPeriodMode.monthly,
        allExpenses: expenses,
        allIncomes: const <Income>[],
        selectedMonthCaps: marchCaps,
        openingBalanceCents: 350000,
      );

      expect(summary.openingBalanceCents, 350000);
      expect(summary.allTimeExpenseCents, 200000);
      expect(summary.accountBalanceCents, 150000);
      expect(summary.periodIncomeCents, 0);
      expect(summary.periodExpenseCents, 50000);
      expect(summary.periodSavingsCents, -50000);
    },
  );

  test(
    'adds openingBalanceCents to total accountBalanceCents without altering period cashflow',
    () {
      final summary = service.compute(
        selectedMonthKey: '2026-03',
        periodMode: FinancialPeriodMode.monthly,
        allExpenses: expenses,
        allIncomes: const <Income>[],
        selectedMonthCaps: marchCaps,
        openingBalanceCents: 350000,
      );

      expect(summary.openingBalanceCents, 350000);
      expect(summary.allTimeExpenseCents, 200000);
      expect(summary.accountBalanceCents, 150000);
      expect(summary.periodIncomeCents, 0);
      expect(summary.periodExpenseCents, 50000);
      expect(summary.periodSavingsCents, -50000);
    },
  );
}
