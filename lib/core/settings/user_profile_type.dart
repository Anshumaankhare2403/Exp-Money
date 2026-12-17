/// User persona chosen during onboarding/auth to tailor app workflows and displays.
enum UserProfileType {
  student(
    id: 'student',
    label: 'Student',
    shortLabel: 'Student',
    tagline: 'Pocket money, stipends, books & daily budgets',
    incomeActionLabel: 'Add Allowance',
    emptyBalanceHint:
        'No allowance or opening balance set yet — tap "Set Opening Balance" or "Add Allowance" (pocket money, stipend, part-time).',
    openingBalanceHint:
        'Set your starting pocket money or bank balance before logging expenses here. Total Balance = Opening Balance + Income − Expenses.',
    analyticsFocusNote:
        'Focused on pocket money, stipends, education, food & daily student travel.',
    expenseHint: 'e.g., Canteen meal, Textbooks, Metro pass',
    incomeHint: 'e.g., Monthly Allowance, Scholarship, Internship',
  ),
  workingProfessional(
    id: 'working_professional',
    label: 'Working Professional',
    shortLabel: 'Working Pro',
    tagline: 'Salary, freelance, bills, investments & savings',
    incomeActionLabel: 'Add Income',
    emptyBalanceHint:
        'No income or opening balance set yet — tap "Set Opening Balance" or "Add Income" (salary, freelance, side income).',
    openingBalanceHint:
        'Set your starting bank or wallet balance (e.g., salary account or savings) before tracking expenses here. Total Balance = Opening Balance + Income − Expenses.',
    analyticsFocusNote:
        'Focused on salary, freelance, fixed bills, investments & monthly savings rate.',
    expenseHint: 'e.g., Rent, Groceries, Internet bill',
    incomeHint: 'e.g., Monthly Salary, Client Milestone, Dividend',
  );

  const UserProfileType({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.tagline,
    required this.incomeActionLabel,
    required this.emptyBalanceHint,
    required this.openingBalanceHint,
    required this.analyticsFocusNote,
    required this.expenseHint,
    required this.incomeHint,
  });

  final String id;
  final String label;
  final String shortLabel;
  final String tagline;
  final String incomeActionLabel;
  final String emptyBalanceHint;
  final String openingBalanceHint;
  final String analyticsFocusNote;
  final String expenseHint;
  final String incomeHint;

  static UserProfileType fromId(String? rawId) {
    for (final value in UserProfileType.values) {
      if (value.id == rawId) {
        return value;
      }
    }
    return UserProfileType.workingProfessional;
  }
}
