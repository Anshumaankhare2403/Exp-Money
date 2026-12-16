import 'package:exp_money/app.dart';
import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/features/budgets/domain/entities/budget_cap.dart';
import 'package:exp_money/features/budgets/domain/repositories/budget_repository.dart';
import 'package:exp_money/features/budgets/presentation/providers/budget_providers.dart';
import 'package:exp_money/features/expenses/domain/entities/expense.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:exp_money/features/expenses/domain/repositories/expense_repository.dart';
import 'package:exp_money/features/expenses/presentation/providers/expense_providers.dart';
import 'package:exp_money/features/expenses/presentation/screens/dashboard_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockExpenseRepository extends Mock implements ExpenseRepository {}

class _MockBudgetRepository extends Mock implements BudgetRepository {}

void main() {
  late _MockExpenseRepository expenseRepository;
  late _MockBudgetRepository budgetRepository;

  setUp(() {
    expenseRepository = _MockExpenseRepository();
    budgetRepository = _MockBudgetRepository();

    when(
      () => expenseRepository.getExpensesByMonth('2026-12'),
    ).thenAnswer(
      (_) async => const <Expense>[
        Expense(
          id: 1,
          monthKey: '2026-12',
          category: ExpenseCategory.fixed,
          title: 'Rent',
          amountCents: 900000,
          expenseDate: '2026-12-01',
          createdAtMs: 1000,
          updatedAtMs: 1000,
        ),
      ],
    );

    when(
      () => budgetRepository.getCapsForMonth('2026-12'),
    ).thenAnswer(
      (_) async => const <ExpenseCategory, BudgetCap>{
        ExpenseCategory.fixed: BudgetCap(
          id: 1,
          monthKey: '2026-12',
          category: ExpenseCategory.fixed,
          capCents: 1000000,
          createdAtMs: 1000,
          updatedAtMs: 1000,
        ),
      },
    );
  });

  testWidgets('renders ExpMoney dashboard, alert banner, and navigation tabs', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          expenseRepositoryProvider.overrideWithValue(expenseRepository),
          budgetRepositoryProvider.overrideWithValue(budgetRepository),
        ],
        child: const ExpMoneyApp(),
      ),
    );

    // Select deterministic test month so fixture expectations remain stable over time.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ExpMoneyApp)),
    );
    container.read(selectedMonthKeyProvider.notifier).selectMonth('2026-12');

    await tester.pumpAndSettle();

    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('Monthly Expenditure'), findsOneWidget);
    expect(find.text('Near cap'), findsOneWidget);
    expect(find.text('Budgets'), findsOneWidget);
    expect(find.text('Backup'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Rent'),
      200,
      scrollable: find.descendant(
        of: find.byType(DashboardScreen),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Rent'), findsOneWidget);
  });
}
