import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:exp_money/features/income/domain/entities/income.dart';
import 'package:exp_money/features/income/domain/entities/income_category.dart';

class IncomeModel {
  const IncomeModel({
    required this.id,
    required this.monthKey,
    required this.categoryId,
    required this.sourceId,
    required this.sourceName,
    required this.title,
    required this.amountCents,
    required this.incomeDate,
    required this.note,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.syncId,
    this.userId,
    this.syncStatus = AppConfig.syncStatusPending,
    this.isDeleted = false,
  });

  factory IncomeModel.fromRow(Map<String, Object?> row) {
    return IncomeModel(
      id: row[DatabaseSchema.colId] as int?,
      monthKey: row[DatabaseSchema.colMonthKey]! as String,
      categoryId: row[DatabaseSchema.colCategoryId]! as String,
      sourceId: row[DatabaseSchema.colSourceId] as int?,
      sourceName: row[DatabaseSchema.colSourceName]! as String,
      title: row[DatabaseSchema.colTitle]! as String,
      amountCents: (row[DatabaseSchema.colAmountCents]! as num).toInt(),
      incomeDate: row[DatabaseSchema.colIncomeDate]! as String,
      note: row[DatabaseSchema.colNote] as String?,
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

  factory IncomeModel.fromEntity(Income entity) {
    final trimmedNote = entity.note?.trim();
    return IncomeModel(
      id: entity.id,
      monthKey: entity.monthKey,
      categoryId: entity.category.id,
      sourceId: entity.sourceId,
      sourceName: entity.sourceName.trim(),
      title: entity.title.trim(),
      amountCents: entity.amountCents,
      incomeDate: entity.incomeDate,
      note: (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
      createdAtMs: entity.createdAtMs,
      updatedAtMs: entity.updatedAtMs,
      syncId: entity.syncId,
      userId: entity.userId,
      syncStatus: entity.syncStatus,
      isDeleted: entity.isDeleted,
    );
  }

  final int? id;
  final String monthKey;
  final String categoryId;
  final int? sourceId;
  final String sourceName;
  final String title;
  final int amountCents;
  final String incomeDate;
  final String? note;
  final int createdAtMs;
  final int updatedAtMs;
  final String? syncId;
  final String? userId;
  final String syncStatus;
  final bool isDeleted;

  Map<String, Object?> toInsertMap() {
    return <String, Object?>{
      DatabaseSchema.colMonthKey: monthKey,
      DatabaseSchema.colCategoryId: categoryId,
      DatabaseSchema.colSourceId: sourceId,
      DatabaseSchema.colSourceName: sourceName,
      DatabaseSchema.colTitle: title,
      DatabaseSchema.colAmountCents: amountCents,
      DatabaseSchema.colIncomeDate: incomeDate,
      DatabaseSchema.colNote: note,
      DatabaseSchema.colCreatedAtMs: createdAtMs,
      DatabaseSchema.colUpdatedAtMs: updatedAtMs,
      DatabaseSchema.colSyncId: syncId,
      DatabaseSchema.colUserId: userId,
      DatabaseSchema.colSyncStatus: syncStatus,
      DatabaseSchema.colIsDeleted: isDeleted ? 1 : 0,
    };
  }

  Map<String, Object?> toUpdateMap() {
    return <String, Object?>{
      DatabaseSchema.colMonthKey: monthKey,
      DatabaseSchema.colCategoryId: categoryId,
      DatabaseSchema.colSourceId: sourceId,
      DatabaseSchema.colSourceName: sourceName,
      DatabaseSchema.colTitle: title,
      DatabaseSchema.colAmountCents: amountCents,
      DatabaseSchema.colIncomeDate: incomeDate,
      DatabaseSchema.colNote: note,
      DatabaseSchema.colUpdatedAtMs: updatedAtMs,
      DatabaseSchema.colUserId: userId,
      DatabaseSchema.colSyncStatus: syncStatus,
      DatabaseSchema.colIsDeleted: isDeleted ? 1 : 0,
    };
  }

  Income toEntity() {
    return Income(
      id: id,
      monthKey: monthKey,
      category: IncomeCategory.fromId(categoryId),
      sourceId: sourceId,
      sourceName: sourceName,
      title: title,
      amountCents: amountCents,
      incomeDate: incomeDate,
      note: note,
      createdAtMs: createdAtMs,
      updatedAtMs: updatedAtMs,
      syncId: syncId,
      userId: userId,
      syncStatus: syncStatus,
      isDeleted: isDeleted,
    );
  }
}
