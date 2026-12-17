import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';

/// Immutable domain entity representing a single logged expense.
class Expense {
  const Expense({
    required this.monthKey,
    required this.category,
    required this.title,
    required this.amountCents,
    required this.expenseDate,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.id,
    this.note,
    this.receiptPath,
    this.syncId,
    this.userId,
    this.syncStatus = AppConfig.syncStatusPending,
    this.isDeleted = false,
  });

  final int? id;
  final String monthKey;
  final ExpenseCategory category;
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

  Expense copyWith({
    int? id,
    String? monthKey,
    ExpenseCategory? category,
    String? title,
    int? amountCents,
    String? expenseDate,
    String? note,
    bool clearNote = false,
    String? receiptPath,
    bool clearReceiptPath = false,
    int? createdAtMs,
    int? updatedAtMs,
    String? syncId,
    String? userId,
    String? syncStatus,
    bool? isDeleted,
  }) {
    return Expense(
      id: id ?? this.id,
      monthKey: monthKey ?? this.monthKey,
      category: category ?? this.category,
      title: title ?? this.title,
      amountCents: amountCents ?? this.amountCents,
      expenseDate: expenseDate ?? this.expenseDate,
      note: clearNote ? null : (note ?? this.note),
      receiptPath: clearReceiptPath ? null : (receiptPath ?? this.receiptPath),
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      syncId: syncId ?? this.syncId,
      userId: userId ?? this.userId,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Expense &&
        other.id == id &&
        other.monthKey == monthKey &&
        other.category == category &&
        other.title == title &&
        other.amountCents == amountCents &&
        other.expenseDate == expenseDate &&
        other.note == note &&
        other.receiptPath == receiptPath &&
        other.createdAtMs == createdAtMs &&
        other.updatedAtMs == updatedAtMs &&
        other.syncId == syncId &&
        other.userId == userId &&
        other.syncStatus == syncStatus &&
        other.isDeleted == isDeleted;
  }

  @override
  int get hashCode => Object.hash(
    id,
    monthKey,
    category,
    title,
    amountCents,
    expenseDate,
    note,
    receiptPath,
    createdAtMs,
    updatedAtMs,
    syncId,
    userId,
    syncStatus,
    isDeleted,
  );
}
