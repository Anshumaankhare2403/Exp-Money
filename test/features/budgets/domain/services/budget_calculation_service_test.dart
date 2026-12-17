import 'package:exp_money/features/budgets/domain/entities/budget_alert_level.dart';
import 'package:exp_money/features/budgets/domain/entities/budget_cap.dart';
import 'package:exp_money/features/budgets/domain/services/budget_calculation_service.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = BudgetCalculationService();

  BudgetCap makeCap(ExpenseCategory category, int capCents) {
    return BudgetCap(
      monthKey: '2026-12',
      category: category,
      capCents: capCents,
      createdAtMs: 1000,
      updatedAtMs: 1000,
    );
  }

  test(
    'computes totals, remaining balance, and exact threshold boundary states',
    () {
      final summary = service.calculate(
        monthKey: '2026-12',
        spentByCategoryCents: const <ExpenseCategory, int>{
          ExpenseCategory.fixed: 7999, // 79.99% of 10000 -> normal
          ExpenseCategory.fun: 8000, // 80.00% of 10000 -> warning
          ExpenseCategory.unexpected: 12000, // 120.00% of 10000 -> exceeded
        },
        capsByCategory: <ExpenseCategory, BudgetCap>{
          ExpenseCategory.fixed: makeCap(ExpenseCategory.fixed, 10000),
          ExpenseCategory.fun: makeCap(ExpenseCategory.fun, 10000),
          ExpenseCategory.unexpected: makeCap(
            ExpenseCategory.unexpected,
            10000,
          ),
        },
      );

      expect(summary.totalBudgetCapCents, 30000);
      expect(summary.totalExpenditureCents, 27999);
      expect(summary.remainingBalanceCents, 2001);
      expect(summary.hasAnyAlert, isTrue);

      expect(
        summary.categorySummaries[ExpenseCategory.fixed]!.alertLevel,
        BudgetAlertLevel.normal,
      );
      expect(
        summary.categorySummaries[ExpenseCategory.fun]!.alertLevel,
        BudgetAlertLevel.warning,
      );
      expect(
        summary.categorySummaries[ExpenseCategory.unexpected]!.alertLevel,
        BudgetAlertLevel.exceeded,
      );
      expect(
        summary.categorySummaries[ExpenseCategory.unexpected]!.remainingCents,
        -2000,
      );
    },
  );

  test('marks exact 100% spend as reached and 0 cap as unset', () {
    final summary = service.calculate(
      monthKey: '2026-12',
      spentByCategoryCents: const <ExpenseCategory, int>{
        ExpenseCategory.fixed: 5000,
        ExpenseCategory.fun: 2500,
      },
      capsByCategory: <ExpenseCategory, BudgetCap>{
        ExpenseCategory.fixed: makeCap(ExpenseCategory.fixed, 5000),
      },
    );

    expect(
      summary.categorySummaries[ExpenseCategory.fixed]!.alertLevel,
      BudgetAlertLevel.reached,
    );
    expect(
      summary.categorySummaries[ExpenseCategory.fun]!.alertLevel,
      BudgetAlertLevel.unset,
    );
    expect(summary.remainingBalanceCents, -2500);
  });

  test(
    'evaluates explicit overall monthly cap alerts independently of category caps',
    () {
      final summary = service.calculate(
        monthKey: '2026-12',
        spentByCategoryCents: const <ExpenseCategory, int>{
          ExpenseCategory.food: 7000,
          ExpenseCategory.travel: 2000,
        },
        capsByCategory: <ExpenseCategory, BudgetCap>{
          ExpenseCategory.food: makeCap(ExpenseCategory.food, 8000),
          ExpenseCategory.travel: makeCap(ExpenseCategory.travel, 5000),
        },
        overallCapCents: 10000,
      );

      expect(summary.plannedCategoryTotalCents, 13000);
      expect(summary.overallMonthlyCapCents, 10000);
      expect(summary.totalBudgetCapCents, 10000);
      expect(summary.totalExpenditureCents, 9000);
      expect(summary.remainingBalanceCents, 1000);
      expect(summary.overallUtilizationBps, 9000);
      expect(summary.overallAlertLevel, BudgetAlertLevel.warning);
      expect(summary.hasOverallAlert, isTrue);
      expect(summary.hasAnyAlert, isTrue);
    },
  );
}
