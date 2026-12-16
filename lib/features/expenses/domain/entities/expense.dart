import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';

/// Immutable domain entity representing a single logged offline expense.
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
  });

  final int? id;
  final String monthKey;
  final ExpenseCategory category;
  final String title;
  final int amountCents;
  final String expenseDate;
  final String? note;
  final int createdAtMs;
  final int updatedAtMs;

  Expense copyWith({
    int? id,
    String? monthKey,
    ExpenseCategory? category,
    String? title,
    int? amountCents,
    String? expenseDate,
    String? note,
    bool clearNote = false,
    int? createdAtMs,
    int? updatedAtMs,
  }) {
    return Expense(
      id: id ?? this.id,
      monthKey: monthKey ?? this.monthKey,
      category: category ?? this.category,
      title: title ?? this.title,
      amountCents: amountCents ?? this.amountCents,
      expenseDate: expenseDate ?? this.expenseDate,
      note: clearNote ? null : (note ?? this.note),
      createdAtMs: createdAtMs ?? this.createdAtMs,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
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
        other.createdAtMs == createdAtMs &&
        other.updatedAtMs == updatedAtMs;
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
    createdAtMs,
    updatedAtMs,
  );
}
