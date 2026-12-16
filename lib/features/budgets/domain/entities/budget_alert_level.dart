/// Client-side threshold alert state for a category budget cap.
enum BudgetAlertLevel {
  /// No cap configured (`capCents == 0`).
  unset,

  /// Spent below warning threshold (default < 80%).
  normal,

  /// Spent >= warning threshold (default 80%) and < 100%.
  warning,

  /// Spent == 100% of cap.
  reached,

  /// Spent > 100% of cap.
  exceeded,
}
