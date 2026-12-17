import 'package:exp_money/features/sync/data/datasources/sync_local_data_source.dart';
import 'package:exp_money/features/sync/data/datasources/sync_remote_data_source.dart';
import 'package:exp_money/features/sync/domain/entities/sync_summary.dart';
import 'package:exp_money/features/sync/domain/repositories/sync_repository.dart';

class SyncRepositoryImpl implements SyncRepository {
  const SyncRepositoryImpl({
    required SyncLocalDataSource localDataSource,
    required SyncRemoteDataSource remoteDataSource,
    int Function()? nowMillisProvider,
  }) : _localDataSource = localDataSource,
       _remoteDataSource = remoteDataSource,
       _nowMillis = nowMillisProvider ?? _defaultNowMillis;

  final SyncLocalDataSource _localDataSource;
  final SyncRemoteDataSource _remoteDataSource;
  final int Function() _nowMillis;

  static int _defaultNowMillis() => DateTime.now().millisecondsSinceEpoch;

  @override
  Future<SyncSummary> syncNow(String userId) async {
    await _localDataSource.claimUnownedRecords(userId);

    final pendingExpenses = await _localDataSource.fetchPendingExpenses(
      userId,
    );
    final pendingBudgets = await _localDataSource.fetchPendingBudgets(userId);
    final pendingIncomes = await _localDataSource.fetchPendingIncomes(userId);
    final pendingSources = await _localDataSource.fetchPendingIncomeSources(
      userId,
    );

    await _remoteDataSource.pushBudgets(userId, pendingBudgets);
    await _remoteDataSource.pushExpenses(userId, pendingExpenses);
    if (pendingSources.isNotEmpty) {
      await _remoteDataSource.pushIncomeSources(userId, pendingSources);
    }
    if (pendingIncomes.isNotEmpty) {
      await _remoteDataSource.pushIncomes(userId, pendingIncomes);
    }

    await _localDataSource.markBudgetsSynced(
      pendingBudgets.map((item) => item.id).whereType<int>().toList(),
    );
    await _localDataSource.markExpensesSynced(
      pendingExpenses.map((item) => item.id).whereType<int>().toList(),
    );
    await _localDataSource.markIncomeSourcesSynced(
      pendingSources.map((item) => item.id).whereType<int>().toList(),
    );
    await _localDataSource.markIncomesSynced(
      pendingIncomes.map((item) => item.id).whereType<int>().toList(),
    );

    final remoteBudgets = await _remoteDataSource.pullAllBudgets(userId);
    final remoteExpenses = await _remoteDataSource.pullAllExpenses(userId);
    final remoteSources = await _remoteDataSource.pullAllIncomeSources(userId);
    final remoteIncomes = await _remoteDataSource.pullAllIncomes(userId);

    final merged = await _localDataSource.mergeRemoteRecords(
      userId: userId,
      remoteExpenses: remoteExpenses,
      remoteBudgets: remoteBudgets,
      remoteIncomes: remoteIncomes,
      remoteIncomeSources: remoteSources,
    );

    final nowMs = _nowMillis();
    await _localDataSource.writeLastSyncMs(userId, nowMs);

    return SyncSummary(
      pushedExpenses: pendingExpenses.length,
      pushedBudgets: pendingBudgets.length,
      pulledExpenses: merged.mergedExpenses,
      pulledBudgets: merged.mergedBudgets,
      syncedAtMs: nowMs,
      pushedIncomes: pendingIncomes.length,
      pulledIncomes: merged.mergedIncomes,
    );
  }

  @override
  Future<DateTime?> getLastSyncTime(String userId) async {
    final ms = await _localDataSource.readLastSyncMs(userId);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  @override
  Future<void> clearSyncedUserData(String userId) =>
      _localDataSource.clearSyncedUserData(userId);
}
