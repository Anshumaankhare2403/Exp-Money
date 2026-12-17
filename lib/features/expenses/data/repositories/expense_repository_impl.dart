import 'package:exp_money/features/expenses/data/datasources/expense_local_data_source.dart';
import 'package:exp_money/features/expenses/data/datasources/receipt_storage_service.dart';
import 'package:exp_money/features/expenses/data/models/expense_model.dart';
import 'package:exp_money/features/expenses/domain/entities/expense.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:exp_money/features/expenses/domain/repositories/expense_repository.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  ExpenseRepositoryImpl(
    this._localDataSource, {
    ReceiptStorageService? receiptStorageService,
  }) : _receiptStorage = receiptStorageService ?? ReceiptStorageService();

  final ExpenseLocalDataSource _localDataSource;
  final ReceiptStorageService _receiptStorage;

  @override
  Future<List<Expense>> getExpensesByMonth(
    String monthKey, {
    ExpenseCategory? category,
    String? userId,
  }) async {
    final models = await _localDataSource.fetchByMonth(
      monthKey,
      categoryId: category?.id,
      userId: userId,
    );
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<List<Expense>> getExpensesByYear(String year, {String? userId}) async {
    final models = await _localDataSource.fetchByYear(year, userId: userId);
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<List<Expense>> getAllExpenses({String? userId}) async {
    final models = await _localDataSource.fetchAll(userId: userId);
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<Map<ExpenseCategory, int>> getCategoryTotalsForMonth(
    String monthKey, {
    String? userId,
  }) async {
    final rawTotals = await _localDataSource.sumByCategoryForMonth(
      monthKey,
      userId: userId,
    );
    return <ExpenseCategory, int>{
      for (final category in ExpenseCategory.values)
        category: rawTotals[category.id] ?? 0,
    };
  }

  @override
  Future<Expense> createExpense(Expense expense) async {
    final created = await _localDataSource.insert(
      ExpenseModel.fromEntity(expense),
    );
    return created.toEntity();
  }

  @override
  Future<Expense> updateExpense(Expense expense) async {
    final updated = await _localDataSource.update(
      ExpenseModel.fromEntity(expense),
    );
    return updated.toEntity();
  }

  @override
  Future<void> deleteExpense(int id) => _localDataSource.deleteById(id);

  @override
  Future<String?> pickAndSaveReceiptImage() =>
      _receiptStorage.pickAndSaveReceipt();

  @override
  Future<void> deleteReceiptImage(String? path) =>
      _receiptStorage.deleteReceipt(path);
}
