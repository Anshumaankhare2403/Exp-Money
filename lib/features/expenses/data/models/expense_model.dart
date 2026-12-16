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
      createdAtMs: (row[DatabaseSchema.colCreatedAtMs]! as num).toInt(),
      updatedAtMs: (row[DatabaseSchema.colUpdatedAtMs]! as num).toInt(),
    );
  }

  factory ExpenseModel.fromEntity(Expense entity) {
    final trimmedNote = entity.note?.trim();
    return ExpenseModel(
      id: entity.id,
      monthKey: entity.monthKey,
      categoryId: entity.category.id,
      title: entity.title.trim(),
      amountCents: entity.amountCents,
      expenseDate: entity.expenseDate,
      note: (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
      createdAtMs: entity.createdAtMs,
      updatedAtMs: entity.updatedAtMs,
    );
  }

  final int? id;
  final String monthKey;
  final String categoryId;
  final String title;
  final int amountCents;
  final String expenseDate;
  final String? note;
  final int createdAtMs;
  final int updatedAtMs;

  Map<String, Object?> toInsertMap() {
    return <String, Object?>{
      DatabaseSchema.colMonthKey: monthKey,
      DatabaseSchema.colCategoryId: categoryId,
      DatabaseSchema.colTitle: title,
      DatabaseSchema.colAmountCents: amountCents,
      DatabaseSchema.colExpenseDate: expenseDate,
      DatabaseSchema.colNote: note,
      DatabaseSchema.colCreatedAtMs: createdAtMs,
      DatabaseSchema.colUpdatedAtMs: updatedAtMs,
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
      DatabaseSchema.colUpdatedAtMs: updatedAtMs,
    };
  }

  Expense toEntity() {
    return Expense(
      id: id,
      monthKey: monthKey,
      category: ExpenseCategory.fromId(categoryId),
      title: title,
      amountCents: amountCents,
      expenseDate: expenseDate,
      note: note,
      createdAtMs: createdAtMs,
      updatedAtMs: updatedAtMs,
    );
  }
}
