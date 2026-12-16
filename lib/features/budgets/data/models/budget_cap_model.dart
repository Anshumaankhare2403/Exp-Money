import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:exp_money/features/budgets/domain/entities/budget_cap.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';

class BudgetCapModel {
  const BudgetCapModel({
    required this.id,
    required this.monthKey,
    required this.categoryId,
    required this.capCents,
    required this.warningThresholdBps,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.syncId,
    this.userId,
    this.syncStatus = AppConfig.syncStatusPending,
  });

  factory BudgetCapModel.fromRow(Map<String, Object?> row) {
    return BudgetCapModel(
      id: row[DatabaseSchema.colId] as int?,
      monthKey: row[DatabaseSchema.colMonthKey]! as String,
      categoryId: row[DatabaseSchema.colCategoryId]! as String,
      capCents: (row[DatabaseSchema.colCapCents]! as num).toInt(),
      warningThresholdBps: (row[DatabaseSchema.colWarningThresholdBps]! as num)
          .toInt(),
      createdAtMs: (row[DatabaseSchema.colCreatedAtMs]! as num).toInt(),
      updatedAtMs: (row[DatabaseSchema.colUpdatedAtMs]! as num).toInt(),
      syncId: row[DatabaseSchema.colSyncId] as String?,
      userId: row[DatabaseSchema.colUserId] as String?,
      syncStatus:
          (row[DatabaseSchema.colSyncStatus] as String?) ??
          AppConfig.syncStatusPending,
    );
  }

  factory BudgetCapModel.fromEntity(BudgetCap entity) {
    return BudgetCapModel(
      id: entity.id,
      monthKey: entity.monthKey,
      categoryId: entity.category.id,
      capCents: entity.capCents,
      warningThresholdBps: entity.warningThresholdBps,
      createdAtMs: entity.createdAtMs,
      updatedAtMs: entity.updatedAtMs,
      syncId: entity.syncId ?? '${entity.monthKey}_${entity.category.id}',
      userId: entity.userId,
      syncStatus: entity.syncStatus,
    );
  }

  final int? id;
  final String monthKey;
  final String categoryId;
  final int capCents;
  final int warningThresholdBps;
  final int createdAtMs;
  final int updatedAtMs;
  final String? syncId;
  final String? userId;
  final String syncStatus;

  BudgetCap toEntity() {
    return BudgetCap(
      id: id,
      monthKey: monthKey,
      category: ExpenseCategory.fromId(categoryId),
      capCents: capCents,
      warningThresholdBps: warningThresholdBps,
      createdAtMs: createdAtMs,
      updatedAtMs: updatedAtMs,
      syncId: syncId,
      userId: userId,
      syncStatus: syncStatus,
    );
  }
}
