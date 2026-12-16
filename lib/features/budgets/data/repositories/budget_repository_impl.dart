import 'package:exp_money/features/budgets/data/datasources/budget_local_data_source.dart';
import 'package:exp_money/features/budgets/data/models/budget_cap_model.dart';
import 'package:exp_money/features/budgets/domain/entities/budget_cap.dart';
import 'package:exp_money/features/budgets/domain/repositories/budget_repository.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  const BudgetRepositoryImpl(this._localDataSource);

  final BudgetLocalDataSource _localDataSource;

  @override
  Future<Map<ExpenseCategory, BudgetCap>> getCapsForMonth(
    String monthKey,
  ) async {
    final models = await _localDataSource.fetchCapsForMonth(monthKey);
    return <ExpenseCategory, BudgetCap>{
      for (final model in models)
        ExpenseCategory.fromId(model.categoryId): model.toEntity(),
    };
  }

  @override
  Future<BudgetCap> upsertCap(BudgetCap cap) async {
    final saved = await _localDataSource.upsertCap(
      BudgetCapModel.fromEntity(cap),
    );
    return saved.toEntity();
  }

  @override
  Future<void> copyCapsIfMissing({
    required String sourceMonthKey,
    required String targetMonthKey,
  }) {
    return _localDataSource.copyCapsIfMissing(
      sourceMonthKey: sourceMonthKey,
      targetMonthKey: targetMonthKey,
      nowMs: DateTime.now().millisecondsSinceEpoch,
    );
  }
}
