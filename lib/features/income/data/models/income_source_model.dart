import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:exp_money/features/income/domain/entities/income_category.dart';
import 'package:exp_money/features/income/domain/entities/income_source.dart';

class IncomeSourceModel {
  const IncomeSourceModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.isSystem = false,
    this.isActive = true,
    this.syncId,
    this.userId,
    this.syncStatus = AppConfig.syncStatusPending,
    this.isDeleted = false,
  });

  factory IncomeSourceModel.fromRow(Map<String, Object?> row) {
    return IncomeSourceModel(
      id: row[DatabaseSchema.colId] as int?,
      name: row[DatabaseSchema.colCategoryName]! as String,
      categoryId: row[DatabaseSchema.colCategoryId]! as String,
      isSystem: ((row[DatabaseSchema.colIsSystem] as num?)?.toInt() ?? 0) == 1,
      isActive: ((row[DatabaseSchema.colIsActive] as num?)?.toInt() ?? 1) == 1,
      createdAtMs: (row[DatabaseSchema.colCreatedAtMs]! as num).toInt(),
      updatedAtMs: (row[DatabaseSchema.colUpdatedAtMs]! as num).toInt(),
      syncId: row[DatabaseSchema.colSyncId] as String?,
      userId: row[DatabaseSchema.colUserId] as String?,
      syncStatus:
          (row[DatabaseSchema.colSyncStatus] as String?) ??
          AppConfig.syncStatusPending,
      isDeleted:
          ((row[DatabaseSchema.colIsDeleted] as num?)?.toInt() ?? 0) == 1,
    );
  }

  factory IncomeSourceModel.fromEntity(IncomeSource entity) {
    return IncomeSourceModel(
      id: entity.id,
      name: entity.name.trim(),
      categoryId: entity.category.id,
      isSystem: entity.isSystem,
      isActive: entity.isActive,
      createdAtMs: entity.createdAtMs,
      updatedAtMs: entity.updatedAtMs,
      syncId: entity.syncId,
      userId: entity.userId,
      syncStatus: entity.syncStatus,
      isDeleted: entity.isDeleted,
    );
  }

  final int? id;
  final String name;
  final String categoryId;
  final bool isSystem;
  final bool isActive;
  final int createdAtMs;
  final int updatedAtMs;
  final String? syncId;
  final String? userId;
  final String syncStatus;
  final bool isDeleted;

  Map<String, Object?> toInsertMap() {
    return <String, Object?>{
      DatabaseSchema.colCategoryName: name,
      DatabaseSchema.colCategoryId: categoryId,
      DatabaseSchema.colIsSystem: isSystem ? 1 : 0,
      DatabaseSchema.colIsActive: isActive ? 1 : 0,
      DatabaseSchema.colCreatedAtMs: createdAtMs,
      DatabaseSchema.colUpdatedAtMs: updatedAtMs,
      DatabaseSchema.colSyncId: syncId,
      DatabaseSchema.colUserId: userId,
      DatabaseSchema.colSyncStatus: syncStatus,
      DatabaseSchema.colIsDeleted: isDeleted ? 1 : 0,
    };
  }

  IncomeSource toEntity() {
    return IncomeSource(
      id: id,
      name: name,
      category: IncomeCategory.fromId(categoryId),
      isSystem: isSystem,
      isActive: isActive,
      createdAtMs: createdAtMs,
      updatedAtMs: updatedAtMs,
      syncId: syncId,
      userId: userId,
      syncStatus: syncStatus,
      isDeleted: isDeleted,
    );
  }
}
