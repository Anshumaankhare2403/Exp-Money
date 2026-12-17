import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/features/budgets/data/datasources/budget_local_data_source.dart';
import 'package:exp_money/features/budgets/data/models/budget_cap_model.dart';
import 'package:exp_money/features/budgets/domain/entities/budget_cap.dart';
import 'package:exp_money/features/budgets/domain/entities/overall_monthly_budget_cap.dart';
import 'package:exp_money/features/budgets/domain/repositories/budget_repository.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  const BudgetRepositoryImpl(this._localDataSource);

  final BudgetLocalDataSource _localDataSource;

  @override
  Future<Map<ExpenseCategory, BudgetCap>> getCapsForMonth(
    String monthKey, {
    String? userId,
  }) async {
    final models = await _localDataSource.fetchCapsForMonth(
      monthKey,
      userId: userId,
    );
    final caps = <ExpenseCategory, BudgetCap>{};
    for (final model in models) {
      if (model.categoryId == AppConfig.budgetOverallCategoryId) {
        continue;
      }
      final category = ExpenseCategory.tryFromId(model.categoryId);
      if (category != null) {
        caps[category] = model.toEntity();
      }
    }
    return caps;
  }

  @override
  Future<OverallMonthlyBudgetCap?> getOverallMonthlyCap(
    String monthKey, {
    String? userId,
  }) async {
    final models = await _localDataSource.fetchCapsForMonth(
      monthKey,
      userId: userId,
    );
    for (final model in models) {
      if (model.categoryId == AppConfig.budgetOverallCategoryId) {
        return OverallMonthlyBudgetCap(
          monthKey: model.monthKey,
          capCents: model.capCents,
          warningThresholdBps: model.warningThresholdBps,
          createdAtMs: model.createdAtMs,
          updatedAtMs: model.updatedAtMs,
          userId: model.userId,
        );
      }
    }
    return null;
  }

  @override
  Future<BudgetCap> upsertCap(BudgetCap cap) async {
    final saved = await _localDataSource.upsertCap(
      BudgetCapModel.fromEntity(cap),
    );
    return saved.toEntity();
  }

  @override
  Future<OverallMonthlyBudgetCap> upsertOverallMonthlyCap({
    required String monthKey,
    required int capCents,
    int warningThresholdBps = AppConfig.defaultWarningThresholdBps,
    String? userId,
  }) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final saved = await _localDataSource.upsertCap(
      BudgetCapModel(
        id: null,
        monthKey: monthKey,
        categoryId: AppConfig.budgetOverallCategoryId,
        capCents: capCents,
        warningThresholdBps: warningThresholdBps,
        createdAtMs: nowMs,
        updatedAtMs: nowMs,
        syncId: '${monthKey}_${AppConfig.budgetOverallCategoryId}',
        userId: userId,
      ),
    );
    return OverallMonthlyBudgetCap(
      monthKey: saved.monthKey,
      capCents: saved.capCents,
      warningThresholdBps: saved.warningThresholdBps,
      createdAtMs: saved.createdAtMs,
      updatedAtMs: saved.updatedAtMs,
      userId: saved.userId,
    );
  }

  @override
  Future<void> copyCapsIfMissing({
    required String sourceMonthKey,
    required String targetMonthKey,
    String? userId,
  }) {
    return _localDataSource.copyCapsIfMissing(
      sourceMonthKey: sourceMonthKey,
      targetMonthKey: targetMonthKey,
      nowMs: DateTime.now().millisecondsSinceEpoch,
      userId: userId,
    );
  }
}
