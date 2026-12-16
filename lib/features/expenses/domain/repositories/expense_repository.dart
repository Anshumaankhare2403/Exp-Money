import 'package:exp_money/features/expenses/domain/entities/expense.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';

/// Contract for offline local expense persistence.
abstract interface class ExpenseRepository {
  Future<List<Expense>> getExpensesByMonth(
    String monthKey, {
    ExpenseCategory? category,
  });

  Future<Map<ExpenseCategory, int>> getCategoryTotalsForMonth(String monthKey);

  Future<Expense> createExpense(Expense expense);

  Future<Expense> updateExpense(Expense expense);

  Future<void> deleteExpense(int id);
}
