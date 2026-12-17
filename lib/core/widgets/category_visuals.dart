import 'package:exp_money/features/expenses/domain/entities/expense_category.dart';
import 'package:exp_money/features/income/domain/entities/income_category.dart';
import 'package:flutter/material.dart';

/// Shared icon resolver for expense and income categories across presentation widgets.
abstract final class CategoryVisuals {
  static IconData iconForExpenseCategory(ExpenseCategory category) {
    return switch (category) {
      ExpenseCategory.fixed => Icons.home_work_rounded,
      ExpenseCategory.fun => Icons.celebration_rounded,
      ExpenseCategory.unexpected => Icons.bolt_rounded,
      ExpenseCategory.food => Icons.restaurant_rounded,
      ExpenseCategory.travel => Icons.flight_takeoff_rounded,
      ExpenseCategory.shopping => Icons.shopping_bag_rounded,
      ExpenseCategory.bills => Icons.receipt_long_rounded,
      ExpenseCategory.education => Icons.school_rounded,
      ExpenseCategory.other => Icons.category_rounded,
    };
  }

  static IconData iconForIncomeCategory(IncomeCategory category) {
    return switch (category) {
      IncomeCategory.salary => Icons.work_outline_rounded,
      IncomeCategory.business => Icons.storefront_rounded,
      IncomeCategory.freelance => Icons.laptop_mac_rounded,
      IncomeCategory.investment => Icons.trending_up_rounded,
      IncomeCategory.rental => Icons.apartment_rounded,
      IncomeCategory.gift => Icons.card_giftcard_rounded,
      IncomeCategory.other => Icons.account_balance_wallet_outlined,
    };
  }
}
