import 'package:exp_money/core/config/app_config.dart';
import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';

/// Immutable monthly budget cap configuration for one category.
class BudgetCap {
  const BudgetCap({
    required this.monthKey,
    required this.category,
    required this.capCents,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.id,
    this.warningThresholdBps = AppConfig.defaultWarningThresholdBps,
  });

  final int? id;
  final String monthKey;
  final ExpenseCategory category;
  final int capCents;
  final int warningThresholdBps;
  final int createdAtMs;
  final int updatedAtMs;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BudgetCap &&
        other.id == id &&
        other.monthKey == monthKey &&
        other.category == category &&
        other.capCents == capCents &&
        other.warningThresholdBps == warningThresholdBps &&
        other.createdAtMs == createdAtMs &&
        other.updatedAtMs == updatedAtMs;
  }

  @override
  int get hashCode => Object.hash(
    id,
    monthKey,
    category,
    capCents,
    warningThresholdBps,
    createdAtMs,
    updatedAtMs,
  );
}
