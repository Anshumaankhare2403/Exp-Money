import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/features/analytics/presentation/providers/analytics_providers.dart';
import 'package:exp_money/features/auth/presentation/providers/auth_providers.dart';
import 'package:exp_money/features/budgets/presentation/providers/budget_providers.dart';
import 'package:exp_money/features/expenses/presentation/providers/expense_providers.dart';
import 'package:exp_money/features/income/presentation/providers/income_providers.dart';
import 'package:exp_money/features/sync/data/datasources/sync_local_data_source.dart';
import 'package:exp_money/features/sync/data/datasources/sync_remote_data_source.dart';
import 'package:exp_money/features/sync/data/repositories/sync_repository_impl.dart';
import 'package:exp_money/features/sync/domain/entities/sync_summary.dart';
import 'package:exp_money/features/sync/domain/repositories/sync_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sync_providers.g.dart';

@Riverpod(keepAlive: true)
SyncLocalDataSource syncLocalDataSource(Ref ref) {
  return SyncLocalDataSourceImpl(ref.watch(appDatabaseProvider));
}

@Riverpod(keepAlive: true)
SyncRemoteDataSource syncRemoteDataSource(Ref ref) {
  return SyncRemoteDataSourceImpl();
}

@Riverpod(keepAlive: true)
SyncRepository syncRepository(Ref ref) {
  return SyncRepositoryImpl(
    localDataSource: ref.watch(syncLocalDataSourceProvider),
    remoteDataSource: ref.watch(syncRemoteDataSourceProvider),
  );
}

@riverpod
Future<DateTime?> lastSyncTime(Ref ref, String userId) {
  return ref.watch(syncRepositoryProvider).getLastSyncTime(userId);
}

@Riverpod(keepAlive: true)
class SyncController extends _$SyncController {
  @override
  FutureOr<SyncSummary?> build() => null;

  Future<SyncSummary?> syncNow() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) {
      return null;
    }

    state = const AsyncLoading();
    final nextState = await AsyncValue.guard(
      () => ref.read(syncRepositoryProvider).syncNow(userId),
    );
    if (ref.mounted) {
      state = nextState;
      if (nextState.hasValue) {
        _invalidateAllDataProviders(userId);
      }
    }
    return nextState.value;
  }

  /// Best-effort background sync after local CRUD when signed in & configured.
  Future<void> syncSilently() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null ||
        !ref.read(authRepositoryProvider).isFirebaseConfigured) {
      return;
    }
    try {
      final summary = await ref.read(syncRepositoryProvider).syncNow(userId);
      if (ref.mounted) {
        state = AsyncData(summary);
        _invalidateAllDataProviders(userId);
      }
    } on Object {
      // Keep local offline write intact when network is unavailable.
    }
  }

  void _invalidateAllDataProviders(String userId) {
    ref
      ..invalidate(monthlyExpensesProvider)
      ..invalidate(yearlyExpensesProvider)
      ..invalidate(allExpensesProvider)
      ..invalidate(monthlyBudgetCapsProvider)
      ..invalidate(overallMonthlyCapProvider)
      ..invalidate(monthlyIncomesProvider)
      ..invalidate(yearlyIncomesProvider)
      ..invalidate(allIncomesProvider)
      ..invalidate(incomeSourcesProvider)
      ..invalidate(openingBalanceCentsProvider)
      ..invalidate(activeUserProfileTypeProvider)
      ..invalidate(lastSyncTimeProvider(userId));
  }
}
