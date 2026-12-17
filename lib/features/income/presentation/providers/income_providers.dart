import 'dart:async';

import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/core/utils/month_key_utils.dart';
import 'package:exp_money/features/auth/presentation/providers/auth_providers.dart';
import 'package:exp_money/features/income/data/datasources/income_local_data_source.dart';
import 'package:exp_money/features/income/data/repositories/income_repository_impl.dart';
import 'package:exp_money/features/income/domain/entities/income.dart';
import 'package:exp_money/features/income/domain/entities/income_category.dart';
import 'package:exp_money/features/income/domain/entities/income_source.dart';
import 'package:exp_money/features/income/domain/repositories/income_repository.dart';
import 'package:exp_money/features/sync/presentation/providers/sync_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'income_providers.g.dart';

@Riverpod(keepAlive: true)
IncomeLocalDataSource incomeLocalDataSource(Ref ref) {
  return IncomeLocalDataSourceImpl(ref.watch(appDatabaseProvider));
}

@Riverpod(keepAlive: true)
IncomeRepository incomeRepository(Ref ref) {
  return IncomeRepositoryImpl(ref.watch(incomeLocalDataSourceProvider));
}

@riverpod
Future<List<Income>> monthlyIncomes(Ref ref, String monthKey) {
  final userId = ref.watch(currentUserIdProvider);
  return ref
      .watch(incomeRepositoryProvider)
      .getIncomesByMonth(monthKey, userId: userId);
}

@riverpod
Future<List<Income>> yearlyIncomes(Ref ref, String year) {
  final userId = ref.watch(currentUserIdProvider);
  return ref
      .watch(incomeRepositoryProvider)
      .getIncomesByYear(year, userId: userId);
}

@riverpod
Future<List<Income>> allIncomes(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  return ref.watch(incomeRepositoryProvider).getAllIncomes(userId: userId);
}

@riverpod
Future<List<IncomeSource>> incomeSources(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  return ref.watch(incomeRepositoryProvider).getIncomeSources(userId: userId);
}

@Riverpod(keepAlive: true)
class IncomeActions extends _$IncomeActions {
  @override
  FutureOr<void> build() => null;

  Future<void> addIncome({
    required IncomeCategory category,
    required int? sourceId,
    required String sourceName,
    required String title,
    required int amountCents,
    required String incomeDate,
    String? note,
  }) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final monthKey = MonthKeyUtils.monthKeyFromExpenseDate(incomeDate);
    final userId = ref.read(currentUserIdProvider);
    final income = Income(
      monthKey: monthKey,
      category: category,
      sourceId: sourceId,
      sourceName: sourceName.trim().isEmpty ? category.label : sourceName,
      title: title.trim(),
      amountCents: amountCents,
      incomeDate: incomeDate,
      note: note,
      createdAtMs: nowMs,
      updatedAtMs: nowMs,
      userId: userId,
    );

    await ref.read(incomeRepositoryProvider).createIncome(income);
    if (!ref.mounted) {
      return;
    }
    _invalidateIncomeQueries(monthKey);
    unawaited(ref.read(syncControllerProvider.notifier).syncSilently());
  }

  Future<void> updateIncome({
    required Income original,
    required IncomeCategory category,
    required int? sourceId,
    required String sourceName,
    required String title,
    required int amountCents,
    required String incomeDate,
    String? note,
  }) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final newMonthKey = MonthKeyUtils.monthKeyFromExpenseDate(incomeDate);
    final userId = ref.read(currentUserIdProvider) ?? original.userId;
    final updated = original.copyWith(
      monthKey: newMonthKey,
      category: category,
      sourceId: sourceId,
      clearSourceId: sourceId == null,
      sourceName: sourceName.trim().isEmpty ? category.label : sourceName,
      title: title.trim(),
      amountCents: amountCents,
      incomeDate: incomeDate,
      note: note,
      clearNote: note == null || note.trim().isEmpty,
      updatedAtMs: nowMs,
      userId: userId,
    );

    await ref.read(incomeRepositoryProvider).updateIncome(updated);
    if (!ref.mounted) {
      return;
    }
    _invalidateIncomeQueries(original.monthKey);
    if (newMonthKey != original.monthKey) {
      _invalidateIncomeQueries(newMonthKey);
    }
    unawaited(ref.read(syncControllerProvider.notifier).syncSilently());
  }

  Future<void> deleteIncome(Income income) async {
    final id = income.id;
    if (id == null) {
      return;
    }
    await ref.read(incomeRepositoryProvider).deleteIncome(id);
    if (!ref.mounted) {
      return;
    }
    _invalidateIncomeQueries(income.monthKey);
    unawaited(ref.read(syncControllerProvider.notifier).syncSilently());
  }

  Future<IncomeSource> addIncomeSource({
    required String name,
    required IncomeCategory category,
  }) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final userId = ref.read(currentUserIdProvider);
    final created = await ref
        .read(incomeRepositoryProvider)
        .createIncomeSource(
          IncomeSource(
            name: name.trim(),
            category: category,
            createdAtMs: nowMs,
            updatedAtMs: nowMs,
            userId: userId,
          ),
        );
    if (ref.mounted) {
      ref.invalidate(incomeSourcesProvider);
      unawaited(ref.read(syncControllerProvider.notifier).syncSilently());
    }
    return created;
  }

  Future<void> deleteIncomeSource(int id) async {
    await ref.read(incomeRepositoryProvider).deleteIncomeSource(id);
    if (!ref.mounted) {
      return;
    }
    ref.invalidate(incomeSourcesProvider);
    unawaited(ref.read(syncControllerProvider.notifier).syncSilently());
  }

  void _invalidateIncomeQueries(String monthKey) {
    final year = monthKey.substring(0, 4);
    ref
      ..invalidate(monthlyIncomesProvider(monthKey))
      ..invalidate(yearlyIncomesProvider(year))
      ..invalidate(allIncomesProvider);
  }
}
