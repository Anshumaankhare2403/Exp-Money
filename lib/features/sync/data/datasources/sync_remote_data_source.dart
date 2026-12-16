import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/errors/exceptions.dart';
import 'package:exp_money/core/firebase/firebase_bootstrap.dart';
import 'package:exp_money/features/budgets/data/models/budget_cap_model.dart';
import 'package:exp_money/features/expenses/data/models/expense_model.dart';

abstract interface class SyncRemoteDataSource {
  Future<void> pushExpenses(String userId, List<ExpenseModel> expenses);

  Future<void> pushBudgets(String userId, List<BudgetCapModel> budgets);

  Future<List<ExpenseModel>> pullAllExpenses(String userId);

  Future<List<BudgetCapModel>> pullAllBudgets(String userId);
}

class SyncRemoteDataSourceImpl implements SyncRemoteDataSource {
  SyncRemoteDataSourceImpl({FirebaseFirestore? firestoreOverride})
    : _firestoreOverride = firestoreOverride;

  static const Duration _networkTimeout = Duration(seconds: 10);

  final FirebaseFirestore? _firestoreOverride;

  FirebaseFirestore get _firestore {
    final override = _firestoreOverride;
    if (override != null) {
      return override;
    }
    if (!FirebaseBootstrap.current.isConfigured) {
      throw const FirebaseNotConfiguredException();
    }
    return FirebaseFirestore.instance;
  }

  CollectionReference<Map<String, dynamic>> _expensesCollection(
    String userId,
  ) {
    return _firestore
        .collection(AppConfig.firestoreUsersCollection)
        .doc(userId)
        .collection(AppConfig.firestoreExpensesCollection);
  }

  CollectionReference<Map<String, dynamic>> _budgetsCollection(String userId) {
    return _firestore
        .collection(AppConfig.firestoreUsersCollection)
        .doc(userId)
        .collection(AppConfig.firestoreBudgetsCollection);
  }

  @override
  Future<void> pushExpenses(String userId, List<ExpenseModel> expenses) async {
    if (expenses.isEmpty) {
      return;
    }
    try {
      final batch = _firestore.batch();
      final col = _expensesCollection(userId);

      for (final expense in expenses) {
        final docId = expense.syncId;
        if (docId == null || docId.isEmpty) {
          continue;
        }
        batch.set(col.doc(docId), <String, Object?>{
          'sync_id': docId,
          'month_key': expense.monthKey,
          'category_id': expense.categoryId,
          'title': expense.title,
          'amount_cents': expense.amountCents,
          'expense_date': expense.expenseDate,
          'note': expense.note,
          'created_at_ms': expense.createdAtMs,
          'updated_at_ms': expense.updatedAtMs,
          'is_deleted': expense.isDeleted,
        }, SetOptions(merge: true));
      }

      await batch.commit().timeout(_networkTimeout);
    } on TimeoutException catch (e) {
      throw CloudSyncException(
        'Cloud Firestore timed out. Check internet or ensure Firestore is enabled in Firebase Console.',
        e,
      );
    } on FirebaseException catch (e) {
      throw CloudSyncException(
        e.message ?? 'Failed to push expenses to Cloud Firestore.',
        e,
      );
    }
  }

  @override
  Future<void> pushBudgets(String userId, List<BudgetCapModel> budgets) async {
    if (budgets.isEmpty) {
      return;
    }
    try {
      final batch = _firestore.batch();
      final col = _budgetsCollection(userId);

      for (final cap in budgets) {
        final docId = cap.syncId ?? '${cap.monthKey}_${cap.categoryId}';
        batch.set(col.doc(docId), <String, Object?>{
          'sync_id': docId,
          'month_key': cap.monthKey,
          'category_id': cap.categoryId,
          'cap_cents': cap.capCents,
          'warning_threshold_bps': cap.warningThresholdBps,
          'created_at_ms': cap.createdAtMs,
          'updated_at_ms': cap.updatedAtMs,
        }, SetOptions(merge: true));
      }

      await batch.commit().timeout(_networkTimeout);
    } on TimeoutException catch (e) {
      throw CloudSyncException(
        'Cloud Firestore timed out. Check internet or ensure Firestore is enabled in Firebase Console.',
        e,
      );
    } on FirebaseException catch (e) {
      throw CloudSyncException(
        e.message ?? 'Failed to push budget caps to Cloud Firestore.',
        e,
      );
    }
  }

  @override
  Future<List<ExpenseModel>> pullAllExpenses(String userId) async {
    try {
      final snapshot = await _expensesCollection(
        userId,
      ).get().timeout(_networkTimeout);
      return snapshot.docs
          .map((doc) {
            final data = doc.data();
            return ExpenseModel(
              id: null,
              monthKey: data['month_key'] as String,
              categoryId: data['category_id'] as String,
              title: data['title'] as String,
              amountCents: (data['amount_cents'] as num).toInt(),
              expenseDate: data['expense_date'] as String,
              note: data['note'] as String?,
              createdAtMs: (data['created_at_ms'] as num).toInt(),
              updatedAtMs: (data['updated_at_ms'] as num).toInt(),
              syncId: (data['sync_id'] as String?) ?? doc.id,
              userId: userId,
              syncStatus: AppConfig.syncStatusSynced,
              isDeleted: (data['is_deleted'] as bool?) ?? false,
            );
          })
          .toList(growable: false);
    } on TimeoutException catch (e) {
      throw CloudSyncException(
        'Cloud Firestore timed out while reading expenses.',
        e,
      );
    } on FirebaseException catch (e) {
      throw CloudSyncException(
        e.message ?? 'Failed to pull expenses from Cloud Firestore.',
        e,
      );
    }
  }

  @override
  Future<List<BudgetCapModel>> pullAllBudgets(String userId) async {
    try {
      final snapshot = await _budgetsCollection(
        userId,
      ).get().timeout(_networkTimeout);
      return snapshot.docs
          .map((doc) {
            final data = doc.data();
            return BudgetCapModel(
              id: null,
              monthKey: data['month_key'] as String,
              categoryId: data['category_id'] as String,
              capCents: (data['cap_cents'] as num).toInt(),
              warningThresholdBps: (data['warning_threshold_bps'] as num)
                  .toInt(),
              createdAtMs: (data['created_at_ms'] as num).toInt(),
              updatedAtMs: (data['updated_at_ms'] as num).toInt(),
              syncId: (data['sync_id'] as String?) ?? doc.id,
              userId: userId,
              syncStatus: AppConfig.syncStatusSynced,
            );
          })
          .toList(growable: false);
    } on TimeoutException catch (e) {
      throw CloudSyncException(
        'Cloud Firestore timed out while reading budgets.',
        e,
      );
    } on FirebaseException catch (e) {
      throw CloudSyncException(
        e.message ?? 'Failed to pull budgets from Cloud Firestore.',
        e,
      );
    }
  }
}
