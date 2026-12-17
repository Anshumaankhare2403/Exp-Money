import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/features/backup/data/datasources/backup_local_data_source.dart';
import 'package:exp_money/features/backup/data/repositories/backup_repository_impl.dart';
import 'package:exp_money/features/backup/domain/entities/backup_operation_result.dart';
import 'package:exp_money/features/backup/domain/repositories/backup_repository.dart';
import 'package:exp_money/features/budgets/presentation/providers/budget_providers.dart';
import 'package:exp_money/features/expenses/presentation/providers/expense_providers.dart';
import 'package:exp_money/features/income/presentation/providers/income_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'backup_providers.g.dart';

@Riverpod(keepAlive: true)
BackupLocalDataSource backupLocalDataSource(Ref ref) {
  return BackupLocalDataSourceImpl(ref.watch(appDatabaseProvider));
}

@Riverpod(keepAlive: true)
BackupRepository backupRepository(Ref ref) {
  return BackupRepositoryImpl(ref.watch(backupLocalDataSourceProvider));
}

@Riverpod(keepAlive: true)
class BackupController extends _$BackupController {
  @override
  FutureOr<BackupOperationResult?> build() => null;

  Future<BackupOperationResult?> exportSqlite() async {
    state = const AsyncLoading();
    final nextState = await AsyncValue.guard(
      () => ref.read(backupRepositoryProvider).exportSqliteDatabase(),
    );
    if (!ref.mounted) {
      return nextState.value;
    }
    state = nextState;
    return nextState.value;
  }

  Future<BackupOperationResult?> importSqlite() async {
    state = const AsyncLoading();
    final nextState = await AsyncValue.guard(
      () => ref.read(backupRepositoryProvider).importSqliteDatabase(),
    );
    if (!ref.mounted) {
      return nextState.value;
    }
    state = nextState;
    if (nextState.hasValue && nextState.value != null) {
      _invalidateRestoredData();
    }
    return nextState.value;
  }

  Future<BackupOperationResult?> exportCsv() async {
    state = const AsyncLoading();
    final nextState = await AsyncValue.guard(
      () => ref.read(backupRepositoryProvider).exportExpensesCsv(),
    );
    if (!ref.mounted) {
      return nextState.value;
    }
    state = nextState;
    return nextState.value;
  }

  Future<BackupOperationResult?> exportExcel() async {
    state = const AsyncLoading();
    final nextState = await AsyncValue.guard(
      () => ref.read(backupRepositoryProvider).exportExpensesExcel(),
    );
    if (!ref.mounted) {
      return nextState.value;
    }
    state = nextState;
    return nextState.value;
  }

  Future<BackupOperationResult?> importCsv() async {
    state = const AsyncLoading();
    final nextState = await AsyncValue.guard(
      () => ref.read(backupRepositoryProvider).importExpensesCsv(),
    );
    if (!ref.mounted) {
      return nextState.value;
    }
    state = nextState;
    if (nextState.hasValue && nextState.value != null) {
      _invalidateRestoredData();
    }
    return nextState.value;
  }

  void _invalidateRestoredData() {
    ref
      ..invalidate(monthlyExpensesProvider)
      ..invalidate(yearlyExpensesProvider)
      ..invalidate(allExpensesProvider)
      ..invalidate(monthlyBudgetCapsProvider)
      ..invalidate(overallMonthlyCapProvider)
      ..invalidate(monthlyIncomesProvider)
      ..invalidate(yearlyIncomesProvider)
      ..invalidate(allIncomesProvider)
      ..invalidate(incomeSourcesProvider);
  }
}
