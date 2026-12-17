import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/features/income/data/datasources/income_local_data_source.dart';
import 'package:exp_money/features/income/data/repositories/income_repository_impl.dart';
import 'package:exp_money/features/income/domain/entities/income.dart';
import 'package:exp_money/features/income/domain/entities/income_category.dart';
import 'package:exp_money/features/income/domain/entities/income_source.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_database_factory.dart';

void main() {
  late AppDatabase appDatabase;
  late IncomeRepositoryImpl repository;

  setUp(() {
    appDatabase = createInMemoryTestDatabase(nowMillisProvider: () => 1000);
    repository = IncomeRepositoryImpl(IncomeLocalDataSourceImpl(appDatabase));
  });

  tearDown(() async {
    await appDatabase.checkpointAndClose();
  });

  test(
    'manages income sources and CRUD queries across months and years',
    () async {
      final initialSources = await repository.getIncomeSources();
      expect(initialSources.length, 4);

      final createdSource = await repository.createIncomeSource(
        const IncomeSource(
          name: 'Side SaaS',
          category: IncomeCategory.business,
          createdAtMs: 2000,
          updatedAtMs: 2000,
        ),
      );
      expect(createdSource.id, isNotNull);
      expect(createdSource.name, 'Side SaaS');

      final createdIncome = await repository.createIncome(
        Income(
          monthKey: '2026-11',
          category: IncomeCategory.business,
          sourceId: createdSource.id,
          sourceName: createdSource.name,
          title: 'November Subscriptions',
          amountCents: 250000,
          incomeDate: '2026-11-15',
          note: 'Stripe payout',
          createdAtMs: 3000,
          updatedAtMs: 3000,
        ),
      );
      expect(createdIncome.id, isNotNull);

      await repository.createIncome(
        const Income(
          monthKey: '2026-12',
          category: IncomeCategory.salary,
          sourceName: 'Primary Salary',
          title: 'December Salary',
          amountCents: 500000,
          incomeDate: '2026-12-01',
          createdAtMs: 4000,
          updatedAtMs: 4000,
        ),
      );

      final decIncomes = await repository.getIncomesByMonth('2026-12');
      expect(decIncomes.length, 1);
      expect(decIncomes.single.title, 'December Salary');

      final yrIncomes = await repository.getIncomesByYear('2026');
      expect(yrIncomes.length, 2);

      final updated = await repository.updateIncome(
        createdIncome.copyWith(amountCents: 300000, updatedAtMs: 5000),
      );
      expect(updated.amountCents, 300000);

      await repository.deleteIncome(createdIncome.id!);
      final afterDelete = await repository.getIncomesByYear('2026');
      expect(afterDelete.length, 1);

      await repository.deleteIncomeSource(createdSource.id!);
      final sourcesAfterDelete = await repository.getIncomeSources();
      expect(sourcesAfterDelete.any((s) => s.id == createdSource.id), isFalse);
    },
  );
}
