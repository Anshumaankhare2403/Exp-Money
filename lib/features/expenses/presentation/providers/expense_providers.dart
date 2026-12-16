import 'dart:async';

import 'package:exp_money/core/providers/core_providers.dart';
import 'package:exp_money/core/utils/month_key_utils.dart';
import 'package:exp_money/features/auth/presentation/providers/auth_providers.dart';
import 'package:exp_money/features/expenses/data/datasources/expense_local_data_source.dart';
import 'package:exp_money/features/expenses/data/repositories/expense_repository_impl.dart';
import 'package:exp_money/features/expenses/domain/entities/expense.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:exp_money/features/expenses/domain/repositories/expense_repository.dart';
import 'package:exp_money/features/sync/presentation/providers/sync_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'expense_providers.g.dart';

@Riverpod(keepAlive: true)
ExpenseLocalDataSource expenseLocalDataSource(Ref ref) {
  return ExpenseLocalDataSourceImpl(ref.watch(appDatabaseProvider));
}

@Riverpod(keepAlive: true)
ExpenseRepository expenseRepository(Ref ref) {
  return ExpenseRepositoryImpl(ref.watch(expenseLocalDataSourceProvider));
}

@riverpod
Future<List<Expense>> monthlyExpenses(Ref ref, String monthKey) {
  final userId = ref.watch(currentUserIdProvider);
  return ref
      .watch(expenseRepositoryProvider)
      .getExpensesByMonth(monthKey, userId: userId);
}

@Riverpod(keepAlive: true)
class ExpenseActions extends _$ExpenseActions {
  @override
  FutureOr<void> build() => null;

  Future<void> addExpense({
    required ExpenseCategory category,
    required String title,
    required int amountCents,
    required String expenseDate,
    String? note,
  }) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final monthKey = MonthKeyUtils.monthKeyFromExpenseDate(expenseDate);
    final userId = ref.read(currentUserIdProvider);
    final expense = Expense(
      monthKey: monthKey,
      category: category,
      title: title.trim(),
      amountCents: amountCents,
      expenseDate: expenseDate,
      note: note,
      createdAtMs: nowMs,
      updatedAtMs: nowMs,
      userId: userId,
    );

    await ref.read(expenseRepositoryProvider).createExpense(expense);
    if (!ref.mounted) {
      return;
    }
    ref.invalidate(monthlyExpensesProvider(monthKey));
    unawaited(ref.read(syncControllerProvider.notifier).syncSilently());
  }

  Future<void> updateExpense({
    required Expense original,
    required ExpenseCategory category,
    required String title,
    required int amountCents,
    required String expenseDate,
    String? note,
  }) async {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final newMonthKey = MonthKeyUtils.monthKeyFromExpenseDate(expenseDate);
    final userId = ref.read(currentUserIdProvider) ?? original.userId;
    final updated = original.copyWith(
      monthKey: newMonthKey,
      category: category,
      title: title.trim(),
      amountCents: amountCents,
      expenseDate: expenseDate,
      note: note,
      clearNote: note == null || note.trim().isEmpty,
      updatedAtMs: nowMs,
      userId: userId,
    );

    await ref.read(expenseRepositoryProvider).updateExpense(updated);
    if (!ref.mounted) {
      return;
    }
    ref.invalidate(monthlyExpensesProvider(original.monthKey));
    if (newMonthKey != original.monthKey) {
      ref.invalidate(monthlyExpensesProvider(newMonthKey));
    }
    unawaited(ref.read(syncControllerProvider.notifier).syncSilently());
  }

  Future<void> deleteExpense(Expense expense) async {
    final id = expense.id;
    if (id == null) {
      return;
    }
    await ref.read(expenseRepositoryProvider).deleteExpense(id);
    if (!ref.mounted) {
      return;
    }
    ref.invalidate(monthlyExpensesProvider(expense.monthKey));
    unawaited(ref.read(syncControllerProvider.notifier).syncSilently());
  }
}
