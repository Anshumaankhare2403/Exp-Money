import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/features/budgets/data/datasources/budget_local_data_source.dart';
import 'package:exp_money/features/budgets/data/repositories/budget_repository_impl.dart';
import 'package:exp_money/features/budgets/domain/entities/budget_cap.dart';
import 'package:exp_money/features/expenses/data/datasources/expense_local_data_source.dart';
import 'package:exp_money/features/expenses/data/repositories/expense_repository_impl.dart';
import 'package:exp_money/features/expenses/domain/entities/expense.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_database_factory.dart';

void main() {
  late AppDatabase appDatabase;
  late ExpenseRepositoryImpl expenseRepository;
  late BudgetRepositoryImpl budgetRepository;

  setUp(() {
    appDatabase = createInMemoryTestDatabase(nowMillisProvider: () => 2000);
    expenseRepository = ExpenseRepositoryImpl(
      ExpenseLocalDataSourceImpl(appDatabase),
    );
    budgetRepository = BudgetRepositoryImpl(
      BudgetLocalDataSourceImpl(appDatabase),
    );
  });

  tearDown(() async {
    await appDatabase.checkpointAndClose();
  });

  test(
    'creates, updates, aggregates, and deletes expenses in SQLite',
    () async {
      final created = await expenseRepository.createExpense(
        const Expense(
          monthKey: '2026-12',
          category: ExpenseCategory.fixed,
          title: 'Internet Bill',
          amountCents: 149900,
          expenseDate: '2026-12-05',
          createdAtMs: 2000,
          updatedAtMs: 2000,
        ),
      );

      expect(created.id, isNotNull);

      await expenseRepository.createExpense(
        const Expense(
          monthKey: '2026-12',
          category: ExpenseCategory.fun,
          title: 'Cinema',
          amountCents: 50000,
          expenseDate: '2026-12-06',
          createdAtMs: 2001,
          updatedAtMs: 2001,
        ),
      );

      final list = await expenseRepository.getExpensesByMonth('2026-12');
      expect(list.length, 2);
      expect(list.first.title, 'Cinema'); // Descending by expense_date

      final updated = await expenseRepository.updateExpense(
        created.copyWith(amountCents: 159900, updatedAtMs: 3000),
      );
      expect(updated.amountCents, 159900);

      final totals = await expenseRepository.getCategoryTotalsForMonth(
        '2026-12',
      );
      expect(totals[ExpenseCategory.fixed], 159900);
      expect(totals[ExpenseCategory.fun], 50000);
      expect(totals[ExpenseCategory.unexpected], 0);

      await expenseRepository.deleteExpense(created.id!);
      final afterDelete = await expenseRepository.getExpensesByMonth('2026-12');
      expect(afterDelete.length, 1);
    },
  );

  test('upserts budget caps and copies missing caps to new month', () async {
    await budgetRepository.upsertCap(
      const BudgetCap(
        monthKey: '2026-11',
        category: ExpenseCategory.fixed,
        capCents: 500000,
        createdAtMs: 1000,
        updatedAtMs: 1000,
      ),
    );

    // Update existing cap via ON CONFLICT
    await budgetRepository.upsertCap(
      const BudgetCap(
        monthKey: '2026-11',
        category: ExpenseCategory.fixed,
        capCents: 550000,
        warningThresholdBps: 7500,
        createdAtMs: 1000,
        updatedAtMs: 2000,
      ),
    );

    await budgetRepository.upsertCap(
      const BudgetCap(
        monthKey: '2026-12',
        category: ExpenseCategory.fixed,
        capCents: 600000,
        createdAtMs: 2000,
        updatedAtMs: 2000,
      ),
    );

    await budgetRepository.upsertCap(
      const BudgetCap(
        monthKey: '2026-11',
        category: ExpenseCategory.fun,
        capCents: 200000,
        createdAtMs: 1000,
        updatedAtMs: 1000,
      ),
    );

    await budgetRepository.copyCapsIfMissing(
      sourceMonthKey: '2026-11',
      targetMonthKey: '2026-12',
    );

    final decCaps = await budgetRepository.getCapsForMonth('2026-12');
    // Existing December Fixed cap is preserved; missing Fun cap is copied.
    expect(decCaps[ExpenseCategory.fixed]!.capCents, 600000);
    expect(decCaps[ExpenseCategory.fun]!.capCents, 200000);
  });
}
