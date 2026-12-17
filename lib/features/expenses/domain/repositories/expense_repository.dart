import 'package:exp_money/features/expenses/domain/entities/expense.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';

/// Contract for offline-first local expense persistence and receipt attachments.
abstract interface class ExpenseRepository {
  Future<List<Expense>> getExpensesByMonth(
    String monthKey, {
    ExpenseCategory? category,
    String? userId,
  });

  Future<List<Expense>> getExpensesByYear(String year, {String? userId});

  Future<List<Expense>> getAllExpenses({String? userId});

  Future<Map<ExpenseCategory, int>> getCategoryTotalsForMonth(
    String monthKey, {
    String? userId,
  });

  Future<Expense> createExpense(Expense expense);

  Future<Expense> updateExpense(Expense expense);

  Future<void> deleteExpense(int id);

  Future<String?> pickAndSaveReceiptImage();

  Future<void> deleteReceiptImage(String? path);
}
