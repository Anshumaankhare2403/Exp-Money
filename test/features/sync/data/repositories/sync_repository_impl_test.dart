import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/database/app_database.dart';
import 'package:exp_money/features/budgets/data/datasources/budget_local_data_source.dart';
import 'package:exp_money/features/budgets/data/models/budget_cap_model.dart';
import 'package:exp_money/features/expenses/data/datasources/expense_local_data_source.dart';
import 'package:exp_money/features/expenses/data/models/expense_model.dart';
import 'package:exp_money/features/sync/data/datasources/sync_local_data_source.dart';
import 'package:exp_money/features/sync/data/datasources/sync_remote_data_source.dart';
import 'package:exp_money/features/sync/data/repositories/sync_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_database_factory.dart';

class _MockSyncRemoteDataSource extends Mock implements SyncRemoteDataSource {}

void main() {
  late AppDatabase appDatabase;
  late ExpenseLocalDataSourceImpl expenseDs;
  late BudgetLocalDataSourceImpl budgetDs;
  late SyncLocalDataSourceImpl syncLocalDs;
  late _MockSyncRemoteDataSource remoteDs;
  late SyncRepositoryImpl syncRepo;

  setUp(() {
    appDatabase = createInMemoryTestDatabase(nowMillisProvider: () => 1000);
    expenseDs = ExpenseLocalDataSourceImpl(appDatabase);
    budgetDs = BudgetLocalDataSourceImpl(appDatabase);
    syncLocalDs = SyncLocalDataSourceImpl(appDatabase);
    remoteDs = _MockSyncRemoteDataSource();
    syncRepo = SyncRepositoryImpl(
      localDataSource: syncLocalDs,
      remoteDataSource: remoteDs,
      nowMillisProvider: () => 9000,
    );
  });

  tearDown(() async {
    await appDatabase.checkpointAndClose();
  });

  test(
    'claims unowned records, pushes pending changes, and merges LWW from cloud',
    () async {
      // 1. Offline unowned expense & budget created before sign-in
      final localCreated = await expenseDs.insert(
        const ExpenseModel(
          id: null,
          monthKey: '2026-12',
          categoryId: 'fixed',
          title: 'Local Electric',
          amountCents: 12000,
          expenseDate: '2026-12-02',
          note: null,
          createdAtMs: 5000,
          updatedAtMs: 5000,
        ),
      );
      await budgetDs.upsertCap(
        const BudgetCapModel(
          id: null,
          monthKey: '2026-12',
          categoryId: 'fixed',
          capCents: 50000,
          warningThresholdBps: 8000,
          createdAtMs: 5000,
          updatedAtMs: 5000,
        ),
      );

      when(() => remoteDs.pushBudgets(any(), any())).thenAnswer((_) async {});
      when(() => remoteDs.pushExpenses(any(), any())).thenAnswer((_) async {});
      when(() => remoteDs.pullAllBudgets('uid_1')).thenAnswer(
        (_) async => const <BudgetCapModel>[
          BudgetCapModel(
            id: null,
            monthKey: '2026-12',
            categoryId: 'fun',
            capCents: 30000,
            warningThresholdBps: 8000,
            createdAtMs: 6000,
            updatedAtMs: 6000,
            syncId: '2026-12_fun',
            userId: 'uid_1',
            syncStatus: AppConfig.syncStatusSynced,
          ),
        ],
      );
      when(() => remoteDs.pullAllExpenses('uid_1')).thenAnswer(
        (_) async => <ExpenseModel>[
          // Older remote copy for localCreated -> local newer (5000 > 4000) MUST win
          ExpenseModel(
            id: null,
            monthKey: '2026-12',
            categoryId: 'fixed',
            title: 'Stale Remote Electric',
            amountCents: 9999,
            expenseDate: '2026-12-02',
            note: null,
            createdAtMs: 4000,
            updatedAtMs: 4000,
            syncId: localCreated.syncId,
            userId: 'uid_1',
            syncStatus: AppConfig.syncStatusSynced,
          ),
          // Brand-new remote expense from another device
          const ExpenseModel(
            id: null,
            monthKey: '2026-12',
            categoryId: 'fun',
            title: 'Cloud Dinner',
            amountCents: 45000,
            expenseDate: '2026-12-08',
            note: 'From tablet',
            createdAtMs: 7000,
            updatedAtMs: 7000,
            syncId: 'remote-uuid-1',
            userId: 'uid_1',
            syncStatus: AppConfig.syncStatusSynced,
          ),
        ],
      );

      final summary = await syncRepo.syncNow('uid_1');
      expect(summary.pushedExpenses, 1);
      expect(summary.pushedBudgets, 1);
      expect(summary.pulledExpenses, 1);
      expect(summary.pulledBudgets, 1);
      expect(
        await syncRepo.getLastSyncTime('uid_1'),
        DateTime.fromMillisecondsSinceEpoch(9000),
      );

      final syncedExpenses = await expenseDs.fetchByMonth(
        '2026-12',
        userId: 'uid_1',
      );
      expect(syncedExpenses.length, 2);
      expect(
        syncedExpenses.firstWhere((e) => e.syncId == localCreated.syncId).title,
        'Local Electric',
      );
      expect(
        syncedExpenses.firstWhere((e) => e.syncId == 'remote-uuid-1').title,
        'Cloud Dinner',
      );

      final caps = await budgetDs.fetchCapsForMonth('2026-12', userId: 'uid_1');
      expect(caps.length, 2);

      // Signing out clears synced cache for uid_1 without dropping un-synced pending rows
      await syncRepo.clearSyncedUserData('uid_1');
      expect(await expenseDs.fetchByMonth('2026-12', userId: 'uid_1'), isEmpty);
    },
  );
}
