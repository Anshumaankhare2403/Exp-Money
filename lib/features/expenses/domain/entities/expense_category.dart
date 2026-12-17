import 'package:exp_money/core/config/app_config.dart';

/// Primary and extended expense categories with extensible lookup support.
enum ExpenseCategory {
  fixed(AppConfig.categoryFixedId, 'Fixed', 1),
  fun(AppConfig.categoryFunId, 'Fun', 2),
  unexpected(AppConfig.categoryUnexpectedId, 'Unexpected', 3),
  food(AppConfig.categoryFoodId, 'Food', 4),
  travel(AppConfig.categoryTravelId, 'Travel', 5),
  shopping(AppConfig.categoryShoppingId, 'Shopping', 6),
  bills(AppConfig.categoryBillsId, 'Bills', 7),
  education(AppConfig.categoryEducationId, 'Education', 8),
  other(AppConfig.categoryOtherId, 'Other', 9);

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
