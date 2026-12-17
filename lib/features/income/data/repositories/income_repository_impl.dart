import 'package:exp_money/features/income/data/datasources/income_local_data_source.dart';
import 'package:exp_money/features/income/data/models/income_model.dart';
import 'package:exp_money/features/income/data/models/income_source_model.dart';
import 'package:exp_money/features/income/domain/entities/income.dart';
import 'package:exp_money/features/income/domain/entities/income_category.dart';
import 'package:exp_money/features/income/domain/entities/income_source.dart';
import 'package:exp_money/features/income/domain/repositories/income_repository.dart';

class IncomeRepositoryImpl implements IncomeRepository {
  const IncomeRepositoryImpl(this._localDataSource);

  final IncomeLocalDataSource _localDataSource;

  @override
  Future<List<Income>> getIncomesByMonth(
    String monthKey, {
    IncomeCategory? category,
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
  Future<List<Income>> getIncomesByYear(String year, {String? userId}) async {
    final models = await _localDataSource.fetchByYear(year, userId: userId);
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<List<Income>> getAllIncomes({String? userId}) async {
    final models = await _localDataSource.fetchAll(userId: userId);
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<Income> createIncome(Income income) async {
    final created = await _localDataSource.insert(
      IncomeModel.fromEntity(income),
    );
    return created.toEntity();
  }

  @override
  Future<Income> updateIncome(Income income) async {
    final updated = await _localDataSource.update(
      IncomeModel.fromEntity(income),
    );
    return updated.toEntity();
  }

  @override
  Future<void> deleteIncome(int id) => _localDataSource.deleteById(id);

  @override
  Future<List<IncomeSource>> getIncomeSources({String? userId}) async {
    final models = await _localDataSource.fetchSources(userId: userId);
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<IncomeSource> createIncomeSource(IncomeSource source) async {
    final created = await _localDataSource.insertSource(
      IncomeSourceModel.fromEntity(source),
    );
    return created.toEntity();
  }

  @override
  Future<void> deleteIncomeSource(int id) =>
      _localDataSource.deleteSourceById(id);
}
