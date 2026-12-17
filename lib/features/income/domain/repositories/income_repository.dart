import 'package:exp_money/features/income/domain/entities/income.dart';
import 'package:exp_money/features/income/domain/entities/income_category.dart';
import 'package:exp_money/features/income/domain/entities/income_source.dart';

/// Contract for offline-first local income and income-source persistence.
abstract interface class IncomeRepository {
  Future<List<Income>> getIncomesByMonth(
    String monthKey, {
    IncomeCategory? category,
    String? userId,
  });

  Future<List<Income>> getIncomesByYear(String year, {String? userId});

  Future<List<Income>> getAllIncomes({String? userId});

  Future<Income> createIncome(Income income);

  Future<Income> updateIncome(Income income);

  Future<void> deleteIncome(int id);

  Future<List<IncomeSource>> getIncomeSources({String? userId});

  Future<IncomeSource> createIncomeSource(IncomeSource source);

  Future<void> deleteIncomeSource(int id);
}
