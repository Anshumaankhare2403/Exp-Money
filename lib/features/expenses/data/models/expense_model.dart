import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/core/database/database_schema.dart';
import 'package:exp_money/features/expenses/domain/entities/expense.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';

/// SQLite row mapper for [Expense].
class ExpenseModel {
  const ExpenseModel({
    required this.id,
    required this.monthKey,
    required this.categoryId,
    required this.title,
    required this.amountCents,
    required this.expenseDate,
    required this.note,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.receiptPath,
    this.syncId,
    this.userId,
    this.syncStatus = AppConfig.syncStatusPending,
    this.isDeleted = false,
  });

  factory ExpenseModel.fromRow(Map<String, Object?> row) {
    return ExpenseModel(
      id: row[DatabaseSchema.colId] as int?,
      monthKey: row[DatabaseSchema.colMonthKey]! as String,
      categoryId: row[DatabaseSchema.colCategoryId]! as String,
      title: row[DatabaseSchema.colTitle]! as String,
      amountCents: (row[DatabaseSchema.colAmountCents]! as num).toInt(),
      expenseDate: row[DatabaseSchema.colExpenseDate]! as String,
      note: row[DatabaseSchema.colNote] as String?,
      receiptPath: row[DatabaseSchema.colReceiptPath] as String?,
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

  factory ExpenseModel.fromEntity(Expense entity) {
    final trimmedNote = entity.note?.trim();
    final trimmedReceipt = entity.receiptPath?.trim();
    return ExpenseModel(
      id: entity.id,
      monthKey: entity.monthKey,
      categoryId: entity.category.id,
      title: entity.title.trim(),
      amountCents: entity.amountCents,
      expenseDate: entity.expenseDate,
      note: (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
      receiptPath: (trimmedReceipt == null || trimmedReceipt.isEmpty)
          ? null
          : trimmedReceipt,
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
  final String title;
  final int amountCents;
  final String expenseDate;
  final String? note;
  final String? receiptPath;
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
      DatabaseSchema.colTitle: title,
      DatabaseSchema.colAmountCents: amountCents,
      DatabaseSchema.colExpenseDate: expenseDate,
      DatabaseSchema.colNote: note,
      DatabaseSchema.colReceiptPath: receiptPath,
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
      DatabaseSchema.colTitle: title,
      DatabaseSchema.colAmountCents: amountCents,
      DatabaseSchema.colExpenseDate: expenseDate,
      DatabaseSchema.colNote: note,
      DatabaseSchema.colReceiptPath: receiptPath,
      DatabaseSchema.colUpdatedAtMs: updatedAtMs,
      DatabaseSchema.colUserId: userId,
      DatabaseSchema.colSyncStatus: syncStatus,
      DatabaseSchema.colIsDeleted: isDeleted ? 1 : 0,
    };
  }

  Expense toEntity() {
    return Expense(
      id: id,
      monthKey: monthKey,
      category: ExpenseCategory.tryFromId(categoryId) ?? ExpenseCategory.other,
      title: title,
      amountCents: amountCents,
      expenseDate: expenseDate,
      note: note,
      receiptPath: receiptPath,
      createdAtMs: createdAtMs,
      updatedAtMs: updatedAtMs,
      syncId: syncId,
      userId: userId,
      syncStatus: syncStatus,
      isDeleted: isDeleted,
    );
  }
}
