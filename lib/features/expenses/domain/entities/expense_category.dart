import 'package:exp_money/core/config/app_config.dart';

/// Core primary expense categories with extensible lookup support.
enum ExpenseCategory {
  fixed(AppConfig.categoryFixedId, 'Fixed', 1),
  fun(AppConfig.categoryFunId, 'Fun', 2),
  unexpected(AppConfig.categoryUnexpectedId, 'Unexpected', 3);

  const ExpenseCategory(this.id, this.label, this.sortOrder);

  final String id;
  final String label;
  final int sortOrder;

  static ExpenseCategory? tryFromId(String id) {
    for (final category in ExpenseCategory.values) {
      if (category.id == id) {
        return category;
      }
    }
    return null;
  }

  static ExpenseCategory fromId(String id) {
    return tryFromId(id) ??
        (throw ArgumentError.value(
          id,
          'id',
          'Unknown expense category id',
        ));
  }
}
