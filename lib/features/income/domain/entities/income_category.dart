import 'package:exp_money/core/config/app_config.dart';

/// Categorizes income streams (Salary, Business, Freelance, Investment, etc.).
enum IncomeCategory {
  salary(AppConfig.incomeSalaryId, 'Salary', 1),
  business(AppConfig.incomeBusinessId, 'Business', 2),
  freelance(AppConfig.incomeFreelanceId, 'Freelance', 3),
  investment(AppConfig.incomeInvestmentId, 'Investment', 4),
  rental(AppConfig.incomeRentalId, 'Rental', 5),
  gift(AppConfig.incomeGiftId, 'Gift', 6),
  other(AppConfig.incomeOtherId, 'Other', 7);

  const IncomeCategory(this.id, this.label, this.sortOrder);

  final String id;
  final String label;
  final int sortOrder;

  static IncomeCategory? tryFromId(String id) {
    for (final category in IncomeCategory.values) {
      if (category.id == id) {
        return category;
      }
    }
    return null;
  }

  static IncomeCategory fromId(String id) =>
      tryFromId(id) ?? IncomeCategory.other;
}
